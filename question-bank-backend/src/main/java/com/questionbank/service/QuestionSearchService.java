package com.questionbank.service;

import com.questionbank.dto.*;
import com.questionbank.entity.Question;
import com.questionbank.repository.QuestionRepository;
import com.questionbank.util.SimilarityUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 题目搜索服务
 */
@Service
public class QuestionSearchService {

    @Autowired
    private QuestionRepository questionRepository;

    /**
     * 搜索题目
     */
    public QuestionSearchResponseDto searchQuestions(QuestionSearchRequestDto request) {
        if (request.getLimit() == null || request.getLimit() <= 0) {
            request.setLimit(10);
        }
        if (request.getOffset() == null || request.getOffset() < 0) {
            request.setOffset(0);
        }

        int page = request.getOffset() / request.getLimit();
        Pageable pageable = PageRequest.of(page, request.getLimit());

        Page<Question> questionPage = questionRepository.searchByKeyword(
                request.getKeywords(),
                request.getSubject(),
                request.getGrade(),
                pageable
        );

        List<QuestionDto> questionDtos = questionPage.getContent().stream()
                .map(q -> {
                    QuestionDto dto = new QuestionDto();
                    dto.setId(q.getId());
                    dto.setTitle(q.getTitle());
                    dto.setContent(q.getContent());
                    dto.setAnswer(q.getAnswer());
                    dto.setDifficulty(q.getDifficulty());
                    dto.setSubject(q.getSubject());
                    dto.setGrade(q.getGrade());
                    dto.setCreatedAt(q.getCreatedAt());
                    
                    // 计算相似度
                    double similarity = SimilarityUtil.calculateSimilarity(
                            request.getKeywords(),
                            q.getTitle() + " " + q.getContent()
                    );
                    dto.setSimilarity(Math.round(similarity * 100.0) / 100.0);

                    // 解析标签
                    if (q.getTags() != null && !q.getTags().isEmpty()) {
                        String[] tagArray = q.getTags().split(",");
                        dto.setTags(java.util.Arrays.asList(tagArray));
                    }

                    return dto;
                })
                .collect(Collectors.toList());

        QuestionSearchResponseDto response = new QuestionSearchResponseDto();
        response.setTotal(questionPage.getTotalElements());
        response.setQuestions(questionDtos);

        return response;
    }

    /**
     * 根据ID获取题目
     */
    public Question getQuestionById(Long id) {
        return questionRepository.findById(id).orElse(null);
    }

    /**
     * 增加浏览次数
     */
    public void incrementViewCount(Long questionId) {
        Question question = questionRepository.findById(questionId).orElse(null);
        if (question != null) {
            question.setViewCount(question.getViewCount() + 1);
            questionRepository.save(question);
        }
    }
}
