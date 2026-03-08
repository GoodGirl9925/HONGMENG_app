package com.questionbank.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;
import java.util.Map;

/**
 * 分步引导分析DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class GuidingAnalysisDto {
    private List<SolutionPath> solutionPaths; // 多条解题路径
    private String recommendedApproach; // 推荐方法
    private List<String> keyKnowledgePoints; // 关键知识点

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class SolutionPath {
        private Integer pathId; // 路径ID
        private String description; // 路径描述
        private List<String> steps; // 详细步骤
        private Double difficulty; // 难度
        private String explanation; // 解释
    }
}
