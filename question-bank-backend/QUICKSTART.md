# 快速入门指南

## 5分钟快速开始

### 前置条件
- Java 8+
- Maven 3.6+
- MySQL 8.0+

### 步骤1: 获取代码
```bash
cd question-bank-backend
```

### 步骤2: 配置数据库
编辑 `application.properties`:
```properties
spring.datasource.url=jdbc:mysql://localhost:3306/question_bank
spring.datasource.username=root
spring.datasource.password=your_password
```

初始化数据库:
```bash
mysql -u root -p < src/main/resources/init.sql
```

### 步骤3: 运行应用
```bash
mvn spring-boot:run
```

### 步骤4: 验证服务
```bash
curl http://localhost:8080/api/question/search \
  -H "Content-Type: application/json" \
  -H "x-token: test_token" \
  -d '{"keywords":"二次函数"}'
```

---

## Docker快速部署

### 一行命令启动
```bash
docker-compose up -d
```

### 验证服务
```bash
docker-compose logs -f backend
```

### 停止服务
```bash
docker-compose down
```

---

## 核心API测试

### 1. 搜索题目
```bash
curl -X POST http://localhost:8080/api/question/search \
  -H "Content-Type: application/json" \
  -H "x-token: test_token" \
  -d '{
    "keywords": "二次函数",
    "subject": "数学",
    "limit": 10,
    "offset": 0
  }'
```

### 2. 添加收藏
```bash
curl -X POST http://localhost:8080/service/collect \
  -H "Content-Type: application/json" \
  -H "x-token: test_token" \
  -d '{
    "sourceId": 1,
    "collectType": 1,
    "sourceTitle": "二次函数的顶点坐标"
  }'
```

### 3. 验证题目有效性
```bash
curl -X POST http://localhost:8080/api/photo-search/validate \
  -H "Content-Type: application/json" \
  -H "x-token: test_token" \
  -d '{
    "questionText": "求函数 f(x) = x^2 - 2x + 1 的顶点坐标。"
  }'
```

### 4. 分析心理状态
```bash
curl -X POST http://localhost:8080/api/psychological/analyze \
  -H "Content-Type: application/json" \
  -H "x-token: test_token" \
  -d '{
    "answerTime": 300,
    "errorPathCount": 1,
    "difficulty": "中等",
    "errorRate": 0.2,
    "continuousTime": 1200,
    "operationCount": 30,
    "correctRate": 0.8,
    "askedForHelp": false,
    "knowledgePointCount": 2
  }'
```

---

## 常见问题

### Q1: 如何生成JWT Token？
目前系统使用测试token。生产环境需要实现登录接口:
```java
@PostMapping("/login")
public ApiResponse login(@RequestBody LoginRequest request) {
    User user = userService.authenticate(request.getUsername(), request.getPassword());
    String token = jwtUtil.generateToken(user.getId(), user.getUsername());
    return ApiResponse.success(token);
}
```

### Q2: 如何上传图片？
```bash
curl -X POST http://localhost:8080/service/member/uploadImg \
  -H "x-token: test_token" \
  -F "file=@/path/to/image.jpg"
```

### Q3: 如何配置OCR服务？
在 `application.properties` 中配置:
```properties
# 腾讯OCR
app.ocr.provider=tencent
app.ocr.tencent.secret-id=your_secret_id
app.ocr.tencent.secret-key=your_secret_key

# 或使用本地Tesseract
app.ocr.provider=tesseract
```

### Q4: 数据库连接失败怎么办？
```bash
# 检查MySQL是否运行
mysql -u root -p -e "SELECT 1"

# 检查连接字符串
# 默认: jdbc:mysql://localhost:3306/question_bank

# 检查防火墙
sudo ufw allow 3306
```

### Q5: 如何查看应用日志？
```bash
# 本地运行
tail -f logs/application.log

# Docker运行
docker-compose logs -f backend
```

---

## 项目结构导航

```
question-bank-backend/
├── src/main/java/com/questionbank/
│   ├── controller/          # API接口层
│   ├── service/             # 业务逻辑层
│   ├── repository/          # 数据访问层
│   ├── entity/              # 数据实体类
│   ├── dto/                 # 数据传输对象
│   ├── config/              # 配置类
│   ├── util/                # 工具类
│   └── exception/           # 异常处理
├── src/main/resources/
│   ├── application.properties    # 应用配置
│   └── init.sql                 # 数据库脚本
├── README.md                # 完整文档
├── ARCHITECTURE.md          # 架构说明
├── DEPLOYMENT.md            # 部署指南
├── API_TEST.md              # API测试集合
├── pom.xml                  # Maven配置
├── Dockerfile               # Docker镜像
└── docker-compose.yml       # Docker编排
```

---

## 核心功能速览

### 拍照搜题流程
```
用户拍照 → 上传图片 → OCR识别 → 题目搜索 → 返回结果
```

### 拍照启思流程
```
题目文本 → 有效性验证 → 知识点分析 → 分步引导 → 学习反馈
```

### 心理预测流程
```
学习行为 → 数据收集 → 指数计算 → 状态判断 → 干预建议
```

### 收藏管理流程
```
用户操作 → 权限验证 → 数据存储 → 列表查询 → 返回结果
```

---

## 下一步

1. **阅读完整文档**
   - [README.md](README.md) - 项目介绍和API文档
   - [ARCHITECTURE.md](ARCHITECTURE.md) - 系统架构说明
   - [DEPLOYMENT.md](DEPLOYMENT.md) - 部署指南

2. **运行示例**
   - 根据 [API_TEST.md](API_TEST.md) 测试各个接口
   - 使用Postman导入API集合

3. **集成前端**
   - 前端应用参考 API 文档调用接口
   - 使用返回的Token进行认证

4. **部署到生产**
   - 根据 [DEPLOYMENT.md](DEPLOYMENT.md) 配置服务器
   - 配置数据库备份和监控

---

## 获得帮助

- 📖 查看 [README.md](README.md) 获取完整API文档
- 🏗️ 查看 [ARCHITECTURE.md](ARCHITECTURE.md) 理解系统架构
- 🚀 查看 [DEPLOYMENT.md](DEPLOYMENT.md) 了解部署方式
- 📋 查看 [API_TEST.md](API_TEST.md) 进行API测试

---

**Happy Coding! 🚀**
