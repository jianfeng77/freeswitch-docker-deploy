# FreeSWITCH 多架构构建指南

## 支持的架构

| 架构 | 平台标识 | 适用场景 |
|------|---------|---------|
| x86_64 | `linux/amd64` | Intel/AMD 服务器、桌面电脑 (默认) |
| ARM 64位 | `linux/arm64` | Apple Silicon、AWS Graviton、ARM服务器 |
| ARM 32位 | `linux/arm/v7` | Raspberry Pi、嵌入式设备 |

## 快速开始

### 1. 构建当前架构镜像 (推荐)

```bash
# 自动检测当前机器架构并构建
./docker/docker.sh build
./docker/docker.sh deploy
```

### 2. 构建指定架构镜像

```bash
# 构建 ARM64 架构
./docker/docker.sh build --platform linux/arm64
./docker/docker.sh deploy --platform linux/arm64

# 构建 ARM v7 架构
./docker/docker.sh build --platform linux/arm/v7
./docker/docker.sh deploy --platform linux/arm/v7
```

### 3. 构建所有架构镜像

```bash
# 使用 Docker Buildx 构建多架构镜像
./docker/docker.sh build-all --all-platforms
```

**注意**: 构建所有架构需要:
- Docker Buildx 插件
- QEMU 模拟器 (用于交叉编译)
- Docker Registry (用于推送多架构镜像)

## 环境要求

### 安装 Docker

**快速安装 (推荐)**:

使用我们提供的一键安装脚本,自动完成所有配置:

```bash
cd /home/gyt/work/projects/freeswitch
sudo ./docker/install-docker.sh
```

该脚本会:
- ✅ 自动选择阿里云或官方源
- ✅ 安装 Docker CE 和所有插件
- ✅ 配置镜像加速器
- ✅ 配置用户权限
- ✅ 验证安装

**手动安装**:

**方法1: 安装 Docker CE (强烈推荐)**

Docker CE (Community Edition) 是 Docker 官方维护的社区版,版本最新,功能完整。

**使用阿里云镜像源 (推荐国内用户)**:

```bash
# 1. 卸载旧版本 (如果有)
sudo apt-get remove -y docker docker-engine docker.io containerd runc

# 2. 安装依赖
sudo apt-get update
sudo apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# 3. 添加 Docker 官方 GPG 密钥 (使用阿里云镜像)
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://mirrors.aliyun.com/docker-ce/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# 4. 设置 Docker 仓库 (使用阿里云镜像源)
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://mirrors.aliyun.com/docker-ce/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 5. 安装 Docker CE 和插件
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 6. 验证安装
docker --version
docker buildx version
docker compose version
```

**使用 Docker 官方源 (海外用户)**:

```bash
# 1. 卸载旧版本 (如果有)
sudo apt-get remove -y docker docker-engine docker.io containerd runc

# 2. 安装依赖
sudo apt-get update
sudo apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# 3. 添加 Docker 官方 GPG 密钥
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# 4. 设置 Docker 仓库
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 5. 安装 Docker CE 和插件
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 6. 验证安装
docker --version
docker buildx version
docker compose version
```

**方法2: 安装 Docker.io (不推荐)**

Docker.io 是 Ubuntu 官方仓库中的版本,通常较旧,可能缺少新特性。

```bash
# 仅作为备选方案
sudo apt-get update
sudo apt-get install -y docker.io docker-buildx

# 注意: docker.io 版本可能较旧,不支持某些新特性
# 强烈建议使用上面的 Docker CE 安装方法
```

**安装后配置**:

```bash
# 将当前用户添加到 docker 组 (避免每次使用 sudo)
sudo usermod -aG docker $USER

# 重新登录或运行以下命令使配置生效
newgrp docker

# 启动并启用 Docker 服务
sudo systemctl enable docker
sudo systemctl start docker

# 验证 Docker 是否正常运行
docker run --rm hello-world
```

**配置 Docker 镜像加速器 (强烈推荐)**:

使用国内镜像源可以大幅提升拉取镜像的速度:

```bash
# 创建或编辑 Docker daemon 配置文件
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json <<-'EOF'
{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com",
    "https://mirror.baidubce.com"
  ],
  "builder": {
    "gc": {
      "enabled": true,
      "defaultKeepStorage": "20GB"
    }
  }
}
EOF

# 重启 Docker 服务
sudo systemctl daemon-reload
sudo systemctl restart docker

# 验证配置
docker info | grep -A 10 "Registry Mirrors"
```

常用国内镜像源:
- 中科大: `https://docker.mirrors.ustc.edu.cn`
- 网易: `https://hub-mirror.c.163.com`
- 百度: `https://mirror.baidubce.com`
- 腾讯云: `https://mirror.ccs.tencentyun.com`

### Docker.io vs Docker CE 对比

| 特性 | docker.io (Ubuntu仓库) | docker-ce (Docker官方) |
|------|----------------------|----------------------|
| **版本** | 较旧 (20.10.x) | 最新 (24.0.x+) |
| **更新频率** | 慢 | 快 |
| **Buildx** | 需单独安装 | 内置插件 |
| **Compose V2** | 需单独安装 | 内置插件 |
| **多架构构建** | ⚠️ 功能有限 | ✅ 完整支持 |
| **官方支持** | ❌ | ✅ |
| **推荐度** | ⭐⭐ | ⭐⭐⭐⭐ |

