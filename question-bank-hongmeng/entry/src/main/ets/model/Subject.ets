import { RequestAxios } from '../http/axios';

/**
 * 学科模型
 */
export class Subject {
  /**
   * 学科ID
   */
  id: number;
  /**
   * 学科名称
   */
  name: string;
  /**
   * 学科代码
   */
  code: string;
  /**
   * 背景颜色
   */
  bgColor: string;

  constructor(id: number, name: string, code: string, bgColor: string) {
    this.id = id;
    this.name = name;
    this.code = code;
    this.bgColor = bgColor;
  }
}

// 定义API科目接口
interface ApiSubject {
  subjectId: number;
  subjectName: string;
  subjectStatus: string;
  createBy: string;
  createTime: string;
  updateBy: string;
  updateTime: string | null;
  remark: string | null;
}

interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

/**
 * 学科服务
 */
export class SubjectService {
  private static readonly COLOR_MAP: Map<string, string> = new Map([
    ['语文', '#FF7E47'],
    ['数学', '#4169E1'],
    ['英语', '#32CD32'],
    ['物理', '#9370DB'],
    ['化学', '#FF69B4'],
    ['生物', '#20B2AA'],
    ['历史', '#FF8C00'],
    ['地理', '#7B68EE']
  ]);

  private static readonly CODE_MAP: Map<string, string> = new Map([
    ['语文', 'chinese'],
    ['数学', 'math'],
    ['英语', 'english'],
    ['物理', 'physics'],
    ['化学', 'chemistry'],
    ['生物', 'biology'],
    ['历史', 'history'],
    ['地理', 'geography']
  ]);

  /**
   * 获取所有学科
   */
  static async getSubjects(): Promise<Subject[]> {
    try {
      const response = await RequestAxios.get<ApiResponse<ApiSubject[]>>('/subject/list');
      if (response && response.code === 200) {
        const subjects: Subject[] = [];
        for (const subject of response.data) {
          const bgColor = SubjectService.getSubjectBgColor(subject.subjectName);
          const code = SubjectService.getSubjectCode(subject.subjectName);
          subjects.push(new Subject(subject.subjectId, subject.subjectName, code, bgColor));
        }
        return subjects;
      }
      return [];
    } catch (error) {
      console.error('获取学科列表失败:', error);
      return [];
    }
  }

  /**
   * 根据学科名称获取学科背景颜色
   */
  static getSubjectBgColor(subjectName: string): string {
    const color = SubjectService.COLOR_MAP.get(subjectName);
    return color ? color : '#FF7E47';
  }

  /**
   * 根据学科名称获取学科代码
   */
  private static getSubjectCode(subjectName: string): string {
    const code = SubjectService.CODE_MAP.get(subjectName);
    return code ? code : subjectName.toLowerCase();
  }
} 