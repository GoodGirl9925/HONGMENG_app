package com.questionbank.util;

import java.util.HashMap;
import java.util.Map;

/**
 * 文本相似度计算工具
 */
public class SimilarityUtil {

    /**
     * 计算两个字符串的相似度（使用编辑距离算法）
     */
    public static double calculateSimilarity(String str1, String str2) {
        if (str1 == null || str2 == null) {
            return 0.0;
        }

        int maxLength = Math.max(str1.length(), str2.length());
        if (maxLength == 0) {
            return 1.0;
        }

        int editDistance = calculateEditDistance(str1, str2);
        return 1.0 - (double) editDistance / maxLength;
    }

    /**
     * 计算编辑距离（Levenshtein距离）
     */
    private static int calculateEditDistance(String str1, String str2) {
        int[][] dp = new int[str1.length() + 1][str2.length() + 1];

        for (int i = 0; i <= str1.length(); i++) {
            dp[i][0] = i;
        }

        for (int j = 0; j <= str2.length(); j++) {
            dp[0][j] = j;
        }

        for (int i = 1; i <= str1.length(); i++) {
            for (int j = 1; j <= str2.length(); j++) {
                if (str1.charAt(i - 1) == str2.charAt(j - 1)) {
                    dp[i][j] = dp[i - 1][j - 1];
                } else {
                    dp[i][j] = 1 + Math.min(
                            Math.min(dp[i - 1][j], dp[i][j - 1]),
                            dp[i - 1][j - 1]
                    );
                }
            }
        }

        return dp[str1.length()][str2.length()];
    }

    /**
     * 基于关键词匹配计算相似度
     */
    public static double calculateKeywordSimilarity(String text1, String text2) {
        String[] keywords1 = text1.toLowerCase().split("[\\s\\p{P}]+");
        String[] keywords2 = text2.toLowerCase().split("[\\s\\p{P}]+");

        int matches = 0;
        for (String keyword : keywords1) {
            for (String keyword2 : keywords2) {
                if (keyword.equals(keyword2)) {
                    matches++;
                    break;
                }
            }
        }

        int maxKeywords = Math.max(keywords1.length, keywords2.length);
        return maxKeywords > 0 ? (double) matches / maxKeywords : 0.0;
    }
}
