#!/bin/bash
# FreeSWITCH Docker 构建和部署脚本

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=====================================${NC}"
echo -e "${GREEN}  FreeSWITCH Docker 构建系统${NC}"
echo -e "${GREEN}=====================================${NC}"

# 检查 Docker 是否安装
if ! command -v docker &> /dev/null; then
    echo -e "${RED}错误: Docker 未安装${NC}"
    exit 1
fi

# 检查 docker-compose 是否安装
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo -e "${RED}错误: docker-compose 未安装${NC}"
    exit 1
fi

# 使用 docker compose (新版本) 或 docker-compose (旧版本)
if docker compose version &> /dev/null; then
    DOCKER_COMPOSE="docker compose"
else
    DOCKER_COMPOSE="docker-compose"
fi

usage() {
    echo -e "${CYAN}FreeSWITCH Docker 构建脚本${NC}"
    echo ""
    echo -e "${YELLOW}用法:${NC}"
    echo "  $0 [命令] [选项]"
    echo ""
    echo -e "${YELLOW}命令:${NC}"
    echo "  build         构建编译环境镜像 (默认 amd64)"
    echo "  deploy        构建部署环境镜像"
    echo "  build-all     构建所有平台的镜像"
    echo "  start-build   启动编译环境容器"
    echo "  start-deploy  启动部署环境容器"
    echo "  stop          停止所有容器"
    echo "  clean         清理所有容器和镜像"
    echo "  help          显示此帮助信息"
    echo ""
    echo -e "${YELLOW}选项:${NC}"
    echo "  --platform <平台>  指定构建平台 (默认: linux/amd64)"
    echo "                     支持: linux/amd64, linux/arm64, linux/arm/v7"
    echo "  --all-platforms    构建所有支持的平台镜像"
    echo ""
    echo -e "${YELLOW}镜像标签:${NC}"
    echo "  freeswitch-build:latest   (默认 amd64)"
    echo "  freeswitch-build:amd64     (x86_64)"
    echo "  freeswitch-build:arm64     (ARM64)"
    echo "  freeswitch-build:armv7    (ARMv7)"
    echo ""
    echo -e "${YELLOW}示例:${NC}"
    echo "  $0 build                          # 构建默认平台 (amd64)"
    echo "  $0 build --platform linux/arm64   # 构建 arm64 平台"
    echo "  $0 build-all --all-platforms      # 构建所有平台"
    echo "  $0 deploy --platform linux/arm64   # 构建 arm64 部署镜像"
    echo ""
    echo -e "${CYAN}文档:${NC}"
    echo "  详细文档: docker/DOCKER.md"
    echo "  故障排查: docker/TROUBLESHOOTING.md"
    echo "  文档索引: docs/SUMMARY.md"
}

build_build_image() {
    local platform="${1:-linux/amd64}"
    local all_platforms="$2"
    
    if [ "$all_platforms" = "--all-platforms" ]; then
        echo -e "${GREEN}[1/1] 构建所有平台的编译环境镜像...${NC}"
        
        # 清理旧的多架构构建器
        docker buildx create --use default 2>/dev/null || true
        
        # 构建所有架构的镜像，带架构标签
        docker buildx build --platform linux/amd64,linux/arm64,linux/arm/v7 \
            -f docker/Dockerfile.build \
            -t freeswitch-build:latest \
            -t freeswitch-build:amd64 \
            -t freeswitch-build:arm64 \
            -t freeswitch-build:armv7 \
            --push .
        
        echo -e "${GREEN}✓ 所有平台的编译环境镜像构建完成${NC}"
        echo -e "${YELLOW}镜像标签:${NC}"
        echo "  - freeswitch-build:latest  (默认 amd64)"
        echo "  - freeswitch-build:amd64  (x86_64 架构)"
        echo "  - freeswitch-build:arm64  (ARM64 架构)"
        echo "  - freeswitch-build:armv7  (ARMv7 架构)"
    else
        echo -e "${GREEN}[1/1] 构建 ${platform} 平台的编译环境镜像...${NC}"
        
        # 根据平台生成标签
        local arch_tag="${platform//\//_}"
        local arch_name=""
        case "$platform" in
            linux/amd64)  arch_name="x86_64" ;;
            linux/arm64)   arch_name="ARM64" ;;
            linux/arm/v7)  arch_name="ARMv7" ;;
            *)             arch_name="$platform" ;;
        esac
        
        docker build --platform "$platform" \
            -f docker/Dockerfile.build \
            -t freeswitch-build:latest \
            -t freeswitch-build:${arch_tag} \
            -t freeswitch-build:${arch_name,,} \
            .
        
        echo -e "${GREEN}✓ ${platform} (${arch_name}) 平台的编译环境镜像构建完成${NC}"
        echo -e "${YELLOW}镜像标签:${NC}"
        echo "  - freeswitch-build:latest      (默认)"
        echo "  - freeswitch-build:${arch_tag}  (平台标识)"
        echo "  - freeswitch-build:${arch_name,,} (架构名)"
    fi
}

