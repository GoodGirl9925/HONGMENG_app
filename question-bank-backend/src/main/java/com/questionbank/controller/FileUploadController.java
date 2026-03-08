package com.questionbank.controller;

import com.questionbank.dto.UploadImageResponseDto;
import com.questionbank.service.FileUploadService;
import com.questionbank.util.ApiResponse;
import com.questionbank.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;

/**
 * 文件上传控制器
 */
@RestController
@RequestMapping("/service/member")
public class FileUploadController {

    @Autowired
    private FileUploadService fileUploadService;

    @Autowired
    private JwtUtil jwtUtil;

    /**
     * 上传图片
     * POST /service/member/uploadImg
     */
    @PostMapping("/uploadImg")
    public ApiResponse uploadImage(
            @RequestParam("file") MultipartFile file,
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            // 上传文件
            String imageUrl = fileUploadService.uploadImage(file);

            UploadImageResponseDto response = new UploadImageResponseDto();
            response.setImageUrl(imageUrl);
            response.setFileSize(file.getSize());
            response.setFileName(file.getOriginalFilename());

            return ApiResponse.success(imageUrl);

        } catch (IOException e) {
            return ApiResponse.badRequest("文件格式不支持或文件过大");
        } catch (Exception e) {
            return ApiResponse.error(500, "服务器内部错误: " + e.getMessage());
        }
    }
}
