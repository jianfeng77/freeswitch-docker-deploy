# Docker 问题诊断和修复指南

## 🔍 常见问题和解决方案

### 问题 1: DNS 解析失败 (已修复)

**症状:**
```
lookup docker.mirrors.ustc.edu.cn on 127.0.0.53:53: no such host
context deadline exceeded
```

**原因:**
- systemd-resolved DNS 配置问题
- 镜像源域名无法解析

**解决方案:**

运行自动修复脚本:
```bash
sudo ./docker/fix-docker-dns.sh
```

或手动修复:

```bash
# 1. 配置 DNS 服务器
sudo mkdir -p /etc/systemd/resolved.conf.d
sudo tee /etc/systemd/resolved.conf.d/dns_servers.conf << 'EOF'
[Resolve]
DNS=8.8.8.8 114.114.114.114 223.5.5.5
FallbackDNS=8.8.4.4 1.1.1.1
Domains=~.
EOF

# 2. 重启 DNS 服务
sudo systemctl restart systemd-resolved

# 3. 更新 Docker 镜像源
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

# 4. 重启 Docker
sudo systemctl daemon-reload
sudo systemctl restart docker

# 5. 验证
docker pull hello-world
```

---

### 问题 2: Docker 服务无法启动

**症状:**
```
Failed to start Docker Application Container Engine
```

**诊断:**
```bash
# 查看服务状态
systemctl status docker

# 查看详细日志
journalctl -u docker -n 50 --no-pager
```

**解决方案:**

```bash
# 1. 检查配置文件语法
dockerd --validate

# 2. 修复 daemon.json
sudo rm /etc/docker/daemon.json
sudo systemctl restart docker

# 3. 重新生成配置
sudo ./docker/fix-docker-dns.sh
```

---

### 问题 3: 拉取镜像超时

**症状:**
```
context deadline exceeded
net/http: request canceled
```

**解决方案:**

```bash
# 1. 检查网络
ping -c 4 8.8.8.8

# 2. 测试 DNS
nslookup registry-1.docker.io

# 3. 配置代理 (如果需要)
sudo tee /etc/systemd/system/docker.service.d/http-proxy.conf << 'EOF'
[Service]
Environment="HTTP_PROXY=http://proxy.example.com:8080"
Environment="HTTPS_PROXY=http://proxy.example.com:8080"
Environment="NO_PROXY=localhost,127.0.0.1"
EOF

sudo systemctl daemon-reload
sudo systemctl restart docker
```

---

### 问题 4: 权限问题

**症状:**
```
permission denied while trying to connect to the Docker daemon socket
```

**解决方案:**

```bash
# 添加用户到 docker 组
sudo usermod -aG docker $USER

# 重新登录或执行
newgrp docker

# 验证
docker ps
```

---

### 问题 5: 磁盘空间不足

**症状:**
```
no space left on device
```

**解决方案:**

```bash
# 查看磁盘使用
df -h

# 清理 Docker
docker system prune -a --volumes

# 清理未使用的镜像
docker image prune -a

# 清理未使用的卷
docker volume prune

# 清理未使用的网络
docker network prune
```

---

## 🛠️ 诊断工具

### 检查 Docker 状态

```bash
# 服务状态
systemctl status docker

# Docker 信息
docker info

# 版本信息
docker --version
docker compose version
docker buildx version
```

### 检查网络

```bash
# 测试外网连接
ping -c 4 8.8.8.8

# 测试 DNS 解析
nslookup docker.io
nslookup registry-1.docker.io

# 检查 DNS 配置
cat /etc/resolv.conf
resolvectl status
```

### 检查配置

```bash
# Docker 配置
cat /etc/docker/daemon.json

# DNS 配置
cat /etc/systemd/resolved.conf.d/dns_servers.conf

# 查看 Docker 日志
journalctl -u docker --no-pager -n 100
```

---

## 📋 快速修复命令

### 完全重置 Docker

```bash
# 停止 Docker
sudo systemctl stop docker

# 清理所有数据 (谨慎使用!)
sudo rm -rf /var/lib/docker/*
sudo rm -rf /var/lib/containerd/*

# 重新配置
sudo ./docker/fix-docker-dns.sh

# 重启
sudo systemctl start docker
```

### 恢复默认配置

```bash
# 恢复 DNS 配置
sudo cp /etc/systemd/resolved.conf.backup /etc/systemd/resolved.conf 2>/dev/null
sudo systemctl restart systemd-resolved

# 恢复 Docker 配置
sudo cp /etc/docker/daemon.json.backup /etc/docker/daemon.json 2>/dev/null
sudo systemctl restart docker
```

---

## 📞 获取帮助

### 查看日志

```bash
# Docker 日志
journalctl -u docker -f

# 容器日志
docker logs <container-name>

# 系统日志
journalctl -xe
```

### 测试连接

```bash
# 测试 Docker Hub 连接
curl -I https://registry-1.docker.io/v2/

# 测试镜像源连接
curl -I https://docker.m.daocloud.io/v2/

# 运行测试容器
docker run --rm hello-world
```

---

## ✅ 验证修复

运行以下命令验证 Docker 正常工作:

```bash
# 1. 检查服务状态
systemctl is-active docker

# 2. 查看版本
docker --version

# 3. 拉取测试镜像
docker pull hello-world

# 4. 运行测试容器
docker run --rm hello-world

# 5. 查看镜像源
docker info | grep -A 10 "Registry Mirrors"
```

如果所有命令都成功,说明 Docker 已正常工作!

---

## 📚 相关文档

- [快速上手指南](../QUICKSTART.md)
- [Docker 详细文档](DOCKER.md)
- [多架构支持](MULTIARCH.md)
- [安装脚本](install-docker.sh)
- [DNS 修复脚本](fix-docker-dns.sh)
