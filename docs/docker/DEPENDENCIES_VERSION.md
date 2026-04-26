# FreeSWITCH 依赖包版本说明

## 概述

Ubuntu 22.04 仓库中的某些包版本太低，不满足 FreeSWITCH 的要求，需要从源码编译安装。

## 需要从源码编译的包

### 1. spandsp

| 来源 | 版本 | 状态 |
|------|------|------|
| Ubuntu 22.04 仓库 | 0.0.6 | ❌ 太旧 |
| spandsp master 分支 | 3.0.0 | ✅ 满足要求 |

**编译命令**:
```bash
git clone --depth 1 https://github.com/freeswitch/spandsp.git
cd spandsp
./bootstrap.sh
./configure --prefix=/usr
make -j$(nproc) && make install
```

### 2. sofia-sip

| 来源 | 版本 | 状态 |
|------|------|------|
| Ubuntu 22.04 仓库 | 1.12.11 | ❌ 太旧 |
| sofia-sip v1.13.17 | 1.13.17 | ✅ 满足要求 |

**编译命令**:
```bash
git clone --depth 1 --branch v1.13.17 https://github.com/freeswitch/sofia-sip.git
cd sofia-sip
./bootstrap.sh
./configure --prefix=/usr
make -j$(nproc) && make install
```

### 3. libks2 (mod_verto 需要)

| 来源 | 版本 | 状态 |
|------|------|------|
| Ubuntu 22.04 仓库 | 无 | ❌ 不存在 |
| libks master 分支 | 2.x | ✅ 满足要求 |

**编译命令**:
```bash
git clone --depth 1 https://github.com/signalwire/libks.git
cd libks
cmake -DCMAKE_INSTALL_PREFIX=/usr .
make -j$(nproc) && make install
```

## 可以使用仓库包的包

以下包使用 Ubuntu 22.04 仓库版本即可：

| 包名 | 仓库版本 | 说明 |
|------|---------|------|
| libtool | 2.4.6 | ✅ 满足要求 |
| libtool-bin | 2.4.6 | ✅ 提供 libtoolize |
| libssl-dev | 3.0 | ✅ 满足要求 |
| libopus-dev | 1.3 | ✅ 满足要求 |
| libpq-dev | 14.x | ✅ 满足要求 |
| libsqlite3-dev | 3.37 | ✅ 满足要求 |
| libmariadb-dev | 3.x | ✅ 满足要求 |
| libavcodec-dev | 60.x | ✅ 满足要求 |
| libswresample-dev | 4.x | ✅ 满足要求 |

## Dockerfile 中的配置

```dockerfile
# 1. spandsp 3.0.0 (从源码编译)
RUN cd /tmp && \
    git clone --depth 1 https://github.com/freeswitch/spandsp.git && \
    cd spandsp && \
    ./bootstrap.sh && ./configure --prefix=/usr && \
    make -j$(nproc) && make install && ldconfig && \
    cd / && rm -rf /tmp/spandsp

# 2. sofia-sip 1.13.17 (从源码编译)
RUN cd /tmp && \
    git clone --depth 1 --branch v1.13.17 https://github.com/freeswitch/sofia-sip.git && \
    cd sofia-sip && \
    ./bootstrap.sh && ./configure --prefix=/usr && \
    make -j$(nproc) && make install && ldconfig && \
    cd / && rm -rf /tmp/sofia-sip

# 3. libks2 2.x (从源码编译, mod_verto 需要)
RUN cd /tmp && \
    git clone --depth 1 https://github.com/signalwire/libks.git && \
    cd libks && \
    cmake -DCMAKE_INSTALL_PREFIX=/usr . && \
    make -j$(nproc) && make install && ldconfig && \
    cd / && rm -rf /tmp/libks
```

## 验证安装

```bash
# 验证 spandsp 版本
pkg-config --modversion spandsp
# 输出: 3.0.0

# 验证 sofia-sip 版本
pkg-config --modversion sofia-sip-ua
# 输出: 1.13.17

# 验证 libks2 版本
pkg-config --modversion libks
# 输出: 2.x.x

# 运行 FreeSWITCH configure
./configure
# 应该看到所有检查都通过
```

## 版本要求对照表

| 包 | Ubuntu 22.04 | FreeSWITCH 要求 | 源码版本 |
|---|-------------|----------------|----------|
| spandsp | 0.0.6 | >= 3.0 | 3.0.0 |
| sofia-sip | 1.12.11 | >= 1.13.17 | 1.13.17 |
| libks2 | 无包 | >= 2.0.0 | 2.x (master) |
| libtool | 2.4.6 | >= 1.5.14 | 2.4.6 |
| libssl | 3.0 | >= 1.0.0 | 3.0 |

---

**最后更新**: 2026-04-25
