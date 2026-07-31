<script setup lang="ts">
import { computed, ref } from 'vue'
import { withBase } from 'vitepress'

const props = withDefaults(
  defineProps<{
    name: string
    file: string
    type?: string
    size?: string
    sha256?: string
    preview?: boolean
    previewFile?: string
  }>(),
  {
    type: '附件',
    size: '',
    sha256: '',
    preview: false,
    previewFile: '',
  },
)

const expanded = ref(false)
const fileUrl = computed(() => withBase(props.file))
const previewUrl = computed(() => withBase(props.previewFile || props.file))
const previewExtension = computed(() =>
  (props.previewFile || props.file).split('?')[0].toLowerCase(),
)
const canPreview = computed(
  () => props.preview && /\.(pdf|png|jpe?g|webp|gif|svg)$/.test(previewExtension.value),
)
const isImage = computed(() => /\.(png|jpe?g|webp|gif|svg)$/.test(previewExtension.value))

const icon = computed(() => {
  const extension = props.file.split('?')[0].toLowerCase()
  if (extension.endsWith('.pdf')) return 'PDF'
  if (extension.endsWith('.dmg')) return 'DMG'
  if (extension.endsWith('.msi')) return 'MSI'
  if (extension.endsWith('.exe')) return 'EXE'
  if (extension.endsWith('.zip')) return 'ZIP'
  return 'FILE'
})
</script>

<template>
  <div class="file-card">
    <div class="file-card__icon" aria-hidden="true">{{ icon }}</div>
    <div class="file-card__body">
      <a class="file-card__name" :href="fileUrl" target="_blank" rel="noopener">
        {{ name }}
      </a>
      <div class="file-card__meta">
        {{ type }}<template v-if="size"> · {{ size }}</template>
      </div>
      <code v-if="sha256" class="file-card__hash" :title="`SHA-256: ${sha256}`">
        SHA-256: {{ sha256 }}
      </code>
    </div>
    <div class="file-card__actions">
      <button v-if="canPreview" type="button" @click="expanded = !expanded">
        {{ expanded ? '收起' : '预览' }}
      </button>
      <a :href="fileUrl" :download="name">下载</a>
    </div>
    <div v-if="expanded && canPreview" class="file-card__preview">
      <img v-if="isImage" :src="previewUrl" :alt="name" />
      <iframe v-else :src="previewUrl" :title="name" loading="lazy" />
    </div>
  </div>
</template>
