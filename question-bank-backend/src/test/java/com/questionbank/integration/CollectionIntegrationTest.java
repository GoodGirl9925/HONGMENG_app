package com.questionbank.integration;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.questionbank.dto.CollectionRequestDto;
import com.questionbank.entity.Collection;
import com.questionbank.entity.Question;
import com.questionbank.entity.User;
import com.questionbank.repository.CollectionRepository;
import com.questionbank.repository.QuestionRepository;
import com.questionbank.repository.UserRepository;
import com.questionbank.util.JwtUtil;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * 收藏功能集成测试
 * 测试完整的收藏业务流程，包括数据库操作
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class CollectionIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private CollectionRepository collectionRepository;

    @Autowired
    private QuestionRepository questionRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private JwtUtil jwtUtil;

    private String authToken;
    private User testUser;
    private Question testQuestion;

    @BeforeEach
    void setUp() {
        // 清理数据
        collectionRepository.deleteAll();
        questionRepository.deleteAll();
        userRepository.deleteAll();

        // 创建测试用户
        testUser = new User();
        testUser.setUsername("testuser");
        testUser.setEmail("test@example.com");
        testUser.setPassword("password123");
        testUser.setCreatedAt(LocalDateTime.now());
        testUser = userRepository.save(testUser);

        // 生成JWT令牌
        authToken = jwtUtil.generateToken(testUser.getId(), testUser.getUsername());

        // 创建测试题目
        testQuestion = new Question();
        testQuestion.setTitle("测试题目");
        testQuestion.setContent("这是一道测试题");
        testQuestion.setAnswer("测试答案");
        testQuestion.setDifficulty("2");
        testQuestion.setSubject("数学");
        testQuestion.setGrade("初中");
        testQuestion.setViewCount(0);
        testQuestion.setCreatedAt(LocalDateTime.now());
        testQuestion = questionRepository.save(testQuestion);
    }

    @Test
    void testCompleteCollectionWorkflow() throws Exception {
        // 1. 添加收藏
        CollectionRequestDto addRequest = new CollectionRequestDto();
        addRequest.setSourceId(testQuestion.getId());
        addRequest.setCollectType(1);
        addRequest.setSourceTitle(testQuestion.getTitle());

        mockMvc.perform(post("/service/collect")
                        .header("x-token", authToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(addRequest)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data").value("收藏成功"));

        // 2. 验证收藏已添加
        mockMvc.perform(get("/service/collect/count")
                        .header("x-token", authToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data").value(1));

        // 3. 获取收藏列表
        mockMvc.perform(post("/service/collect/list")
                        .header("x-token", authToken)
                        .param("currentPage", "1")
                        .param("pageSize", "10")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.total").value(1))
                .andExpect(jsonPath("$.data.collections[0].sourceTitle").value("测试题目"));

        // 4. 尝试重复添加（应该失败）
        mockMvc.perform(post("/service/collect")
                        .header("x-token", authToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(addRequest)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(400));

        // 5. 取消收藏
        CollectionRequestDto removeRequest = new CollectionRequestDto();
        removeRequest.setSourceId(testQuestion.getId());
        removeRequest.setCollectType(1);

        mockMvc.perform(delete("/service/collect")
                        .header("x-token", authToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(removeRequest)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data").value("取消收藏成功"));

        // 6. 验证收藏已删除
        mockMvc.perform(get("/service/collect/count")
                        .header("x-token", authToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data").value(0));
    }

    @Test
    void testCollectionWithInvalidToken() throws Exception {
        CollectionRequestDto request = new CollectionRequestDto();
        request.setSourceId(testQuestion.getId());
        request.setCollectType(1);

        mockMvc.perform(post("/service/collect")
                        .header("x-token", "invalid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(401));
    }

    @Test
    void testCollectionPagination() throws Exception {
        // 创建多个收藏
        for (int i = 0; i < 15; i++) {
            Question q = new Question();
            q.setTitle("题目" + i);
            q.setContent("内容" + i);
            q.setAnswer("答案" + i);
            q.setDifficulty("1");
            q.setSubject("数学");
            q.setGrade("初中");
            q.setViewCount(0);
            q.setCreatedAt(LocalDateTime.now());
            q = questionRepository.save(q);

            Collection c = new Collection();
            c.setMemberId(testUser.getId());
            c.setSourceId(q.getId());
            c.setCollectType(1);
            c.setSourceTitle(q.getTitle());
            c.setSourceContent(q.getContent());
            c.setCreatedAt(LocalDateTime.now());
            collectionRepository.save(c);
        }

        // 测试第一页
        mockMvc.perform(post("/service/collect/list")
                        .header("x-token", authToken)
                        .param("currentPage", "1")
                        .param("pageSize", "10")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.total").value(15))
                .andExpect(jsonPath("$.data.collections.length()").value(10));

        // 测试第二页
        mockMvc.perform(post("/service/collect/list")
                        .header("x-token", authToken)
                        .param("currentPage", "2")
                        .param("pageSize", "10")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.collections.length()").value(5));
    }
}
