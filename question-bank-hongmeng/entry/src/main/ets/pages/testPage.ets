// 真题练习答题界面（使用模拟数据）
import { QuestionData, QuestionOption } from '../common/QuestionInterfaces';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { JSON } from '@kit.ArkTS';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import { BusinessError } from '@ohos.base';
import { MathUtils, BigNumber } from '../utils/MathUtils';

// 定义数学计算结果类型接口
interface MathResult {
  toString(): string;
  valueOf(): number | string;
}

// 定义上传图片的返回类型
interface UploadImageResponse {
  code: number;
  msg: string;
  data: string;
}

// 定义解析后的题目接口
interface ParsedQuestion {
  question: string;
  options: string[];
}

// 定义选项对象接口
interface OptionsObject {
  A?: string;
  B?: string;
  C?: string;
  D?: string;
}

// 定义接收参数的接口（真题练习专用）
interface RealExamParams {
  subjectId: number;
  topicId: number;
  subjectName: string;
  questionType: number;
  questionTypeName: string;
  questionNum: number;
  questionMethod: number;
}

// 定义题目详情接口
interface QuestionDetail {
  questionId: number;
  content: string;
  answer: string;
  analysis: string;
  difficulty: number;
  isImportant: number;
  source: string;
  optionSort: number;
}

// 定义模拟数据的题目记录详情接口
interface QuestionRecordDetail {
  questionId: number;
  topicId: number;
  content: string;
  options: string; // JSON字符串格式的选项
  answer: string;
  questionType: string;
  analysis: string;
  difficulty: number;
  source: string;
  hasFav: boolean; // 用户是否收藏该题目
}

// 定义模拟答题详情接口（用于模拟操作）
interface MockQuestionDetail {
  questionId: number;
  userAnswer: string;
  userAnswerPath: string[];
}

// 定义新的接口返回数据的 data 字段类型
interface QuestionRecordData {
  recordId: number; // 记录ID
  subjectId: number;
  topicId: number;
  questionType: number;
  questionNum: number;
  questionMethod: number;
  quesitonRecordDetailVoList: QuestionRecordDetail[];
}

// 定义完整的接口返回类型
interface QuestionRecordResponse {
  code: number;
  msg: string;
  data: QuestionRecordData;
}

// 定义转换后的题目数据格式
interface TransformedQuestionData {
  id: string;
  type: string;
  content: string;
  options: QuestionOption[];
  correctAnswer: string;
  analysis: string;
}

// 定义题目类型
enum QuestionType {
  SINGLE_CHOICE = 1,
  MULTIPLE_CHOICE = 2,
  TRUE_FALSE = 3,
  FILL_BLANK = 4
}

// 定义请求参数接口（真题练习专用）
interface RealExamRecordParams {
  subjectId: number;
  questionType: number;
  topicId: number;
  questionNum: number;
  questionMethod: number; // 真题练习固定为某种模式
}

// 定义请求配置接口
interface RequestConfig {
  url: string;
  method: string;
  data: RealExamRecordParams;
}

// 定义GET请求配置接口
interface GetRequestConfig {
  params: RealExamRecordParams;
}

// 定义请求响应接口
interface AxiosResponse<T> {
  data: T;
  status: number;
  statusText: string;
  headers: Record<string, string>;
  config: RequestConfig;
}

// 定义题型配置接口
interface QuestionTypeConfig {
  type: number;           // 题型ID
  useWeb: boolean;        // 是否使用Web组件
  showInput: boolean;     // 是否显示输入框
  inputType: string;      // 输入框类型
}

// 定义收藏请求参数接口
interface CollectParams {
  collectType: number;
  sourceId: number;
}

// 定义收藏响应接口
interface CollectResponse {
  code: number;
  msg: string;
  data: number;
}

// 定义答题记录提交参数接口
interface SubmitRecordParams {
  recordId: number;
  answerTime: number;
  memberId: number;
  quesitonRecordDetailVoList: QuestionRecordDetailSubmit[];
}

// 定义答题详情提交参数接口
interface QuestionRecordDetailSubmit {
  questionId: number;
  userAnswer: string;
}

// 定义答题记录响应接口
interface SubmitRecordResponse {
  code: number;
  msg: string;
  data: object | null; // 使用明确类型代替any
}

// 定义完成答题提交参数接口
interface TestEndParams {
  recordId: number;
  quesitonRecordDetailVoList: TestEndQuestionDetail[];
}

// 定义完成答题题目详情接口
interface TestEndQuestionDetail {
  questionId: number;
  userAnswer: string;
  userAnswerPath: string[];
}

// 定义完成答题返回数据接口
interface TestEndData {
  memberId: number;
  recordId: number;
  quesitonRecordDetailVoList: TestEndQuestionDetail[];
}

// 定义完成答题响应接口
interface TestEndResponse {
  code: number;
  msg: string;
  data: TestEndData;
}

// 定义错题笔记路由参数接口
interface ErrorNoteParams {
  questionId: number;
  questionContent: string;
  questionType: number;
  subjectId: number;
  subjectName: string;
  correctAnswer?: string;
  userAnswer?: string;
}

@Entry
@Component
struct BlankPracticeQuestions {
  // 移除参数接收，使用模拟数据
  @State subjectName: string = '计算机科学与技术'; // 模拟科目名称
  @State questionTypeName: string = '单选题'; // 模拟题型名称

  // 题目数据状态
  @State questions: QuestionRecordDetail[] = [];
  @State totalQuestions: number = 0;
  @State loading: boolean = false;
  @State recordId: number = 1001; // 模拟记录ID
  
  // 答题相关状态
  @State currentQuestionIndex: number = 0; // 当前题目索引
  @State userAnswers: string[] = []; // 用户答案数组
  @State selectedOption: string = ''; // 当前选中的选项（单选用）
  @State selectedOptions: string[] = []; // 当前选中的选项数组（多选用）
  @State inputAnswer: string = ''; // 输入框答案（填空题和简答题用）

  // 图片上传相关状态
  @State selectedImages: string[] = []; // 当前题目选中的图片路径数组
  @State allQuestionImages: string[][] = []; // 所有题目的图片数组
  @State answerType: 'text' | 'image' = 'text'; // 答题方式：文字输入或图片上传
  @State showAnswerTypeDialog: boolean = false; // 是否显示答题方式选择弹窗
  @State isUploadingImages: boolean = false; // 是否正在上传图片
  @State uploadedImageUrls: string[][] = []; // 所有题目已上传的图片URL数组

  // 时间记录相关状态
  @State startTime: number = 0; // 开始答题时间
  @State endTime: number = 0; // 结束答题时间
  @State usedTime: string = ''; // 用时字符串

  // 弹窗相关状态
  @State showResultDialog: boolean = false; // 是否显示结果弹窗
  @State showExitDialog: boolean = false; // 是否显示退出确认弹窗
  @State exitLoading: boolean = false; // 退出时的加载状态

  // 计时器相关状态
  @State currentTime: string = '00:00'; // 当前计时显示
  @State timer: number = -1; // 计时器ID

  // 收藏相关状态
  @State collectUpdateFlag: number = 0; // 收藏状态更新标志，用于强制触发UI更新
  @State currentQuestionCollected: boolean = false; // 当前题目的收藏状态

  aboutToAppear() {
    // 记录开始答题时间
    this.startTime = Date.now();
    
    // 启动计时器
    this.startTimer();
    
    // 数学计算工具使用示例
    this.testMathJS();
    
    // 加载模拟数据
    this.loadMockData();
    
    // 设置状态栏为透明
    try {
      const context = getContext(this) as common.UIAbilityContext;
      window.getLastWindow(context).then((win) => {
        win.setWindowSystemBarEnable(['status']);
        win.setWindowSystemBarProperties({
          statusBarColor: '#00000000',  // 完全透明
          navigationBarColor: '#FFFFFF',
          statusBarContentColor: '#FFFFFF',  // 状态栏内容为白色
          navigationBarContentColor: '#000000'
        });
      }).catch(() => {
        console.error('设置状态栏失败: ');
      });
    } catch (error) {
      console.error('设置状态栏失败: ' + error);
    }
  }

