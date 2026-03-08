package com.questionbank.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class SimilarityUtilTest {

    @Test
    void testCalculateSimilarity_IdenticalStrings() {
        // Arrange
        String text1 = "这是一个测试文本";
        String text2 = "这是一个测试文本";

        // Act
        double similarity = SimilarityUtil.calculateSimilarity(text1, text2);

        // Assert
        assertEquals(1.0, similarity, 0.01);
    }

    @Test
    void testCalculateSimilarity_SimilarStrings() {
        // Arrange
        String text1 = "二次方程求解";
        String text2 = "求解二次方程 x^2 + 5x + 6 = 0";

        // Act
        double similarity = SimilarityUtil.calculateSimilarity(text1, text2);

        // Assert - 编辑距离算法对长度差异大的字符串相似度较低，但应大于0
        assertTrue(similarity > 0.0 && similarity < 1.0);
    }

    @Test
    void testCalculateSimilarity_DifferentStrings() {
        // Arrange
        String text1 = "数学题目";
        String text2 = "英语作文";

        // Act
        double similarity = SimilarityUtil.calculateSimilarity(text1, text2);

        // Assert
        assertTrue(similarity >= 0.0 && similarity < 0.5);
    }

    @Test
    void testCalculateSimilarity_EmptyStrings() {
        // Arrange
        String text1 = "";
        String text2 = "测试文本";

        // Act
        double similarity = SimilarityUtil.calculateSimilarity(text1, text2);

        // Assert
        assertEquals(0.0, similarity, 0.01);
    }

    @Test
    void testCalculateSimilarity_NullStrings() {
        // Act & Assert - 实现对null返回0.0而非抛出异常
        double similarity = SimilarityUtil.calculateSimilarity(null, "测试");
        assertEquals(0.0, similarity, 0.01);
    }

    @Test
    void testCalculateSimilarity_PartialMatch() {
        // Arrange
        String text1 = "方程";
        String text2 = "求解方程 x^2 + 5x + 6 = 0";

        // Act
        double similarity = SimilarityUtil.calculateSimilarity(text1, text2);

        // Assert
        assertTrue(similarity > 0.0);
    }
}
