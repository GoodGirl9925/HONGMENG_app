-- 创建数据库
CREATE DATABASE IF NOT EXISTS question_bank DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE question_bank;

-- 用户表
CREATE TABLE IF NOT EXISTS t_user (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    username VARCHAR(100) UNIQUE NOT NULL COMMENT '用户名',
    password VARCHAR(255) NOT NULL COMMENT '密码',
    email VARCHAR(100) UNIQUE COMMENT '邮箱',
    phone VARCHAR(20) UNIQUE COMMENT '手机号',
    avatar VARCHAR(255) COMMENT '头像URL',
    grade INT DEFAULT 0 COMMENT '年级',
    subject VARCHAR(100) COMMENT '学科',
    status TINYINT DEFAULT 1 COMMENT '状态: 1-正常 0-禁用',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_username (username),
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- 题目表
CREATE TABLE IF NOT EXISTS t_question (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '题目ID',
    title VARCHAR(500) NOT NULL COMMENT '题目标题',
    content LONGTEXT COMMENT '题目内容',
    answer LONGTEXT COMMENT '答案解析',
    difficulty VARCHAR(50) DEFAULT '中等' COMMENT '难度',
    subject VARCHAR(50) COMMENT '学科',
    grade VARCHAR(50) COMMENT '年级',
    tags VARCHAR(500) COMMENT '标签',
    knowledge_points VARCHAR(500) COMMENT '知识点',
    view_count INT DEFAULT 0 COMMENT '浏览次数',
    average_score DOUBLE DEFAULT 0.0 COMMENT '平均评分',
    status INT DEFAULT 1 COMMENT '状态: 1-启用 0-禁用',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_subject (subject),
    INDEX idx_grade (grade),
    FULLTEXT idx_content (title, content)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题目表';

-- 收藏表
CREATE TABLE IF NOT EXISTS t_collection (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '收藏ID',
    member_id BIGINT NOT NULL COMMENT '用户ID',
    source_id BIGINT NOT NULL COMMENT '资源ID',
    collect_type TINYINT DEFAULT 1 COMMENT '收藏类型: 1-题库题目 2-背诵古诗文 3-错题笔记',
    source_title VARCHAR(500) COMMENT '资源标题',
    source_content VARCHAR(1000) COMMENT '资源内容摘要',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY uk_collection (member_id, source_id, collect_type),
    INDEX idx_member_id (member_id),
    INDEX idx_collect_type (collect_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户收藏表';

-- 拍照搜题记录表
CREATE TABLE IF NOT EXISTS t_photo_search_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '记录ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    image_url VARCHAR(500) NOT NULL COMMENT '上传的图片URL',
    ocr_text LONGTEXT COMMENT 'OCR识别的文本',
    ocr_confidence DOUBLE DEFAULT 0.0 COMMENT 'OCR置信度',
    matched_question_id BIGINT COMMENT '匹配的题目ID',
    similarity DOUBLE DEFAULT 0.0 COMMENT '相似度',
    is_valid TINYINT DEFAULT 0 COMMENT '题目是否有效',
    validation_result LONGTEXT COMMENT '有效性验证结果',
    guiding_analysis LONGTEXT COMMENT '分步引导分析',
    knowledge_point_analysis LONGTEXT COMMENT '知识点关联分析',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_user_id (user_id),
    INDEX idx_matched_question_id (matched_question_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='拍照搜题记录表';

-- 心理状态表
CREATE TABLE IF NOT EXISTS t_psychological_state (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '心理状态ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    anxiety_index DOUBLE DEFAULT 0.0 COMMENT '焦虑指数',
    fatigue_index DOUBLE DEFAULT 0.0 COMMENT '疲惫指数',
    confidence_index DOUBLE DEFAULT 0.0 COMMENT '自信指数',
    cognitive_load INT DEFAULT 0 COMMENT '认知负荷',
    behavior_pattern VARCHAR(500) COMMENT '行为模式',
    emotion_status VARCHAR(500) COMMENT '情绪状态',
    analysis_result LONGTEXT COMMENT '分析结果',
    intervention_suggestion LONGTEXT COMMENT '干预建议',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_user_id (user_id),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='学生心理状态表';

-- 知识图谱表
CREATE TABLE IF NOT EXISTS t_knowledge_graph (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '知识点ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    knowledge_point_name VARCHAR(100) NOT NULL COMMENT '知识点名称',
    subject VARCHAR(100) COMMENT '学科',
    category VARCHAR(100) COMMENT '分类',
    mastery_score DOUBLE DEFAULT 0.0 COMMENT '掌握度',
    practice_count INT DEFAULT 0 COMMENT '练习次数',
    error_count INT DEFAULT 0 COMMENT '错题次数',
    correct_rate DOUBLE DEFAULT 0.0 COMMENT '正确率',
    prerequisites VARCHAR(500) COMMENT '先修知识点',
    follow_up_concepts VARCHAR(500) COMMENT '后续概念',
    is_weak TINYINT DEFAULT 0 COMMENT '是否为薄弱点',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY uk_knowledge (user_id, knowledge_point_name),
    INDEX idx_user_id (user_id),
    INDEX idx_subject (subject)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='学生知识图谱表';

-- 插入示例数据
INSERT INTO t_question (title, content, answer, difficulty, subject, grade, tags) VALUES
('二次函数的顶点坐标', '求函数 f(x) = x^2 - 2x + 1 的顶点坐标。', 
'解：将方程改写为 f(x) = (x-1)^2，可得顶点坐标为 (1, 0)。',
'简单', '数学', '初中', '二次函数,代数'),
('三角函数求值', '已知 sin(x) = 0.5，求 x 的值（在 [0, 2π] 范围内）。',
'解：sin(x) = 0.5，则 x = π/6 或 x = 5π/6。',
'中等', '数学', '高一', '三角函数,角度'),
('导数应用', '求函数 f(x) = x^3 - 3x 的极值点。',
'解：f\'(x) = 3x^2 - 3 = 0，得 x = ±1。当 x = -1 时，f(x) = 2（极大值）；当 x = 1 时，f(x) = -2（极小值）。',
'困难', '数学', '高二', '导数,函数');
