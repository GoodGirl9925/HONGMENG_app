# 项目结构说明

## 项目概述

本项目是一个智能学习系统，包含**前端**（鸿蒙应用）和**后端**（Spring Boot服务）两个独立的子项目。

## 目录结构

```
/Users/sunjia/Desktop/question-bank-hongmeng/
├── question-bank-hongmeng/          # 前端项目（鸿蒙HarmonyOS应用）
└── question-bank-backend/           # 后端项目（Spring Boot服务）
```

---

## 📱 前端项目 (question-bank-hongmeng)

### 位置
```
/Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng/
```

### 技术栈
- **框架**: 鸿蒙HarmonyOS
- **语言**: ArkTS
- **UI框架**: ArkUI

### 目录结构
```
question-bank-hongmeng/
├── AppScope/                        # 应用全局配置
│   ├── app.json5                   # 应用配置
│   └── resources/                  # 全局资源
├── entry/                          # 主模块
│   ├── src/
│   │   ├── main/
│   │   │   ├── ets/               # TypeScript源码
│   │   │   │   ├── pages/         # 页面文件
│   │   │   │   ├── http/          # HTTP请求封装
│   │   │   │   ├── model/         # 数据模型
│   │   │   │   ├── utils/         # 工具类
│   │   │   │   └── common/        # 公共组件
│   │   │   └── resources/         # 资源文件
│   │   └── ohosTest/              # 测试文件
│   ├── build-profile.json5        # 构建配置
│   └── oh-package.json5           # 依赖配置
├── oh_modules/                     # 依赖模块
├── hvigor/                         # 构建工具
├── build-profile.json5             # 项目构建配置
├── oh-package.json5                # 项目依赖
└── README.md                       # 项目说明
```

### 主要文件说明

#### 页面文件 (entry/src/main/ets/pages/)
- `Index.ets` - 首页
- `Login.ets` - 登录页
- `Register.ets` - 注册页
- `Community.ets` - 社区页面
- `Knowledge.ets` - 知识点页面
- `ExamSimulation.ets` - 模拟考试
- `PhotoSearch.ets` - 拍照搜题
- `my/Index.ets` - 个人中心
- 等等...

#### HTTP请求 (entry/src/main/ets/http/)
- `http.ets` - HTTP请求封装
- `loginApi.ets` - 登录相关API
- `axios.ets` - Axios封装

#### 文档
- `README.md` - 项目说明
- `收藏列表功能说明.md` - 收藏功能文档
- `拍照搜题功能后端接口需求文档.md` - 拍照搜题接口文档
- `需增加的技术功能.md` - 功能需求文档

### 如何运行前端

```bash
# 进入前端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng

# 使用DevEco Studio打开项目
# 或使用命令行构建
hvigorw assembleHap
```

---

## 🖥️ 后端项目 (question-bank-backend)

### 位置
```
/Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend/
```

### 技术栈
- **框架**: Spring Boot 2.7.14
- **语言**: Java 8
- **数据库**: MySQL 8.0
- **缓存**: Redis 7
- **构建工具**: Maven

### 目录结构
```
question-bank-backend/
├── src/
│   ├── main/
│   │   ├── java/com/questionbank/
│   │   │   ├── controller/        # 控制器层
│   │   │   │   ├── CollectionController.java
│   │   │   │   ├── QuestionSearchController.java
│   │   │   │   ├── PhotoSearchController.java
│   │   │   │   ├── OcrController.java
│   │   │   │   └── ...
│   │   │   ├── service/           # 服务层
│   │   │   │   ├── CollectionService.java
│   │   │   │   ├── QuestionSearchService.java
│   │   │   │   ├── PhotoAnalysisService.java
│   │   │   │   └── ...
│   │   │   ├── repository/        # 数据访问层
│   │   │   │   ├── CollectionRepository.java
│   │   │   │   ├── QuestionRepository.java
│   │   │   │   └── ...
│   │   │   ├── entity/            # 实体类
│   │   │   │   ├── User.java
│   │   │   │   ├── Question.java
│   │   │   │   ├── Collection.java
│   │   │   │   └── ...
│   │   │   ├── dto/               # 数据传输对象
│   │   │   ├── util/              # 工具类
│   │   │   │   ├── JwtUtil.java
│   │   │   │   ├── SimilarityUtil.java
│   │   │   │   └── ...
│   │   │   └── config/            # 配置类
│   │   └── resources/
│   │       ├── application.properties  # 应用配置
│   │       └── init.sql               # 数据库初始化
│   └── test/                      # 测试代码
│       ├── java/com/questionbank/
│       │   ├── controller/        # Controller测试
│       │   ├── service/           # Service测试
│       │   ├── util/              # Util测试
│       │   └── integration/       # 集成测试
│       └── resources/
│           └── application-test.properties
├── docker/                        # Docker配置
│   └── mysql/
│       ├── init/
│       │   └── init.sql          # 数据库初始化脚本
│       └── conf/
│           └── my.cnf            # MySQL配置
├── pom.xml                       # Maven配置
├── docker-compose.yml            # Docker Compose配置
├── docker-start.sh               # Docker启动脚本
├── run-tests.sh                  # 测试运行脚本
└── 文档/
    ├── README.md                 # 项目说明
    ├── QUICKSTART.md             # 快速开始
    ├── ARCHITECTURE.md           # 架构文档
    ├── DEPLOYMENT.md             # 部署文档
    ├── API_TEST.md               # API测试文档
    ├── PROJECT_SUMMARY.md        # 项目总结
    ├── DOCKER_QUICKSTART.md      # Docker快速开始
    ├── DOCKER_MYSQL_GUIDE.md     # Docker MySQL指南
    ├── DOCKER_SETUP_SUMMARY.md   # Docker配置总结
    ├── README_TESTS.md           # 测试使用说明
    ├── TESTING_QUICKSTART.md     # 测试快速开始
    ├── TESTING_GUIDE.md          # 测试指南
    └── TEST_SUMMARY.md           # 测试总结
```

