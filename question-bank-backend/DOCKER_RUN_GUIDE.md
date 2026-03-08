# Docker 部署运行文档

## 目录

- [前置条件](#前置条件)
- [项目结构](#项目结构)
- [快速启动](#快速启动)
- [服务说明](#服务说明)
- [常用命令](#常用命令)
- [配置修改](#配置修改)
- [常见问题](#常见问题)

---

## 前置条件

| 软件 | 最低版本 | 说明 |
|------|----------|------|
| Docker | 20.10+ | [下载地址](https://docs.docker.com/get-docker/) |
| Docker Compose | 2.0+ | Docker Desktop 已内置 |

> 无需安装 Java、Maven、MySQL、Redis，全部由 Docker 管理。

验证安装：

```bash
docker --version
docker compose version
```

---

## 项目结构

```
question-bank-backend/
├── Dockerfile              # 后端镜像构建文件（多阶段构建）
├── docker-compose.yml      # 完整服务编排（MySQL + Redis + 后端）
├── docker-start.sh         # 交互式管理脚本
├── .dockerignore           # Docker 构建忽略文件
├── docker/
│   └── mysql/
│       ├── conf/my.cnf     # MySQL 配置
│       └── init/init.sql   # 数据库初始化 SQL
├── src/                    # Spring Boot 源码
└── pom.xml                 # Maven 依赖
```

---

## 快速启动

### 一键启动所有服务

```bash
cd question-bank-backend

# 首次启动（构建镜像 + 启动所有容器）
docker compose up -d --build
```

首次启动会在容器内自动完成 Maven 编译，耗时较长（取决于网络下载依赖速度）。后续启动无需重新编译，速度很快。

### 验证启动状态

```bash
# 查看所有容器状态
docker compose ps
```

正常输出示例：

```
NAME                      STATUS          PORTS
question-bank-mysql       healthy         0.0.0.0:3306->3306/tcp
question-bank-redis       healthy         0.0.0.0:6379->6379/tcp
question-bank-backend     running         0.0.0.0:8080->8080/tcp
```

后端服务启动成功后，访问：

```
http://localhost:8080
```

---

## 服务说明

| 服务 | 容器名 | 宿主机端口 | 说明 |
|------|--------|-----------|------|
| Spring Boot 后端 | question-bank-backend | 8080 | REST API 服务 |
| MySQL 8.0 | question-bank-mysql | 3306 | 主数据库 |
| Redis 7 | question-bank-redis | 6379 | 缓存服务 |

**数据库连接信息：**

```
主机:     localhost
端口:     3306
数据库名: question_bank
用户名:   root
密码:     123456
```

**持久化存储：**

| 路径 | 说明 |
|------|------|
| `./uploads/` | 上传的图片文件 |
| `./logs/` | 应用日志 |
| Docker 卷 `mysql_data` | MySQL 数据文件 |
| Docker 卷 `redis_data` | Redis 持久化数据 |

---

## 常用命令

### 启动 / 停止

```bash
# 启动所有服务
docker compose up -d

# 停止所有服务（保留数据）
docker compose down

# 停止并删除所有数据卷（危险：数据库数据会清空）
docker compose down -v
```

### 重新构建

```bash
# 修改了源码后，重新构建后端镜像并重启
docker compose up -d --build backend
```

### 查看日志

```bash
# 查看所有服务日志（实时滚动）
docker compose logs -f

# 只看后端日志
docker compose logs -f backend

# 只看 MySQL 日志
docker compose logs -f mysql
```

### 进入容器

```bash
# 进入 MySQL 命令行
docker exec -it question-bank-mysql mysql -u root -p123456

# 进入后端容器 Shell
docker exec -it question-bank-backend sh
```

### 数据库备份与恢复

```bash
# 备份数据库
docker exec question-bank-mysql mysqldump -u root -p123456 question_bank > backup_$(date +%Y%m%d).sql

# 恢复数据库
docker exec -i question-bank-mysql mysql -u root -p123456 question_bank < backup_20240101.sql
```

### 使用管理脚本

项目提供了一个交互式管理脚本，包含上述所有操作：

```bash
chmod +x docker-start.sh
./docker-start.sh
```

---

## 配置修改

### 修改端口

编辑 `docker-compose.yml`，修改 `ports` 节：

```yaml
# 将宿主机 9090 映射到容器 8080
ports:
  - "9090:8080"
```

### 修改数据库密码

编辑 `docker-compose.yml` 中所有涉及密码的地方（需保持一致）：

```yaml
# MySQL 服务
MYSQL_ROOT_PASSWORD: 你的新密码

# 后端服务
SPRING_DATASOURCE_PASSWORD: 你的新密码
```

### 修改 JWT 密钥（生产环境必须修改）

在 `docker-compose.yml` 的 `backend.environment` 下添加：

```yaml
environment:
  # ... 其他配置 ...
  APP_JWT_SECRET: 你的强随机密钥至少32位
```

### 配置 AI API Key

```yaml
environment:
  # ... 其他配置 ...
  APP_AI_API-KEY: sk-你的OpenAI密钥
  APP_AI_API-URL: https://api.openai.com/v1
```

### 限制容器内存

```yaml
backend:
  # ...
  deploy:
    resources:
      limits:
        memory: 512M
```

---

## 常见问题

### 后端启动失败：Connection refused to MySQL

**原因**：MySQL 容器尚未完成初始化，后端先于 MySQL 就绪。

**解决**：等待 MySQL 变为 `healthy` 状态后，重启后端：

```bash
docker compose restart backend
```

### MySQL 启动失败：Permission denied

**原因**：数据卷权限问题（Linux 环境常见）。

**解决**：

```bash
sudo chown -R 999:999 ./docker/mysql/
docker compose up -d
```

### 端口已被占用

**错误**：`Bind for 0.0.0.0:3306 failed: port is already allocated`

**解决**：修改 `docker-compose.yml` 中的宿主机端口，或停止占用该端口的进程：

```bash
# 找出占用端口的进程
lsof -i :3306
```

### 镜像构建时 Maven 下载依赖慢

**原因**：默认从 Maven Central（境外）下载。

**解决**：在 `pom.xml` 中添加阿里云镜像，或在 Dockerfile 中挂载本地 `~/.m2` 目录：

在 `docker-compose.yml` 的 `backend` 服务中添加：

```yaml
volumes:
  - ~/.m2:/root/.m2   # 复用本机 Maven 缓存
  - ./uploads:/app/uploads
  - ./logs:/app/logs
```

### 查看后端应用日志文件

```bash
# 实时查看应用日志文件
docker exec question-bank-backend tail -f /app/logs/application.log

# 或直接查看宿主机挂载目录
tail -f logs/application.log
```
