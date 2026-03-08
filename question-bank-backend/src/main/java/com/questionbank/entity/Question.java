package com.questionbank.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 题目实体
 */
@Data
@NoArgsConstructor
@Entity
@Table(name = "t_question")
public class Question implements Serializable {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String title; // 题目标题
    
    @Column(columnDefinition = "LONGTEXT")
    private String content; // 题目内容
    
    @Column(columnDefinition = "LONGTEXT")
    private String answer; // 答案解析
    
    @Column(columnDefinition = "VARCHAR(50) DEFAULT '中等'")
    private String difficulty; // 难度: 简单/中等/困难
    
    @Column(columnDefinition = "VARCHAR(50)")
    private String subject; // 学科
    
    @Column(columnDefinition = "VARCHAR(50)")
    private String grade; // 年级
    
    @Column(columnDefinition = "VARCHAR(500)")
    private String tags; // 标签 JSON格式
    
    @Column(columnDefinition = "VARCHAR(255)")
    private String knowledgePoints; // 知识点 JSON格式
    
    @Column(columnDefinition = "INT DEFAULT 0")
    private Integer viewCount; // 浏览次数
    
    @Column(columnDefinition = "DOUBLE DEFAULT 0.0")
    private Double averageScore; // 平均评分
    
    @Column(columnDefinition = "INT DEFAULT 1")
    private Integer status; // 1-启用 0-禁用
    
    @Column(name = "created_at", columnDefinition = "DATETIME DEFAULT CURRENT_TIMESTAMP")
    private LocalDateTime createdAt;
    
    @Column(name = "updated_at", columnDefinition = "DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
    private LocalDateTime updatedAt;
}
