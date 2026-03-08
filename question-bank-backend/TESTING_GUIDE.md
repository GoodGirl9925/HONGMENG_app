# 后端测试文档

## 项目概述

本文档描述了智能学习系统后端的测试套件，包括单元测试和集成测试。

## 技术栈

- **测试框架**: JUnit 5
- **Mock框架**: Mockito
- **Spring测试**: Spring Boot Test, MockMvc
- **构建工具**: Maven

## 测试文件结构

```
src/test/java/com/questionbank/
├── controller/
│   ├── CollectionControllerTest.java       # 收藏管理控制器测试
│   ├── QuestionSearchControllerTest.java   # 题目搜索控制器测试
│   └── PhotoSearchControllerTest.java      # 拍照搜题控制器测试
├── service/
│   ├── CollectionServiceTest.java          # 收藏服务测试
│   └── QuestionSearchServiceTest.java      # 题目搜索服务测试
└── util/
    ├── JwtUtilTest.java                    # JWT工具类测试
    └── SimilarityUtilTest.java             # 相似度计算工具测试
```

## 测试覆盖范围

### 1. Controller层测试

#### CollectionControllerTest
测试收藏管理相关的API接口：
- ✅ 获取收藏列表（成功/未授权）
- ✅ 获取收藏数量
- ✅ 添加收藏（成功/参数错误/已存在）
- ✅ 取消收藏（成功/参数错误）

#### QuestionSearchControllerTest
测试题目搜索相关的API接口：
- ✅ 搜索题目（成功/空关键词/未授权）
- ✅ 获取题目详情（成功/不存在/未授权）
- ✅ 浏览次数自动增加

#### PhotoSearchControllerTest
测试拍照搜题相关的API接口：
- ✅ 验证题目有效性（成功/空文本）
- ✅ 分析知识点
- ✅ 生成分步引导
- ✅ 完整搜题流程

### 2. Service层测试

#### CollectionServiceTest
测试收藏业务逻辑：
- ✅ 获取收藏列表（含分页）
- ✅ 获取收藏数量
- ✅ 添加收藏（成功/已存在）
- ✅ 取消收藏
- ✅ 检查是否已收藏

#### QuestionSearchServiceTest
测试题目搜索业务逻辑：
- ✅ 搜索题目（成功/空结果/默认分页）
- ✅ 根据ID获取题目（成功/不存在）
- ✅ 增加浏览次数
- ✅ 相似度计算

### 3. Util层测试

#### JwtUtilTest
测试JWT令牌工具：
- ✅ 生成令牌
- ✅ 验证令牌（有效/无效/空）
- ✅ 从令牌提取用户ID
- ✅ 从令牌提取用户名

#### SimilarityUtilTest
测试文本相似度计算：
- ✅ 相同文本相似度
- ✅ 相似文本相似度
- ✅ 不同文本相似度
- ✅ 空文本处理
- ✅ 部分匹配

## 运行测试

### 运行所有测试

```bash
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend
mvn test
```

### 运行特定测试类

```bash
# 运行Controller测试
mvn test -Dtest=CollectionControllerTest

# 运行Service测试
mvn test -Dtest=CollectionServiceTest

# 运行Util测试
mvn test -Dtest=JwtUtilTest
```

### 运行特定测试方法

```bash
mvn test -Dtest=CollectionControllerTest#testGetCollectionList_Success
```

### 生成测试报告

```bash
# 生成Surefire测试报告
mvn surefire-report:report

# 生成代码覆盖率报告（需要配置JaCoCo插件）
mvn clean test jacoco:report
```

测试报告位置：
- Surefire报告: `target/surefire-reports/`
- JaCoCo报告: `target/site/jacoco/index.html`

## 测试配置

### Maven依赖

确保`pom.xml`中包含以下测试依赖：

```xml
<dependencies>
    <!-- Spring Boot Test -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-test</artifactId>
        <scope>test</scope>
    </dependency>

    <!-- JUnit 5 -->
    <dependency>
        <groupId>org.junit.jupiter</groupId>
        <artifactId>junit-jupiter</artifactId>
        <scope>test</scope>
    </dependency>

    <!-- Mockito -->
    <dependency>
        <groupId>org.mockito</groupId>
        <artifactId>mockito-core</artifactId>
        <scope>test</scope>
    </dependency>

    <!-- MockMvc -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
</dependencies>
```

### 测试配置文件

创建 `src/test/resources/application-test.properties`:

```properties
# 测试数据库配置（使用H2内存数据库）
spring.datasource.url=jdbc:h2:mem:testdb
spring.datasource.driverClassName=org.h2.Driver
spring.datasource.username=sa
spring.datasource.password=

# JPA配置
spring.jpa.database-platform=org.hibernate.dialect.H2Dialect
spring.jpa.hibernate.ddl-auto=create-drop
spring.jpa.show-sql=true

# JWT配置
jwt.secret=test-secret-key-for-testing-only
jwt.expiration=3600000

# 日志配置
logging.level.com.questionbank=DEBUG
```

## 测试最佳实践

### 1. 命名规范

测试方法命名遵循：`test<MethodName>_<Scenario>`

