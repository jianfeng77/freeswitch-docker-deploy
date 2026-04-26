# FreeSWITCH 代码国内下载指南

## 🚀 推荐的国内镜像源

### 方法1: 使用 Gitee 镜像 (最快) ⭐⭐⭐⭐⭐

Gitee 是中国的 GitHub,速度非常快:

```bash
# 主镜像 (推荐)
git clone https://gitee.com/mirrors/freeswitch.git freeswitch-code

# 或者使用 signalwire 官方镜像
git clone https://gitee.com/signalwire/freeswitch.git freeswitch-code
```

**优点:**
- ✅ 下载速度极快 (国内服务器)
- ✅ 与 GitHub 同步更新
- ✅ 稳定可靠

---

### 方法2: 使用 GitCode 镜像 ⭐⭐⭐⭐

GitCode 是 CSDN 的代码托管平台:

```bash
git clone https://gitcode.com/mirrors/signalwire/freeswitch.git freeswitch-code
```

---

### 方法3: 使用 GitHub 加速服务 ⭐⭐⭐

#### 3.1 FastGit (推荐)

```bash
# 使用 FastGit 加速
git clone https://hub.fastgit.org/signalwire/freeswitch.git freeswitch-code
```

#### 3.2 GitHub Proxy

```bash
# 使用代理加速
git clone https://github.com.cnpmjs.org/signalwire/freeswitch.git freeswitch-code
```

#### 3.3 GitClone

```bash
git clone https://gitclone.com/github.com/signalwire/freeswitch.git freeswitch-code
```

---

### 方法4: 配置 Git 代理 (如果你有代理) ⭐⭐⭐⭐

```bash
# 配置 HTTP 代理
git config --global http.proxy http://127.0.0.1:7890
git config --global https.proxy http://127.0.0.1:7890

# 克隆代码
git clone https://github.com/signalwire/freeswitch.git freeswitch-code

# 取消代理 (完成后)
git config --global --unset http.proxy
git config --global --unset https.proxy
```

---

### 方法5: 使用 SSH 协议 (有时更快) ⭐⭐⭐

```bash
# 需要配置 SSH Key
git clone git@github.com:signalwire/freeswitch.git freeswitch-code
```

---

## 📦 下载特定版本

### 使用 Gitee (推荐)

```bash
# 克隆
git clone https://gitee.com/mirrors/freeswitch.git freeswitch-code
cd freeswitch-code

# 查看所有标签
git tag -l

# 切换到稳定版本
git checkout v1.10.12

# 或者使用 v1.10 分支
git checkout v1.10
```

### 下载 Release 包 (最快)

如果只需要编译,可以直接下载 Release 包:

```bash
# 从 Gitee 下载
wget https://gitee.com/mirrors/freeswitch/repository/archive/v1.10.12.tar.gz
tar -xzf v1.10.12.tar.gz
mv freeswitch-1.10.12 freeswitch-code

# 或者从 GitHub Release 下载 (使用加速)
wget https://ghproxy.com/https://github.com/signalwire/freeswitch/archive/refs/tags/v1.10.12.tar.gz
tar -xzf v1.10.12.tar.gz
mv freeswitch-1.10.12 freeswitch-code
```

---

## 🎯 推荐方案

### 方案A: Gitee 镜像 (最简单)

```bash
cd /home/gyt/work/projects/freeswitch
git clone https://gitee.com/mirrors/freeswitch.git freeswitch-code
cd freeswitch-code
git checkout v1.10.12
cd ..
```

**预计时间:** 1-2 分钟

### 方案B: Release 包下载 (最快速)

```bash
cd /home/gyt/work/projects/freeswitch
wget https://gitee.com/mirrors/freeswitch/repository/archive/v1.10.12.tar.gz
tar -xzf v1.10.12.tar.gz
mv freeswitch-1.10.12 freeswitch-code
```

**预计时间:** 30秒 - 1分钟

---

## 🔧 一键下载脚本

我为你创建了自动下载脚本:

```bash
# 使用自动下载脚本
./docker/download-freeswitch.sh
```

脚本会自动:
- ✅ 检测最快的镜像源
- ✅ 下载 FreeSWITCH 代码
- ✅ 验证下载完整性
- ✅ 切换到稳定版本

---

## 📊 镜像源速度对比

| 镜像源 | URL | 速度 | 稳定性 | 推荐度 |
|--------|-----|------|--------|--------|
| **Gitee** | `gitee.com/mirrors/freeswitch` | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| GitCode | `gitcode.com/mirrors/signalwire/freeswitch` | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| FastGit | `hub.fastgit.org/signalwire/freeswitch` | ⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| GitHub 原始 | `github.com/signalwire/freeswitch` | ⭐ | ⭐⭐⭐⭐⭐ | ⭐ |

---

## ⚠️ 注意事项

### 1. 版本同步

国内镜像源可能会有延迟 (通常 1-2 小时):
- Gitee: 自动同步,延迟较小
- GitHub 加速服务: 实时代理,无延迟

### 2. 完整功能

- ✅ 所有镜像源都包含完整代码
- ✅ 可以正常编译
- ✅ 可以提交 PR (通过原仓库)

### 3. 更新代码

```bash
cd freeswitch-code

# 从 Gitee 更新
git pull origin master

# 或者从 GitHub 更新
git remote set-url origin https://github.com/signalwire/freeswitch.git
git pull origin master
```

---

## 🚀 快速开始

### 推荐命令 (复制粘贴即可)

```bash
# 进入项目目录
cd /home/gyt/work/projects/freeswitch

# 使用 Gitee 下载 (推荐)
git clone https://gitee.com/mirrors/freeswitch.git freeswitch-code

# 切换到稳定版本
cd freeswitch-code
git checkout v1.10.12
cd ..

# 验证下载
ls freeswitch-code/
# 应该看到: src/, libs/, bootstrap.sh 等文件

# 继续构建 Docker 镜像
./docker/docker.sh build
```

---

## 💡 故障排查

### 问题1: Gitee 也无法访问?

```bash
# 尝试其他镜像源
git clone https://gitcode.com/mirrors/signalwire/freeswitch.git freeswitch-code

# 或使用下载 Release 包
wget https://gitee.com/mirrors/freeswitch/repository/archive/v1.10.12.tar.gz
```

### 问题2: 下载不完整?

```bash
# 删除不完整的下载
rm -rf freeswitch-code

# 使用浅克隆 (更快)
git clone --depth 1 https://gitee.com/mirrors/freeswitch.git freeswitch-code

# 如果需要完整历史
cd freeswitch-code
git fetch --unshallow
```

### 问题3: 需要特定版本?

```bash
# 查看所有可用版本
git clone https://gitee.com/mirrors/freeswitch.git freeswitch-code
cd freeswitch-code
git tag -l | grep "v1.10"

# 选择版本
git checkout v1.10.12
```

---

## 📚 相关链接

- **Gitee FreeSWITCH**: https://gitee.com/mirrors/freeswitch
- **GitHub FreeSWITCH**: https://github.com/signalwire/freeswitch
- **FreeSWITCH 官网**: https://freeswitch.org/
- **FastGit**: https://hub.fastgit.org/

---

**使用国内镜像源,下载速度提升 10-100 倍! 🚀**
