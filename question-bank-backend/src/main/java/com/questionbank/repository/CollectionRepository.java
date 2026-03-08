package com.questionbank.repository;

import com.questionbank.entity.Collection;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

/**
 * 收藏数据访问层
 */
@Repository
public interface CollectionRepository extends JpaRepository<Collection, Long> {
    
    @Query("SELECT COUNT(c) FROM Collection c WHERE c.memberId = :memberId")
    Long countByMemberId(Long memberId);
    
    @Query("SELECT c FROM Collection c WHERE c.memberId = :memberId " +
            "AND (:collectType = 0 OR c.collectType = :collectType) " +
            "ORDER BY c.createdAt DESC")
    Page<Collection> findByMemberIdAndType(Long memberId, Integer collectType, Pageable pageable);
    
    @Query("SELECT COUNT(c) > 0 FROM Collection c WHERE c.memberId = :memberId " +
            "AND c.sourceId = :sourceId AND c.collectType = :collectType")
    boolean existsCollection(Long memberId, Long sourceId, Integer collectType);
    
    void deleteByMemberIdAndSourceIdAndCollectType(Long memberId, Long sourceId, Integer collectType);
}
