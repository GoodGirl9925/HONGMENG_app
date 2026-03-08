#!/bin/bash

# Docker MySQL 启动脚本
# 用于快速启动和管理MySQL容器

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 项目根目录（自动解析脚本所在目录，支持任意路径）
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Docker MySQL 管理脚本${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# 切换到项目目录
cd "$PROJECT_DIR"

# 显示菜单
show_menu() {
    echo "请选择操作："
    echo "1. 仅启动MySQL"
    echo "2. 启动MySQL + Redis"
    echo "3. 启动所有服务（MySQL + Redis + 后端）"
    echo "4. 停止所有服务"
    echo "5. 重启服务"
    echo "6. 查看服务状态"
    echo "7. 查看日志"
    echo "8. 进入MySQL命令行"
    echo "9. 备份数据库"
    echo "10. 恢复数据库"
    echo "11. 清理数据（危险操作）"
    echo "0. 退出"
    echo ""
}

# 启动MySQL
start_mysql() {
    echo -e "${YELLOW}启动MySQL...${NC}"
    docker-compose up -d mysql

    echo -e "${YELLOW}等待MySQL启动...${NC}"
    sleep 5

    # 检查MySQL是否健康
    for i in {1..30}; do
        if docker-compose ps mysql | grep -q "healthy"; then
            echo -e "${GREEN}✓ MySQL启动成功${NC}"
            echo -e "${BLUE}连接信息:${NC}"
            echo -e "  主机: localhost"
            echo -e "  端口: 3306"
            echo -e "  用户: root"
            echo -e "  密码: 123456"
            echo -e "  数据库: question_bank"
            return 0
        fi
        echo -n "."
        sleep 2
    done

    echo -e "${RED}✗ MySQL启动超时，请检查日志${NC}"
    docker-compose logs mysql
    return 1
}

# 启动MySQL和Redis
start_mysql_redis() {
    echo -e "${YELLOW}启动MySQL和Redis...${NC}"
    docker-compose up -d mysql redis

    echo -e "${YELLOW}等待服务启动...${NC}"
    sleep 5

    # 检查服务健康状态
    if docker-compose ps mysql | grep -q "healthy" && docker-compose ps redis | grep -q "healthy"; then
        echo -e "${GREEN}✓ MySQL和Redis启动成功${NC}"
    else
        echo -e "${RED}✗ 服务启动失败，请检查日志${NC}"
        docker-compose logs
        return 1
    fi
}

# 启动所有服务
start_all() {
    echo -e "${YELLOW}启动所有服务...${NC}"
    docker-compose up -d

    echo -e "${YELLOW}等待服务启动...${NC}"
    sleep 10

    docker-compose ps
    echo -e "${GREEN}✓ 所有服务已启动${NC}"
}

# 停止所有服务
stop_all() {
    echo -e "${YELLOW}停止所有服务...${NC}"
    docker-compose down
    echo -e "${GREEN}✓ 所有服务已停止${NC}"
}

# 重启服务
restart_services() {
    echo -e "${YELLOW}请选择要重启的服务：${NC}"
    echo "1. 重启MySQL"
    echo "2. 重启Redis"
    echo "3. 重启后端"
    echo "4. 重启所有服务"
    read -p "请输入选项 [1-4]: " restart_choice

    case $restart_choice in
        1)
            echo -e "${YELLOW}重启MySQL...${NC}"
            docker-compose restart mysql
            ;;
        2)
            echo -e "${YELLOW}重启Redis...${NC}"
            docker-compose restart redis
            ;;
        3)
            echo -e "${YELLOW}重启后端...${NC}"
            docker-compose restart backend
            ;;
        4)
            echo -e "${YELLOW}重启所有服务...${NC}"
            docker-compose restart
            ;;
        *)
            echo -e "${RED}无效选项${NC}"
            return
            ;;
    esac

    echo -e "${GREEN}✓ 重启完成${NC}"
}

