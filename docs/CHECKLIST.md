# FreeSWITCH Docker 入门检查清单

使用此清单跟踪你的入门进度 ✅

---

## 📥 准备工作

- [ ] 确认系统要求
  - [ ] Ubuntu 20.04/22.04 或 Debian 11+
  - [ ] 至少 4GB 内存
  - [ ] 至少 10GB 磁盘空间
  - [ ] root 或 sudo 权限

- [ ] 检查网络连接
  - [ ] 可以访问 GitHub
  - [ ] 可以访问 Docker 镜像源

---

## 🐳 第一步: 安装 Docker

- [ ] 运行安装脚本
  ```bash
  sudo ./docker/install-docker.sh
  ```

- [ ] 验证 Docker 安装
  ```bash
  docker --version
  docker buildx version
  docker compose version
  ```

- [ ] 测试 Docker 运行
  ```bash
  docker run --rm hello-world
  ```

- [ ] 配置用户权限 (避免使用 sudo)
  ```bash
  sudo usermod -aG docker $USER
  newgrp docker
  ```

---

## 💻 第二步: 下载源代码

- [ ] 进入项目目录
  ```bash
  cd /home/gyt/work/projects/freeswitch
  ```

- [ ] 克隆 FreeSWITCH 代码
  ```bash
  git clone https://github.com/signalwire/freeswitch.git freeswitch-code
  ```

- [ ] 或使用稳定版本 (推荐)
  ```bash
  cd freeswitch-code
  git checkout v1.10.12
  cd ..
  ```

- [ ] 验证下载
  ```bash
  ls freeswitch-code/
  # 应该看到: src/, libs/, bootstrap.sh 等
  ```

---

## 🔨 第三步: 构建 Docker 镜像

- [ ] 构建编译环境镜像
  ```bash
  ./docker/docker.sh build
  ```

- [ ] 验证镜像构建成功
  ```bash
  docker images | grep freeswitch-build
  ```

- [ ] (可选) 为特定架构构建
  ```bash
  ./docker/docker.sh build --platform linux/arm64
  ```

---

## 🚀 第四步: 启动编译环境

- [ ] 启动编译容器
  ```bash
  ./docker/docker.sh start-build
  ```

- [ ] 检查容器状态
  ```bash
  docker ps
  # 应该看到 freeswitch-build 运行中
  ```

- [ ] 进入容器
  ```bash
  docker exec -it freeswitch-build bash
  ```

- [ ] 验证容器环境
  ```bash
  pwd
  # 应该在 /home/freeswitch/freeswitch-src
  
  ls
  # 应该看到 FreeSWITCH 源代码
  ```

---

## 🛠️ 第五步: 编译 FreeSWITCH

在容器内执行:

- [ ] 初始化构建系统
  ```bash
  ./bootstrap.sh -j
  ```

- [ ] 配置编译选项
  ```bash
  ./configure
  ```

- [ ] 编译 (使用多核加速)
  ```bash
  make -j$(nproc)
  ```

- [ ] 安装
  ```bash
  sudo make install  # 需要 root 权限
  ```

- [ ] (可选) 安装声音文件
  ```bash
  sudo make cd-sounds-install
  sudo make cd-moh-install
  ```

- [ ] 验证编译结果
  ```bash
  ls /usr/local/freeswitch/bin/
  # 应该看到 freeswitch, fs_cli 等
  ```

- [ ] 退出容器
  ```bash
  exit
  ```

---

## ✅ 第六步: 验证结果

- [ ] 检查编译输出
  ```bash
  ls build-output/
  # 应该看到编译产物
  ```

- [ ] 查看容器日志
  ```bash
  docker logs freeswitch-build
  ```

- [ ] (可选) 测试 FreeSWITCH
  ```bash
  docker exec -it freeswitch-build bash
  /usr/local/freeswitch/bin/freeswitch -nonat
  # 按 Ctrl+C 停止
  exit
  ```

---

##  第七步: 构建部署环境 (可选)

- [ ] 构建部署镜像
  ```bash
  ./docker/docker.sh deploy
  ```

- [ ] 启动部署环境
  ```bash
  ./docker/docker.sh start-deploy
  ```

- [ ] 验证部署
  ```bash
  docker logs -f freeswitch-deploy
  docker exec -it freeswitch-deploy bash
  ```

---

## 📚 学习资源

- [ ] 阅读快速上手指南
  - [QUICKSTART.md](QUICKSTART.md)

- [ ] 阅读快速参考卡
  - [CHEATSHEET.md](CHEATSHEET.md)

- [ ] 了解多架构支持
  - [docker/MULTIARCH.md](docker/MULTIARCH.md)

- [ ] 深入学习 Docker 配置
  - [docker/DOCKER.md](docker/DOCKER.md)

---

## 🎯 完成!

恭喜! 你已经成功:

- ✅ 安装了 Docker CE
- ✅ 下载了 FreeSWITCH 源代码
- ✅ 构建了编译环境
- ✅ 编译了 FreeSWITCH
- ✅ (可选) 构建了部署环境

### 下一步建议

- [ ] 自定义 FreeSWITCH 配置
- [ ] 测试 SIP 功能
- [ ] 配置模块
- [ ] 部署到生产环境
- [ ] 探索多架构编译

---

## 📝 备注

记录你遇到的问题和解决方案:

```
日期: 
问题: 
解决方案: 

日期: 
问题: 
解决方案: 
```

---

**祝你使用愉快! 🎉**
