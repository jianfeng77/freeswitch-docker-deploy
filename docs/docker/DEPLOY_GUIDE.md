# 构建干净的部署镜像

## 概述

部署镜像只包含运行 FreeSWITCH 所需的运行时库，**不包含编译工具和源码**，镜像更小、更安全。

## 方案对比

| 方案 | 特点 | 镜像大小 | 构建时间 |
|------|------|---------|---------|
| 直接复制文件 | 手动操作，易出错 | 小 | 快 |
| **多阶段构建** | 自动化，推荐 | 小 | 中等 |
| 从编译镜像复制 | 包含编译工具 | 大 (1-2GB) | 慢 |

## 推荐方案：多阶段构建

### 优势

- ✅ 自动从编译镜像复制已编译的二进制文件
- ✅ 部署镜像只包含运行时依赖
- ✅ 镜像体积小 (通常 200-400MB)
- ✅ 安全性高 (无编译工具、无源码)
- ✅ 构建过程完全自动化

### 构建步骤

#### 1. 确保已构建编译镜像

```bash
cd /home/gyt/work/projects/freeswitch

# 构建编译环境
./docker/docker.sh build
```

#### 2. 在编译容器中编译 FreeSWITCH

```bash
# 启动编译容器
./docker/docker.sh start-build

# 进入容器
docker exec -it freeswitch-build bash

# 编译并安装
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j
./configure
make -j$(nproc)
sudo make install
```

#### 3. 构建部署镜像

```bash
# 使用新的 Dockerfile
docker build -f docker/Dockerfile.deploy.new \
    -t freeswitch-deploy:latest \
    -t freeswitch-deploy:$(date +%Y%m%d) \
    .
```

#### 4. 验证部署镜像

```bash
# 查看镜像大小
docker images | grep freeswitch

# 应该看到：
# freeswitch-deploy:latest  ~300MB
# freeswitch-build:latest   ~2-3GB
```

#### 5. 运行部署容器

```bash
docker run -d \
    --name freeswitch-deploy \
    -p 5060:5060/tcp \
    -p 5060:5060/udp \
    -p 5080:5080/tcp \
    -p 5080:5080/udp \
    -p 8021:8021/tcp \
    -p 16384-32768:16384-32768/udp \
    -v /path/to/config:/etc/freeswitch \
    -v /path/to/logs:/var/log/freeswitch \
    freeswitch-deploy:latest
```

## Dockerfile 说明

### 第一阶段：编译

```dockerfile
FROM freeswitch-build:latest AS builder

RUN cd /home/freeswitch/freeswitch-src && \
    ./bootstrap.sh -j && \
    ./configure && \
    make -j$(nproc) && \
    sudo make install
```

- 使用已构建的编译镜像
- 确保 FreeSWITCH 已编译并安装

### 第二阶段：部署

```dockerfile
FROM ubuntu:22.04

# 只安装运行时依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    libasound2 \
    libsndfile1 \
    ...
    
# 从编译阶段复制 FreeSWITCH
COPY --from=builder /usr/local/freeswitch /usr/local/freeswitch

# 从编译阶段复制源码编译的依赖库
# 这些库在 Ubuntu 22.04 中版本太低或不存在
COPY --from=builder /usr/lib/libspandsp* /usr/lib/
COPY --from=builder /usr/lib/libsofia-sip-ua* /usr/lib/
COPY --from=builder /usr/lib/libks* /usr/lib/
COPY --from=builder /usr/lib/libsignalwire* /usr/lib/
```

- 基于干净的 Ubuntu 22.04
- 只安装运行时需要的库
- 从第一阶段复制已编译的二进制文件

## 镜像对比

### 编译镜像 (freeswitch-build)

- **大小**: ~2-3GB
- **包含**: 所有编译工具、源码、头文件、调试符号
- **用途**: 开发、调试、编译

### 部署镜像 (freeswitch-deploy)

- **大小**: ~300-400MB
- **包含**: 运行时库、FreeSWITCH 二进制文件、配置文件
- **用途**: 生产环境部署

