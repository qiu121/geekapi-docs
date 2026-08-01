import { defineConfig } from 'vitepress'

export default defineConfig({
  lang: 'zh-CN',
  title: 'GeekApi 文档',
  description: 'GeekApi 用户手册与接入指南',
  base: '/',
  cleanUrls: true,
  srcExclude: ['content/**'],
  lastUpdated: true,
  head: [
    ['meta', { name: 'theme-color', content: '#0f766e' }],
  ],
  themeConfig: {
    siteTitle: 'GeekApi 文档',
    nav: [
      { text: '用户手册', link: '/' },
      { text: 'GeekApi 控制台', link: 'https://geekapi.cc/' },
    ],
    sidebar: [
      {
        text: '使用文档',
        items: [{ text: 'GeekApi 用户手册', link: '/' }],
      },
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
    lastUpdated: {
      text: '最后更新于',
      formatOptions: {
        dateStyle: 'medium',
        timeStyle: 'short',
      },
    },
    socialLinks: [
      { icon: 'github', link: 'https://github.com/qiu121/geekapi-docs' },
    ],
  },
})