build_deploy_image() {
    local platform="${1:-linux/amd64}"
    local all_platforms="$2"
    
    echo -e "${YELLOW}准备部署文件...${NC}"
    
    # 创建必要的目录结构
    mkdir -p deploy/freeswitch-config
    mkdir -p deploy/freeswitch-bin
    mkdir -p deploy/freeswitch-lib
    
    # 如果编译输出目录存在,复制文件
    if [ -d "build-output" ]; then
        echo -e "${GREEN}从 build-output 复制编译文件...${NC}"
        cp -r build-output/etc/freeswitch/* deploy/freeswitch-config/ 2>/dev/null || true
        cp -r build-output/bin/* deploy/freeswitch-bin/ 2>/dev/null || true
        cp -r build-output/lib/* deploy/freeswitch-lib/ 2>/dev/null || true
    else
        echo -e "${YELLOW}警告: build-output 目录不存在,请先在编译环境中编译 FreeSWITCH${NC}"
        echo -e "${YELLOW}提示: 运行 './$(basename $0) start-build' 启动编译环境${NC}"
        exit 1
    fi
    
    if [ "$all_platforms" = "--all-platforms" ]; then
        echo -e "${GREEN}[1/1] 构建所有平台的部署环境镜像...${NC}"
        
        # 清理旧的多架构构建器
        docker buildx create --use default 2>/dev/null || true
        
        # 构建所有架构的镜像，带架构标签
        docker buildx build --platform linux/amd64,linux/arm64,linux/arm/v7 \
            -f docker/Dockerfile.deploy \
            -t freeswitch-deploy:latest \
            -t freeswitch-deploy:amd64 \
            -t freeswitch-deploy:arm64 \
            -t freeswitch-deploy:armv7 \
            --push .
        
        echo -e "${GREEN}✓ 所有平台的部署环境镜像构建完成${NC}"
        echo -e "${YELLOW}镜像标签:${NC}"
        echo "  - freeswitch-deploy:latest  (默认 amd64)"
        echo "  - freeswitch-deploy:amd64  (x86_64 架构)"
        echo "  - freeswitch-deploy:arm64  (ARM64 架构)"
        echo "  - freeswitch-deploy:armv7  (ARMv7 架构)"
    else
        echo -e "${GREEN}[1/1] 构建 ${platform} 平台的部署环境镜像...${NC}"
        
        # 根据平台生成标签
        local arch_tag="${platform//\//_}"
        local arch_name=""
        case "$platform" in
            linux/amd64)  arch_name="x86_64" ;;
            linux/arm64)   arch_name="ARM64" ;;
            linux/arm/v7)  arch_name="ARMv7" ;;
            *)             arch_name="$platform" ;;
        esac
        
        docker build --platform "$platform" \
            -f docker/Dockerfile.deploy \
            -t freeswitch-deploy:latest \
            -t freeswitch-deploy:${arch_tag} \
            -t freeswitch-deploy:${arch_name,,} \
            .
        
        echo -e "${GREEN}✓ ${platform} (${arch_name}) 平台的部署环境镜像构建完成${NC}"
        echo -e "${YELLOW}镜像标签:${NC}"
        echo "  - freeswitch-deploy:latest       (默认)"
        echo "  - freeswitch-deploy:${arch_tag}  (平台标识)"
        echo "  - freeswitch-deploy:${arch_name,,} (架构名)"
    fi
}

start_build() {
    echo -e "${GREEN}启动编译环境...${NC}"
    $DOCKER_COMPOSE up -d freeswitch-build
    echo -e "${GREEN}✓ 编译环境已启动${NC}"
    echo -e "${YELLOW}进入容器: docker exec -it freeswitch-build bash${NC}"
    echo -e "${YELLOW}源码目录: /home/freeswitch/freeswitch-src${NC}"
}

start_deploy() {
    echo -e "${GREEN}启动部署环境...${NC}"
    
    # 创建必要的目录
    mkdir -p config/freeswitch
    mkdir -p logs/freeswitch
    mkdir -p media
    
    $DOCKER_COMPOSE up -d freeswitch-deploy
    echo -e "${GREEN}✓ 部署环境已启动${NC}"
    echo -e "${YELLOW}查看日志: docker logs -f freeswitch-deploy${NC}"
    echo -e "${YELLOW}进入容器: docker exec -it freeswitch-deploy bash${NC}"
}

stop_all() {
    echo -e "${YELLOW}停止所有容器...${NC}"
    $DOCKER_COMPOSE down
    echo -e "${GREEN}✓ 所有容器已停止${NC}"
}

clean_all() {
    echo -e "${YELLOW}清理所有容器和镜像...${NC}"
    $DOCKER_COMPOSE down -v --rmi all
    docker system prune -f
    echo -e "${GREEN}✓ 清理完成${NC}"
}

# 主逻辑
COMMAND="${1:-help}"
shift 2>/dev/null || true

# 解析选项
PLATFORM="linux/amd64"
ALL_PLATFORMS=""

for arg in "$@"; do
    case $arg in
        --platform)
            PLATFORM="$2"
            shift 2
            ;;
        --all-platforms)
            ALL_PLATFORMS="--all-platforms"
            shift
            ;;
    esac
done

case "$COMMAND" in
    build)
        build_build_image "$PLATFORM" "$ALL_PLATFORMS"
        ;;
    deploy)
        build_deploy_image "$PLATFORM" "$ALL_PLATFORMS"
        ;;
    build-all)
        build_build_image "$PLATFORM" "$ALL_PLATFORMS"
        build_deploy_image "$PLATFORM" "$ALL_PLATFORMS"
        ;;
    start-build)
        start_build
        ;;
    start-deploy)
        start_deploy
        ;;
    stop)
        stop_all
        ;;
    clean)
        clean_all
        ;;
    help|--help|-h)
        usage
        ;;
    *)
        echo -e "${RED}未知命令: $COMMAND${NC}"
        usage
        exit 1
        ;;
esac
