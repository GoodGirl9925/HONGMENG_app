package com.questionbank.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 收藏请求DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class CollectionRequestDto {
    private Long sourceId; // 资源ID
    private Integer collectType; // 收藏类型: 1-题库题目 2-背诵古诗文 3-错题笔记
    private String sourceTitle; // 资源标题 (可选)
}
