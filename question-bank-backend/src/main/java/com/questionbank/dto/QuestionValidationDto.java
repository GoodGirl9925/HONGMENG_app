package com.questionbank.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 题目有效性验证DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class QuestionValidationDto {
    private Boolean isValid; // 题目是否有效
    private Double validityScore; // 有效性评分 0-1
    private String validationMessage; // 验证信息
    private String issue; // 问题描述 (如果无效)
}
