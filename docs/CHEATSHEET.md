# FreeSWITCH Docker 快速参考卡

## 🚀 5分钟快速开始

```bash
# 1. 安装 Docker
sudo ./docker/install-docker.sh && newgrp docker

# 2. 下载代码
git clone https://github.com/signalwire/freeswitch.git freeswitch-code

# 3. 构建镜像
./docker/docker.sh build

# 4. 启动容器
./docker/docker.sh start-build
docker exec -it freeswitch-build bash

# 5. 编译 FreeSWITCH
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j && ./configure && make -j$(nproc) && sudo make install
```

---

## 📋 常用命令速查

### 构建命令

```bash
./docker/docker.sh build                  # 构建编译环境 (当前架构)
./docker/docker.sh build --platform linux/arm64  # 构建 ARM64
./docker/docker.sh deploy                 # 构建部署环境
./docker/docker.sh build-all              # 构建所有镜像
./docker/docker.sh build-all --all-platforms     # 构建所有架构
```

### 容器管理

```bash
./docker/docker.sh start-build            # 启动编译容器
./docker/docker.sh start-deploy           # 启动部署容器
./docker/docker.sh stop                   # 停止所有容器
./docker/docker.sh clean                  # 清理所有容器和镜像
```

### Docker 命令

```bash
# 进入容器
docker exec -it freeswitch-build bash
docker exec -it freeswitch-deploy bash

# 查看状态
docker ps                                 # 运行中的容器
docker ps -a                              # 所有容器
docker images                             # 所有镜像

# 查看日志
docker logs -f freeswitch-build
docker logs -f freeswitch-deploy

# 停止/删除
docker stop freeswitch-build
docker rm freeswitch-build
```

---

## 🔧 编译 FreeSWITCH

```bash
# 进入容器后
cd /home/freeswitch/freeswitch-src

# 标准编译流程
./bootstrap.sh -j
./configure
make -j$(nproc)          # 使用所有CPU核心
sudo make install        # 需要 root 权限

# 清理编译
make clean
make distclean

# 只编译特定模块
make mod_console
```

---

## 🌐 多架构支持

### 支持的架构

| 架构 | 命令 |
|------|------|
| x86_64 | `./docker/docker.sh build` |
| ARM64 | `./docker/docker.sh build --platform linux/arm64` |
| ARMv7 | `./docker/docker.sh build --platform linux/arm/v7` |
| 全部 | `./docker/docker.sh build-all --all-platforms` |

### 测试架构

```bash
./docker/test-multiarch.sh
```

---

## 📁 目录结构

```
freeswitch/
├── freeswitch-code/          # FreeSWITCH 源代码
├── docker/                   # Docker 配置
│   ├── Dockerfile.build
│   ├── Dockerfile.deploy
│   ├── docker.sh
│   ├── install-docker.sh
│   └── DOCKER.md
├── build-output/             # 编译输出
├── deploy/                   # 部署文件
├── config/                   # 运行时配置
├── logs/                     # 日志
└── docker-compose.yml
```

---

## 🔍 故障排查

### Docker 问题

```bash
# 检查 Docker 状态
systemctl status docker
docker info

# 重新安装 Docker
sudo ./docker/install-docker.sh

# 配置镜像加速器
cat /etc/docker/daemon.json
```

### 编译问题

```bash
# 查看详细错误
make 2>&1 | tee build.log

# 检查依赖
dpkg -l | grep libssl
ldd /usr/local/freeswitch/bin/freeswitch

# 清理重试
make clean && ./bootstrap.sh -j && ./configure && make
```

### 容器问题

```bash
# 查看容器日志
docker logs freeswitch-build

# 检查容器状态
docker inspect freeswitch-build

# 重建容器
./docker/docker.sh clean && ./docker/docker.sh build
```

---

## ⚙️ 配置示例

### Docker 镜像加速

```bash
sudo tee /etc/docker/daemon.json <<-'EOF'
{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com"
  ]
}
EOF
sudo systemctl restart docker
```

### 编译选项

```bash
# 自定义安装路径
./configure --prefix=/opt/freeswitch

# 启用特定模块
./configure --enable-core-odbc-support

# 禁用不需要的模块
./configure --disable-say-en
```

---

## 📊 性能优化

### 编译加速

```bash
# 使用所有核心
make -j$(nproc)

# 指定核心数
make -j4

# 使用 ccache (需要安装)
export USE_CCACHE=1
```

### 磁盘清理

```bash
# 清理 Docker
docker system prune -a

# 清理编译产物
make clean

# 清理未使用的卷
docker volume prune
```

---

## 🔗 有用链接

- **快速上手**: [QUICKSTART.md](QUICKSTART.md)
- **详细文档**: [docker/DOCKER.md](docker/DOCKER.md)
- **多架构指南**: [docker/MULTIARCH.md](docker/MULTIARCH.md)
- **FreeSWITCH 官网**: https://freeswitch.org/
- **FreeSWITCH GitHub**: https://github.com/signalwire/freeswitch

---

## 💡 提示

1. **首次编译**: 可能需要 10-20 分钟
2. **增量编译**: 只需 2-5 分钟
3. **磁盘空间**: 确保至少 10GB 可用空间
4. **内存**: 编译时建议 4GB+ 内存
5. **网络**: 首次构建需要下载依赖,确保网络稳定

---

**快速参考,随时查阅! 📌**
