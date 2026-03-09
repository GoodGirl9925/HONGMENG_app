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

// 定义题目内容项接口
interface ContentItem {
  index: number;
  type: string;
  content: string;
  width?: string;
  height?: string;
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

  // 接收路由参数
  @State params: ExamParams = router.getParams() as ExamParams;

  // 题目数据状态
  @State totalQuestions: number = 0;
  
  // 题目数据
  @Prop  questions: QuestionData[] = [];

  // 记录用户每道题的答案
  @State userAnswers: string[] = [];

  @State htmlStr: string = ''
  @Prop  richStrHead: string = '<head><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>'
  
  // 添加计时相关状态
  @State timer: number = 0;
  @State timerInterval: number = -1;

  // 定义题型控制数组
  @State questionTypeConfig: QuestionTypeConfig[] = [
    { type: 1, useWeb: false, showInput: false, inputType: 'text' } as QuestionTypeConfig,      // 单选题
    { type: 2, useWeb: true, showInput: false, inputType: 'text' } as QuestionTypeConfig,       // 多选题
    { type: 3, useWeb: true, showInput: false, inputType: 'text' } as QuestionTypeConfig,      // 判断题
    { type: 4, useWeb: true, showInput: false, inputType: 'text' } as QuestionTypeConfig,        // 填空题
    { type: 5, useWeb: true, showInput: false, inputType: 'textarea' } as QuestionTypeConfig     // 简答题
  ];

  // 添加答题统计状态
  @State answeredCount: number = 0;  // 已答题数量

  // 记录ID
  @State recordId: number = 0;

  // WebView控制器
  controller: webview.WebviewController = new webview.WebviewController();
  mode: WebLayoutMode = WebLayoutMode.FIT_CONTENT;

  // 添加新的状态变量用于触发Web组件重新加载
  @State contentKey: number = 0;
  @State answerKey: number = 0;
  @State analysisKey: number = 0;

  @State showWebContent: boolean = true; // 控制Web组件显示状态

  // 用户输入答案
  @State userInputAnswer: string = '';

  // 添加收藏状态
  @State isCollected: boolean = false;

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

      const result = await RequestAxios.post<QuestionRecordResponse>('/service/question/startMemberStudy', params);

      console.log('题库列表结果===',JSON.stringify(result))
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

        console.log(`成功加载 ${this.totalQuestions} 道题目，记录ID: ${this.recordId}`);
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
    
