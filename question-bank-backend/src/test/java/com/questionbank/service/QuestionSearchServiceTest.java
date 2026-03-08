package com.questionbank.service;

import com.questionbank.dto.QuestionDto;
import com.questionbank.dto.QuestionSearchRequestDto;
import com.questionbank.dto.QuestionSearchResponseDto;
import com.questionbank.entity.Question;
import com.questionbank.repository.QuestionRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;

import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class QuestionSearchServiceTest {

    @Mock
    private QuestionRepository questionRepository;

    @InjectMocks
    private QuestionSearchService questionSearchService;

    private Question testQuestion;

    @BeforeEach
    void setUp() {
        testQuestion = new Question();
        testQuestion.setId(1L);
        testQuestion.setTitle("二次方程求解");
        testQuestion.setContent("求解方程 x^2 + 5x + 6 = 0");
        testQuestion.setAnswer("x = -2 或 x = -3");
        testQuestion.setDifficulty("2");
        testQuestion.setSubject("数学");
        testQuestion.setGrade("初中");
        testQuestion.setTags("代数,方程");
        testQuestion.setViewCount(10);
        testQuestion.setCreatedAt(LocalDateTime.now());
    }

    @Test
    void testSearchQuestions_Success() {
        // Arrange
        QuestionSearchRequestDto request = new QuestionSearchRequestDto();
        request.setKeywords("二次方程");
        request.setSubject("数学");
        request.setGrade("初中");
        request.setLimit(10);
        request.setOffset(0);

        List<Question> questions = Arrays.asList(testQuestion);
        Page<Question> questionPage = new PageImpl<>(questions, PageRequest.of(0, 10), 1);

        when(questionRepository.searchByKeyword(
                eq("二次方程"),
                eq("数学"),
                eq("初中"),
                any(Pageable.class)
        )).thenReturn(questionPage);

        // Act
        QuestionSearchResponseDto result = questionSearchService.searchQuestions(request);

        // Assert
        assertNotNull(result);
        assertEquals(1L, result.getTotal());
        assertEquals(1, result.getQuestions().size());

        QuestionDto dto = result.getQuestions().get(0);
        assertEquals("二次方程求解", dto.getTitle());
        assertEquals("数学", dto.getSubject());
        assertNotNull(dto.getTags());
        assertEquals(2, dto.getTags().size());
        assertTrue(dto.getSimilarity() >= 0 && dto.getSimilarity() <= 1);

        verify(questionRepository, times(1)).searchByKeyword(
                eq("二次方程"),
                eq("数学"),
                eq("初中"),
                any(Pageable.class)
        );
    }

    @Test
    void testSearchQuestions_WithDefaultPagination() {
        // Arrange
        QuestionSearchRequestDto request = new QuestionSearchRequestDto();
        request.setKeywords("方程");

        List<Question> questions = Arrays.asList(testQuestion);
        Page<Question> questionPage = new PageImpl<>(questions, PageRequest.of(0, 10), 1);

        when(questionRepository.searchByKeyword(
                eq("方程"),
                isNull(),
                isNull(),
                any(Pageable.class)
        )).thenReturn(questionPage);

        // Act
        QuestionSearchResponseDto result = questionSearchService.searchQuestions(request);

        // Assert
        assertNotNull(result);
        assertEquals(1L, result.getTotal());
    }

    @Test
    void testSearchQuestions_EmptyResult() {
        // Arrange
        QuestionSearchRequestDto request = new QuestionSearchRequestDto();
        request.setKeywords("不存在的题目");
        request.setLimit(10);
        request.setOffset(0);

        Page<Question> emptyPage = new PageImpl<>(Arrays.asList(), PageRequest.of(0, 10), 0);

        when(questionRepository.searchByKeyword(
                eq("不存在的题目"),
                isNull(),
                isNull(),
                any(Pageable.class)
        )).thenReturn(emptyPage);

        // Act
        QuestionSearchResponseDto result = questionSearchService.searchQuestions(request);

        // Assert
        assertNotNull(result);
        assertEquals(0L, result.getTotal());
        assertTrue(result.getQuestions().isEmpty());
    }

    @Test
    void testGetQuestionById_Success() {
        // Arrange
        when(questionRepository.findById(1L)).thenReturn(Optional.of(testQuestion));

        // Act
        Question result = questionSearchService.getQuestionById(1L);

        // Assert
        assertNotNull(result);
        assertEquals(1L, result.getId());
        assertEquals("二次方程求解", result.getTitle());
        verify(questionRepository, times(1)).findById(1L);
    }

    @Test
    void testGetQuestionById_NotFound() {
        // Arrange
        when(questionRepository.findById(999L)).thenReturn(Optional.empty());

        // Act
        Question result = questionSearchService.getQuestionById(999L);

        // Assert
        assertNull(result);
        verify(questionRepository, times(1)).findById(999L);
    }

    @Test
    void testIncrementViewCount_Success() {
        // Arrange
        when(questionRepository.findById(1L)).thenReturn(Optional.of(testQuestion));
        when(questionRepository.save(any(Question.class))).thenReturn(testQuestion);

        int initialViewCount = testQuestion.getViewCount();

        // Act
        questionSearchService.incrementViewCount(1L);

        // Assert
        verify(questionRepository, times(1)).findById(1L);
        verify(questionRepository, times(1)).save(any(Question.class));
        assertEquals(initialViewCount + 1, testQuestion.getViewCount());
    }

    @Test
    void testIncrementViewCount_QuestionNotFound() {
        // Arrange
        when(questionRepository.findById(999L)).thenReturn(Optional.empty());

        // Act
        questionSearchService.incrementViewCount(999L);

        // Assert
        verify(questionRepository, times(1)).findById(999L);
        verify(questionRepository, never()).save(any(Question.class));
    }
}
