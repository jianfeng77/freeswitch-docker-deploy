#!/bin/bash
# Docker DNS 和镜像源修复脚本

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Docker DNS 和镜像源修复脚本${NC}"
echo -e "${BLUE}========================================${NC}"

# 检查 root 权限
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}请使用 root 用户或 sudo 运行此脚本${NC}"
    echo "用法: sudo $0"
    exit 1
fi

# 步骤1: 修复 DNS 配置
echo -e "\n${YELLOW}[1/4] 修复 DNS 配置...${NC}"

# 备份原始配置
cp /etc/systemd/resolved.conf /etc/systemd/resolved.conf.backup 2>/dev/null || true

# 配置 DNS 服务器
mkdir -p /etc/systemd/resolved.conf.d
cat > /etc/systemd/resolved.conf.d/dns_servers.conf << 'EOF'
[Resolve]
DNS=8.8.8.8 114.114.114.114 223.5.5.5
FallbackDNS=8.8.4.4 1.1.1.1
Domains=~.
EOF

# 重启 DNS 服务
systemctl restart systemd-resolved

echo -e "${GREEN}✓ DNS 配置已更新${NC}"

# 测试 DNS
echo -e "\n${YELLOW}测试 DNS 解析...${NC}"
if ping -c 1 -W 2 8.8.8.8 > /dev/null 2>&1; then
    echo -e "${GREEN}✓ 网络连接正常${NC}"
else
    echo -e "${RED}✗ 网络连接失败,请检查网络${NC}"
    exit 1
fi

# 步骤2: 更新 Docker 镜像源配置
echo -e "\n${YELLOW}[2/4] 更新 Docker 镜像源配置...${NC}"

# 备份原始配置
cp /etc/docker/daemon.json /etc/docker/daemon.json.backup 2>/dev/null || true

# 创建新的镜像源配置
cat > /etc/docker/daemon.json << 'EOF'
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

echo -e "${GREEN}✓ Docker 镜像源配置已更新${NC}"

# 步骤3: 重启 Docker 服务
echo -e "\n${YELLOW}[3/4] 重启 Docker 服务...${NC}"

systemctl daemon-reload
systemctl restart docker

echo -e "${GREEN}✓ Docker 服务已重启${NC}"

# 步骤4: 验证配置
echo -e "\n${YELLOW}[4/4] 验证配置...${NC}"

echo -e "\n${BLUE}Docker 版本:${NC}"
docker --version

echo -e "\n${BLUE}DNS 解析测试:${NC}"
if nslookup docker.m.daocloud.io > /dev/null 2>&1; then
    echo -e "${GREEN}✓ DNS 解析正常${NC}"
else
    echo -e "${YELLOW}! DNS 解析可能仍有问题${NC}"
fi

echo -e "\n${BLUE}Docker 镜像源:${NC}"
docker info 2>/dev/null | grep -A 10 "Registry Mirrors" || echo "无法获取镜像源信息"

echo -e "\n${BLUE}测试拉取镜像:${NC}"
if docker pull hello-world > /dev/null 2>&1; then
    echo -e "${GREEN}✓ 成功拉取 hello-world 镜像${NC}"
    docker run --rm hello-world > /dev/null 2>&1
    echo -e "${GREEN}✓ 测试容器运行成功${NC}"
else
    echo -e "${YELLOW}! 拉取镜像失败,可能需要手动测试${NC}"
    echo -e "${YELLOW}  尝试: docker pull hello-world${NC}"
fi

# 总结
echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}✓ 修复完成!${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "\n${YELLOW}已完成的修复:${NC}"
echo "  1. ✅ 配置了可靠的 DNS 服务器 (8.8.8.8, 114.114.114.114, 223.5.5.5)"
echo "  2. ✅ 更新了 Docker 镜像源 (使用更稳定的镜像)"
echo "  3. ✅ 重启了 Docker 服务"
echo "  4. ✅ 验证了配置"
echo -e "\n${YELLOW}新的镜像源:${NC}"
echo "  - https://docker.m.daocloud.io"
echo "  - https://dockerproxy.com"
echo "  - https://docker.mirrors.sjtug.sjtu.edu.cn"
echo -e "\n${YELLOW}下一步:${NC}"
echo "  - 继续构建 Docker 镜像: ./docker/docker.sh build"
echo "  - 查看日志: docker logs <container-name>"
echo "  - 查看 Docker 信息: docker info"
echo ""
