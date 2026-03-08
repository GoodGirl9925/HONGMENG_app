package com.questionbank.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.questionbank.dto.QuestionSearchRequestDto;
import com.questionbank.dto.QuestionSearchResponseDto;
import com.questionbank.dto.QuestionDto;
import com.questionbank.entity.Question;
import com.questionbank.service.QuestionSearchService;
import com.questionbank.util.JwtUtil;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.time.LocalDateTime;
import java.util.Arrays;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(QuestionSearchController.class)
class QuestionSearchControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockBean
    private QuestionSearchService questionSearchService;

    @MockBean
    private JwtUtil jwtUtil;

    private String validToken;
    private Question testQuestion;

    @BeforeEach
    void setUp() {
        validToken = "valid-jwt-token";

        when(jwtUtil.verifyToken(validToken)).thenReturn(true);

        testQuestion = new Question();
        testQuestion.setId(1L);
        testQuestion.setTitle("测试题目");
        testQuestion.setContent("这是一道测试题");
        testQuestion.setAnswer("答案");
        testQuestion.setDifficulty("2");
        testQuestion.setSubject("数学");
        testQuestion.setGrade("初中");
        testQuestion.setViewCount(10);
        testQuestion.setCreatedAt(LocalDateTime.now());
    }

    @Test
    void testSearchQuestions_Success() throws Exception {
        // Arrange
        QuestionDto dto = new QuestionDto();
        dto.setId(1L);
        dto.setTitle("测试题目");
        dto.setContent("这是一道测试题");
        dto.setSimilarity(0.85);

        QuestionSearchResponseDto response = new QuestionSearchResponseDto();
        response.setTotal(1L);
        response.setQuestions(Arrays.asList(dto));

        when(questionSearchService.searchQuestions(any(QuestionSearchRequestDto.class)))
                .thenReturn(response);

        QuestionSearchRequestDto request = new QuestionSearchRequestDto();
        request.setKeywords("测试");
        request.setSubject("数学");

        // Act & Assert
        mockMvc.perform(post("/api/question/search")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.total").value(1))
                .andExpect(jsonPath("$.data.questions[0].title").value("测试题目"));

        verify(questionSearchService, times(1)).searchQuestions(any(QuestionSearchRequestDto.class));
    }

    @Test
    void testSearchQuestions_EmptyKeywords() throws Exception {
        // Arrange
        QuestionSearchRequestDto request = new QuestionSearchRequestDto();
        request.setKeywords("");

        // Act & Assert
        mockMvc.perform(post("/api/question/search")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(400));

        verify(questionSearchService, never()).searchQuestions(any(QuestionSearchRequestDto.class));
    }

    @Test
    void testSearchQuestions_Unauthorized() throws Exception {
        // Arrange
        when(jwtUtil.verifyToken("invalid-token")).thenReturn(false);

        QuestionSearchRequestDto request = new QuestionSearchRequestDto();
        request.setKeywords("测试");

        // Act & Assert
        mockMvc.perform(post("/api/question/search")
                        .header("x-token", "invalid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(401));

        verify(questionSearchService, never()).searchQuestions(any(QuestionSearchRequestDto.class));
    }

    @Test
    void testGetQuestion_Success() throws Exception {
        // Arrange
        when(questionSearchService.getQuestionById(1L)).thenReturn(testQuestion);
        doNothing().when(questionSearchService).incrementViewCount(1L);

        // Act & Assert
        mockMvc.perform(get("/api/question/1")
                        .header("x-token", validToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.title").value("测试题目"));

        verify(questionSearchService, times(1)).getQuestionById(1L);
        verify(questionSearchService, times(1)).incrementViewCount(1L);
    }

    @Test
    void testGetQuestion_NotFound() throws Exception {
        // Arrange
        when(questionSearchService.getQuestionById(999L)).thenReturn(null);

        // Act & Assert
        mockMvc.perform(get("/api/question/999")
                        .header("x-token", validToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(404));

        verify(questionSearchService, times(1)).getQuestionById(999L);
        verify(questionSearchService, never()).incrementViewCount(anyLong());
    }

    @Test
    void testGetQuestion_Unauthorized() throws Exception {
        // Arrange
        when(jwtUtil.verifyToken("invalid-token")).thenReturn(false);

        // Act & Assert
        mockMvc.perform(get("/api/question/1")
                        .header("x-token", "invalid-token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(401));

        verify(questionSearchService, never()).getQuestionById(anyLong());
    }
}