### 主要模块说明

#### Controller层 (控制器)
- `CollectionController` - 收藏管理API
- `QuestionSearchController` - 题目搜索API
- `PhotoSearchController` - 拍照搜题API
- `OcrController` - OCR识别API
- `FileUploadController` - 文件上传API
- `PsychologicalPredictionController` - 心理预测API

#### Service层 (业务逻辑)
- `CollectionService` - 收藏业务逻辑
- `QuestionSearchService` - 搜索业务逻辑
- `PhotoAnalysisService` - 照片分析逻辑
- `OcrService` - OCR识别逻辑
- `FileUploadService` - 文件上传逻辑
- `PsychologicalPredictionService` - 心理预测逻辑

#### Repository层 (数据访问)
- `CollectionRepository` - 收藏数据访问
- `QuestionRepository` - 题目数据访问
- `UserRepository` - 用户数据访问
- `PhotoSearchRecordRepository` - 搜题记录访问
- `KnowledgeGraphRepository` - 知识图谱访问
- `PsychologicalStateRepository` - 心理状态访问

### 如何运行后端

#### 方法1: 使用Docker（推荐）

```bash
# 进入后端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend

# 启动MySQL数据库
./docker-start.sh
# 或
docker-compose up -d mysql

# 运行后端应用
mvn spring-boot:run
```

#### 方法2: 本地运行

```bash
# 1. 确保MySQL和Redis已安装并运行
# 2. 进入后端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend

# 3. 编译并运行
mvn clean install
mvn spring-boot:run
```

#### 方法3: 使用IDE

在IntelliJ IDEA中：
1. 打开项目
2. 找到 `QuestionBankApplication.java`
3. 右键 → Run

---

## 📚 文档分类

### 前端文档 (question-bank-hongmeng/)
```
├── README.md                              # 前端项目说明
├── 收藏列表功能说明.md                      # 收藏功能文档
├── 拍照搜题功能后端接口需求文档.md           # 接口需求文档
└── 需增加的技术功能.md                      # 功能需求文档
```

### 后端文档 (question-bank-backend/)

#### 项目文档
```
├── README.md                              # 项目总览
├── QUICKSTART.md                          # 快速开始指南
├── ARCHITECTURE.md                        # 架构设计文档
├── DEPLOYMENT.md                          # 部署指南
├── API_TEST.md                            # API测试文档
└── PROJECT_SUMMARY.md                     # 项目总结
```

#### Docker文档
```
├── DOCKER_QUICKSTART.md                   # Docker快速开始
├── DOCKER_MYSQL_GUIDE.md                  # MySQL使用指南
└── DOCKER_SETUP_SUMMARY.md                # Docker配置总结
```

#### 测试文档
```
├── README_TESTS.md                        # 测试使用说明
├── TESTING_QUICKSTART.md                  # 测试快速开始
├── TESTING_GUIDE.md                       # 完整测试指南
└── TEST_SUMMARY.md                        # 测试总结
```

---

## 🔗 前后端连接

### API基础地址

**开发环境**:
```
http://localhost:8080
```

