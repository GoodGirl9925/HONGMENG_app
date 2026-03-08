package com.questionbank.controller;

import com.questionbank.dto.GuidingAnalysisDto;
import com.questionbank.dto.KnowledgePointAnalysisDto;
import com.questionbank.dto.QuestionValidationDto;
import com.questionbank.service.PhotoAnalysisService;
import com.questionbank.util.ApiResponse;
import com.questionbank.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

/**
 * 拍照启思控制器
 * 提供题目分析、知识点关联、分步引导等功能
 */
@RestController
@RequestMapping("/api/photo-search")
public class PhotoSearchController {

    @Autowired
    private PhotoAnalysisService photoAnalysisService;

    @Autowired
    private JwtUtil jwtUtil;

    /**
     * 验证题目有效性
     * POST /api/photo-search/validate
     */
    @PostMapping("/validate")
    public ApiResponse validateQuestion(
            @RequestBody Map<String, String> request,
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            String questionText = request.get("questionText");
            if (questionText == null || questionText.trim().isEmpty()) {
                return ApiResponse.badRequest("题目文本不能为空");
            }

            // 验证题目有效性
            QuestionValidationDto validation = photoAnalysisService.validateQuestion(questionText);

            return ApiResponse.success(validation);

        } catch (Exception e) {
            return ApiResponse.error(500, "题目验证失败: " + e.getMessage());
        }
    }

    /**
     * 分析知识点
     * POST /api/photo-search/analyze-knowledge-points
     */
    @PostMapping("/analyze-knowledge-points")
    public ApiResponse analyzeKnowledgePoints(
            @RequestBody Map<String, String> request,
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            String questionText = request.get("questionText");
            String subject = request.getOrDefault("subject", "数学");
            
            if (questionText == null || questionText.trim().isEmpty()) {
                return ApiResponse.badRequest("题目文本不能为空");
            }

            // 分析知识点
            KnowledgePointAnalysisDto analysis = photoAnalysisService.analyzeKnowledgePoints(questionText, subject);

            return ApiResponse.success(analysis);

        } catch (Exception e) {
            return ApiResponse.error(500, "知识点分析失败: " + e.getMessage());
        }
    }

    /**
     * 生成分步引导分析
     * POST /api/photo-search/guiding-analysis
     */
    @PostMapping("/guiding-analysis")
    public ApiResponse generateGuidingAnalysis(
            @RequestBody Map<String, String> request,
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            String questionText = request.get("questionText");
            if (questionText == null || questionText.trim().isEmpty()) {
                return ApiResponse.badRequest("题目文本不能为空");
            }

            // 生成分步引导
            GuidingAnalysisDto analysis = photoAnalysisService.generateGuidingAnalysis(questionText);

            return ApiResponse.success(analysis);

        } catch (Exception e) {
            return ApiResponse.error(500, "引导分析生成失败: " + e.getMessage());
        }
    }

    /**
     * 完整的拍照搜题流程
     * POST /api/photo-search/process
     */
    @PostMapping("/process")
    public ApiResponse processPhotoSearch(
            @RequestBody Map<String, String> request,
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            String questionText = request.get("questionText");
            String subject = request.getOrDefault("subject", "数学");
            
            if (questionText == null || questionText.trim().isEmpty()) {
                return ApiResponse.badRequest("题目文本不能为空");
            }

            // 1. 验证题目有效性
            QuestionValidationDto validation = photoAnalysisService.validateQuestion(questionText);

            if (!validation.getIsValid()) {
                Map<String, Object> response = new HashMap<>();
                response.put("validation", validation);
                return ApiResponse.success(response);
            }

            // 2. 分析知识点
            KnowledgePointAnalysisDto knowledgeAnalysis = photoAnalysisService.analyzeKnowledgePoints(questionText, subject);

            // 3. 生成分步引导
            GuidingAnalysisDto guidingAnalysis = photoAnalysisService.generateGuidingAnalysis(questionText);

            // 组合返回结果
            Map<String, Object> result = new HashMap<>();
            result.put("validation", validation);
            result.put("knowledgePoints", knowledgeAnalysis);
            result.put("guidingAnalysis", guidingAnalysis);

            return ApiResponse.success(result);

        } catch (Exception e) {
            return ApiResponse.error(500, "拍照搜题处理失败: " + e.getMessage());
        }
    }
}
