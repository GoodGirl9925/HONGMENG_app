package com.questionbank.repository;

import com.questionbank.entity.KnowledgeGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * 知识图谱数据访问层
 */
@Repository
public interface KnowledgeGraphRepository extends JpaRepository<KnowledgeGraph, Long> {
    
    Optional<KnowledgeGraph> findByUserIdAndKnowledgePointName(Long userId, String knowledgePointName);
    
    List<KnowledgeGraph> findByUserIdAndSubject(Long userId, String subject);
    
    List<KnowledgeGraph> findByUserIdOrderByMasteryScoreDesc(Long userId);
}