  // 页面销毁时清理计时器
  aboutToDisappear() {
    this.stopTimer();
  }

  // 数学计算工具用于题目渲染示例
  testMathJS() {
    try {
      console.log('=== 数学计算工具用于题目渲染示例 ===');
      
      // 使用 MathUtils.* 方式进行数学表达式处理
      let mathabs: MathResult = MathUtils.abs(MathUtils.bignumber('A = {x|x^2 - 3x + 2 = 0}')) as MathResult;
      console.log('绝对值渲染结果:', mathabs.toString()); // 123456789123456789123456789

      
      // 使用链式调用进行表达式处理 
      let mathabs2: MathResult = MathUtils.abs('-123456789123456789123456789') as MathResult;
      console.log('绝对值渲染结果2:', mathabs2.toString()); // 123456789123456789123456789
      
      // 用于题目中的大数加法表达式渲染
      let mathadd1: MathResult = MathUtils.add(MathUtils.bignumber('123456789123456789123456789'), MathUtils.bignumber('123456789123456789123456789')) as MathResult;
      console.log('加法表达式渲染结果:', mathadd1.toString()); // 246913578246913578246913578
      
      // 使用简化语法处理表达式
      let mathadd2: MathResult = MathUtils.add('123456789123456789123456789', '123456789123456789123456789') as MathResult;
      console.log('加法表达式渲染结果2:', mathadd2.toString()); // 246913578246913578246913578
      
      console.log('=== 数学计算工具题目渲染示例完成 ===');
      
    } catch (error) {
      console.error('数学计算工具题目渲染出错:', error);
    }
  }

  // 使用 MathUtils 处理题目内容中的数学表达式
  renderMathExpression(content: string): string {
    try {
      // 处理题目内容中可能包含的数学表达式
      let processedContent = content;
      
      // 清理HTML标签，因为使用Text组件而不是RichText
      processedContent = processedContent.replace(/<[^>]*>/g, '');
      
      // 示例：处理一些特定的数学表达式模式
      // 这里可以根据实际需求来扩展处理逻辑
      
      // 处理形如 "abs(-123456789123456789123456789)" 的表达式
      processedContent = processedContent.replace(/abs\((-?\d+)\)/g, (match: string, number: string): string => {
        let result: MathResult = MathUtils.abs(MathUtils.bignumber(number)) as MathResult;
        return result.toString();
      });
      
      // 处理形如 "add(123, 456)" 的表达式
      processedContent = processedContent.replace(/add\((\d+),\s*(\d+)\)/g, (match: string, num1: string, num2: string): string => {
        let result: MathResult = MathUtils.add(MathUtils.bignumber(num1), MathUtils.bignumber(num2)) as MathResult;
        return result.toString();
      });
      
      // 处理形如 "bignumber('123456789123456789123456789')" 的表达式
      processedContent = processedContent.replace(/bignumber\(['"]([^'"]+)['"]\)/g, (match: string, number: string): string => {
        let result: MathResult = MathUtils.bignumber(number) as MathResult;
        return result.toString();
      });
      
      // 处理数学符号转换（从LaTeX到普通文本）
      processedContent = processedContent.replace(/\\cap/g, '∩');
      processedContent = processedContent.replace(/\\cup/g, '∪');
      processedContent = processedContent.replace(/\\in/g, '∈');
      processedContent = processedContent.replace(/\\notin/g, '∉');
      processedContent = processedContent.replace(/\\subset/g, '⊂');
      processedContent = processedContent.replace(/\\subseteq/g, '⊆');
      processedContent = processedContent.replace(/\\cdots/g, '…');
      processedContent = processedContent.replace(/\\ldots/g, '…');
      processedContent = processedContent.replace(/\\times/g, '×');
      processedContent = processedContent.replace(/\\div/g, '÷');
      processedContent = processedContent.replace(/\\pm/g, '±');
      processedContent = processedContent.replace(/\\infty/g, '∞');
      
      // 处理上标和下标（简化处理）
      processedContent = processedContent.replace(/\^(\d+)/g, '^$1');
      processedContent = processedContent.replace(/_(\d+)/g, '₍$1₎');
      
      // 可以在这里添加更多的数学表达式处理逻辑
      
      return processedContent;
    } catch (error) {
      console.error('渲染数学表达式失败:', error);
      return content; // 如果处理失败，返回原内容
    }
  }

