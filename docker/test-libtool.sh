#!/bin/bash

# 测试 libtool 是否正常工作

echo "=== 测试 libtool ==="

echo ""
echo "1. 检查 libtool 包是否安装:"
dpkg -l | grep libtool

echo ""
echo "2. 检查 libtool 命令是否在 PATH 中:"
which libtool 2>/dev/null || echo "❌ libtool 命令不在 PATH 中"
which libtoolize 2>/dev/null || echo "❌ libtoolize 命令不在 PATH 中"

echo ""
echo "3. 测试 libtool 命令:"
libtool --version 2>/dev/null || echo "❌ libtool 命令执行失败"
libtoolize --version 2>/dev/null || echo "❌ libtoolize 命令执行失败"

echo ""
echo "4. 检查 libtool 实际安装位置:"
find /usr -name "libtool" -type f 2>/dev/null
find /usr -name "libtoolize" -type f 2>/dev/null

echo ""
echo "5. 检查 PATH 环境变量:"
echo $PATH

echo ""
echo "6. 测试 bootstrap.sh 的 libtool 检测:"
cd /home/freeswitch/freeswitch-src
grep -n "libtool" bootstrap.sh | head -10
