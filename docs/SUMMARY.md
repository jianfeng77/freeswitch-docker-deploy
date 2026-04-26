# 📚 FreeSWITCH Docker 项目文档索引

## 🎯 快速导航

### 新手必读
| 文档 | 说明 | 阅读时间 |
|------|------|---------|
| [README.md](../README.md) | 项目概述和快速开始 | 2分钟 |
| [QUICKSTART.md](QUICKSTART.md) | 5分钟快速上手 | 5分钟 |
| [CHECKLIST.md](CHECKLIST.md) | 入门检查清单 | 3分钟 |

### 日常使用
| 文档 | 说明 | 阅读时间 |
|------|------|---------|
| [CHEATSHEET.md](CHEATSHEET.md) | 命令速查 | 2分钟 |
| [docker/DOCKER.md](docker/DOCKER.md) | Docker 完整指南 | 10分钟 |

## 📖 文档分类

### 第一类: 快速入门 📘

适合新手快速上手

1. **[QUICKSTART.md](QUICKSTART.md)** - 5分钟快速上手
   - 完整安装流程
   - 编译 FreeSWITCH 步骤
   - 常见问题解答

2. **[CHECKLIST.md](CHECKLIST.md)** - 入门检查清单
   - 逐步检查项
   - 进度跟踪
   - 验证命令

3. **[CHEATSHEET.md](CHEATSHEET.md)** - 命令速查
   - 常用命令列表
   - 快速参考

4. **[README_CN.md](README_CN.md)** - 国内用户指南
   - 国内镜像源加速
   - Gitee 下载说明

### 第二类: Docker 文档 📗

详细的 Docker 使用指南

1. **[docker/DOCKER.md](docker/DOCKER.md)** - Docker 入口
   - 文档索引
   - 快速开始
   - 命令参考

2. **[docker/MULTIARCH.md](docker/MULTIARCH.md)** - 多架构构建
   - x86_64/ARM64 支持
   - 交叉编译配置
   - 多平台镜像构建

3. **[docker/ARCHITECTURE.md](docker/ARCHITECTURE.md)** - 镜像标签规范
   - 架构命名规范
   - 标签含义说明
   - 部署示例

### 第三类: 国内化配置 📙

适合国内用户优化体验

1. **[docker/CHINA_MIRRORS.md](docker/CHINA_MIRRORS.md)** - Docker 构建加速
   - APT 阿里云源配置
   - Docker Hub 镜像加速
   - 速度对比

2. **[docker/DOMESTIC_MIRRORS.md](docker/DOMESTIC_MIRRORS.md)** - 代码下载加速
   - Gitee 镜像
   - GitHub 加速服务
   - 下载脚本

### 第四类: 故障排查 📕

遇到问题时查阅

1. **[docker/TROUBLESHOOTING.md](docker/TROUBLESHOOTING.md)** - 常见问题
   - DNS 解析问题
   - Docker 安装问题
   - 编译错误

2. **[docker/FIX_INSTRUCTIONS.md](docker/FIX_INSTRUCTIONS.md)** - 问题修复
   - DNS 修复说明
   - Docker 配置修复

3. **[docker/REBUILD.md](docker/REBUILD.md)** - 重新构建
   - 清理重建流程
   - 依赖安装

4. **[docker/DOCKERFILE_FIX.md](docker/DOCKERFILE_FIX.md)** - Dockerfile 修复
   - 包名变更说明
   - 依赖配置

## 🎓 学习路径

### 路径1: 快速体验 (15分钟)
```
README.md → QUICKSTART.md → CHECKLIST.md
```

### 路径2: 完整部署 (30分钟)
```
README.md → QUICKSTART.md → docker/DOCKER.md → docker/MULTIARCH.md
```

### 路径3: 国内优化 (20分钟)
```
README_CN.md → docker/CHINA_MIRRORS.md → docker/DOMESTIC_MIRRORS.md
```

## 📋 按需查阅

| 需求 | 推荐文档 |
|------|---------|
| 首次安装 | README.md → QUICKSTART.md |
| 编译 FreeSWITCH | QUICKSTART.md |
| Docker 配置 | docker/DOCKER.md |
| 多架构支持 | docker/MULTIARCH.md |
| 国内加速 | README_CN.md |
| 遇到错误 | docker/TROUBLESHOOTING.md |
| 命令速查 | CHEATSHEET.md |

## 📁 文档目录结构

```
docs/
├── SUMMARY.md              # 📚 文档索引 (本文件)
├── QUICKSTART.md          # 🚀 快速上手
├── CHECKLIST.md           # ✅ 入门检查
├── CHEATSHEET.md          # 📋 命令速查
├── README_CN.md           # 🇨 国内用户指南
└── docker/                # 🐳 Docker 相关文档
    ├── DOCKER.md          # Docker 入口
    ├── MULTIARCH.md       # 多架构支持
    ├── ARCHITECTURE.md    # 镜像标签
    ├── TROUBLESHOOTING.md # 故障排查
    ├── CHINA_MIRRORS.md   # Docker 加速
    ├── DOMESTIC_MIRRORS.md # 代码下载
    ├── FIX_INSTRUCTIONS.md # 修复说明
    ├── DOCKERFILE_FIX.md   # Dockerfile修复
    └── REBUILD.md         # 重新构建
```

## 🔗 外部链接

- [FreeSWITCH 官网](https://freeswitch.org/)
- [FreeSWITCH GitHub](https://github.com/signalwire/freeswitch)
- [Gitee 镜像](https://gitee.com/mirrors/freeswitch)
- [Docker 官方文档](https://docs.docker.com/)

---

**最后更新**: 2026-04-25
