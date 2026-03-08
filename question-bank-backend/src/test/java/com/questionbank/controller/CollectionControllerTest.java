package com.questionbank.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.questionbank.dto.CollectionItemDto;
import com.questionbank.dto.CollectionListResponseDto;
import com.questionbank.dto.CollectionRequestDto;
import com.questionbank.service.CollectionService;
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

@WebMvcTest(CollectionController.class)
class CollectionControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockBean
    private CollectionService collectionService;

    @MockBean
    private JwtUtil jwtUtil;

    private String validToken;
    private Long userId;

    @BeforeEach
    void setUp() {
        validToken = "valid-jwt-token";
        userId = 100L;

        when(jwtUtil.verifyToken(validToken)).thenReturn(true);
        when(jwtUtil.getUserIdFromToken(validToken)).thenReturn(userId);
    }

    @Test
    void testGetCollectionList_Success() throws Exception {
        // Arrange
        CollectionItemDto item = new CollectionItemDto();
        item.setId(1L);
        item.setSourceId(200L);
        item.setCollectType(1);
        item.setSourceTitle("测试题目");
        item.setCreatedAt(LocalDateTime.now());

        CollectionListResponseDto response = new CollectionListResponseDto();
        response.setTotal(1L);
        response.setCurrentPage(1);
        response.setPageSize(10);
        response.setCollections(Arrays.asList(item));

        when(collectionService.getCollectionList(eq(userId), eq(1), eq(1), eq(10)))
                .thenReturn(response);

        CollectionRequestDto request = new CollectionRequestDto();
        request.setCollectType(1);

        // Act & Assert
        mockMvc.perform(post("/service/collect/list")
                        .header("x-token", validToken)
                        .param("currentPage", "1")
                        .param("pageSize", "10")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.total").value(1))
                .andExpect(jsonPath("$.data.collections[0].sourceTitle").value("测试题目"));

        verify(collectionService, times(1)).getCollectionList(eq(userId), eq(1), eq(1), eq(10));
    }

    @Test
    void testGetCollectionList_Unauthorized() throws Exception {
        // Arrange
        when(jwtUtil.verifyToken("invalid-token")).thenReturn(false);

        // Act & Assert
        mockMvc.perform(post("/service/collect/list")
                        .header("x-token", "invalid-token")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(401));

        verify(collectionService, never()).getCollectionList(anyLong(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void testGetCollectionCount_Success() throws Exception {
        // Arrange
        when(collectionService.getCollectionCount(userId)).thenReturn(5L);

        // Act & Assert
        mockMvc.perform(get("/service/collect/count")
                        .header("x-token", validToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data").value(5));

        verify(collectionService, times(1)).getCollectionCount(userId);
    }

    @Test
    void testAddCollection_Success() throws Exception {
        // Arrange
        CollectionRequestDto request = new CollectionRequestDto();
        request.setSourceId(200L);
        request.setCollectType(1);
        request.setSourceTitle("测试题目");

        doNothing().when(collectionService).addCollection(eq(userId), any(CollectionRequestDto.class));

        // Act & Assert
        mockMvc.perform(post("/service/collect")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data").value("收藏成功"));

        verify(collectionService, times(1)).addCollection(eq(userId), any(CollectionRequestDto.class));
    }

    @Test
    void testAddCollection_InvalidParameters() throws Exception {
        // Arrange
        CollectionRequestDto request = new CollectionRequestDto();
        // 缺少必要参数

        // Act & Assert
        mockMvc.perform(post("/service/collect")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(400));

        verify(collectionService, never()).addCollection(anyLong(), any(CollectionRequestDto.class));
    }

    @Test
    void testAddCollection_AlreadyExists() throws Exception {
        // Arrange
        CollectionRequestDto request = new CollectionRequestDto();
        request.setSourceId(200L);
        request.setCollectType(1);

        doThrow(new RuntimeException("该项目已收藏"))
                .when(collectionService).addCollection(eq(userId), any(CollectionRequestDto.class));

        // Act & Assert
        mockMvc.perform(post("/service/collect")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(400))
                .andExpect(jsonPath("$.msg").value("该项目已收藏"));
    }

    @Test
    void testRemoveCollection_Success() throws Exception {
        // Arrange
        CollectionRequestDto request = new CollectionRequestDto();
        request.setSourceId(200L);
        request.setCollectType(1);

        doNothing().when(collectionService).removeCollection(userId, 200L, 1);

        // Act & Assert
        mockMvc.perform(delete("/service/collect")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data").value("取消收藏成功"));

        verify(collectionService, times(1)).removeCollection(userId, 200L, 1);
    }

    @Test
    void testRemoveCollection_InvalidParameters() throws Exception {
        // Arrange
        CollectionRequestDto request = new CollectionRequestDto();
        // 缺少必要参数

        // Act & Assert
        mockMvc.perform(delete("/service/collect")
                        .header("x-token", validToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(400));

        verify(collectionService, never()).removeCollection(anyLong(), anyLong(), anyInt());
    }
}
