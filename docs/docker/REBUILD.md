# FreeSWITCH 编译问题 - 重新构建指南

## 问题描述

```
build-requirements: libtool not found.
You need libtool version 1.5.14 or newer to build FreeSWITCH from source.
```

## 原因分析

镜像使用的是**旧的 Dockerfile 构建的**,没有包含最新的依赖包。

## 解决方案

### 方法1: 完整重新构建 (推荐)

```bash
cd /home/gyt/work/projects/freeswitch

# 1. 停止并删除旧容器
docker stop freeswitch-build 2>/dev/null || true
docker rm freeswitch-build 2>/dev/null || true

# 2. 删除旧镜像
docker rmi freeswitch-build:latest 2>/dev/null || true

# 3. 清理构建缓存
docker builder prune -f

# 4. 重新构建镜像 (使用阿里云源,速度快!)
docker build -f docker/Dockerfile.build \
  -t freeswitch-build:latest \
  --progress=plain \
  .

# 5. 启动新容器
docker run -it --name freeswitch-build \
  -v $(pwd)/freeswitch-code:/home/freeswitch/freeswitch-src \
  -v $(pwd)/build-output:/home/freeswitch/build-output \
  freeswitch-build:latest bash
```

### 方法2: 使用构建脚本

```bash
cd /home/gyt/work/projects/freeswitch

# 1. 清理
./docker/docker.sh clean

# 2. 重新构建
./docker/docker.sh build

# 3. 启动
./docker/docker.sh start-build

# 4. 进入容器
docker exec -it freeswitch-build bash

# 5. 重新编译
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j
./configure
make -j$(nproc)
make install
```

### 方法3: 手动安装缺失的包

如果在容器内发现缺少某个包,可以手动安装:

```bash
# 进入容器
docker exec -it freeswitch-build bash

# 安装缺失的包
apt-get update
apt-get install -y libtool

# 继续编译
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j
./configure
make -j$(nproc)
make install
```

## Dockerfile 中包含的依赖

确保 Dockerfile.build 包含以下包:

```dockerfile
# 基础构建工具
build-essential \
cmake \
autoconf \
automake \
libtool \
pkg-config \
git \
subversion \
```

## 编译命令

在容器内执行:

```bash
cd /home/freeswitch/freeswitch-src

# 1. 初始化构建环境
./bootstrap.sh -j

# 2. 配置
./configure

# 3. 编译 (使用所有CPU核心)
make -j$(nproc)

# 4. 安装
make install

# 5. 安装声音文件 (可选)
make cd-sounds-install
make cd-moh-install
```

## 验证

### 检查 libtool 是否安装

```bash
# 在容器内
dpkg -l | grep libtool

# 或
libtool --version
```

### 重新运行 bootstrap

```bash
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j
```

应该看到:
```
build-requirements: autoconf version 2.71 (ok)
build-requirements: automake version 1.16.5 (ok)
build-requirements: aclocal version 1.16.5 (ok)
build-requirements: libtool version 2.4.6 (ok)  # ← 应该显示 ok
```

## 常见问题

### 问题1: apt-get 速度慢

容器内使用阿里云源,应该很快。如果仍然慢,可以手动配置:

```bash
sed -i 's/archive.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list
apt-get update
apt-get install -y libtool
```

### 问题2: 网络问题

如果容器内无法访问网络:

```bash
# 检查 DNS
cat /etc/resolv.conf

# 测试网络
ping -c 3 baidu.com

# 如果网络有问题,重启容器
docker restart freeswitch-build
```

### 问题3: 磁盘空间不足

```bash
# 检查磁盘空间
df -h

# 清理 Docker 缓存
docker system prune -a
```

## 完整流程

```bash
# 1. 进入项目目录
cd /home/gyt/work/projects/freeswitch

# 2. 清理旧容器和镜像
docker stop freeswitch-build 2>/dev/null || true
docker rm freeswitch-build 2>/dev/null || true
docker rmi freeswitch-build:latest 2>/dev/null || true

# 3. 重新构建镜像
docker build -f docker/Dockerfile.build -t freeswitch-build:latest .

# 4. 启动新容器
docker run -it --name freeswitch-build \
  -v $(pwd)/freeswitch-code:/home/freeswitch/freeswitch-src \
  -v $(pwd)/build-output:/home/freeswitch/build-output \
  freeswitch-build:latest bash

# 5. 在容器内编译
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j && ./configure && make -j$(nproc) && make install
```

## 需要帮助?

查看日志:
```bash
docker logs freeswitch-build
```

查看详细错误:
```bash
docker exec -it freeswitch-build bash
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j
```
