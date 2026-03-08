package com.questionbank.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 学生知识图谱实体
 */
@Data
@NoArgsConstructor
@Entity
@Table(name = "t_knowledge_graph")
public class KnowledgeGraph implements Serializable {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private Long userId;
    
    @Column(nullable = false)
    private String knowledgePointName; // 知识点名称
    
    @Column(columnDefinition = "VARCHAR(100)")
    private String subject; // 学科
    
    @Column(columnDefinition = "VARCHAR(100)")
    private String category; // 分类
    
    @Column(columnDefinition = "DOUBLE DEFAULT 0.0")
    private Double masteryScore; // 掌握度 0-100
    
    @Column(columnDefinition = "INT DEFAULT 0")
    private Integer practiceCount; // 练习次数
    
    @Column(columnDefinition = "INT DEFAULT 0")
    private Integer errorCount; // 错题次数
    
    @Column(columnDefinition = "DOUBLE DEFAULT 0.0")
    private Double correctRate; // 正确率
    
    @Column(columnDefinition = "VARCHAR(500)")
    private String prerequisites; // 先修知识点 JSON
    
    @Column(columnDefinition = "VARCHAR(500)")
    private String followUpConcepts; // 后续概念 JSON
    
    @Column(columnDefinition = "TINYINT DEFAULT 0")
    private Integer isWeak; // 是否为薄弱点 1-是 0-否
    
    @Column(name = "created_at", columnDefinition = "DATETIME DEFAULT CURRENT_TIMESTAMP")
    private LocalDateTime createdAt;
    
    @Column(name = "updated_at", columnDefinition = "DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
    private LocalDateTime updatedAt;
}
