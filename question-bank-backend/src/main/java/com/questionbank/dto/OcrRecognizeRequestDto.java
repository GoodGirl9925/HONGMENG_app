package com.questionbank.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * OCR识别请求DTO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class OcrRecognizeRequestDto {
    private String imageUrl; // 需要识别的图片URL
}
