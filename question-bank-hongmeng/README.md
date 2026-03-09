# 鸿蒙题库应用 - 项目说明文档

## 项目概述

本项目是一个基于鸿蒙HarmonyOS的题库应用，主要功能包括题目练习、复习背诵、考试模拟等。应用采用ArkTS语言和ArkUI框架开发，遵循鸿蒙系统的设计规范。

## 界面结构说明

### 主要页面

| 文件名 | 界面名称 | 功能描述 |
| ----- | ------- | ------- |
| `Index.ets` | 首页 | 应用的主界面，显示推荐内容和常用功能入口 |
| `tarbar.ets` | 底部导航栏 | 管理应用的底部Tab导航栏，负责页面切换 |
| `navbar.ets` | 顶部导航栏 | 通用的顶部导航栏组件 |
| `Login.ets` | 登录页面 | 用户登录和注册功能 |

### 学习模块

| 文件名 | 界面名称 | 功能描述 |
| ----- | ------- | ------- |
| `BlankPractice.ets` | 空白练习 | 用户可选择科目、题型和题目数量进行自由练习 |
| `RandomTest.ets` | 随机测试 | 随机抽取题目进行测试练习 |
| `Knowledge.ets` | 知识点页面 | 展示知识点内容和相关题目 |
| `ReviewRecite.ets` | 复习背诵 | 古诗文内容的复习和背诵功能 |
| `ReviewList.ets` | 复习列表 | 显示可复习的内容列表 |
| `ReviewDetail.ets` | 复习详情 | 显示具体复习内容的详情 |

### 考试模块

| 文件名 | 界面名称 | 功能描述 |
| ----- | ------- | ------- |
| `ExamExperience.ets` | 考试经验 | 显示考试相关经验和试卷列表 |
| `ExamPage.ets` | 考试页面 | 正式考试的界面，包含答题、计时功能 |
| `ExamSimulation.ets` | 模拟考试 | 模拟真实考试环境的练习功能 |

### 社区和个人中心

| 文件名 | 界面名称 | 功能描述 |
| ----- | ------- | ------- |
| `Community.ets` | 社区页面 | 用户交流分享的社区功能 |
| `my/Index.ets` | 个人中心 | 用户个人信息和设置入口 |
| `my/LearnSta.ets` | 学习统计 | 展示用户的学习数据和进度统计 |

## 页面跳转逻辑

- 应用启动时进入首页 `Index.ets`
- 底部导航栏 `tarbar.ets` 可切换首页、社区、个人中心等主要模块
- 从首页可进入练习模块（如 `BlankPractice.ets`）、考试模块（如 `ExamExperience.ets`）等
- 复习背诵流程：`ReviewList.ets` → `ReviewDetail.ets` → `ReviewRecite.ets`
- 考试流程：`ExamExperience.ets` → `ExamPage.ets` 或 `ExamSimulation.ets`

## 开发规范

1. **命名规范**：
   - 页面组件使用大驼峰命名法（如 `BlankPractice`）
   - 变量和方法使用小驼峰命名法
   - 常量使用全大写加下划线分隔

2. **目录结构**：
   - `pages/` 目录存放所有页面文件
   - `pages/my/` 目录存放个人中心相关页面
   - `common/` 目录存放公共组件和接口定义

3. **样式规范**：
   - 尽量使用百分比布局确保适配不同屏幕
   - 主题色为蓝色系 (#367cfc)
   - 背景色为淡灰色 (#f5f5f5)
   - 文本颜色主要使用 #333333 (主文本)、#666666 (次要文本)和 #999999 (提示文本)

## 后续开发计划

- 完善题目数据库
- 增加在线题库同步功能
- 优化用户界面，提升用户体验
- 增加错题收藏和智能推荐功能

## 贡献指南

如需对项目进行贡献，请遵循以下步骤：
1. Fork 本仓库
2. 创建您的功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交您的更改 (`git commit -m 'Add some AmazingFeature'`)
4. 将更改推送到分支 (`git push origin feature/AmazingFeature`)
5. 提交 Pull Request 