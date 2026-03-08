package com.questionbank.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * 收藏列表响应DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class CollectionListResponseDto {
    private Long total; // 总数量
    private Integer currentPage; // 当前页码
    private Integer pageSize; // 每页数量
    private List<CollectionItemDto> collections; // 收藏项列表
}
