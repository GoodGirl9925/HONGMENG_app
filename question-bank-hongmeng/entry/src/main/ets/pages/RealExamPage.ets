// 真题练习答题界面
import { QuestionData, QuestionOption } from '../common/QuestionInterfaces';
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';
import { webview } from "@kit.ArkWeb";
import { JSON } from '@kit.ArkTS';

// 定义接收参数的接口（真题练习专用）
interface RealExamParams {
  subjectId: number;
  topicId:number;
  subjectName: string;
  questionType: number;
  questionTypeName: string;
  questionNum: number;
}

// 定义接口返回数据类型
interface QuestionRecordDetail {
  detailId: number;
  recordId: number;
  questionId: number;
  content: string;
  answer: string;
  analysis: string;
  difficulty: number;
  isImportant: number;
  source: string;
  optionSort: number;
}

// 定义接口返回数据的 data 字段类型
interface QuestionRecordData {
  recordId?: number; // 添加记录ID字段，用于后续提交答题结果
  subjectId: number;
  topicId:number;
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

// 定义请求参数接口（真题练习专用）
interface RealExamRecordParams {
  subjectId: number;
  questionType: number;
  topicId:number;
  questionNum: number;
  questionMethod: number; // 真题练习固定为某种模式
}

// 定义请求配置接口
interface RequestConfig {
  url: string;
  method: string;
  data: RealExamRecordParams;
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
struct RealExamPage {

  controller: webview.WebviewController = new webview.WebviewController();

  // 接收路由参数（真题练习专用）
  @State params: RealExamParams = router.getParams() as RealExamParams;

  // 题目数据状态
  @State currentQuestionIndex: number = 0;
  @State totalQuestions: number = 0;
  
  // 用户选择的答案
  @State selectedOption: string = '';
  
  // 是否显示答案
  @State showAnswer: boolean = false;
  
  // 题目数据
  @Prop  questions: QuestionData[] = [];

  // 记录用户每道题的答案
  @State userAnswers: string[] = [];

  // 是否显示答题完成界面
  @State showResult: boolean = false;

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

  // 定义题型控制数组
  @State questionTypeConfig: QuestionTypeConfig[] = [
    { type: 1, useWeb: false, showInput: true, inputType: 'text' } as QuestionTypeConfig,      // 单选题
    { type: 2, useWeb: true, showInput: true, inputType: 'text' } as QuestionTypeConfig,       // 多选题
    { type: 3, useWeb: true, showInput: true, inputType: 'text' } as QuestionTypeConfig,      // 判断题
    { type: 4, useWeb: true, showInput: true, inputType: 'text' } as QuestionTypeConfig,        // 填空题
    { type: 5, useWeb: true, showInput: true, inputType: 'textarea' } as QuestionTypeConfig     // 简答题
  ];

  // 用户输入答案
  @State userInputAnswer: string = '';

  // 添加答题统计状态
  @State answeredCount: number = 0;  // 已答题数量

  // 添加收藏状态
  @State isCollected: boolean = false;

  // 记录ID
  @State recordId: number = 0;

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

  aboutToAppear() {
    // 打印接收到的参数
    console.info('真题练习页面接收到的参数：', JSON.stringify(this.params));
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

  // 获取题目数据（真题练习专用接口）
  async fetchQuestionData() {
    try {
      const params: RealExamRecordParams = {
        subjectId: this.params.subjectId,
        topicId: this.params.topicId,
        questionType: this.params.questionType,
        questionNum: this.params.questionNum,
        questionMethod: 2 // 真题练习模式，固定为1
      };

      // 真题练习可能使用不同的接口地址
      const result = await RequestAxios.post<QuestionRecordResponse>('/service/record', params);

      console.log('真题练习题库列表结果===', JSON.stringify(result))
      if (result.code === 200 && result.data) {
        // 保存记录ID用于后续提交答题记录
        this.saveRecordId(result.data);
        
        // 转换数据格式
        this.questions = result.data.quesitonRecordDetailVoList.map((item, index): TransformedQuestionData => {
          return {
            id: item.questionId.toString(),
            type: this.getQuestionTypeName(this.params.questionType),
            content: item.content,
            options: this.parseOptions(item.answer),
            correctAnswer: item.answer,
            analysis: item.analysis
          };
        });
        this.totalQuestions = this.questions.length;
        
        console.log(`成功加载 ${this.totalQuestions} 道真题练习题目，记录ID: ${this.recordId}`);
        
        // 初始化用户答案数组
        this.userAnswers = new Array(this.totalQuestions).fill('');
      } else {
        console.error('获取真题练习题目数据失败：', result.msg);
        promptAction.showToast({
          message: result.msg || '获取真题练习题目数据失败',
          duration: 3000
        });
        // 返回上一页
        router.back();
      }
    } catch (error) {
      console.error('真题练习请求失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '获取题库失败，请稍后再试',
        duration: 3000
      });
      // 返回上一页
      router.back();
    }
  }

