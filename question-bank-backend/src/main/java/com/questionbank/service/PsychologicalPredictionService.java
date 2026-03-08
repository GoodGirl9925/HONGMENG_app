package com.questionbank.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.questionbank.entity.PsychologicalState;
import com.questionbank.repository.PsychologicalStateRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;

/**
 * 心理预测服务
 * 实现学生情绪监测、认知负荷评估等功能
 */
@Service
public class PsychologicalPredictionService {

    @Autowired
    private PsychologicalStateRepository psychologicalStateRepository;

    private ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 分析学生心理状态
     * 基于行为数据预测学生的情绪状态和认知负荷
     */
    public PsychologicalState analyzePsychologicalState(Long userId, Map<String, Object> behaviorData) {
        try {
            // 计算焦虑指数
            Double anxietyIndex = calculateAnxietyIndex(behaviorData);

            // 计算疲惫指数
            Double fatigueIndex = calculateFatigueIndex(behaviorData);

            // 计算自信指数
            Double confidenceIndex = calculateConfidenceIndex(behaviorData);

            // 计算认知负荷
            Integer cognitiveLoad = calculateCognitiveLoad(behaviorData);

            // 创建或更新心理状态记录
            PsychologicalState state = new PsychologicalState();
            state.setUserId(userId);
            state.setAnxietyIndex(anxietyIndex);
            state.setFatigueIndex(fatigueIndex);
            state.setConfidenceIndex(confidenceIndex);
            state.setCognitiveLoad(cognitiveLoad);
            state.setBehaviorPattern(objectMapper.writeValueAsString(behaviorData));
            state.setEmotionStatus(determineEmotionStatus(anxietyIndex, fatigueIndex, confidenceIndex));

            // 生成干预建议
            String interventionSuggestion = generateInterventionSuggestion(anxietyIndex, fatigueIndex, confidenceIndex, cognitiveLoad);
            state.setInterventionSuggestion(interventionSuggestion);

            // 生成分析结果
            String analysisResult = generateAnalysisResult(anxietyIndex, fatigueIndex, confidenceIndex, cognitiveLoad);
            state.setAnalysisResult(analysisResult);

            state.setCreatedAt(LocalDateTime.now());
            state.setUpdatedAt(LocalDateTime.now());

            return psychologicalStateRepository.save(state);

        } catch (Exception e) {
            throw new RuntimeException("心理状态分析失败: " + e.getMessage());
        }
    }

    /**
     * 获取用户最新的心理状态
     */
    public PsychologicalState getLatestPsychologicalState(Long userId) {
        return psychologicalStateRepository.findTopByUserIdOrderByCreatedAtDesc(userId).orElse(null);
    }

    /**
     * 检测是否需要心理干预
     */
    public boolean needsIntervention(Long userId) {
        PsychologicalState state = getLatestPsychologicalState(userId);
        if (state == null) {
            return false;
        }

        // 焦虑指数过高或疲惫指数过高时需要干预
        return state.getAnxietyIndex() > 70 || state.getFatigueIndex() > 75;
    }

    /**
     * 获取干预建议
     */
    public String getInterventionSuggestion(Long userId) {
        PsychologicalState state = getLatestPsychologicalState(userId);
        if (state == null) {
            return "暂无干预建议";
        }
        return state.getInterventionSuggestion();
    }

    // ==================== 辅助计算方法 ====================

    /**
     * 计算焦虑指数 (0-100)
     */
    private Double calculateAnxietyIndex(Map<String, Object> behaviorData) {
        Double anxietyIndex = 0.0;

        // 因素1：作答时间过长
        Integer answerTime = (Integer) behaviorData.get("answerTime");
        if (answerTime != null && answerTime > 600) { // 10分钟以上
            anxietyIndex += Math.min((answerTime - 600) / 60.0, 30.0); // 最多增加30分
        }

        // 因素2：错误路径数量
        Integer errorPathCount = (Integer) behaviorData.get("errorPathCount");
        if (errorPathCount != null) {
            anxietyIndex += Math.min(errorPathCount * 5, 25.0); // 最多增加25分
        }

        // 因素3：题目难度
        String difficulty = (String) behaviorData.get("difficulty");
        if ("困难".equals(difficulty)) {
            anxietyIndex += 20.0;
        } else if ("中等".equals(difficulty)) {
            anxietyIndex += 10.0;
        }

        // 因素4：错误率
        Double errorRate = (Double) behaviorData.get("errorRate");
        if (errorRate != null) {
            anxietyIndex += errorRate * 15.0; // 最多增加15分
        }

        return Math.min(anxietyIndex, 100.0);
    }

