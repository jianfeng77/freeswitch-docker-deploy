# FreeSWITCH Docker 完整工作流

## 概述

本文档详细说明从编译到部署的完整工作流程，适用于开发、测试和生产环境。

## 工作流总览

```
┌─────────────────────────────────────────────────────────┐
│                    完整工作流                           │
│                                                         │
│  1. 环境准备 → 2. 编译调试 → 3. 构建部署 → 4. 生产运行  │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## 第一阶段：环境准备

### 1.1 安装 Docker

```bash
# 使用项目提供的安装脚本（已配置阿里云镜像源）
cd /home/gyt/work/projects/freeswitch
sudo ./docker/install-docker.sh
```

### 1.2 下载 FreeSWITCH 源码

```bash
# 方式1: 使用自动下载脚本（推荐，智能选择最快镜像）
./docker/download-freeswitch.sh

# 方式2: 手动下载（Gitee 镜像，国内最快）
git clone https://gitee.com/mirrors/freeswitch.git freeswitch-code

# 方式3: GitHub 官方
git clone https://github.com/signalwire/freeswitch.git freeswitch-code
```

### 1.3 构建编译镜像

```bash
# 构建编译环境（包含所有编译工具和依赖）
./docker/docker.sh build

# 查看镜像
docker images | grep freeswitch-build
# 应该看到: freeswitch-build:latest (~2-3GB)
```

---

## 第二阶段：编译和调试

### 2.1 启动编译容器

```bash
# 启动并进入编译容器
./docker/docker.sh start-build
docker exec -it freeswitch-build bash
```

**容器环境说明**：
- 默认用户: `freeswitch`
- 工作目录: `/home/freeswitch/freeswitch-src`
- 所有编译工具已安装
- FreeSWITCH 源码已挂载

### 2.2 编译 FreeSWITCH

```bash
# 进入源码目录
cd /home/freeswitch/freeswitch-src

# 1. 生成配置文件
./bootstrap.sh -j

# 2. 配置编译选项
./configure

# 3. 编译（使用所有 CPU 核心）
make -j$(nproc)

# 4. 安装（需要 root 权限）
sudo make install
```

**编译输出位置**：
- 可执行文件: `/usr/local/freeswitch/bin/`
- 配置文件: `/usr/local/freeswitch/conf/`
- 模块文件: `/usr/local/freeswitch/mod/`
- 日志目录: `/var/log/freeswitch/`

### 2.3 功能测试和调试

```bash
# 方式1: 前台运行（推荐调试时使用）
/usr/local/freeswitch/bin/freeswitch -foreground

# 方式2: 后台运行
/usr/local/freeswitch/bin/freeswitch -nonat

# 打开新终端，连接控制台
docker exec -it freeswitch-build bash
/usr/local/freeswitch/bin/fs_cli

# 在 fs_cli 中执行命令
freeswitch@internal> status
freeswitch@internal> sofia status
freeswitch@internal> show channels
freeswitch@internal> help
```

### 2.4 代码修改和重新编译

```bash
# 1. 停止 FreeSWITCH（Ctrl+C 或 fs_cli 中 shutdown）

# 2. 修改代码
vim src/mod/endpoints/mod_sofia/sofia.c

# 3. 重新编译（增量编译，速度快）
make -j$(nproc)
sudo make install

# 4. 重新启动测试
/usr/local/freeswitch/bin/freeswitch -foreground
```

### 2.5 常见问题调试

```bash
# 查看 FreeSWITCH 日志
tail -f /var/log/freeswitch/freeswitch.log

# 查看系统日志
tail -f /var/log/syslog

# 检查端口占用
netstat -tlnp | grep 5060

# 检查模块加载
fs_cli -x "show modules"

# 重新加载配置
fs_cli -x "reloadxml"
fs_cli -x "reload mod_sofia"
```

---

## 第三阶段：构建部署镜像

### 3.1 确认编译完成

```bash
# 检查 FreeSWITCH 是否已编译
docker exec freeswitch-build test -f /usr/local/freeswitch/bin/freeswitch && echo "已编译" || echo "未编译"
```

### 3.2 一键构建部署镜像

```bash
# 使用自动化脚本（推荐）
./docker/build-deploy.sh

