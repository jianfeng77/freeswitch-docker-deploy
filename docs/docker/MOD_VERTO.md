# mod_verto 模块说明

## 问题

运行 `./configure` 时提示：
```
configure: error: You need to either install libks2 or libks or disable mod_verto in modules.conf
```

## 原因

`mod_verto` 模块需要以下依赖：

| 依赖 | Ubuntu 仓库 | 状态 |
|------|-------------|------|
| `flite >= 2` | `flite1-dev` | ✅ 可安装 |
| `libmongoc-1.0 >= 1.0.8` | `libmongoc-dev` | ✅ 可安装 |
| `libmemcached >= 0.31` | `libmemcached-dev` | ✅ 可安装 |
| `v8 >= 6.1.298` | `libnode-dev` | ❌ 版本不兼容 |
| `libks2 >= 2.0.0` | 无 | ❌ 需要从源码编译 |

## 解决方案

### 方案1: 禁用 mod_verto (推荐)

`mod_verto` 是可选模块，用于 WebRTC/Verto 协议。如果不需要此功能，可以禁用：

```bash
# 进入 FreeSWITCH 源码目录
cd /home/freeswitch/freeswitch-src

# 编辑 modules.conf，禁用 mod_verto
sed -i 's/^mod_verto/#mod_verto/' modules.conf

# 重新运行 configure
./configure
```

### 方案2: 从源码编译 libks2

如果需要 mod_verto，可以从源码编译 libks2：

```bash
# 编译 libks2
cd /tmp
git clone --depth 1 --branch v2.0.0 https://github.com/signalwire/libks.git
cd libks
cmake -DCMAKE_INSTALL_PREFIX=/usr .
make -j$(nproc)
make install
ldconfig

# 重新运行 configure
cd /home/freeswitch/freeswitch-src
./configure
```

### 方案3: 在 Dockerfile 中添加 libks2

```dockerfile
# 在 spandsp 和 sofia-sip 之后添加
RUN cd /tmp && \
    git clone --depth 1 --branch v2.0.0 https://github.com/signalwire/libks.git && \
    cd libks && \
    cmake -DCMAKE_INSTALL_PREFIX=/usr . && \
    make -j$(nproc) && make install && ldconfig && \
    cd / && rm -rf /tmp/libks
```

## Dockerfile.build 中的配置

已在 Dockerfile.build 中添加了以下 mod_verto 依赖：

### 1. mod_verto 可选依赖 (apt 包)
```dockerfile
# mod_verto 可选依赖
flite1-dev \
libmongoc-dev \
libmemcached-dev \
```

### 2. libks2 源码编译
```dockerfile
# 编译安装 libks2 (mod_verto 需要)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libssl-dev \
    libuv1-dev \
    && cd /tmp \
    && git clone --depth 1 https://github.com/signalwire/libks.git \
    && cd libks \
    && cmake -DCMAKE_INSTALL_PREFIX=/usr . \
    && make -j$(nproc) && make install && ldconfig \
    && cd / && rm -rf /tmp/libks
```

### 3. 关于 v8

v8 (Google V8 JavaScript 引擎) 在 Ubuntu 22.04 中没有兼容的 >= 6.1.298 版本。
如果遇到 v8 相关错误，可能需要禁用 mod_verto 或使用其他 JavaScript 引擎。

## 验证 libks2 安装

如果不需要 mod_verto，可以创建一个自定义的 modules.conf：

```bash
# 在 FreeSWITCH 源码目录
cat > modules.conf << 'EOF'
# APPLICATIONS
mod_dptools
mod_exactly_one
mod_hash
mod_httapi
mod_json_cdr
mod_spandsp
...

# 添加其他需要的模块
# 禁用 mod_verto (需要 libks2)
# mod_verto
EOF

# 运行 configure
./configure
```

## 验证

```bash
# 检查 mod_verto 是否被禁用
grep mod_verto modules.conf

# 应该看到 #mod_verto (注释状态)
```

## 总结

| 方案 | 难度 | 适用场景 |
|------|------|---------|
| 禁用 mod_verto | ⭐ 简单 | 不需要 WebRTC/Verto |
| 编译 libks2 | ⭐⭐⭐ 复杂 | 需要 mod_verto |

**推荐**: 禁用 mod_verto，除非明确需要 WebRTC/Verto 功能。

---

**最后更新**: 2026-04-25