**为什么推荐 Docker CE?**

1. **最新版本**: 包含所有新特性和 bug 修复
2. **内置插件**: Buildx 和 Compose 直接集成
3. **多架构支持**: 完整的多架构构建能力
4. **官方维护**: 问题修复及时,文档完善
5. **性能更好**: 新版本的性能优化

### 安装 Docker Buildx (如果未包含)

```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install docker-buildx

# 启用 Buildx
docker buildx create --use
```

### 安装 QEMU (交叉编译支持)

```bash
# 安装 QEMU 模拟器
docker run --rm --privileged multiarch/qemu-user-static --reset -p yes

# 或者使用 Docker Desktop (已内置)
```

## 使用 Docker Compose

### 指定架构构建

```bash
# 通过环境变量指定架构
BUILDPLATFORM=linux/arm64 \
TARGETPLATFORM=linux/arm64 \
TARGETARCH=arm64 \
docker-compose build

# 或者使用 .env 文件
cat > .env << EOF
BUILDPLATFORM=linux/arm64
TARGETPLATFORM=linux/arm64
TARGETARCH=arm64
EOF

docker-compose build
```

## 验证架构

### 查看镜像架构

```bash
# 查看本地镜像架构
docker inspect freeswitch-build:latest | grep Architecture

# 或使用 buildx
docker buildx imagetools inspect freeswitch-build:latest
```

### 在容器中验证

```bash
# 进入容器查看架构
docker run --rm freeswitch-build:latest uname -m

# 预期输出:
# x86_64  (amd64)
# aarch64 (arm64)
# armv7l  (arm/v7)
```

## 性能优化

### 1. 使用 BuildKit 缓存

```bash
# 启用 BuildKit
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# 构建时使用缓存
docker build --cache-from freeswitch-build:latest -f docker/Dockerfile.build .
```

### 2. 多阶段构建优化

Dockerfile 已优化为多阶段构建，减少最终镜像大小:
- 编译阶段: 包含所有开发工具
- 部署阶段: 仅包含运行时依赖

### 3. 并行构建

```bash
# 使用 buildx 并行构建多个架构
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t freeswitch-build:latest \
  -f docker/Dockerfile.build \
  .
```

## 故障排查

### 问题1: 交叉编译失败

**症状**: 构建 arm64 时在 x86 机器上失败

**解决**:
```bash
# 安装 QEMU 模拟器
docker run --rm --privileged multiarch/qemu-user-static --reset -p yes

# 验证 QEMU 是否工作
docker run --rm --platform linux/arm64 ubuntu:22.04 uname -m
# 应输出: aarch64
```

### 问题2: Buildx 不可用

**症状**: `docker buildx` 命令找不到

**解决**:
```bash
# 安装 Buildx
curl -LO https://github.com/docker/buildx/releases/download/v0.12.0/buildx-v0.12.0.linux-amd64
chmod +x buildx-v0.12.0.linux-amd64
mkdir -p ~/.docker/cli-plugins
mv buildx-v0.12.0.linux-amd64 ~/.docker/cli-plugins/docker-buildx

# 验证安装
docker buildx version
```

### 问题3: 内存不足

**症状**: 编译时 OOM (Out of Memory)

**解决**:
```bash
# 增加 Docker 内存限制 (Docker Desktop)
# 或通过命令行限制
docker build --memory=4g -f docker/Dockerfile.build .
```

## 发布多架构镜像

### 推送到 Docker Hub

```bash
# 登录 Docker Hub
docker login

# 构建并推送多架构镜像
docker buildx build \
  --platform linux/amd64,linux/arm64,linux/arm/v7 \
  -t yourusername/freeswitch-build:latest \
  -t yourusername/freeswitch-build:v1.0 \
  -f docker/Dockerfile.build \
  --push \
  .
```

### 推送到私有 Registry

```bash
# 构建并推送到私有仓库
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t registry.example.com/freeswitch-build:latest \
  -f docker/Dockerfile.build \
  --push \
  .
```

## 最佳实践

1. **开发阶段**: 使用当前机器架构，快速迭代
2. **测试阶段**: 在目标架构上测试，或使用 QEMU 模拟
3. **生产部署**: 构建所有目标架构的镜像
4. **CI/CD**: 使用 GitHub Actions 或 GitLab CI 自动构建多架构镜像
5. **镜像标签**: 使用架构后缀区分不同版本
   - `freeswitch-build:latest` - 当前架构
   - `freeswitch-build:linux_amd64` - x86_64
   - `freeswitch-build:linux_arm64` - ARM 64位

## 相关链接

- [Docker Buildx 文档](https://docs.docker.com/buildx/working-with-buildx/)
- [Docker 多架构支持](https://docs.docker.com/desktop/multi-arch/)
- [QEMU User Static](https://github.com/multiarch/qemu-user-static)
- [FreeSWITCH 官方文档](https://freeswitch.org/confluence/)
