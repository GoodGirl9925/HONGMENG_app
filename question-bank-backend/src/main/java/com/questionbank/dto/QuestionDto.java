package com.questionbank.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 题目信息DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class QuestionDto {
    private Long id;
    private String title;
    private String content;
    private String answer;
    private String difficulty;
    private String subject;
    private String grade;
    private List<String> tags;
    private Double similarity;
    
    @JsonProperty("createdAt")
    private LocalDateTime createdAt;
}
