# 智能学习系统后端 (Question Bank Backend)

智能学习系统是一个为学生提供AI-powered学习体验的完整解决方案，包括题目搜索、知识点分析、心理预测等核心功能。本项目是该系统的Spring Boot后端实现。

## 项目概述

### 核心功能

1. **拍照搜题**
   - 图片上传与存储
   - OCR文字识别
   - 题目智能匹配与搜索
   - 题目有效性验证

2. **拍照启思** (Photo-inspired Learning)
   - 题目有效性鉴定（多路信号融合验证）
   - 知识点关联分析（知识图谱更新）
   - 分步引导式解题（避免直接给出答案）
   - 自评反馈与学习轨迹追踪

3. **收藏管理**
   - 用户收藏题目、古诗文、错题笔记
   - 分类收藏管理
   - 快速收藏查询

4. **AI问答系统**
   - 学科识别与动态模型路由
   - 基于"三库一图"的混合式RAG检索
   - 三级审核防御体系
   - 知识溯源与答案追踪

5. **心理预测**
   - 学生情绪监测（焦虑、疲惫、自信指数）
   - 认知负荷评估
   - 实时心理干预建议
   - 个性化教学支持

6. **知识图谱**
   - 动态个性化知识图谱
   - 掌握度跟踪
   - 薄弱知识点识别
   - 学习路径优化

## 技术栈

- **框架**: Spring Boot 2.7.14
- **数据库**: MySQL 8.0+
- **缓存**: Redis
- **ORM**: Hibernate/JPA
- **认证**: JWT
- **文件上传**: Multipart
- **API文档**: Swagger/OpenAPI 3.0
- **构建工具**: Maven

## 项目结构

```
src/main/java/com/questionbank/
├── QuestionBankApplication.java          # 应用启动类
├── config/                               # 配置类
│   ├── AppProperties.java               # 应用属性
│   ├── CorsConfig.java                  # CORS跨域配置
│   └── JacksonConfig.java               # JSON配置
├── controller/                           # 控制器层
│   ├── FileUploadController.java        # 文件上传
│   ├── OcrController.java               # OCR识别
│   ├── QuestionSearchController.java    # 题目搜索
│   ├── CollectionController.java        # 收藏管理
│   ├── PhotoSearchController.java       # 拍照启思
│   └── PsychologicalPredictionController.java  # 心理预测
├── service/                              # 业务逻辑层
│   ├── FileUploadService.java           # 文件上传服务
│   ├── OcrService.java                  # OCR服务
│   ├── QuestionSearchService.java       # 题目搜索服务
│   ├── CollectionService.java           # 收藏管理服务
│   ├── PhotoAnalysisService.java        # 拍照分析服务
│   └── PsychologicalPredictionService.java  # 心理预测服务
├── repository/                           # 数据访问层
│   ├── UserRepository.java
│   ├── QuestionRepository.java
│   ├── CollectionRepository.java
│   ├── PhotoSearchRecordRepository.java
│   ├── PsychologicalStateRepository.java
│   └── KnowledgeGraphRepository.java
├── entity/                               # 实体类
│   ├── User.java
│   ├── Question.java
│   ├── Collection.java
│   ├── PhotoSearchRecord.java
│   ├── PsychologicalState.java
│   └── KnowledgeGraph.java
├── dto/                                  # 数据传输对象
│   ├── UploadImageResponseDto.java
│   ├── OcrRecognizeRequestDto.java
│   ├── OcrRecognizeResponseDto.java
│   ├── QuestionSearchRequestDto.java
│   ├── QuestionDto.java
│   ├── QuestionSearchResponseDto.java
│   ├── CollectionRequestDto.java
│   ├── CollectionListResponseDto.java
│   ├── QuestionValidationDto.java
│   ├── GuidingAnalysisDto.java
│   └── KnowledgePointAnalysisDto.java
├── util/                                 # 工具类
│   ├── ApiResponse.java                 # API响应工具
│   ├── JwtUtil.java                     # JWT工具
│   ├── EncryptUtil.java                 # 加密工具
│   ├── FileUploadUtil.java              # 文件上传工具
│   └── SimilarityUtil.java              # 相似度计算工具
└── exception/                            # 异常处理

src/main/resources/
├── application.properties                # 应用配置
├── init.sql                             # 数据库初始化脚本
└── ...
```

## 快速开始

### 环境要求

- Java 8+
- MySQL 8.0+
- Redis (可选，用于缓存)
- Maven 3.6+

### 安装步骤

1. **克隆项目**
```bash
cd question-bank-backend
```

2. **配置数据库**
   - 修改 `src/main/resources/application.properties`
   - 更新数据库连接信息
   ```properties
   spring.datasource.url=jdbc:mysql://localhost:3306/question_bank
   spring.datasource.username=root
   spring.datasource.password=your_password
   ```

