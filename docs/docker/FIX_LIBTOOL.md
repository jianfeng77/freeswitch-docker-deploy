# libtool 检测问题修复

## 问题

在容器中运行 `bootstrap.sh` 时提示：
```
build-requirements: libtool not found.
You need libtool version 1.5.14 or newer to build FreeSWITCH from source.
```

但实际上 libtool 已经安装：
```bash
dpkg -l | grep libtool
ii  libtool    2.4.6-15build2    all    Generic library support script
```

## 原因

Ubuntu 22.04 中，`libtool` 包不包含 `libtoolize` 命令，需要安装 `libtool-bin` 包。

FreeSWITCH 的 `bootstrap.sh` 检测的是 `libtoolize` 命令，而不是 `libtool` 包。

## 解决方案

### 1. 修改 Dockerfile.build

添加 `libtool-bin` 包：

```dockerfile
# 基础构建工具
build-essential \
cmake \
autoconf \
automake \
libtool \
libtool-bin \    # ← 新增
pkg-config \
```

### 2. 重新构建镜像

```bash
cd /home/gyt/work/projects/freeswitch

# 停止旧容器
./docker/docker.sh stop

# 删除旧镜像
docker rmi freeswitch-build:latest

# 重新构建
./docker/docker.sh build

# 启动新容器
./docker/docker.sh start-build
```

### 3. 验证

在容器内运行：

```bash
# 检查 libtoolize 命令
which libtoolize
# 应该输出: /usr/bin/libtoolize

# 检查版本
libtoolize --version

# 运行 bootstrap
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j
```

现在应该显示：
```
build-requirements: libtool version 2.4.6 (ok)  ✅
```

## 技术说明

### libtool vs libtool-bin

在 Ubuntu 22.04 中：

| 包名 | 说明 | 提供的命令 |
|------|------|-----------|
| `libtool` | libtool 库文件 | 无命令 |
| `libtool-bin` | libtool 二进制工具 | `libtoolize`, `libtool` |

### bootstrap.sh 检测逻辑

```bash
# FreeSWITCH bootstrap.sh 检测 libtool 的方式
if ! libtoolize --version > /dev/null 2>&1; then
    echo "libtool not found"
    exit 1
fi
```

它检测的是 `libtoolize` 命令，而不是 `libtool` 包。

## 常见问题

### Q: 为什么不直接使用 `libtool` 包？

A: `libtool` 包只包含库文件，不包含命令行工具。需要 `libtool-bin` 才能使用 `libtoolize` 命令。

### Q: 其他发行版的情况？

A: 不同发行版的包名不同：
- **Debian/Ubuntu**: `libtool` + `libtool-bin`
- **CentOS/RHEL**: `libtool` (包含所有工具)
- **Arch Linux**: `libtool` (包含所有工具)

### Q: 已经安装了 libtool，还需要重新构建镜像吗？

A: 是的。必须重新构建镜像，因为旧镜像中没有 `libtool-bin` 包。

## 完整修复流程

```bash
# 1. 进入项目目录
cd /home/gyt/work/projects/freeswitch

# 2. 停止并清理旧容器
./docker/docker.sh stop
docker rm freeswitch-build 2>/dev/null || true

# 3. 删除旧镜像
docker rmi freeswitch-build:latest

# 4. 重新构建（包含 libtool-bin）
./docker/docker.sh build

# 5. 启动新容器
./docker/docker.sh start-build

# 6. 进入容器
docker exec -it freeswitch-build bash

# 7. 验证 libtoolize
which libtoolize
libtoolize --version

# 8. 运行 bootstrap
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j
```

## 相关文件

- `docker/Dockerfile.build` - 添加了 libtool-bin
- `docker/test-libtool.sh` - libtool 测试脚本
- `docs/docker/FIX_LIBTOOL.md` - 本文档

---

**修复日期**: 2026-04-25  
**Ubuntu 版本**: 22.04  
**libtool 版本**: 2.4.6
