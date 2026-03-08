# Docker MySQL 8 部署指南

## 概述

本文档说明如何使用Docker部署MySQL 8数据库，方便团队成员快速搭建开发环境。

## 配置信息

- **MySQL版本**: 8.0
- **数据库名**: question_bank
- **Root密码**: 123456
- **端口**: 3306
- **字符集**: utf8mb4
- **时区**: Asia/Shanghai

## 快速开始

### 方法1: 仅启动MySQL（推荐用于开发）

```bash
# 进入后端项目目录
cd /Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend

# 仅启动MySQL
docker-compose up -d mysql

# 查看MySQL日志
docker-compose logs -f mysql

# 等待MySQL启动完成（约30秒）
```

### 方法2: 启动完整服务（MySQL + Redis + 后端）

```bash
# 启动所有服务
docker-compose up -d

# 查看所有服务状态
docker-compose ps

# 查看日志
docker-compose logs -f
```

### 方法3: 使用启动脚本

```bash
# 使用提供的启动脚本
./docker-start.sh

# 选择选项：
# 1. 仅启动MySQL
# 2. 启动MySQL + Redis
# 3. 启动所有服务（MySQL + Redis + 后端）
# 4. 停止所有服务
# 5. 重启服务
# 6. 查看服务状态
# 7. 查看日志
# 8. 清理数据（危险操作）
```

## 连接MySQL

### 使用命令行连接

```bash
# 从宿主机连接
mysql -h 127.0.0.1 -P 3306 -u root -p123456

# 或使用Docker exec进入容器
docker exec -it question-bank-mysql mysql -u root -p123456
```

### 使用MySQL客户端工具

- **主机**: localhost 或 127.0.0.1
- **端口**: 3306
- **用户名**: root
- **密码**: 123456
- **数据库**: question_bank

推荐工具：
- MySQL Workbench
- DBeaver
- Navicat
- DataGrip

### 在应用中连接

**Spring Boot配置** (`application.properties`):

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/question_bank?useUnicode=true&characterEncoding=utf8&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai
spring.datasource.username=root
spring.datasource.password=123456
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver
```

## 数据库初始化

数据库会在首次启动时自动初始化，包括：

1. 创建数据库 `question_bank`
2. 创建所有表结构：
   - t_user (用户表)
   - t_question (题目表)
   - t_collection (收藏表)
   - t_photo_search_record (拍照搜题记录表)
   - t_psychological_state (心理状态表)
   - t_knowledge_graph (知识图谱表)
3. 插入示例数据

初始化脚本位置: `docker/mysql/init/init.sql`

## 数据持久化

MySQL数据存储在Docker volume中，即使容器删除，数据也不会丢失。

```bash
# 查看数据卷
docker volume ls | grep mysql

# 查看数据卷详情
docker volume inspect question-bank-backend_mysql_data
```

## 常用操作

### 查看服务状态

```bash
# 查看所有服务
docker-compose ps

# 查看MySQL状态
docker-compose ps mysql
```

### 查看日志

```bash
# 查看MySQL日志
docker-compose logs mysql

# 实时查看日志
docker-compose logs -f mysql

# 查看最近100行日志
docker-compose logs --tail=100 mysql
```

### 停止服务

```bash
# 停止所有服务
docker-compose down

# 仅停止MySQL
docker-compose stop mysql

# 停止并删除容器（数据不会丢失）
docker-compose down
```

### 重启服务

```bash
# 重启所有服务
docker-compose restart

# 仅重启MySQL
docker-compose restart mysql
```

### 进入MySQL容器

```bash
# 进入容器bash
docker exec -it question-bank-mysql bash

# 直接进入MySQL命令行
docker exec -it question-bank-mysql mysql -u root -p123456
```

## 数据备份与恢复

### 备份数据库

```bash
# 备份整个数据库
docker exec question-bank-mysql mysqldump -u root -p123456 question_bank > backup_$(date +%Y%m%d_%H%M%S).sql

# 备份特定表
docker exec question-bank-mysql mysqldump -u root -p123456 question_bank t_user t_question > backup_tables.sql

# 备份所有数据库
docker exec question-bank-mysql mysqldump -u root -p123456 --all-databases > backup_all.sql
```

### 恢复数据库

```bash
# 从备份文件恢复
docker exec -i question-bank-mysql mysql -u root -p123456 question_bank < backup.sql

# 或者先进入容器再恢复
docker cp backup.sql question-bank-mysql:/tmp/
docker exec -it question-bank-mysql mysql -u root -p123456 question_bank -e "source /tmp/backup.sql"
```

## 数据清理

### 清理容器（保留数据）

```bash
# 停止并删除容器
docker-compose down

# 数据卷不会被删除，下次启动时数据仍然存在
```

### 完全清理（删除所有数据）

```bash
# 停止并删除容器和数据卷
docker-compose down -v

