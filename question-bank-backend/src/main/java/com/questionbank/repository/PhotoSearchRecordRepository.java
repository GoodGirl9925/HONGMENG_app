package com.questionbank.repository;

import com.questionbank.entity.PhotoSearchRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/**
 * 拍照搜题记录数据访问层
 */
@Repository
public interface PhotoSearchRecordRepository extends JpaRepository<PhotoSearchRecord, Long> {
    
}
