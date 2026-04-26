# FreeSWITCH Docker 编译指南

## 概述

本指南说明如何在 Docker 容器中编译和安装 FreeSWITCH。

**环境说明**：
- 默认以 `freeswitch` 用户进入容器
- 编译在容器内执行
- 安装时需要 root 权限（使用 `sudo`）
- FreeSWITCH 安装到 `/usr/local/freeswitch`

## 前置条件

- Docker 已安装并配置国内镜像源
- FreeSWITCH 源码已下载到 `freeswitch-code` 目录

## 快速编译

### 1. 启动编译容器（宿主机执行）

```bash
cd /home/gyt/work/projects/freeswitch
./docker/docker.sh start-build
```

### 2. 进入容器

```bash
docker exec -it freeswitch-build bash
```

> **注意**：以下步骤都在容器内执行

### 3. 编译 FreeSWITCH

```bash
cd /home/freeswitch/freeswitch-src

# 生成配置文件
./bootstrap.sh -j

# 配置编译选项
./configure

# 编译
make -j$(nproc)
```

### 4. 安装 FreeSWITCH

```bash
# 在容器内执行（需要 root 权限）
sudo make install
```

## 安装位置

FreeSWITCH 安装到系统目录：

```
/usr/local/freeswitch/
├── bin/          # 可执行文件
├── conf/         # 配置文件
├── db/           # 数据库文件
├── htdocs/       # Web 文件
├── include/      # 头文件
├── lib/          # 库文件
├── log/          # 日志文件
├── mod/          # 模块文件
├── run/          # 运行时文件
├── scripts/      # 脚本文件
└── sounds/       # 声音文件
```

## 验证安装

> 在容器内执行

```bash
# 启动 FreeSWITCH
/usr/local/freeswitch/bin/freeswitch -nonat

# 或者前台运行
/usr/local/freeswitch/bin/freeswitch -foreground
```

## 常见问题

### 权限问题

容器默认以 `freeswitch` 用户登录，安装到系统目录需要 root 权限：

```bash
# 在容器内执行
sudo make install
```

### 依赖冲突

Dockerfile 已从源码编译以下依赖，**不要**安装 Ubuntu 仓库版本：

| 依赖 | Ubuntu 版本 | 源码版本 | 说明 |
|------|-------------|----------|------|
| spandsp | 0.0.6 | 3.0.0 | FreeSWITCH 需要 >= 3.0 |
| sofia-sip | 1.12.11 | 1.13.17 | FreeSWITCH 需要 >= 1.13.17 |
| libks | 无包 | 2.x (master) | mod_verto 需要 |
| signalwire-c | 无包 | master | mod_signalwire 需要 |

### mod_verto 模块

mod_verto 需要以下依赖，已在 Dockerfile 中配置：

| 依赖 | 状态 |
|------|------|
| flite1-dev | ✅ apt 安装 |
| libmongoc-dev | ✅ apt 安装 |
| libmemcached-dev | ✅ apt 安装 |
| libks2 | ✅ 源码编译 |
| v8 | ❌ 无兼容包 |

如果遇到 v8 相关错误，需要禁用 mod_verto：

```bash
sed -i 's/^mod_verto/#mod_verto/' modules.conf
```

## Dockerfile 中的依赖编译

### spandsp 3.0.0

```dockerfile
RUN cd /tmp && \
    git clone --depth 1 https://github.com/freeswitch/spandsp.git && \
    cd spandsp && \
    ./bootstrap.sh && \
    ./configure CFLAGS="-g -ggdb" --with-pic --prefix=/usr && \
    make -j$(nproc) && make install && ldconfig && \
    cd / && rm -rf /tmp/spandsp
```

### sofia-sip 1.13.17

```dockerfile
RUN cd /tmp && \
    git clone --depth 1 --branch v1.13.17 https://github.com/freeswitch/sofia-sip.git && \
    cd sofia-sip && \
    ./bootstrap.sh && \
    ./configure CFLAGS="-g -ggdb" --with-pic --with-glib=no \
        --without-doxygen --disable-stun --prefix=/usr && \
    make -j$(nproc) && make install && ldconfig && \
    cd / && rm -rf /tmp/sofia-sip
```

### libks 2.x

```dockerfile
# 步骤1: 安装依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    libssl-dev libuv1-dev

# 步骤2: 克隆源码 (完整克隆，避免 git describe 失败)
RUN cd /tmp && \
    git clone https://github.com/signalwire/libks.git

# 步骤3: 编译
RUN cd /tmp/libks && \
    cmake -DCMAKE_INSTALL_PREFIX=/usr . && \
    make -j$(nproc)

# 步骤4: 安装
RUN cd /tmp/libks && \
    make install && ldconfig
```

### signalwire-c

```dockerfile
RUN cd /tmp && \
    git clone --depth 1 https://github.com/signalwire/signalwire-c.git && \
    cd signalwire-c && \
    PKG_CONFIG_PATH=/usr/lib/pkgconfig cmake -DCMAKE_INSTALL_PREFIX=/usr . && \
    make -j$(nproc) && make install && ldconfig && \
    cd / && rm -rf /tmp/signalwire-c
```

## 编译优化

> 以下命令均在容器内执行

### 使用多核编译

```bash
make -j$(nproc)  # 使用所有 CPU 核心
make -j4         # 使用 4 个核心
```

### 清理编译

```bash
make clean       # 清理编译文件
make distclean   # 清理所有生成文件
```

### 只编译特定模块

```bash
make mod_sofia   # 只编译 mod_sofia
```

## 调试模式

如果需要调试符号，Dockerfile 中的依赖已配置调试选项：

```dockerfile
CFLAGS="-g -ggdb"  # 包含调试符号
--with-pic         # 位置无关代码
```

FreeSWITCH 编译时也可以添加调试选项：

```bash
./configure --enable-core-pgsql-support --enable-zrtp
```

## 相关文档

- [DEPENDENCIES_VERSION.md](DEPENDENCIES_VERSION.md) - 依赖版本详细说明
- [MOD_VERTO.md](MOD_VERTO.md) - mod_verto 模块说明
- [FIX_LIBTOOL.md](FIX_LIBTOOL.md) - libtool 检测问题修复
- [FIX_SPANDSP.md](FIX_SPANDSP.md) - spandsp 版本问题修复

---

**最后更新**: 2026-04-25
