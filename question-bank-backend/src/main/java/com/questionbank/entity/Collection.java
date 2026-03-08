package com.questionbank.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 用户收藏实体
 */
@Data
@NoArgsConstructor
@Entity
@Table(name = "t_collection")
public class Collection implements Serializable {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private Long memberId; // 用户ID
    
    @Column(nullable = false)
    private Long sourceId; // 资源ID
    
    @Column(columnDefinition = "TINYINT DEFAULT 1 COMMENT '1-题库题目 2-背诵古诗文 3-错题笔记'")
    private Integer collectType; // 收藏类型
    
    @Column(columnDefinition = "VARCHAR(500)")
    private String sourceTitle; // 资源标题
    
    @Column(columnDefinition = "VARCHAR(1000)")
    private String sourceContent; // 资源内容摘要
    
    @Column(name = "created_at", columnDefinition = "DATETIME DEFAULT CURRENT_TIMESTAMP")
    private LocalDateTime createdAt;
    
    @Column(name = "updated_at", columnDefinition = "DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
    private LocalDateTime updatedAt;

    public Collection(Long memberId, Long sourceId, Integer collectType, String sourceTitle) {
        this.memberId = memberId;
        this.sourceId = sourceId;
        this.collectType = collectType;
        this.sourceTitle = sourceTitle;
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }
}
