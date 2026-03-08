package com.questionbank.repository;

import com.questionbank.entity.PsychologicalState;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

/**
 * 心理状态数据访问层
 */
@Repository
public interface PsychologicalStateRepository extends JpaRepository<PsychologicalState, Long> {
    
    Optional<PsychologicalState> findTopByUserIdOrderByCreatedAtDesc(Long userId);
}
