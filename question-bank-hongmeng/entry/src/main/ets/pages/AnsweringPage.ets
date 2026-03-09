// 答题界面
import { QuestionData, QuestionOption } from '../common/QuestionInterfaces';
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';
import { webview } from "@kit.ArkWeb";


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
  answer: string;
  analysis: string;
  difficulty: number;
  isImportant: number;
  source: string;
  optionSort: number;
}

// 定义接口返回数据的 data 字段类型
interface QuestionRecordData {
  subjectId: number;
  topicsId: number;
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

// 定义请求参数接口
interface QuestionRecordParams {
  subjectId: number;
  topicsId: number;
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
    { type: 2, useWeb: true, showInput: false, inputType: 'text' } as QuestionTypeConfig,       // 多选题
    { type: 3, useWeb: true, showInput: false, inputType: 'text' } as QuestionTypeConfig,      // 判断题
    { type: 4, useWeb: true, showInput: false, inputType: 'text' } as QuestionTypeConfig,        // 填空题
    { type: 5, useWeb: true, showInput: false, inputType: 'textarea' } as QuestionTypeConfig     // 简答题
  ];

  // 用户输入答案
  @State userInputAnswer: string = '';

  // 添加答题统计状态
  @State answeredCount: number = 0;  // 已答题数量