**生产环境**:
```
http://8.134.12.56:8081
```

### 前端配置 (entry/src/main/ets/http/http.ets)

```typescript
export function httpRequest(url: string, params: Object, method: string) {
  return new Promise((resolve, reject) => {
    req.request('http://8.134.12.56:8081/' + url, {
      method: requestMethod,
      header: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'x-token': '12cEB2RtJIGAqTo8QkmS4zNfMRBAamUl'
      },
      extraData: params
    })
  });
}
```

### 后端配置 (src/main/resources/application.properties)

```properties
server.port=8080
spring.datasource.url=jdbc:mysql://localhost:3306/question_bank
spring.datasource.username=root
spring.datasource.password=123456
```

---

## 🚀 快速开始

### 1. 启动后端

```bash
# 进入后端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend

# 启动MySQL
./docker-start.sh  # 选择选项1

# 启动后端服务
mvn spring-boot:run
```

后端将在 `http://localhost:8080` 运行

### 2. 启动前端

```bash
# 进入前端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng

# 使用DevEco Studio打开项目并运行
# 或使用命令行
hvigorw assembleHap
```

### 3. 测试连接

访问后端健康检查接口：
```bash
curl http://localhost:8080/actuator/health
```

---

## 📊 数据库

### 连接信息

| 配置项 | 值 |
|--------|-----|
| 主机 | localhost |
| 端口 | 3306 |
| 用户名 | root |
| 密码 | 123456 |
| 数据库 | question_bank |

### 数据库表

1. `t_user` - 用户表
2. `t_question` - 题目表
3. `t_collection` - 收藏表
4. `t_photo_search_record` - 拍照搜题记录表
5. `t_psychological_state` - 心理状态表
6. `t_knowledge_graph` - 知识图谱表

---

## 🛠️ 开发工具

### 前端开发
- **IDE**: DevEco Studio
- **语言**: ArkTS
- **调试**: DevEco Studio内置调试器

### 后端开发
- **IDE**: IntelliJ IDEA / Eclipse
- **语言**: Java 8
- **构建**: Maven
- **调试**: IDE内置调试器

### 数据库管理
- MySQL Workbench
- DBeaver
- Navicat
- DataGrip

---

## 📝 常用命令

### 前端命令

```bash
# 进入前端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng

# 构建项目
hvigorw assembleHap

# 清理构建
hvigorw clean
```

### 后端命令

```bash
# 进入后端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend

# 编译项目
mvn clean compile

# 运行测试
mvn test

# 打包项目
mvn clean package

# 运行应用
mvn spring-boot:run

# 启动Docker MySQL
./docker-start.sh

# 运行测试套件
./run-tests.sh
```

---

## 🔍 查找文件

### 查找前端文件

```bash
# 查找页面文件
find /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng/entry/src/main/ets/pages -name "*.ets"

# 查找HTTP请求文件
find /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng/entry/src/main/ets/http -name "*.ets"
```

### 查找后端文件

```bash
# 查找Controller
find /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend/src/main/java -name "*Controller.java"

# 查找Service
find /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend/src/main/java -name "*Service.java"

# 查找测试文件
find /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend/src/test/java -name "*Test.java"
```

---

## 📖 推荐阅读顺序

### 新手入门

1. **后端**:
   - `question-bank-backend/README.md` - 了解项目
   - `question-bank-backend/QUICKSTART.md` - 快速开始
   - `question-bank-backend/DOCKER_QUICKSTART.md` - Docker快速开始

2. **前端**:
   - `question-bank-hongmeng/README.md` - 了解前端项目
   - 查看页面文件了解功能

### 开发人员

1. **后端开发**:
   - `ARCHITECTURE.md` - 了解架构
   - `API_TEST.md` - API接口文档
   - `TESTING_GUIDE.md` - 测试指南

2. **前端开发**:
   - 查看 `entry/src/main/ets/pages/` 了解页面结构
   - 查看 `entry/src/main/ets/http/` 了解API调用

### 运维人员

1. `DEPLOYMENT.md` - 部署指南
2. `DOCKER_MYSQL_GUIDE.md` - Docker MySQL指南
3. `DOCKER_SETUP_SUMMARY.md` - Docker配置总结

---

## 🎯 总结

- **前端位置**: `/Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng/`
- **后端位置**: `/Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend/`
- **前端技术**: 鸿蒙HarmonyOS + ArkTS
- **后端技术**: Spring Boot + MySQL + Redis
- **文档齐全**: 包含开发、测试、部署等完整文档

---

**最后更新**: 2026-02-22
