package com.questionbank.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 学生心理状态实体
 */
@Data
@NoArgsConstructor
@Entity
@Table(name = "t_psychological_state")
public class PsychologicalState implements Serializable {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private Long userId;
    
    @Column(columnDefinition = "DOUBLE DEFAULT 0.0")
    private Double anxietyIndex; // 焦虑指数 0-100
    
    @Column(columnDefinition = "DOUBLE DEFAULT 0.0")
    private Double fatigueIndex; // 疲惫指数 0-100
    
    @Column(columnDefinition = "DOUBLE DEFAULT 0.0")
    private Double confidenceIndex; // 自信指数 0-100
    
    @Column(columnDefinition = "INT DEFAULT 0")
    private Integer cognitiveLoad; // 认知负荷 0-100
    
    @Column(columnDefinition = "VARCHAR(500)")
    private String behaviorPattern; // 行为模式 JSON
    
    @Column(columnDefinition = "VARCHAR(500)")
    private String emotionStatus; // 情绪状态标签
    
    @Column(columnDefinition = "LONGTEXT")
    private String analysisResult; // 分析结果 JSON
    
    @Column(columnDefinition = "LONGTEXT")
    private String interventionSuggestion; // 干预建议 JSON
    
    @Column(name = "created_at", columnDefinition = "DATETIME DEFAULT CURRENT_TIMESTAMP")
    private LocalDateTime createdAt;
    
    @Column(name = "updated_at", columnDefinition = "DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
    private LocalDateTime updatedAt;
}
