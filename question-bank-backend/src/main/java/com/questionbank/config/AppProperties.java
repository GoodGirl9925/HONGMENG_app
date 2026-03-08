package com.questionbank.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;

/**
 * 全局配置属性
 */
@Configuration
public class AppProperties {

    @Value("${app.upload.dir:/uploads}")
    public String uploadDir;

    @Value("${app.upload.maxSize:10485760}")
    public long maxFileSize;

    @Value("${app.file.allowed-types:jpg,jpeg,png,gif}")
    public String allowedFileTypes;

    @Value("${app.jwt.secret:QuestionBankSecretKey2024}")
    public String jwtSecret;

    @Value("${app.jwt.expiration:604800000}")
    public long jwtExpiration;

    @Value("${app.ocr.enabled:true}")
    public boolean ocrEnabled;

    @Value("${app.ai.api-key:}")
    public String aiApiKey;

    @Value("${app.ai.api-url:https://api.openai.com/v1}")
    public String aiApiUrl;

}