# 脚本会自动：
# 1. 检查编译镜像是否存在
# 2. 检查 FreeSWITCH 是否已编译
# 3. 构建干净的部署镜像
# 4. 显示镜像大小对比
```

### 3.3 手动构建部署镜像

```bash
# 使用多阶段构建 Dockerfile
docker build -f docker/Dockerfile.deploy.new \
    -t freeswitch-deploy:latest \
    -t freeswitch-deploy:$(date +%Y%m%d) \
    .

# 查看镜像大小
docker images | grep freeswitch
```

**镜像对比**：
```
freeswitch-build:latest   ~2.5GB  (编译镜像)
freeswitch-deploy:latest  ~350MB  (部署镜像)
```

### 3.4 部署镜像特点

| 特性 | 编译镜像 | 部署镜像 |
|------|---------|---------|
| 大小 | 2-3GB | 300-400MB |
| 编译工具 | ✅ 有 | ❌ 无 |
| 源码 | ✅ 有 | ❌ 无 |
| 头文件 | ✅ 有 | ❌ 无 |
| 调试符号 | ✅ 有 | ❌ 无 |
| 运行时库 | ✅ 有 | ✅ 有 |
| FreeSWITCH | ✅ 有 | ✅ 有 |

---

## 第四阶段：生产部署

### 4.1 准备配置文件

```bash
# 创建配置目录
mkdir -p config/freeswitch
mkdir -p logs
mkdir -p recordings
mkdir -p db

# 复制默认配置（可选）
docker run --rm -v $(pwd)/config:/mnt freeswitch-deploy:latest \
    cp -r /usr/local/freeswitch/conf /mnt/freeswitch

# 编辑配置文件
vim config/freeswitch/vars.xml
vim config/freeswitch/sip_profiles/external.xml
```

### 4.2 方式1: 使用 docker run

```bash
docker run -d \
    --name freeswitch-deploy \
    --restart unless-stopped \
    -p 5060:5060/tcp \
    -p 5060:5060/udp \
    -p 5080:5080/tcp \
    -p 5080:5080/udp \
    -p 8021:8021/tcp \
    -p 16384-32768:16384-32768/udp \
    -v $(pwd)/config/freeswitch:/etc/freeswitch:ro \
    -v $(pwd)/logs:/var/log/freeswitch \
    -v $(pwd)/recordings:/var/lib/freeswitch/recordings \
    -v $(pwd)/db:/var/lib/freeswitch/db \
    -e TZ=Asia/Shanghai \
    freeswitch-deploy:latest
```

### 4.3 方式2: 使用 docker-compose（推荐）

```bash
# 创建 docker-compose.yml
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  freeswitch:
    image: freeswitch-deploy:latest
    container_name: freeswitch
    restart: unless-stopped
    ports:
      - "5060:5060/tcp"
      - "5060:5060/udp"
      - "5080:5080/tcp"
      - "5080:5080/udp"
      - "8021:8021/tcp"
      - "16384-32768:16384-32768/udp"
    volumes:
      - ./config/freeswitch:/etc/freeswitch:ro
      - ./logs:/var/log/freeswitch
      - ./recordings:/var/lib/freeswitch/recordings
      - ./db:/var/lib/freeswitch/db
    environment:
      - TZ=Asia/Shanghai
    healthcheck:
      test: ["CMD", "fs_cli", "-x", "status"]
      interval: 30s
      timeout: 10s
      retries: 3
EOF

# 启动服务
docker-compose up -d

# 查看状态
docker-compose ps

# 查看日志
docker-compose logs -f
```

### 4.4 验证部署

```bash
# 检查容器状态
docker ps | grep freeswitch

# 检查健康状态
docker inspect --format='{{.State.Health.Status}}' freeswitch

# 连接控制台
docker exec -it freeswitch fs_cli

# 测试 SIP 端口
telnet localhost 5060

# 查看日志
tail -f logs/freeswitch.log
```

---

## 第五阶段：运维管理

### 5.1 日常运维命令

```bash
# 启动/停止/重启
docker-compose start
docker-compose stop
docker-compose restart

# 查看日志
docker-compose logs -f
docker-compose logs --tail=100 freeswitch

# 进入容器
docker exec -it freeswitch bash

# 连接 FreeSWITCH 控制台
docker exec -it freeswitch fs_cli

# 查看资源使用
docker stats freeswitch
```

### 5.2 配置更新

```bash
# 1. 修改配置文件
vim config/freeswitch/vars.xml

# 2. 重新加载配置（无需重启）
docker exec freeswitch fs_cli -x "reloadxml"

