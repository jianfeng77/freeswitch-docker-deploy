# FreeSWITCH Docker 镜像多架构标签规范

## 概述

FreeSWITCH Docker 项目支持 x86_64 和 ARM64 两种主要架构，镜像标签按照以下规范命名。

## 镜像标签命名规范

### 编译环境镜像

| 镜像标签 | 架构 | 说明 |
|---------|------|------|
| `freeswitch-build:latest` | amd64 (默认) | 最新编译镜像 (x86_64) |
| `freeswitch-build:amd64` | amd64 | x86_64 架构 |
| `freeswitch-build:linux_amd64` | amd64 | 完整平台标识 |
| `freeswitch-build:arm64` | arm64 | ARM64 架构 (如 Apple Silicon, AWS Graviton) |
| `freeswitch-build:linux_arm64` | arm64 | 完整平台标识 |
| `freeswitch-build:armv7` | arm/v7 | ARMv7 架构 (如 Raspberry Pi) |
| `freeswitch-build:linux_arm_v7` | arm/v7 | 完整平台标识 |

### 部署环境镜像

| 镜像标签 | 架构 | 说明 |
|---------|------|------|
| `freeswitch-deploy:latest` | amd64 (默认) | 最新部署镜像 (x86_64) |
| `freeswitch-deploy:amd64` | amd64 | x86_64 架构 |
| `freeswitch-deploy:linux_amd64` | amd64 | 完整平台标识 |
| `freeswitch-deploy:arm64` | arm64 | ARM64 架构 |
| `freeswitch-deploy:linux_arm64` | arm64 | 完整平台标识 |
| `freeswitch-deploy:armv7` | arm/v7 | ARMv7 架构 |
| `freeswitch-deploy:linux_arm_v7` | arm/v7 | 完整平台标识 |

## 使用场景

### 1. 单架构构建

```bash
# 构建 amd64 镜像
./docker/docker.sh build

# 构建 arm64 镜像
./docker/docker.sh build --platform linux/arm64

# 构建 armv7 镜像
./docker/docker.sh build --platform linux/arm/v7
```

构建后会自动生成多个标签:
```
freeswitch-build:latest
freeswitch-build:amd64
freeswitch-build:linux_amd64
```

### 2. 多架构构建

```bash
# 构建所有架构的镜像
./docker/docker.sh build-all --all-platforms
```

会生成所有架构的镜像和标签:
```
freeswitch-build:latest    (默认 amd64)
freeswitch-build:amd64
freeswitch-build:linux_amd64
freeswitch-build:arm64
freeswitch-build:linux_arm64
freeswitch-build:armv7
freeswitch-build:linux_arm_v7
```

## 查看镜像架构

### 方法1: 使用 docker inspect

```bash
# 查看镜像架构
docker inspect freeswitch-build:amd64 | grep Architecture
docker inspect freeswitch-build:arm64 | grep Architecture
```

### 方法2: 使用 docker run

```bash
# 运行并查看架构
docker run --rm freeswitch-build:amd64 uname -m
# 输出: x86_64

docker run --rm freeswitch-build:arm64 uname -m
# 输出: aarch64
```

### 方法3: 使用 docker buildx

```bash
# 查看镜像信息
docker buildx imagetools inspect freeswitch-build:latest
```

## 选择正确的镜像

### 根据硬件选择

| 硬件 | 架构 | 使用的镜像 |
|------|------|-----------|
| Intel/AMD 服务器 | amd64 | `freeswitch-build:amd64` |
| AWS EC2 (Intel) | amd64 | `freeswitch-build:amd64` |
| Apple Silicon Mac | arm64 | `freeswitch-build:arm64` |
| AWS Graviton | arm64 | `freeswitch-build:arm64` |
| Raspberry Pi 4 | arm64 | `freeswitch-build:arm64` |
| Raspberry Pi 3 | arm/v7 | `freeswitch-build:armv7` |
| Orange Pi | arm/v7 | `freeswitch-build:armv7` |

### 根据环境选择

```bash
# Intel/AMD 服务器
docker pull freeswitch-build:amd64

# Apple Silicon Mac 或 ARM 服务器
docker pull freeswitch-build:arm64

# 通用 (自动选择)
docker pull freeswitch-build:latest
```

