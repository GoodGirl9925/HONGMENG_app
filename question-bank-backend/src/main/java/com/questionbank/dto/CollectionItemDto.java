package com.questionbank.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 收藏项DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class CollectionItemDto {
    private Long id;
    private Long sourceId;
    private Integer collectType;
    private String sourceTitle;
    private String sourceContent;
    
    @JsonProperty("createdAt")
    private LocalDateTime createdAt;
}