3. **初始化数据库**
   - 在MySQL中执行 `src/main/resources/init.sql`
   ```sql
   mysql -u root -p < src/main/resources/init.sql
   ```

4. **构建项目**
```bash
mvn clean package
```

5. **运行应用**
```bash
java -jar target/question-bank-backend-1.0.0.jar
```

或使用Maven直接运行：
```bash
mvn spring-boot:run
```

应用将在 `http://localhost:8080` 启动

## API接口文档

### 1. 文件上传接口

#### 上传图片
```
POST /service/member/uploadImg
```

**请求头**:
- `Content-Type: multipart/form-data`
- `x-token: [用户认证token]`

**请求参数**:
| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| file   | file | 是   | 图片文件 |

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": "https://example.com/uploads/xxx.jpg"
}
```

### 2. OCR识别接口

#### 识别图片文字
```
POST /api/ocr/recognize
```

**请求头**:
- `Content-Type: application/json`
- `x-token: [用户认证token]`

**请求体**:
```json
{
  "imageUrl": "https://example.com/uploads/image.jpg"
}
```

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "text": "识别出的文本",
    "confidence": 0.95,
    "processedImageUrl": "https://example.com/processed/image.jpg"
  }
}
```

### 3. 题目搜索接口

#### 搜索题目
```
POST /api/question/search
```

**请求头**:
- `Content-Type: application/json`
- `x-token: [用户认证token]`

**请求体**:
```json
{
  "keywords": "二次函数",
  "subject": "数学",
  "grade": "高一",
  "limit": 10,
  "offset": 0
}
```

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "total": 100,
    "questions": [
      {
        "id": 1,
        "title": "题目标题",
        "content": "题目内容",
        "answer": "答案解析",
        "difficulty": "中等",
        "subject": "数学",
        "grade": "高一",
        "tags": ["代数", "函数"],
        "similarity": 0.95,
        "createdAt": "2024-01-01T00:00:00"
      }
    ]
  }
}
```

#### 获取题目详情
```
GET /api/question/{id}
```

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": { ... }
}
```

### 4. 收藏管理接口

#### 获取收藏列表
```
POST /service/collect/list?currentPage=1&pageSize=10
```

**请求体**:
```json
{
  "collectType": 0  // 0-全部，1-题库题目，2-古诗文，3-错题笔记
}
```

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "total": 50,
    "currentPage": 1,
    "pageSize": 10,
    "collections": [
      {
        "id": 1,
        "sourceId": 123,
        "collectType": 1,
        "sourceTitle": "题目标题",
        "sourceContent": "题目内容",
        "createdAt": "2024-01-01T00:00:00"
      }
    ]
  }
}
```

#### 获取收藏数量
```
GET /service/collect/count
```

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": 50
}
```

#### 添加收藏
```
POST /service/collect
```

**请求体**:
```json
{
  "sourceId": 123,
  "collectType": 1,
  "sourceTitle": "题目标题"
}
```

#### 取消收藏
```
DELETE /service/collect
```

**请求体**:
```json
{
  "sourceId": 123,
  "collectType": 1
}
```

### 5. 拍照启思接口

#### 验证题目有效性
```
POST /api/photo-search/validate
```

**请求体**:
```json
{
  "questionText": "题目内容"
}
```

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "isValid": true,
    "validityScore": 0.85,
    "validationMessage": "题目有效",
    "issue": null
  }
}
```

#### 分析知识点
```
POST /api/photo-search/analyze-knowledge-points
```

**请求体**:
```json
{
  "questionText": "题目内容",
  "subject": "数学"
}
```

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "knowledgePoints": [
      {
        "name": "函数",
        "category": "代数",
        "relevance": 0.95,
        "description": "函数的定义和性质"
      }
    ],
    "prerequisites": ["集合", "基本运算"],
    "followUpConcepts": ["导数", "积分"]
  }
}
```

#### 生成分步引导
```
POST /api/photo-search/guiding-analysis
```