  // 解析选项
  private parseOptions(answer: string): QuestionOption[] {
    // 这里需要根据实际的答案格式进行解析
    // 示例实现，实际使用时需要根据真实数据格式调整
    return [
      { label: 'A', content: '选项A' },
      { label: 'B', content: '选项B' },
      { label: 'C', content: '选项C' },
      { label: 'D', content: '选项D' }
    ];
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
    
    // 统计答题情况
    const answeredCount = this.userAnswers.filter(answer => answer !== '').length;
    const unansweredCount = this.totalQuestions - answeredCount;
    
    // 如果所有题目都已完成，直接返回
    if (answeredCount === this.totalQuestions) {
      console.info(`真题练习用时：${this.formatTime(this.timer)}`);
      router.back();
      return;
    }
    
    // 如果有未完成的题目，显示提示弹窗
    AlertDialog.show({
      title: '📊 真题练习进度统计',
      message: `🕐 练习时长：${this.formatTime(this.timer)}\n\n✅ 已完成：${answeredCount} 题\n❌ 未完成：${unansweredCount} 题\n\n💡 您还有 ${unansweredCount} 道真题未完成\n现在提交将保存当前练习进度\n\n是否要提交当前答题记录并退出练习？`,
      primaryButton: {
        value: '💾 提交并退出',
        action: () => {
          // 提交答题记录并退出
          this.submitRecord();
        }
      },
      secondaryButton: {
        value: '📝 继续练习',
        action: () => {
          // 恢复计时器，继续答题（不重置时间）
          this.resumeTimer();
        }
      }
    });
  }

  // 获取当前题目的用户答案
  private getUserAnswer(): string {
    return this.userAnswers[this.currentQuestionIndex] || '';
  }
  
  // 选择答案
  selectOption(label: string) {
    this.selectedOption = label;
    // 记录用户答案
    this.userAnswers[this.currentQuestionIndex] = label;
    // 更新已答题数量
    this.updateAnsweredCount();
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
    // 检查用户是否已经输入了答案
    const currentConfig = this.getCurrentQuestionConfig();
    
    // 如果当前题型需要输入答案，检查是否已输入
    if (currentConfig.showInput) {
      return this.userInputAnswer.trim() !== '';
    }
    
    // 如果是选择题，检查是否已选择答案
    const currentAnswer = this.userAnswers[this.currentQuestionIndex];
    return Boolean(currentAnswer && currentAnswer !== '');
  }

  // 切换答案显示状态
  private toggleAnswerVisibility() {
    if (this.shouldShowAnswer()) {
      this.showAnswer = !this.showAnswer;
    } else {
      promptAction.showToast({
        message: '请先输入答案后再查看解析',
        duration: 2000
      });
    }
  }

  // 跳转到指定题目
  private gotoQuestion(index: number) {
    this.currentQuestionIndex = index;
    this.selectedOption = this.getUserAnswer();
    this.showAnswer = false; // 重置答案显示状态
    // 根据题目加载对应的用户输入答案
    if (this.getCurrentQuestionConfig().showInput) {
      this.userInputAnswer = this.userAnswers[index] || '';
    }
  }

  // 获取当前题型的配置
  private getCurrentQuestionConfig() {
    return this.questionTypeConfig.find(config => config.type === this.params.questionType) || this.questionTypeConfig[0];
  }

  mode: WebLayoutMode = WebLayoutMode.FIT_CONTENT;
  
  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景颜色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#f5f5f5')
      
      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(600)
        .position({ x: 0, y: 0 })
      