# 3. 或重启服务
docker-compose restart
```

### 5.3 数据备份

```bash
# 备份配置文件
tar -czf config-backup-$(date +%Y%m%d).tar.gz config/

# 备份数据库
docker exec freeswitch tar -czf /tmp/db-backup.tar.gz /var/lib/freeswitch/db
docker cp freeswitch:/tmp/db-backup.tar.gz ./

# 备份录音文件
tar -czf recordings-backup-$(date +%Y%m%d).tar.gz recordings/
```

### 5.4 版本升级

```bash
# 1. 备份当前配置和数据
./backup.sh

# 2. 停止服务
docker-compose down

# 3. 拉取新镜像
docker pull freeswitch-deploy:latest

# 4. 启动新服务
docker-compose up -d

# 5. 验证
docker-compose logs -f
```

---

## 第六阶段：多架构支持

### 6.1 查看当前架构

```bash
# 查看主机架构
uname -m
# x86_64 或 aarch64

# 查看 Docker 支持的架构
docker buildx ls
```

### 6.2 构建多架构镜像

```bash
# 启用 Buildx
docker buildx create --use

# 构建多架构镜像
docker buildx build \
    --platform linux/amd64,linux/arm64 \
    -f docker/Dockerfile.deploy.new \
    -t freeswitch-deploy:latest \
    --push \
    .
```

### 6.3 架构标签

```bash
# 构建特定架构
./docker/docker.sh build --platform linux/arm64

# 查看所有架构的镜像
docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}" | grep freeswitch
```

---

## 故障排查

### 常见问题

#### 1. 编译失败

```bash
# 查看错误日志
make 2>&1 | tee build.log

# 清理重新编译
make distclean
./bootstrap.sh -j
./configure
make -j$(nproc)
```

#### 2. 容器启动失败

```bash
# 查看容器日志
docker logs freeswitch

# 检查端口占用
sudo netstat -tlnp | grep 5060

# 检查配置文件
docker exec freeswitch fs_cli -x "validate"
```

#### 3. 内存不足

```bash
# 限制容器内存
docker run -m 2g freeswitch-deploy:latest

# 或在 docker-compose.yml 中添加
deploy:
  resources:
    limits:
      memory: 2G
```

#### 4. 权限问题

```bash
# 检查文件权限
ls -la config/freeswitch
ls -la logs

# 修复权限
sudo chown -R 1000:1000 config/ logs/ recordings/ db/
```

---

## 附录

### A. 项目结构

```
/home/gyt/work/projects/freeswitch/
├── docker/                          # Docker 配置
│   ├── Dockerfile.build             # 编译镜像
│   ├── Dockerfile.deploy.new        # 部署镜像
│   ├── docker.sh                    # 构建脚本
│   └── build-deploy.sh              # 部署镜像构建脚本
├── docs/                            # 文档
│   └── docker/                      # Docker 文档
│       ├── COMPILE_GUIDE.md         # 编译指南
│       ├── DEPLOY_GUIDE.md          # 部署指南
│       └── WORKFLOW.md              # 本文档
├── freeswitch-code/                 # FreeSWITCH 源码
├── config/                          # 配置文件（生产）
├── logs/                            # 日志文件（生产）
├── recordings/                      # 录音文件（生产）
└── db/                              # 数据库文件（生产）
```

### B. 端口说明

| 端口 | 协议 | 用途 |
|------|------|------|
| 5060 | TCP/UDP | SIP 默认端口 |
| 5080 | TCP/UDP | SIP 备用端口 |
| 8021 | TCP | ESL (Event Socket) |
| 16384-32768 | UDP | RTP 媒体流 |

### C. 常用 fs_cli 命令

```bash
# 系统状态
status
show channels
show calls

# SIP 相关
sofia status
sofia status profile internal
sofia profile internal siptrace on

# 模块管理
show modules
load mod_sofia
reload mod_sofia

# 用户管理
show registrations
show users

# 日志
log level 7
log console

# 退出
/exit
```

### D. 相关文档

- [QUICKSTART.md](../QUICKSTART.md) - 快速入门
- [COMPILE_GUIDE.md](COMPILE_GUIDE.md) - 编译指南
- [DEPLOY_GUIDE.md](DEPLOY_GUIDE.md) - 部署指南
- [CHECKLIST.md](../CHECKLIST.md) - 检查清单
- [CHEATSHEET.md](../CHEATSHEET.md) - 速查表
- [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - 故障排查

---

**最后更新**: 2026-04-25
