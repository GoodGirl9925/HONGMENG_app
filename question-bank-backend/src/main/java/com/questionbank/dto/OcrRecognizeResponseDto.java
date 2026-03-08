package com.questionbank.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * OCR识别响应DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class OcrRecognizeResponseDto {
    private String text; // 识别出的文本内容
    private Double confidence; // 识别置信度 0-1
    private String processedImageUrl; // 处理后的图片URL
}