```java
@Test
void testGetCollectionList_Success() { }

@Test
void testGetCollectionList_Unauthorized() { }
```

### 2. AAA模式

每个测试方法遵循 Arrange-Act-Assert 模式：

```java
@Test
void testExample() {
    // Arrange - 准备测试数据
    Long userId = 100L;

    // Act - 执行被测试的方法
    Long count = service.getCount(userId);

    // Assert - 验证结果
    assertEquals(5L, count);
}
```

### 3. Mock使用

- 使用`@MockBean`注入Spring管理的Mock对象
- 使用`@Mock`注入普通Mock对象
- 使用`when().thenReturn()`设置Mock行为
- 使用`verify()`验证方法调用

```java
@MockBean
private CollectionService collectionService;

@Test
void testExample() {
    when(collectionService.getCount(anyLong())).thenReturn(5L);

    // ... 测试代码 ...

    verify(collectionService, times(1)).getCount(anyLong());
}
```

### 4. 测试隔离

- 每个测试方法独立运行
- 使用`@BeforeEach`初始化测试数据
- 使用`@AfterEach`清理测试数据（如需要）

## 常见问题

### 1. 测试失败：找不到Bean

**问题**: `No qualifying bean of type 'xxx' available`

**解决方案**:
- 确保使用`@WebMvcTest`或`@SpringBootTest`注解
- 使用`@MockBean`注入依赖的Bean

### 2. JWT测试失败

**问题**: JWT验证失败

**解决方案**:
- 确保测试配置文件中有正确的JWT密钥
- 使用Mock的JwtUtil，不依赖真实的JWT生成

### 3. 数据库连接错误

**问题**: 测试时无法连接数据库

**解决方案**:
- 使用H2内存数据库进行测试
- 在`application-test.properties`中配置测试数据源

### 4. MockMvc返回404

**问题**: `MockMvc.perform()`返回404

**解决方案**:
- 检查请求路径是否正确
- 确保Controller类上有正确的`@RequestMapping`注解
- 使用`@WebMvcTest(ControllerClass.class)`指定要测试的Controller

## 持续集成

### GitHub Actions配置示例

创建 `.github/workflows/test.yml`:

```yaml
name: Backend Tests

on:
  push:
    branches: [ master, develop ]
  pull_request:
    branches: [ master, develop ]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
    - uses: actions/checkout@v2

    - name: Set up JDK 8
      uses: actions/setup-java@v2
      with:
        java-version: '8'
        distribution: 'adopt'

    - name: Run tests
      run: mvn clean test

    - name: Generate test report
      run: mvn surefire-report:report

    - name: Upload test results
      uses: actions/upload-artifact@v2
      if: always()
      with:
        name: test-results
        path: target/surefire-reports/
```

## 测试覆盖率目标

- **整体覆盖率**: ≥ 80%
- **Controller层**: ≥ 85%
- **Service层**: ≥ 90%
- **Util层**: ≥ 95%

## 扩展测试

### 需要添加的测试

1. **OcrController和OcrService测试**
   - OCR图片识别功能
   - 错误处理

2. **FileUploadController和FileUploadService测试**
   - 文件上传功能
   - 文件类型验证
   - 文件大小限制

3. **PsychologicalPredictionController测试**
   - 心理状态预测
   - 数据分析

4. **Repository层集成测试**
   - 数据库查询测试
   - 自定义查询方法测试

5. **端到端测试**
   - 完整业务流程测试
   - API集成测试

### 性能测试

使用JMeter或Gatling进行性能测试：

```bash
# 安装JMeter
brew install jmeter

# 运行性能测试
jmeter -n -t test-plan.jmx -l results.jtl
```

### 安全测试

- SQL注入测试
- XSS攻击测试
- CSRF测试
- JWT令牌安全测试

## 测试数据管理

### 测试数据初始化

创建 `src/test/resources/data.sql`:

```sql
-- 插入测试用户
INSERT INTO user (id, username, email, password) VALUES
(100, 'testuser', 'test@example.com', 'encrypted_password');

-- 插入测试题目
INSERT INTO question (id, title, content, answer, difficulty, subject, grade, view_count) VALUES
(200, '测试题目', '这是一道测试题', '答案', 2, '数学', '初中', 0);

-- 插入测试收藏
INSERT INTO collection (id, member_id, source_id, collect_type, source_title) VALUES
(1, 100, 200, 1, '测试题目');
```

## 调试测试

### 在IDE中运行测试

**IntelliJ IDEA**:
1. 右键点击测试类或方法
2. 选择 "Run 'TestName'" 或 "Debug 'TestName'"

**Eclipse**:
1. 右键点击测试类
2. 选择 "Run As" > "JUnit Test"

### 查看测试日志

在测试中添加日志输出：

```java
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@Test
void testExample() {
    Logger logger = LoggerFactory.getLogger(getClass());
    logger.info("开始测试...");

    // 测试代码

    logger.info("测试完成");
}
```

## 总结

本测试套件提供了全面的后端功能测试，确保代码质量和系统稳定性。定期运行测试并保持高覆盖率是保证项目质量的关键。

## 联系方式

如有测试相关问题，请联系开发团队。
