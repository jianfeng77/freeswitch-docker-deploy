#!/bin/bash
# FreeSWITCH 代码自动下载脚本 (支持国内镜像源)

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  FreeSWITCH 代码下载脚本${NC}"
echo -e "${BLUE}  支持国内镜像源加速${NC}"
echo -e "${BLUE}========================================${NC}"

# 项目根目录
PROJECT_DIR="/home/gyt/work/projects/freeswitch"
CODE_DIR="freeswitch-code"

# 可用的镜像源 (按优先级排序)
MIRRORS=(
    "https://gitee.com/mirrors/freeswitch.git|Gitee (推荐)"
    "https://gitcode.com/mirrors/signalwire/freeswitch.git|GitCode"
    "https://hub.fastgit.org/signalwire/freeswitch.git|FastGit"
    "https://github.com/signalwire/freeswitch.git|GitHub (原始)"
)

# 解析参数
VERSION="${1:-v1.10.12}"
SHALLOW="${2:-yes}"

# 检查是否已存在
if [ -d "$PROJECT_DIR/$CODE_DIR/.git" ]; then
    echo -e "\n${YELLOW}⚠️  检测到已存在的 FreeSWITCH 代码目录${NC}"
    read -p "是否删除并重新下载? [y/N]: " confirm
    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        echo -e "${YELLOW}删除旧代码...${NC}"
        rm -rf "$PROJECT_DIR/$CODE_DIR"
    else
        echo -e "${YELLOW}退出脚本${NC}"
        exit 0
    fi
fi

# 测试镜像源速度
echo -e "\n${YELLOW}[1/3] 测试镜像源速度...${NC}"

FASTEST_MIRROR=""
FASTEST_TIME=999999

for mirror_info in "${MIRRORS[@]}"; do
    IFS='|' read -r mirror_url mirror_name <<< "$mirror_info"
    
    echo -e "  测试: ${mirror_name}"
    
    # 使用 timeout 测试连接速度
    start_time=$(date +%s%N)
    if timeout 5 git ls-remote --heads "$mirror_url" > /dev/null 2>&1; then
        end_time=$(date +%s%N)
        elapsed=$(( (end_time - start_time) / 1000000 ))
        
        echo -e "  ${GREEN}✓ 可用 (${elapsed}ms)${NC}"
        
        if [ $elapsed -lt $FASTEST_TIME ]; then
            FASTEST_TIME=$elapsed
            FASTEST_MIRROR="$mirror_url"
            FASTEST_NAME="$mirror_name"
        fi
    else
        echo -e "  ${RED}✗ 不可用或超时${NC}"
    fi
done

if [ -z "$FASTEST_MIRROR" ]; then
    echo -e "\n${RED}✗ 所有镜像源都不可用,请检查网络连接${NC}"
    exit 1
fi

echo -e "\n${GREEN}✓ 选择最快的镜像源: ${FASTEST_NAME}${NC}"
echo -e "  URL: ${FASTEST_MIRROR}"

# 下载代码
echo -e "\n${YELLOW}[2/3] 下载 FreeSWITCH 代码...${NC}"
echo -e "  镜像源: ${FASTEST_NAME}"
echo -e "  版本: ${VERSION}"

cd "$PROJECT_DIR"

if [ "$SHALLOW" = "yes" ]; then
    echo -e "  模式: 浅克隆 (更快)"
    git clone --depth 1 "$FASTEST_MIRROR" "$CODE_DIR"
else
    echo -e "  模式: 完整克隆"
    git clone "$FASTEST_MIRROR" "$CODE_DIR"
fi

# 切换到指定版本
echo -e "\n${YELLOW}[3/3] 切换到版本 ${VERSION}...${NC}"

cd "$CODE_DIR"

# 检查版本是否存在
if git tag -l | grep -q "^${VERSION}$"; then
    git checkout "$VERSION"
    echo -e "${GREEN}✓ 已切换到 ${VERSION}${NC}"
else
    echo -e "${YELLOW}! 版本 ${VERSION} 不存在,使用 master 分支${NC}"
    echo -e "${YELLOW}  可用版本:${NC}"
    git tag -l | tail -10
fi

cd "$PROJECT_DIR"

# 验证下载
echo -e "\n${BLUE}验证下载...${NC}"

if [ -f "$CODE_DIR/bootstrap.sh" ] && [ -d "$CODE_DIR/src" ]; then
    echo -e "${GREEN}✓ 代码下载成功!${NC}"
    
    # 显示文件结构
    echo -e "\n${BLUE}FreeSWITCH 代码结构:${NC}"
    ls -la "$CODE_DIR/" | head -15
    
    # 显示版本信息
    echo -e "\n${BLUE}版本信息:${NC}"
    cd "$CODE_DIR"
    git describe --tags 2>/dev/null || echo "未标记版本"
    echo "分支: $(git branch --show-current)"
    echo "提交: $(git log --oneline -1)"
    cd "$PROJECT_DIR"
    
    # 统计信息
    echo -e "\n${BLUE}代码统计:${NC}"
    echo "  文件数: $(find "$CODE_DIR" -type f | wc -l)"
    echo "  代码行数: $(find "$CODE_DIR" -name "*.c" -o -name "*.h" | xargs wc -l 2>/dev/null | tail -1 || echo "N/A")"
    
else
    echo -e "${RED}✗ 代码下载可能不完整${NC}"
    echo -e "${YELLOW}请手动检查: ls -la $CODE_DIR/${NC}"
    exit 1
fi

# 总结
echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}✓ FreeSWITCH 代码下载完成!${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "\n${YELLOW}代码位置:${NC}"
echo "  ${PROJECT_DIR}/${CODE_DIR}"
echo -e "\n${YELLOW}下一步:${NC}"
echo "  1. 构建 Docker 镜像: ./docker/docker.sh build"
echo "  2. 启动编译环境: ./docker/docker.sh start-build"
echo "  3. 进入容器: docker exec -it freeswitch-build bash"
echo -e "\n${YELLOW}查看文档:${NC}"
echo "  - 快速上手: cat QUICKSTART.md"
echo "  - 国内镜像源: cat docker/DOMESTIC_MIRRORS.md"
echo ""
