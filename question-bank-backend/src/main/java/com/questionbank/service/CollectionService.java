package com.questionbank.service;

import com.questionbank.dto.CollectionItemDto;
import com.questionbank.dto.CollectionListResponseDto;
import com.questionbank.dto.CollectionRequestDto;
import com.questionbank.entity.Collection;
import com.questionbank.entity.Question;
import com.questionbank.repository.CollectionRepository;
import com.questionbank.repository.QuestionRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

/**
 * 收藏管理服务
 */
@Service
public class CollectionService {

    @Autowired
    private CollectionRepository collectionRepository;

    @Autowired
    private QuestionRepository questionRepository;

    /**
     * 获取用户收藏列表
     */
    public CollectionListResponseDto getCollectionList(Long userId, Integer collectType, Integer currentPage, Integer pageSize) {
        if (currentPage == null || currentPage < 1) {
            currentPage = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }

        Pageable pageable = PageRequest.of(currentPage - 1, pageSize);
        
        // 如果collectType为0则查询全部，否则查询指定类型
        if (collectType == null) {
            collectType = 0;
        }

        Page<Collection> collectionPage = collectionRepository.findByMemberIdAndType(userId, collectType, pageable);

        List<CollectionItemDto> items = collectionPage.getContent().stream()
                .map(c -> {
                    CollectionItemDto dto = new CollectionItemDto();
                    dto.setId(c.getId());
                    dto.setSourceId(c.getSourceId());
                    dto.setCollectType(c.getCollectType());
                    dto.setSourceTitle(c.getSourceTitle());
                    dto.setSourceContent(c.getSourceContent());
                    dto.setCreatedAt(c.getCreatedAt());
                    return dto;
                })
                .collect(Collectors.toList());

        CollectionListResponseDto response = new CollectionListResponseDto();
        response.setTotal(collectionPage.getTotalElements());
        response.setCurrentPage(currentPage);
        response.setPageSize(pageSize);
        response.setCollections(items);

        return response;
    }

    /**
     * 获取收藏数量
     */
    public Long getCollectionCount(Long userId) {
        return collectionRepository.countByMemberId(userId);
    }

    /**
     * 添加收藏
     */
    public void addCollection(Long userId, CollectionRequestDto request) {
        // 检查是否已收藏
        if (collectionRepository.existsCollection(userId, request.getSourceId(), request.getCollectType())) {
            throw new RuntimeException("该项目已收藏");
        }

        Collection collection = new Collection();
        collection.setMemberId(userId);
        collection.setSourceId(request.getSourceId());
        collection.setCollectType(request.getCollectType());
        collection.setSourceTitle(request.getSourceTitle());

        // 如果是题库题目类型，获取题目内容
        if (request.getCollectType() == 1) {
            Question question = questionRepository.findById(request.getSourceId()).orElse(null);
            if (question != null) {
                collection.setSourceTitle(question.getTitle());
                collection.setSourceContent(question.getContent());
            }
        }

        collectionRepository.save(collection);
    }

    /**
     * 取消收藏
     */
    public void removeCollection(Long userId, Long sourceId, Integer collectType) {
        collectionRepository.deleteByMemberIdAndSourceIdAndCollectType(userId, sourceId, collectType);
    }

    /**
     * 检查是否已收藏
     */
    public boolean isCollected(Long userId, Long sourceId, Integer collectType) {
        return collectionRepository.existsCollection(userId, sourceId, collectType);
    }
}
