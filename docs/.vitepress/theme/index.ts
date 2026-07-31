import DefaultTheme from 'vitepress/theme'
import type { Theme } from 'vitepress'
import FileCard from './components/FileCard.vue'
import './custom.css'

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component('FileCard', FileCard)
  },
} satisfies Theme
