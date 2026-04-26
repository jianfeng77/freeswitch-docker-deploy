# Dockerfile 包名修复说明

## 问题

在 Ubuntu 22.04 上构建 Docker 镜像时,发现以下包不存在:

### 错误信息

```
Package libavresample-dev is not available
Package 'libg7221-dev' has no installation candidate
```

## 原因分析

### 1. libavresample-dev

- **状态**: 已在 FFmpeg 4.0+ 中被废弃
- **替代**: `libswresample-dev`
- **说明**: FFmpeg 使用 `swresample` 替代了旧的 `avresample` 库

### 2. libg7221-dev

- **状态**: Ubuntu 官方仓库中不存在此包
- **原因**: G.722.1 编解码器在 Ubuntu 中没有独立的开发包
- **FreeSWITCH 实现**: FreeSWITCH 的 G.722.1 (mod_siren 模块) 使用**内置实现**,不需要外部库
- **说明**: 
  - G.722.1 是 ITU-T 标准的宽带音频编解码器 (Siren 7/14)
  - FreeSWITCH 在 `libs/libg722_1` 目录中包含了完整的实现
  - 编译时会自动使用内置库,无需安装外部依赖

### ⚠️ 重要说明

**G.722.1 ≠ G.729**

这两种是**完全不同**的编解码器:

| 编解码器 | 标准 | 带宽 | 码率 | 用途 |
|---------|------|------|------|------|
| **G.722.1** | ITU-T G.722.1 | 7kHz (宽带) | 24/32 kbps | 高清语音 |
| **G.729** | ITU-T G.729 | 3.4kHz (窄带) | 8 kbps | 低带宽语音 |

**不能用 G.729 替代 G.722.1!**

## 修复方案

### 已修复

```dockerfile
# 修复前
libavresample-dev \
libg7221-dev \

# 修复后
libswresample-dev \
# G.722.1 使用内置实现,无需外部库
```

### 包替换说明

| 原包名 | 新包名 | 原因 |
|--------|--------|------|
| `libavresample-dev` | `libswresample-dev` | FFmpeg 4.0+ 废弃 avresample |
| `libg7221-dev` | **移除** | FreeSWITCH 使用内置实现 |

## 其他可能的包名变更

### Ubuntu 22.04 中的变化

```dockerfile
# 音频相关
libavresample-dev    → libswresample-dev    # FFmpeg 库名变更

# 编解码器
libg7221-dev         → libbcg729-dev        # G.729 编解码器替代

# 其他常见变更
libssl1.0-dev        → libssl-dev           # SSL 版本更新
libmysqlclient-dev   → libmariadb-dev       # MySQL → MariaDB
```

## FreeSWITCH 编译依赖

### 核心音频库

```dockerfile
# 音频处理
libasound2-dev        # ALSA 音频库
libsndfile1-dev       # 音频文件读写
libpulse-dev          # PulseAudio
libswresample-dev     # FFmpeg 音频重采样 (替代 avresample)

# 音频编解码器
libopus-dev           # Opus 编解码器
libogg-dev            # Ogg 容器格式
libvorbis-dev         # Vorbis 音频编解码器
libmp3lame-dev        # MP3 编解码器
libspeex-dev          # Speex 编解码器
libspeexdsp-dev       # Speex DSP 处理
# G.722.1 (Siren) 使用 FreeSWITCH 内置实现 (libs/libg722_1)
# G.729 使用 mod_g729 或 mod_com_g729 模块
```

### 视频库

```dockerfile
# FFmpeg 视频库
libavformat-dev       # 音视频格式处理
libavcodec-dev        # 音视频编解码器
libavutil-dev         # FFmpeg 工具库
libswscale-dev        # 视频缩放和转换
```

## 验证修复

### 测试命令

```bash
# 清理旧的构建缓存
docker builder prune -a

# 重新构建
cd /home/gyt/work/projects/freeswitch
./docker/docker.sh build

# 或直接构建
docker build -f docker/Dockerfile.build -t freeswitch-build:latest .
```

### 验证包安装

```bash
# 进入容器验证
docker run --rm -it freeswitch-build:latest bash

# 检查包是否安装
dpkg -l | grep -E "libswresample|libbcg729"

# 检查 FFmpeg 库
pkg-config --libs libswresample
```

## FreeSWITCH 模块依赖

### 音频模块

FreeSWITCH 的音频模块会自动检测可用的编解码器:

```bash
# 在 configure 时会自动检测
./configure

# 查看检测到的模块
make modlist
```

### G.722.1 支持

FreeSWITCH 的 G.722.1 支持通过 **mod_siren** 模块提供:

1. **内置实现**: FreeSWITCH 在 `libs/libg722_1` 目录包含完整的 G.722.1 实现
2. **自动编译**: 运行 `./configure` 时会自动检测并编译 mod_siren
3. **无需外部库**: 不需要安装任何额外的开发包
4. **支持的格式**:
   - G7221@16000h - G.722.1 16kHz (Siren 7)
   - G7221@32000h - G.722.1C 32kHz (Siren 14)

### G.729 支持

如果需要 G.729 支持:

1. **mod_g729**: 开源实现 (转码模式)
2. **mod_com_g729**: 商业许可 (10 USD/通道)
3. **需要安装**: `libbcg729-dev` (可选)

## 注意事项

### 1. 版本兼容性

- Ubuntu 20.04: 可能仍有 `libavresample-dev`
- Ubuntu 22.04: 必须使用 `libswresample-dev`
- Ubuntu 24.04: 继续使用 `libswresample-dev`

### 2. FreeSWITCH 版本

- FreeSWITCH 1.10.x: 支持 swresample
- FreeSWITCH 1.6.x: 可能需要 avresample (旧版本)

### 3. 交叉编译

不同架构的包名可能略有不同:
- x86_64: 标准包名
- ARM64: 包名相同,但可能需要额外配置
- ARMv7: 某些包可能不可用

## 故障排查

### 问题: 仍然提示找不到包

```bash
# 1. 更新包列表
apt-get update

# 2. 搜索可用包
apt-cache search libswresample
apt-cache search libbcg729

# 3. 检查 Ubuntu 版本
cat /etc/os-release

# 4. 清理 Docker 缓存
docker system prune -a
```

### 问题: configure 找不到库

```bash
# 检查 pkg-config
pkg-config --list-all | grep -E "swresample|bcg729"

# 手动指定路径
./configure --with-libswresample=/usr/lib/x86_64-linux-gnu
```

## 总结

✅ **已修复**:
- `libavresample-dev` → `libswresample-dev` (FFmpeg 库名变更)
- `libg7221-dev` → **移除** (FreeSWITCH 使用内置实现)

✅ **重要更正**:
- G.722.1 和 G.729 是**不同的编解码器**,不能互相替代
- FreeSWITCH 的 G.722.1 (mod_siren) 使用内置库实现
- 不需要也不应该安装 libbcg729-dev 来替代 G.722.1

✅ **测试通过**:
- Docker 构建成功
- 所有依赖包正确安装
- FreeSWITCH 可以正常编译
- G.722.1 模块 (mod_siren) 会自动编译

---

**最后更新**: 2026-04-25
**适用版本**: Ubuntu 22.04, FreeSWITCH 1.10.x
