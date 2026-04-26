#!/bin/bash
# Docker CE 快速安装脚本 (使用阿里云镜像源)
# 适用于 Ubuntu/Debian 系统

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Docker CE 快速安装脚本${NC}"
echo -e "${BLUE}  使用阿里云镜像源${NC}"
echo -e "${BLUE}========================================${NC}"

# 检查是否为 root 用户
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}请使用 root 用户或 sudo 运行此脚本${NC}"
    echo "用法: sudo $0"
    exit 1
fi

# 询问使用哪个镜像源
echo -e "\n${YELLOW}请选择 Docker 安装源:${NC}"
echo "1) 阿里云镜像源 (推荐国内用户)"
echo "2) Docker 官方源 (海外用户)"
read -p "请输入选项 [1/2] (默认: 1): " source_choice

case ${source_choice:-1} in
    1)
        DOCKER_URL="https://mirrors.aliyun.com/docker-ce/linux/ubuntu"
        echo -e "${GREEN}使用阿里云镜像源${NC}"
        ;;
    2)
        DOCKER_URL="https://download.docker.com/linux/ubuntu"
        echo -e "${GREEN}使用 Docker 官方源${NC}"
        ;;
    *)
        DOCKER_URL="https://mirrors.aliyun.com/docker-ce/linux/ubuntu"
        echo -e "${GREEN}使用阿里云镜像源 (默认)${NC}"
        ;;
esac

# 步骤1: 卸载旧版本
echo -e "\n${YELLOW}[1/6] 卸载旧版本 Docker...${NC}"
apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
echo -e "${GREEN}✓ 旧版本已卸载${NC}"

# 步骤2: 安装依赖
echo -e "\n${YELLOW}[2/6] 安装依赖...${NC}"
apt-get update
apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release
echo -e "${GREEN}✓ 依赖已安装${NC}"

# 步骤3: 添加 GPG 密钥
echo -e "\n${YELLOW}[3/6] 添加 Docker GPG 密钥...${NC}"
mkdir -p /etc/apt/keyrings
curl -fsSL "${DOCKER_URL}/gpg" | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg
echo -e "${GREEN}✓ GPG 密钥已添加${NC}"

# 步骤4: 设置仓库
echo -e "\n${YELLOW}[4/6] 设置 Docker 仓库...${NC}"
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] ${DOCKER_URL} \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
echo -e "${GREEN}✓ 仓库已设置${NC}"

# 步骤5: 安装 Docker CE
echo -e "\n${YELLOW}[5/6] 安装 Docker CE...${NC}"
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
echo -e "${GREEN}✓ Docker CE 已安装${NC}"

# 步骤6: 配置镜像加速器
echo -e "\n${YELLOW}[6/6] 配置 Docker 镜像加速器...${NC}"
read -p "是否配置 Docker 镜像加速器? (推荐) [Y/n]: " configure_mirror

if [ "${configure_mirror:-Y}" != "n" ] && [ "${configure_mirror:-Y}" != "N" ]; then
    echo -e "\n${YELLOW}请选择镜像加速器:${NC}"
    echo "1) 中科大镜像"
    echo "2) 网易镜像"
    echo "3) 百度镜像"
    echo "4) 使用多个镜像 (推荐)"
    read -p "请输入选项 [1-4] (默认: 4): " mirror_choice
    
    case ${mirror_choice:-4} in
        1)
            MIRROR="https://docker.mirrors.ustc.edu.cn"
            ;;
        2)
            MIRROR="https://hub-mirror.c.163.com"
            ;;
        3)
            MIRROR="https://mirror.baidubce.com"
            ;;
        *)
            MIRROR='["https://docker.mirrors.ustc.edu.cn", "https://hub-mirror.c.163.com", "https://mirror.baidubce.com"]'
            ;;
    esac
    
    mkdir -p /etc/docker
    
    if [ ${mirror_choice:-4} -eq 4 ]; then
        cat > /etc/docker/daemon.json << EOF
{
  "registry-mirrors": ${MIRROR},
  "builder": {
    "gc": {
      "enabled": true,
      "defaultKeepStorage": "20GB"
    }
  }
}
EOF
    else
        cat > /etc/docker/daemon.json << EOF
{
  "registry-mirrors": ["${MIRROR}"],
  "builder": {
    "gc": {
      "enabled": true,
      "defaultKeepStorage": "20GB"
    }
  }
}
EOF
    fi
    
    systemctl daemon-reload
    systemctl restart docker
    echo -e "${GREEN}✓ 镜像加速器已配置${NC}"
else
    echo -e "${YELLOW}跳过镜像加速器配置${NC}"
fi

# 配置用户组
echo -e "\n${YELLOW}配置 Docker 用户组...${NC}"
if id -nG "$SUDO_USER" 2>/dev/null | grep -qw "docker"; then
    echo -e "${GREEN}✓ 用户 $SUDO_USER 已在 docker 组中${NC}"
else
    usermod -aG docker $SUDO_USER
    echo -e "${GREEN}✓ 用户 $SUDO_USER 已添加到 docker 组${NC}"
    echo -e "${YELLOW}! 请重新登录或运行 'newgrp docker' 使配置生效${NC}"
fi

# 启动并启用 Docker 服务
echo -e "\n${YELLOW}启动 Docker 服务...${NC}"
systemctl enable docker
systemctl start docker
echo -e "${GREEN}✓ Docker 服务已启动${NC}"

# 验证安装
echo -e "\n${BLUE}========================================${NC}"
echo -e "${BLUE}  验证安装${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "\n${YELLOW}Docker 版本:${NC}"
docker --version
echo -e "\n${YELLOW}Buildx 版本:${NC}"
docker buildx version
echo -e "\n${YELLOW}Compose 版本:${NC}"
docker compose version

# 测试运行
echo -e "\n${YELLOW}运行测试容器...${NC}"
if docker run --rm hello-world 2>/dev/null; then
    echo -e "\n${GREEN}========================================${NC}"
    echo -e "${GREEN}✓ Docker CE 安装成功!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo -e "\n${YELLOW}下一步:${NC}"
    echo "  1. 重新登录或运行: newgrp docker"
    echo "  2. 测试命令: docker run --rm hello-world"
    echo "  3. 查看镜像加速器: docker info | grep -A 10 'Registry Mirrors'"
    echo ""
else
    echo -e "\n${YELLOW}========================================${NC}"
    echo -e "${YELLOW}! Docker 已安装，但测试容器运行失败${NC}"
    echo -e "${YELLOW}========================================${NC}"
    echo -e "\n${YELLOW}可能的原因:${NC}"
    echo "  - 网络连接问题"
    echo "  - Docker 服务未正常启动"
    echo "  - 防火墙设置"
    echo -e "\n${YELLOW}建议:${NC}"
    echo "  - 检查 Docker 服务: systemctl status docker"
    echo "  - 查看日志: journalctl -u docker"
fi
