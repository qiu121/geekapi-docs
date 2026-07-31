# GeekApi 文档

GeekApi 用户文档的 VitePress 源码仓库。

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

安装程序等大附件不存入 Git 仓库，由生产服务器的 `/opt/sub2api/docs/downloads` 目录独立托管。
