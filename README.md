# GeekAPI 文档

GeekAPI 文档站的 VitePress 源码仓库，包含用户手册与接口文档。

## 文档结构

- `docs/content/user-manual.md`：用户手册源码，通过 VitePress rewrite 发布到 `/`
- `docs/content/interface-docs.md`：接口文档源码，通过 VitePress rewrite 发布到 `/reference/`
- `docs/assets/`：文档图片资源；正文使用 `../assets/...` 相对路径，兼容 GitHub 预览与 VitePress
- `docs/.vitepress/`：导航、主题和构建配置

## 本地预览

使用 Node.js 22、pnpm 11，与发布工作流一致。

```bash
pnpm install
pnpm docs:dev
```

## 构建

```bash
pnpm docs:build
```

`main` 分支更新后，GitHub Actions 会构建静态文件并发布到 `gh-pages` 分支。生产服务器定时只读拉取该分支。

页脚保留“最后更新于”文案，时间值使用本次 VitePress 构建启动时间，同一次构建的所有页面保持一致；开发模式显示开发服务启动时间。它不使用 Git 作者时间，也不会被安装包的同步时间覆盖。

安装程序等大附件不存入 Git 仓库，由生产服务器的 `/opt/geekapi-docs/downloads` 目录独立托管。

生产文档域名的 Caddy 配置保存在 [`ops/caddy/docs.caddy`](ops/caddy/docs.caddy)，目录挂载、缓存策略和部署验证步骤见 [`ops/caddy/README.md`](ops/caddy/README.md)。配置更新需要单独部署，不随 `gh-pages` 自动生效。

## 从零重建

完整步骤见 [`ops/README.md`](ops/README.md)，包含新服务器依赖、只读 Deploy Key、首次发布、独立 Caddy、定时同步、附件恢复和验收。运行脚本、systemd 单元和 Compose 配置均已入库；域名、服务器和授权需要另行准备，历史附件需备份。

## 图片预览验证

正文中的普通图片、二维码和原图链接统一在预览小窗打开。单击预览图关闭，双击（触屏连续轻点两次）放大或还原；放大后可在小窗内滚动查看。单击会等待 500 毫秒以区分双击，点击遮罩或按 Esc 则立即关闭。键盘可用 Tab 聚焦正文图片、Enter 或空格打开，进入预览后用 Enter 或空格放大或还原。

```bash
pnpm exec playwright install --only-shell chromium webkit
pnpm test:images
```

测试会构建生产页面，并在 Chromium 和 WebKit 中验证所有正文图片、单击关闭与双击缩放、触屏和键盘操作、页面切换、动态图片及移动端尺寸。

## CC Switch 自动同步

用户手册通过 `CCSwitchDownloads` 组件读取 `/downloads/cc-switch/latest.json`，展示最新稳定版的 Windows x64 MSI 与 macOS Universal DMG。读取失败时，组件不会继续展示过期的本地安装包，而是提供官方 Release 页面入口。

生产服务器使用 `systemd timer` 每六小时检查一次 CC Switch 官方 GitHub Release。同步脚本只接受稳定语义化版本，精确匹配两个安装包，校验官方文件大小和 SHA-256 后才会通过版本化目录原子发布，并在最后替换 `latest.json`。同一标签的摘要发生变化时任务会停止，等待人工检查。

安装步骤统一见 [`ops/README.md`](ops/README.md)，需先启动 HTTPS 站点再同步附件，以便校验公开下载链路。

安装包位于 `/opt/geekapi-docs/downloads/cc-switch/vX.Y.Z/`，清单位于 `/opt/geekapi-docs/downloads/cc-switch/latest.json`。切换到新版本后，上一版本至少保留 24 小时，以避免缓存中的旧清单指向已经删除的文件。
