package com.questionbank.service;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.questionbank.dto.GuidingAnalysisDto;
import com.questionbank.dto.KnowledgePointAnalysisDto;
import com.questionbank.dto.QuestionValidationDto;
import org.springframework.stereotype.Service;

import java.util.*;

/**
 * AI分析服务 - 拍照启思功能
 * 提供题目有效性验证、知识点分析、分步引导等功能
 */
@Service
public class PhotoAnalysisService {

    private ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 题目有效性验证
     * 通过多路信号融合判断题目是否有效
     */
    public QuestionValidationDto validateQuestion(String questionText) {
        QuestionValidationDto validation = new QuestionValidationDto();

        try {
            // 1. 基于大模型的可推理性评分
            double modelScore = calculateModelInferenceScore(questionText);

            // 2. 基于规则的校验评分
            double ruleScore = calculateRuleValidationScore(questionText);

            // 3. 与历史题目的相似度评分
            double similarityScore = calculateHistoricalSimilarity(questionText);

            // 融合权重
            double alpha = 0.5;
            double beta = 0.3;
            double gamma = 0.2;

            double validityScore = alpha * modelScore + beta * ruleScore + gamma * similarityScore;

            validation.setValidityScore(validityScore);
            validation.setIsValid(validityScore >= 0.6); // 阈值0.6

            if (validation.getIsValid()) {
                validation.setValidationMessage("题目有效，可以进行后续分析");
            } else {
                validation.setValidationMessage("题目可能存在问题");
                validation.setIssue(detectIssues(questionText));
            }

        } catch (Exception e) {
            validation.setIsValid(false);
            validation.setValidationMessage("验证过程出错");
            validation.setIssue(e.getMessage());
        }

        return validation;
    }

    /**
     * 知识点关联分析
     */
    public KnowledgePointAnalysisDto analyzeKnowledgePoints(String questionText, String subject) {
        KnowledgePointAnalysisDto analysis = new KnowledgePointAnalysisDto();

        try {
            // 识别相关的知识点
            List<KnowledgePointAnalysisDto.KnowledgePoint> knowledgePoints = extractKnowledgePoints(questionText, subject);
            analysis.setKnowledgePoints(knowledgePoints);

            // 识别先修知识点
            analysis.setPrerequisites(identifyPrerequisites(knowledgePoints));

            // 识别后续概念
            analysis.setFollowUpConcepts(identifyFollowUpConcepts(knowledgePoints));

        } catch (Exception e) {
            throw new RuntimeException("知识点分析失败: " + e.getMessage());
        }

        return analysis;
    }

    /**
     * 分步引导式解题分析
     */
    public GuidingAnalysisDto generateGuidingAnalysis(String questionText) {
        GuidingAnalysisDto analysis = new GuidingAnalysisDto();

        try {
            // 生成多条解题路径
            List<GuidingAnalysisDto.SolutionPath> paths = generateMultipleSolutionPaths(questionText);
            analysis.setSolutionPaths(paths);

            // 推荐最优方法
            if (!paths.isEmpty()) {
                analysis.setRecommendedApproach(paths.get(0).getDescription());
            }

            // 提取关键知识点
            analysis.setKeyKnowledgePoints(extractKeyKnowledgePoints(questionText));

        } catch (Exception e) {
            throw new RuntimeException("引导分析生成失败: " + e.getMessage());
        }

        return analysis;
    }

    // ==================== 辅助方法 ====================

    /**
     * 计算大模型推理评分
     */
    private double calculateModelInferenceScore(String questionText) {
        // 简化实现：检查题目是否包含必要的数学元素
        int requiredElementCount = 0;
        if (questionText.contains("已知") || questionText.contains("给定")) requiredElementCount++;
        if (questionText.contains("求") || questionText.contains("计算")) requiredElementCount++;
        if (questionText.contains("=") || questionText.matches(".*\\d+.*")) requiredElementCount++;

        return Math.min(requiredElementCount / 3.0, 1.0);
    }

    /**
     * 计算规则验证评分
     */
    private double calculateRuleValidationScore(String questionText) {
        double score = 0.0;

        // 检查括号闭合性
        if (isParenthesesBalanced(questionText)) score += 0.3;

        // 检查长度合理性
        if (questionText.length() > 20 && questionText.length() < 2000) score += 0.3;

        // 检查是否包含数值
        if (questionText.matches(".*\\d+.*")) score += 0.4;

        return score;
    }

    /**
     * 计算与历史题目的相似度
     */
    private double calculateHistoricalSimilarity(String questionText) {
        // 简化实现：返回随机相似度
        return 0.7;
    }

    /**
     * 检测题目中的问题
     */
    private String detectIssues(String questionText) {
        if (questionText.trim().isEmpty()) {
            return "题目文本为空";
        }

        if (!isParenthesesBalanced(questionText)) {
            return "题目中括号不匹配";
        }

        if (!questionText.matches(".*\\d+.*")) {
            return "题目中缺少数值";
        }

        return "题目存在不确定的问题";
    }

