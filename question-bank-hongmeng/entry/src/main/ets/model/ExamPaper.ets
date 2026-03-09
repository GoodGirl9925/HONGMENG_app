/**
 * 考试试卷模型
 */
export class ExamPaper {
  /**
   * 试卷年份
   */
  year: string;
  
  /**
   * 地区
   */
  region: string;
  
  /**
   * 学科
   */
  subject: string;
  
  /**
   * 难度等级
   */
  difficulty: number;
  
  /**
   * 总分/时长
   */
  score: number;
  
  /**
   * 做题进度
   */
  progress: string;
  
  constructor(year: string, region: string, subject: string, difficulty: number, score: number, progress: string) {
    this.year = year;
    this.region = region;
    this.subject = subject;
    this.difficulty = difficulty;
    this.score = score;
    this.progress = progress;
  }
}

/**
 * 试卷数据
 */
const EXAM_PAPERS: ExamPaper[] = [
  new ExamPaper('2024', '全国', '语文', 4.0, 120, '8/23'),
  new ExamPaper('2023', '上海', '语文', 4.0, 120, '8/23'),
  new ExamPaper('2022', '北京', '语文', 4.0, 120, '8/23'),
  new ExamPaper('2021', '全国', '语文', 4.0, 120, '8/23'),
  new ExamPaper('2020', '全国', '语文', 4.0, 120, '8/23')
];

/**
 * 试卷服务
 */
export class ExamPaperService {
  /**
   * 获取试卷列表
   */
  static getExamPapers(): ExamPaper[] {
    return EXAM_PAPERS;
  }
} 