## 部署示例

### amd64 架构部署

```bash
# 拉取 amd64 镜像
docker pull freeswitch-deploy:amd64

# 运行容器
docker run -d \
  --name freeswitch \
  -p 5060:5060/tcp \
  -p 5060:5060/udp \
  -p 5080:5080/tcp \
  -p 5080:5080/udp \
  -p 8021:8021/tcp \
  -p 16384-32768:16384-32768/udp \
  freeswitch-deploy:amd64
```

### arm64 架构部署

```bash
# 拉取 arm64 镜像
docker pull freeswitch-deploy:arm64

# 运行容器
docker run -d \
  --name freeswitch \
  -p 5060:5060/tcp \
  -p 5060:5060/udp \
  -p 5080:5080/tcp \
  -p 5080:5080/udp \
  -p 8021:8021/tcp \
  -p 16384-32768:16384-32768/udp \
  freeswitch-deploy:arm64
```

## 多架构镜像仓库

### Docker Hub

如果需要将镜像推送到 Docker Hub:

```bash
# 登录
docker login

# 打标签
docker tag freeswitch-build:amd64 yourusername/freeswitch-build:amd64
docker tag freeswitch-build:arm64 yourusername/freeswitch-build:arm64

# 推送
docker push yourusername/freeswitch-build:amd64
docker push yourusername/freeswitch-build:arm64
```

### 使用 Docker Manifest (多架构清单)

```bash
# 创建多架构清单
docker manifest create yourusername/freeswitch-build:latest \
  yourusername/freeswitch-build:amd64 \
  yourusername/freeswitch-build:arm64

# 推送清单
docker manifest push yourusername/freeswitch-build:latest
```

## 最佳实践

### 1. 明确指定架构标签

在生产环境中，明确指定架构标签:

```bash
# ❌ 不推荐
docker pull freeswitch-build:latest  # 可能搞混

# ✅ 推荐
docker pull freeswitch-build:amd64   # 明确指定架构
```

### 2. 在 CI/CD 中区分架构

```yaml
# GitHub Actions 示例
jobs:
  build:
    strategy:
      matrix:
        arch: [amd64, arm64]
    steps:
      - name: Build and push
        run: |
          docker build -t freeswitch:${{ matrix.arch }} .
          docker push freeswitch:${{ matrix.arch }}
```

### 3. 架构特定的配置

某些情况下，不同架构可能需要不同的配置:

```bash
# amd64 特定配置
if [ "$(uname -m)" = "x86_64" ]; then
    export OPTIMIZE="-march=x86-64"
fi

# arm64 特定配置
if [ "$(uname -m)" = "aarch64" ]; then
    export OPTIMIZE="-march=armv8-a"
fi
```

## 故障排查

### 问题1: 镜像架构不匹配

```bash
# 检查主机架构
uname -m

# 检查镜像架构
docker inspect your-image:tag | grep Architecture

# 如果不匹配，拉取正确架构的镜像
docker pull freeswitch-build:amd64   # x86_64 主机
docker pull freeswitch-build:arm64   # ARM64 主机
```

### 问题2: 多架构构建失败

```bash
# 检查 buildx 是否支持
docker buildx version

# 创建新的构建器
docker buildx create --name mybuilder
docker buildx use mybuilder
docker buildx inspect --bootstrap
```

## 总结

### 标签命名规则

1. **架构简称**: `amd64`, `arm64`, `armv7`
2. **完整平台标识**: `linux_amd64`, `linux_arm64`, `linux_arm_v7`
3. **latest**: 默认标签，始终指向 amd64

### 使用建议

| 场景 | 推荐标签 |
|------|---------|
| 开发环境 | `freeswitch-build:latest` |
| 生产环境 | `freeswitch-build:amd64` 或 `freeswitch-build:arm64` |
| 自动化部署 | 根据架构动态选择 |
| 多架构测试 | 使用 `--platform` 参数 |

---

**最后更新**: 2026-04-25
**适用版本**: FreeSWITCH 1.10.x, Docker Buildx
