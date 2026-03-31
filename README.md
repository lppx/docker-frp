# docker-frp

一个面向生产使用的 frp Docker 镜像示例，包含：

- 多阶段构建
- 非 root 运行
- 启动前配置校验
- 健康检查
- `frps` / `frpc` 双模式入口
- `docker compose` 示例
- GitHub Actions 多架构构建工作流

## 本地构建

```bash
docker build -t local/frp:latest .
```

可选地校验下载包：

```bash
docker build \
  --build-arg FRP_VERSION=v0.68.0 \
  --build-arg FRP_SHA256=<sha256> \
  -t local/frp:latest .
```

## 直接运行

运行 `frps`：

```bash
docker run --rm \
  -p 7000:7000 \
  -p 7500:7500 \
  -p 6080:6080 \
  -v "$PWD/examples/frps.toml:/etc/frp/frps.toml:ro" \
  local/frp:latest
```

运行 `frpc`：

```bash
docker run --rm \
  -e FRP_MODE=frpc \
  -e FRP_SERVER_ADDR=127.0.0.1 \
  -e FRP_AUTH_TOKEN=change-me \
  -e FRP_LOCAL_IP=host.docker.internal \
  -e FRP_LOCAL_PORT=22 \
  -e FRP_REMOTE_PORT=6000 \
  -p 7400:7400 \
  --add-host host.docker.internal:host-gateway \
  -v "$PWD/examples/frpc.toml:/etc/frp/frpc.toml:ro" \
  local/frp:latest
```

## Compose

运行 `frps`：

```bash
cp examples/frps.toml ./frps.toml
docker compose -f compose-frps.yml up -d
```

运行 `frpc`：

```bash
cp examples/frpc.toml ./frpc.toml
docker compose -f compose-frpc.yml up -d
```

如果你的 `frpc.toml` 里写的是局域网地址，比如 `192.168.5.31`，容器会直接连接这个地址，不需要额外设置 `host.docker.internal`。

## 环境变量

- `FRP_MODE`: `frps` 或 `frpc`
- `FRP_CONFIG`: 显式指定配置文件路径
- `FRPS_CONFIG`: 显式指定 `frps` 配置文件路径
- `FRPC_CONFIG`: 显式指定 `frpc` 配置文件路径
- `FRP_CONFIG_DIR`: 配置目录，默认 `/etc/frp`
- `FRP_VERIFY_CONFIG`: 默认 `1`，启动前执行 `verify`
- `FRP_HEALTHCHECK_ADDR`: 可选，格式 `host:port`

示例配置见 [examples/frps.toml](examples/frps.toml) 和 [examples/frpc.toml](examples/frpc.toml)。Compose 默认挂载项目根目录下的 `frps.toml` 和 `frpc.toml`。

## GitHub Actions

工作流文件在 `.github/workflows/docker.yml`，会在以下场景构建镜像：

- 推送到 `main` 或 `master`
- 推送 tag `v*` 或 `frp-v*`
- 手动触发 `workflow_dispatch`

默认推送到 GHCR：

- 镜像名：`ghcr.io/<owner>/<repo>`
- 平台：`linux/amd64`、`linux/arm64`

如果是手动触发，可以通过 `frp_version` 输入覆盖 `Dockerfile` 里的默认 `FRP_VERSION`。

## 参考

- frp Configuration File: https://gofrp.org/en/docs/features/common/configure/
- frp Web Interface: https://gofrp.org/en/docs/features/common/ui/
- frp Setup: https://gofrp.org/en/docs/setup/
