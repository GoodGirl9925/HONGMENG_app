package com.questionbank.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 图片上传响应DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class UploadImageResponseDto {
    private String imageUrl; // 上传后的图片URL
    private Long fileSize; // 文件大小
    private String fileName; // 文件名
}
