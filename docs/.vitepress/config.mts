import { defineConfig } from 'vitepress'

const buildTime = Date.now()

export default defineConfig({
  lang: 'zh-CN',
  title: '文档中心',
  description: '产品使用、开发接入与相关资料',
  base: '/',
  cleanUrls: true,
  rewrites: {
    'content/user-manual.md': 'index.md',
    'content/interface-docs.md': 'reference/index.md',
  },
  lastUpdated: true,
  transformPageData: () => ({ lastUpdated: buildTime }),
  head: [
    ['meta', { name: 'theme-color', content: '#0f766e' }],
    ['link', { rel: 'icon', type: 'image/svg+xml', href: '/logo.svg' }],
  ],
  themeConfig: {
    siteTitle: '文档中心',
    aside: 'left',
    nav: [
      { text: '用户手册', link: '/', activeMatch: '^/$' },
      { text: '接口文档', link: '/reference/', activeMatch: '^/reference/' },
      { text: '控制台', link: 'https://geekapi.cc/' },
    ],
    outline: {
      level: [2, 3],
      label: '本页目录',
    },
    search: {
      provider: 'local',
      options: {
        translations: {
          button: { buttonText: '搜索文档', buttonAriaLabel: '搜索文档' },
          modal: {
            noResultsText: '没有找到相关内容',
            resetButtonTitle: '清除查询',
            footer: {
              selectText: '选择',
              navigateText: '切换',
              closeText: '关闭',
            },
          },
        },
      },
    },
    docFooter: {
      prev: '上一篇',
      next: '下一篇',
    },
    footer: {
      copyright: '© 2026 GeekAPI. All rights reserved.',
    },
    lastUpdated: {
      text: '最后更新于',
      formatOptions: {
        dateStyle: 'medium',
        timeStyle: 'short',
      },
    },
    socialLinks: [
      { icon: 'github', link: 'https://github.com/vuejs/vitepress' },
    ],
  },
})
