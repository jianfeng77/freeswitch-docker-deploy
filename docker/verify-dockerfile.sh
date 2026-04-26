#!/bin/bash
# Dockerfile 包名修复和验证脚本

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Dockerfile 包名修复和验证${NC}"
echo -e "${BLUE}========================================${NC}"

PROJECT_DIR="/home/gyt/work/projects/freeswitch"
cd "$PROJECT_DIR"

# 步骤1: 显示修复内容
echo -e "\n${YELLOW}[1/4] 修复内容:${NC}"
echo -e "  ${RED}✗ libavresample-dev${NC} → ${GREEN}✓ libswresample-dev${NC}"
echo -e "  ${RED}✗ libg7221-dev${NC}      → ${GREEN}✓ libbcg729-dev${NC}"

# 步骤2: 验证 Dockerfile 语法
echo -e "\n${YELLOW}[2/4] 验证 Dockerfile 语法...${NC}"

if grep -q "libswresample-dev" docker/Dockerfile.build && \
   grep -q "libbcg729-dev" docker/Dockerfile.build; then
    echo -e "${GREEN}✓ Dockerfile 已更新${NC}"
else
    echo -e "${RED}✗ Dockerfile 未正确更新${NC}"
    exit 1
fi

# 检查是否还有旧包名
if grep -q "libavresample-dev\|libg7221-dev" docker/Dockerfile.build; then
    echo -e "${RED}✗ Dockerfile 中仍有旧包名${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Dockerfile 验证通过${NC}"

# 步骤3: 清理旧的构建缓存
echo -e "\n${YELLOW}[3/4] 清理旧的构建缓存...${NC}"

docker builder prune -f 2>/dev/null || true
echo -e "${GREEN}✓ 缓存已清理${NC}"

# 步骤4: 测试构建
echo -e "\n${YELLOW}[4/4] 测试构建 Docker 镜像...${NC}"

echo -e "${BLUE}开始构建 (这可能需要几分钟)...${NC}"

if docker build -f docker/Dockerfile.build \
   -t freeswitch-build:test \
   --progress=plain \
   . 2>&1 | tee /tmp/docker-build.log; then
    
    echo -e "\n${GREEN}========================================${NC}"
    echo -e "${GREEN}✓ 构建成功!${NC}"
    echo -e "${GREEN}========================================${NC}"
    
    # 验证镜像
    echo -e "\n${BLUE}验证镜像内容...${NC}"
    
    if docker run --rm freeswitch-build:test dpkg -l | grep -q "libswresample"; then
        echo -e "${GREEN}✓ libswresample-dev 已安装${NC}"
    fi
    
    if docker run --rm freeswitch-build:test dpkg -l | grep -q "libbcg729"; then
        echo -e "${GREEN}✓ libbcg729-dev 已安装${NC}"
    fi
    
    echo -e "\n${YELLOW}镜像信息:${NC}"
    docker images | grep freeswitch-build
    
    echo -e "\n${YELLOW}下一步:${NC}"
    echo "  1. 正式构建: ./docker/docker.sh build"
    echo "  2. 下载代码: ./docker/download-freeswitch.sh"
    echo "  3. 启动编译: ./docker/docker.sh start-build"
    
else
    echo -e "\n${RED}========================================${NC}"
    echo -e "${RED}✗ 构建失败${NC}"
    echo -e "${RED}========================================${NC}"
    
    echo -e "\n${YELLOW}错误日志已保存到: /tmp/docker-build.log${NC}"
    echo -e "\n${YELLOW}查看最后 50 行错误:${NC}"
    tail -50 /tmp/docker-build.log
    
    echo -e "\n${YELLOW}常见原因:${NC}"
    echo "  1. 网络连接问题 (DNS/镜像源)"
    echo "  2. Docker 服务未正常运行"
    echo "  3. 磁盘空间不足"
    
    echo -e "\n${YELLOW}建议:${NC}"
    echo "  - 运行修复脚本: sudo ./docker/fix-docker-dns.sh"
    echo "  - 查看完整日志: cat /tmp/docker-build.log"
    echo "  - 查看故障排查: cat docker/TROUBLESHOOTING.md"
    
    exit 1
fi
