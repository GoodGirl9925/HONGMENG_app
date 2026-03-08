#!/bin/bash

# 智能学习系统后端 - 部署启动脚本

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  智能学习系统后端 - 部署工具${NC}"
echo -e "${GREEN}========================================${NC}"
echo

# 检查Java安装
if ! command -v java &> /dev/null; then
    echo -e "${RED}✗ Java未安装，请先安装Java 8+${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Java已安装: $(java -version 2>&1 | head -n 1)${NC}"

# 检查Maven安装
if ! command -v mvn &> /dev/null; then
    echo -e "${RED}✗ Maven未安装，请先安装Maven 3.6+${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Maven已安装: $(mvn -version | head -n 1)${NC}"

# 检查MySQL
if ! command -v mysql &> /dev/null; then
    echo -e "${YELLOW}⚠ MySQL命令行工具未找到，但数据库可能已运行${NC}"
else
    echo -e "${GREEN}✓ MySQL已安装${NC}"
fi

# 菜单
echo
echo "选择部署方式:"
echo "1. 本地开发运行 (mvn spring-boot:run)"
echo "2. 打包构建 (mvn clean package)"
echo "3. Docker Compose运行"
echo "4. 构建Docker镜像"
echo "5. 数据库初始化"
echo "6. 查看日志"
echo "7. 停止服务"
echo "0. 退出"
echo

read -p "请选择 (0-7): " choice

case $choice in
    1)
        echo -e "${YELLOW}正在启动应用...${NC}"
        # 检查并创建上传目录
        mkdir -p ./uploads
        echo -e "${GREEN}✓ 创建上传目录${NC}"
        
        mvn spring-boot:run
        ;;
    2)
        echo -e "${YELLOW}正在构建项目...${NC}"
        mvn clean package -DskipTests
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ 构建成功${NC}"
            echo -e "${GREEN}JAR文件位置: target/question-bank-backend-1.0.0.jar${NC}"
            echo
            echo "启动命令:"
            echo "java -Xms512m -Xmx2g -jar target/question-bank-backend-1.0.0.jar"
        else
            echo -e "${RED}✗ 构建失败${NC}"
            exit 1
        fi
        ;;
    3)
        echo -e "${YELLOW}正在启动Docker Compose...${NC}"
        
        if ! command -v docker-compose &> /dev/null; then
            echo -e "${RED}✗ Docker Compose未安装${NC}"
            exit 1
        fi
        
        docker-compose up -d
        
        echo -e "${GREEN}✓ 服务已启动${NC}"
        echo "查看日志: docker-compose logs -f backend"
        echo "停止服务: docker-compose down"
        ;;
    4)
        echo -e "${YELLOW}正在构建Docker镜像...${NC}"
        
        if ! command -v docker &> /dev/null; then
            echo -e "${RED}✗ Docker未安装${NC}"
            exit 1
        fi
        
        # 先构建JAR
        mvn clean package -DskipTests
        
        # 构建镜像
        docker build -t question-bank-backend:1.0.0 .
        echo -e "${GREEN}✓ 镜像构建成功${NC}"
        echo "镜像名称: question-bank-backend:1.0.0"
        ;;
    5)
        echo -e "${YELLOW}正在初始化数据库...${NC}"
        
        if ! command -v mysql &> /dev/null; then
            echo -e "${RED}✗ MySQL命令行工具未找到${NC}"
            exit 1
        fi
        
        read -p "请输入MySQL用户名 (默认root): " mysql_user
        mysql_user=${mysql_user:-root}
        
        read -s -p "请输入MySQL密码: " mysql_pass
        echo
        
        mysql -u "$mysql_user" -p"$mysql_pass" < src/main/resources/init.sql
        
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ 数据库初始化成功${NC}"
        else
            echo -e "${RED}✗ 数据库初始化失败${NC}"
            exit 1
        fi
        ;;
    6)
        echo -e "${YELLOW}正在显示日志...${NC}"
        
        if [ -f "logs/application.log" ]; then
            tail -f logs/application.log
        else
            echo -e "${RED}✗ 日志文件不存在${NC}"
            echo "日志文件位置: logs/application.log"
        fi
        ;;
    7)
        echo -e "${YELLOW}正在停止服务...${NC}"
        
        pkill -f "question-bank-backend"
        
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ 服务已停止${NC}"
        else
            echo -e "${YELLOW}⚠ 未找到运行中的服务${NC}"
        fi
        ;;
    0)
        echo "再见！"
        exit 0
        ;;
    *)
        echo -e "${RED}✗ 无效选择${NC}"
        exit 1
        ;;
esac

echo
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  操作完成${NC}"
echo -e "${GREEN}========================================${NC}"
