package com.questionbank.service;

import com.questionbank.util.FileUploadUtil;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * 文件上传服务
 */
@Service
public class FileUploadService {

    @Value("${app.upload.dir:/uploads}")
    private String uploadDir;

    @Value("${app.upload.url:http://localhost:8080}")
    private String baseUrl;

    /**
     * 上传图片文件
     */
    public String uploadImage(MultipartFile file) throws IOException {
        if (!FileUploadUtil.validateFile(file)) {
            throw new IOException("无效的文件：文件类型不支持或文件过大");
        }

        String fileName = FileUploadUtil.saveFile(file, uploadDir);
        
        // 返回访问URL
        return baseUrl + "/uploads/" + fileName;
    }

    /**
     * 获取上传目录路径
     */
    public String getUploadDir() {
        return uploadDir;
    }

    /**
     * 创建上传目录
     */
    public void ensureUploadDirExists() {
        File dir = new File(uploadDir);
        if (!dir.exists()) {
            dir.mkdirs();
        }
    }
}
