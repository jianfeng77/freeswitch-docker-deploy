# FreeSWITCH Docker 项目

使用 Docker 编译、调试和部署 FreeSWITCH 的完整解决方案。

## 🚀 快速开始 (5分钟)

### 前置要求

- Ubuntu 20.04/22.04 或 Debian 11+
- 至少 4GB 内存 (推荐 8GB+)
- 至少 10GB 磁盘空间
- root 或 sudo 权限

### 一键安装

```bash
cd /home/gyt/work/projects/freeswitch

# 1. 安装 Docker (自动配置阿里云源)
sudo ./docker/install-docker.sh
newgrp docker

# 2. 下载 FreeSWITCH 代码 (自动选择最快镜像)
./docker/download-freeswitch.sh

# 3. 构建 Docker 镜像
./docker/docker.sh build

# 4. 启动编译环境
./docker/docker.sh start-build

# 5. 进入容器编译
docker exec -it freeswitch-build bash
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j && ./configure && make -j$(nproc) && sudo make install
```

## 📚 文档导航

| 需求 | 文档 |
|------|------|
| 首次使用 | [docs/SUMMARY.md](docs/SUMMARY.md) |
| 快速上手 | [docs/QUICKSTART.md](docs/QUICKSTART.md) |
| 命令速查 | [docs/CHEATSHEET.md](docs/CHEATSHEET.md) |
| Docker 指南 | [docs/docker/DOCKER.md](docs/docker/DOCKER.md) |
| 多架构支持 | [docs/docker/MULTIARCH.md](docs/docker/MULTIARCH.md) |
| 故障排查 | [docs/docker/TROUBLESHOOTING.md](docs/docker/TROUBLESHOOTING.md) |
| 国内用户 | [docs/README_CN.md](docs/README_CN.md) |

## 📁 项目结构

```
freeswitch/
├── freeswitch-code/          # FreeSWITCH 源代码
├── docker/                   # Docker 配置 (脚本和Dockerfile)
│   ├── Dockerfile.build      # 编译环境
│   ├── Dockerfile.deploy    # 部署环境
│   └── docker.sh            # 构建脚本
├── docs/                     # 📚 文档目录
│   ├── SUMMARY.md           # 文档索引
│   ├── QUICKSTART.md        # 快速上手
│   ├── README_CN.md         # 国内用户指南
│   ├── CHEATSHEET.md        # 命令速查
│   ├── CHECKLIST.md         # 入门检查
│   └── docker/              # Docker 相关文档
│       ├── DOCKER.md        # Docker 入口
│       ├── MULTIARCH.md     # 多架构支持
│       ├── ARCHITECTURE.md  # 镜像标签
│       ├── TROUBLESHOOTING.md  # 故障排查
│       ├── CHINA_MIRRORS.md # Docker 加速
│       └── ...
├── build-output/            # 编译输出
└── config/                  # 运行时配置
```

## ⚙️ 技术特性

- **多架构支持**: x86_64, ARM64, ARMv7
- **国内加速**: 阿里云 APT/Docker Hub 镜像
- **清晰标签**: 镜像按架构明确标识
- **完整依赖**: 包含所有编译和运行依赖

## 📊 支持的架构

| 架构 | 镜像标签 | 适用场景 |
|------|---------|---------|
| x86_64 | `freeswitch-*:amd64` | Intel/AMD 服务器 |
| ARM64 | `freeswitch-*:arm64` | Apple Silicon, AWS Graviton |
| ARMv7 | `freeswitch-*:armv7` | Raspberry Pi |

## 🔧 常用命令

```bash
# 构建
./docker/docker.sh build                          # 构建编译镜像
./docker/docker.sh deploy                          # 构建部署镜像
./docker/docker.sh build --platform linux/arm64    # 构建 ARM64

# 容器
./docker/docker.sh start-build                     # 启动编译容器
./docker/docker.sh start-deploy                    # 启动部署容器
./docker/docker.sh stop                           # 停止容器

# 进入容器
docker exec -it freeswitch-build bash
docker exec -it freeswitch-deploy bash
```

## 💡 提示

1. **国内用户**: 优先使用 [docs/README_CN.md](docs/README_CN.md) 优化速度
2. **首次构建**: 建议使用 [docs/QUICKSTART.md](docs/QUICKSTART.md)
3. **遇到问题**: 查看 [docs/docker/TROUBLESHOOTING.md](docs/docker/TROUBLESHOOTING.md)
4. **架构选择**: 生产环境明确指定架构标签

## 🔗 相关链接

- [FreeSWITCH 官网](https://freeswitch.org/)
- [FreeSWITCH GitHub](https://github.com/signalwire/freeswitch)
- [Gitee 镜像](https://gitee.com/mirrors/freeswitch)
- [Docker 文档](https://docs.docker.com/)

## 📝 贡献

欢迎提交 Issue 和 PR 来改进项目!

---
**最后更新**: 2026-04-25
