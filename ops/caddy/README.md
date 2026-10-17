# 文档站 Caddy 配置

`docs.caddy` 保存 `docs.geekapi.cc` 的完整站点配置，对应生产服务器 `/opt/sub2api/Caddyfile` 中的同名站点块。服务器主配置还包含其他站点，合并时只替换文档站点块。

该配置不会随 `gh-pages` 自动部署，修改后需单独合并、校验并重载 Caddy。

全新主机使用同目录的 `compose.yaml` 独立运行，完整步骤见 [`../README.md`](../README.md)。下文的 `sub2api-caddy` 命令仅适用于当前共用入口；独立部署的校验、重载命令改用 `docker compose run` 和 `docker compose exec`，配置路径为 `/etc/caddy/docs.caddy`。

## 目录挂载

| 服务器目录 | Caddy 容器目录 | 用途 |
| --- | --- | --- |
| `/opt/geekapi-docs/live` | `/srv/docs` | VitePress 静态产物，只读挂载 |
| `/opt/geekapi-docs/downloads` | `/srv/docs-downloads` | 独立托管的安装包，只读挂载 |

## 缓存策略

- HTML、脚本和文档图片返回 `Cache-Control: no-cache`，允许保存缓存，但再次使用前必须向源站验证版本。文档截图使用固定文件名，因此也需要重新验证。
- `/downloads/*` 返回 `Cache-Control: public, max-age=3600`；CC Switch 下载清单由组件通过 `cache: 'no-store'` 和时间参数主动获取。
- 浏览器已保存的旧响应可能仍沿用旧缓存策略，首次访问新版时可能需要强制刷新一次。

## 部署与验证

先在服务器备份主配置：

```bash
sudo cp -p /opt/sub2api/Caddyfile \
  "/opt/sub2api/Caddyfile.bak-$(date -u +%Y%m%dT%H%M%SZ)"
```

将 `docs.caddy` 中的站点块合并到 `/opt/sub2api/Caddyfile`。保留主配置文件本身的 inode，使容器现有的单文件挂载继续生效；不要用整个 `docs.caddy` 覆盖服务器主配置。

合并后执行完整配置校验，成功后再重载：

```bash
docker exec sub2api-caddy caddy validate \
  --config /etc/caddy/Caddyfile --adapter caddyfile && \
docker exec sub2api-caddy caddy reload \
  --config /etc/caddy/Caddyfile --adapter caddyfile
```

确认页面和固定文件名截图均返回 `Cache-Control: no-cache`：

```bash
curl -I https://docs.geekapi.cc/
curl -I https://docs.geekapi.cc/reference/
curl -I https://docs.geekapi.cc/desktop-clients/deepseek-harness-04-api.webp
```
