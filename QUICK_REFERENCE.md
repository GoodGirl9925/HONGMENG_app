# 项目快速参考

## 📂 项目位置

### 前端（鸿蒙应用）
```
/Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng/
```
- 技术: 鸿蒙HarmonyOS + ArkTS
- 主要代码: `entry/src/main/ets/`

### 后端（Spring Boot）
```
/Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend/
```
- 技术: Spring Boot + MySQL + Redis
- 主要代码: `src/main/java/com/questionbank/`

---

## 🚀 快速启动

### 启动后端

```bash
# 进入后端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend

# 启动MySQL（使用Docker）
./docker-start.sh
# 选择选项 1

# 运行后端
mvn spring-boot:run
```

**后端地址**: http://localhost:8080

### 启动前端

```bash
# 进入前端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng

# 使用DevEco Studio打开项目并运行
```

---

## 📖 重要文档

### 后端文档（在 question-bank-backend/）

| 文档 | 说明 |
|------|------|
| `README.md` | 项目总体说明 |
| `QUICKSTART.md` | 快速开始指南 |
| `DOCKER_QUICKSTART.md` | Docker快速开始 ⭐ |
| `README_TESTS.md` | 测试使用说明 ⭐ |
| `ARCHITECTURE.md` | 架构设计文档 |
| `API_TEST.md` | API测试文档 |
| `DEPLOYMENT.md` | 部署指南 |

### 前端文档（在 question-bank-hongmeng/）

| 文档 | 说明 |
|------|------|
| `README.md` | 项目说明 |
| `收藏列表功能说明.md` | 收藏功能文档 |
| `拍照搜题功能后端接口需求文档.md` | 拍照搜题接口 |
| `需增加的技术功能.md` | 功能需求 |

### 项目根目录文档

| 文档 | 说明 |
|------|------|
| `PROJECT_STRUCTURE.md` | 项目结构说明（本文档的详细版） |

---

## 🔧 常用命令

### 后端

```bash
# 进入后端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend

# 启动MySQL
./docker-start.sh

# 运行测试
./run-tests.sh

# 编译项目
mvn clean install

# 运行应用
mvn spring-boot:run

# 查看Docker状态
docker-compose ps

# 查看日志
docker-compose logs -f mysql
```

### 前端

```bash
# 进入前端目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng

# 构建项目
hvigorw assembleHap

# 清理构建
hvigorw clean
```

---

## 🔗 连接信息

### MySQL数据库
- 主机: localhost
- 端口: 3306
- 用户: root
- 密码: 123456
- 数据库: question_bank

### Redis
- 主机: localhost
- 端口: 6379

### 后端API
- 地址: http://localhost:8080
- 健康检查: http://localhost:8080/actuator/health

---

## 📝 开发流程

### 1. 首次设置

```bash
# 1. 启动后端数据库
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend
./docker-start.sh  # 选择选项 1

# 2. 运行后端
mvn spring-boot:run

# 3. 打开前端项目（使用DevEco Studio）
# 打开目录: /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng
```

### 2. 日常开发

```bash
# 后端开发
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend
# 修改代码后重启应用

# 前端开发
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-hongmeng
# 在DevEco Studio中修改代码并热重载
```

### 3. 测试

```bash
# 后端测试
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend
./run-tests.sh

# 或运行特定测试
mvn test -Dtest=CollectionControllerTest
```

---

## 🆘 常见问题

### Q: 后端无法连接数据库？
A: 确保MySQL已启动
```bash
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend
docker-compose ps mysql
```

### Q: 前端无法连接后端？
A: 检查后端是否运行在 http://localhost:8080
```bash
curl http://localhost:8080/actuator/health
```

### Q: 如何重置数据库？
A:
```bash
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend
docker-compose down
docker volume rm question-bank-backend_mysql_data
docker-compose up -d mysql
```

---

## 📞 获取帮助

- 查看详细文档: `PROJECT_STRUCTURE.md`
- 后端问题: 查看 `question-bank-backend/README.md`
- 前端问题: 查看 `question-bank-hongmeng/README.md`
- Docker问题: 查看 `question-bank-backend/DOCKER_QUICKSTART.md`
- 测试问题: 查看 `question-bank-backend/README_TESTS.md`

---

**快速记忆**:
- 前端 = `question-bank-hongmeng` (鸿蒙应用)
- 后端 = `question-bank-backend` (Spring Boot)
- 都在 `/Users/sunjia/Desktop/question-bank-hongmeng/` 目录下
