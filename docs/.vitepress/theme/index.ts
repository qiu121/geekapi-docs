import DefaultTheme from 'vitepress/theme'
import type { Theme } from 'vitepress'
import { h } from 'vue'
import CCSwitchDownloads from './components/CCSwitchDownloads.vue'
import FileCard from './components/FileCard.vue'
import ImagePreview from './components/ImagePreview.vue'
import './custom.css'

export default {
  extends: DefaultTheme,
  Layout: () => h(DefaultTheme.Layout, null, {
    'layout-bottom': () => h(ImagePreview),
  }),
  enhanceApp({ app }) {
    app.component('CCSwitchDownloads', CCSwitchDownloads)
    app.component('FileCard', FileCard)
  },
} satisfies Theme
