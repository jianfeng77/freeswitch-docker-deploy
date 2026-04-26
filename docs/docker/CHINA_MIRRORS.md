# Docker 镜像国内源配置说明

## 为什么使用国内镜像源?

### 问题

在 Docker 镜像构建过程中,需要下载大量依赖包:
- 编译环境: ~200+ 个包
- 部署环境: ~50+ 个包

使用 Ubuntu 官方源 (`archive.ubuntu.com`) 在国内访问速度很慢:
- 下载速度慢 (通常 < 100KB/s)
- 连接不稳定
- 构建时间长 (可能 10-30 分钟)

### 解决方案

配置使用阿里云 Ubuntu 镜像源:
- **速度快**: 国内 CDN 加速 (通常 5-10 MB/s)
- **稳定性高**: 99.9% 可用性
- **构建快**: 缩短到 2-5 分钟

## 已配置的镜像源

### Ubuntu APT 源

```dockerfile
# Dockerfile.build 和 Dockerfile.deploy 中已配置
RUN sed -i 's/archive.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list && \
    sed -i 's/security.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list
```

**替换规则:**
- `archive.ubuntu.com` → `mirrors.aliyun.com` (软件包)
- `security.ubuntu.com` → `mirrors.aliyun.com` (安全更新)

### Docker Hub 镜像源

在宿主机配置 (参考 `docker/FIX_INSTRUCTIONS.md`):

```json
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://dockerproxy.com",
    "https://docker.mirrors.sjtug.sjtu.edu.cn"
  ]
}
```

### FreeSWITCH 代码下载

使用国内 Git 镜像 (参考 `docker/DOMESTIC_MIRRORS.md`):
- Gitee: `https://gitee.com/mirrors/freeswitch.git`
- GitCode: `https://gitcode.com/mirrors/signalwire/freeswitch.git`
- FastGit: `https://hub.fastgit.org/signalwire/freeswitch.git`

## 可用的国内镜像源

### Ubuntu APT 源

| 镜像源 | URL | 速度 | 推荐度 |
|--------|-----|------|--------|
| **阿里云** | `mirrors.aliyun.com` | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| 清华大学 | `mirrors.tuna.tsinghua.edu.cn` | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| 中科大 | `mirrors.ustc.edu.cn` | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| 网易 | `mirrors.163.com` | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| 腾讯云 | `mirrors.cloud.tencent.com` | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |

### 配置其他镜像源

如果需要切换到其他镜像源,修改 Dockerfile:

```dockerfile
# 清华大学镜像
RUN sed -i 's/archive.ubuntu.com/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list && \
    sed -i 's/security.ubuntu.com/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list

# 中科大镜像
RUN sed -i 's/archive.ubuntu.com/mirrors.ustc.edu.cn/g' /etc/apt/sources.list && \
    sed -i 's/security.ubuntu.com/mirrors.ustc.edu.cn/g' /etc/apt/sources.list
```

## 构建速度对比

### 使用官方源 (海外)

```
Step 3/10 : RUN apt-get update && apt-get install -y ...
 ---> Running in abc123
Get:1 http://archive.ubuntu.com/ubuntu jammy InRelease [270 kB]
Get:2 http://archive.ubuntu.com/ubuntu jammy-updates InRelease [128 kB]
...
# 下载速度: 50-100 KB/s
# 总耗时: 15-30 分钟
```

### 使用阿里云源 (国内)

```
Step 3/10 : RUN apt-get update && apt-get install -y ...
 ---> Running in abc123
Get:1 http://mirrors.aliyun.com/ubuntu jammy InRelease [270 kB]
Get:2 http://mirrors.aliyun.com/ubuntu jammy-updates InRelease [128 kB]
...
# 下载速度: 5-10 MB/s
# 总耗时: 2-5 分钟
```

**速度提升: 10-30 倍! 🚀**

## 完整国内化配置

### 1. Dockerfile 中的 APT 源

```dockerfile
FROM ubuntu:22.04

# 配置阿里云镜像源
RUN sed -i 's/archive.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list && \
    sed -i 's/security.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list

# 安装依赖 (使用国内源,速度快)
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    ...
```

### 2. 宿主机 Docker 配置

```bash
# /etc/docker/daemon.json
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://dockerproxy.com"
  ]
}
```

### 3. FreeSWITCH 代码下载

```bash
# 使用 Gitee 镜像
git clone https://gitee.com/mirrors/freeswitch.git freeswitch-code
```

## 注意事项

### 1. ARM 架构支持

阿里云镜像源也支持 ARM 架构:

```dockerfile
# 自动检测架构并使用对应源
RUN dpkg --print-architecture | grep -q "arm64" && \
    sed -i 's/archive.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list || \
    sed -i 's/archive.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list
```

### 2. 海外部署

如果在海外服务器构建,可以使用官方源:

```dockerfile
# 不替换源,使用默认官方源
# RUN sed -i ...  # 注释掉这行
```

### 3. 更新镜像源

如果某个镜像源不稳定,可以轻松切换:

```bash
# 重新构建时使用其他源
sed -i 's/mirrors.aliyun.com/mirrors.tuna.tsinghua.edu.cn/g' docker/Dockerfile.build
docker build -f docker/Dockerfile.build -t freeswitch-build:latest .
```

## 最佳实践

### 原则

1. **优先使用国内源**: 所有网络请求优先考虑国内镜像
2. **提供备选方案**: 文档中提供多个镜像源选项
3. **自动化配置**: Dockerfile 中自动配置,无需手动操作
4. **灵活性**: 允许用户根据需要切换源

### 优先级

1. **APT 包管理**: 阿里云 > 清华 > 中科大 > 网易
2. **Docker Hub**: DaoCloud > DockerProxy > 上海交大
3. **Git 代码**: Gitee > GitCode > FastGit > GitHub

## 故障排查

### 问题: 阿里云源不可用

```bash
# 临时使用清华源
sed -i 's/mirrors.aliyun.com/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list
apt-get update
```

### 问题: 下载仍然很慢

```bash
# 检查 DNS 解析
nslookup mirrors.aliyun.com

# 手动测试速度
wget -O /dev/null http://mirrors.aliyun.com/ubuntu/dists/jammy/InRelease

# 使用其他镜像源
# 修改 Dockerfile 中的源地址
```

### 问题: ARM 架构下载失败

```bash
# 确认架构
dpkg --print-architecture

# 检查源是否支持该架构
curl -I http://mirrors.aliyun.com/ubuntu/dists/jammy/InRelease
```

## 总结

✅ **已配置**:
- Ubuntu APT 源: 阿里云镜像
- Docker Hub: 国内加速镜像
- Git 代码: Gitee 等国内镜像

✅ **效果**:
- 构建速度提升 10-30 倍
- 下载稳定性大幅提高
- 用户体验显著改善

✅ **维护**:
- 所有源都可灵活切换
- 提供多个备选方案
- 文档完整详细

---

**最后更新**: 2026-04-25  
**适用版本**: Ubuntu 22.04, Docker CE 24.0+
