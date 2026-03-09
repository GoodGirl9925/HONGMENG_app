// 问题相关的共享接口定义

// 定义题目选项接口
export interface QuestionOption {
  label: string;
  content: string;
}

// 定义题目数据接口
export interface QuestionData {
  id: string;
  type: string;
  content: string;
  options: Array<QuestionOption>;
  correctAnswer: string;
  analysis: string;
} 