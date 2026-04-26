# Docker Compose 镜像名称问题修复

## 问题

运行 `./docker/docker.sh start-build` 时，会生成一个名称错误的镜像：
```
freeswitch-freeswitch-build:latest
```

## 原因

`docker-compose.yml` 中使用了 `build:` 配置，当启动容器时：
1. Docker Compose 发现镜像不存在
2. 自动执行构建
3. 使用**当前目录名**作为项目名称前缀
4. 生成 `freeswitch-freeswitch-build` 这样的奇怪名称

## 解决方案

### 1. 修改 docker-compose.yml

将 `build:` 改为 `image:`，使用已构建好的镜像：

```yaml
services:
  freeswitch-build:
    image: freeswitch-build:latest  # 使用已构建的镜像
    container_name: freeswitch-build
```

### 2. 清理错误镜像

```bash
# 运行清理脚本
sudo ./docker/clean-wrong-image.sh

# 或手动清理
sudo docker rmi freeswitch-freeswitch-build:latest
sudo docker stop freeswitch-build
sudo docker rm freeswitch-build
```

### 3. 重新启动

```bash
# 确保已构建镜像
./docker/docker.sh build

# 启动容器
./docker/docker.sh start-build

# 验证镜像
docker images
# 应该只看到 freeswitch-build:latest，不再有 freeswitch-freeswitch-build
```

## 工作流程

现在的工作流程是：

```
1. ./docker/docker.sh build     # 构建镜像，生成 freeswitch-build:latest
2. ./docker/docker.sh start-build  # 启动容器，使用已构建的镜像
```

**不再**在启动时自动构建镜像。

## 优势

1. ✅ 避免生成奇怪名称的镜像
2. ✅ 构建和运行分离，更清晰
3. ✅ 可以多次使用同一个镜像
4. ✅ 更符合 Docker 最佳实践

## 注意事项

- 如果修改了 Dockerfile，需要重新运行 `./docker/docker.sh build`
- 启动容器前确保镜像已构建
- 使用 `docker.sh` 脚本而不是直接使用 `docker-compose`

---

**修复日期**: 2026-04-25
**相关文件**: docker-compose.yml, docker/clean-wrong-image.sh
