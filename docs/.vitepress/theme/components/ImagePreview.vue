<script setup lang="ts">
import { nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute } from 'vitepress'

const route = useRoute()
const dialog = ref<HTMLDialogElement>()
const source = ref('')
const description = ref('')
const failed = ref(false)
const zoom = ref<{ width: number; height: number } | null>(null)
let content: HTMLElement | null = null
let observer: MutationObserver | undefined
let closeTimer: ReturnType<typeof setTimeout> | undefined

function previewSource(image: HTMLImageElement) {
  if (image.closest('button, a[download]')) return
  const link = image.closest('a')
  // 保留导航图片的链接，只接管指向图片本身或高清原图的链接。
  if (link && link.href !== image.src && link.href !== image.currentSrc &&
      !/\.(avif|gif|jpe?g|png|svg|webp)(?:[?#]|$)/i.test(link.href)) return
  return link?.href || image.currentSrc || image.src
}

function prepareImages() {
  content?.querySelectorAll<HTMLImageElement>('.vp-doc img').forEach((image) => {
    if (!previewSource(image)) return
    const trigger = image.closest('a') || image
    trigger.setAttribute('data-image-preview', '')
    trigger.setAttribute('role', 'button')
    trigger.setAttribute('tabindex', '0')
    trigger.setAttribute('aria-haspopup', 'dialog')
    trigger.setAttribute('aria-label', `预览图片：${image.alt || '图片'}`)
  })
}

async function openPreview(event: MouseEvent | KeyboardEvent) {
  if (event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey || event.shiftKey) return
  if (event instanceof MouseEvent && event.button !== 0) return
  if (event instanceof KeyboardEvent && event.key !== 'Enter' && event.key !== ' ') return
  if (!(event.target instanceof Element)) return
  const trigger = event.target.closest<HTMLElement>('[data-image-preview]')
  const image = trigger instanceof HTMLImageElement ? trigger : trigger?.querySelector('img')
  if (!image) return
  const src = previewSource(image)
  if (!src) return

  event.preventDefault()
  trigger?.focus({ preventScroll: true })
  source.value = src
  description.value = image.alt || '图片预览'
  failed.value = false
  zoom.value = null
  await nextTick()
  dialog.value?.showModal()
}

function closePreview() {
  clearTimeout(closeTimer)
  closeTimer = undefined
  dialog.value?.close()
  zoom.value = null
}

function onImageClick(event: MouseEvent) {
  if (closeTimer !== undefined) {
    toggleZoom(event)
    return
  }
  // 延迟关闭以区分单击与双击，也让触屏连续轻点使用相同的交互。
  closeTimer = setTimeout(closePreview, 500)
}

async function toggleZoom(event: MouseEvent | KeyboardEvent) {
  clearTimeout(closeTimer)
  closeTimer = undefined
  if (zoom.value) {
    zoom.value = null
    return
  }
  const image = event.currentTarget as HTMLImageElement
  const viewport = image.parentElement!
  const bounds = image.getBoundingClientRect()
  const x = event instanceof MouseEvent ? event.clientX - bounds.left : bounds.width / 2
  const y = event instanceof MouseEvent ? event.clientY - bounds.top : bounds.height / 2
  zoom.value = { width: bounds.width * 2, height: bounds.height }
  await nextTick()
  viewport.scrollTo(x * 2 - viewport.clientWidth / 2, y * 2 - viewport.clientHeight / 2)
}

watch(() => route.path, closePreview)

onMounted(() => {
  content = document.getElementById('VPContent')
  if (!content) return
  prepareImages()
  content.addEventListener('click', openPreview)
  content.addEventListener('keydown', openPreview)
  observer = new MutationObserver(prepareImages)
  observer.observe(content, { childList: true, subtree: true })
})

onUnmounted(() => {
  observer?.disconnect()
  content?.removeEventListener('click', openPreview)
  content?.removeEventListener('keydown', openPreview)
  closePreview()
})
</script>

<template>
  <dialog
    ref="dialog"
    class="image-preview"
    aria-labelledby="image-preview-title"
    aria-describedby="image-preview-hint"
    @click.self="closePreview"
    @cancel.prevent="closePreview"
  >
    <div class="image-preview__panel">
      <header class="image-preview__header">
        <span id="image-preview-title" :title="description">{{ description }}</span>
        <p id="image-preview-hint">单击关闭 · 双击放大/还原 · Esc 关闭</p>
      </header>
      <p v-if="failed" role="alert">图片加载失败，请关闭后重试。</p>
      <div v-else-if="source" class="image-preview__viewport" :style="zoom && { height: `${zoom.height}px` }">
        <img
          :src="source"
          :alt="description"
          :aria-label="`${description}，${zoom ? '还原' : '放大'}图片`"
          :aria-pressed="!!zoom"
          :class="{ 'is-zoomed': zoom }"
          :style="zoom && { width: `${zoom.width}px` }"
          role="button"
          tabindex="0"
          autofocus
          draggable="false"
          @click="onImageClick"
          @dblclick.prevent
          @keydown.enter.prevent="toggleZoom"
          @keydown.space.prevent="toggleZoom"
          @error="failed = true"
        />
      </div>
    </div>
  </dialog>
</template>

<style>
html:has(.image-preview[open]) {
  overflow: hidden;
}

.vp-doc [data-image-preview] {
  cursor: zoom-in;
}

.vp-doc [data-image-preview]:focus-visible,
.image-preview img:focus-visible {
  outline: 2px solid var(--vp-c-text-1);
  outline-offset: 4px;
}

.image-preview {
  width: min(960px, calc(100vw - 32px));
  max-width: none;
  max-height: 80vh;
  max-height: 80dvh;
  margin: auto;
  padding: 0;
  overflow: auto;
  border: 1px solid var(--vp-c-divider);
  border-radius: 14px;
  color: var(--vp-c-text-1);
  background: var(--vp-c-bg);
  box-shadow: 0 16px 64px rgb(0 0 0 / 24%);
}

.image-preview::backdrop {
  background: rgb(0 0 0 / 55%);
}

.image-preview__panel {
  padding: 16px;
}

.image-preview__header {
  margin-bottom: 12px;
}

.image-preview__header > span {
  display: block;
  line-height: 24px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

#image-preview-hint {
  color: var(--vp-c-text-2);
  font-size: 12px;
  line-height: 16px;
}

.image-preview__viewport {
  overflow: auto;
  max-height: calc(80vh - 86px);
  max-height: calc(80dvh - 86px);
}

.image-preview img {
  display: block;
  max-width: 100%;
  max-height: calc(80vh - 86px);
  max-height: calc(80dvh - 86px);
  margin: 0 auto;
  object-fit: contain;
  cursor: zoom-in;
  touch-action: manipulation;
  user-select: none;
}

.image-preview img.is-zoomed {
  max-width: none;
  max-height: none;
  cursor: zoom-out;
}
</style>
