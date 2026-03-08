package com.questionbank.controller;

import com.questionbank.dto.CollectionListResponseDto;
import com.questionbank.dto.CollectionRequestDto;
import com.questionbank.service.CollectionService;
import com.questionbank.util.ApiResponse;
import com.questionbank.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * 收藏管理控制器
 */
@RestController
@RequestMapping("/service/collect")
public class CollectionController {

    @Autowired
    private CollectionService collectionService;

    @Autowired
    private JwtUtil jwtUtil;

    /**
     * 获取收藏列表
     * POST /service/collect/list
     */
    @PostMapping("/list")
    public ApiResponse getCollectionList(
            @RequestParam(defaultValue = "1") Integer currentPage,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestBody(required = false) CollectionRequestDto request,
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

            // 获取收藏类型，如果未提供则查询全部
            Integer collectType = (request != null && request.getCollectType() != null) 
                    ? request.getCollectType() : 0;

            // 获取收藏列表
            CollectionListResponseDto response = collectionService.getCollectionList(
                    userId, 
                    collectType, 
                    currentPage, 
                    pageSize
            );

            return ApiResponse.success(response);

        } catch (Exception e) {
            return ApiResponse.error(500, "获取收藏列表失败: " + e.getMessage());
        }
    }

    /**
     * 获取收藏数量
     * GET /service/collect/count
     */
    @GetMapping("/count")
    public ApiResponse getCollectionCount(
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

            // 获取收藏数量
            Long count = collectionService.getCollectionCount(userId);

            return ApiResponse.success(count);

        } catch (Exception e) {
            return ApiResponse.error(500, "获取收藏数量失败: " + e.getMessage());
        }
    }

    /**
     * 添加收藏
     * POST /service/collect
     */
    @PostMapping("")
    public ApiResponse addCollection(
            @RequestBody CollectionRequestDto request,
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

            // 验证参数
            if (request.getSourceId() == null || request.getCollectType() == null) {
                return ApiResponse.badRequest("参数错误");
            }

            // 添加收藏
            collectionService.addCollection(userId, request);

            return ApiResponse.success("收藏成功");

        } catch (RuntimeException e) {
            return ApiResponse.badRequest(e.getMessage());
        } catch (Exception e) {
            return ApiResponse.error(500, "添加收藏失败: " + e.getMessage());
        }
    }

    /**
     * 取消收藏
     * DELETE /service/collect
     */
    @DeleteMapping("")
    public ApiResponse removeCollection(
            @RequestBody CollectionRequestDto request,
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

            // 验证参数
            if (request.getSourceId() == null || request.getCollectType() == null) {
                return ApiResponse.badRequest("参数错误");
            }

            // 取消收藏
            collectionService.removeCollection(userId, request.getSourceId(), request.getCollectType());

            return ApiResponse.success("取消收藏成功");

        } catch (Exception e) {
            return ApiResponse.error(500, "取消收藏失败: " + e.getMessage());
        }
    }
}
