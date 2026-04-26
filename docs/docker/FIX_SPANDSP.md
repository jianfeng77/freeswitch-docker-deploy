# spandsp 版本问题修复

## 问题

```
checking for spandsp >= 3.0... 
configure: error: no usable spandsp; please install spandsp3 devel package
```

## 原因

- Ubuntu 22.04 仓库：`libspandsp-dev 0.0.6` ❌
- FreeSWITCH 要求：`spandsp >= 3.0` ✅
- spandsp master 分支：`3.0.0` ✅

## 修复方案

在 Dockerfile.build 中从源码编译 spandsp 3.0.0 (master 分支)：

```dockerfile
# 编译安装 spandsp 3.0.0 (Ubuntu 仓库版本 0.0.6 太低)
RUN apt-get update && apt-get install -y --no-install-recommends \
    autoconf automake libtool libtool-bin \
    && cd /tmp \
    && git clone --depth 1 https://github.com/freeswitch/spandsp.git \
    && cd spandsp \
    && ./bootstrap.sh && ./configure --prefix=/usr \
    && make -j$(nproc) && make install && ldconfig \
    && cd / && rm -rf /tmp/spandsp
```

**注意**: spandsp 的 master 分支就是 3.0.0 版本。

## 验证

```bash
# 重新构建镜像
./docker/docker.sh build

# 启动容器
./docker/docker.sh start-build

# 验证版本
docker exec -it freeswitch-build bash
pkg-config --modversion spandsp
# 输出: 3.0.0 ✅
```

---

**修复日期**: 2026-04-25
