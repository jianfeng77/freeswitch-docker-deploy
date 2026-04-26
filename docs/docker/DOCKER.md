# Docker 详细使用指南

本目录包含 FreeSWITCH Docker 项目的所有配置文件和详细文档。

## 📄 文档索引

| 文档 | 说明 | 推荐度 |
|------|------|--------|
| [WORKFLOW.md](WORKFLOW.md) | 完整工作流指南 | ⭐⭐⭐⭐⭐ |
| [COMPILE_GUIDE.md](COMPILE_GUIDE.md) | FreeSWITCH 编译指南 | ⭐⭐⭐⭐⭐ |
| [DEPLOY_GUIDE.md](DEPLOY_GUIDE.md) | 部署镜像构建指南 | ⭐⭐⭐⭐⭐ |
| [DOCKER.md](DOCKER.md) | 本文件 - 详细使用指南 | ⭐⭐⭐⭐⭐ |
| [DEPENDENCIES_VERSION.md](DEPENDENCIES_VERSION.md) | 依赖版本说明 | ⭐⭐⭐⭐ |
| [MOD_VERTO.md](MOD_VERTO.md) | mod_verto 模块说明 | ⭐⭐⭐⭐ |
| [MULTIARCH.md](MULTIARCH.md) | 多架构构建 | ⭐⭐⭐⭐ |
| [ARCHITECTURE.md](ARCHITECTURE.md) | 镜像标签规范 | ⭐⭐⭐⭐ |
| [TROUBLESHOOTING.md](TROUBLESHOOTING.md) | 故障排查 | ⭐⭐⭐⭐⭐ |
| [CHINA_MIRRORS.md](CHINA_MIRRORS.md) | Docker 构建加速 | ⭐⭐⭐⭐ |
| [DOMESTIC_MIRRORS.md](DOMESTIC_MIRRORS.md) | 代码下载加速 | ⭐⭐⭐⭐ |
| [FIX_INSTRUCTIONS.md](FIX_INSTRUCTIONS.md) | DNS 修复说明 | ⭐⭐⭐ |
| [DOCKERFILE_FIX.md](DOCKERFILE_FIX.md) | Dockerfile 修复 | ⭐⭐⭐ |
| [REBUILD.md](REBUILD.md) | 重新构建指南 | ⭐⭐⭐ |

## 🎯 快速查找

| 需求 | 推荐文档 |
|------|---------||
| 完整工作流 | [WORKFLOW.md](WORKFLOW.md) |
| FreeSWITCH 编译 | [COMPILE_GUIDE.md](COMPILE_GUIDE.md) |
| 部署镜像构建 | [DEPLOY_GUIDE.md](DEPLOY_GUIDE.md) |
| 安装 Docker | [install-docker.sh](../docker/install-docker.sh) |
| 构建镜像 | `docker.sh build` |
| 多架构支持 | [MULTIARCH.md](MULTIARCH.md) |
| 依赖版本说明 | [DEPENDENCIES_VERSION.md](DEPENDENCIES_VERSION.md) |
| mod_verto 配置 | [MOD_VERTO.md](MOD_VERTO.md) |
| 国内用户优化 | [CHINA_MIRRORS.md](CHINA_MIRRORS.md) |
| 遇到错误 | [TROUBLESHOOTING.md](TROUBLESHOOTING.md) |

## 📁 目录结构

```
docker/                          # Docker 配置目录
├── Dockerfile.build             # 编译环境 Dockerfile
├── Dockerfile.deploy            # 部署环境 Dockerfile
├── docker.sh                    # 主构建脚本
├── install-docker.sh            # Docker 安装脚本
├── download-freeswitch.sh       # FreeSWITCH 下载脚本
├── verify-dockerfile.sh         # Dockerfile 验证脚本
├── fix-docker-dns.sh           # DNS 修复脚本
└── test-multiarch.sh           # 多架构测试脚本

docs/docker/                     # Docker 文档目录
├── COMPILE_GUIDE.md            # FreeSWITCH 编译指南
├── DOCKER.md                   # 本文件
├── DEPENDENCIES_VERSION.md     # 依赖版本说明
├── MOD_VERTO.md                # mod_verto 模块说明
├── MULTIARCH.md                # 多架构指南
├── ARCHITECTURE.md             # 镜像标签
├── TROUBLESHOOTING.md         # 故障排查
├── CHINA_MIRRORS.md           # Docker 加速
├── DOMESTIC_MIRRORS.md        # 代码下载
├── FIX_INSTRUCTIONS.md        # DNS 修复
├── DOCKERFILE_FIX.md          # Dockerfile 修复
├── REBUILD.md                 # 重新构建
├── FIX_LIBTOOL.md             # libtool 修复
├── FIX_SPANDSP.md             # spandsp 修复
└── FIX_COMPOSE_IMAGE_NAME.md  # 镜像命名修复
```

## 🚀 快速开始

```bash
# 1. 安装 Docker
sudo ./docker/install-docker.sh

# 2. 下载代码 (自动选择最快镜像)
./docker/download-freeswitch.sh

# 3. 构建镜像
./docker/docker.sh build

# 4. 启动环境
./docker/docker.sh start-build

# 5. 编译 FreeSWITCH
docker exec -it freeswitch-build bash
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j && ./configure && make -j$(nproc) && make install
```

## 📋 主要命令

```bash
# 构建
./docker/docker.sh build                          # 构建编译镜像
./docker/docker.sh deploy                          # 构建部署镜像
./docker/docker.sh build --platform linux/arm64    # 构建 ARM64

# 容器
./docker/docker.sh start-build                     # 启动编译容器
./docker/docker.sh start-deploy                   # 启动部署容器
./docker/docker.sh stop                            # 停止容器
./docker/docker.sh clean                          # 清理

# 进入
docker exec -it freeswitch-build bash
docker exec -it freeswitch-deploy bash
```

## ⚙️ 特性

- **多架构**: x86_64, ARM64, ARMv7
- **国内加速**: 阿里云 APT/Docker Hub 镜像
- **清晰标签**: 镜像按架构明确标识
- **完整依赖**: 包含所有编译和运行依赖

## 📚 详细文档

### 安装与配置
- **Docker CE 安装**: [install-docker.sh](../docker/install-docker.sh)
- **DNS 问题修复**: [fix-docker-dns.sh](../docker/fix-docker-dns.sh), [FIX_INSTRUCTIONS.md](FIX_INSTRUCTIONS.md)

### 构建与部署
- **构建脚本**: [docker.sh](../docker/docker.sh)
- **多架构支持**: [MULTIARCH.md](MULTIARCH.md)
- **镜像标签**: [ARCHITECTURE.md](ARCHITECTURE.md)
- **重新构建**: [REBUILD.md](REBUILD.md)

### 国内优化
- **APT 源加速**: [CHINA_MIRRORS.md](CHINA_MIRRORS.md)
- **代码下载加速**: [DOMESTIC_MIRRORS.md](DOMESTIC_MIRRORS.md)

### 故障排查
- **常见问题**: [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
- **Dockerfile 修复**: [DOCKERFILE_FIX.md](DOCKERFILE_FIX.md)

---

**相关链接**:
- [项目 README](../README.md)
- [文档索引](../SUMMARY.md)
- [快速上手](../QUICKSTART.md)

**最后更新**: 2026-04-25
