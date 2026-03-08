package com.questionbank.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 题目搜索请求DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class QuestionSearchRequestDto {
    private String keywords; // 搜索关键词
    private String subject; // 学科筛选
    private String grade; // 年级筛选
    private Integer limit; // 返回结果数量限制，默认10
    private Integer offset; // 分页偏移量，默认0
}
