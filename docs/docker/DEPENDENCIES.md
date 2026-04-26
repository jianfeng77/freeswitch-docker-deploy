# FreeSWITCH 编译依赖完整清单

## 概述

本文档列出 Ubuntu 22.04 上编译 FreeSWITCH 所需的所有依赖包，基于官方文档和实际测试。

## 依赖包清单

### 基础构建工具 (10个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `build-essential` | GCC 编译器和 make | ✅ |
| `cmake` | CMake 构建系统 | ✅ |
| `automake` | 自动生成 Makefile | ✅ |
| `autoconf` | 自动生成配置脚本 | ✅ |
| `libtool` | 库工具 | ✅ |
| `libtool-bin` | libtool 二进制 (提供 libtoolize) | ✅ |
| `pkg-config` | 库配置工具 | ✅ |
| `nasm` | 汇编器 | ✅ |
| `bison` | 语法分析器生成器 | ✅ |
| `git` | 版本控制 | ✅ |

### 系统库 (6个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `zlib1g-dev` | 压缩库 | ✅ |
| `libdb-dev` | Berkeley DB | ✅ |
| `unixodbc-dev` | ODBC 支持 | ✅ |
| `libgdbm-dev` | GNU dbm | ✅ |
| `uuid-dev` | UUID 生成 | ✅ |
| `libtpl-dev` | 模板库 | ✅ |

### 音频和视频库 (14个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `libasound2-dev` | ALSA 音频 | ✅ |
| `libsndfile1-dev` | 音频文件读写 | ✅ |
| `libpulse-dev` | PulseAudio | ✅ |
| `libflac-dev` | FLAC 音频编码 | ✅ |
| `libavformat-dev` | FFmpeg 格式 | ✅ |
| `libavcodec-dev` | FFmpeg 编解码 | ✅ |
| `libavutil-dev` | FFmpeg 工具 | ✅ |
| `libswscale-dev` | FFmpeg 缩放 | ✅ |
| `libswresample-dev` | FFmpeg 重采样 | ✅ |
| `libopus-dev` | Opus 编解码 | ✅ |
| `libogg-dev` | Ogg 容器 | ✅ |
| `libvorbis-dev` | Vorbis 音频 | ✅ |
| `libmp3lame-dev` | MP3 编码 | ✅ |
| `libmpg123-dev` | MP3 解码 | ✅ |
| `libshout3-dev` | Shoutcast/Icecast | ✅ |

### SSL 和加密 (2个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `libssl-dev` | OpenSSL | ✅ |
| `libcurl4-openssl-dev` | cURL | ✅ |

### 数据库 (3个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `libpq-dev` | PostgreSQL | ✅ |
| `libsqlite3-dev` | SQLite | ✅ |
| `libmariadb-dev` | MariaDB/MySQL | ✅ |

### XML 和解析 (2个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `libxml2-dev` | XML 解析 | ✅ |
| `libexpat1-dev` | XML 解析 | ✅ |

### 图像和多媒体 (6个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `libjpeg-dev` | JPEG 图像 | ✅ |
| `libpng-dev` | PNG 图像 | ✅ |
| `libtiff5-dev` | TIFF 图像 | ✅ |
| `libyuv-dev` | YUV 转换 | ✅ |
| `libvpx-dev` | VP8/VP9 视频 | ✅ |
| `libncurses5-dev` | 终端 UI | ✅ |

### 通信协议库 (4个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `libldns-dev` | DNS 库 | ✅ |
| `libedit-dev` | 命令行编辑 | ✅ |
| `libspandsp-dev` | DSP 处理 | ✅ |
| `libsofia-sip-ua-dev` | SIP 协议栈 | ✅ |

### 文本处理 (3个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `libpcre3-dev` | 正则表达式 | ✅ |
| `libspeex-dev` | Speex 音频 | ✅ |
| `libspeexdsp-dev` | Speex DSP | ✅ |

### 编程语言支持 (3个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `python3-dev` | Python 3 支持 | ✅ |
| `erlang-dev` | Erlang 支持 | ✅ |
| `liblua5.2-dev` | Lua 脚本 | ✅ |

### 其他依赖 (4个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `libreadline-dev` | 命令行历史 | ✅ |
| `subversion` | SVN 版本控制 | ✅ |
| `locales` | 本地化 | ✅ |
| `sudo` | 权限管理 | ✅ |

### 调试工具 (4个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `gdb` | 调试器 |  推荐 |
| `valgrind` | 内存检测 | ⭕ 推荐 |
| `strace` | 系统调用跟踪 | ⭕ 推荐 |
| `ltrace` | 库调用跟踪 | ⭕ 推荐 |

### 网络工具 (4个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `net-tools` | 网络工具 | ⭕ 推荐 |
| `iputils-ping` | ping 工具 | ⭕ 推荐 |
| `tcpdump` | 抓包工具 | ⭕ 推荐 |
| `wireshark-common` | Wireshark | ⭕ 推荐 |

### 编辑器和工具 (8个)

| 包名 | 说明 | 必需 |
|------|------|------|
| `vim` | 文本编辑器 | ⭕ 推荐 |
| `nano` | 文本编辑器 | ⭕ 推荐 |
| `wget` | 下载工具 | ✅ |
| `curl` | HTTP 工具 | ✅ |
| `zip` | 压缩工具 | ✅ |
| `unzip` | 解压工具 | ✅ |

## 包名变更说明

### Ubuntu 22.04 特有变更

| 旧包名 | 新包名 | 原因 |
|--------|--------|------|
| `libtiff-dev` | `libtiff5-dev` | 版本号更新 |
| `libavresample-dev` | `libswresample-dev` | FFmpeg 4.0+ 废弃 |
| `libg7221-dev` | 移除 | Ubuntu 仓库不存在 |

### 必须同时安装的包

| 主包 | 附加包 | 说明 |
|------|--------|------|
| `libtool` | `libtool-bin` | 提供 libtoolize 命令 |

## 总计

- **必需包**: 50+ 个
- **推荐包**: 12 个
- **总共**: 62 个包

## 验证清单

在容器内运行以下命令验证所有依赖是否安装:

```bash
# 检查关键包
dpkg -l | grep -E "libtool-bin|libspandsp-dev|libsofia-sip-ua-dev"

# 检查 libtoolize 命令
which libtoolize

# 运行 bootstrap 检测
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j
```

## 常见问题

### Q: 如何确认所有依赖都已安装？

A: 运行 `./bootstrap.sh -j`，如果所有依赖都正确安装，不会报错。

### Q: 缺少某个包怎么办？

A: 在 Dockerfile.build 中添加缺失的包，然后重新构建镜像。

### Q: 包名在不同 Ubuntu 版本中是否相同？

A: 大部分相同，但注意:
- Ubuntu 20.04: `libtiff-dev`
- Ubuntu 22.04: `libtiff5-dev`
- Ubuntu 24.04: 可能需要调整

## 相关文件

- `docker/Dockerfile.build` - Docker 编译环境配置
- `docs/docker/FIX_LIBTOOL.md` - libtool 问题修复
- `docs/docker/CHINA_MIRRORS.md` - 国内镜像源配置

---

**最后更新**: 2026-04-25  
**适用版本**: Ubuntu 22.04, FreeSWITCH 1.10.x  
**包数量**: 62 个
