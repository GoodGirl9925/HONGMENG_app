// 答题界面
import { QuestionData, QuestionOption } from '../common/QuestionInterfaces';
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';
import { webview } from "@kit.ArkWeb";
import { JSON } from '@kit.ArkTS';


// 定义接收参数的接口
interface ExamParams {
  subjectId: number;
  topicId: number;
  questionType: number;
  questionNum: number;
  questionMethod: number;
  subjectName: string;
  topicName: string;
  questionTypeName: string;
}

// 定义接口返回数据类型
interface QuestionRecordDetail {
  detailId: number;
  recordId: number;
  questionId: number;
  content: string;
  options?: string; // JSON字符串格式的选项
  answer: string;
  analysis: string;
  difficulty: number;
  isImportant: number;
  source: string;
  optionSort: number;
  optionsTxt?: string; // 选项文本版本
  contentTxt?: string; // 题目内容文本版本
}

// 定义接口返回数据的 data 字段类型
interface QuestionRecordData {
  recordId?: number; // 添加记录ID字段，用于后续提交答题结果
  subjectId: number;
  topicId: number;
  questionType: number;
  questionNum: number;
  memberId: number;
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

// 定义题目内容项接口
interface ContentItem {
  index: number;
  type: string;
  content: string;
  width?: string;
  height?: string;
}

// 定义选项对象接口
interface OptionsObject {
  A?: ContentItem[];
  B?: ContentItem[];
  C?: ContentItem[];
  D?: ContentItem[];
}

// 定义解析后的题目接口
interface ParsedQuestion {
  question: string;
  options: string[];
}

// 定义请求参数接口
interface QuestionRecordParams {
  subjectId: number;
  topicId: number;
  questionType: number;
  questionNum: number;
  questionMethod: number;
}

// 定义请求配置接口
interface RequestConfig {
  url: string;
  method: string;
  data: QuestionRecordParams;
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

@Entry
@Component
struct ExamPage {

  controller: webview.WebviewController = new webview.WebviewController();


  // 接收路由参数
  @State params: ExamParams = router.getParams() as ExamParams;

  // 题目数据状态
  @State currentQuestionIndex: number = 0;
  @State totalQuestions: number = 0;
  
  // 用户选择的答案
  @State selectedOption: string = '';
  
  // 是否显示答案
  @State showAnswer: boolean = true;
  
  // 题目数据
  @Prop  questions: QuestionData[] = [];

  // 原始题目数据（用于获取混合内容）
  @State rawQuestions: QuestionRecordDetail[] = [];

  // 记录用户每道题的答案
  @State userAnswers: string[] = [];

  // 是否显示答题完成界面
  @State showResult: boolean = false;

  // AI按钮按下状态
  @State isAIButtonPressed: boolean = false;
  @State aiButtonPressed: boolean = false;
  @State aiButtonScale: number = 1.0;

  @State htmlStr: string = ''
  @Prop  richStrHead: string = '<head><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>'
  
  // 添加新的状态变量用于触发Web组件重新加载
  @State contentKey: number = 0;
  @State answerKey: number = 0;
  @State analysisKey: number = 0;

  // 添加计时相关状态
  @State timer: number = 0;
  @State timerInterval: number = -1;

  @State showWebContent: boolean = true; // 控制Web组件显示状态

  // 添加控制答案显示的状态变量
  @State showAnswerSection: boolean = false; // 控制答案区域显示

  // 定义题型控制数组
  @State questionTypeConfig: QuestionTypeConfig[] = [
    { type: 1, useWeb: false, showInput: false, inputType: 'text' } as QuestionTypeConfig,      // 单选题
    { type: 2, useWeb: true, showInput: false, inputType: 'text' } as QuestionTypeConfig,       // 多选题
    { type: 3, useWeb: true, showInput: false, inputType: 'text' } as QuestionTypeConfig,      // 判断题
    { type: 4, useWeb: true, showInput: false, inputType: 'text' } as QuestionTypeConfig,        // 填空题
    { type: 5, useWeb: true, showInput: false, inputType: 'textarea' } as QuestionTypeConfig     // 简答题
  ];

  // 用户输入答案
  @State userInputAnswer: string = '';

  // 添加答题统计状态


  // 图片预览相关状态
  @State showImagePreview: boolean = false; // 是否显示图片预览弹窗
  @State previewImageUrl: string = ''; // 预览图片的URL

  // 添加收藏状态
  @State isCollected: boolean = false;

  // 记录ID
  @State recordId: number = 0;

  // 控制解析区域的展开/折叠状态
  @State isAnalysisExpanded: boolean = false;

  // 管理记录ID的相关方法
  private extractRecordId(data: QuestionRecordData): number {
    // 尝试多种方式获取记录ID
    let recordId = 0;
    
    // 1. 优先从data根级别获取recordId
    if (data.recordId && data.recordId > 0) {
      recordId = data.recordId;
      console.log('从data.recordId获取记录ID:', recordId);
    }
    // 2. 从第一个题目详情中获取recordId
    else if (data.quesitonRecordDetailVoList && data.quesitonRecordDetailVoList.length > 0) {
      const firstQuestion = data.quesitonRecordDetailVoList[0];
      if (firstQuestion.recordId && firstQuestion.recordId > 0) {
        recordId = firstQuestion.recordId;
        console.log('从题目详情获取记录ID:', recordId);
      }
    }
    
    return recordId;
  }

  private validateRecordId(recordId: number): boolean {
    if (recordId <= 0) {
      console.error('记录ID验证失败，无效的ID值:', recordId);
      return false;
    }
    console.log('记录ID验证通过:', recordId);
    return true;
  }

  // 保存并验证记录ID
  private saveRecordId(data: QuestionRecordData): void {
    this.recordId = this.extractRecordId(data);
    
    if (!this.validateRecordId(this.recordId)) {
      promptAction.showToast({
        message: '记录ID获取异常，可能影响答题结果提交',
        duration: 3000
      });
    } else {
      console.log('成功保存记录ID用于后续答题结果提交:', this.recordId);
    }
  }

  // 添加手动刷新组件的方法
  refresh() {
    this.contentKey++;
    this.answerKey++;
    this.analysisKey++;
  }

  // 解析题目内容JSON字符串
  parseQuestionContent(): ContentItem[] {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      try {
        return JSON.parse(question.content) as ContentItem[];
      } catch (error) {
        console.error('解析题目内容失败:', error);
        // 如果解析失败，使用原始内容作为备选
        return [{
          index: 1,
          type: 'text',
          content: question.content
        }];
      }
    }
    return [];
  }

  // 解析解析内容JSON字符串
  parseAnalysisContent(): ContentItem[] {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      try {
        return JSON.parse(question.analysis) as ContentItem[];
      } catch (error) {
        console.error('解析解析内容失败:', error);
        // 如果解析失败，使用原始内容作为备选
        return [{
          index: 1,
          type: 'text',
          content: question.analysis
        }];
      }
    }
    return [];
  }

