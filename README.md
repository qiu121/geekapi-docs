# GeekApi 文档

GeekApi 文档站的 VitePress 源码仓库，包含用户手册与接口文档。

## 文档结构

- `docs/index.md`：用户手册页面，对应站点根路径 `/`
- `docs/reference/index.md`：接口文档页面，对应 `/reference/`
- `docs/content/user-manual.md`：用户手册正文，可继续拆分为多个 Markdown 文件
- `docs/content/interface-docs.md`：接口文档正文，可继续拆分为多个 Markdown 文件
- `docs/assets/`：用户手册使用的图片资源
- `docs/.vitepress/`：导航、主题和构建配置

## 本地预览

```bash
pnpm install
pnpm docs:dev
```

## 构建

```bash
pnpm docs:build
```

`main` 分支更新后，GitHub Actions 会构建静态文件并发布到 `gh-pages` 分支。生产服务器定时只读拉取该分支。

安装程序等大附件不存入 Git 仓库，由生产服务器的 `/opt/geekapi-docs/downloads` 目录独立托管。