      // 主要内容区域 - 答题区（添加顶部边距为导航栏留出空间）
      Column() {
        Scroll() {
          Column({ space: 16 }) {
            if (this.questions.length > 0) {
              // 题目卡片
              Column() {
                // 题目头部
                Row() {
                  // 时间计时
                  Text(this.formatTime(this.timer))
                    .fontSize(16)
                    .fontColor('#666666')
                  
                  Blank()
                  
                  // 题目进度
                  Text(`${this.currentQuestionIndex + 1}/${this.totalQuestions}`)
                    .fontSize(16)
                    .fontColor('#666666')
                    .margin({ left: 16, right: 16 })
                  
                  // 收藏按钮
                  Button({ type: ButtonType.Circle }) {
                    Image(this.isCollected ? $r('app.media.collected') : $r('app.media.uncollected'))
                      .width(24)
                      .height(24)
                  }
                  .width(40)
                  .height(40)
                  .backgroundColor('transparent')
                  .onClick(() => this.toggleCollect())
                }
                .width('100%')
                .padding({ top: 10, bottom: 10 })
                
                // 题目内容
                if (this.showWebContent && this.questions.length > 0 && this.questions[this.currentQuestionIndex]) {
                  Web({
                    src: this.questions[this.currentQuestionIndex]?.content,
                    controller: this.controller
                  })
                    .key(`content-${this.contentKey}`)
                    .onControllerAttached(() => {
                      if (this.questions[this.currentQuestionIndex]?.content) {
                        this.controller.loadData(this.richStrHead + this.questions[this.currentQuestionIndex].content, "text/html", "UTF-8", " ", " ")
                      }
                    })
                    .layoutMode(this.mode)
                    .width('100%')
                    .height('100%')
                    .zoomAccess(false)
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .margin({ bottom: 10 })
              
              // 答案区域
              Column() {
                // 查看答案按钮
                Row() {
                  Button({
                    type: ButtonType.Normal,
                    stateEffect: true
                  }) {
                    Text(this.showAnswer ? '隐藏答案' : '查看答案')
                      .fontSize(14)
                      .fontColor(this.shouldShowAnswer() ? '#FFFFFF' : '#CCCCCC')
                  }
                  .height(32)
                  .backgroundColor(this.shouldShowAnswer() ? '#2F77FB' : '#F5F5F5')
                  .borderRadius(16)
                  .padding({ left: 16, right: 16 })
                  .enabled(this.shouldShowAnswer())
                  .onClick(() => this.toggleAnswerVisibility())
                  
                  Blank()
                  
                  // 答题提示
                  if (!this.shouldShowAnswer()) {
                    Text('💡 请先输入答案')
                      .fontSize(12)
                      .fontColor('#999999')
                  }
                }
                .width('100%')
                .margin({ bottom: 16 })
                
                // 条件显示答案和解析
                if (this.showAnswer) {
                  // 正确答案
                  Column() {
                    Text('正确答案：')
                      .fontSize(15)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#666666')
                      .width('100%')
                      .margin({ bottom: 8 })

                    // 根据题型配置显示不同的内容
                    if (this.getCurrentQuestionConfig().useWeb) {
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
                      Text(this.questions[this.currentQuestionIndex]?.correctAnswer || '')
                        .fontSize(16)
                        .fontColor('#333333')
                        .width('100%')
                    }
                  }
                  .width('100%')
                  .margin({ bottom: 12 })
                  
                  // 答案解析标题
                  Text('答案解析')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#2F77FB')
                    .width('100%')
                    .margin({ bottom: 8 })
                  
                  // 答案解析内容
                  if (this.showWebContent && this.questions.length > 0 && this.questions[this.currentQuestionIndex]) {
                    Web({
                      src: this.questions[this.currentQuestionIndex]?.analysis,
                      controller: this.controller
                    })
                      .key(`analysis-${this.analysisKey}`)
                      .onControllerAttached(() => {
                        if (this.questions[this.currentQuestionIndex]?.analysis) {
                          this.controller.loadData(this.richStrHead + this.questions[this.currentQuestionIndex].analysis, "text/html", "UTF-8", " ", " ")
                        }
                      })
                      .width('100%')
                      .layoutMode(this.mode)
                      .zoomAccess(false)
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
                        // 输入答案后重置答案显示状态
                        if (this.showAnswer) {
                          this.showAnswer = false;
                        }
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
                        // 输入答案后重置答案显示状态
                        if (this.showAnswer) {
                          this.showAnswer = false;
                        }
                      })
                  }
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .margin({ bottom: 20 })
            }
          }
          .width('92%')
          .margin({ top: 6, bottom: 16 })
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .margin({ top: 56, bottom: 46 }) // 添加顶部边距为固定导航栏留出空间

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
                Text('完成练习')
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
      
      // 固定在顶部的导航栏
      Row() {
        Image($rawfile('left_icon.png'))
          .width(14)
          .height(14)
          .fillColor('#FFFFFF')
          .onClick(() => this.goBack())
        
        Text('真题练习')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          
        Blank()
          .width(14)
          .height(14)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .backgroundColor('transparent') // 透明背景
      .position({ x: 0, y: 0 })
      .zIndex(999) // 确保导航栏在最上层
    }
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
      this.isCollected = false; // 重置收藏状态
      this.showAnswer = false; // 重置答案显示状态
      
      setTimeout(() => {
        this.currentQuestionIndex++;
        this.userInputAnswer = ''; // 重置输入框
        this.showWebContent = true;
        // 只有在题目数据有效时才刷新控制器
        if (this.questions.length > 0 && this.questions[this.currentQuestionIndex]) {
          this.controller.refresh();
        }
        this.updateAnsweredCount();
      }, 1000);
    }
  }

  gotoPreviousQuestion() {
    if (this.currentQuestionIndex > 0) {
      this.showWebContent = false;
      this.isCollected = false; // 重置收藏状态
      this.showAnswer = false; // 重置答案显示状态
      
      setTimeout(() => {
        this.currentQuestionIndex--;
        this.userInputAnswer = ''; // 重置输入框
        this.showWebContent = true;
        // 只有在题目数据有效时才刷新控制器
        if (this.questions.length > 0 && this.questions[this.currentQuestionIndex]) {
          this.controller.refresh();
        }
        this.updateAnsweredCount();
      }, 1000);
    }
  }
  
  aboutToDisappear() {
    // 组件销毁时确保计时器被清理
    this.stopTimer();
  }

  // 更新已答题数量
  private updateAnsweredCount() {
    let count = 0;
    for (let i = 0; i < this.totalQuestions; i++) {
      // 检查选择题答案
      if (this.userAnswers[i] && this.userAnswers[i] !== '') {
        count++;
      }
      // 检查输入题答案（当前题目如果是输入题）
      else if (i === this.currentQuestionIndex && this.getCurrentQuestionConfig().showInput && this.userInputAnswer.trim() !== '') {
        count++;
      }
    }
    this.answeredCount = count;
  }

  // 显示完成弹窗
  private showCompletionDialog() {
    AlertDialog.show({
      title: '真题练习完成',
      message: `您已完成真题练习，共回答了 ${this.answeredCount} 题\n练习用时：${this.formatTime(this.timer)}`,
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
      
      console.info('提交真题练习记录参数:', JSON.stringify(params));
      console.info(`提交统计: 总题数 ${this.questions.length}, 已答题数 ${answeredCount}, 用时 ${this.formatTime(this.timer)}`);
      
      // 调用接口提交答题记录（真题练习可能使用不同的接口）
      const result = await RequestAxios.put<SubmitRecordResponse>('/service/record', params);

      console.log('提交真题练习记录返回值==', JSON.stringify(result))
      if (result.code === 200) {
        promptAction.showToast({
          message: `真题练习提交成功！`,
          duration: 3000
        });
        
        // 延迟返回，让用户看到成功提示
        setTimeout(() => {
          router.back();
        }, 1500);
      } else {
        console.error('提交真题练习记录失败:', result.msg);
        promptAction.showToast({
          message: result.msg || '提交失败，请重试',
          duration: 3000
        });
      }
    } catch (error) {
      console.error('提交真题练习记录异常:', error);
      promptAction.showToast({
        message: '网络异常，提交失败，请检查网络连接后重试',
        duration: 3000
      });
    }
  }
} 