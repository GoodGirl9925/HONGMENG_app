# ============================================================
# 多阶段构建：阶段1 - 编译打包
# ============================================================
FROM maven:3.8.6-openjdk-8-slim AS build

WORKDIR /app

# 先单独复制 pom.xml，利用 Docker 层缓存加速依赖下载
COPY pom.xml .
RUN mvn dependency:go-offline -B -q

# 复制源码并打包（跳过测试）
COPY src ./src
RUN mvn package -DskipTests -B -q

# ============================================================
# 多阶段构建：阶段2 - 运行镜像（只含 JRE，体积更小）
# ============================================================
FROM eclipse-temurin:8-jre

WORKDIR /app

# 设置时区
RUN apt-get update && apt-get install -y --no-install-recommends tzdata curl && \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    echo "Asia/Shanghai" > /etc/timezone && \
    rm -rf /var/lib/apt/lists/*

# 创建上传和日志目录
RUN mkdir -p /app/uploads /app/logs

# 从构建阶段复制 JAR
COPY --from=build /app/target/question-bank-backend-1.0.0.jar app.jar

EXPOSE 8080

# 容器感知 JVM 参数：自动适配容器内存限制
ENTRYPOINT ["java", \
  "-XX:+UseContainerSupport", \
  "-XX:MaxRAMPercentage=75.0", \
  "-Djava.security.egd=file:/dev/./urandom", \
  "-jar", "app.jar"]