  // 打开图片预览
  openImagePreview(imageUrl: string): void {
    this.previewImageUrl = imageUrl;
    this.showImagePreview = true;
  }

  // 关闭图片预览
  closeImagePreview(): void {
    this.showImagePreview = false;
    this.previewImageUrl = '';
  }

  aboutToAppear() {
    // 打印接收到的参数
    console.info('考试页面接收到的参数：', JSON.stringify(this.params));

    // 获取题目数据
    this.fetchQuestionData();
    // 启动计时器
    this.startTimer();
  }

  // 启动计时器
  startTimer(resetTime: boolean = true) {
    if (resetTime) {
      this.timer = 0;
    }
    this.timerInterval = setInterval(() => {
      this.timer++;
    }, 1000);
  }

  // 恢复计时器（不重置时间）
  resumeTimer() {
    if (this.timerInterval === -1) {
      this.timerInterval = setInterval(() => {
        this.timer++;
      }, 1000);
    }
  }

  // 停止计时器
  stopTimer() {
    if (this.timerInterval !== -1) {
      clearInterval(this.timerInterval);
      this.timerInterval = -1;
    }
  }

  // 格式化时间
  formatTime(seconds: number): string {
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    const remainingSeconds = seconds % 60;
    return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${remainingSeconds.toString().padStart(2, '0')}`;
  }

  // 获取题目数据
  async fetchQuestionData() {
    try {
      const params: QuestionRecordParams = {
        subjectId: this.params.subjectId,
        topicId: this.params.topicId,
        questionType: this.params.questionType,
        questionNum: this.params.questionNum,
        questionMethod: this.params.questionMethod
      };

      const result = await RequestAxios.post<QuestionRecordResponse>('/service/question/startMemberStudy', params);

      console.log('题库列表结果===',JSON.stringify(result))
      if (result.code === 200 && result.data) {
        // 保存记录ID用于后续提交答题记录
        this.saveRecordId(result.data);
        
        // 保存原始数据
        this.rawQuestions = result.data.quesitonRecordDetailVoList;
        
        // 转换数据格式
        this.questions = result.data.quesitonRecordDetailVoList.map((item, index): TransformedQuestionData => {
          return {
            id: item.questionId.toString(),
            type: this.getQuestionTypeName(this.params.questionType),
            content: item.content,
            options: this.parseOptionsFromRecord(item),
            correctAnswer: item.answer,
            analysis: item.analysis
          };
        });
        this.totalQuestions = this.questions.length;
        
        console.log(`成功加载 ${this.totalQuestions} 道题目，记录ID: ${this.recordId}`);
        // 调试输出第一道题的选项信息
        if (this.questions.length > 0) {
          console.log('第一道题的选项:', JSON.stringify(this.questions[0].options));
        }
        
        // 初始化当前题目的选择状态
        this.selectedOption = this.getUserAnswer();
      } else {
        console.error('获取题目数据失败：', result.msg);
        promptAction.showToast({
          message: result.msg || '获取题目数据失败',
          duration: 3000
        });
        // 返回上一页
        router.back();
      }
    } catch (error) {
      console.error('请求失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '获取题库失败，请稍后再试',
        duration: 3000
      });
      // 返回上一页
      router.back();
    }
  }

  // 解析题目记录中的选项数据
  private parseOptionsFromRecord(item: QuestionRecordDetail): QuestionOption[] {
    console.log('解析选项数据:', JSON.stringify({ options: item.options, optionsTxt: item.optionsTxt }));
    
    // 优先使用options字段
    if (item.options) {
      return this.parseQuestionOptions(item.content, item.options);
    }
    
    // 备选：使用optionsTxt字段
    if (item.optionsTxt) {
      return this.parseSimpleOptions(item.optionsTxt);
    }
    
    // 最后：生成默认选项
    return this.getDefaultOptions();
  }

  // 解析题目内容，提取选项（参考BlankPracticeQuestions.ets）
  private parseQuestionOptions(content: string, optionsJson: string): QuestionOption[] {
    const options: QuestionOption[] = [];

    try {
      // 解析JSON格式的选项
      const parsedObj = JSON.parse(optionsJson);
      console.log('解析选项JSON:', JSON.stringify(parsedObj));

      // 检查解析结果是否有效
      if (parsedObj && typeof parsedObj === 'object') {
        const optionsObj = parsedObj as OptionsObject;
        
                 // 按照A、B、C、D的顺序提取选项
         if (optionsObj.A && optionsObj.A.length > 0) {
           const optionContent = optionsObj.A.map(item => item.content).join('');
           const option: QuestionOption = { label: 'A', content: optionContent };
           options.push(option);
         }
         if (optionsObj.B && optionsObj.B.length > 0) {
           const optionContent = optionsObj.B.map(item => item.content).join('');
           const option: QuestionOption = { label: 'B', content: optionContent };
           options.push(option);
         }
         if (optionsObj.C && optionsObj.C.length > 0) {
           const optionContent = optionsObj.C.map(item => item.content).join('');
           const option: QuestionOption = { label: 'C', content: optionContent };
           options.push(option);
         }
         if (optionsObj.D && optionsObj.D.length > 0) {
           const optionContent = optionsObj.D.map(item => item.content).join('');
           const option: QuestionOption = { label: 'D', content: optionContent };
           options.push(option);
         }
      }
    } catch (error) {
      console.error('解析选项JSON失败：', error);
    }

    // 如果没有解析到选项，使用默认选项
    if (options.length === 0) {
      return this.getDefaultOptions();
    }

    console.log('解析到的选项:', JSON.stringify(options));
    return options;
  }

  // 解析简单文本选项
  private parseSimpleOptions(optionsTxt: string): QuestionOption[] {
    try {
      // 如果是JSON格式
      if (optionsTxt.trim().startsWith('{') || optionsTxt.trim().startsWith('[')) {
        // 尝试解析为数组格式
        if (optionsTxt.trim().startsWith('[')) {
          const parsedArray = JSON.parse(optionsTxt) as string[];
          if (Array.isArray(parsedArray)) {
            return parsedArray.map((content: string, index: number) => {
              const option: QuestionOption = {
                label: String.fromCharCode(65 + index), // A, B, C, D...
                content: content
              };
              return option;
            });
          }
        }
        
        // 尝试解析为对象格式
        if (optionsTxt.trim().startsWith('{')) {
          const parsedObj = JSON.parse(optionsTxt) as Record<string, string>;
                     if (typeof parsedObj === 'object' && parsedObj !== null) {
             const options: QuestionOption[] = [];
             Object.keys(parsedObj).forEach(key => {
               const option: QuestionOption = {
                 label: key,
                 content: parsedObj[key]
               };
               options.push(option);
             });
             return options;
           }
        }
      }
      
      // 如果是换行分隔的文本
      if (optionsTxt.includes('\n')) {
        const lines = optionsTxt.split('\n').filter(line => line.trim() !== '');
        return lines.map((line, index) => {
          const option: QuestionOption = {
            label: String.fromCharCode(65 + index), // A, B, C, D...
            content: line.trim()
          };
          return option;
        });
      }
      
    } catch (error) {
      console.error('解析简单选项失败:', error);
    }
    
    return this.getDefaultOptions();
  }

  // 获取选项的详细内容（包括文本和图片）
  private getOptionContentItems(optionLabel: string): ContentItem[] {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      
      // 尝试从原始数据中获取选项的混合内容
      const rawQuestion = this.rawQuestions[this.currentQuestionIndex];
      if (rawQuestion && rawQuestion.options) {
        try {
          const optionsObj = JSON.parse(rawQuestion.options) as OptionsObject;
          let optionItems: ContentItem[] | undefined = undefined;
          
          // 使用明确的属性访问而不是索引访问
          switch (optionLabel) {
            case 'A':
              optionItems = optionsObj.A;
              break;
            case 'B':
              optionItems = optionsObj.B;
              break;
            case 'C':
              optionItems = optionsObj.C;
              break;
            case 'D':
              optionItems = optionsObj.D;
              break;
            default:
              break;
          }
          
          if (optionItems && Array.isArray(optionItems)) {
            return optionItems;
          }
        } catch (error) {
          console.error('解析选项混合内容失败:', error);
        }
      }
    }
    return [];
  }

  // 获取默认选项
  private getDefaultOptions(): QuestionOption[] {
    if (this.params.questionType === 3) {
      // 判断题
      const optionA: QuestionOption = { label: 'A', content: '正确' };
      const optionB: QuestionOption = { label: 'B', content: '错误' };
      return [optionA, optionB];
    } else {
      // 单选题和多选题
      const optionA: QuestionOption = { label: 'A', content: '选项A' };
      const optionB: QuestionOption = { label: 'B', content: '选项B' };
      const optionC: QuestionOption = { label: 'C', content: '选项C' };
      const optionD: QuestionOption = { label: 'D', content: '选项D' };
      return [optionA, optionB, optionC, optionD];
    }
  }

  // 获取题目类型名称
  private getQuestionTypeName(type: number): string {
    switch (type) {
      case QuestionType.SINGLE_CHOICE:
        return '单选题';
      case QuestionType.MULTIPLE_CHOICE:
        return '多选题';
      case QuestionType.TRUE_FALSE:
        return '判断题';
      case QuestionType.FILL_BLANK:
        return '填空题';
      default:
        return '未知类型';
    }
  }
  
  // 修改返回方法
  goBack() {
    // 停止计时器
    this.stopTimer();
    
    // 直接返回上一页
      router.back();
  }

  // 获取当前题目的用户答案
  private getUserAnswer(): string {
    return this.userAnswers[this.currentQuestionIndex] || '';
  }
  
  // 选择答案
  selectOption(label: string) {
    // 检查是否已经选择过答案，如果已经选择则不能再次选择
    if (this.hasSelectedAnswer()) {
      promptAction.showToast({
        message: '您已选择过答案，不能重复选择',
        duration: 2000
      });
      return;
    }
    
    this.selectedOption = label;
    // 记录用户答案
    this.userAnswers[this.currentQuestionIndex] = label;
    // 对于单选、多选、判断题，选择答案后提示查看答案
    if (this.params.questionType === 1 || this.params.questionType === 2 || this.params.questionType === 3) {
      promptAction.showToast({
        message: '已选择答案，可以查看正确答案了',
        duration: 1500
      });
    }
  }
  
  // 检查是否已选择答案
  private hasSelectedAnswer(): boolean {
    return this.getUserAnswer() !== '';
  }

  // 显示提示信息
  private showToast(message: string) {
    promptAction.showToast({
      message: message,
      duration: 2000,
      bottom: 200
    });
  }

  // 判断是否显示答案
  private shouldShowAnswer(): boolean {
    // 对于单选题(1)、多选题(2)、判断题(3)，需要用户选择答案后才显示答案
    if (this.params.questionType === 1 || this.params.questionType === 2 || this.params.questionType === 3) {
      return this.hasSelectedAnswer();
    }
    // 其他题型（如填空题）始终显示答案
    return true;
  }

  // 跳转到指定题目
  private gotoQuestion(index: number) {
    this.currentQuestionIndex = index;
    this.selectedOption = this.getUserAnswer();
  }

  // 获取当前题型的配置
  private getCurrentQuestionConfig() {
    return this.questionTypeConfig.find(config => config.type === this.params.questionType) || this.questionTypeConfig[0];
  }

  mode: WebLayoutMode = WebLayoutMode.FIT_CONTENT;
  
  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景渐变
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [
            ['#367cfc', 0.0],
            ['#f5f5f5', 0.3],
            ['#f5f5f5', 1.0]
          ]
        })
      
      // 背景装饰图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(300)
        .position({ x: 0, y: 0 })
        .opacity(0.6)
      
      // 主要内容区域 - 答题区（添加顶部边距为导航栏留出空间）
      Column() {
        Scroll() {
            Column({ space: 20 }) {
            if (this.questions.length > 0) {
              // 题目卡片 - 现代化设计
              Column() {
                // 题目头部
                Row() {
                  // 题目标题
                  Row() {
                    Text(`${String(this.currentQuestionIndex + 1).padStart(2, '0')}.`)
                      .fontSize(18)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#2F77FB')
                      .margin({ right: 8 })
                    
                    Text(this.getQuestionTypeName(this.params.questionType))
                    .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')
                  }
                  .alignItems(VerticalAlign.Center)
                  
                  Blank()
                  
                  // 收藏按钮
                  Button({ type: ButtonType.Circle }) {
                    Image(this.isCollected ? $r('app.media.collected') : $r('app.media.uncollected'))
                      .width(20)
                      .height(20)
                  }
                  .width(36)
                  .height(36)
                  .backgroundColor(this.isCollected ? '#FFE6CC' : '#F5F5F5')
                  .onClick(() => this.toggleCollect())
                }
                .width('100%')
                .padding({ top: 16, bottom: 16 })
                
                // 题目内容（支持文本和图片混合显示）
                if (this.questions.length > 0 && this.questions[this.currentQuestionIndex]) {
                  Column({ space: 12 }) {
                    ForEach(this.parseQuestionContent(), (item: ContentItem, index: number) => {
                      if (item.type === 'text') {
                        // 显示文本内容
                        Text(item.content)
                          .fontSize(16)
                          .fontColor('#333333')
                          .lineHeight(24)
                          .width('100%')
                      } else if (item.type === 'image') {
                        // 显示图片内容
                        Image(item.content)
                                                      .width(item.width ? item.width + 'vp' : '100%')
                            .height(item.height ? item.height + 'vp' : 'auto')
                          .objectFit(ImageFit.Contain)
                          .backgroundColor('#FFFFFF')
                          .borderRadius(8)
                          .alt('题目图片')
                          .border({ width: 1, color: '#E8E8E8' })
                          .onComplete(() => {
                            console.log('题目图片加载成功');
                            // 图片加载完成后显示答案
                            this.onQuestionContentLoaded();
                          })
                          .onError(() => {
                            console.error('题目图片加载失败');
                            // 即使加载失败也显示答案区域
                            this.onQuestionContentLoaded();
                          })
                          .onClick(() => {
                            // 点击图片时打开预览
                            this.openImagePreview(item.content);
                          })
                      }
                    })
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
                  .onAppear(() => {
                    // 如果没有图片，直接显示答案区域
                    const hasImages = this.parseQuestionContent().some(item => item.type === 'image');
                    if (!hasImages) {
                      this.onQuestionContentLoaded();
                    }
                  })
                }
              }
              .width('100%')
              .padding(20)
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
              .margin({ bottom: 16 })
              .shadow({
                radius: 12,
                color: '#1A000000',
                offsetX: 0,
                offsetY: 4
              })

              // 选项区域 - 单选、多选、判断题显示选项
              if (this.questions.length > 0 && this.questions[this.currentQuestionIndex] && 
                  (this.params.questionType === 1 || this.params.questionType === 2 || this.params.questionType === 3)) {
                Column() {
                  Text('请选择答案')
                    .fontSize(17)
                        .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .margin({ bottom: 20 })

                                      Column({ space: 16 }) {
                    ForEach(this.questions[this.currentQuestionIndex].options, (option: QuestionOption, index: number) => {
                      Row() {
                        // 简洁的选项标识
                        Row() {
                          Text(option.label)
                            .fontSize(16)
                            .fontWeight(FontWeight.Medium)
                            .fontColor(this.getUserAnswer() === option.label ? '#FFFFFF' : '#2F77FB')
                        }
                        .width(32)
                        .height(32)
                        .justifyContent(FlexAlign.Center)
                        .backgroundColor(this.getUserAnswer() === option.label ? '#2F77FB' : '#F8F9FF')
                        .borderRadius(8)
                        .border({
                          width: 1.5,
                          color: this.getUserAnswer() === option.label ? '#2F77FB' : '#E1EAFF'
                        })
                        .margin({ right: 16 })

                        // 选项内容
                        Column() {
                          // 渲染选项的混合内容
                          ForEach(this.getOptionContentItems(option.label), (item: ContentItem) => {
                            if (item.type === 'text') {
                              Text(item.content)
                                .fontSize(16)
                                .fontColor('#333333')
                                .lineHeight(24)
                                .width('100%')
                            } else if (item.type === 'image') {
                              Image(item.content)
                                .width(item.width ? item.width + 'vp' : '100%')
                                .height(item.height ? item.height + 'vp' : 'auto')
                                .objectFit(ImageFit.Contain)
                                .backgroundColor('#F8F9FA')
                                .borderRadius(6)
                                .margin({ top: 8 })
                                .alt(`选项${option.label}图片`)
                                .onComplete(() => {
                                  console.log(`选项${option.label}图片加载成功`);
                                })
                                .onError(() => {
                                  console.error(`选项${option.label}图片加载失败`);
                                })
                                .onClick(() => {
                                  console.log(`点击预览选项${option.label}图片: ${item.content}`);
                                })
                            }
                          })
                          
                          // 如果没有解析到混合内容项，显示传统的文本选项
                          if (this.getOptionContentItems(option.label).length === 0) {
                            Text(option.content)
                              .fontSize(16)
                              .fontColor('#333333')
                              .lineHeight(24)
                              .width('100%')
                          }
                        }
                        .alignItems(HorizontalAlign.Start)
                        .layoutWeight(1)
                      }
                      .width('100%')
                      .alignItems(VerticalAlign.Top)
                      .padding(20)
                      .backgroundColor(this.getUserAnswer() === option.label ? '#F8FBFF' : 
                                      (this.hasSelectedAnswer() ? '#F9F9F9' : '#FFFFFF'))
                      .borderRadius(12)
                      .border({
                        width: this.getUserAnswer() === option.label ? 2 : 1,
                        color: this.getUserAnswer() === option.label ? '#2F77FB' : 
                               (this.hasSelectedAnswer() ? '#E0E0E0' : '#E8E8E8')
                      })
                      .opacity(this.hasSelectedAnswer() && this.getUserAnswer() !== option.label ? 0.6 : 1.0)
                      .onClick(() => {
                        // 只有未选择答案时才允许点击
                        if (!this.hasSelectedAnswer()) {
                          this.selectOption(option.label);
                        }
                      })
                      .enabled(!this.hasSelectedAnswer()) // 已选择答案后禁用点击
                    })
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .padding(24)
                .backgroundColor('#FFFFFF')
                .borderRadius(16)
                .margin({ bottom: 16 })
              }
              
              // 选择提示区域 - 对于需要选择的题型显示提示
              if (this.showAnswerSection && !this.shouldShowAnswer() && 
                  (this.params.questionType === 1 || this.params.questionType === 2 || this.params.questionType === 3)) {
                Column() {
                  Row() {
                    Stack() {
                      Circle()
                        .width(36)
                        .height(36)
                        .fill('linear-gradient(135deg, #FFB347 0%, #FF8C00 100%)')
                      
                      Text('💡')
                        .fontSize(18)
                    }
                    .margin({ right: 12 })
                    
                    Column() {
                      Text('温馨提示')
                        .fontSize(16)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#FF8C00')
                        .margin({ bottom: 4 })
                      
                      Text('请先选择您的答案，然后查看正确答案和解析')
                        .fontSize(14)
                        .fontColor('#666666')
                        .lineHeight(20)
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                  }
                      .width('100%')
                  .alignItems(VerticalAlign.Top)
                }
                .width('100%')
                .padding(20)
                .backgroundColor('linear-gradient(135deg, #FFF8E1 0%, #FFECB3 100%)')
                .borderRadius(16)
                .border({ width: 1, color: '#FFD54F' })
                .margin({ bottom: 16 })
                .shadow({
                  radius: 8,
                  color: '#1AFFB347',
                  offsetX: 0,
                  offsetY: 3
                })
              }

              // 答案区域 - 只有在题目渲染完成后且满足显示条件才显示
              if (this.showAnswerSection && this.shouldShowAnswer()) {
                Column() {
                  // 正确答案
                  Column() {

                    // 根据题型配置显示不同的内容
                    if (this.getCurrentQuestionConfig().useWeb) {
                      // 先显示格式化的答案文本
                      if (this.getUserAnswer() === '') {
                        // 用户未选择答案，只显示正确答案
                        Text(`答案${this.questions[this.currentQuestionIndex]?.correctAnswer || ''}`)
                          .fontSize(16)
                          .fontColor('#333333')
                          .width('100%')
                          .margin({ bottom: 12 })
                      } else {
                        // 用户已选择答案，显示正确答案和用户选择
                        Column({ space: 8 }) {
                          Row() {
                            Text(`答案${this.questions[this.currentQuestionIndex]?.correctAnswer || ''}`)
                              .fontSize(16)
                              .fontColor('#333333')
                              .fontWeight(FontWeight.Medium)
                          }
                          .width('100%')
                          
                          Row() {
                            Text(`您选择${this.getUserAnswer()}`)
                              .fontSize(16)
                              .fontColor(this.isUserAnswerCorrect() ? '#4CAF50' : '#F44336')
                              .fontWeight(FontWeight.Medium)
                            
                            if (!this.isUserAnswerCorrect()) {
                              Text(' ❌')
                                .fontSize(16)
                                .margin({ left: 4 })
                            } else {
                              Text(' ✅')
                                .fontSize(16)
                                .margin({ left: 4 })
                            }
                          }
                          .width('100%')
                          .alignItems(VerticalAlign.Center)
                        }
                        .width('100%')
                        .alignItems(HorizontalAlign.Start)
                        .margin({ bottom: 12 })
                      }
                      
                      // 然后显示Web内容（如果有详细解析）
                      if (this.showWebContent && this.questions.length > 0 && this.questions[this.currentQuestionIndex]) {
                        Web({
                          src: this.questions[this.currentQuestionIndex]?.correctAnswer,
                          controller: this.controller
                        })
                          .key(`answer-${this.answerKey}`)
                          .onControllerAttached(() => {
                            if (this.questions[this.currentQuestionIndex]?.correctAnswer) {
                              this.controller.loadData(this.richStrHead + this.questions[this.currentQuestionIndex].correctAnswer, "text/html", "UTF-8", " ", " ")
                            }
                          })
                          .width('100%')
                          .layoutMode(this.mode)
                          .zoomAccess(false)
                      }
                    } else {
                      // 使用富文本显示答案和用户选择
                      if (this.getUserAnswer() === '') {
                        // 用户未选择答案，只显示正确答案
                        Text(`答案${this.questions[this.currentQuestionIndex]?.correctAnswer || ''}`)
                        .fontSize(16)
                        .fontColor('#333333')
                        .width('100%')
                      } else {
                        // 用户已选择答案，显示正确答案和用户选择
                        Column({ space: 8 }) {
                          Row() {
                            Text(`答案${this.questions[this.currentQuestionIndex]?.correctAnswer || ''}`)
                              .fontSize(16)
                              .fontColor('#333333')
                              .fontWeight(FontWeight.Medium)
                          }
                          .width('100%')
                          
                          Row() {
                            Text(`您选择${this.getUserAnswer()}`)
                              .fontSize(16)
                              .fontColor(this.isUserAnswerCorrect() ? '#4CAF50' : '#F44336')
                              .fontWeight(FontWeight.Medium)
                            
                            if (!this.isUserAnswerCorrect()) {
                              Text(' ❌')
                                .fontSize(16)
                                .margin({ left: 4 })
                            } else {
                              Text(' ✅')
                                .fontSize(16)
                                .margin({ left: 4 })
                            }
                          }
                          .width('100%')
                          .alignItems(VerticalAlign.Center)
                        }
                        .width('100%')
                        .alignItems(HorizontalAlign.Start)
                      }
                    }

                    // 如果需要显示输入框
                    if (this.getCurrentQuestionConfig().showInput) {
                      if (this.getCurrentQuestionConfig().inputType === 'textarea') {
                        TextArea({ text: this.userInputAnswer })
                          .width('100%')
                          .height(120)
                          .margin({ top: 16 })
                          .backgroundColor('#F5F5F5')
                          .borderRadius(8)
                          .onChange((value: string) => {
                            this.userInputAnswer = value;
                          })
                      } else {
                        TextInput({ text: this.userInputAnswer })
                          .width('100%')
                          .height(40)
                          .margin({ top: 16 })
                          .backgroundColor('#F5F5F5')
                          .borderRadius(8)
                          .onChange((value: string) => {
                            this.userInputAnswer = value;
                          })
                      }
                    }
                    }
                    .width('100%')
                    .margin({ bottom: 12 })
                    
                    // 答案解析标题 - 可点击折叠
                    Row() {
                      Stack() {
                        Circle()
                          .width(32)
                          .height(32)
                          .fill('linear-gradient(135deg, #2F77FB 0%, #4A90E2 100%)')
                        
                        Text('📖')
                          .fontSize(14)
                      }
                      .margin({ right: 12 })
                      
                      Column() {
                    Text('答案解析')
                          .fontSize(17)
                          .fontWeight(FontWeight.Bold)
                      .fontColor('#2F77FB')
                        
                        if (!this.isAnalysisExpanded) {
                          Text('点击展开查看详细解析')
                            .fontSize(12)
                            .fontColor('#999999')
                            .margin({ top: 2 })
                        }
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                      
                      // 折叠/展开图标
                      Stack() {
                        Circle()
                          .width(28)
                          .height(28)
                          .fill(this.isAnalysisExpanded ? '#F0F8FF' : '#F5F5F5')
                          .border({
                            width: 1,
                            color: this.isAnalysisExpanded ? '#2F77FB' : '#E0E6ED'
                          })
                        
                        Text(this.isAnalysisExpanded ? '▲' : '▼')
                          .fontSize(12)
                          .fontColor(this.isAnalysisExpanded ? '#2F77FB' : '#999999')
                          .animation({
                            duration: 300,
                            curve: Curve.EaseInOut
                          })
                      }
                    }
                      .width('100%')
                    .margin({ bottom: this.isAnalysisExpanded ? 16 : 0 })
                    .alignItems(VerticalAlign.Center)
                    .padding({ top: 12, bottom: 12, left: 8, right: 8 })
                    .backgroundColor('rgba(47, 119, 251, 0.02)')
                    .borderRadius(8)
                    .border({
                      width: 1,
                      color: 'rgba(47, 119, 251, 0.1)'
                    })
                    .onClick(() => {
                      // 切换折叠状态
                      this.toggleAnalysisExpanded();
                    })
                    
                    // 答案解析内容 - 可折叠显示（支持文本和图片混合显示）
                    if (this.isAnalysisExpanded && this.questions.length > 0 && this.questions[this.currentQuestionIndex]) {
                    Column({ space: 12 }) {
                      ForEach(this.parseAnalysisContent(), (item: ContentItem, index: number) => {
                        if (item.type === 'text') {
                          // 显示文本内容
                          Text(item.content)
                            .fontSize(14)
                            .fontColor('#666666')
                            .lineHeight(20)
                            .width('100%')
                        } else if (item.type === 'image') {
                          // 显示图片内容
                          Image(item.content)
                              .width(item.width ? item.width + 'vp' : '100%')
                              .height(item.height ? item.height + 'vp' : 'auto')
                            .objectFit(ImageFit.Contain)
                            .backgroundColor('#FFFFFF')
                            .borderRadius(8)
                            .alt('解析图片')
                            .border({ width: 1, color: '#E8E8E8' })
                            .onComplete(() => {
                              console.log('解析图片加载成功');
                            })
                            .onError(() => {
                              console.error('解析图片加载失败');
                            })
                            .onClick(() => {
                              // 点击图片时打开预览
                              this.openImagePreview(item.content);
                            })
                        }
                      })
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Start)
                      .animation({
                        duration: 300,
                        curve: Curve.EaseInOut
                      })
                  }
                  }
                  .width('100%')
                  .padding(20)
                  .backgroundColor('#FFFFFF')
                  .borderRadius(16)
                  .margin({ bottom: 24 })
                  .shadow({
                    radius: 12,
                    color: '#1A000000',
                    offsetX: 0,
                    offsetY: 4
                  })
                }
              }
          }
          .width('92%')
          .margin({ top: 6, bottom: 16 })
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .margin({ top: 150, bottom: 46 }) // 增加顶部边距，为进度展示区域留出更多空间

        // 底部导航按钮
        Row() {
          // 上一题按钮
          Button({ type: ButtonType.Normal }) {
            Row() {
              Text('上一题')
                .fontSize(15)
                .fontColor('#FFFFFF')
            }
          }
          .borderRadius(20)
          .width('42%')
          .height(45)
          .margin({left:15})
          .enabled(this.currentQuestionIndex > 0)
          .opacity(this.currentQuestionIndex > 0 ? 1.0 : 0.5)
          .linearGradient({
            angle: 90,
            colors: [
              ['#57a9ff', 0],
              ['#487af1', 1]
            ]
          })
          .onClick(() => this.gotoPreviousQuestion())
          
          // 下一题/完成按钮
          if (this.currentQuestionIndex === this.totalQuestions - 1) {
            // 完成按钮
            Button({ type: ButtonType.Normal }) {
              Row() {
                Text('完成')
                  .fontSize(15)
                  .fontColor('#FFFFFF')
              }
            }
            .borderRadius(20)
            .width('42%')
            .height(45)
            .margin({right:15})
           
          
            .linearGradient({
              angle: 90,
              colors: [
                ['#57a9ff', 0],
                ['#487af1', 1]
              ]
            })
            .onClick(() => this.showCompletionDialog())
          } else {
          // 下一题按钮
          Button({ type: ButtonType.Normal }) {
            Row() {
              Text('下一题')
                .fontSize(15)
                  .fontColor('#FFFFFF')
            }
          }
          .borderRadius(20)
          .width('42%')
          .height(45)
          .margin({right:15})
            .enabled(this.currentQuestionIndex < this.totalQuestions - 1)
            .opacity(this.currentQuestionIndex < this.totalQuestions - 1 ? 1.0 : 0.5)
          .linearGradient({
              angle: 90,
            colors: [
              ['#57a9ff', 0],
              ['#487af1', 1]
            ]
          })
            .onClick(() => this.gotoNextQuestion())
            }
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .padding({ top: 10, bottom: 20 })
        .backgroundColor('#FFFFFF')
        .position({ y: '100%' })
        .translate({ y: -40 })
      }
      .width('100%')
      .height('100%')
      
      // 固定在顶部的导航栏 - 现代化设计
      Row() {
        Button({ type: ButtonType.Circle }) {
        Image($rawfile('left_icon.png'))
            .width(16)
            .height(16)
          .fillColor('#FFFFFF')
        }
        .width(40)
        .height(40)
        .backgroundColor('rgba(255, 255, 255, 0.15)')
        .backdropBlur(10)
        .border({ width: 1, color: 'rgba(255, 255, 255, 0.2)' })
          .onClick(() => this.goBack())
        
        Blank()
        
        Column() {
          Text(this.params.subjectName || '学习模式')
          .fontSize(18)
            .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
            .textShadow({ radius: 2, color: 'rgba(0, 0, 0, 0.3)', offsetX: 0, offsetY: 1 })
          
          if (this.questions.length > 0) {
            Text(`第${this.currentQuestionIndex + 1}题 / 共${this.totalQuestions}题`)
              .fontSize(12)
              .fontColor('rgba(255, 255, 255, 0.8)')
              .margin({ top: 2 })
          }
        }
        .alignItems(HorizontalAlign.Center)
          
        Blank()
      }
      .width('100%')
      .height(64)
      .padding({ left: 20, right: 20, top: 10, bottom: 10 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .backgroundColor('transparent')
      .position({ x: 0, y: 0 })
      .zIndex(999)

      // 答题进度展示区域
      Column() {
        // 进度条和题目进度
        Column() {
          // 题目进度文字
          Row() {
            Text(`第 ${this.currentQuestionIndex + 1} 题 / 共 ${this.totalQuestions} 题`)
              .fontSize(14)
              .fontColor('#333333')
              .fontWeight(FontWeight.Medium)
            
            Blank()
            
            Text(`${this.totalQuestions > 0 ? Math.round(((this.currentQuestionIndex + 1) / this.totalQuestions) * 100) : 0}%`)
              .fontSize(14)
              .fontColor('#2F77FB')
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .margin({ bottom: 8 })
          
          // 进度条
          Progress({
            value: this.currentQuestionIndex + 1,
            total: this.totalQuestions,
            type: ProgressType.Linear
          })
            .width('100%')
            .height(4)
            .color('#2F77FB')
            .backgroundColor('#E6F0FF')
            .margin({ bottom: 12 })
            
            // 用时统计
            Row() {
              Text('⏱️')
                .fontSize(12)
              Text(`用时: ${this.formatTime(this.timer)}`)
                .fontSize(12)
                .fontColor('#FF9500')
                .margin({ left: 4 })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .padding({ top: 12, bottom: 12, left: 16, right: 16 })
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .margin({ bottom: 16 })
        .shadow({
          radius: 12,
          color: '#1A000000',
          offsetX: 0,
          offsetY: 4
        })
      }
      .width('100%')
      .padding({ left: '4%', right: '4%', top: 8 })
      .position({ x: 0, y: 64 }) // 位于导航栏下方
      .zIndex(998) // 确保在导航栏下方但在内容上方
      
      // AI智能助手悬浮按钮 - 右下角
      Stack() {
        // 外层光晕脉动效果
        Circle()
          .width(this.aiButtonPressed ? 72 : 68)
          .height(this.aiButtonPressed ? 72 : 68)
          .fill('#4080FF')
          .opacity(this.aiButtonPressed ? 0.1 : 0.15)
          .blur(6)
          .animation({
            duration: 1500,
            iterations: -1,
            playMode: PlayMode.Alternate,
            curve: Curve.EaseInOut
          })

        // 中间层渐变背景
        Circle()
          .width(60)
          .height(60)
          .fill('linear-gradient(135deg, rgba(64, 128, 255, 0.3) 0%, rgba(47, 119, 251, 0.3) 100%)')
          .blur(2)

        // 按钮主体
        Button() {
          Stack() {
            // 背景层
            Circle()
              .width(56)
              .height(56)
              .fill('linear-gradient(135deg, #4080FF 0%, #2F77FB 100%)')

            // 内容层
            Column() {
              // AI图标
              Image($rawfile('aiLogo.png'))
                .width(24)
                .height(24)
                .objectFit(ImageFit.Contain)
                .fillColor('#FFFFFF')
                .margin({ bottom: 1 })

              // AI文字标识
              Text('AI助手')
                .fontSize(8)
                .fontColor('#FFFFFF')
                .fontWeight(FontWeight.Bold)
                .letterSpacing(0.3)
                .opacity(0.9)
            }
            .alignItems(HorizontalAlign.Center)
            .justifyContent(FlexAlign.Center)
          }
        }
        .width(56)
        .height(56)
        .backgroundColor(Color.Transparent)
        .borderRadius(28)
        .border({
          width: 2,
          color: 'rgba(255, 255, 255, 0.8)'
        })
        .shadow({
          radius: this.aiButtonPressed ? 8 : 15,
          color: this.aiButtonPressed ? 'rgba(64, 128, 255, 0.3)' : 'rgba(64, 128, 255, 0.6)',
          offsetX: 0,
          offsetY: this.aiButtonPressed ? 3 : 8
        })
        .scale({ x: this.aiButtonScale, y: this.aiButtonScale })
        .onClick(() => this.onAiAssistantClick())
        .animation({
          duration: 200,
          curve: Curve.EaseOut
        })

        // 装饰性光点
        Circle()
          .width(4)
          .height(4)
          .fill('#FFFFFF')
          .opacity(0.8)
          .position({ x: 44, y: 12 })
          .animation({
            duration: 3000,
            iterations: -1,
            playMode: PlayMode.Alternate,
            curve: Curve.EaseInOut
          })
      }
      .width(68)
      .height(68)
      .position({
        x: '100%',
        y: '100%'
      })
      .translate({
        x: -84,  // 距离右边20px（考虑新的尺寸）
        y: -168  // 距离底部100vp
      })
      .zIndex(1000)
    }
    .bindContentCover(this.showImagePreview, this.imagePreviewBuilder(), ModalTransition.DEFAULT)
  }

  // 图片预览弹窗构建器
  @Builder
  imagePreviewBuilder() {
    Stack() {
      // 黑色背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.8)')

      // 预览图片
      if (this.previewImageUrl) {
        Column() {
          // 关闭按钮
          Row() {
            Blank()
            Button('✕')
              .fontSize(20)
              .fontColor('#FFFFFF')
              .backgroundColor('rgba(0, 0, 0, 0.5)')
              .borderRadius(20)
              .width(40)
              .height(40)
              .margin({ top: 50, right: 20 })
              .onClick(() => {
                this.closeImagePreview();
              })
          }
          .width('100%')

          Blank()

          // 预览图片
          Image(this.previewImageUrl)
            .width('90%')
            .height('70%')
            .objectFit(ImageFit.Contain)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .alt('图片预览')
            .onComplete(() => {
              console.log('预览图片加载成功');
            })
            .onError(() => {
              console.error('预览图片加载失败');
            })
            .onClick(() => {
              // 阻止事件冒泡，避免点击图片时关闭预览
            })

          Blank()

          // 提示文字
          Text('点击空白处关闭')
            .fontSize(14)
            .fontColor('#FFFFFF')
            .opacity(0.7)
            .margin({ bottom: 30 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
    }
    .width('100%')
    .height('100%')
    .onClick(() => {
      // 点击整个Stack区域关闭预览
      this.closeImagePreview();
    })
  }
  
  // 题目内容渲染完成的回调
  private onQuestionContentLoaded() {
    // 延迟显示答案区域，确保题目内容完全渲染
    setTimeout(() => {
      this.showAnswerSection = true;
    }, 500);
  }

  // 重置答案显示状态
  private resetAnswerDisplay() {
    this.showAnswerSection = false;
  }

  // 切换解析折叠状态
  private toggleAnalysisExpanded() {
    this.isAnalysisExpanded = !this.isAnalysisExpanded;
    console.info(`解析区域${this.isAnalysisExpanded ? '展开' : '折叠'}`);
  }

  // 判断用户答案是否正确
  private isUserAnswerCorrect(): boolean {
    if (!this.questions.length || !this.questions[this.currentQuestionIndex]) {
      return false;
    }
    const correctAnswer = this.questions[this.currentQuestionIndex].correctAnswer;
    const userAnswer = this.getUserAnswer();
    return correctAnswer === userAnswer;
  }

  // 获取答案显示文本
  private getAnswerDisplayText(): string {
    if (!this.questions.length || !this.questions[this.currentQuestionIndex]) {
      return '';
    }
    const correctAnswer = this.questions[this.currentQuestionIndex].correctAnswer;
    const userAnswer = this.getUserAnswer();
    
    if (userAnswer === '') {
      return `答案${correctAnswer}`;
    } else {
      return `答案${correctAnswer} 您选择${userAnswer}`;
    }
  }

  // AI助手按钮点击事件
  private openAIAssistant(): void {
    console.info('AI助手按钮被点击');
    
    try {
      // 获取当前题目信息
      if (this.questions.length > 0 && this.currentQuestionIndex < this.questions.length) {
        const currentQuestion = this.questions[this.currentQuestionIndex];
        
        // 构建题目内容字符串
        let questionContent = `题目: ${currentQuestion.content}\n`;
        
        // 添加选项信息
        if (currentQuestion.options && currentQuestion.options.length > 0) {
          questionContent += '选项:\n';
          currentQuestion.options.forEach((option: QuestionOption) => {
            questionContent += `${option.label}. ${option.content}\n`;
          });
        }
        
        // 添加正确答案
        questionContent += `正确答案: ${currentQuestion.correctAnswer}\n`;
        
        // 添加学生答案
        const userAnswer = this.getUserAnswer();
        questionContent += `学生答案: ${userAnswer || '未答'}`;
        
        console.info('传递给AI的题目信息:', questionContent);
        
        // 跳转到AI聊天页面并传递题目信息
        router.pushUrl({
          url: 'pages/chatAi',
          params: {
            questionData: questionContent
          }
        }).then(() => {
          console.log('跳转到AI聊天页面成功');
        }).catch((error: Error) => {
          console.error('跳转到AI聊天页面失败:', error);
          promptAction.showToast({
            message: '跳转失败，请重试',
            duration: 2000
          });
        });
      } else {
        // 如果没有当前题目，仍然跳转到AI页面但不传递参数
        router.pushUrl({
          url: 'pages/chatAi'
        }).then(() => {
          console.log('跳转到AI聊天页面成功（无题目数据）');
        }).catch((error: Error) => {
          console.error('跳转到AI聊天页面失败:', error);
          promptAction.showToast({
            message: '跳转失败，请重试',
            duration: 2000
          });
        });
      }
    } catch (error) {
      console.error('AI助手按钮点击异常:', error);
      promptAction.showToast({
        message: '功能暂时不可用',
        duration: 2000
      });
    }
  }

  // AI助手按钮点击处理
  private onAiAssistantClick() {
    // 按钮点击动画效果
    this.aiButtonPressed = true;
    this.aiButtonScale = 0.9;
    
    setTimeout(() => {
      this.aiButtonPressed = false;
      this.aiButtonScale = 1.0;
    }, 200);
    
    // 调用原有的AI助手功能
    this.openAIAssistant();
  }

  // 修改跳转题目的方法，重置收藏状态
  gotoNextQuestion() {
    // 检查当前题型是否需要输入答案
    const currentConfig = this.getCurrentQuestionConfig();
    if (currentConfig.showInput && this.userInputAnswer.trim() === '') {
      promptAction.showToast({
        message: '请先输入答案再进入下一题',
        duration: 2000
      });
      return;
    }
    
    // 保存当前输入答案
    if (currentConfig.showInput && this.userInputAnswer.trim() !== '') {
      this.userAnswers[this.currentQuestionIndex] = this.userInputAnswer.trim();
    }
    

    
    if (this.currentQuestionIndex < this.totalQuestions - 1) {
      this.showWebContent = false;
      this.resetAnswerDisplay(); // 重置答案显示状态
      this.isCollected = false; // 重置收藏状态
      this.isAnalysisExpanded = false; // 重置解析折叠状态
      
      setTimeout(() => {
        this.currentQuestionIndex++;
        this.userInputAnswer = ''; // 重置输入框
        this.selectedOption = this.getUserAnswer(); // 设置当前题目的选择状态
        this.showWebContent = true;
        // 只有在题目数据有效时才刷新控制器
        if (this.questions.length > 0 && this.questions[this.currentQuestionIndex]) {
          this.controller.refresh();
        }
      }, 1000);
    }
  }

  gotoPreviousQuestion() {
    if (this.currentQuestionIndex > 0) {
      
      this.showWebContent = false;
      this.resetAnswerDisplay(); // 重置答案显示状态
      this.isCollected = false; // 重置收藏状态
      this.isAnalysisExpanded = false; // 重置解析折叠状态
      
      setTimeout(() => {
        this.currentQuestionIndex--;
        this.userInputAnswer = ''; // 重置输入框
        this.selectedOption = this.getUserAnswer(); // 设置当前题目的选择状态
        this.showWebContent = true;
        // 只有在题目数据有效时才刷新控制器
        if (this.questions.length > 0 && this.questions[this.currentQuestionIndex]) {
          this.controller.refresh();
        }
      }, 1000);
    }
  }
  
  aboutToDisappear() {
    // 组件销毁时确保计时器被清理
    this.stopTimer();
  }



  // 显示完成弹窗
  private showCompletionDialog() {
    AlertDialog.show({
      title: '🎉 答题完成',
      message: `🕐 学习时长：${this.formatTime(this.timer)}\n\n恭喜您完成所有题目！`,
      confirm: {
        value: '确定',
        action: () => {
          // 提交答题记录
          this.submitRecord();
        }
      },
    });
  }

  // 收藏/取消收藏方法
  private async toggleCollect() {
    try {
      // 检查题目数据是否有效
      if (!this.questions.length || !this.questions[this.currentQuestionIndex]) {
        promptAction.showToast({
          message: '题目数据无效，无法收藏',
          duration: 2000
        });
        return;
      }

      const params: CollectParams = {
        collectType: 1,
        sourceId: parseInt(this.questions[this.currentQuestionIndex].id)
      };

      const result = await RequestAxios.post<CollectResponse>('/service/collect', params);
      
      if (result.code === 200) {
        this.isCollected = !this.isCollected;
        promptAction.showToast({
          message: this.isCollected ? '收藏成功' : '已取消收藏',
          duration: 2000
        });
      } else {
        promptAction.showToast({
          message: result.msg || '操作失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('收藏操作失败:', error);
      promptAction.showToast({
        message: '操作失败，请重试',
        duration: 2000
      });
    }
  }

  // 提交答题记录
  private async submitRecord() {
    try {
      // 验证记录ID是否有效
      if (this.recordId <= 0) {
        console.error('提交失败：记录ID无效', this.recordId);
        promptAction.showToast({
          message: '记录ID无效，无法提交答题结果',
          duration: 3000
        });
        return;
      }
      
      // 停止计时器
      this.stopTimer();
      
      // 构建提交的答题详情列表
      const detailList: QuestionRecordDetailSubmit[] = [];
      let answeredCount = 0; // 统计已答题数量
      
      // 遍历所有题目，获取用户答案
      this.questions.forEach((question, index) => {
        const userAnswer = this.userAnswers[index] || '';
        if (userAnswer !== '') {
          answeredCount++;
        }
        
        detailList.push({
          questionId: parseInt(question.id),
          userAnswer: userAnswer // 如果没有答案，使用空字符串
        });
      });
      
      // 构建提交参数
      const params: SubmitRecordParams = {
        recordId: this.recordId,
        answerTime: this.timer, // 答题用时（秒）
        memberId: 0, // 默认值，根据实际情况可能需要从用户信息中获取
        quesitonRecordDetailVoList: detailList
      };
      
      console.info('提交答题记录参数:', JSON.stringify(params));
      console.info(`提交统计: 总题数 ${this.questions.length}, 已答题数 ${answeredCount}, 用时 ${this.formatTime(this.timer)}`);
      
      // 调用接口提交答题记录
      const result = await RequestAxios.put<SubmitRecordResponse>('/service/record', params);

      console.log('提交答题记录返回值==',JSON.stringify(result))
      if (result.code === 200) {
        promptAction.showToast({
          message: `提交成功！`,
          duration: 3000
        });
        
        // 延迟返回，让用户看到成功提示
        setTimeout(() => {
          router.back();
        }, 1500);
      } else {
        console.error('提交答题记录失败:', result.msg);
        promptAction.showToast({
          message: result.msg || '提交失败，请重试',
          duration: 3000
        });
      }
    } catch (error) {
      console.error('提交答题记录异常:', error);
      promptAction.showToast({
        message: '网络异常，提交失败，请检查网络连接后重试',
        duration: 3000
      });
    }
  }
} 