  // 加载模拟数据
  loadMockData() {
    try {
      this.loading = true;
      
      // 模拟题目数据
      this.questions = [
        // 单选题 - 包含 mathjs 表达式渲染示例
        {
          questionId: 1000,
          topicId: 2000,
          content: '设集合(A = {x|x^2 - 3x + 2 = 0})，集合(B)是由满足以下条件的元素(x)构成的集合：(x)是关于(y)的方程(y^2 - ay + 2 = 0)的根，且(ain R)。若(Acap B = B)，且存在元素(x_0in B)使得(x_0notin A)，则满足条件的实数(a)的取值集合是（  ）',
          options: JSON.stringify({
            A: '计算 add(100, 200) 的结果',
            B: '123456789123456789123456789',
            C: 'bignumber("999999999999999999")',
            D: 'abs(-456789)'
          }),
          answer: 'B',
          questionType: '1',
          analysis: '使用 mathjs 的 abs 函数计算大数的绝对值',
          difficulty: 2,
          source: '2023年 mathjs 应用试题',
          hasFav: false
        },
        // 单选题 - 包含数学公式和格式
        {
          questionId: 1001,
          topicId: 2001,
          content: '<div style="font-size: 60px; line-height: 1.5;">@Work 设集合\(S_n=\{1,2,3,\cdots,n\}\)，若\(X\subseteq S_n\)，把\(X\)的所有元素的乘积称为\(X\)的容量（若\(X\)中只有一个元素，则该元素的数值即为它的容量，规定空集的容量为\(0\)）。若\(X\)的容量为奇（偶）数，则称\(X\)为\(S_n\)的奇（偶）子集。已知\(n = 5\)，在\(S_5\)的所有非空子集中，任取一个子集\(A\)，设事件\(B\)为“\(A\)的容量为奇数”，事件\(C\)为“\(A\)中至少有一个偶数”，事件\(D\)为“\(A\)中元素个数不超过\(3\)”。那么\(P(B\cap C)\)，\(P(B\cup D)\)分别是多少，且\(P(B\cap C)+P(B\cup D)\)的值最接近以下哪个选项？</div>',
          options: JSON.stringify({
            A: '<span style="font-size: 60px;"><strong>9</strong></span>',
            B: '<span style="font-size: 60px;"><em>13</em></span>',
            C: '<span style="font-size: 60px;"><u>15</u></span>',
            D: '<span style="font-size: 60px;">2<sup>2</sup> + 1</span>'
          }),
          answer: 'B',
          questionType: '1',
          analysis: '根据运算优先级：2³ = 8，3² = 9，所以 8 + 9 - 4 = 13',
          difficulty: 2,
          source: '2023年计算机基础试题',
          hasFav: false
        },
        // 多选题 - 包含代码格式
        {
          questionId: 1002,
          topicId: 2001,
          content: '设集合\(S_n=\{1,2,3,\cdots,n\}\)，若\(X\subseteq S_n\)，把\(X\)的所有元素的乘积称为\(X\)的容量（若\(X\)中只有一个元素，则该元素的数值即为它的容量，规定空集的容量为\(0\)）。若\(X\)的容量为奇（偶）数，则称\(X\)为\(S_n\)的奇（偶）子集。已知\(n = 5\)，在\(S_5\)的所有非空子集中，任取一个子集\(A\)，设事件\(B\)为“\(A\)的容量为奇数”，事件\(C\)为“\(A\)中至少有一个偶数”，事件\(D\)为“\(A\)中元素个数不超过\(3\)”。那么\(P(B\cap C)\)，\(P(B\cup D)\)分别是多少，且\(P(B\cap C)+P(B\cup D)\)的值最接近以下哪个选项？',
          options: JSON.stringify({"A": "\\(\frac{11}{16}\\)", "B": "\\(\frac{13}{16}\\)", "C": "\\(\frac{15}{16}\\)", "D": "\\(1\\)"}),
          answer: 'A,B,C,D',
          questionType: '2',
          analysis: '这四个选项都是正确的，体现了ES6中变量声明的特性',
          difficulty: 3,
          source: '2023年前端开发试题',
          hasFav: true
        },
        // 填空题 - 包含化学公式
        {
          questionId: 1003,
          topicId: 2002,
          content: '完成下列化学方程式：<br/><strong>H<sub>2</sub>SO<sub>4</sub> + 2NaOH → _____ + 2H<sub>2</sub>O</strong><br/><small>提示：这是一个<em>酸碱中和反应</em></small>',
          options: '{}',
          answer: 'Na₂SO₄',
          questionType: '3',
          analysis: '硫酸与氢氧化钠反应生成硫酸钠和水',
          difficulty: 2,
          source: '2023年化学基础试题',
          hasFav: false
        },
        // 简答题 - 包含列表格式
        {
          questionId: 1004,
          topicId: 2003,
          content: '请简述<strong>面向对象编程</strong>的三大特性：<br/><ol><li><em>封装性</em></li><li><em>继承性</em></li><li><em>多态性</em></li></ol><br/>并分别说明其<u>基本概念</u>和<strong>主要作用</strong>。',
          options: '{}',
          answer: '',
          questionType: '4',
          analysis: '这是计算机科学中面向对象编程的核心概念',
          difficulty: 4,
          source: '2023年软件工程试题',
          hasFav: false
        },
        // 单选题 - 包含物理公式
        {
          questionId: 1005,
          topicId: 2004,
          content: '根据牛顿第二定律<strong>F = ma</strong>，当物体质量<em>m = 2kg</em>，加速度<em>a = 3m/s<sup>2</sup></em>时，<br/>作用在物体上的合外力<strong>F</strong>为多少？',
          options: JSON.stringify({
            A: '<strong>6N</strong>',
            B: '5N',
            C: '1.5N',
            D: '0.67N'
          }),
          answer: 'A',
          questionType: '1',
          analysis: '根据F = ma，F = 2kg × 3m/s² = 6N',
          difficulty: 1,
          source: '2023年物理基础试题',
          hasFav: false
        },
        // 多选题 - 包含数据结构内容
        {
          questionId: 1006,
          topicId: 2005,
          content: '以下关于<strong>数据结构</strong>的描述正确的是：<br/><small>请选择所有正确答案</small>',
          options: JSON.stringify({
            A: '<code>栈(Stack)</code>是一种<em>后进先出</em>（LIFO）的数据结构',
            B: '<code>队列(Queue)</code>是一种<em>先进先出</em>（FIFO）的数据结构',
            C: '<strong>二叉树</strong>的每个节点最多有<u>两个子节点</u>',
            D: '<code>哈希表</code>的平均查找时间复杂度为<strong>O(1)</strong>'
          }),
          answer: 'A,B,C,D',
          questionType: '2',
          analysis: '这些都是数据结构的基本特性和时间复杂度特征',
          difficulty: 3,
          source: '2023年数据结构试题',
          hasFav: false
        },
        // 单选题 - 包含表格和复杂格式
        {
          questionId: 1007,
          topicId: 2006,
          content: '<div style="font-size: 16px; line-height: 1.5;">根据下表中的<strong>网络协议</strong>信息，判断哪个协议的<em>默认端口号</em>是<u>正确的</u>：<br/><table border="1" style="border-collapse:collapse; margin: 10px 0; font-size: 14px;"><tr><th style="padding: 8px; background-color: #f0f0f0;">协议名称</th><th style="padding: 8px; background-color: #f0f0f0;">端口号</th><th style="padding: 8px; background-color: #f0f0f0;">用途</th></tr><tr><td style="padding: 8px;"><strong>HTTP</strong></td><td style="padding: 8px;">80</td><td style="padding: 8px;">网页传输</td></tr><tr><td style="padding: 8px;"><strong>HTTPS</strong></td><td style="padding: 8px;">443</td><td style="padding: 8px;">安全网页传输</td></tr><tr><td style="padding: 8px;"><strong>FTP</strong></td><td style="padding: 8px;">21</td><td style="padding: 8px;">文件传输</td></tr><tr><td style="padding: 8px;"><strong>SSH</strong></td><td style="padding: 8px;">22</td><td style="padding: 8px;">安全远程登录</td></tr></table></div>',
          options: JSON.stringify({
            A: '<span style="font-size: 16px;">HTTP协议的默认端口是<strong>8080</strong></span>',
            B: '<span style="font-size: 16px;">HTTPS协议的默认端口是<strong>443</strong> ✓</span>',
            C: '<span style="font-size: 16px;">FTP协议的默认端口是<strong>20</strong></span>',
            D: '<span style="font-size: 16px;">SSH协议的默认端口是<strong>23</strong></span>'
          }),
          answer: 'B',
          questionType: '1',
          analysis: 'HTTPS协议的标准端口确实是443，其他选项的端口号都有错误。',
          difficulty: 2,
          source: '2023年网络技术试题',
          hasFav: false
        },
        // 填空题 - 包含代码块格式
        {
          questionId: 1008,
          topicId: 2007,
          content: '<div style="font-size: 16px; line-height: 1.5;">请完成下面的<strong>Python</strong>代码，实现<em>斐波那契数列</em>的第n项：<br/><pre style="background: #f4f4f4; padding: 12px; border-radius: 6px; margin: 12px 0; font-size: 14px; font-family: monospace; line-height: 1.4;"><code>def fibonacci(n):<br/>    if n <= 1:<br/>        return n<br/>    else:<br/>        return fibonacci(n-1) + ______</code></pre><br/><small>提示：递归调用需要计算前两项的和</small></div>',
          options: '{}',
          answer: 'fibonacci(n-2)',
          questionType: '3',
          analysis: '斐波那契数列的递归定义：F(n) = F(n-1) + F(n-2)，当n>1时',
          difficulty: 2,
          source: '2023年Python编程试题',
          hasFav: false
        }
      ];
      
      this.totalQuestions = this.questions.length;
      
      // 初始化用户答案数组
      this.userAnswers = new Array(this.totalQuestions).fill('');
      
      // 初始化图片数组
      this.allQuestionImages = new Array(this.totalQuestions).fill(null).map(() => []);
      
      // 初始化上传图片URL数组
      this.uploadedImageUrls = new Array(this.totalQuestions).fill(null).map(() => []);
      
      // 更新当前题目状态
      this.updateCurrentQuestionState();
      
      console.log(`成功加载 ${this.totalQuestions} 道模拟题目`);
      
      promptAction.showToast({
        message: `已加载${this.totalQuestions}道模拟题目`,
        duration: 2000
      });
    } catch (error) {
      console.error('加载模拟数据失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '加载题目失败，请稍后再试',
        duration: 3000
      });
    } finally {
      this.loading = false;
    }
  }

  // 返回上一页
  goBack(): void {
    // 检查是否有未完成的答题
    const completedCount = this.getCompletedQuestionCount();
    if (completedCount > 0 && completedCount < this.totalQuestions) {
      // 有部分答题但未完成，显示确认弹窗
      this.showExitDialog = true;
    } else {
      // 没有答题或已完成，直接返回
      router.back();
    }
  }

  // 确认退出
  async confirmExit(): Promise<void> {
    try {
      this.exitLoading = true; // 开始加载
      
      // 停止计时器
      this.stopTimer();
      
      // 模拟提交答题记录（原接口调用已移除）
      console.log('模拟提交部分答题记录');
      
      this.showExitDialog = false;
      router.back();
    } catch (error) {
      console.error('退出时处理失败：', JSON.stringify(error));
      
      promptAction.showToast({
        message: '退出失败，请稍后再试',
        duration: 3000
      });
    } finally {
      this.exitLoading = false; // 结束加载
    }
  }

  // 取消退出
  cancelExit(): void {
    this.showExitDialog = false;
  }

  // 关闭结果弹窗并返回
  closeResultDialog(): void {
    this.showResultDialog = false;
    router.back();
  }

  // 选择答案
  selectOption(option: string) {
    if (this.isCurrentQuestionMultiple()) {
      // 多选题逻辑
      const index = this.selectedOptions.indexOf(option);
      if (index > -1) {
        // 如果已选中，则取消选择
        this.selectedOptions.splice(index, 1);
      } else {
        // 如果未选中，则添加选择
        this.selectedOptions.push(option);
      }
      // 将多选答案转换为字符串存储（用逗号分隔）
      this.userAnswers[this.currentQuestionIndex] = this.selectedOptions.join(',');
    } else {
      // 单选题逻辑
      this.selectedOption = option;
      this.userAnswers[this.currentQuestionIndex] = option;
    }
  }

  // 处理输入框内容变化
  onInputChange(value: string) {
    this.inputAnswer = value;
    this.userAnswers[this.currentQuestionIndex] = value;
  }

  // 选择图片（改为模拟操作）
  async selectImages() {
    try {
      this.isUploadingImages = true;
      
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 5; // 最多选择5张图片
      
      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectResult = await photoPicker.select(photoSelectOptions);
      
      if (photoSelectResult && photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
        // 显示选择成功提示
        promptAction.showToast({
          message: `正在模拟上传 ${photoSelectResult.photoUris.length} 张图片...`,
          duration: 2000
        });
        
        // 模拟上传成功的图片URL
        const mockUploadedUrls: string[] = [];
        for (let i = 0; i < photoSelectResult.photoUris.length; i++) {
          const mockUrl = `https://mock-server.com/images/question_${Date.now()}_${i}.jpg`;
          mockUploadedUrls.push(mockUrl);
        }
        
        // 将新选择的图片添加到当前题目的图片数组中
        this.selectedImages = [...this.selectedImages, ...photoSelectResult.photoUris];
        this.allQuestionImages[this.currentQuestionIndex] = this.selectedImages;
        
        // 保存模拟的图片URL
        this.uploadedImageUrls[this.currentQuestionIndex] = [...this.uploadedImageUrls[this.currentQuestionIndex], ...mockUploadedUrls];
        
        // 切换到图片答题模式
        this.answerType = 'image';
        
        // 清空文字答案
        this.inputAnswer = '';
        this.userAnswers[this.currentQuestionIndex] = '';
        
        promptAction.showToast({
          message: `模拟上传成功 ${mockUploadedUrls.length} 张图片`,
          duration: 2000
        });
      }
    } catch (error) {
      console.error('选择图片失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '选择图片失败，请重试',
        duration: 2000
      });
    } finally {
      this.isUploadingImages = false;
    }
  }

  // 删除图片
  removeImage(index: number) {
    this.selectedImages.splice(index, 1);
    this.allQuestionImages[this.currentQuestionIndex] = this.selectedImages;
    
    // 同时删除对应的上传URL
    this.uploadedImageUrls[this.currentQuestionIndex].splice(index, 1);
    
    // 如果没有图片了，切换回文字输入模式
    if (this.selectedImages.length === 0) {
      this.answerType = 'text';
    }
  }

  // 切换答题方式
  switchAnswerType(type: 'text' | 'image') {
    this.answerType = type;
    this.showAnswerTypeDialog = false;
    
    if (type === 'text') {
      // 切换到文字输入，清空图片和上传URL
      this.selectedImages = [];
      this.allQuestionImages[this.currentQuestionIndex] = [];
      this.uploadedImageUrls[this.currentQuestionIndex] = [];
    } else {
      // 切换到图片上传，清空文字答案
      this.inputAnswer = '';
      this.userAnswers[this.currentQuestionIndex] = '';
    }
  }

  // 显示答题方式选择弹窗
  showAnswerTypeSelection() {
    this.showAnswerTypeDialog = true;
  }

  // 上一题
  gotoPreviousQuestion() {
    if (this.currentQuestionIndex > 0) {
      this.currentQuestionIndex--;
      this.updateCurrentQuestionState();
    }
  }

  // 下一题
  gotoNextQuestion() {
    // 检查是否已选择答案 - 使用统一的hasCurrentAnswer方法
    if (this.currentQuestionIndex < this.totalQuestions - 1 && this.hasCurrentAnswer()) {
      this.currentQuestionIndex++;
      this.updateCurrentQuestionState();
    }
  }

  // 获取选项标签
  getOptionLabel(index: number): string {
    return String.fromCharCode(65 + index); // A, B, C, D...
  }

  // 更新当前题目状态
  updateCurrentQuestionState() {
    if (this.questions.length > 0) {
      const currentAnswer = this.userAnswers[this.currentQuestionIndex] || '';
      
      if (this.isCurrentQuestionNeedInput()) {
        // 填空题或简答题：使用输入框
        this.inputAnswer = currentAnswer;
        this.selectedOption = ''; // 清空单选状态
        this.selectedOptions = []; // 清空多选状态
        
        // 更新当前题目的图片状态
        this.selectedImages = this.allQuestionImages[this.currentQuestionIndex] || [];
        
        // 根据是否有上传成功的图片或文字答案来设置答题方式
        const hasUploadedImages = this.uploadedImageUrls[this.currentQuestionIndex] && 
                                 this.uploadedImageUrls[this.currentQuestionIndex].length > 0;
        if (hasUploadedImages) {
          this.answerType = 'image';
        } else if (currentAnswer.trim() !== '') {
          this.answerType = 'text';
        } else {
          this.answerType = 'text'; // 默认为文字输入
        }
      } else if (this.isCurrentQuestionMultiple()) {
        // 多选题：将存储的答案字符串转换为数组
        this.selectedOptions = currentAnswer ? currentAnswer.split(',') : [];
        this.selectedOption = ''; // 清空单选状态
        this.inputAnswer = ''; // 清空输入框状态
        this.selectedImages = []; // 清空图片状态
      } else {
        // 单选题：直接使用答案字符串
        this.selectedOption = currentAnswer;
        this.selectedOptions = []; // 清空多选状态
        this.inputAnswer = ''; // 清空输入框状态
        this.selectedImages = []; // 清空图片状态
      }
      
      // 更新当前题目的收藏状态
      this.currentQuestionCollected = this.questions[this.currentQuestionIndex].hasFav || false;
    }
  }

  // 解析题目内容，提取选项
  parseQuestionOptions(content: string, optionsJson: string): ParsedQuestion {
    const question = content.trim();
    const options: string[] = [];
    
    try {
      // 解析JSON格式的选项
      const parsedObj = JSON.parse(optionsJson);
      
      // 检查解析结果是否有效
      if (parsedObj && typeof parsedObj === 'object') {
        const optionsObj = parsedObj as OptionsObject;
        
        // 按照A、B、C、D的顺序提取选项
        if (optionsObj.A) {
          options.push(optionsObj.A);
        }
        if (optionsObj.B) {
          options.push(optionsObj.B);
        }
        if (optionsObj.C) {
          options.push(optionsObj.C);
        }
        if (optionsObj.D) {
          options.push(optionsObj.D);
        }
      }
    } catch (error) {
      console.error('解析选项JSON失败：', error);
    }
    
    // 如果没有解析到选项或选项数量不足，使用默认选项
    if (options.length === 0) {
      options.push('选项A', '选项B', '选项C', '选项D');
    } else {
      // 确保至少有4个选项，不足的用默认选项补充
      while (options.length < 4) {
        options.push(`选项${String.fromCharCode(65 + options.length)}`);
      }
    }
    
    return { question, options: options.slice(0, 4) };
  }

  // 获取当前题目内容
  getCurrentQuestionContent(): string {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      const parsed = this.parseQuestionOptions(question.content, question.options);
      // 使用 mathjs 处理题目内容中的数学表达式
      return this.renderMathExpression(parsed.question);
    }
    return '';
  }

  // 获取当前题目选项
  getCurrentQuestionOption(index: number): string {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      const parsed = this.parseQuestionOptions(question.content, question.options);
      const optionContent = parsed.options[index] || `选项${String.fromCharCode(65 + index)}`;
      // 使用 mathjs 处理选项内容中的数学表达式
      return this.renderMathExpression(optionContent);
    }
    return `选项${String.fromCharCode(65 + index)}`;
  }

  // 获取题目类型名称
  getQuestionTypeName(questionType: string): string {
    switch (questionType) {
      case '1':
        return '单选题';
      case '2':
        return '多选题';
      case '3':
        return '填空题';
      case '4':
        return '简答题';
      default:
        return '单选题';
    }
  }

  // 判断当前题目是否为多选题
  isCurrentQuestionMultiple(): boolean {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      return this.questions[this.currentQuestionIndex].questionType === '2';
    }
    return false;
  }

  // 判断当前题目是否为填空题
  isCurrentQuestionFillBlank(): boolean {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      return this.questions[this.currentQuestionIndex].questionType === '3';
    }
    return false;
  }

  // 判断当前题目是否为简答题
  isCurrentQuestionEssay(): boolean {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      return this.questions[this.currentQuestionIndex].questionType === '4';
    }
    return false;
  }

  // 判断当前题目是否需要输入框（填空题或简答题）
  isCurrentQuestionNeedInput(): boolean {
    return this.isCurrentQuestionFillBlank() || this.isCurrentQuestionEssay();
  }

  // 检查是否所有题目都已答题
  isAllQuestionsAnswered(): boolean {
    for (let i = 0; i < this.questions.length; i++) {
      const hasTextAnswer = this.userAnswers[i] && this.userAnswers[i] !== '';
      const hasUploadedImages = this.uploadedImageUrls[i] && this.uploadedImageUrls[i].length > 0;
      
      // 对于需要输入的题目（填空题、简答题），检查是否有文字答案或图片答案
      if (this.questions[i].questionType === '3' || this.questions[i].questionType === '4') {
        if (!hasTextAnswer && !hasUploadedImages) {
          return false;
        }
      } else {
        // 对于选择题，只检查文字答案
        if (!hasTextAnswer) {
          return false;
        }
      }
    }
    return true;
  }

  // 计算用时并格式化
  calculateUsedTime(): string {
    this.endTime = Date.now();
    const usedTimeMs = this.endTime - this.startTime;
    const minutes = Math.floor(usedTimeMs / 60000);
    const seconds = Math.floor((usedTimeMs % 60000) / 1000);
    
    if (minutes > 0) {
      return `${minutes}分${seconds}秒`;
    } else {
      return `${seconds}秒`;
    }
  }

  // 获取已完成题目数量
  getCompletedQuestionCount(): number {
    let completedCount = 0;
    
    for (let i = 0; i < this.questions.length; i++) {
      const hasTextAnswer = this.userAnswers[i] && this.userAnswers[i] !== '';
      const hasUploadedImages = this.uploadedImageUrls[i] && this.uploadedImageUrls[i].length > 0;
      
      // 对于需要输入的题目（填空题、简答题），检查是否有文字答案或图片答案
      if (this.questions[i].questionType === '3' || this.questions[i].questionType === '4') {
        if (hasTextAnswer || hasUploadedImages) {
          completedCount++;
        }
      } else {
        // 对于选择题，只检查文字答案
        if (hasTextAnswer) {
          completedCount++;
        }
      }
    }
    
    return completedCount;
  }

  // 计算当前用时（不更新endTime）
  calculateCurrentUsedTime(): string {
    const currentTime = Date.now();
    const usedTimeMs = currentTime - this.startTime;
    const minutes = Math.floor(usedTimeMs / 60000);
    const seconds = Math.floor((usedTimeMs % 60000) / 1000);
    
    if (minutes > 0) {
      return `${minutes}分${seconds}秒`;
    } else {
      return `${seconds}秒`;
    }
  }

  // 启动计时器
  startTimer() {
    this.timer = setInterval(() => {
      this.updateTimer();
    }, 1000);
  }

  // 停止计时器
  stopTimer() {
    if (this.timer !== -1) {
      clearInterval(this.timer);
      this.timer = -1;
    }
  }

  // 更新计时器显示
  updateTimer() {
    const currentTime = Date.now();
    const usedTimeMs = currentTime - this.startTime;
    const minutes = Math.floor(usedTimeMs / 60000);
    const seconds = Math.floor((usedTimeMs % 60000) / 1000);
    
    this.currentTime = `${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')}`;
  }

  // 收藏当前题目（改为模拟操作）
  async collectCurrentQuestion() {
    if (this.questions.length === 0 || this.currentQuestionIndex >= this.questions.length) {
      return;
    }

    try {
      const currentQuestion = this.questions[this.currentQuestionIndex];
      
      console.info('模拟收藏题目，题目ID：', currentQuestion.questionId);

      // 模拟接口调用成功
      setTimeout(() => {
        // 更新题目列表中的收藏状态 - 使用数组重新赋值来触发UI更新
        const updatedQuestions = [...this.questions];
        updatedQuestions[this.currentQuestionIndex].hasFav = true;
        this.questions = updatedQuestions;
        
        // 强制触发UI更新
        this.collectUpdateFlag++;
        this.currentQuestionCollected = true;
        
        console.log(`题目${currentQuestion.questionId}收藏状态已更新为: true`);
        
        promptAction.showToast({
          message: '收藏成功',
          duration: 2000
        });
      }, 500); // 模拟网络延迟
    } catch (error) {
      console.error('收藏操作失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '收藏失败，请稍后再试',
        duration: 2000
      });
    }
  }

  // 取消收藏当前题目（改为模拟操作）
  async uncollectCurrentQuestion() {
    if (this.questions.length === 0 || this.currentQuestionIndex >= this.questions.length) {
      return;
    }

    // 直接更新本地状态 - 使用数组重新赋值来触发UI更新
    const updatedQuestions = [...this.questions];
    updatedQuestions[this.currentQuestionIndex].hasFav = false;
    this.questions = updatedQuestions;
    
    // 强制触发UI更新
    this.collectUpdateFlag++;
    this.currentQuestionCollected = false;
    
    console.log(`题目${this.questions[this.currentQuestionIndex].questionId}收藏状态已更新为: false`);
    
    promptAction.showToast({
      message: '已取消收藏',
      duration: 2000
    });
  }

  // 切换收藏状态
  toggleCollect() {
    // 添加边界检查
    if (this.questions.length === 0 || this.currentQuestionIndex >= this.questions.length) {
      promptAction.showToast({
        message: '当前没有可收藏的题目',
        duration: 1500
      });
      return;
    }
    
    const currentQuestion = this.questions[this.currentQuestionIndex];
    console.log(`准备切换题目${currentQuestion.questionId}的收藏状态，当前状态: ${currentQuestion.hasFav}`);
    
    if (currentQuestion.hasFav) {
      this.uncollectCurrentQuestion();
    } else {
      this.collectCurrentQuestion();
    }
  }

  // 提交部分答题记录（改为模拟操作）
  async submitPartialAnswers(): Promise<void> {
    try {
      // 只统计已回答的题目
      const answeredQuestions: MockQuestionDetail[] = [];
      
      for (let i = 0; i < this.questions.length; i++) {
        const hasTextAnswer = this.userAnswers[i] && this.userAnswers[i] !== '';
        const hasImageAnswer = this.uploadedImageUrls[i] && this.uploadedImageUrls[i].length > 0;
        
        if (hasTextAnswer || hasImageAnswer) {
          const detail: MockQuestionDetail = {
            questionId: this.questions[i].questionId,
            userAnswer: this.userAnswers[i] || '', // 文字答案
            userAnswerPath: this.uploadedImageUrls[i] || [] // 上传后的图片URL数组
          };
          answeredQuestions.push(detail);
        }
      }

      // 如果没有任何答题记录，直接返回
      if (answeredQuestions.length === 0) {
        console.log('没有答题记录需要保存');
        return;
      }

      console.info('模拟提交部分答题记录，记录ID：', this.recordId);
      console.log('模拟保存的答题数据：', JSON.stringify(answeredQuestions));

      // 模拟保存成功
      console.log(`模拟成功保存 ${answeredQuestions.length} 道题目的答题记录`);
      promptAction.showToast({
        message: `已保存 ${answeredQuestions.length} 道题目的答题记录`,
        duration: 2000
      });
    } catch (error) {
      console.error('模拟提交答题记录失败：', JSON.stringify(error));
    }
  }

  // 完成答题（改为模拟操作）
  async finishTest() {
    try {
      // 检查是否所有题目都已答题
      if (!this.isAllQuestionsAnswered()) {
        promptAction.showToast({
          message: '请完成所有题目后再提交',
          duration: 3000
        });
        return;
      }

      // 构建模拟提交数据
      const questionDetails: MockQuestionDetail[] = [];
      for (let i = 0; i < this.questions.length; i++) {
        const detail: MockQuestionDetail = {
          questionId: this.questions[i].questionId,
          userAnswer: this.userAnswers[i] || '', // 文字答案
          userAnswerPath: this.uploadedImageUrls[i] || [] // 上传后的图片URL数组
        };
        questionDetails.push(detail);
      }

      console.info('模拟完成答题提交，记录ID：', this.recordId);
      console.log('模拟提交的答题数据：', JSON.stringify(questionDetails));

      // 模拟接口调用成功
      setTimeout(() => {
        // 停止计时器
        this.stopTimer();
        
        // 计算用时
        this.usedTime = this.calculateUsedTime();
        
        // 显示结果弹窗
        this.showResultDialog = true;
        
        promptAction.showToast({
          message: '答题完成！',
          duration: 2000
        });
      }, 1000); // 模拟网络延迟
    } catch (error) {
      console.error('模拟完成答题失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '提交失败，请稍后再试',
        duration: 3000
      });
    }
  }
  
  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height('100%')  // 覆盖整个页面
        .objectFit(ImageFit.Cover)

      // 顶部导航栏
                Row() {
        // 返回按钮
        Image($rawfile('left_icon.png'))
          .width(14)
          .height(14)
          .fillColor('#FFFFFF') // 白色图标
          .onClick(() => this.goBack())

        // 中间区域：标题和计时器
        Column() {
          // 标题
          Text('真题练习')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .margin({ bottom: 4 })

          // 计时器
          Text(this.currentTime)
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.8)')
        }
        .alignItems(HorizontalAlign.Center)
                  
                  // 收藏按钮
        Text(this.currentQuestionCollected ? '★' : '☆')
          .fontSize(20)
          .fontColor(this.currentQuestionCollected ? '#FF4444' : '#FFFFFF') // 已收藏显示红色，未收藏显示白色
          .onClick(() => this.toggleCollect())
      }
      .width('90%')
      .height(60)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .margin({ top: 0 }) // 添加状态栏高度的顶部间距
      .zIndex(999) // 确保导航栏在最上层

      // 主要内容区域
      if (this.loading) {
        // 加载状态
        Column() {
          LoadingProgress()
                  .width(40)
                  .height(40)
            .margin({ bottom: 16 })

          Text('正在加载题目...')
            .fontSize(16)
            .fontColor('#FFFFFF')
        }
                    .width('100%')
                    .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (this.questions.length > 0) {
        // 答题界面
        Column() {
          // 滚动内容区域
          Scroll() {
            Column() {
              // 题目卡片
              Column() {
                // 题目标题
                Row() {
                  Text(`${String(this.currentQuestionIndex + 1).padStart(2, '0')}. ${this.getQuestionTypeName(this.questions[this.currentQuestionIndex].questionType)}`)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#4A90E2')
                }
                .width('100%')

                .margin({ bottom: this.isCurrentQuestionMultiple() ? 8 : 16 })
                
                // 多选题提示
                if (this.isCurrentQuestionMultiple()) {
                  Text('（可选择多个答案）')
                    .fontSize(14)
                    .fontColor('#999999')
                    .width('100%')
                    .margin({ bottom: 16 })
                }
                
                // 题目内容
                Text(this.getCurrentQuestionContent())
                  .fontSize(40)
                  .fontColor('#333333')
                  .lineHeight(48)
                  .width('100%')
                  .textAlign(TextAlign.Start)
                  .margin({ bottom: 16 })


              
              
                // 根据题目类型显示不同的答题区域
                if (this.isCurrentQuestionNeedInput()) {
                  // 填空题和简答题：显示输入框或图片上传
              Column() {
                    // 答题方式选择按钮
                Row() {
                      Text(this.isCurrentQuestionFillBlank() ? '请选择答题方式：' : '请选择答题方式：')
                      .fontSize(14)
                        .fontColor('#666666')
                        .layoutWeight(1)

                      Row() {
                        Button(this.answerType === 'text' ? '✓ 文字输入' : '文字输入')
                          .fontSize(12)
                          .fontColor(this.answerType === 'text' ? '#FFFFFF' : '#4A90E2')
                          .backgroundColor(this.answerType === 'text' ? '#4A90E2' : '#F0F8FF')
                          .borderRadius(4)
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .margin({ right: 8 })
                          .onClick(() => this.switchAnswerType('text'))

                        Button(this.answerType === 'image' ? '✓ 图片上传' : '图片上传')
                      .fontSize(12)
                          .fontColor(this.answerType === 'image' ? '#FFFFFF' : '#4A90E2')
                          .backgroundColor(this.answerType === 'image' ? '#4A90E2' : '#F0F8FF')
                          .borderRadius(4)
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .onClick(() => this.switchAnswerType('image'))
                  }
                }
                .width('100%')
                    .margin({ bottom: 12 })

                    // 根据答题方式显示不同的输入区域
                    if (this.answerType === 'text') {
                      // 文字输入模式
                  Column() {
                        Text(this.isCurrentQuestionFillBlank() ? '请输入答案：' : '请输入您的答案：')
                          .fontSize(14)
                      .fontColor('#666666')
                          .alignSelf(ItemAlign.Start)
                      .margin({ bottom: 8 })

                        // 填空题和简答题都使用多行文本输入框
                        TextArea({
                          text: this.inputAnswer,
                          placeholder: this.isCurrentQuestionFillBlank() ? '请在此输入答案...' : '请在此输入您的答案...'
                          })
                          .width('100%')
                          .height(120)
                        .fontSize(16)
                        .fontColor('#333333')
                          .backgroundColor('#F8F9FA')
                          .borderRadius(8)
                          .border({
                            width: 1,
                            color: this.inputAnswer.trim() !== '' ? '#4A90E2' : '#E0E0E0'
                          })
                          .padding(12)
                          .onChange((value: string) => this.onInputChange(value))
                      }
                        .width('100%')
                      .alignItems(HorizontalAlign.Start)
                    } else {
                      // 图片上传模式
                      Column() {
                        Text('请上传答案图片：')
                          .fontSize(14)
                          .fontColor('#666666')
                          .alignSelf(ItemAlign.Start)
                          .margin({ bottom: 8 })

                        // 图片选择按钮
                        Button() {
                          Row() {
                            if (this.isUploadingImages) {
                              LoadingProgress()
                                .width(16)
                                .height(16)
                                .margin({ right: 8 })
                            } else {
                              Text('📷')
                                .fontSize(16)
                                .margin({ right: 8 })
                            }
                            
                            Text(this.isUploadingImages ? '正在上传...' : '选择图片')
                              .fontSize(14)
                              .fontColor(this.isUploadingImages ? '#999999' : '#4A90E2')
                          }
                        }
                        .width('100%')
                        .height(44)
                        .backgroundColor(this.isUploadingImages ? '#F5F5F5' : '#F0F8FF')
                        .borderRadius(8)
                        .border({
                          width: 1,
                          color: this.isUploadingImages ? '#CCCCCC' : '#4A90E2',
                          style: BorderStyle.Dashed
                        })
                        .margin({ bottom: 12 })
                        .enabled(!this.isUploadingImages)
                        .onClick(() => this.selectImages())

                        // 已选择的图片列表
                        if (this.selectedImages.length > 0) {
                          Column() {
                            Text(`已选择 ${this.selectedImages.length} 张图片：`)
                              .fontSize(12)
                              .fontColor('#666666')
                              .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 8 })
                  
                            // 图片网格显示
                            Grid() {
                              ForEach(this.selectedImages, (imageUri: string, index: number) => {
                                GridItem() {
                                  Stack() {
                                    // 图片预览
                                    Image(imageUri)
                                      .width('100%')
                                      .height('100%')
                                      .objectFit(ImageFit.Cover)
                                      .borderRadius(8)

                                    // 删除按钮
                                    Text('×')
                                      .fontSize(16)
                                      .fontColor('#FFFFFF')
                                      .backgroundColor('rgba(255, 0, 0, 0.8)')
                                      .borderRadius(10)
                                      .width(20)
                                      .height(20)
                                      .textAlign(TextAlign.Center)
                                      .position({ x: '85%', y: '5%' })
                                      .onClick(() => this.removeImage(index))
                                  }
                                  .width(80)
                                  .height(80)
                                }
                              })
                            }
                            .columnsTemplate('1fr 1fr 1fr 1fr')
                            .rowsGap(8)
                            .columnsGap(8)
                      .width('100%')
                          }
                          .width('100%')
                          .alignItems(HorizontalAlign.Start)
                        }
                      }
                      .width('100%')
                      .alignItems(HorizontalAlign.Start)
                    }
                  }
                      .width('100%')
                  .alignItems(HorizontalAlign.Start)
                } else {
                  // 单选题和多选题：显示选项列表
                  Column({ space: 12 }) {
                    ForEach(['A', 'B', 'C', 'D'], (option: string, index: number) => {
                      Row() {
                        // 选项标记（单选用圆圈，多选用方框）
                        Stack() {
                          if (this.isCurrentQuestionMultiple()) {
                            // 多选题：使用方框
                            Rect({ width: 20, height: 20 })
                              .fill(this.selectedOptions.includes(option) ? '#4A90E2' : '#FFFFFF')
                              .stroke('#4A90E2')
                              .strokeWidth(2)
                              .radius(4)
                              .height('100%')

                            if (this.selectedOptions.includes(option)) {
                              Text('✓')
                                .fontSize(12)
                                .fontColor('#FFFFFF')
                                .fontWeight(FontWeight.Bold)
                            }
                          } else {
                            // 单选题：使用圆圈
                            Circle({ width: 20, height: 20 })
                              .fill(this.selectedOption === option ? '#4A90E2' : '#FFFFFF')
                              .stroke('#4A90E2')
                              .strokeWidth(2)

                            if (this.selectedOption === option) {
                              Circle({ width: 8, height: 8 })
                                .fill('#FFFFFF')
                            }
                          }
                        }
                        .margin({ right: 12 })

                        // 选项标签和内容
                        Row() {
                          Text(option)
                            .fontSize(16)
                            .fontColor('#333333')
                            .fontWeight(FontWeight.Medium)
                            .margin({ right: 8 })

                          // 使用Text组件渲染选项内容
                          Text(this.getCurrentQuestionOption(index))
                            .fontSize(18)
                            .fontColor('#333333')
                            .lineHeight(22)
                            .textAlign(TextAlign.Start)

                        }
                        .layoutWeight(1)
                      }
                      .width('100%')
                      .padding({ top: 8, bottom: 8, left: 4, right: 4 })
                      .onClick(() => this.selectOption(option))
                    })
                  }
                  .width('100%')
                }
              }
              .width('100%')
              .padding(20)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .margin({ top: 70, bottom: 16 })
            }
            .width('90%')
            .alignSelf(ItemAlign.Center)
            .padding({ bottom: 100 }) // 添加底部内边距，避免内容被底部按钮遮挡
          }
        
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .height('100%')

        // 底部导航按钮 - 固定在界面底部
        Row() {
          // 上一题按钮
          Button('上一题')
            .width('45%')
            .height(44)
            .fontSize(16)
            .fontColor(this.currentQuestionIndex > 0 ? '#666666' : '#CCCCCC')
            .backgroundColor('#F5F5F5')
            .borderRadius(8)
          .enabled(this.currentQuestionIndex > 0)
          .onClick(() => this.gotoPreviousQuestion())
          
          // 下一题按钮或完成按钮
          if (this.currentQuestionIndex < this.totalQuestions - 1) {
            // 下一题按钮
            Button('下一题')
              .width('45%')
              .height(44)
              .fontSize(16)
              .fontColor(this.hasCurrentAnswer() ? '#FFFFFF' : '#CCCCCC')
              .backgroundColor(this.hasCurrentAnswer() ? '#4A90E2' : '#F5F5F5')
              .borderRadius(8)
              .enabled(this.hasCurrentAnswer())
              .onClick(() => this.gotoNextQuestion())
          } else {
            // 完成按钮
            Button('完成')
              .width('45%')
              .height(44)
              .fontSize(16)
              .fontColor(this.hasCurrentAnswer() ? '#FFFFFF' : '#CCCCCC')
              .backgroundColor(this.hasCurrentAnswer() ? '#FF6B35' : '#F5F5F5')
              .borderRadius(8)
              .enabled(this.hasCurrentAnswer())
              .onClick(() => this.finishTest())
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ top: 16, bottom: 20,left:10,right:10 })
        .backgroundColor('#FFFFFF')
        .alignSelf(ItemAlign.Center)
        .position({ x: '0', y: '100%' }) // 固定定位在底部
        .translate({ y: -84 }) // 向上偏移按钮高度加内边距
        .zIndex(100) // 确保按钮在最上层
          } else {
        // 无题目数据状态
        Column() {
          Text('😔')
            .fontSize(48)
            .margin({ bottom: 16 })

          Text('暂无题目数据')
            .fontSize(16)
                  .fontColor('#FFFFFF')
            .margin({ bottom: 8 })

          Text('请检查选择的科目和题型')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.8)')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }

      // 完成答题结果弹窗
      if (this.showResultDialog) {
        Stack() {
          // 遮罩层
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.5)')
            .onClick(() => {}) // 阻止点击穿透

          // 弹窗内容
          Column() {
            // 标题
            Text('答题完成')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .margin({ bottom: 20 })

            // 结果信息
            Column({ space: 12 }) {
              Text(`科目：${this.subjectName}`)
                .fontSize(16)
                .fontColor('#666666')

              Text(`题目类型：${this.questionTypeName}`)
                .fontSize(16)
                .fontColor('#666666')

              Text(`完成题数：${this.getCompletedQuestionCount()}/${this.totalQuestions}题`)
                .fontSize(16)
                .fontColor('#666666')

              Text(`用时：${this.usedTime}`)
                .fontSize(16)
                .fontColor('#666666')
            }
            .alignItems(HorizontalAlign.Start)
        .width('100%')
            .margin({ bottom: 30 })

            // 确认按钮
            Button('确定')
              .width('100%')
              .height(44)
              .fontSize(16)
              .fontColor('#FFFFFF')
              .backgroundColor('#4A90E2')
              .borderRadius(8)
              .onClick(() => this.closeResultDialog())
          }
          .width('80%')
          .padding(24)
        .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .height('100%')
        .zIndex(1000)
      }

      // 退出确认弹窗
      if (this.showExitDialog) {
        Stack() {
          // 遮罩层
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.5)')
            .onClick(() => {}) // 阻止点击穿透

          // 弹窗内容
          Column() {
            // 标题
            Text('确认退出')
          .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .margin({ bottom: 20 })

            // 答题进度信息
            Column({ space: 12 }) {
              Text(`已完成：${this.getCompletedQuestionCount()}题`)
                .fontSize(16)
                .fontColor('#4A90E2')
          .fontWeight(FontWeight.Medium)

              Text(`未完成：${this.totalQuestions - this.getCompletedQuestionCount()}题`)
                .fontSize(16)
                .fontColor('#FF6B35')
                .fontWeight(FontWeight.Medium)

              Text(`已用时：${this.calculateCurrentUsedTime()}`)
                .fontSize(16)
                .fontColor('#666666')
            }
            .alignItems(HorizontalAlign.Start)
      .width('100%')
            .margin({ bottom: 20 })

            // 提示信息
            Column({ space: 8 }) {
              Text('您还有未完成的题目，是否继续答题？')
                .fontSize(16)
                .fontColor('#666666')
                .textAlign(TextAlign.Center)
                .lineHeight(22)

              Text('退出时将自动保存已完成的答题记录')
                .fontSize(14)
                .fontColor('#999999')
                .textAlign(TextAlign.Center)
                .lineHeight(20)
            }
            .width('100%')
            .margin({ bottom: 24 })

            // 按钮组
            Row() {
              Button() {
                if (this.exitLoading) {
                  Row() {
                    LoadingProgress()
                      .width(16)
                      .height(16)
                      .color('#FFFFFF')
                      .margin({ right: 8 })
                    
                    Text('保存中...')
                      .fontSize(16)
                      .fontColor('#FFFFFF')
                  }
                } else {
                  Text('保存并退出')
                    .fontSize(16)
                    .fontColor('#FFFFFF')
                }
              }
              .width('45%')
              .height(40)
              .backgroundColor('#FF6B35')
              .borderRadius(8)
              .enabled(!this.exitLoading)
              .onClick(() => this.confirmExit())

              Button('继续答题')
                .width('45%')
                .height(40)
                .fontSize(16)
                .fontColor('#FFFFFF')
                .backgroundColor('#4A90E2')
                .borderRadius(8)
                .enabled(!this.exitLoading)
                .onClick(() => this.cancelExit())
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .width('85%')
          .padding(24)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .height('100%')
        .zIndex(1000)
      }

      // 答题方式选择弹窗
      if (this.showAnswerTypeDialog) {
        Stack() {
          // 遮罩层
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.5)')
            .onClick(() => {}) // 阻止点击穿透

          // 弹窗内容
          Column() {
            // 标题
            Text('选择答题方式')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .margin({ bottom: 20 })

            // 答题方式选项
            Column({ space: 16 }) {
              // 文字输入选项
              Row() {
                Column() {
                  Text('📝')
                    .fontSize(24)
                    .margin({ bottom: 8 })
                  
                  Text('文字输入')
                    .fontSize(16)
                    .fontColor('#333333')
                    .fontWeight(FontWeight.Medium)
                  
                  Text('使用键盘输入文字答案')
                    .fontSize(12)
                    .fontColor('#666666')
                    .textAlign(TextAlign.Center)
                }
                .width('100%')
                .padding(16)
                .backgroundColor(this.answerType === 'text' ? '#E3F2FD' : '#F8F9FA')
                .borderRadius(8)
                .border({
                  width: 2,
                  color: this.answerType === 'text' ? '#4A90E2' : '#E0E0E0'
                })
                .onClick(() => this.switchAnswerType('text'))
              }
              .width('100%')

              // 图片上传选项
              Row() {
                Column() {
                  Text('📷')
                    .fontSize(24)
                    .margin({ bottom: 8 })
                  
                  Text('图片上传')
                    .fontSize(16)
                    .fontColor('#333333')
                    .fontWeight(FontWeight.Medium)
                  
                  Text('拍照或选择图片作为答案')
                    .fontSize(12)
                    .fontColor('#666666')
                    .textAlign(TextAlign.Center)
                }
                .width('100%')
                .padding(16)
                .backgroundColor(this.answerType === 'image' ? '#E3F2FD' : '#F8F9FA')
                .borderRadius(8)
                .border({
                  width: 2,
                  color: this.answerType === 'image' ? '#4A90E2' : '#E0E0E0'
                })
                .onClick(() => this.switchAnswerType('image'))
              }
              .width('100%')
            }
            .width('100%')
            .margin({ bottom: 24 })

            // 取消按钮
            Button('取消')
              .width('100%')
              .height(40)
              .fontSize(16)
              .fontColor('#666666')
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
              .onClick(() => {
                this.showAnswerTypeDialog = false;
              })
          }
          .width('85%')
          .padding(24)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .height('100%')
        .zIndex(1000)
      }

      // 答题笔记悬浮按钮
      if (this.questions.length > 0 && !this.showResultDialog && !this.showExitDialog && !this.showAnswerTypeDialog && !this.loading) {
        Button() {
          Column() {
            Text('📝')
              .fontSize(20)
              .margin({ bottom: 2 })
            
            Text('答题\n笔记')
              .fontSize(11)
              .fontColor('#FFFFFF')
              .textAlign(TextAlign.Center)
              .lineHeight(13)
          }
          .alignItems(HorizontalAlign.Center)
        }
        .width(56)
        .height(56)
        .backgroundColor('#FF6B35')
        .borderRadius(28)
        .position({ x: '85%', y: '75%' })
        .shadow({
          radius: 8,
          color: 'rgba(255, 107, 53, 0.3)',
          offsetX: 0,
          offsetY: 4
        })
        .zIndex(500)
        .onClick(() => this.gotoAddErrorNote())
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 判断当前题目是否有答案
  hasCurrentAnswer(): boolean {
    if (this.isCurrentQuestionNeedInput()) {
      // 填空题或简答题：检查输入框是否有内容或是否有上传成功的图片
      const hasTextAnswer = this.inputAnswer.trim() !== '';
      const hasUploadedImages = this.uploadedImageUrls[this.currentQuestionIndex] && 
                               this.uploadedImageUrls[this.currentQuestionIndex].length > 0;
      return hasTextAnswer || hasUploadedImages;
    } else if (this.isCurrentQuestionMultiple()) {
      // 多选题：检查是否选择了选项
      return this.selectedOptions.length > 0;
    } else {
      // 单选题：检查是否选择了选项
      return this.selectedOption !== '';
    }
  }

  // 跳转到新增错题笔记页面
  gotoAddErrorNote() {
    if (this.questions.length === 0 || this.currentQuestionIndex >= this.questions.length) {
      promptAction.showToast({
        message: '当前没有题目可以添加笔记',
        duration: 2000
      });
      return;
    }

    const currentQuestion = this.questions[this.currentQuestionIndex];
    const questionContent = this.getCurrentQuestionContent();
    
    // 获取用户当前答案
    let userAnswer = '';
    if (this.isCurrentQuestionNeedInput()) {
      // 填空题或简答题：使用输入框内容
      userAnswer = this.inputAnswer.trim();
    } else if (this.isCurrentQuestionMultiple()) {
      // 多选题：使用选中的选项
      userAnswer = this.selectedOptions.join(',');
    } else {
      // 单选题：使用选中的选项
      userAnswer = this.selectedOption;
    }

    // 准备路由参数
    const errorNoteParams: ErrorNoteParams = {
      questionId: currentQuestion.questionId,
      questionContent: questionContent,
      questionType: parseInt(currentQuestion.questionType),
      subjectId: 1, // 模拟科目ID
      subjectName: this.subjectName,
      correctAnswer: currentQuestion.answer, // 正确答案
      userAnswer: userAnswer // 用户答案
    };

    console.info('跳转到错题笔记页面，参数：', JSON.stringify(errorNoteParams));

    // 跳转到新增错题笔记页面
    router.pushUrl({
      url: 'pages/AddErrorNoteDialog',
      params: errorNoteParams
    }).catch((error: Error) => {
      console.error('跳转到错题笔记页面失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '页面跳转失败，请重试',
        duration: 2000
      });
    });
  }
} 