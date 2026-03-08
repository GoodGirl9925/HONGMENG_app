package com.questionbank.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.questionbank.dto.GuidingAnalysisDto;
import com.questionbank.dto.KnowledgePointAnalysisDto;
import com.questionbank.dto.QuestionValidationDto;
import com.questionbank.service.PhotoAnalysisService;
import com.questionbank.util.JwtUtil;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(PhotoSearchController.class)
class PhotoSearchControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockBean
    private PhotoAnalysisService photoAnalysisService;

    @MockBean
    private JwtUtil jwtUtil;

    private String validToken;

    @BeforeEach
    void setUp() {
        validToken = "valid-jwt-token";
        when(jwtUtil.verifyToken(validToken)).thenReturn(true);
    }

    @Test
    void testValidateQuestion_Success() throws Exception {
        // Arrange
        QuestionValidationDto validation = new QuestionValidationDto();
        validation.setIsValid(true);
        validation.setValidityScore(0.95);
        validation.setValidationMessage("题目格式正确");

        when(photoAnalysisService.validateQuestion(anyString())).thenReturn(validation);

        Map<String, String> request = new HashMap<>();
        request.put("questionText", "求解方程 x^2 + 5x + 6 = 0");

        // Act & Assert
        mockMvc.perform(post("/api/photo-search/validate")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.isValid").value(true))
                .andExpect(jsonPath("$.data.validityScore").value(0.95));

        verify(photoAnalysisService, times(1)).validateQuestion(anyString());
    }

    @Test
    void testValidateQuestion_EmptyText() throws Exception {
        // Arrange
        Map<String, String> request = new HashMap<>();
        request.put("questionText", "");

        // Act & Assert
        mockMvc.perform(post("/api/photo-search/validate")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(400));

        verify(photoAnalysisService, never()).validateQuestion(anyString());
    }

    @Test
    void testAnalyzeKnowledgePoints_Success() throws Exception {
        // Arrange
        KnowledgePointAnalysisDto analysis = new KnowledgePointAnalysisDto();
        analysis.setPrerequisites(Arrays.asList("因式分解", "求根公式"));
        analysis.setFollowUpConcepts(Arrays.asList("中等"));

        when(photoAnalysisService.analyzeKnowledgePoints(anyString(), anyString())).thenReturn(analysis);

        Map<String, String> request = new HashMap<>();
        request.put("questionText", "求解方程 x^2 + 5x + 6 = 0");
        request.put("subject", "数学");

        // Act & Assert
        mockMvc.perform(post("/api/photo-search/analyze-knowledge-points")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.prerequisites").isArray());

        verify(photoAnalysisService, times(1)).analyzeKnowledgePoints(anyString(), anyString());
    }

    @Test
    void testGenerateGuidingAnalysis_Success() throws Exception {
        // Arrange
        GuidingAnalysisDto analysis = new GuidingAnalysisDto();
        analysis.setKeyKnowledgePoints(Arrays.asList("步骤1", "步骤2", "步骤3"));

        when(photoAnalysisService.generateGuidingAnalysis(anyString())).thenReturn(analysis);

        Map<String, String> request = new HashMap<>();
        request.put("questionText", "求解方程 x^2 + 5x + 6 = 0");

        // Act & Assert
        mockMvc.perform(post("/api/photo-search/guiding-analysis")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.keyKnowledgePoints").isArray());

        verify(photoAnalysisService, times(1)).generateGuidingAnalysis(anyString());
    }

    @Test
    void testProcessPhotoSearch_Success() throws Exception {
        // Arrange
        QuestionValidationDto validation = new QuestionValidationDto();
        validation.setIsValid(true);

        KnowledgePointAnalysisDto knowledgeAnalysis = new KnowledgePointAnalysisDto();
        knowledgeAnalysis.setPrerequisites(Arrays.asList("二次方程"));

        GuidingAnalysisDto guidingAnalysis = new GuidingAnalysisDto();
        guidingAnalysis.setKeyKnowledgePoints(Arrays.asList("步骤1", "步骤2"));

        when(photoAnalysisService.validateQuestion(anyString())).thenReturn(validation);
        when(photoAnalysisService.analyzeKnowledgePoints(anyString(), anyString())).thenReturn(knowledgeAnalysis);
        when(photoAnalysisService.generateGuidingAnalysis(anyString())).thenReturn(guidingAnalysis);

        Map<String, String> request = new HashMap<>();
        request.put("questionText", "求解方程 x^2 + 5x + 6 = 0");
        request.put("subject", "数学");

        // Act & Assert
        mockMvc.perform(post("/api/photo-search/process")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.validation").exists())
                .andExpect(jsonPath("$.data.knowledgePoints").exists())
                .andExpect(jsonPath("$.data.guidingAnalysis").exists());

        verify(photoAnalysisService, times(1)).validateQuestion(anyString());
        verify(photoAnalysisService, times(1)).analyzeKnowledgePoints(anyString(), anyString());
        verify(photoAnalysisService, times(1)).generateGuidingAnalysis(anyString());
    }

    @Test
    void testProcessPhotoSearch_InvalidQuestion() throws Exception {
        // Arrange
        QuestionValidationDto validation = new QuestionValidationDto();
        validation.setIsValid(false);
        validation.setValidationMessage("题目格式不正确");

        when(photoAnalysisService.validateQuestion(anyString())).thenReturn(validation);

        Map<String, String> request = new HashMap<>();
        request.put("questionText", "无效的题目");

        // Act & Assert
        mockMvc.perform(post("/api/photo-search/process")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.validation.isValid").value(false));

        verify(photoAnalysisService, times(1)).validateQuestion(anyString());
        verify(photoAnalysisService, never()).analyzeKnowledgePoints(anyString(), anyString());
        verify(photoAnalysisService, never()).generateGuidingAnalysis(anyString());
    }

    @Test
    void testValidateQuestion_Unauthorized() throws Exception {
        // Arrange
        when(jwtUtil.verifyToken("invalid-token")).thenReturn(false);

        Map<String, String> request = new HashMap<>();
        request.put("questionText", "测试题目");

        // Act & Assert
        mockMvc.perform(post("/api/photo-search/validate")
                        .header("x-token", "invalid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(401));

        verify(photoAnalysisService, never()).validateQuestion(anyString());
    }
}
