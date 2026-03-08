package com.questionbank.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * 题目搜索响应DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class QuestionSearchResponseDto {
    private Long total; // 总共匹配的题目数量
    private List<QuestionDto> questions; // 匹配的题目列表
}
