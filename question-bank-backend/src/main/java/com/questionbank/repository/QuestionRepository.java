package com.questionbank.repository;

import com.questionbank.entity.Question;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

/**
 * 题目数据访问层
 */
@Repository
public interface QuestionRepository extends JpaRepository<Question, Long> {
    
    @Query("SELECT q FROM Question q WHERE " +
            "(q.title LIKE %:keyword% OR q.content LIKE %:keyword%) " +
            "AND (:subject IS NULL OR q.subject = :subject) " +
            "AND (:grade IS NULL OR q.grade = :grade) " +
            "AND q.status = 1 " +
            "ORDER BY q.viewCount DESC")
    Page<Question> searchByKeyword(String keyword, String subject, String grade, Pageable pageable);
}
