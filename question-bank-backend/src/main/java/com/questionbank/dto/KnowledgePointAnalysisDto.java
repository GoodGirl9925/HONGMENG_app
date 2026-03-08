package com.questionbank.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * 知识点关联分析DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class KnowledgePointAnalysisDto {
    private List<KnowledgePoint> knowledgePoints; // 相关知识点列表
    private List<String> prerequisites; // 先修知识点
    private List<String> followUpConcepts; // 后续概念

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class KnowledgePoint {
        private String name; // 知识点名称
        private String category; // 分类
        private Double relevance; // 相关度 0-1
        private String description; // 描述
    }
}