# 警告：这会删除所有数据！
```

### 重置数据库

```bash
# 1. 停止服务
docker-compose down

# 2. 删除数据卷
docker volume rm question-bank-backend_mysql_data

# 3. 重新启动（会重新初始化）
docker-compose up -d mysql
```

## 性能优化

### 调整MySQL配置

编辑 `docker/mysql/conf/my.cnf` 文件，根据服务器配置调整参数：

```ini
[mysqld]
# 根据服务器内存调整
innodb_buffer_pool_size=512M  # 建议设置为物理内存的50-70%

# 根据并发连接数调整
max_connections=500

# 查询缓存
query_cache_size=64M
```

修改后重启MySQL：

```bash
docker-compose restart mysql
```

### 监控性能

```bash
# 查看MySQL进程列表
docker exec -it question-bank-mysql mysql -u root -p123456 -e "SHOW PROCESSLIST;"

# 查看数据库状态
docker exec -it question-bank-mysql mysql -u root -p123456 -e "SHOW STATUS;"

# 查看慢查询
docker exec -it question-bank-mysql mysql -u root -p123456 -e "SHOW VARIABLES LIKE 'slow_query%';"
```

## 故障排查

### MySQL无法启动

```bash
# 查看详细日志
docker-compose logs mysql

# 常见问题：
# 1. 端口被占用 - 修改docker-compose.yml中的端口映射
# 2. 权限问题 - 检查数据卷权限
# 3. 配置错误 - 检查my.cnf配置文件
```

### 无法连接MySQL

```bash
# 检查MySQL是否运行
docker-compose ps mysql

# 检查端口是否开放
netstat -an | grep 3306

# 测试连接
docker exec -it question-bank-mysql mysql -u root -p123456 -e "SELECT 1;"
```

### 密码错误

```bash
# 重置root密码
docker exec -it question-bank-mysql mysql -u root -p123456 -e "ALTER USER 'root'@'%' IDENTIFIED BY '新密码';"

# 刷新权限
docker exec -it question-bank-mysql mysql -u root -p123456 -e "FLUSH PRIVILEGES;"
```

### 数据丢失

```bash
# 检查数据卷是否存在
docker volume ls | grep mysql

# 检查数据卷内容
docker run --rm -v question-bank-backend_mysql_data:/data alpine ls -la /data
```

## 安全建议

### 生产环境配置

1. **修改默认密码**
   ```bash
   # 在docker-compose.yml中修改
   MYSQL_ROOT_PASSWORD: 你的强密码
   ```

2. **创建专用用户**
   ```sql
   CREATE USER 'app_user'@'%' IDENTIFIED BY '强密码';
   GRANT ALL PRIVILEGES ON question_bank.* TO 'app_user'@'%';
   FLUSH PRIVILEGES;
   ```

3. **限制远程访问**
   ```yaml
   # 仅允许本地访问
   ports:
     - "127.0.0.1:3306:3306"
   ```

4. **启用SSL连接**
   ```ini
   [mysqld]
   require_secure_transport=ON
   ```

5. **定期备份**
   ```bash
   # 设置定时备份任务
   0 2 * * * /path/to/backup-script.sh
   ```

## 团队协作

### 分享给团队成员

团队成员只需要：

1. 安装Docker和Docker Compose
2. 克隆项目代码
3. 运行 `docker-compose up -d mysql`
4. 等待初始化完成

### 统一开发环境

所有团队成员使用相同的：
- MySQL版本 (8.0)
- 数据库配置
- 初始数据
- 字符集和时区

## 常见问题

### Q: 如何修改MySQL密码？

A: 修改 `docker-compose.yml` 中的 `MYSQL_ROOT_PASSWORD`，然后重新创建容器：
```bash
docker-compose down
docker volume rm question-bank-backend_mysql_data
docker-compose up -d mysql
```

### Q: 如何导入现有数据？

A: 将SQL文件放到 `docker/mysql/init/` 目录，或使用 `docker exec` 导入：
```bash
docker exec -i question-bank-mysql mysql -u root -p123456 question_bank < your_data.sql
```

### Q: 如何升级MySQL版本？

A: 修改 `docker-compose.yml` 中的镜像版本，然后重新创建容器：
```yaml
image: mysql:8.0.35  # 指定具体版本
```

### Q: 数据存储在哪里？

A: 数据存储在Docker volume中，可以通过以下命令查看：
```bash
docker volume inspect question-bank-backend_mysql_data
```

## 相关文档

- [Docker Compose文档](https://docs.docker.com/compose/)
- [MySQL 8.0官方文档](https://dev.mysql.com/doc/refman/8.0/en/)
- [项目README](README.md)
- [部署文档](DEPLOYMENT.md)

---

**最后更新**: 2026-02-22
**维护者**: 开发团队
