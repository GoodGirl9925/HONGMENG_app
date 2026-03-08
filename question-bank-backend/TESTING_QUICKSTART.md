# 后端测试快速开始指南

## 概述

本指南帮助你快速开始运行后端测试，确保代码质量和功能正确性。

## 前置条件

确保已安装以下工具：

- Java 8 或更高版本
- Maven 3.6 或更高版本
- Git

验证安装：

```bash
java -version
mvn -version
git --version
```

## 快速开始

### 方法1：使用测试脚本（推荐）

```bash
# 进入后端项目目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend

# 运行测试脚本
./run-tests.sh
```

脚本提供以下选项：
1. 运行所有测试
2. 运行Controller层测试
3. 运行Service层测试
4. 运行Util层测试
5. 运行集成测试
6. 生成测试报告
7. 生成代码覆盖率报告
8. 运行特定测试类
9. 清理测试缓存

### 方法2：使用Maven命令

```bash
# 进入后端项目目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend

# 运行所有测试
mvn test

# 运行特定测试类
mvn test -Dtest=CollectionControllerTest

# 运行特定测试方法
mvn test -Dtest=CollectionControllerTest#testGetCollectionList_Success
```

## 测试文件说明

### Controller层测试

测试REST API接口的正确性：

```bash
# 测试收藏管理接口
mvn test -Dtest=CollectionControllerTest

# 测试题目搜索接口
mvn test -Dtest=QuestionSearchControllerTest

# 测试拍照搜题接口
mvn test -Dtest=PhotoSearchControllerTest
```

### Service层测试

测试业务逻辑的正确性：

```bash
# 测试收藏服务
mvn test -Dtest=CollectionServiceTest

# 测试题目搜索服务
mvn test -Dtest=QuestionSearchServiceTest
```

### Util层测试

测试工具类的功能：

```bash
# 测试JWT工具
mvn test -Dtest=JwtUtilTest

# 测试相似度计算工具
mvn test -Dtest=SimilarityUtilTest
```

### 集成测试

测试完整的业务流程：

```bash
# 运行所有集成测试
mvn test -Dtest=*IntegrationTest
```

## 查看测试结果

### 命令行输出

测试运行后会在命令行显示结果：

```
[INFO] Tests run: 10, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD SUCCESS
```

### 生成HTML报告

```bash
# 生成Surefire测试报告
mvn surefire-report:report

# 报告位置
open target/site/surefire-report.html
```

### 生成代码覆盖率报告

```bash
# 生成JaCoCo覆盖率报告
mvn clean test jacoco:report

# 报告位置
open target/site/jacoco/index.html
```

## 常见测试场景

### 场景1：提交代码前验证

```bash
# 运行所有测试确保没有破坏现有功能
mvn clean test

# 如果测试通过，可以提交代码
git add .
git commit -m "你的提交信息"
git push
```

### 场景2：开发新功能

```bash
# 1. 编写测试（TDD方式）
# 创建测试文件：src/test/java/com/questionbank/service/NewServiceTest.java

# 2. 运行测试（应该失败）
mvn test -Dtest=NewServiceTest

# 3. 实现功能代码
# 编辑：src/main/java/com/questionbank/service/NewService.java

# 4. 再次运行测试（应该通过）
mvn test -Dtest=NewServiceTest
```

### 场景3：修复Bug

```bash
# 1. 编写重现Bug的测试
# 在相应的测试文件中添加测试方法

# 2. 运行测试确认Bug存在
mvn test -Dtest=YourServiceTest#testBugScenario

# 3. 修复Bug

# 4. 运行测试确认Bug已修复
mvn test -Dtest=YourServiceTest#testBugScenario

# 5. 运行所有测试确保没有引入新问题
mvn test
```

### 场景4：重构代码

```bash
# 1. 运行所有测试确保当前代码正常
mvn test

# 2. 进行重构

# 3. 再次运行所有测试确保重构没有破坏功能
mvn test

# 4. 检查代码覆盖率
mvn jacoco:report
open target/site/jacoco/index.html
```

## 测试数据管理

### 使用测试数据库

测试使用H2内存数据库，配置在 `src/test/resources/application-test.properties`:

```properties
spring.datasource.url=jdbc:h2:mem:testdb
spring.datasource.driverClassName=org.h2.Driver
spring.jpa.hibernate.ddl-auto=create-drop
```

### 准备测试数据

在测试类的 `@BeforeEach` 方法中准备数据：

```java
@BeforeEach
void setUp() {
    // 清理数据
    repository.deleteAll();

    // 创建测试数据
    TestEntity entity = new TestEntity();
    entity.setName("测试");
    repository.save(entity);
}
```

## 调试测试

### 在IDE中运行测试

**IntelliJ IDEA:**
1. 打开测试文件
2. 点击测试方法旁的绿色运行按钮
3. 或右键点击测试类 → Run 'TestClassName'

**Eclipse:**
1. 打开测试文件
2. 右键点击测试类 → Run As → JUnit Test

### 使用断点调试

1. 在测试代码或被测试代码中设置断点
2. 以Debug模式运行测试
3. 逐步执行代码，查看变量值

### 查看详细日志

在 `application-test.properties` 中调整日志级别：

```properties
logging.level.com.questionbank=DEBUG
logging.level.org.springframework.web=DEBUG
```

## 持续集成

### 本地CI模拟

```bash
# 模拟CI环境运行测试
mvn clean verify

# 这会执行：
# 1. 清理之前的构建
# 2. 编译代码
# 3. 运行测试
# 4. 打包应用
```

### GitHub Actions

项目已配置GitHub Actions，每次push或PR时自动运行测试。

查看测试结果：
1. 访问GitHub仓库
2. 点击 "Actions" 标签
3. 查看最新的workflow运行结果

## 性能测试

### 测试执行时间

```bash
# 查看每个测试的执行时间
mvn test -Dtest=CollectionServiceTest -X | grep "Time elapsed"
```

### 优化慢速测试

如果测试运行缓慢：

1. 使用 `@MockBean` 替代真实依赖
2. 减少测试数据量
3. 使用内存数据库
4. 并行运行测试（Maven Surefire配置）

## 故障排查

### 测试失败

```bash
# 查看详细错误信息
mvn test -X

# 查看测试报告
cat target/surefire-reports/TEST-*.xml
```

### 依赖问题

```bash
# 更新依赖
mvn clean install -U

# 查看依赖树
mvn dependency:tree
```

### 端口冲突

如果测试时出现端口冲突：

```properties
# 在 application-test.properties 中修改端口
server.port=0  # 使用随机端口
```

## 最佳实践

1. **频繁运行测试**: 每次修改代码后都运行相关测试
2. **保持测试独立**: 每个测试应该独立运行，不依赖其他测试
3. **使用有意义的测试名**: 测试名应该清楚描述测试场景
4. **保持测试简单**: 一个测试只测试一个功能点
5. **及时修复失败的测试**: 不要让失败的测试累积

## 下一步

- 阅读完整的 [测试文档](TESTING_GUIDE.md)
- 查看 [API测试文档](API_TEST.md)
- 了解 [项目架构](ARCHITECTURE.md)

## 获取帮助

如果遇到问题：

1. 查看测试日志: `target/surefire-reports/`
2. 查看项目文档: `README.md`, `TESTING_GUIDE.md`
3. 联系团队成员

---

**祝测试顺利！** 🎉
