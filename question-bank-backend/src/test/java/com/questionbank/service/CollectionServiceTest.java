package com.questionbank.service;

import com.questionbank.dto.CollectionItemDto;
import com.questionbank.dto.CollectionListResponseDto;
import com.questionbank.dto.CollectionRequestDto;
import com.questionbank.entity.Collection;
import com.questionbank.entity.Question;
import com.questionbank.repository.CollectionRepository;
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
class CollectionServiceTest {

    @Mock
    private CollectionRepository collectionRepository;

    @Mock
    private QuestionRepository questionRepository;

    @InjectMocks
    private CollectionService collectionService;

    private Collection testCollection;
    private Question testQuestion;

    @BeforeEach
    void setUp() {
        testCollection = new Collection();
        testCollection.setId(1L);
        testCollection.setMemberId(100L);
        testCollection.setSourceId(200L);
        testCollection.setCollectType(1);
        testCollection.setSourceTitle("测试题目");
        testCollection.setSourceContent("这是一道测试题");
        testCollection.setCreatedAt(LocalDateTime.now());

        testQuestion = new Question();
        testQuestion.setId(200L);
        testQuestion.setTitle("测试题目");
        testQuestion.setContent("这是一道测试题");
    }

    @Test
    void testGetCollectionList_Success() {
        // Arrange
        Long userId = 100L;
        Integer collectType = 1;
        Integer currentPage = 1;
        Integer pageSize = 10;

        List<Collection> collections = Arrays.asList(testCollection);
        Page<Collection> collectionPage = new PageImpl<>(collections, PageRequest.of(0, 10), 1);

        when(collectionRepository.findByMemberIdAndType(eq(userId), eq(collectType), any(Pageable.class)))
                .thenReturn(collectionPage);

        // Act
        CollectionListResponseDto result = collectionService.getCollectionList(userId, collectType, currentPage, pageSize);

        // Assert
        assertNotNull(result);
        assertEquals(1L, result.getTotal());
        assertEquals(1, result.getCurrentPage());
        assertEquals(10, result.getPageSize());
        assertEquals(1, result.getCollections().size());
        assertEquals("测试题目", result.getCollections().get(0).getSourceTitle());

        verify(collectionRepository, times(1)).findByMemberIdAndType(eq(userId), eq(collectType), any(Pageable.class));
    }

    @Test
    void testGetCollectionList_WithDefaultPagination() {
        // Arrange
        Long userId = 100L;
        List<Collection> collections = Arrays.asList(testCollection);
        Page<Collection> collectionPage = new PageImpl<>(collections, PageRequest.of(0, 10), 1);

        when(collectionRepository.findByMemberIdAndType(eq(userId), eq(0), any(Pageable.class)))
                .thenReturn(collectionPage);

        // Act
        CollectionListResponseDto result = collectionService.getCollectionList(userId, null, null, null);

        // Assert
        assertNotNull(result);
        assertEquals(1, result.getCurrentPage());
        assertEquals(10, result.getPageSize());
    }

    @Test
    void testGetCollectionCount_Success() {
        // Arrange
        Long userId = 100L;
        when(collectionRepository.countByMemberId(userId)).thenReturn(5L);

        // Act
        Long count = collectionService.getCollectionCount(userId);

        // Assert
        assertEquals(5L, count);
        verify(collectionRepository, times(1)).countByMemberId(userId);
    }

    @Test
    void testAddCollection_Success() {
        // Arrange
        Long userId = 100L;
        CollectionRequestDto request = new CollectionRequestDto();
        request.setSourceId(200L);
        request.setCollectType(1);
        request.setSourceTitle("测试题目");

        when(collectionRepository.existsCollection(userId, request.getSourceId(), request.getCollectType()))
                .thenReturn(false);
        when(questionRepository.findById(200L)).thenReturn(Optional.of(testQuestion));
        when(collectionRepository.save(any(Collection.class))).thenReturn(testCollection);

        // Act
        collectionService.addCollection(userId, request);

        // Assert
        verify(collectionRepository, times(1)).existsCollection(userId, request.getSourceId(), request.getCollectType());
        verify(questionRepository, times(1)).findById(200L);
        verify(collectionRepository, times(1)).save(any(Collection.class));
    }

    @Test
    void testAddCollection_AlreadyExists() {
        // Arrange
        Long userId = 100L;
        CollectionRequestDto request = new CollectionRequestDto();
        request.setSourceId(200L);
        request.setCollectType(1);

        when(collectionRepository.existsCollection(userId, request.getSourceId(), request.getCollectType()))
                .thenReturn(true);

        // Act & Assert
        RuntimeException exception = assertThrows(RuntimeException.class, () -> {
            collectionService.addCollection(userId, request);
        });

        assertEquals("该项目已收藏", exception.getMessage());
        verify(collectionRepository, times(1)).existsCollection(userId, request.getSourceId(), request.getCollectType());
        verify(collectionRepository, never()).save(any(Collection.class));
    }

    @Test
    void testRemoveCollection_Success() {
        // Arrange
        Long userId = 100L;
        Long sourceId = 200L;
        Integer collectType = 1;

        doNothing().when(collectionRepository).deleteByMemberIdAndSourceIdAndCollectType(userId, sourceId, collectType);

        // Act
        collectionService.removeCollection(userId, sourceId, collectType);

        // Assert
        verify(collectionRepository, times(1)).deleteByMemberIdAndSourceIdAndCollectType(userId, sourceId, collectType);
    }

    @Test
    void testIsCollected_True() {
        // Arrange
        Long userId = 100L;
        Long sourceId = 200L;
        Integer collectType = 1;

        when(collectionRepository.existsCollection(userId, sourceId, collectType)).thenReturn(true);

        // Act
        boolean result = collectionService.isCollected(userId, sourceId, collectType);

        // Assert
        assertTrue(result);
        verify(collectionRepository, times(1)).existsCollection(userId, sourceId, collectType);
    }

    @Test
    void testIsCollected_False() {
        // Arrange
        Long userId = 100L;
        Long sourceId = 200L;
        Integer collectType = 1;

        when(collectionRepository.existsCollection(userId, sourceId, collectType)).thenReturn(false);

        // Act
        boolean result = collectionService.isCollected(userId, sourceId, collectType);

        // Assert
        assertFalse(result);
        verify(collectionRepository, times(1)).existsCollection(userId, sourceId, collectType);
    }
}
