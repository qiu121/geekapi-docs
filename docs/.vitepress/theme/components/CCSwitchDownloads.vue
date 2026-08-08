<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useRoute, withBase } from 'vitepress'
import FileCard from './FileCard.vue'

interface DownloadFile {
  name: string
  url: string
  size: number
  sha256: string
  type: string
  asset_id: number
  updated_at: string
}

interface ReleaseManifest {
  schema_version: 1
  version: string
  release_id: number
  published_at: string
  synced_at: string
  release_url: string
  files: {
    'windows-x64': DownloadFile
    'macos-universal': DownloadFile
  }
}

const fallbackManifest: ReleaseManifest = {
  schema_version: 1,
  version: 'v3.19.1',
  release_id: 363143829,
  published_at: '2026-07-31T14:53:23Z',
  synced_at: '2026-08-02T05:26:35Z',
  release_url: 'https://github.com/farion1231/cc-switch/releases/tag/v3.19.1',
  files: {
    'windows-x64': {
      name: 'CC-Switch-v3.19.1-Windows.msi',
      url: '/downloads/CC-Switch-v3.19.1-Windows.msi',
      size: 13_033_472,
      sha256: 'cb13c9f716d4cd891690a1c1e6a07090eedf3a245a6c3750002cf84c3f3b36f1',
      type: 'application/x-msdownload',
      asset_id: 496_809_153,
      updated_at: '2026-07-31T14:53:26Z',
    },
    'macos-universal': {
      name: 'CC-Switch-v3.19.1-macOS.dmg',
      url: '/downloads/CC-Switch-v3.19.1-macOS.dmg',
      size: 27_019_362,
      sha256: '77beef91bf12778845bc6fb66a60a8d93a85825cb9873a8bc925410602bde973',
      type: 'application/x-apple-diskimage',
      asset_id: 496_809_156,
      updated_at: '2026-07-31T14:53:27Z',
    },
  },
}

const manifest = ref<ReleaseManifest>(fallbackManifest)
const loadFailed = ref(false)
const manifestUrl = withBase('/downloads/cc-switch/latest.json')
const route = useRoute()
const mountedPagePath = route.data.relativePath
let requestController: AbortController | undefined

const windowsFile = computed(() => manifest.value.files['windows-x64'])
const macosFile = computed(() => manifest.value.files['macos-universal'])
const displayVersion = computed(() => manifest.value.version.replace(/^v/, ''))

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null
}

function isIsoDate(value: unknown): value is string {
  return typeof value === 'string' && !Number.isNaN(Date.parse(value))
}

function isReleaseUrl(value: unknown, version: string): value is string {
  if (typeof value !== 'string') return false

  try {
    const url = new URL(value)
    return (
      url.protocol === 'https:' &&
      url.hostname === 'github.com' &&
      url.pathname === `/farion1231/cc-switch/releases/tag/${version}`
    )
  } catch {
    return false
  }
}

function parseDownloadFile(
  value: unknown,
  version: string,
  platform: 'windows-x64' | 'macos-universal',
): DownloadFile | null {
  if (!isRecord(value)) return null

  const expectedName =
    platform === 'windows-x64'
      ? `CC-Switch-${version}-Windows.msi`
      : `CC-Switch-${version}-macOS.dmg`
  const expectedUrl = `/downloads/cc-switch/${version}/${expectedName}`
  const expectedType =
    platform === 'windows-x64'
      ? 'application/x-msdownload'
      : 'application/x-apple-diskimage'

  if (
    value.name !== expectedName ||
    value.url !== expectedUrl ||
    !Number.isSafeInteger(value.size) ||
    (value.size as number) <= 0 ||
    typeof value.sha256 !== 'string' ||
    !/^[a-f\d]{64}$/i.test(value.sha256) ||
    value.type !== expectedType ||
    !Number.isSafeInteger(value.asset_id) ||
    (value.asset_id as number) <= 0 ||
    !isIsoDate(value.updated_at)
  ) {
    return null
  }

  return {
    name: value.name,
    url: value.url,
    size: value.size as number,
    sha256: value.sha256.toLowerCase(),
    type: value.type,
    asset_id: value.asset_id as number,
    updated_at: value.updated_at,
  }
}

