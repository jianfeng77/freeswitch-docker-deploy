# FreeSWITCH Docker 快速上手指南

> ⏱️ 预计完成时间: 5-10分钟  
> 🎯 目标: 从零开始到成功编译 FreeSWITCH

## 📋 目录

- [前置要求](#前置要求)
- [快速开始 (5步)](#快速开始-5步)
- [详细步骤](#详细步骤)
- [常见问题](#常见问题)
- [下一步](#下一步)

---

## 前置要求

### 系统要求

| 项目 | 最低要求 | 推荐配置 |
|------|---------|---------|
| 操作系统 | Ubuntu 20.04 / Debian 11 | Ubuntu 22.04 |
| 内存 | 4GB | 8GB+ |
| 磁盘 | 10GB | 20GB+ (SSD) |
| CPU | 2核心 | 4核心+ |
| 网络 | 稳定连接 | 高速网络 |

### 权限要求

- root 用户或具有 sudo 权限的用户
- 能够安装软件包
- 能够运行 Docker 命令

---

## 快速开始 (5步)

### ✅ 步骤总览

```
1. 安装 Docker      (1分钟)
2. 下载源代码       (1分钟)
3. 构建镜像         (2分钟)
4. 启动编译环境     (1分钟)
5. 编译 FreeSWITCH  (5-15分钟)
```

### 🚀 一键命令 (复制粘贴即可)

```bash
# 1. 进入项目目录
cd /home/gyt/work/projects/freeswitch

# 2. 安装 Docker (交互式脚本)
sudo ./docker/install-docker.sh
newgrp docker

# 3. 下载源代码 (使用国内镜像源加速)
./docker/download-freeswitch.sh

# 或手动下载 (Gitee 镜像,最快)
# git clone https://gitee.com/mirrors/freeswitch.git freeswitch-code

# 4. 构建编译环境
./docker/docker.sh build

# 5. 启动并进入编译容器
./docker/docker.sh start-build
docker exec -it freeswitch-build bash

# 6. 在容器内编译 FreeSWITCH
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j
./configure
make -j$(nproc)
sudo make install  # 需要 root 权限
```

---

## 详细步骤

### 第一步: 安装 Docker CE

**方法1: 使用一键安装脚本 (推荐)**

```bash
cd /home/gyt/work/projects/freeswitch
sudo ./docker/install-docker.sh
```

脚本会自动:
- ✅ 检测系统版本
- ✅ 选择最优镜像源 (阿里云/官方)
- ✅ 安装 Docker CE 和插件
- ✅ 配置镜像加速器
- ✅ 设置用户权限
- ✅ 验证安装

**方法2: 手动安装**

```bash
# 使用阿里云镜像源
curl -fsSL https://mirrors.aliyun.com/docker-ce/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://mirrors.aliyun.com/docker-ce/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 添加用户到 docker 组
sudo usermod -aG docker $USER
newgrp docker
```

**验证安装:**

```bash
docker --version
docker buildx version
docker compose version
docker run --rm hello-world
```

### 第二步: 下载 FreeSWITCH 源代码

```bash
cd /home/gyt/work/projects/freeswitch

# 克隆最新代码
git clone https://github.com/signalwire/freeswitch.git freeswitch-code

# 或使用稳定版本 (推荐生产环境)
git clone https://github.com/signalwire/freeswitch.git freeswitch-code
cd freeswitch-code
git tag -l                    # 查看所有版本
git checkout v1.10.12         # 选择稳定版本
cd ..
```

**验证下载:**

```bash
ls freeswitch-code/
# 应该看到: src/, libs/, bootstrap.sh, configure.ac 等文件
```

### 第三步: 构建 Docker 镜像

```bash
cd /home/gyt/work/projects/freeswitch

# 构建编译环境镜像
./docker/docker.sh build

# 如果需要为特定架构构建
./docker/docker.sh build --platform linux/arm64
```

**构建过程:**
1. 拉取 Ubuntu 22.04 基础镜像
2. 安装编译工具和依赖库
3. 配置环境和用户
4. 构建完成

**预计时间:** 2-5分钟 (取决于网络速度)

### 第四步: 启动编译环境

```bash
# 启动编译容器 (后台运行)
./docker/docker.sh start-build

# 查看容器状态
docker ps

# 进入容器
docker exec -it freeswitch-build bash
```

**容器内环境:**
- 工作目录: `/home/freeswitch/freeswitch-src`
- 已挂载: 源代码、编译输出、缓存
- 已安装: 所有编译工具和依赖

### 第五步: 编译 FreeSWITCH

在容器内执行:

```bash
# 进入源代码目录
cd /home/freeswitch/freeswitch-src

# 1. 初始化构建系统
./bootstrap.sh -j

# 2. 配置编译选项
./configure

# 自定义配置 (可选)
# ./configure --prefix=/usr/local/freeswitch --enable-core-odbc-support

# 3. 编译 (使用所有CPU核心)
make -j$(nproc)

# 4. 安装 (需要 root 权限)
sudo make install

# 5. 安装声音文件 (可选)
sudo make cd-sounds-install
sudo make cd-moh-install
```

**编译输出:**
- 编译结果自动同步到宿主机的 `build-output/` 目录
- 可以在宿主机查看: `ls build-output/`

**预计时间:**
- 首次编译: 10-20分钟
- 增量编译: 2-5分钟

---

## 常见问题

### Q1: Docker 安装失败?

**问题:** 无法连接到 Docker 仓库

**解决:**
```bash
# 检查网络
ping mirrors.aliyun.com

# 手动配置 DNS
echo "nameserver 8.8.8.8" | sudo tee /etc/resolv.conf

# 使用备用安装方法
sudo apt-get install docker.io
```

### Q2: git clone 速度慢?

**问题:** GitHub 访问慢

**解决:**
```bash
# 使用镜像加速
git clone https://hub.fastgit.org/signalwire/freeswitch.git freeswitch-code

# 或配置 Git 代理
git config --global http.proxy http://127.0.0.1:7890
```

### Q3: 编译时内存不足?

**问题:** `make` 过程中出现 OOM

**解决:**
```bash
# 减少并行编译的核心数
make -j2          # 只用2个核心
make -j1          # 单核心编译

# 增加 swap 空间
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

### Q4: 容器无法启动?

**问题:** `docker exec` 失败

**解决:**
```bash
# 检查容器状态
docker ps -a

# 查看容器日志
docker logs freeswitch-build

# 重新启动容器
./docker/docker.sh stop
./docker/docker.sh start-build

# 完全重建
./docker/docker.sh clean
./docker/docker.sh build
```

### Q5: 编译错误?

**问题:** `configure` 或 `make` 报错

**解决:**
```bash
# 查看完整错误信息
make 2>&1 | tee build.log

# 清理重新编译
make clean
./bootstrap.sh -j
./configure
make -j$(nproc)

# 检查依赖
dpkg -l | grep libssl
```

---

## 下一步

编译成功后,你可以:

### 1. 测试 FreeSWITCH

```bash
# 在编译容器内
/usr/local/freeswitch/bin/freeswitch -nonat

# 或使用 fs_cli
/usr/local/freeswitch/bin/fs_cli
```

### 2. 构建部署镜像

```bash
# 退出编译容器
exit

# 构建部署环境镜像
./docker/docker.sh deploy

# 启动部署环境
./docker/docker.sh start-deploy
```

### 3. 深入学习

- 📖 [完整文档](docker/DOCKER.md) - 详细说明和配置
- 🌐 [多架构支持](docker/MULTIARCH.md) - ARM/x86 跨平台编译
- 🔧 [故障排查](docker/TROUBLESHOOTING.md) - 常见问题解决

### 4. 自定义配置

```bash
# 修改 FreeSWITCH 配置
vim freeswitch-code/conf/autoload_configs/modules.conf.xml

# 重新编译
make && make install
```

---

## 帮助与支持

### 文档索引

| 文档 | 说明 |
|------|------|
| [README.md](../README.md) | 项目概述和快速开始 |
| [docker/DOCKER.md](docker/DOCKER.md) | Docker 详细使用指南 |
| [docker/MULTIARCH.md](docker/MULTIARCH.md) | 多架构构建指南 |

### 获取帮助

```bash
# 查看所有命令
./docker/docker.sh help

# 查看容器状态
docker ps -a

# 查看日志
docker logs freeswitch-build
docker logs freeswitch-deploy
```

---

**祝你使用愉快! 🎉**

如有问题,请查看文档或提交 Issue。