**请求体**:
```json
{
  "questionText": "题目内容"
}
```

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "solutionPaths": [
      {
        "pathId": 1,
        "description": "直接计算法",
        "steps": [
          "第1步：理解题意",
          "第2步：确定所求量",
          "第3步：选择合适的公式",
          "第4步：进行计算",
          "第5步：验证答案"
        ],
        "difficulty": 1.0,
        "explanation": "这是最直接的解法方式"
      }
    ],
    "recommendedApproach": "直接计算法",
    "keyKnowledgePoints": ["函数概念", "基础运算"]
  }
}
```

#### 完整拍照搜题流程
```
POST /api/photo-search/process
```

**请求体**:
```json
{
  "questionText": "题目内容",
  "subject": "数学"
}
```

**响应**: 包含验证结果、知识点分析和分步引导

### 6. 心理预测接口

#### 分析心理状态
```
POST /api/psychological/analyze
```

**请求体**:
```json
{
  "answerTime": 600,
  "errorPathCount": 2,
  "difficulty": "中等",
  "errorRate": 0.3,
  "continuousTime": 1800,
  "operationCount": 50,
  "correctRate": 0.7,
  "askedForHelp": false,
  "knowledgePointCount": 3
}
```

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 1,
    "userId": 123,
    "anxietyIndex": 45.5,
    "fatigueIndex": 32.0,
    "confidenceIndex": 70.0,
    "cognitiveLoad": 50,
    "emotionStatus": "平稳",
    "interventionSuggestion": "学习状态良好，继续保持。"
  }
}
```

#### 获取最新心理状态
```
GET /api/psychological/latest
```

**响应**: 返回最新的心理状态数据

#### 检查是否需要心理干预
```
GET /api/psychological/needs-intervention
```

**响应**:
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "needsIntervention": false,
    "suggestion": "学习状态良好，继续保持。"
  }
}
```

#### 获取干预建议
```
GET /api/psychological/intervention-suggestion
```

**响应**: 返回个性化的干预建议

## 全局响应格式

所有API接口统一采用以下响应格式：

```json
{
  "code": 200,
  "msg": "success",
  "data": { ... }
}
```

### 状态码定义

| 状态码 | 说明 |
|--------|------|
| 200    | 成功 |
| 400    | 请求参数错误 |
| 401    | 未授权或token过期 |
| 403    | 权限不足 |
| 404    | 资源不存在 |
| 429    | 请求过于频繁 |
| 500    | 服务器内部错误 |
| 502    | 第三方服务错误 |

## 认证方式

所有需要认证的接口都需要在请求头中携带 `x-token`：

```
x-token: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

JWT Token的生成和验证由 `JwtUtil` 类处理。

## 性能优化

1. **缓存策略**
   - 使用Redis缓存热点数据
   - 缓存题目搜索结果

2. **数据库优化**
   - 为常用查询字段建立索引
   - 使用分页查询减少数据量

3. **文件处理**
   - 异步处理大文件上传
   - 文件大小限制10MB

4. **API限流**
   - 实现请求限流防止滥用
   - 建议单个用户每分钟最多100个请求

## 安全性

1. **输入验证**
   - 验证所有用户输入
   - 防止SQL注入和XSS攻击

2. **文件上传安全**
   - 限制允许的文件类型
   - 生成随机文件名
   - 存储在Web根目录外

3. **认证与授权**
   - 使用JWT进行无状态认证
   - Token自动过期（默认7天）

4. **数据加密**
   - 敏感数据加密存储
   - 传输层使用HTTPS

## 扩展功能

### 待实现的功能

1. **OpenAI/Claude集成**
   - 集成大模型进行更高级的题目分析
   - 实现动态模型路由

2. **高级OCR集成**
   - 集成腾讯OCR或百度OCR
   - 支持公式识别

3. **知识图谱增强**
   - Neo4j图数据库集成
   - 更复杂的知识关系分析

4. **实时监控**
   - 学生行为实时分析
   - 实时心理干预提示

5. **报表分析**
   - 学习进度报表
   - 知识掌握度分析
   - 班级情绪热力图

## 故障排除

### 常见问题

1. **数据库连接失败**
   - 检查MySQL是否运行
   - 验证连接字符串和认证信息
   - 检查防火墙设置

2. **OCR识别失败**
   - 检查是否安装了Tesseract
   - 验证图片格式和质量

3. **Token验证失败**
   - 确保Token未过期
   - 检查Token格式是否正确

4. **文件上传失败**
   - 检查上传目录权限
   - 验证文件大小
   - 检查磁盘空间

## 开发指南

### 添加新的API接口

1. 创建对应的Controller类
2. 定义DTO类（如需要）
3. 创建Service业务逻辑
4. 添加Repository数据访问
5. 编写API文档

### 代码规范

- 使用驼峰命名法
- 为所有public方法添加注释
- 使用Lombok简化代码
- 遵循Spring Boot最佳实践

## 部署建议

1. **开发环境**
   - 本地MySQL + Redis
   - Maven构建

2. **测试环境**
   - Docker容器化部署
   - 配置持续集成

3. **生产环境**
   - 云服务器部署
   - 配置负载均衡
   - 实现自动备份

## 许可证

MIT License

## 联系方式

如有问题或建议，请提交Issue或联系开发团队。

---

**项目创建日期**: 2024-02-21
**最后更新**: 2024-02-21
**版本**: 1.0.0
