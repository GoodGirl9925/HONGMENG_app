package com.questionbank.util;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import static org.junit.jupiter.api.Assertions.*;

class JwtUtilTest {

    private JwtUtil jwtUtil = new JwtUtil();

    @BeforeEach
    void setUp() {
        ReflectionTestUtils.setField(jwtUtil, "secret", "test-secret-key-for-testing-only-do-not-use-in-production");
        ReflectionTestUtils.setField(jwtUtil, "expiration", 3600000L);
    }

    @Test
    void testGenerateToken_Success() {
        // Arrange
        Long userId = 100L;
        String username = "testuser";

        // Act
        String token = jwtUtil.generateToken(userId, username);

        // Assert
        assertNotNull(token);
        assertFalse(token.isEmpty());
        assertTrue(token.split("\\.").length == 3); // JWT格式验证
    }

    @Test
    void testVerifyToken_ValidToken() {
        // Arrange
        Long userId = 100L;
        String username = "testuser";
        String token = jwtUtil.generateToken(userId, username);

        // Act
        boolean isValid = jwtUtil.verifyToken(token);

        // Assert
        assertTrue(isValid);
    }

    @Test
    void testVerifyToken_InvalidToken() {
        // Arrange
        String invalidToken = "invalid.token.here";

        // Act
        boolean isValid = jwtUtil.verifyToken(invalidToken);

        // Assert
        assertFalse(isValid);
    }

    @Test
    void testVerifyToken_NullToken() {
        // Act
        boolean isValid = jwtUtil.verifyToken(null);

        // Assert
        assertFalse(isValid);
    }

    @Test
    void testGetUserIdFromToken_Success() {
        // Arrange
        Long userId = 100L;
        String username = "testuser";
        String token = jwtUtil.generateToken(userId, username);

        // Act
        Long extractedUserId = jwtUtil.getUserIdFromToken(token);

        // Assert
        assertNotNull(extractedUserId);
        assertEquals(userId, extractedUserId);
    }

    @Test
    void testGetUserIdFromToken_InvalidToken() {
        // Arrange
        String invalidToken = "invalid.token.here";

        // Act
        Long userId = jwtUtil.getUserIdFromToken(invalidToken);

        // Assert
        assertNull(userId);
    }

    @Test
    void testGetUsernameFromToken_Success() {
        // Arrange
        Long userId = 100L;
        String username = "testuser";
        String token = jwtUtil.generateToken(userId, username);

        // Act
        String extractedUsername = jwtUtil.getUsernameFromToken(token);

        // Assert
        assertNotNull(extractedUsername);
        assertEquals(username, extractedUsername);
    }

    @Test
    void testTokenExpiration() throws InterruptedException {
        // 注意：这个测试需要根据实际的token过期时间调整
        // 如果token过期时间很长，这个测试可能不适用

        // Arrange
        Long userId = 100L;
        String username = "testuser";
        String token = jwtUtil.generateToken(userId, username);

        // Act - 立即验证应该成功
        boolean isValidNow = jwtUtil.verifyToken(token);

        // Assert
        assertTrue(isValidNow);

        // 如果需要测试过期，需要等待足够长的时间或使用mock
    }
}
