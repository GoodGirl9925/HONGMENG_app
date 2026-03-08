package com.questionbank.util;

import java.util.HashMap;
import java.util.Map;

/**
 * API响应工具类
 */
public class ApiResponse {

    private static final int SUCCESS_CODE = 200;
    private static final int ERROR_CODE = 500;
    private static final int BAD_REQUEST = 400;
    private static final int UNAUTHORIZED = 401;
    private static final int FORBIDDEN = 403;
    private static final int NOT_FOUND = 404;
    private static final int TOO_MANY_REQUESTS = 429;

    private int code;
    private String msg;
    private Object data;

    public ApiResponse() {
    }

    public ApiResponse(int code, String msg, Object data) {
        this.code = code;
        this.msg = msg;
        this.data = data;
    }

    public static ApiResponse success() {
        return new ApiResponse(SUCCESS_CODE, "success", null);
    }

    public static ApiResponse success(Object data) {
        return new ApiResponse(SUCCESS_CODE, "success", data);
    }

    public static ApiResponse success(String msg, Object data) {
        return new ApiResponse(SUCCESS_CODE, msg, data);
    }

    public static ApiResponse error(String msg) {
        return new ApiResponse(ERROR_CODE, msg, null);
    }

    public static ApiResponse error(int code, String msg) {
        return new ApiResponse(code, msg, null);
    }

    public static ApiResponse badRequest(String msg) {
        return new ApiResponse(BAD_REQUEST, msg, null);
    }

    public static ApiResponse unauthorized(String msg) {
        return new ApiResponse(UNAUTHORIZED, msg, null);
    }

    public static ApiResponse forbidden(String msg) {
        return new ApiResponse(FORBIDDEN, msg, null);
    }

    public static ApiResponse notFound(String msg) {
        return new ApiResponse(NOT_FOUND, msg, null);
    }

    public static ApiResponse tooManyRequests(String msg) {
        return new ApiResponse(TOO_MANY_REQUESTS, msg, null);
    }

    // Getters and Setters
    public int getCode() {
        return code;
    }

    public void setCode(int code) {
        this.code = code;
    }

    public String getMsg() {
        return msg;
    }

    public void setMsg(String msg) {
        this.msg = msg;
    }

    public Object getData() {
        return data;
    }

    public void setData(Object data) {
        this.data = data;
    }

    public Map<String, Object> toMap() {
        Map<String, Object> result = new HashMap<>();
        result.put("code", this.code);
        result.put("msg", this.msg);
        result.put("data", this.data);
        return result;
    }

}