    /**
     * 计算疲惫指数 (0-100)
     */
    private Double calculateFatigueIndex(Map<String, Object> behaviorData) {
        Double fatigueIndex = 0.0;

        // 因素1：连续作答时间
        Integer continuousTime = (Integer) behaviorData.get("continuousTime");
        if (continuousTime != null && continuousTime > 1800) { // 30分钟以上
            fatigueIndex += Math.min((continuousTime - 1800) / 60.0, 40.0); // 最多增加40分
        }

        // 因素2：操作频率
        Integer operationCount = (Integer) behaviorData.get("operationCount");
        if (operationCount != null && operationCount > 100) {
            fatigueIndex += Math.min((operationCount - 100) / 20.0, 30.0); // 最多增加30分
        }

        // 因素3：屏幕注视时间
        Integer screenTime = (Integer) behaviorData.get("screenTime");
        if (screenTime != null && screenTime > 3600) { // 1小时以上
            fatigueIndex += Math.min((screenTime - 3600) / 600.0, 30.0); // 最多增加30分
        }

        return Math.min(fatigueIndex, 100.0);
    }

    /**
     * 计算自信指数 (0-100)
     */
    private Double calculateConfidenceIndex(Map<String, Object> behaviorData) {
        Double confidenceIndex = 100.0;

        // 因素1：正确率
        Double correctRate = (Double) behaviorData.get("correctRate");
        if (correctRate != null) {
            confidenceIndex = correctRate * 100.0;
        }

        // 因素2：完成速度
        Integer answerTime = (Integer) behaviorData.get("answerTime");
        if (answerTime != null && answerTime < 120) { // 2分钟内完成
            confidenceIndex += 10.0;
        } else if (answerTime != null && answerTime > 600) {
            confidenceIndex -= 20.0;
        }

        // 因素3：是否寻求帮助
        Boolean askedForHelp = (Boolean) behaviorData.get("askedForHelp");
        if (askedForHelp != null && askedForHelp) {
            confidenceIndex -= 15.0;
        }

        return Math.max(Math.min(confidenceIndex, 100.0), 0.0);
    }

    /**
     * 计算认知负荷 (0-100)
     */
    private Integer calculateCognitiveLoad(Map<String, Object> behaviorData) {
        int load = 0;

        // 题目复杂度
        String difficulty = (String) behaviorData.get("difficulty");
        if ("简单".equals(difficulty)) {
            load = 20;
        } else if ("中等".equals(difficulty)) {
            load = 50;
        } else if ("困难".equals(difficulty)) {
            load = 80;
        }

        // 知识点数量
        Integer knowledgePointCount = (Integer) behaviorData.get("knowledgePointCount");
        if (knowledgePointCount != null) {
            load += Math.min(knowledgePointCount * 5, 20);
        }

        return Math.min(load, 100);
    }

    /**
     * 判断情绪状态
     */
    private String determineEmotionStatus(Double anxietyIndex, Double fatigueIndex, Double confidenceIndex) {
        List<String> emotions = new ArrayList<>();

        if (anxietyIndex > 70) {
            emotions.add("焦虑");
        }
        if (fatigueIndex > 75) {
            emotions.add("疲惫");
        }
        if (confidenceIndex < 30) {
            emotions.add("困惑");
        }
        if (anxietyIndex < 30 && fatigueIndex < 30 && confidenceIndex > 70) {
            emotions.add("积极");
        }

        return emotions.isEmpty() ? "平稳" : String.join(",", emotions);
    }

    /**
     * 生成干预建议
     */
    private String generateInterventionSuggestion(Double anxietyIndex, Double fatigueIndex, Double confidenceIndex, Integer cognitiveLoad) {
        StringBuilder suggestion = new StringBuilder();

        if (anxietyIndex > 70) {
            suggestion.append("检测到您可能因题目出现焦虑情绪。建议：先深呼吸放松，回到简单题目恢复信心。");
        }

        if (fatigueIndex > 75) {
            suggestion.append("您的疲惫程度较高。建议：暂停5-10分钟，进行眼睛放松或伸展运动。");
        }

        if (confidenceIndex < 30 && anxietyIndex > 50) {
            suggestion.append("您的学习信心不足。建议：可以查看类似的简单题目，理解解题方法后再尝试。");
        }

        if (cognitiveLoad > 80) {
            suggestion.append("当前学习压力较大。建议：拆解问题，逐步理解各部分内容，避免一次性理解过多。");
        }

        if (suggestion.length() == 0) {
            suggestion.append("学习状态良好，继续保持。");
        }

        return suggestion.toString();
    }

    /**
     * 生成分析结果
     */
    private String generateAnalysisResult(Double anxietyIndex, Double fatigueIndex, Double confidenceIndex, Integer cognitiveLoad) {
        return String.format(
                "{\"anxietyLevel\":\"%s\",\"fatigueLevel\":\"%s\",\"confidenceLevel\":\"%s\",\"cognitiveLoadLevel\":\"%s\"}",
                getLevel(anxietyIndex),
                getLevel(fatigueIndex),
                getLevel(confidenceIndex),
                getLoadLevel(cognitiveLoad)
        );
    }

    /**
     * 获取指数水平
     */
    private String getLevel(Double index) {
        if (index < 30) return "低";
        if (index < 60) return "中";
        return "高";
    }

    /**
     * 获取认知负荷水平
     */
    private String getLoadLevel(Integer load) {
        if (load < 30) return "轻";
        if (load < 65) return "中";
        return "重";
    }
}
