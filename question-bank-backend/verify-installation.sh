#!/bin/bash

# 智能学习系统后端 - 安装验证脚本

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     智能学习系统后端 - 安装验证      ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo

FAILED=0
PASSED=0

# 检查函数
check_command() {
    local cmd=$1
    local name=$2
    
    if command -v "$cmd" &> /dev/null; then
        local version=$($cmd --version 2>&1 | head -n 1)
        echo -e "${GREEN}✓${NC} $name 已安装: $version"
        ((PASSED++))
    else
        echo -e "${RED}✗${NC} $name 未安装"
        ((FAILED++))
    fi
}

check_file() {
    local file=$1
    local name=$2
    
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $name 文件存在"
        ((PASSED++))
    else
        echo -e "${RED}✗${NC} $name 文件不存在: $file"
        ((FAILED++))
    fi
}

check_dir() {
    local dir=$1
    local name=$2
    
    if [ -d "$dir" ]; then
        echo -e "${GREEN}✓${NC} $name 目录存在"
        ((PASSED++))
    else
        echo -e "${RED}✗${NC} $name 目录不存在: $dir"
        ((FAILED++))
    fi
}

# 1. 检查系统环境
echo -e "${BLUE}[1] 检查系统环境${NC}"
check_command "java" "Java"
check_command "mvn" "Maven"
check_command "git" "Git"
echo

# 2. 检查项目结构
echo -e "${BLUE}[2] 检查项目结构${NC}"
check_file "pom.xml" "Maven配置文件"
check_file "src/main/resources/application.properties" "应用配置文件"
check_file "src/main/resources/init.sql" "数据库初始化脚本"
check_file "Dockerfile" "Docker配置"
check_file "docker-compose.yml" "Docker Compose配置"
echo

# 3. 检查Java源文件
echo -e "${BLUE}[3] 检查Java源文件${NC}"
check_dir "src/main/java/com/questionbank" "源代码目录"
check_dir "src/main/java/com/questionbank/controller" "控制器目录"
check_dir "src/main/java/com/questionbank/service" "服务层目录"
check_dir "src/main/java/com/questionbank/repository" "数据层目录"
check_dir "src/main/java/com/questionbank/entity" "实体类目录"
check_dir "src/main/java/com/questionbank/dto" "数据传输对象目录"
echo

# 4. 检查核心文件数量
echo -e "${BLUE}[4] 检查核心文件数量${NC}"

count_files() {
    local pattern=$1
    local name=$2
    local expected=$3
    
    local actual=$(find src -name "$pattern" -type f 2>/dev/null | wc -l)
    
    if [ "$actual" -ge "$expected" ]; then
        echo -e "${GREEN}✓${NC} $name: $actual 个文件 (期望 >= $expected)"
        ((PASSED++))
    else
        echo -e "${YELLOW}⚠${NC} $name: $actual 个文件 (期望 >= $expected)"
        ((FAILED++))
    fi
}

count_files "*Controller.java" "控制器" 6
count_files "*Service.java" "服务类" 6
count_files "*Repository.java" "仓储类" 6
count_files "*Entity.java" "实体类" 6
count_files "*Dto.java" "DTO类" 8
echo

# 5. 检查文档
echo -e "${BLUE}[5] 检查文档${NC}"
check_file "README.md" "项目说明"
check_file "ARCHITECTURE.md" "架构文档"
check_file "DEPLOYMENT.md" "部署文档"
check_file "QUICKSTART.md" "快速开始"
check_file "API_TEST.md" "API测试"
echo

# 6. 检查Maven依赖能否解析
echo -e "${BLUE}[6] 检查Maven依赖${NC}"
if mvn dependency:tree -DoutputFile=/dev/null -q 2>/dev/null; then
    echo -e "${GREEN}✓${NC} Maven依赖解析成功"
    ((PASSED++))
else
    echo -e "${YELLOW}⚠${NC} Maven依赖解析失败（需要网络连接）"
    ((FAILED++))
fi
echo

# 7. 检查代码编译
echo -e "${BLUE}[7] 检查代码编译${NC}"
if mvn clean compile -q -DskipTests 2>/dev/null; then
    echo -e "${GREEN}✓${NC} 代码编译成功"
    ((PASSED++))
else
    echo -e "${RED}✗${NC} 代码编译失败"
    ((FAILED++))
fi
echo

# 8. 数据库检查
echo -e "${BLUE}[8] 检查数据库配置${NC}"
if grep -q "spring.datasource.url" src/main/resources/application.properties; then
    echo -e "${GREEN}✓${NC} 数据库URL已配置"
    ((PASSED++))
else
    echo -e "${RED}✗${NC} 数据库URL未配置"
    ((FAILED++))
fi

if grep -q "spring.redis.host" src/main/resources/application.properties; then
    echo -e "${GREEN}✓${NC} Redis已配置"
    ((PASSED++))
else
    echo -e "${YELLOW}⚠${NC} Redis未配置"
    ((FAILED++))
fi
echo

# 9. 检查上传目录
echo -e "${BLUE}[9] 检查上传目录${NC}"
if [ ! -d "uploads" ]; then
    mkdir -p uploads
    echo -e "${GREEN}✓${NC} 上传目录已创建"
    ((PASSED++))
else
    echo -e "${GREEN}✓${NC} 上传目录已存在"
    ((PASSED++))
fi
echo

# 10. 检查日志目录
echo -e "${BLUE}[10] 检查日志目录${NC}"
if [ ! -d "logs" ]; then
    mkdir -p logs
    echo -e "${GREEN}✓${NC} 日志目录已创建"
    ((PASSED++))
else
    echo -e "${GREEN}✓${NC} 日志目录已存在"
    ((PASSED++))
fi
echo

# 总结
echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║            验证结果总结              ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo -e "${GREEN}✓ 通过检查: $PASSED 项${NC}"
echo -e "${RED}✗ 失败项: $FAILED 项${NC}"
echo

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}════════════════════════════════════════${NC}"
    echo -e "${GREEN}所有检查都已通过！系统准备就绪。${NC}"
    echo -e "${GREEN}════════════════════════════════════════${NC}"
    echo
    echo -e "下一步建议:"
    echo -e "  1. 确保MySQL和Redis服务运行中"
    echo -e "  2. 修改application.properties中的数据库凭证"
    echo -e "  3. 执行数据库初始化脚本"
    echo -e "  4. 运行: ./deploy.sh"
    echo
    exit 0
else
    echo -e "${RED}════════════════════════════════════════${NC}"
    echo -e "${RED}还有 $FAILED 项检查未通过，请修复后重试。${NC}"
    echo -e "${RED}════════════════════════════════════════${NC}"
    echo
    exit 1
fi
