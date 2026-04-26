#!/bin/bash
# 多架构支持测试脚本

set -e

echo "========================================"
echo "  FreeSWITCH 多架构支持测试"
echo "========================================"

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 测试函数
test_arch() {
    local arch=$1
    local expected=$2
    
    echo -e "\n${YELLOW}测试架构: ${arch}${NC}"
    
    # 检查 Docker 是否支持该架构
    if docker buildx inspect --bootstrap > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Docker Buildx 可用${NC}"
    else
        echo -e "${RED}✗ Docker Buildx 不可用，请先安装${NC}"
        return 1
    fi
    
    # 测试拉取基础镜像
    echo "测试拉取 ${arch} 基础镜像..."
    if docker pull --platform "$arch" ubuntu:22.04 > /dev/null 2>&1; then
        echo -e "${GREEN}✓ 成功拉取 ${arch} 基础镜像${NC}"
    else
        echo -e "${RED}✗ 无法拉取 ${arch} 基础镜像${NC}"
        return 1
    fi
    
    # 测试运行简单命令
    echo "测试运行 ${arch} 容器..."
    result=$(docker run --rm --platform "$arch" ubuntu:22.04 uname -m 2>/dev/null)
    if [ "$result" = "$expected" ]; then
        echo -e "${GREEN}✓ ${arch} 容器运行正常 (架构: $result)${NC}"
    else
        echo -e "${RED}✗ ${arch} 容器运行异常 (期望: $expected, 实际: $result)${NC}"
        return 1
    fi
    
    return 0
}

echo -e "\n${YELLOW}环境检查...${NC}"

# 检查 Docker 版本
docker_version=$(docker --version 2>/dev/null)
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Docker 已安装: $docker_version${NC}"
else
    echo -e "${RED}✗ Docker 未安装${NC}"
    exit 1
fi

# 检查 Buildx
if command -v docker-buildx > /dev/null 2>&1 || docker buildx version > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Docker Buildx 已安装${NC}"
else
    echo -e "${YELLOW}! Docker Buildx 未安装 (可选，用于多架构构建)${NC}"
fi

# 检查 QEMU
echo -e "\n${YELLOW}检查 QEMU 支持...${NC}"
if docker run --rm --privileged multiarch/qemu-user-static --reset -p yes > /dev/null 2>&1; then
    echo -e "${GREEN}✓ QEMU 模拟器已配置${NC}"
else
    echo -e "${YELLOW}! QEMU 模拟器未配置 (交叉编译需要)${NC}"
    echo -e "${YELLOW}  运行: docker run --rm --privileged multiarch/qemu-user-static --reset -p yes${NC}"
fi

# 测试各架构
echo -e "\n${YELLOW}开始架构测试...${NC}"

failed=0

test_arch "linux/amd64" "x86_64" || ((failed++))
test_arch "linux/arm64" "aarch64" || ((failed++))
test_arch "linux/arm/v7" "armv7l" || ((failed++))

# 总结
echo -e "\n========================================"
if [ $failed -eq 0 ]; then
    echo -e "${GREEN}✓ 所有架构测试通过!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo -e "\n${YELLOW}下一步:${NC}"
    echo "  - 构建默认架构: ./docker/docker.sh build"
    echo "  - 构建特定架构: ./docker/docker.sh build --platform linux/arm64"
    echo "  - 构建所有架构: ./docker/docker.sh build-all --all-platforms"
    exit 0
else
    echo -e "${RED}✗ $failed 个架构测试失败${NC}"
    echo -e "${RED}========================================${NC}"
    echo -e "\n${YELLOW}建议:${NC}"
    echo "  - 安装 Docker Buildx: https://docs.docker.com/buildx/"
    echo "  - 配置 QEMU: docker run --rm --privileged multiarch/qemu-user-static --reset -p yes"
    exit 1
fi
