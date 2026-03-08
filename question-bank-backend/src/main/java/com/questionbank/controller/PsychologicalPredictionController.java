package com.questionbank.controller;

import com.questionbank.entity.PsychologicalState;
import com.questionbank.service.PsychologicalPredictionService;
import com.questionbank.util.ApiResponse;
import com.questionbank.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

/**
 * 心理预测控制器
 * 提供学生情绪监测、认知负荷评估、干预建议等功能
 */
@RestController
@RequestMapping("/api/psychological")
public class PsychologicalPredictionController {

    @Autowired
    private PsychologicalPredictionService psychologicalPredictionService;

    @Autowired
    private JwtUtil jwtUtil;

    /**
     * 分析学生心理状态
     * POST /api/psychological/analyze
     */
    @PostMapping("/analyze")
    public ApiResponse analyzePsychologicalState(
            @RequestBody Map<String, Object> behaviorData,
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            // 获取用户ID
            Long userId = jwtUtil.getUserIdFromToken(token);
            if (userId == null) {
                return ApiResponse.unauthorized("无效的用户信息");
            }

            // 分析心理状态
            PsychologicalState state = psychologicalPredictionService.analyzePsychologicalState(userId, behaviorData);

            return ApiResponse.success(state);

        } catch (Exception e) {
            return ApiResponse.error(500, "心理状态分析失败: " + e.getMessage());
        }
    }

    /**
     * 获取用户最新的心理状态
     * GET /api/psychological/latest
     */
    @GetMapping("/latest")
    public ApiResponse getLatestPsychologicalState(
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            // 获取用户ID
            Long userId = jwtUtil.getUserIdFromToken(token);
            if (userId == null) {
                return ApiResponse.unauthorized("无效的用户信息");
            }

            // 获取最新心理状态
            PsychologicalState state = psychologicalPredictionService.getLatestPsychologicalState(userId);

            if (state == null) {
                return ApiResponse.success("暂无心理状态数据");
            }

            return ApiResponse.success(state);

        } catch (Exception e) {
            return ApiResponse.error(500, "获取心理状态失败: " + e.getMessage());
        }
    }

    /**
     * 检查是否需要心理干预
     * GET /api/psychological/needs-intervention
     */
    @GetMapping("/needs-intervention")
    public ApiResponse checkNeedsIntervention(
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            // 获取用户ID
            Long userId = jwtUtil.getUserIdFromToken(token);
            if (userId == null) {
                return ApiResponse.unauthorized("无效的用户信息");
            }

            // 检查是否需要干预
            boolean needsIntervention = psychologicalPredictionService.needsIntervention(userId);

            Map<String, Object> response = new HashMap<>();
            response.put("needsIntervention", needsIntervention);

            if (needsIntervention) {
                String suggestion = psychologicalPredictionService.getInterventionSuggestion(userId);
                response.put("suggestion", suggestion);
            }

            return ApiResponse.success(response);

        } catch (Exception e) {
            return ApiResponse.error(500, "检查失败: " + e.getMessage());
        }
    }

    /**
     * 获取干预建议
     * GET /api/psychological/intervention-suggestion
     */
    @GetMapping("/intervention-suggestion")
    public ApiResponse getInterventionSuggestion(
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            // 获取用户ID
            Long userId = jwtUtil.getUserIdFromToken(token);
            if (userId == null) {
                return ApiResponse.unauthorized("无效的用户信息");
            }

            // 获取干预建议
            String suggestion = psychologicalPredictionService.getInterventionSuggestion(userId);

            return ApiResponse.success(suggestion);

        } catch (Exception e) {
            return ApiResponse.error(500, "获取建议失败: " + e.getMessage());
        }
    }
}
