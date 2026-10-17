<script setup lang="ts">
import { onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute } from 'vitepress'

const route = useRoute()
const dialog = ref<HTMLDialogElement>()
const source = ref('')
const description = ref('')
const failed = ref(false)
let content: HTMLElement | null = null
let observer: MutationObserver | undefined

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

function openPreview(event: MouseEvent | KeyboardEvent) {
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
  dialog.value?.showModal()
}

function closePreview() {
  dialog.value?.close()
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
    @click.self="closePreview"
    @cancel.prevent="closePreview"
  >
    <div class="image-preview__panel">
      <header class="image-preview__header">
        <span id="image-preview-title" :title="description">{{ description }}</span>
        <button type="button" autofocus aria-label="关闭图片预览" @click="closePreview">
          关闭
        </button>
      </header>
      <p v-if="failed" role="alert">图片加载失败，请关闭后重试。</p>
      <img v-else-if="source" :src="source" :alt="description" @error="failed = true" />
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
.image-preview button:focus-visible {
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
  display: flex;
  align-items: center;
  gap: 16px;
  margin-bottom: 12px;
}

.image-preview__header span {
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.image-preview button {
  flex-shrink: 0;
  min-height: 40px;
  padding: 6px 12px;
  border: 1px solid var(--vp-c-divider);
  border-radius: 8px;
  color: var(--vp-c-text-1);
  background: var(--vp-c-bg-soft);
  font: inherit;
  cursor: pointer;
}

.image-preview img {
  display: block;
  max-width: 100%;
  max-height: calc(80vh - 86px);
  max-height: calc(80dvh - 86px);
  margin: 0 auto;
  object-fit: contain;
}
</style>
