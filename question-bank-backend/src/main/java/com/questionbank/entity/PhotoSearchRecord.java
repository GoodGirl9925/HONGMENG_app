package com.questionbank.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 拍照搜题记录实体
 */
@Data
@NoArgsConstructor
@Entity
@Table(name = "t_photo_search_record")
public class PhotoSearchRecord implements Serializable {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private Long userId;
    
    @Column(nullable = false)
    private String imageUrl; // 上传的图片URL
    
    @Column(columnDefinition = "LONGTEXT")
    private String ocrText; // OCR识别的文本
    
    @Column(columnDefinition = "DOUBLE DEFAULT 0.0")
    private Double ocrConfidence; // OCR置信度
    
    @Column(nullable = false)
    private Long matchedQuestionId; // 匹配的题目ID
    
    @Column(columnDefinition = "DOUBLE DEFAULT 0.0")
    private Double similarity; // 相似度
    
    @Column(columnDefinition = "TINYINT DEFAULT 0")
    private Integer isValid; // 题目是否有效: 1-有效 0-无效
    
    @Column(columnDefinition = "LONGTEXT")
    private String validationResult; // 有效性验证结果 JSON
    
    @Column(columnDefinition = "LONGTEXT")
    private String guidingAnalysis; // 分步引导分析 JSON
    
    @Column(columnDefinition = "LONGTEXT")
    private String knowledgePointAnalysis; // 知识点关联分析 JSON
    
    @Column(name = "created_at", columnDefinition = "DATETIME DEFAULT CURRENT_TIMESTAMP")
    private LocalDateTime createdAt;
    
    @Column(name = "updated_at", columnDefinition = "DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
    private LocalDateTime updatedAt;
}
