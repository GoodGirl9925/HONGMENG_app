# 部署指南

## 本地开发环境部署

### 1. 环境准备

#### 安装依赖
```bash
# macOS
brew install java mysql redis maven

# Ubuntu/Debian
sudo apt-get install default-jdk mysql-server redis-server maven

# Windows
# 下载安装 JDK, MySQL, Redis, Maven
```

#### 启动MySQL
```bash
# macOS
brew services start mysql-server

# Ubuntu/Debian
sudo service mysql start

# Windows
# 在Services中启动MySQL service
```

#### 启动Redis
```bash
# macOS
brew services start redis

# Ubuntu/Debian
sudo service redis-server start

# Windows
# redis-server.exe
```

### 2. 项目配置

#### 创建数据库
```bash
mysql -u root -p < src/main/resources/init.sql
```

#### 修改application.properties
```properties
# 数据库配置
spring.datasource.url=jdbc:mysql://localhost:3306/question_bank
spring.datasource.username=root
spring.datasource.password=password  # 修改为你的MySQL密码

# Redis配置
spring.redis.host=localhost
spring.redis.port=6379
spring.redis.password=              # 如果有密码，填入

# 文件上传配置
app.upload.dir=./uploads           # 修改为你的上传目录

# JWT配置
app.jwt.secret=YourSecretKey       # 修改为安全的密钥
```

### 3. 构建与运行

#### 使用Maven运行
```bash
cd question-bank-backend
mvn clean package
java -jar target/question-bank-backend-1.0.0.jar
```

或直接用Maven运行
```bash
mvn spring-boot:run
```

#### 构建Docker镜像
```bash
mvn clean package
docker build -t question-bank-backend:1.0.0 .
```

### 4. 验证部署
```bash
# 检查应用是否启动成功
curl http://localhost:8080/actuator/health

# 创建上传目录
mkdir -p ./uploads

# 查看日志
tail -f logs/application.log
```

---

## Docker Compose 快速部署

### 一键启动
```bash
docker-compose up -d
```

### 停止服务
```bash
docker-compose down
```

### 查看日志
```bash
docker-compose logs -f backend
```

---

## Docker 容器部署

### 构建镜像
```bash
docker build -t question-bank:latest .
```

### 运行容器
```bash
docker run -d \
  --name question-bank \
  -p 8080:8080 \
  -e SPRING_DATASOURCE_URL=jdbc:mysql://mysql:3306/question_bank \
  -e SPRING_DATASOURCE_USERNAME=root \
  -e SPRING_DATASOURCE_PASSWORD=password \
  -e SPRING_REDIS_HOST=redis \
  -v /path/to/uploads:/app/uploads \
  question-bank:latest
```

---

## 云服务器部署 (AWS/阿里云/腾讯云)

### 1. 准备服务器
- 选择Linux系统(Ubuntu 20.04 或 CentOS 8+)
- 配置安全组允许8080端口访问
- 配置RDS数据库 (或自建MySQL)
- 配置Redis缓存

### 2. 部署步骤

#### SSH登录服务器
```bash
ssh -i your-key.pem ubuntu@your-server-ip
```

#### 安装Java和Maven
```bash
sudo apt-get update
sudo apt-get install -y default-jdk maven git
```

#### 克隆项目
```bash
git clone <project-url> question-bank-backend
cd question-bank-backend
```

#### 配置环境变量
```bash
# 编辑application.properties
nano src/main/resources/application.properties

# 或通过环境变量
export SPRING_DATASOURCE_URL=jdbc:mysql://db-host:3306/question_bank
export SPRING_DATASOURCE_USERNAME=root
export SPRING_DATASOURCE_PASSWORD=password
export SPRING_REDIS_HOST=redis-host
```

#### 构建项目
```bash
mvn clean package -DskipTests
```

#### 后台运行应用
```bash
nohup java -jar target/question-bank-backend-1.0.0.jar > app.log 2>&1 &
```

#### 配置开机自启 (使用systemd)
```bash
sudo nano /etc/systemd/system/question-bank.service
```

添加以下内容:
```ini
[Unit]
Description=Question Bank Backend Service
After=network.target

[Service]
Type=simple
User=ubuntu
WorkingDirectory=/home/ubuntu/question-bank-backend
ExecStart=/usr/bin/java -jar /home/ubuntu/question-bank-backend/target/question-bank-backend-1.0.0.jar
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

启用服务:
```bash
sudo systemctl daemon-reload
sudo systemctl enable question-bank
sudo systemctl start question-bank
```

### 3. 配置反向代理 (Nginx)

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # 静态文件缓存
    location /uploads/ {
        alias /home/ubuntu/question-bank-backend/uploads/;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
```

### 4. SSL配置 (HTTPS)

使用Let's Encrypt:
```bash
sudo apt-get install -y certbot python3-certbot-nginx
sudo certbot certonly --nginx -d your-domain.com
```

在Nginx配置中添加:
```nginx
listen 443 ssl;
ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;
```

### 5. 监控与日志

#### 查看应用日志
```bash
tail -f /home/ubuntu/question-bank-backend/app.log
```

#### 查看系统资源使用
```bash
htop
free -h
df -h
```

#### 配置日志轮转
```bash
sudo nano /etc/logrotate.d/question-bank
```

添加:
```
/home/ubuntu/question-bank-backend/app.log {
    daily
    rotate 7
    compress
    delaycompress
    notifempty
    create 0644 ubuntu ubuntu
}
```

---

## 性能优化

### 1. JVM配置
```bash
java -Xms512m -Xmx2g \
     -XX:+UseG1GC \
     -XX:MaxGCPauseMillis=200 \
     -jar target/question-bank-backend-1.0.0.jar
```

### 2. MySQL优化
```sql
-- 创建索引
ALTER TABLE t_question ADD FULLTEXT INDEX ft_search (title, content);
ALTER TABLE t_collection ADD INDEX idx_member_id (member_id);

-- 优化配置
SET GLOBAL max_connections=500;
SET GLOBAL connection_max_age=28800;
```

### 3. Redis优化
- 配置持久化 (RDB/AOF)
- 设置合适的过期时间
- 监控内存使用

### 4. 负载均衡
```nginx
upstream backend {
    server 10.0.0.1:8080;
    server 10.0.0.2:8080;
    server 10.0.0.3:8080;
}

server {
    listen 80;
    location / {
        proxy_pass http://backend;
    }
}
```

---

## 故障恢复

### 数据库备份
```bash
# 手动备份
mysqldump -u root -p question_bank > backup.sql

# 自动备份脚本
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
mysqldump -u root -p question_bank > backup_$DATE.sql
```

### 数据库恢复
```bash
mysql -u root -p question_bank < backup.sql
```

### 应用重启
```bash
systemctl restart question-bank
```

---

## 监控告警

### 使用Prometheus + Grafana

1. 集成Micrometer
```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>
```

2. 配置Prometheus抓取
```yaml
scrape_configs:
  - job_name: 'question-bank'
    static_configs:
      - targets: ['localhost:8080']
    metrics_path: '/actuator/prometheus'
```

3. 在Grafana中创建仪表板监控应用指标

---

## 更新与维护

### 应用更新
```bash
# 构建新版本
mvn clean package

# 停止旧版本
systemctl stop question-bank

# 替换新版本
cp target/question-bank-backend-1.0.0.jar /opt/

# 启动新版本
systemctl start question-bank
```

### 数据库迁移
```bash
# 使用Flyway管理数据库版本
# 在src/main/resources/db/migration/中添加SQL脚本
```

---

最后更新时间: 2024-02-21
