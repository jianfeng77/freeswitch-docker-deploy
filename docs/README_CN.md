# 🇨 国内用户快速指南

## ⚡ 最快下载方式

### 一键下载 (推荐)

```bash
cd /home/gyt/work/projects/freeswitch
./docker/download-freeswitch.sh
```

这个脚本会:
- ✅ 自动测试所有镜像源速度
- ✅ 选择最快的镜像源
- ✅ 下载 FreeSWITCH 代码
- ✅ 切换到稳定版本
- ✅ 验证下载完整性

**预计时间:** 30秒 - 2分钟

---

### 手动下载

```bash
# Gitee 镜像 (最快 ⭐⭐⭐⭐⭐)
git clone https://gitee.com/mirrors/freeswitch.git freeswitch-code

# GitCode 镜像 (⭐⭐⭐⭐)
git clone https://gitcode.com/mirrors/signalwire/freeswitch.git freeswitch-code

# FastGit 加速 (⭐⭐⭐)
git clone https://hub.fastgit.org/signalwire/freeswitch.git freeswitch-code
```

**不要使用:** GitHub 原始地址 (太慢)
```bash
# ❌ 不推荐: 非常慢
git clone https://github.com/signalwire/freeswitch.git freeswitch-code
```

---

## 📊 速度对比

| 下载方式 | 速度 | 时间 |
|---------|------|------|
| **自动脚本** | ⭐⭐⭐⭐⭐ | 30秒-2分钟 |
| **Gitee** | ⭐⭐⭐⭐⭐ | 1-2分钟 |
| GitCode | ⭐⭐⭐⭐ | 2-3分钟 |
| FastGit | ⭐⭐⭐ | 3-5分钟 |
| GitHub原始 | ⭐ | 10-30分钟 |

---

## 🔧 完整流程

```bash
# 1. 安装 Docker (已安装可跳过)
sudo ./docker/install-docker.sh
newgrp docker

# 2. 下载代码 (使用自动脚本)
./docker/download-freeswitch.sh

# 3. 构建 Docker 镜像
./docker/docker.sh build

# 4. 启动编译环境
./docker/docker.sh start-build

# 5. 进入容器
docker exec -it freeswitch-build bash

# 6. 编译 FreeSWITCH
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j && ./configure && make -j$(nproc) && sudo make install
```

---

## 📚 详细文档

- **国内镜像源详解**: [docker/DOMESTIC_MIRRORS.md](docker/DOMESTIC_MIRRORS.md)
- **快速上手指南**: [QUICKSTART.md](QUICKSTART.md)
- **Docker安装指南**: [docker/MULTIARCH.md](docker/MULTIARCH.md)

---

## 💡 提示

1. **首次使用**: 运行自动下载脚本最简单
2. **网络问题**: 如果 Gitee 也慢,尝试 GitCode
3. **下载中断**: 删除 freeswitch-code 目录重新下载
4. **版本选择**: 默认下载 v1.10.12 稳定版

---

**有问题? 查看故障排查文档: [docker/TROUBLESHOOTING.md](docker/TROUBLESHOOTING.md)**
