#!/bin/bash

# 后端测试运行脚本
# 用于快速运行各种测试场景

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 项目根目录
PROJECT_DIR="/Users/sunjia/Desktop/question-bank-hongmeng/question-bank-backend"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  后端测试运行脚本${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# 切换到项目目录
cd "$PROJECT_DIR"

# 显示菜单
show_menu() {
    echo "请选择要执行的测试："
    echo "1. 运行所有测试"
    echo "2. 运行Controller层测试"
    echo "3. 运行Service层测试"
    echo "4. 运行Util层测试"
    echo "5. 运行集成测试"
    echo "6. 生成测试报告"
    echo "7. 生成代码覆盖率报告"
    echo "8. 运行特定测试类"
    echo "9. 清理测试缓存"
    echo "0. 退出"
    echo ""
}

# 运行所有测试
run_all_tests() {
    echo -e "${YELLOW}运行所有测试...${NC}"
    mvn clean test
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ 所有测试通过${NC}"
    else
        echo -e "${RED}✗ 测试失败${NC}"
        exit 1
    fi
}

# 运行Controller层测试
run_controller_tests() {
    echo -e "${YELLOW}运行Controller层测试...${NC}"
    mvn test -Dtest="*Controller*Test"
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Controller测试通过${NC}"
    else
        echo -e "${RED}✗ Controller测试失败${NC}"
        exit 1
    fi
}

# 运行Service层测试
run_service_tests() {
    echo -e "${YELLOW}运行Service层测试...${NC}"
    mvn test -Dtest="*Service*Test"
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Service测试通过${NC}"
    else
        echo -e "${RED}✗ Service测试失败${NC}"
        exit 1
    fi
}

# 运行Util层测试
run_util_tests() {
    echo -e "${YELLOW}运行Util层测试...${NC}"
    mvn test -Dtest="*Util*Test"
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Util测试通过${NC}"
    else
        echo -e "${RED}✗ Util测试失败${NC}"
        exit 1
    fi
}

# 运行集成测试
run_integration_tests() {
    echo -e "${YELLOW}运行集成测试...${NC}"
    mvn test -Dtest="*Integration*Test"
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ 集成测试通过${NC}"
    else
        echo -e "${RED}✗ 集成测试失败${NC}"
        exit 1
    fi
}

# 生成测试报告
generate_test_report() {
    echo -e "${YELLOW}生成测试报告...${NC}"
    mvn surefire-report:report
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ 测试报告已生成${NC}"
        echo -e "报告位置: ${PROJECT_DIR}/target/site/surefire-report.html"

        # 尝试打开报告
        if command -v open &> /dev/null; then
            open "${PROJECT_DIR}/target/site/surefire-report.html"
        fi
    else
        echo -e "${RED}✗ 生成测试报告失败${NC}"
    fi
}

# 生成代码覆盖率报告
generate_coverage_report() {
    echo -e "${YELLOW}生成代码覆盖率报告...${NC}"
    mvn clean test jacoco:report
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ 覆盖率报告已生成${NC}"
        echo -e "报告位置: ${PROJECT_DIR}/target/site/jacoco/index.html"

        # 尝试打开报告
        if command -v open &> /dev/null; then
            open "${PROJECT_DIR}/target/site/jacoco/index.html"
        fi
    else
        echo -e "${RED}✗ 生成覆盖率报告失败${NC}"
    fi
}

# 运行特定测试类
run_specific_test() {
    echo -e "${YELLOW}请输入测试类名（例如：CollectionControllerTest）：${NC}"
    read test_class

    if [ -z "$test_class" ]; then
        echo -e "${RED}测试类名不能为空${NC}"
        return
    fi

    echo -e "${YELLOW}运行测试类: $test_class${NC}"
    mvn test -Dtest="$test_class"
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ 测试通过${NC}"
    else
        echo -e "${RED}✗ 测试失败${NC}"
    fi
}

# 清理测试缓存
clean_test_cache() {
    echo -e "${YELLOW}清理测试缓存...${NC}"
    mvn clean
    rm -rf target/
    echo -e "${GREEN}✓ 测试缓存已清理${NC}"
}

# 主循环
while true; do
    show_menu
    read -p "请输入选项 [0-9]: " choice
    echo ""

    case $choice in
        1)
            run_all_tests
            ;;
        2)
            run_controller_tests
            ;;
        3)
            run_service_tests
            ;;
        4)
            run_util_tests
            ;;
        5)
            run_integration_tests
            ;;
        6)
            generate_test_report
            ;;
        7)
            generate_coverage_report
            ;;
        8)
            run_specific_test
            ;;
        9)
            clean_test_cache
            ;;
        0)
            echo -e "${GREEN}退出测试脚本${NC}"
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
