package com.questionbank.controller;

import com.questionbank.dto.QuestionSearchRequestDto;
import com.questionbank.dto.QuestionSearchResponseDto;
import com.questionbank.entity.Question;
import com.questionbank.service.QuestionSearchService;
import com.questionbank.util.ApiResponse;
import com.questionbank.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * 题目搜索控制器
 */
@RestController
@RequestMapping("/api/question")
public class QuestionSearchController {

    @Autowired
    private QuestionSearchService questionSearchService;

    @Autowired
    private JwtUtil jwtUtil;

    /**
     * 搜索题目
     * POST /api/question/search
     */
    @PostMapping("/search")
    public ApiResponse searchQuestions(
            @RequestBody QuestionSearchRequestDto request,
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            // 验证参数
            if (request.getKeywords() == null || request.getKeywords().trim().isEmpty()) {
                return ApiResponse.badRequest("搜索关键词不能为空");
            }

            // 执行搜索
            QuestionSearchResponseDto response = questionSearchService.searchQuestions(request);

            return ApiResponse.success(response);

        } catch (Exception e) {
            return ApiResponse.error(500, "搜索服务内部错误: " + e.getMessage());
        }
    }

    /**
     * 获取题目详情
     * GET /api/question/{id}
     */
    @GetMapping("/{id}")
    public ApiResponse getQuestion(
            @PathVariable Long id,
            @RequestHeader(value = "x-token", required = false) String token) {
        
        try {
            // 验证token
            if (token == null || !jwtUtil.verifyToken(token)) {
                return ApiResponse.unauthorized("token无效或过期");
            }

            // 获取题目
            Question question = questionSearchService.getQuestionById(id);
            if (question == null) {
                return ApiResponse.notFound("题目不存在");
            }

            // 增加浏览次数
            questionSearchService.incrementViewCount(id);

            return ApiResponse.success(question);

        } catch (Exception e) {
            return ApiResponse.error(500, "获取题目失败: " + e.getMessage());
        }
    }
}
