#!/bin/bash

# 清理错误的镜像

echo "清理错误的镜像..."

# 删除错误的镜像
sudo docker rmi freeswitch-freeswitch-build:latest 2>/dev/null || true

# 停止并删除旧容器
sudo docker stop freeswitch-build 2>/dev/null || true
sudo docker rm freeswitch-build 2>/dev/null || true

# 清理悬空镜像
sudo docker image prune -f

echo "清理完成!"
echo "现在可以使用 ./docker/docker.sh start-build 重新启动"
