package com.questionbank.util;

import org.apache.commons.codec.digest.DigestUtils;

/**
 * 加密工具类
 */
public class EncryptUtil {

    /**
     * MD5加密
     */
    public static String md5(String str) {
        return DigestUtils.md5Hex(str);
    }

    /**
     * 生成随机盐
     */
    public static String generateSalt() {
        return org.apache.commons.lang3.RandomStringUtils.randomAlphanumeric(16);
    }

    /**
     * 加密密码（盐+密码MD5）
     */
    public static String encryptPassword(String password, String salt) {
        return DigestUtils.md5Hex(salt + password);
    }

    /**
     * 验证密码
     */
    public static boolean verifyPassword(String password, String encryptedPassword, String salt) {
        return encryptPassword(password, salt).equals(encryptedPassword);
    }
}