  // 添加手动刷新组件的方法
  refresh() {
    this.contentKey++;
    this.answerKey++;
    this.analysisKey++;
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
  startTimer() {
    this.timer = 0;
    this.timerInterval = setInterval(() => {
      this.timer++;
    }, 1000);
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

  // 生成测试数据
  private generateTestData(): QuestionRecordResponse {
    return {
      code: 0,
      msg: "",
      data: {
        subjectId: this.params.subjectId,
        topicsId: this.params.topicId,
        questionType: this.params.questionType,
        questionNum: this.params.questionNum,
        memberId: 1,
        questionMethod: this.params.questionMethod,
        quesitonRecordDetailVoList: [
          {
            detailId: 1,
            recordId: 1,
            questionId: 1,
            content: "1. 以下关于鸿蒙系统的描述，哪项是正确的？",
            answer: "A.鸿蒙系统是华为自主研发的操作系统",
            analysis: "鸿蒙系统是华为自主研发的分布式操作系统，具有分布式能力、一次开发多端部署等特点。",
            difficulty: 1,
            isImportant: 1,
            source: "鸿蒙系统基础知识",
            optionSort: 0
          },
          {
            detailId: 2,
            recordId: 2,
            questionId: 2,
            content: "2. 鸿蒙系统的分布式能力主要体现在哪些方面？",
            answer: "B.设备间无缝协同、资源共享",
            analysis: "鸿蒙系统的分布式能力主要体现在设备间无缝协同、资源共享、统一调度等方面，这是其区别于其他操作系统的核心特性。",
            difficulty: 2,
            isImportant: 1,
            source: "鸿蒙系统特性",
            optionSort: 0
          },
          {
            detailId: 3,
            recordId: 3,
            questionId: 3,
            content: "3. 鸿蒙系统的开发语言主要是什么？",
            answer: "C.ArkTS",
            analysis: "鸿蒙系统主要使用ArkTS作为开发语言，它是TypeScript的超集，专门为鸿蒙系统优化。",
            difficulty: 1,
            isImportant: 1,
            source: "鸿蒙开发基础",
            optionSort: 0
          },
          {
            detailId: 4,
            recordId: 4,
            questionId: 4,
            content: "4. 鸿蒙系统的应用开发框架是什么？",
            answer: "D.ArkUI",
            analysis: "ArkUI是鸿蒙系统的应用开发框架，提供了丰富的UI组件和开发能力。",
            difficulty: 2,
            isImportant: 1,
            source: "鸿蒙开发框架",
            optionSort: 0
          },
          {
            detailId: 5,
            recordId: 5,
            questionId: 5,
            content: "5. 鸿蒙系统的安全机制包括哪些？",
            answer: "A.分布式安全、应用沙箱",
            analysis: "鸿蒙系统采用分布式安全架构，通过应用沙箱、权限管理等机制保障系统安全。",
            difficulty: 3,
            isImportant: 1,
            source: "鸿蒙系统安全",
            optionSort: 0
          }
        ]
      }
    };
  }

  // 获取题目数据
  async fetchQuestionData() {
    try {
      const params: QuestionRecordParams = {
        subjectId: this.params.subjectId,
        topicsId: this.params.topicId,
        questionType: this.params.questionType,
        questionNum: this.params.questionNum,
        questionMethod: this.params.questionMethod
      };

      const result = await RequestAxios.post<QuestionRecordResponse>('/service/record', params);

      if (result.code === 200) {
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
      } else {
        console.error('获取题目数据失败：', result.msg);
        // 使用测试数据
        const testData = this.generateTestData();
        this.questions = testData.data.quesitonRecordDetailVoList.map((item, index): TransformedQuestionData => {
          return {
            id: (index + 1).toString(),
            type: this.getQuestionTypeName(this.params.questionType),
            content: item.content,
            options: this.parseOptions(item.answer),
            correctAnswer: item.answer,
            analysis: item.analysis
          };
        });
        this.totalQuestions = this.questions.length;
      }
    } catch (error) {
      console.error('请求失败：', JSON.stringify(error));
      // 使用测试数据
      const testData = this.generateTestData();
      this.questions = testData.data.quesitonRecordDetailVoList.map((item, index): TransformedQuestionData => {
        return {
          id: (index + 1).toString(),
          type: this.getQuestionTypeName(this.params.questionType),
          content: item.content,
          options: this.parseOptions(item.answer),
          correctAnswer: item.answer,
          analysis: item.analysis
        };
      });
      this.totalQuestions = this.questions.length;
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
    // 停止计时器并打印时间
    this.stopTimer();
    console.info(`答题用时：${this.formatTime(this.timer)}`);
    router.back();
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
    // 刷题模式下始终显示答案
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

      // 内容区域
      Column() {
        // 顶部导航栏
        Row() {
          Image($rawfile('left_icon.png'))
            .width(14)
            .height(14)
            .fillColor('#FFFFFF')
            .onClick(() => this.goBack())

          Text('答题')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')

          Blank()
            .width(14)
            .height(14)
        }
        .width('100%')
        .height(40)
        .padding({ left: 16, right: 16 })
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .backgroundColor('transparent')

        // 主要内容区域 - 答题区
        Scroll() {
          Column({ space: 16 }) {
            if (this.questions.length > 0) {
              // 题目卡片
              Column() {
                // 时间计时
                Text(this.formatTime(this.timer))
                  .fontSize(16)
                  .margin({ right: 16 })

                // 题目内容
                if (this.showWebContent) {
                  Web({
                    src: this.questions[this.currentQuestionIndex]?.content,
                    controller: this.controller
                  })
                    .key(`content-${this.contentKey}`)
                    .onControllerAttached(() => {
                      this.controller.loadData(this.richStrHead + this.questions[this.currentQuestionIndex].content, "text/html", "UTF-8", " ", " ")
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
                    if (this.showWebContent) {
                      Web({
                        src: this.questions[this.currentQuestionIndex]?.correctAnswer,
                        controller: this.controller
                      })
                        .key(`answer-${this.answerKey}`)
                        .onControllerAttached(() => {
                          this.controller.loadData(this.richStrHead + this.questions[this.currentQuestionIndex].correctAnswer, "text/html", "UTF-8", " ", " ")
                        })
                        .width('100%')
                        .layoutMode(this.mode)
                        .zoomAccess(false)
                    }
                  } else {
                    Text(this.questions[this.currentQuestionIndex]?.correctAnswer)
                      .fontSize(16)
                      .fontColor('#333333')
                      .width('100%')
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

                // 答案解析标题
                Text('答案解析')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#2F77FB')
                  .width('100%')
                  .margin({ bottom: 8 })

                // 答案解析内容
                if (this.showWebContent) {
                  Web({
                    src: this.questions[this.currentQuestionIndex]?.analysis,
                    controller: this.controller
                  })
                    .key(`analysis-${this.analysisKey}`)
                    .onControllerAttached(() => {
                      this.controller.loadData(this.richStrHead + this.questions[this.currentQuestionIndex].analysis, "text/html", "UTF-8", " ", " ")
                    })
                    .width('100%')
                    .layoutMode(this.mode)
                    .zoomAccess(false)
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
        .margin({ bottom: 46 })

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

            .opacity(this.answeredCount > 0 ? 1.0 : 0.5)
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
    }
  }

  // 修改跳转题目的方法，更新答题统计
  gotoNextQuestion() {
    if (this.currentQuestionIndex < this.totalQuestions - 1) {
      this.showWebContent = false;
      this.userInputAnswer = '';

      setTimeout(() => {
        this.currentQuestionIndex++;
        this.showWebContent = true;
        this.controller.refresh();
        this.updateAnsweredCount(); // 更新答题统计
      }, 1000);
    }
  }

  gotoPreviousQuestion() {
    if (this.currentQuestionIndex > 0) {
      this.showWebContent = false;
      this.userInputAnswer = '';

      setTimeout(() => {
        this.currentQuestionIndex--;
        this.showWebContent = true;
        this.controller.refresh();
        this.updateAnsweredCount(); // 更新答题统计
      }, 1000);
    }
  }

  aboutToDisappear() {
    // 组件销毁时确保计时器被清理
    this.stopTimer();
  }

  // 更新已答题数量
  private updateAnsweredCount() {
    this.answeredCount = this.userAnswers.filter(answer => answer !== '').length;
  }

  // 显示完成弹窗
  private showCompletionDialog() {
    AlertDialog.show({
      title: '答题完成',
      message: `您已完成答题，共回答了 ${this.answeredCount} 题`,
      confirm: {
        value: '确定',
        action: () => {
          // 返回上一页
          router.back();
        }
      }
    });
  }
}