## 优势总结

### 镜像大小对比

```
freeswitch-build:latest   2.5GB  ❌ 太大，不适合部署
freeswitch-deploy:latest  350MB  ✅ 轻量，适合部署
```

### 安全性对比

| 项目 | 编译镜像 | 部署镜像 |
|------|---------|---------|
| 编译工具 | ✅ 有 | ❌ 无 |
| 源码 | ✅ 有 | ❌ 无 |
| 头文件 | ✅ 有 | ❌ 无 |
| 调试符号 | ✅ 有 | ❌ 无 |
| 攻击面 | 大 | 小 |

### 运行时依赖

部署镜像只包含运行时需要的库：

```bash
# 编译镜像包含
gcc, g++, make, cmake, autoconf, automake, libtool, git...

# 部署镜像包含
libasound2, libsndfile1, libopus0, libssl3...

# 源码编译的依赖（从编译镜像复制）
- spandsp 3.0.0 (Ubuntu 22.04 只有 0.0.6)
- sofia-sip 1.13.17 (Ubuntu 22.04 只有 1.12.11)
- libks 2.x (Ubuntu 22.04 无此包)
- signalwire-c (Ubuntu 22.04 无此包)
```

## 使用 docker-compose 部署

创建 `docker-compose.deploy.yml`:

```yaml
version: '3.8'

services:
  freeswitch:
    image: freeswitch-deploy:latest
    container_name: freeswitch
    restart: unless-stopped
    ports:
      - "5060:5060/tcp"
      - "5060:5060/udp"
      - "5080:5080/tcp"
      - "5080:5080/udp"
      - "8021:8021/tcp"
      - "16384-32768:16384-32768/udp"
    volumes:
      - ./config:/etc/freeswitch
      - ./logs:/var/log/freeswitch
      - ./recordings:/var/lib/freeswitch/recordings
    environment:
      - TZ=Asia/Shanghai
    healthcheck:
      test: ["CMD", "fs_cli", "-x", "status"]
      interval: 30s
      timeout: 10s
      retries: 3
```

启动：

```bash
docker-compose -f docker-compose.deploy.yml up -d
```

## 故障排查

### 查看日志

```bash
# 容器日志
docker logs freeswitch-deploy

# 实时日志
docker logs -f freeswitch-deploy

# FreeSWITCH 日志
docker exec -it freeswitch-deploy tail -f /var/log/freeswitch/freeswitch.log
```

### 进入容器

```bash
# 以 freeswitch 用户进入
docker exec -it freeswitch-deploy bash

# 以 root 用户进入 (调试用)
docker exec -u root -it freeswitch-deploy bash
```

### 检查状态

```bash
# 健康检查
docker inspect --format='{{.State.Health.Status}}' freeswitch-deploy

# FreeSWITCH 状态
docker exec freeswitch-deploy fs_cli -x "status"
```

## 优化建议

### 1. 使用更小的基础镜像

可以考虑使用 `ubuntu:22.04-minimal` 或 Alpine Linux，但需要测试兼容性。

### 2. 多架构支持

```bash
# 构建多架构镜像
docker buildx build \
    --platform linux/amd64,linux/arm64 \
    -f docker/Dockerfile.deploy.new \
    -t freeswitch-deploy:latest \
    --push \
    .
```

### 3. 使用 Docker BuildKit 缓存

```bash
# 启用 BuildKit
export DOCKER_BUILDKIT=1

# 构建 (利用缓存)
docker build -f docker/Dockerfile.deploy.new \
    -t freeswitch-deploy:latest \
    .
```

## 相关文档

- [COMPILE_GUIDE.md](COMPILE_GUIDE.md) - 编译指南
- [DOCKER.md](DOCKER.md) - Docker 使用指南
- [DEPENDENCIES_VERSION.md](DEPENDENCIES_VERSION.md) - 依赖版本说明

---

**最后更新**: 2026-04-25
