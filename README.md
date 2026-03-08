# 智能学习系统 - 项目总览

## 项目说明

本项目是一个完整的智能学习系统，包含前端（鸿蒙应用）和后端（Spring Boot服务）。

---

## 📂 项目结构

```
/Users/sunjia/Desktop/question-bank-hongmeng/
│
├── question-bank-hongmeng/          ← 前端项目（鸿蒙HarmonyOS应用）
│   ├── entry/src/main/ets/         ← 前端源码
│   │   ├── pages/                  ← 页面文件
│   │   ├── http/                   ← API请求
│   │   └── ...
│   └── 文档/
│       ├── README.md
│       ├── 收藏列表功能说明.md
│       └── 拍照搜题功能后端接口需求文档.md
│
├── question-bank-backend/           ← 后端项目（Spring Boot服务）
│   ├── src/main/java/              ← 后端源码
│   │   └── com/questionbank/
│   │       ├── controller/         ← API接口
│   │       ├── service/            ← 业务逻辑
│   │       └── repository/         ← 数据访问
│   ├── src/test/java/              ← 测试代码
│   ├── docker/                     ← Docker配置
│   └── 文档/
│       ├── README.md
│       ├── DOCKER_QUICKSTART.md    ← Docker快速开始 ⭐
│       ├── README_TESTS.md         ← 测试说明 ⭐
│       └── ...
│
├── PROJECT_STRUCTURE.md             ← 详细项目结构说明 📖
└── QUICK_REFERENCE.md               ← 快速参考指南 🚀
```

---

## 🚀 快速开始

### 1. 启动后端

```bash
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend
./docker-start.sh  # 启动MySQL
mvn spring-boot:run  # 运行后端
```

### 2. 启动前端

使用DevEco Studio打开 `question-bank-hongmeng` 目录并运行。

---

## 📖 文档导航

### 🎯 快速入门
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - 快速参考（推荐首先阅读）
- **[PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md)** - 详细项目结构

### 🖥️ 后端文档（在 question-bank-backend/）
- **[DOCKER_QUICKSTART.md](question-bank-backend/DOCKER_QUICKSTART.md)** - Docker快速开始 ⭐
- **[README_TESTS.md](question-bank-backend/README_TESTS.md)** - 测试使用说明 ⭐
- [README.md](question-bank-backend/README.md) - 项目说明
- [QUICKSTART.md](question-bank-backend/QUICKSTART.md) - 快速开始
- [ARCHITECTURE.md](question-bank-backend/ARCHITECTURE.md) - 架构文档
- [API_TEST.md](question-bank-backend/API_TEST.md) - API测试
- [DEPLOYMENT.md](question-bank-backend/DEPLOYMENT.md) - 部署指南

### 📱 前端文档（在 question-bank-hongmeng/）
- [README.md](question-bank-hongmeng/README.md) - 项目说明
- [收藏列表功能说明.md](question-bank-hongmeng/收藏列表功能说明.md) - 收藏功能
- [拍照搜题功能后端接口需求文档.md](question-bank-hongmeng/拍照搜题功能后端接口需求文档.md) - 拍照搜题接口

---

## 🔧 技术栈

### 前端
- 鸿蒙HarmonyOS
- ArkTS
- ArkUI

### 后端
- Spring Boot 2.7.14
- MySQL 8.0
- Redis 7
- Docker

---

## 📞 需要帮助？

1. **快速参考**: 查看 [QUICK_REFERENCE.md](QUICK_REFERENCE.md)
2. **项目结构**: 查看 [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md)
3. **Docker问题**: 查看 [question-bank-backend/DOCKER_QUICKSTART.md](question-bank-backend/DOCKER_QUICKSTART.md)
4. **测试问题**: 查看 [question-bank-backend/README_TESTS.md](question-bank-backend/README_TESTS.md)

---

**项目位置**:
- 前端: `/Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng/`
- 后端: `/Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend/`
