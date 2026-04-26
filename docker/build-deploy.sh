#!/bin/bash

# FreeSWITCH 部署镜像构建脚本
# 用途: 从编译镜像构建干净的部署镜像

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查编译镜像是否存在
check_build_image() {
    log_info "检查编译镜像..."
    if ! docker images | grep -q "freeswitch-build"; then
        log_error "编译镜像不存在，请先运行: ./docker/docker.sh build"
        exit 1
    fi
    log_info "编译镜像存在 ✓"
}

# 检查编译容器中是否已编译
check_compiled() {
    log_info "检查 FreeSWITCH 是否已编译..."
    if docker exec freeswitch-build test -f /usr/local/freeswitch/bin/freeswitch 2>/dev/null; then
        log_info "FreeSWITCH 已编译 ✓"
        return 0
    else
        log_warn "FreeSWITCH 未编译，是否现在编译？(y/n)"
        read -r answer
        if [ "$answer" = "y" ] || [ "$answer" = "Y" ]; then
            compile_freeswitch
        else
            log_error "无法构建部署镜像，需要先编译 FreeSWITCH"
            exit 1
        fi
    fi
}

# 编译 FreeSWITCH
compile_freeswitch() {
    log_info "编译 FreeSWITCH..."
    
    # 检查容器是否运行
    if ! docker ps | grep -q freeswitch-build; then
        log_warn "编译容器未运行，正在启动..."
        cd "$PROJECT_DIR"
        ./docker/docker.sh start-build
    fi
    
    # 编译
    docker exec freeswitch-build bash -c "
        cd /home/freeswitch/freeswitch-src && \
        ./bootstrap.sh -j && \
        ./configure && \
        make -j\$(nproc) && \
        sudo make install
    "
    
    log_info "FreeSWITCH 编译完成 ✓"
}

# 构建部署镜像
build_deploy_image() {
    log_info "开始构建部署镜像..."
    
    cd "$PROJECT_DIR"
    
    # 生成标签
    TAG="latest"
    DATE_TAG="$(date +%Y%m%d-%H%M%S)"
    
    docker build \
        -f docker/Dockerfile.deploy.new \
        -t freeswitch-deploy:${TAG} \
        -t freeswitch-deploy:${DATE_TAG} \
        .
    
    if [ $? -eq 0 ]; then
        log_info "部署镜像构建成功 ✓"
        
        # 显示镜像大小
        log_info "镜像大小:"
        docker images | grep freeswitch-deploy | head -n 2
        
        # 对比编译镜像
        echo ""
        log_info "镜像对比:"
        echo -e "  ${YELLOW}编译镜像:${NC}"
        docker images | grep freeswitch-build | head -n 1 | awk '{print "    " $1 ":" $2 "  " $7}'
        echo -e "  ${GREEN}部署镜像:${NC}"
        docker images | grep freeswitch-deploy | head -n 1 | awk '{print "    " $1 ":" $2 "  " $7}'
    else
        log_error "部署镜像构建失败 ✗"
        exit 1
    fi
}

# 清理旧镜像
cleanup_old_images() {
    log_warn "是否清理旧的部署镜像？(y/n)"
    read -r answer
    if [ "$answer" = "y" ] || [ "$answer" = "Y" ]; then
        log_info "清理旧镜像..."
        docker image prune -f --filter "label=freeswitch-deploy" 2>/dev/null || true
        log_info "清理完成 ✓"
    fi
}

# 显示使用说明
show_usage() {
    echo "使用方法:"
    echo "  $0              # 构建部署镜像"
    echo "  $0 --help       # 显示帮助"
    echo ""
    echo "说明:"
    echo "  1. 确保已构建编译镜像: ./docker/docker.sh build"
    echo "  2. 确保 FreeSWITCH 已编译（脚本会自动检查）"
    echo "  3. 运行此脚本构建部署镜像"
}

# 主函数
main() {
    echo "=================================="
    echo "  FreeSWITCH 部署镜像构建工具"
    echo "=================================="
    echo ""
    
    case "${1:-}" in
        --help|-h)
            show_usage
            exit 0
            ;;
        "")
            # 执行完整流程
            check_build_image
            check_compiled
            build_deploy_image
            cleanup_old_images
            
            echo ""
            log_info "=================================="
            log_info "  构建完成！"
            log_info "=================================="
            echo ""
            log_info "使用部署镜像:"
            echo "  docker run -d --name freeswitch-deploy \\"
            echo "    -p 5060:5060/tcp -p 5060:5060/udp \\"
            echo "    -p 8021:8021/tcp \\"
            echo "    freeswitch-deploy:latest"
            echo ""
            log_info "或使用 docker-compose:"
            echo "  docker-compose -f docker-compose.deploy.yml up -d"
            ;;
        *)
            log_error "未知参数: $1"
            show_usage
            exit 1
            ;;
    esac
}

# 运行主函数
main "$@"