function parseManifest(value: unknown): ReleaseManifest | null {
  if (!isRecord(value) || value.schema_version !== 1) return null
  if (typeof value.version !== 'string' || !/^v\d+\.\d+\.\d+$/.test(value.version)) {
    return null
  }
  if (!Number.isSafeInteger(value.release_id) || (value.release_id as number) <= 0) return null
  if (!isIsoDate(value.published_at) || !isIsoDate(value.synced_at)) return null
  if (!isReleaseUrl(value.release_url, value.version) || !isRecord(value.files)) return null

  const windows = parseDownloadFile(value.files['windows-x64'], value.version, 'windows-x64')
  const macos = parseDownloadFile(value.files['macos-universal'], value.version, 'macos-universal')
  if (!windows || !macos) return null

  return {
    schema_version: 1,
    version: value.version,
    release_id: value.release_id as number,
    published_at: value.published_at,
    synced_at: value.synced_at,
    release_url: value.release_url,
    files: {
      'windows-x64': windows,
      'macos-universal': macos,
    },
  }
}

function formatSize(bytes: number): string {
  return `${(bytes / 1024 / 1024).toFixed(2)} MiB`
}

function updatePageLastUpdated(syncedAt: string): void {
  const syncedAtTimestamp = Date.parse(syncedAt)
  const documentTimestamp = route.data.lastUpdated ?? 0

  if (
    route.data.relativePath !== mountedPagePath ||
    !Number.isFinite(syncedAtTimestamp) ||
    syncedAtTimestamp <= documentTimestamp
  ) {
    return
  }

  // VitePress marks production page data as non-reactive. Replacing the
  // object makes its built-in last-updated footer react to the manifest time.
  route.data = {
    ...route.data,
    lastUpdated: syncedAtTimestamp,
  }
}

onMounted(async () => {
  requestController = new AbortController()
  const timeoutId = window.setTimeout(() => requestController?.abort(), 8_000)

  try {
    const response = await fetch(manifestUrl, {
      headers: { Accept: 'application/json' },
      cache: 'no-store',
      signal: requestController.signal,
    })
    if (!response.ok) throw new Error(`HTTP ${response.status}`)

    const nextManifest = parseManifest(await response.json())
    if (!nextManifest) throw new Error('Invalid CC Switch release manifest')

    manifest.value = nextManifest
    updatePageLastUpdated(nextManifest.synced_at)
  } catch {
    loadFailed.value = true
  } finally {
    window.clearTimeout(timeoutId)
  }
})

onBeforeUnmount(() => requestController?.abort())
</script>

<template>
  <div class="cc-switch-downloads">
    <p>
      当前提供官方稳定版
      <a :href="manifest.release_url" target="_blank" rel="noreferrer">
        CC Switch v{{ displayVersion }}
      </a>
      。macOS 安装包为 Universal 版本，同时支持 Apple Silicon 和 Intel；其他系统或架构可前往官方
      Release 页面下载。
    </p>

    <p v-if="loadFailed" role="status">
      自动更新信息暂时不可用，以下显示 CC Switch v{{ displayVersion }} 的备用下载信息。
    </p>

    <ul>
      <li>Windows</li>
    </ul>
    <FileCard
      :name="windowsFile.name"
      :file="windowsFile.url"
      type="Windows x64 安装程序"
      :size="formatSize(windowsFile.size)"
      :sha256="windowsFile.sha256"
    />

    <hr />

    <ul>
      <li>macOS</li>
    </ul>
    <FileCard
      :name="macosFile.name"
      :file="macosFile.url"
      type="macOS Universal 磁盘映像"
      :size="formatSize(macosFile.size)"
      :sha256="macosFile.sha256"
    />
  </div>
</template>