    // 直接返回上一页，不需要确认弹窗
    router.back();
  }

  // 获取当前题型的配置
  private getCurrentQuestionConfig() {
    return this.questionTypeConfig.find(config => config.type === this.params.questionType) || this.questionTypeConfig[0];
  }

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

          // 题目总数显示
          Text(`共${this.totalQuestions}题`)
            .fontSize(14)
            .fontColor('#FFFFFF')
        }
        .width('100%')
        .height(40)
        .padding({ left: 16, right: 16 })
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .backgroundColor('transparent')

        // 主要内容区域 - 题目卡片列表
        Scroll() {
          Column({ space: 16 }) {
            // 遍历所有题目，每题一个卡片
            ForEach(this.questions, (question: TransformedQuestionData, index: number) => {
              this.buildQuestionCard(question, index)
            })
          }
          .width('92%')
          .margin({ top: 6, bottom: 20 })
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')
    }
  }

  // 构建题目卡片的方法
  @Builder
  buildQuestionCard(question: TransformedQuestionData, index: number) {
    Column() {
      // 题目头部信息
      Row() {
        // 题目序号
        Text(`第${index + 1}题`)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2F77FB')

        Blank()

        // 收藏按钮
        Button({ type: ButtonType.Circle }) {
          Image($r('app.media.uncollected'))
            .width(24)
            .height(24)
        }
        .width(40)
        .height(40)
        .backgroundColor('transparent')
        .onClick(() => this.toggleCollectForQuestion(parseInt(question.id)))
      }
      .width('100%')
      .padding({ bottom: 10 })

      // 题目内容（支持文本和图片混合显示）
      Column({ space: 12 }) {
        ForEach(this.parseQuestionContent(question.content), (item: ContentItem) => {
          if (item.type === 'text') {
            // 显示文本内容
            Text(item.content)
              .fontSize(16)
              .fontColor('#333333')
              .lineHeight(24)
              .width('100%')
              .fontWeight(FontWeight.Medium)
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
              })
              .onError(() => {
                console.error('题目图片加载失败');
              })
          } else if (item.type === 'gap') {
            // 显示填空项（底部横线）
            Text(this.generateGapText(item.content))
              .fontSize(16)
              .fontColor('#666666')
              .fontWeight(FontWeight.Medium)
              .lineHeight(24)
              .textAlign(TextAlign.Start)
              .fontFamily('monospace') // 使用等宽字体让横线更整齐
              .letterSpacing(1) // 字符间距
              .margin({ top: 4, bottom: 4 })
          }
        })
      }
        .width('100%')
      .padding(12)
      .backgroundColor('#F9FAFB')
      .borderRadius(12)
      .border({
        width: 1,
        color: '#E5E7EB'
      })
      .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 16 })

      // 答案区域
      Column() {
        // 正确答案标题
        Text('正确答案：')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#666666')
          .width('100%')
          .margin({ bottom: 8 })

        // 正确答案内容
        if (this.getCurrentQuestionConfig().useWeb) {
          Web({
            src: question.correctAnswer,
            controller: this.controller
          })
            .key(`answer-${index}`)
            .onControllerAttached(() => {
              this.controller.loadData(this.richStrHead + question.correctAnswer, "text/html", "UTF-8", " ", " ")
            })
            .width('100%')
            .height(80) // 设置固定高度
            .layoutMode(this.mode)
            .zoomAccess(false)
            .margin({ bottom: 12 })
        } else {
          Text(question.correctAnswer)
            .fontSize(16)
            .fontColor('#333333')
            .width('100%')
            .margin({ bottom: 12 })
        }

        // 答案解析标题
        Text('答案解析')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2F77FB')
          .width('100%')
          .margin({ bottom: 8 })

        // 答案解析内容（支持文本和图片混合显示）
        Column() {
          this.buildAnalysisContent(question.analysis || '暂无解析')
        }
          .width('100%')
        .padding(12)
        .backgroundColor('#F9FAFB')
        .borderRadius(8)
        .alignItems(HorizontalAlign.Start)

        // 如果当前题型需要输入框，为每道题添加独立的输入框
        if (this.getCurrentQuestionConfig().showInput) {
          if (this.getCurrentQuestionConfig().inputType === 'textarea') {
            TextArea({ 
              text: this.userAnswers[index] || '',
              placeholder: '请输入您的答案...'
            })
              .width('100%')
              .height(120)
              .margin({ top: 16 })
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
              .onChange((value: string) => {
                // 更新对应题目的用户答案
                this.userAnswers[index] = value;
                this.updateAnsweredCount();
              })
          } else {
            TextInput({ 
              text: this.userAnswers[index] || '',
              placeholder: '请输入您的答案...'
            })
              .width('100%')
              .height(40)
              .margin({ top: 16 })
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
              .onChange((value: string) => {
                // 更新对应题目的用户答案
                this.userAnswers[index] = value;
                this.updateAnsweredCount();
              })
          }
        }
      }
      .width('100%')
      .padding({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(10)
    .margin({ bottom: 16 })
  }

  // 解析题目内容JSON字符串
  parseQuestionContent(questionContent: string): ContentItem[] {
    try {
      return JSON.parse(questionContent) as ContentItem[];
    } catch (error) {
      console.error('解析题目内容失败:', error);
      // 如果解析失败，返回简单的文本内容
      return [{
        index: 1,
        type: 'text',
        content: questionContent
      }];
    }
  }

  // 生成填空项的文本显示
  generateGapText(content: string): string {
    // 解析content为数字，表示需要显示几条底部横线
    let gapCount = 1; // 默认显示1条横线
    
    if (content && content.trim() !== '') {
      const parsedCount = parseInt(content.trim());
      if (!isNaN(parsedCount) && parsedCount > 0) {
        gapCount = parsedCount;
      }
    }
    
    // 根据数量生成对应数量的下划线，每条横线用多个下划线字符表示
    const singleGap = '__'; // 每条横线的长度
    const gaps: string[] = [];
    
    for (let i = 0; i < gapCount; i++) {
      gaps.push(singleGap);
    }
    
    // 用空格分隔多条横线
    const result = gaps.join('');
    return result;
  }

  // 解析答案解析内容JSON字符串
  parseAnalysisContent(analysisContent: string): ContentItem[] {
    try {
      return JSON.parse(analysisContent) as ContentItem[];
    } catch (error) {
      console.error('解析答案解析内容失败:', error);
      // 如果解析失败，返回简单的文本内容
      return [{
        index: 1,
        type: 'text',
        content: analysisContent
      }];
    }
  }

  // 渲染答案解析内容
  @Builder
  buildAnalysisContent(analysisContent: string) {
    ForEach(this.parseAnalysisContent(analysisContent), (item: ContentItem, index: number) => {
      if (item.type === 'text') {
        // 显示文本内容
        Text(item.content)
          .fontSize(14)
          .fontColor('#333333')
          .lineHeight(20)
          .width('100%')
          .margin({ bottom: 4 })
          .textAlign(TextAlign.Start)
      } else if (item.type === 'image') {
        // 显示图片内容
        Image(item.content)
          .width(item.width ? item.width : '100%')
          .height(item.height ? item.height : 120)
          .objectFit(ImageFit.Contain)
          .backgroundColor('#FFFFFF')
          .borderRadius(6)
          .margin({ bottom: 8 })
          .alt('解析图片')
          .border({ width: 1, color: '#E8E8E8' })
      } else if (item.type === 'gap') {
        // 显示填空项（下划线）
        Text(this.generateGapText(item.content))
          .fontSize(14)
          .fontColor('#666666')
          .fontWeight(FontWeight.Medium)
          .lineHeight(20)
          .textAlign(TextAlign.Center)
          .backgroundColor('#F5F5F5')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(4)
          .margin({ bottom: 4 })
      }
    })
  }

  // 为特定题目切换收藏状态的方法
  private async toggleCollectForQuestion(questionId: number) {
    try {
      const params: CollectParams = {
        collectType: 1,
        sourceId: questionId
      };

      const result = await RequestAxios.post<CollectResponse>('/service/collect', params);

      if (result.code === 200) {
        promptAction.showToast({
          message: '收藏状态已更新',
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

  aboutToDisappear() {
    // 组件销毁时确保计时器被清理
    this.stopTimer();
  }

  // 更新已答题数量
  private updateAnsweredCount() {
    let count = 0;
    // 遍历所有用户答案，统计非空答案数量
    for (let i = 0; i < this.userAnswers.length; i++) {
      if (this.userAnswers[i] && this.userAnswers[i].trim() !== '') {
        count++;
      }
    }
    this.answeredCount = count;
    console.info(`答题统计更新: 已答题 ${count}/${this.totalQuestions} 题`);
  }

  // 显示完成弹窗（保留用于可能的提交功能）
  private showCompletionDialog() {
    AlertDialog.show({
      title: '学习完成',
      message: `您已浏览了所有题目，共 ${this.totalQuestions} 题\n学习用时：${this.formatTime(this.timer)}`,
      confirm: {
        value: '确定',
        action: () => {
          router.back();
        }
      },
    });
  }
}