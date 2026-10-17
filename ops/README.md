# 从零重建文档站

本仓库包含文档、图片、主题、构建工作流、文档/安装包同步脚本、systemd 单元和独立 Caddy Compose 配置。以下步骤面向一台使用 systemd 的全新 Debian/Ubuntu 服务器；命令在服务器执行，源码路径固定为 `/opt/geekapi-docs/source`。

可以重建当前文档和上游仍提供的最新 CC Switch 安装包。旧安装包、自定义附件、已有证书和原来的构建时间属于运行数据，需要备份才能原样恢复。重新构建后页脚仍显示“最后更新于”，值为新构建启动时间。

## 1. 准备外部条件

- 一台有公网入口的服务器，文档域名的 A/AAAA 记录正确指向它；不要保留指向其他主机的 AAAA 记录。
- 安全组和防火墙允许入站 TCP 80/443；UDP 443 可用于 HTTP/3。服务器需要出站访问 GitHub、容器镜像仓库和证书颁发服务。
- 按 [Docker 官方说明](https://docs.docker.com/engine/install/) 安装 Docker Engine 和 Compose 插件，确认 `sudo docker compose version` 可用。
- 仓库当前为私有仓库，需有权限为新服务器添加只读 Deploy Key。私钥、访问令牌和证书不提交到仓库。

安装运行工具并创建专用用户、目录：

```bash
sudo apt-get update
sudo apt-get install -y bash ca-certificates curl git jq openssh-client rsync tar util-linux coreutils findutils gawk sed
sudo useradd --system --user-group --home-dir /opt/geekapi-docs --shell /usr/sbin/nologin docsdeploy
sudo install -d -o docsdeploy -g docsdeploy -m 0755 /opt/geekapi-docs /opt/geekapi-docs/live
sudo install -d -o root -g root -m 0755 /opt/geekapi-docs/downloads
sudo install -d -o docsdeploy -g docsdeploy -m 0755 /opt/geekapi-docs/downloads/cc-switch
sudo install -d -o docsdeploy -g docsdeploy -m 0700 /opt/geekapi-docs/.ssh
```

这些用户创建命令用于空白主机。已有服务器先检查 `getent passwd docsdeploy` 和目录权限，不要重复创建或覆盖已有密钥。`HOME` 应为 `/opt/geekapi-docs`。

## 2. 配置只读仓库访问

```bash
sudo -u docsdeploy ssh-keygen -t ed25519 -N '' \
  -C geekapi-docs-deploy -f /opt/geekapi-docs/.ssh/github_ed25519
sudo cat /opt/geekapi-docs/.ssh/github_ed25519.pub
```

将输出的**公钥**添加到仓库 Settings → Deploy keys，保持 Allow write access 未勾选。每台新服务器生成自己的密钥。

下面写入 GitHub 官方公布的 Ed25519 主机公钥。执行前对照 [GitHub 官方主机密钥](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints) 确认仍有效；若官方轮换，应更新此行，不能关闭主机校验。

```bash
printf '%s\n' 'github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl' \
  | sudo -u docsdeploy tee /opt/geekapi-docs/.ssh/known_hosts >/dev/null
sudo chmod 0600 /opt/geekapi-docs/.ssh/known_hosts

sudo -u docsdeploy env HOME=/opt/geekapi-docs \
  GIT_SSH_COMMAND='ssh -i /opt/geekapi-docs/.ssh/github_ed25519 -o IdentitiesOnly=yes -o UserKnownHostsFile=/opt/geekapi-docs/.ssh/known_hosts -o StrictHostKeyChecking=yes -o BatchMode=yes' \
  git clone --branch main --single-branch \
  git@github.com:qiu121/geekapi-docs.git /opt/geekapi-docs/source
```

## 3. 确认静态产物与域名

常规发布链路为：

```text
main → GitHub Actions（Node.js 22、pnpm 11）→ gh-pages
     → geekapi-docs-update.timer（约每两分钟）→ live → Caddy
GitHub 官方 Release → geekapi-cc-switch-sync.timer（每六小时）→ downloads
```

首次部署先确认 GitHub Actions 的 Build documentation 工作流成功且已生成 `gh-pages`；可在 Actions 页面手动运行。工作流只使用仓库的 `GITHUB_TOKEN`，权限为 `contents: write`，新建或迁移仓库时需允许 Actions 运行和写入分支。

如果 GitHub Actions 不可用，可在装有 Node.js 22 和 pnpm 11 的构建机从源码执行以下命令，随后把产物同步到服务器 `live/`。服务器本身无需 Node.js：

```bash
pnpm install --frozen-lockfile
pnpm docs:build
rsync -a --delete docs/.vitepress/dist/ NEW_SERVER:/opt/geekapi-docs/live/
```

`NEW_SERVER` 是有权写入该目录的 SSH 登录别名。此方式下先不要启用文档同步 timer，否则会被 `gh-pages` 内容覆盖。

若沿用 `docs.geekapi.cc`，无需改域名。若使用新域名，安装前修改源码中：

- `ops/caddy/docs.caddy` 第一行的站点地址。
- `ops/systemd/geekapi-cc-switch-sync.service` 中的 `CC_SWITCH_PUBLIC_BASE_URL`，保留 `/downloads/cc-switch` 后缀。

文档内部资源使用相对本站的 URL，无需全局替换正文中的 GeekAPI 控制台或第三方链接。若仓库迁移，还需修改 `scripts/update-docs.sh` 中的 `repository`。

## 4. 安装同步任务并首次生成站点

```bash
cd /opt/geekapi-docs/source
sudo install -o root -g root -m 0755 scripts/update-docs.sh /usr/local/sbin/geekapi-docs-update
sudo install -o root -g root -m 0755 scripts/sync-cc-switch.sh /usr/local/sbin/geekapi-cc-switch-sync
sudo install -o root -g root -m 0644 ops/systemd/*.service ops/systemd/*.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl start geekapi-docs-update.service
sudo test -s /opt/geekapi-docs/live/index.html
sudo test -s /opt/geekapi-docs/live/reference/index.html
sudo systemctl enable --now geekapi-docs-update.timer
```

脚本串行拉取 `gh-pages`，包括 Actions 强制更新后的新历史。下载和展开阶段失败或两份主页面缺失时，保留当前站点和成功时间。`rsync` 只操作 `live/`，不会删除相邻的 `downloads/`。文件逐批替换，不是整个站点的原子切换；磁盘故障或更新期间的瞬时请求仍可能失败，可修复后重跑 service。

## 5. 独立启动 Caddy，再同步附件

将运维配置复制到专用目录，避免源码更新自动改变正在运行的服务：

```bash
sudo install -d -o root -g root -m 0755 /opt/geekapi-docs/caddy
sudo install -o root -g root -m 0644 ops/caddy/docs.caddy ops/caddy/compose.yaml /opt/geekapi-docs/caddy/
cd /opt/geekapi-docs/caddy
sudo docker compose config --quiet
sudo docker compose run --rm --no-deps caddy \
  caddy validate --config /etc/caddy/docs.caddy --adapter caddyfile
sudo docker compose up -d
sudo docker compose logs --tail=100 caddy
curl --fail --head https://docs.geekapi.cc/

sudo systemctl start geekapi-cc-switch-sync.service
sudo systemctl enable --now geekapi-cc-switch-sync.timer
```

新域名应同步替换上述及后续验收命令中的域名。Caddy 自动申请 HTTPS 证书，证书和状态保存在 Compose 的 `caddy_data`、`caddy_config` 命名卷中。正常维护不要执行 `docker compose down -v`。Compose 使用 `caddy:2-alpine`，镜像更新不是字节级可复现；需要复现某次运行环境时，另行记录并保留当时的镜像摘要。

附件同步会通过公开 HTTPS 下载并校验本站安装包，因此必须先让 DNS、证书和 Caddy 正常。首次完成前，页面提供官方 Release 入口；不要为绕过失败关闭健康检查。迁移时可先恢复 `downloads/` 备份。

此 Compose 独占主机的 80/443 端口。若已有统一入口 Caddy，复用 [Caddy 部署说明](caddy/README.md) 的挂载和站点块，不要同时启动此 Compose，也不依赖原服务器的 `sub2api` 项目。

## 6. 验收和排障

```bash
sudo systemctl list-timers 'geekapi-*'
sudo journalctl -u geekapi-docs-update.service -u geekapi-cc-switch-sync.service --no-pager -n 100
cat /opt/geekapi-docs/last-successful-update
curl --fail --head https://docs.geekapi.cc/
curl --fail --head https://docs.geekapi.cc/reference/
curl --fail --head https://docs.geekapi.cc/desktop-clients/deepseek-harness-04-api.webp
curl --fail --silent --show-error 'https://docs.geekapi.cc/downloads/cc-switch/latest.json?check=1' \
  | jq -e '.schema_version == 1 and (.version | startswith("v"))'
```

主页面、接口页面、固定文件名图片应返回 `Cache-Control: no-cache`。浏览器核对正文、图片预览、搜索、“最后更新于”和两个安装包下载链接。`last-successful-update` 是服务器同步成功时间，页脚是构建时间，两者含义不同。

如果浏览器仍展示旧版，检查 CDN 是否覆盖源站缓存策略并清除旧缓存；浏览器之前收到的长期缓存可能需要强制刷新一次。重复拉取同一个 `gh-pages` 不会改变页脚时间，只有重新构建才会改变。

查看失败日志后可手动重试：

```bash
sudo systemctl start geekapi-docs-update.service
sudo systemctl start geekapi-cc-switch-sync.service
```

运维脚本、systemd 或 Caddy 文件修改后，要从审核后的源码重新 `install` 到对应路径；systemd 执行 `daemon-reload`，Caddy 先校验再 `docker compose exec caddy caddy reload --config /etc/caddy/docs.caddy --adapter caddyfile`。修改 `compose.yaml` 则需重新执行 `docker compose up -d`。这些文件不由 `gh-pages` 自动更新。

## 7. 备份和验证范围

| 内容 | 重建方式 |
| --- | --- |
| 文档、图片、主题、部署配置 | 本仓库；按锁文件重新构建 |
| 最新 CC Switch 安装包 | 官方 Release 可用时重新同步 |
| 历史安装包、额外附件 | 备份 `/opt/geekapi-docs/downloads/`；恢复后保证目录可读、`cc-switch` 由 `docsdeploy` 管理 |
| 旧版页面及其原构建时间 | 备份 `live/` 或保存对应 `gh-pages` 产物；Actions 会重建分支历史 |
| HTTPS 状态 | 备份 Caddy 命名卷，或在 DNS 可用时重新申请证书 |
| SSH 授权 | 新服务器生成新 Deploy Key，并撤销旧服务器授权 |
| DNS、云防火墙、GitHub 仓库设置 | 在对应平台重新配置；不包含在 Git 中 |

离线保留仓库时，还需保存 Node/pnpm 依赖缓存、Caddy 镜像及附件；仅源码不能保证第三方服务停止提供资源后仍能离线恢复。

仓库自带同步集成测试，覆盖首次部署、分支历史重建后的更新、无效产物、远端故障以及下载目录保护。在装有 Git、rsync、tar、util-linux 的 Linux 上运行：

```bash
bash tests/docs-update.sh
```

此测试不访问真实 GitHub，不验证真实 Deploy Key、DNS、证书签发或全新主机的 systemd 启动；这些按上面的验收步骤确认。