# 查看服务状态
show_status() {
    echo -e "${BLUE}服务状态:${NC}"
    docker-compose ps
    echo ""

    echo -e "${BLUE}Docker容器:${NC}"
    docker ps -a | grep question-bank
    echo ""

    echo -e "${BLUE}数据卷:${NC}"
    docker volume ls | grep question-bank
}

# 查看日志
show_logs() {
    echo -e "${YELLOW}请选择要查看的日志：${NC}"
    echo "1. MySQL日志"
    echo "2. Redis日志"
    echo "3. 后端日志"
    echo "4. 所有日志"
    read -p "请输入选项 [1-4]: " log_choice

    case $log_choice in
        1)
            docker-compose logs -f mysql
            ;;
        2)
            docker-compose logs -f redis
            ;;
        3)
            docker-compose logs -f backend
            ;;
        4)
            docker-compose logs -f
            ;;
        *)
            echo -e "${RED}无效选项${NC}"
            ;;
    esac
}

# 进入MySQL命令行
enter_mysql() {
    echo -e "${YELLOW}进入MySQL命令行...${NC}"
    docker exec -it question-bank-mysql mysql -u root -p123456
}

# 备份数据库
backup_database() {
    BACKUP_DIR="./backups"
    mkdir -p "$BACKUP_DIR"

    BACKUP_FILE="$BACKUP_DIR/question_bank_$(date +%Y%m%d_%H%M%S).sql"

    echo -e "${YELLOW}备份数据库到: $BACKUP_FILE${NC}"
    docker exec question-bank-mysql mysqldump -u root -p123456 question_bank > "$BACKUP_FILE"

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ 备份成功${NC}"
        echo -e "备份文件: $BACKUP_FILE"
        ls -lh "$BACKUP_FILE"
    else
        echo -e "${RED}✗ 备份失败${NC}"
    fi
}

# 恢复数据库
restore_database() {
    BACKUP_DIR="./backups"

    if [ ! -d "$BACKUP_DIR" ]; then
        echo -e "${RED}备份目录不存在${NC}"
        return
    fi

    echo -e "${YELLOW}可用的备份文件:${NC}"
    ls -lh "$BACKUP_DIR"/*.sql 2>/dev/null || echo "没有找到备份文件"
    echo ""

    read -p "请输入备份文件路径: " backup_file

    if [ ! -f "$backup_file" ]; then
        echo -e "${RED}文件不存在${NC}"
        return
    fi

    echo -e "${YELLOW}恢复数据库...${NC}"
    docker exec -i question-bank-mysql mysql -u root -p123456 question_bank < "$backup_file"

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ 恢复成功${NC}"
    else
        echo -e "${RED}✗ 恢复失败${NC}"
    fi
}

# 清理数据
clean_data() {
    echo -e "${RED}警告: 这将删除所有数据！${NC}"
    read -p "确定要继续吗？(输入 YES 确认): " confirm

    if [ "$confirm" != "YES" ]; then
        echo -e "${YELLOW}操作已取消${NC}"
        return
    fi

    echo -e "${YELLOW}停止服务...${NC}"
    docker-compose down

    echo -e "${YELLOW}删除数据卷...${NC}"
    docker volume rm question-bank-backend_mysql_data question-bank-backend_redis_data 2>/dev/null || true

    echo -e "${GREEN}✓ 数据已清理${NC}"
    echo -e "${YELLOW}下次启动时将重新初始化数据库${NC}"
}

# 主循环
while true; do
    show_menu
    read -p "请输入选项 [0-11]: " choice
    echo ""

    case $choice in
        1)
            start_mysql
            ;;
        2)
            start_mysql_redis
            ;;
        3)
            start_all
            ;;
        4)
            stop_all
            ;;
        5)
            restart_services
            ;;
        6)
            show_status
            ;;
        7)
            show_logs
            ;;
        8)
            enter_mysql
            ;;
        9)
            backup_database
            ;;
        10)
            restore_database
            ;;
        11)
            clean_data
            ;;
        0)
            echo -e "${GREEN}退出脚本${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}无效选项，请重新选择${NC}"
            ;;
    esac

    echo ""
    echo -e "${YELLOW}按Enter键继续...${NC}"
    read
    clear
done
