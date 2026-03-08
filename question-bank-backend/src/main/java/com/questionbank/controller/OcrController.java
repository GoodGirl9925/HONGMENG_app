package com.questionbank.controller;

import com.questionbank.dto.OcrRecognizeRequestDto;
import com.questionbank.dto.OcrRecognizeResponseDto;
import com.questionbank.service.OcrService;
import com.questionbank.util.ApiResponse;
import com.questionbank.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * OCR识别控制器
 */
@RestController
@RequestMapping("/api/ocr")
public class OcrController {

    @Autowired
    private OcrService ocrService;

    @Autowired
    private JwtUtil jwtUtil;

    /**
     * 识别图片文字
     * POST /api/ocr/recognize
     */
    @PostMapping("/recognize")
    public ApiResponse recognizeImage(
            @RequestBody OcrRecognizeRequestDto request,
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            // 验证参数
            if (request.getImageUrl() == null || request.getImageUrl().isEmpty()) {
                return ApiResponse.badRequest("图片URL无效");
            }

            // 识别图片
            OcrRecognizeResponseDto response = ocrService.recognizeImage(request.getImageUrl());

            return ApiResponse.success(response);

        } catch (Exception e) {
            return ApiResponse.error(500, "OCR服务处理失败: " + e.getMessage());
        }
    }
}
