package com.questionbank.util;

import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.util.UUID;

/**
 * 文件上传工具类
 */
public class FileUploadUtil {

    // 支持的文件类型
    private static final String[] ALLOWED_TYPES = {"jpg", "jpeg", "png", "gif"};
    private static final long MAX_FILE_SIZE = 10 * 1024 * 1024; // 10MB

    /**
     * 验证文件
     */
    public static boolean validateFile(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            return false;
        }

        // 检查文件大小
        if (file.getSize() > MAX_FILE_SIZE) {
            return false;
        }

        // 检查文件类型
        String filename = file.getOriginalFilename();
        if (filename == null) {
            return false;
        }

        String fileExtension = filename.substring(filename.lastIndexOf(".") + 1).toLowerCase();
        for (String allowedType : ALLOWED_TYPES) {
            if (fileExtension.equals(allowedType)) {
                return true;
            }
        }

        return false;
    }

    /**
     * 生成保存文件名
     */
    public static String generateFileName(String originalFilename) {
        String fileExtension = originalFilename.substring(originalFilename.lastIndexOf("."));
        return UUID.randomUUID().toString() + fileExtension;
    }

    /**
     * 保存文件
     */
    public static String saveFile(MultipartFile file, String uploadDir) throws IOException {
        if (!validateFile(file)) {
            throw new IOException("Invalid file");
        }

        String fileName = generateFileName(file.getOriginalFilename());
        File uploadDirectory = new File(uploadDir);
        if (!uploadDirectory.exists()) {
            uploadDirectory.mkdirs();
        }

        File savedFile = new File(uploadDirectory, fileName);
        file.transferTo(savedFile);

        return fileName;
    }

    /**
     * 删除文件
     */
    public static boolean deleteFile(String filePath) {
        File file = new File(filePath);
        return file.delete();
    }
}