    /**
     * 检查括号是否匹配
     */
    private boolean isParenthesesBalanced(String text) {
        Stack<Character> stack = new Stack<>();
        Map<Character, Character> pairs = new HashMap<>();
        pairs.put(')', '(');
        pairs.put(']', '[');
        pairs.put('}', '{');

        for (char c : text.toCharArray()) {
            if (c == '(' || c == '[' || c == '{') {
                stack.push(c);
            } else if (pairs.containsKey(c)) {
                if (stack.isEmpty() || !stack.pop().equals(pairs.get(c))) {
                    return false;
                }
            }
        }

        return stack.isEmpty();
    }

    /**
     * 提取知识点
     */
    private List<KnowledgePointAnalysisDto.KnowledgePoint> extractKnowledgePoints(String questionText, String subject) {
        List<KnowledgePointAnalysisDto.KnowledgePoint> points = new ArrayList<>();

        // 根据不同学科提取知识点
        if ("数学".equals(subject)) {
            if (questionText.contains("函数")) {
                points.add(new KnowledgePointAnalysisDto.KnowledgePoint("函数", "代数", 0.95, "函数的定义和性质"));
            }
            if (questionText.contains("导数")) {
                points.add(new KnowledgePointAnalysisDto.KnowledgePoint("导数", "微积分", 0.90, "导数的应用"));
            }
            if (questionText.matches(".*[a-z]\\^\\d+.*") || questionText.contains("次方")) {
                points.add(new KnowledgePointAnalysisDto.KnowledgePoint("幂函数", "代数", 0.85, "幂函数的性质"));
            }
        }

        // 如果没有识别到具体的知识点，添加通用的
        if (points.isEmpty()) {
            points.add(new KnowledgePointAnalysisDto.KnowledgePoint("基础概念", "通用", 0.70, "该题目涉及基础概念"));
        }

        return points;
    }

    /**
     * 识别先修知识点
     */
    private List<String> identifyPrerequisites(List<KnowledgePointAnalysisDto.KnowledgePoint> knowledgePoints) {
        List<String> prerequisites = new ArrayList<>();

        for (KnowledgePointAnalysisDto.KnowledgePoint point : knowledgePoints) {
            if ("函数".equals(point.getName())) {
                prerequisites.add("集合");
                prerequisites.add("基本运算");
            } else if ("导数".equals(point.getName())) {
                prerequisites.add("函数");
                prerequisites.add("极限");
            }
        }

        return prerequisites;
    }

    /**
     * 识别后续概念
     */
    private List<String> identifyFollowUpConcepts(List<KnowledgePointAnalysisDto.KnowledgePoint> knowledgePoints) {
        List<String> followUp = new ArrayList<>();

        for (KnowledgePointAnalysisDto.KnowledgePoint point : knowledgePoints) {
            if ("函数".equals(point.getName())) {
                followUp.add("导数");
                followUp.add("积分");
            } else if ("导数".equals(point.getName())) {
                followUp.add("积分");
                followUp.add("微分方程");
            }
        }

        return followUp;
    }

    /**
     * 生成多条解题路径
     */
    private List<GuidingAnalysisDto.SolutionPath> generateMultipleSolutionPaths(String questionText) {
        List<GuidingAnalysisDto.SolutionPath> paths = new ArrayList<>();

        // 路径1：直接计算法
        GuidingAnalysisDto.SolutionPath path1 = new GuidingAnalysisDto.SolutionPath();
        path1.setPathId(1);
        path1.setDescription("直接计算法");
        path1.setSteps(Arrays.asList(
                "第1步：理解题意，明确已知条件",
                "第2步：确定所求的量",
                "第3步：选择合适的公式或方法",
                "第4步：进行计算",
                "第5步：验证答案的合理性"
        ));
        path1.setDifficulty(1.0);
        path1.setExplanation("这是最直接的解法方式，适合基础题目");
        paths.add(path1);

        // 路径2：逻辑推导法
        GuidingAnalysisDto.SolutionPath path2 = new GuidingAnalysisDto.SolutionPath();
        path2.setPathId(2);
        path2.setDescription("逻辑推导法");
        path2.setSteps(Arrays.asList(
                "第1步：分析题目的内在逻辑",
                "第2步：建立各量之间的关系",
                "第3步：利用逻辑推导简化问题",
                "第4步：求解简化后的问题",
                "第5步：回推到原问题"
        ));
        path2.setDifficulty(2.0);
        path2.setExplanation("这种方法适合较复杂的问题，需要深入理解");
        paths.add(path2);

        return paths;
    }

    /**
     * 提取关键知识点
     */
    private List<String> extractKeyKnowledgePoints(String questionText) {
        List<String> keyPoints = new ArrayList<>();

        if (questionText.contains("函数")) keyPoints.add("函数概念");
        if (questionText.contains("导数")) keyPoints.add("导数定义");
        if (questionText.contains("方程")) keyPoints.add("方程求解");
        if (questionText.contains("不等式")) keyPoints.add("不等式性质");

        if (keyPoints.isEmpty()) {
            keyPoints.add("基础数学概念");
        }

        return keyPoints;
    }
}
