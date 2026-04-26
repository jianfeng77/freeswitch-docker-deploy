# 🚨 Docker 问题修复说明

## 问题诊断

根据日志分析,发现了以下问题:

### ❌ 问题: DNS 解析失败

**错误信息:**
```
lookup docker.mirrors.ustc.edu.cn on 127.0.0.53:53: no such host
lookup hub-mirror.c.163.com on 127.0.0.53:53: no such host
lookup mirror.baidubce.com on 127.0.0.53:53: no such host
context deadline exceeded
```

**原因分析:**
1. ✅ Docker 已成功安装 (version 28.1.1)
2. ✅ Docker 服务正常运行
3. ❌ systemd-resolved DNS 无法解析国内镜像源域名
4. ❌ 配置的镜像源 (中科大、网易、百度) 都无法访问

---

## ✅ 解决方案

### 方法1: 使用自动修复脚本 (推荐)

```bash
cd /home/gyt/work/projects/freeswitch
sudo ./docker/fix-docker-dns.sh
```

这个脚本会:
- ✅ 配置可靠的 DNS 服务器 (Google DNS + 国内 DNS)
- ✅ 更新 Docker 镜像源为更稳定的地址
- ✅ 重启相关服务
- ✅ 验证修复结果

### 方法2: 手动修复

```bash
# 1. 修复 DNS 配置
sudo mkdir -p /etc/systemd/resolved.conf.d
sudo tee /etc/systemd/resolved.conf.d/dns_servers.conf << 'EOF'
[Resolve]
DNS=8.8.8.8 114.114.114.114 223.5.5.5
FallbackDNS=8.8.4.4 1.1.1.1
Domains=~.
EOF

sudo systemctl restart systemd-resolved

# 2. 更新 Docker 镜像源
sudo tee /etc/docker/daemon.json << 'EOF'
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://dockerproxy.com",
    "https://docker.mirrors.sjtug.sjtu.edu.cn"
  ],
  "builder": {
    "gc": {
      "enabled": true,
      "defaultKeepStorage": "20GB"
    }
  }
}
EOF

# 3. 重启 Docker
sudo systemctl daemon-reload
sudo systemctl restart docker

# 4. 验证
docker pull hello-world
docker run --rm hello-world
```

---

## 🔄 修复后的变化

### DNS 配置

**修复前:**
- 仅使用 127.0.0.53 (systemd-resolved)
- 无法解析国内镜像源域名

**修复后:**
- 主 DNS: 8.8.8.8 (Google), 114.114.114.114 (国内), 223.5.5.5 (阿里)
- 备用 DNS: 8.8.4.4, 1.1.1.1
- 可以正常解析所有域名

### Docker 镜像源

**修复前:**
- docker.mirrors.ustc.edu.cn (无法解析)
- hub-mirror.c.163.com (无法解析)
- mirror.baidubce.com (无法解析)

**修复后:**
- docker.m.daocloud.io (DaoCloud, 稳定)
- dockerproxy.com (Docker Proxy, 可靠)
- docker.mirrors.sjtug.sjtu.edu.cn (上海交大, 快速)

---

## ✅ 验证修复

运行以下命令验证:

```bash
# 1. 检查 Docker 状态
systemctl status docker

# 2. 查看 Docker 信息
docker info | grep -A 10 "Registry Mirrors"

# 3. 测试拉取镜像
docker pull hello-world

# 4. 运行测试容器
docker run --rm hello-world
```

如果看到 "Hello from Docker!" 消息,说明修复成功! 🎉

---

## 📊 修复前后对比

| 项目 | 修复前 | 修复后 |
|------|--------|--------|
| Docker 版本 | ✅ 28.1.1 | ✅ 28.1.1 |
| Docker 服务 | ✅ 运行中 | ✅ 运行中 |
| DNS 解析 | ❌ 失败 | ✅ 正常 |
| 镜像源 1 | ❌ 无法访问 | ✅ 正常 |
| 镜像源 2 | ❌ 无法访问 | ✅ 正常 |
| 镜像源 3 | ❌ 无法访问 | ✅ 正常 |
| 拉取镜像 | ❌ 超时 | ✅ 成功 |

---

## 🚀 下一步

修复成功后,继续你的 FreeSWITCH 编译之旅:

```bash
# 1. 下载 FreeSWITCH 源代码 (如果还没做)
git clone https://github.com/signalwire/freeswitch.git freeswitch-code

# 2. 构建 Docker 镜像
./docker/docker.sh build

# 3. 启动编译环境
./docker/docker.sh start-build

# 4. 进入容器
docker exec -it freeswitch-build bash

# 5. 编译 FreeSWITCH
cd /home/freeswitch/freeswitch-src
./bootstrap.sh -j
./configure
make -j$(nproc)
make install
```

---

## 📚 相关文档

- [问题诊断和修复指南](TROUBLESHOOTING.md) - 更多问题和解决方案
- [快速上手指南](../QUICKSTART.md) - 完整的入门流程
- [Docker 详细文档](DOCKER.md) - Docker 使用说明
- [DNS 修复脚本](fix-docker-dns.sh) - 自动修复脚本

---

## 💡 提示

如果修复后仍有问题:

1. **检查网络连接**
   ```bash
   ping -c 4 8.8.8.8
   ```

2. **查看 Docker 日志**
   ```bash
   journalctl -u docker -n 50 --no-pager
   ```

3. **查看详细诊断**
   ```bash
   docker info
   ```

4. **参考故障排查文档**
   ```bash
   cat docker/TROUBLESHOOTING.md
   ```

---

**祝你使用愉快! 🎉**
