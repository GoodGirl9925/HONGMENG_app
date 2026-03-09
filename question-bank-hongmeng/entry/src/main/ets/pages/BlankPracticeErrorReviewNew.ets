// 错题回顾界面
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { RequestAxios } from '../http/axios';
import { JSON } from '@kit.ArkTS';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';

// 定义路由参数接口
interface ErrorReviewParams {
  recordId: number;
  subjectName?: string;
}

// 定义题目记录详情接口
interface QuestionRecordDetailItem {
  questionId: number;
  topicId: number;
  content: string;
  options: string; // JSON字符串格式的选项
  answer: string;
  questionType: string;
  analysis: string;
  difficulty: number;
  source: string | null;
  hasFav: boolean;
  analysisTxt: string; // 解析文本版本
  answerTxt: string; // 答案文本版本
  optionsTxt: string; // 选项文本版本
  contentTxt: string; // 题目内容文本版本
  analysisPic: string | null; // 解析图片版本
  answerPic: string | null; // 答案图片版本
  optionsPic: string | null; // 选项图片版本
  contentPic: string | null; // 题目内容图片版本
  userAnswer: string; // 用户答案
  userAnswerPath: string[] | null; // 用户答案路径（图片等）
  // 添加解析后的选项数组
  parsedOptions?: string[];
}

// 定义记录详情响应数据接口
interface RecordDetailData {
  recordId: number;
  subjectId: number;
  topicId: number;
  questionType: number;
  questionNum: number;
  questionMethod: number;
  quesitonRecordDetailVoList: QuestionRecordDetailItem[];
}

// 定义记录详情响应接口
interface RecordDetailResponse {
  code: number;
  msg: string;
  data: RecordDetailData;
}

// 定义请求参数接口
interface RecordDetailParams {
  recordId: number;
}

// 定义选项对象接口
interface OptionsObject {
  A?: string;
  B?: string;
  C?: string;
  D?: string;
}

// 定义选项内容项对象接口（支持混合内容）
interface OptionsContentObject {
  A?: ContentItem[];
  B?: ContentItem[];
  C?: ContentItem[];
  D?: ContentItem[];
}

// 定义题目内容项接口
interface ContentItem {
  index: number;
  type: string;
  content: string;
  width?: string;
  height?: string;
}

// 定义正确答案结构类型
type CorrectAnswerStructure = Record<string, ContentItem[]>;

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
struct BlankPracticeErrorReview {
  // 接收路由参数
  @State params: ErrorReviewParams = router.getParams() as ErrorReviewParams;

  // 题目数据状态
  @State wrongQuestions: QuestionRecordDetailItem[] = [];
  @State loading: boolean = false;
  @State refreshing: boolean = false;

  // 数据统计状态
  @State total: number = 0;

  // AI按钮动画状态
  @State aiButtonScale: number = 1;
  @State aiButtonPressed: boolean = false;

  // 当前题目索引状态
  @State currentQuestionIndex: number = 0;

  // 用户自评状态 - 每道题的评价结果
  @State userEvaluations: Map<number, string> = new Map();

  // 解析折叠状态
  @State isAnalysisExpanded: boolean = false;

  aboutToAppear() {
    // 打印接收到的参数
    console.info('错题回顾页面接收到的参数：', JSON.stringify(this.params));
    
    // 已启用真实接口调用，不再需要模拟数据
    
    // 获取记录详情
    this.fetchWrongQuestions();
    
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

  // 返回上一页
  goBack(): void {
    router.back();
  }

  // 上一题
  goToPreviousQuestion(): void {
    if (this.currentQuestionIndex > 0) {
      this.currentQuestionIndex--;
      // 切换题目时重置解析折叠状态
      this.isAnalysisExpanded = false;
      console.info(`切换到第${this.currentQuestionIndex + 1}题`);
    } else {
      promptAction.showToast({
        message: '已经是第一题了',
        duration: 1500
      });
    }
  }

  // 下一题
  goToNextQuestion(): void {
    if (this.currentQuestionIndex < this.wrongQuestions.length - 1) {
      this.currentQuestionIndex++;
      // 切换题目时重置解析折叠状态
      this.isAnalysisExpanded = false;
      console.info(`切换到第${this.currentQuestionIndex + 1}题`);
    } else {
      promptAction.showToast({
        message: '已经是最后一题了',
        duration: 1500
      });
    }
  }

  // 获取当前题目
  getCurrentQuestion(): QuestionRecordDetailItem | null {
    if (this.wrongQuestions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.wrongQuestions.length) {
      return this.wrongQuestions[this.currentQuestionIndex];
    }
    return null;
  }

  // 用户自评方法
  onUserEvaluation(evaluation: string): void {
    console.info(`用户对第${this.currentQuestionIndex + 1}题的评价: ${evaluation}`);
    this.userEvaluations.set(this.currentQuestionIndex, evaluation);
    
    // 显示评价反馈
    let message = '';
    switch (evaluation) {
      case 'correct':
        message = '✅ 标记为答对了！';
        break;
      case 'partial':
        message = '🟡 标记为部分对！';
        break;
      case 'wrong':
        message = '❌ 标记为答错了！';
        break;
    }
    
    promptAction.showToast({
      message: message,
      duration: 1500
    });

    // 自动跳转到下一题（延时500ms）
    setTimeout(() => {
      if (this.currentQuestionIndex < this.wrongQuestions.length - 1) {
        this.goToNextQuestion();
      } else {
        // 最后一题完成后的处理
        this.onAllQuestionsCompleted();
      }
    }, 500);
  }

  // 获取当前题目的评价状态
  getCurrentEvaluation(): string {
    return this.userEvaluations.get(this.currentQuestionIndex) || '';
  }

  // 解析题目内容JSON字符串
  parseQuestionContent(): ContentItem[] {
    const currentQuestion = this.getCurrentQuestion();
    if (currentQuestion) {
      try {
        return JSON.parse(currentQuestion.content) as ContentItem[];
      } catch (error) {
        console.error('解析题目内容失败:', error);
        // 如果解析失败，返回简单的文本内容
        return [{
          index: 1,
          type: 'text',
          content: currentQuestion.content
        }];
      }
    }
    return [];
  }

  // 获取选项的详细内容（包括文本和图片）
  getOptionContentItems(optionKey: string): ContentItem[] {
    const currentQuestion = this.getCurrentQuestion();
    if (currentQuestion && currentQuestion.options) {
      try {
        const optionsObj = JSON.parse(currentQuestion.options) as OptionsContentObject;
        let optionItems: ContentItem[] | undefined = undefined;
        
        // 使用明确的属性访问而不是索引访问
        switch (optionKey) {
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
        console.error('解析选项内容失败:', error);
      }
    }
    return [];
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
    
    console.log(`生成填空项：content="${content}", 解析出的横线数量=${gapCount}`);
    
    // 根据数量生成对应数量的下划线，每条横线用多个下划线字符表示
    const singleGap = '__'; // 每条横线的长度
    const gaps: string[] = [];
    
    for (let i = 0; i < gapCount; i++) {
      gaps.push(singleGap);
    }
    
    // 用空格分隔多条横线
    const result = gaps.join('');
    console.log(`生成的填空项文本："${result}"`);
    return result;
  }

  // 解析题目解析内容JSON字符串
  parseAnalysisContent(): ContentItem[] {
    const currentQuestion = this.getCurrentQuestion();
    if (currentQuestion && currentQuestion.analysis) {
      try {
        return JSON.parse(currentQuestion.analysis) as ContentItem[];
      } catch (error) {
        console.error('解析题目解析内容失败:', error);
        // 如果解析失败，返回简单的文本内容
        return [{
          index: 1,
          type: 'text',
          content: currentQuestion.analysis
        }];
      }
    }
    return [];
  }

  // 所有题目完成后的处理
  onAllQuestionsCompleted(): void {
    console.info('所有错题回顾完成');
    const correctCount = Array.from(this.userEvaluations.values()).filter(v => v === 'correct').length;
    const partialCount = Array.from(this.userEvaluations.values()).filter(v => v === 'partial').length;
    const wrongCount = Array.from(this.userEvaluations.values()).filter(v => v === 'wrong').length;
    
    promptAction.showToast({
      message: `回顾完成！答对${correctCount}题，部分对${partialCount}题，答错${wrongCount}题`,
      duration: 3000
    });
  }

  // 已删除模拟数据生成方法，改为使用真实接口数据

  // 获取记录详情
  async fetchWrongQuestions(isRefresh: boolean = false, isLoadMore: boolean = false) {
    try {
      // 由于新接口不支持分页，忽略 isLoadMore 参数
      if (isRefresh) {
        this.refreshing = true;
      } else {
        this.loading = true;
      }

      const params: RecordDetailParams = {
        recordId: this.params.recordId
      };

      console.info('请求记录详情参数：', JSON.stringify(params));

      // 调用新的记录详情接口
      const result = await RequestAxios.get<RecordDetailResponse>('/service/question/getRecordDetail', params);

      console.log('记录详情接口返回结果：', JSON.stringify(result));

      if (result.code === 200 && result.data && result.data.quesitonRecordDetailVoList) {
        // 预处理选项数据
        const processedRecords = result.data.quesitonRecordDetailVoList.map((item: QuestionRecordDetailItem) => {
          const options = this.parseOptions(item.options);
          const parsedOptions: string[] = [];
          
          // 按顺序提取A、B、C、D选项
          if (options.A) parsedOptions.push(`A. ${options.A}`);
          if (options.B) parsedOptions.push(`B. ${options.B}`);
          if (options.C) parsedOptions.push(`C. ${options.C}`);
          if (options.D) parsedOptions.push(`D. ${options.D}`);
          
          // 明确创建新的对象，不使用展开操作符
          const processedItem: QuestionRecordDetailItem = {
            questionId: item.questionId,
            topicId: item.topicId,
            content: item.content,
            options: item.options,
            answer: item.answer,
            questionType: item.questionType,
            analysis: item.analysis,
            difficulty: item.difficulty,
            source: item.source,
            hasFav: item.hasFav,
            analysisTxt: item.analysisTxt || '',
            answerTxt: item.answerTxt || '',
            optionsTxt: item.optionsTxt || '',
            contentTxt: item.contentTxt || '',
            analysisPic: item.analysisPic || null,
            answerPic: item.answerPic || null,
            optionsPic: item.optionsPic || null,
            contentPic: item.contentPic || null,
            userAnswer: item.userAnswer || '',
            userAnswerPath: item.userAnswerPath || null,
            parsedOptions: parsedOptions
          };
          
          return processedItem;
        });

        // 直接替换数据（新接口不支持分页）
        this.wrongQuestions = processedRecords;
        this.total = result.data.questionNum || processedRecords.length;

        console.log(`成功加载记录详情，共 ${this.wrongQuestions.length} 条记录`);

        if (this.wrongQuestions.length === 0) {
          promptAction.showToast({
            message: '暂无题目记录',
            duration: 2000
          });
        }
      } else {
        console.error('获取记录详情失败：', result.msg);
        promptAction.showToast({
          message: result.msg || '获取记录详情失败',
          duration: 3000
        });
      }
    } catch (error) {
      console.error('请求记录详情失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '网络错误，请稍后再试',
        duration: 3000
      });
    } finally {
      this.loading = false;
      this.refreshing = false;
    }
  }

  // 解析选项JSON
  parseOptions(optionsJson: string): OptionsObject {
    try {
      return JSON.parse(optionsJson) as OptionsObject;
    } catch (error) {
      console.error('解析选项JSON失败：', error);
      return {};
    }
  }

  // 获取题目内容图片URL
  getQuestionContentPic(item: QuestionRecordDetailItem): string {
    const contentPic = item.contentPic || '';
    // 判断是否是有效的HTTP/HTTPS链接
    if (contentPic && (contentPic.startsWith('http://') || contentPic.startsWith('https://'))) {
      return contentPic;
    }
    return '';
  }

  // 获取题目选项图片URL
  getQuestionOptionPic(item: QuestionRecordDetailItem, option: string): string {
    if (item.optionsPic) {
      try {
        const optionsPicObj = JSON.parse(item.optionsPic) as OptionsObject;
        let optionPicUrl = '';
        // 使用明确的属性访问而不是索引访问
        switch (option) {
          case 'A':
            optionPicUrl = optionsPicObj.A || '';
            break;
          case 'B':
            optionPicUrl = optionsPicObj.B || '';
            break;
          case 'C':
            optionPicUrl = optionsPicObj.C || '';
            break;
          case 'D':
            optionPicUrl = optionsPicObj.D || '';
            break;
          default:
            return '';
        }
        // 判断是否是有效的HTTP/HTTPS链接
        if (optionPicUrl && (optionPicUrl.startsWith('http://') || optionPicUrl.startsWith('https://'))) {
          return optionPicUrl;
        }
      } catch (error) {
        console.error('解析选项图片JSON失败：', error);
        return '';
      }
    }
    return '';
  }

  // 获取解析图片URL
  getQuestionAnalysisPic(item: QuestionRecordDetailItem): string {
    const analysisPic = item.analysisPic || '';
    // 判断是否是有效的HTTP/HTTPS链接
    if (analysisPic && (analysisPic.startsWith('http://') || analysisPic.startsWith('https://'))) {
      return analysisPic;
    }
    return '';
  }

  // 获取选项标签
  getOptionLabel(option: string): string {
    return option;
  }

  // 获取选项内容
  getOptionContent(options: OptionsObject, key: string): string {
    switch (key) {
      case 'A':
        return options.A || '';
      case 'B':
        return options.B || '';
      case 'C':
        return options.C || '';
      case 'D':
        return options.D || '';
      default:
        return '';
    }
  }

  // 获取难度文本
  getDifficultyText(difficulty: number): string {
    switch (difficulty) {
      case 1:
        return '简单';
      case 2:
        return '中等';
      case 3:
        return '困难';
      default:
        return '未知';
    }
  }

  // 获取难度颜色
  getDifficultyColor(difficulty: number): string {
    switch (difficulty) {
      case 1:
        return '#28A745'; // 绿色
      case 2:
        return '#FFC107'; // 黄色
      case 3:
        return '#DC3545'; // 红色
      default:
        return '#6C757D'; // 灰色
    }
  }

  // 获取错题状态文本
  getWrongStatusText(status: number): string {
    switch (status) {
      case 1:
        return '未复习';
      case 2:
        return '已复习';
      default:
        return '未知';
    }
  }

  // 获取错题状态颜色
  getWrongStatusColor(status: number): string {
    switch (status) {
      case 1:
        return '#DC3545'; // 红色
      case 2:
        return '#28A745'; // 绿色
      default:
        return '#6C757D'; // 灰色
    }
  }

  // 判断字符串是否为图片URL
  isImageUrl(content: string): boolean {
    if (!content || typeof content !== 'string') {
      return false;
    }
    // 判断是否为HTTP/HTTPS链接且包含图片扩展名
    const imagePattern = /^https?:\/\/.*\.(jpg|jpeg|png|gif|bmp|webp)(\?.*)?$/i;
    const isHttpImage = imagePattern.test(content);
    
    // 也检查是否包含阿里云OSS等图片服务的特征
    const ossPattern = /^https?:\/\/.*\.oss.*\.aliyuncs\.com\/.*\.(jpg|jpeg|png|gif|bmp|webp|JPG|JPEG|PNG|GIF|BMP|WEBP)$/i;
    const isOssImage = ossPattern.test(content);
    
    return isHttpImage || isOssImage;
  }

  // 渲染用户答案内容（支持混合内容）
  @Builder
  renderUserAnswerContent(question: QuestionRecordDetailItem) {
    // 如果有userAnswerPath，优先渲染userAnswerPath中的混合内容
    if (question.userAnswerPath && question.userAnswerPath.length > 0) {
      this.buildMixedAnswerContent(question.userAnswerPath);
    } else if (question.userAnswer && question.userAnswer.trim()) {
      // 否则显示普通的userAnswer
      this.buildSimpleAnswerContent(question.userAnswer);
    } else {
      // 都没有就显示"未答"
      this.buildSimpleAnswerContent('未答');
    }
  }

  // 构建混合内容的用户答案
  @Builder
  buildMixedAnswerContent(userAnswerPath: string[]) {
    Flex({ 
      direction: FlexDirection.Row, 
      wrap: FlexWrap.Wrap,
      justifyContent: FlexAlign.Center,
      alignItems: ItemAlign.Center
    }) {
      ForEach(userAnswerPath, (item: string, index: number) => {
        if (this.isImageUrl(item)) {
          // 渲染图片
          Image(item)
            .width(60)
            .height(60)
            .objectFit(ImageFit.Contain)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .border({
              width: 1,
              color: '#E5E7EB'
            })
            .margin({ right: 8, bottom: 8 })
            .alt(`用户答案图片${index + 1}`)
            .onComplete(() => {
              console.log(`用户答案图片${index + 1}加载成功`);
            })
            .onError(() => {
              console.error(`用户答案图片${index + 1}加载失败`);
            })
        } else {
          // 渲染文字
          if (item && item.trim()) {
            Text(item)
              .fontSize(16)
              .fontColor('#DC3545')
              .fontWeight(FontWeight.Bold)
              .textAlign(TextAlign.Center)
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .margin({ right: 8, bottom: 8 })
              .borderRadius(4)
              .backgroundColor('rgba(220, 53, 69, 0.1)')
          }
        }
      })
    }
    .width('100%')
  }

  // 构建简单文本内容的用户答案
  @Builder
  buildSimpleAnswerContent(content: string) {
    Text(content)
      .fontSize(16)
      .fontColor('#DC3545')
      .fontWeight(FontWeight.Bold)
      .textAlign(TextAlign.Center)
      .width('100%')
  }

  // 解析正确答案JSON结构
  parseCorrectAnswer(answerJson: string): CorrectAnswerStructure | null {
    try {
      return JSON.parse(answerJson) as CorrectAnswerStructure;
    } catch (error) {
      console.error('解析正确答案JSON失败：', error);
      return null;
    }
  }

  // 渲染正确答案内容（支持复杂结构）
  @Builder
  renderCorrectAnswerContent(question: QuestionRecordDetailItem) {
    if (this.parseCorrectAnswer(question.answer)) {
      // 渲染结构化答案
      this.buildStructuredAnswerContent(this.parseCorrectAnswer(question.answer)!);
    } else {
      // 回退到简单文本显示
      this.buildSimpleCorrectAnswerContent(question.answer);
    }
  }

  // 构建结构化正确答案内容
  @Builder
  buildStructuredAnswerContent(answerStructure: CorrectAnswerStructure) {
    Column({ space: 12 }) {
      // 遍历所有题目编号
      ForEach(Object.keys(answerStructure).sort((a, b) => parseInt(a) - parseInt(b)), (questionNum: string) => {
        Column({ space: 8 }) {
          // 题目编号标题
          Row() {
            Text(`(${questionNum})`)
              .fontSize(14)
              .fontColor('#28A745')
              .fontWeight(FontWeight.Bold)
              .backgroundColor('rgba(40, 167, 69, 0.1)')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)

          // 该题目的内容项
          Flex({ 
            direction: FlexDirection.Row, 
            wrap: FlexWrap.Wrap,
            justifyContent: FlexAlign.Start,
            alignItems: ItemAlign.Center
          }) {
            ForEach(answerStructure[questionNum], (item: ContentItem, index: number) => {
              if (item.type === 'text') {
                // 渲染文本内容
                Text(item.content)
                  .fontSize(15)
                  .fontColor('#28A745')
                  .fontWeight(FontWeight.Medium)
                  .textAlign(TextAlign.Start)
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .margin({ right: 6, bottom: 4 })
                  .borderRadius(4)
                  .backgroundColor('rgba(40, 167, 69, 0.08)')
              } else if (item.type === 'image') {
                // 渲染图片内容
                Image(item.content)
                  .width(item.width ? parseInt(item.width) : 60)
                  .height(item.height ? parseInt(item.height) : 60)
                  .objectFit(ImageFit.Contain)
                  .backgroundColor('#FFFFFF')
                  .borderRadius(8)
                  .border({
                    width: 1,
                    color: '#28A745'
                  })
                  .margin({ right: 8, bottom: 8 })
                  .alt(`正确答案图片${questionNum}-${index + 1}`)
                  .onComplete(() => {
                    console.log(`正确答案图片${questionNum}-${index + 1}加载成功`);
                  })
                  .onError(() => {
                    console.error(`正确答案图片${questionNum}-${index + 1}加载失败`);
                  })
              } else if (item.type === 'gap') {
                // 渲染填空项
                Text(this.generateGapText(item.content))
                  .fontSize(15)
                  .fontColor('#28A745')
                  .fontWeight(FontWeight.Medium)
                  .fontFamily('monospace')
                  .letterSpacing(1)
                  .margin({ right: 6, bottom: 4 })
              }
            })
          }
          .width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  // 构建简单文本的正确答案
  @Builder
  buildSimpleCorrectAnswerContent(content: string) {
    Text(content)
      .fontSize(16)
      .fontColor('#28A745')
      .fontWeight(FontWeight.Bold)
      .textAlign(TextAlign.Center)
      .width('100%')
  }

  // 收藏错题
  async collectQuestion(questionId: number, index: number) {
    try {
      const params: CollectParams = {
        collectType: 1, // 题目收藏类型固定为1
        sourceId: questionId,
      };

      console.info('收藏错题参数：', JSON.stringify(params));

      const result = await RequestAxios.post<CollectResponse>('/service/collect', params);

      console.log('收藏错题接口返回结果：', JSON.stringify(result));

      if (result.code === 200) {
        // 更新收藏状态
        const updatedQuestions = [...this.wrongQuestions];
        updatedQuestions[index].hasFav = true;
        this.wrongQuestions = updatedQuestions;

        promptAction.showToast({
          message: '收藏成功',
          duration: 2000
        });
      } else {
        console.error('收藏失败：', result.msg);
        promptAction.showToast({
          message: result.msg || '收藏失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('收藏请求失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '收藏失败，请稍后再试',
        duration: 2000
      });
    }
  }

  // 取消收藏错题
  async uncollectQuestion(index: number) {
    // 直接更新本地状态
    const updatedQuestions = [...this.wrongQuestions];
    updatedQuestions[index].hasFav = false;
    this.wrongQuestions = updatedQuestions;

    promptAction.showToast({
      message: '已取消收藏',
      duration: 2000
    });
  }

  // AI助手按钮点击事件
  onAiAssistantClick(): void {
    console.info('AI助手按钮被点击');
    
    // 添加按下动画效果
    this.aiButtonPressed = true;
    this.aiButtonScale = 0.95;
    
    // 短暂延时后恢复并跳转
    setTimeout(() => {
      this.aiButtonPressed = false;
      this.aiButtonScale = 1;
      
      try {
        // 获取当前题目信息
        const currentQuestion = this.getCurrentQuestion();
        if (currentQuestion) {
          // 构建题目内容字符串 - 优先使用文本版本
          let questionContent = '';
          
          // 题目内容 - 优先使用文本版本
          if (currentQuestion.contentTxt && currentQuestion.contentTxt.trim()) {
            questionContent += `题目:${currentQuestion.contentTxt}\n`;
          } else {
            // 清理HTML标签和图片标记
            const cleanContent = currentQuestion.content.replace(/<[^>]*>/g, '').replace(/\[图片\]/g, '[图片内容]');
            questionContent += `题目:${cleanContent}\n`;
          }
          
          // 添加选项信息 - 转换为纯文本格式
          if (currentQuestion.parsedOptions && currentQuestion.parsedOptions.length > 0) {
            // 如果有选项文本版本，优先使用
            if (currentQuestion.optionsTxt && currentQuestion.optionsTxt.trim()) {
              questionContent += `选项:\n${currentQuestion.optionsTxt}\n`;
            } else {
              // 否则使用解析后的选项，但确保是纯文本
              questionContent += `选项:\n`;
              currentQuestion.parsedOptions.forEach((option: string) => {
                // 移除可能的HTML标签或图片标记，保留纯文本
                const cleanOption = option.replace(/<[^>]*>/g, '').replace(/\[图片\]/g, '[图片内容]');
                questionContent += `${cleanOption}\n`;
              });
            }
          }
          
          // 添加正确答案 - 优先使用文本版本
          if (currentQuestion.answerTxt && currentQuestion.answerTxt.trim()) {
            questionContent += `正确答案:${currentQuestion.answerTxt}\n`;
          } else {
            // 清理HTML标签和图片标记
            const cleanAnswer = currentQuestion.answer.replace(/<[^>]*>/g, '').replace(/\[图片\]/g, '[图片内容]');
            questionContent += `正确答案:${cleanAnswer}\n`;
          }
          
          // 添加学生答案 - 处理文本和图片答案
          let userAnswerText = '未答';
          if (currentQuestion.userAnswerPath && currentQuestion.userAnswerPath.length > 0) {
            // 处理混合内容答案
            const answerParts: string[] = [];
            currentQuestion.userAnswerPath.forEach((item: string, index: number) => {
              if (this.isImageUrl(item)) {
                answerParts.push(`[图片${index + 1}]`);
              } else if (item && item.trim()) {
                answerParts.push(item.trim());
              }
            });
            userAnswerText = answerParts.join(' ');
          } else if (currentQuestion.userAnswer && currentQuestion.userAnswer.trim()) {
            // 清理HTML标签和图片标记
            userAnswerText = currentQuestion.userAnswer.replace(/<[^>]*>/g, '').replace(/\[图片\]/g, '[图片内容]');
          }
          questionContent += `学生答案:${userAnswerText}`;
          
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
    }, 150);
  }

  // 跳转到新增错题笔记页面
  gotoAddErrorNote(item: QuestionRecordDetailItem) {
    const errorNoteParams: ErrorNoteParams = {
      questionId: item.questionId,
      questionContent: item.content,
      questionType: parseInt(item.questionType) || 1, // 转换为数字类型
      subjectId: item.topicId || 0, // 使用topicId代替subjectId
      subjectName: this.params.subjectName || '未知科目',
      userAnswer: item.userAnswer
    };

    console.info('跳转到错题笔记页面，参数：', JSON.stringify(errorNoteParams));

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

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景图
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      // 顶部导航栏
      Row() {
        // 返回按钮
        Image($rawfile('left_icon.png'))
          .width(14)
          .height(14)
          .fillColor('#FFFFFF')
          .onClick(() => this.goBack())

        // 空白占位区域
        Blank()

        // 标题居中显示
        Text('错题回顾')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .position({ x: '50%', y: '50%' })
          .translate({ x: '-50%', y: '-50%' })

        // 空白占位区域
        Blank()

        // 进度指示器 - 移到右上角（缩小版本）
        Row() {
          Text(`${this.currentQuestionIndex + 1}`)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeight.Bold)
          
          Text('/')
            .fontSize(10)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ left: 1, right: 1 })
          
          Text(`${this.wrongQuestions.length}`)
            .fontSize(10)
            .fontColor('rgba(255, 255, 255, 0.9)')
            .fontWeight(FontWeight.Medium)
        }
        .backgroundColor('rgba(255, 255, 255, 0.15)')
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .borderRadius(12)
        .border({
          width: 1,
          color: 'rgba(255, 255, 255, 0.3)'
        })
        .alignItems(VerticalAlign.Center)
      }
      .width('90%')
      .height(60)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .margin({ top: 0 })
      .zIndex(999)

      // 主要内容区域
      Column() {
        if (this.loading) {
          // 加载状态
          Column() {
            LoadingProgress()
              .width(40)
              .height(40)
              .margin({ bottom: 16 })

            Text('正在加载错题...')
              .fontSize(16)
              .fontColor('#FFFFFF')
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else if (this.wrongQuestions.length > 0) {
          // 单题显示区域
          Column() {

            // 当前错题卡片
            if (this.getCurrentQuestion()) {
              Scroll() {
                Column() {
                  // 错题卡片内容
                  Column() {
                    // 卡片头部 - 美化设计（添加导航按钮）
                    Row() {
                      // 上一题按钮（左侧）
                      if (this.currentQuestionIndex > 0) {
                        Row() {
                          Text('◀')
                            .fontSize(14)
                            .fontColor('#4A90E2')
                            .margin({ right: 4 })
                          
                          Text('上一题')
                            .fontSize(12)
                            .fontColor('#4A90E2')
                            .fontWeight(FontWeight.Medium)
                        }
                        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                        .backgroundColor('rgba(74, 144, 226, 0.1)')
                        .borderRadius(14)
                        .border({
                          width: 1,
                          color: 'rgba(74, 144, 226, 0.3)'
                        })
                        .alignItems(VerticalAlign.Center)
                        .onClick(() => this.goToPreviousQuestion())
                      } else {
                        // 空白占位符保持左侧对齐
                        Blank()
                      }

                      // 中间空白区域
                      Blank()

                      // 下一题按钮（右侧）
                      if (this.currentQuestionIndex < this.wrongQuestions.length - 1) {
                        Row() {
                          Text('下一题')
                            .fontSize(12)
                            .fontColor('#4A90E2')
                            .fontWeight(FontWeight.Medium)
                            .margin({ right: 4 })
                          
                          Text('▶')
                            .fontSize(14)
                            .fontColor('#4A90E2')
                        }
                        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                        .backgroundColor('rgba(74, 144, 226, 0.1)')
                        .borderRadius(14)
                        .border({
                          width: 1,
                          color: 'rgba(74, 144, 226, 0.3)'
                        })
                        .alignItems(VerticalAlign.Center)
                        .onClick(() => this.goToNextQuestion())
                      } else {
                        // 最后一题提示
                        Row() {
                          Text('🏁')
                            .fontSize(12)
                            .margin({ right: 4 })
                          
                          Text('最后')
                            .fontSize(12)
                            .fontColor('#FF6B35')
                            .fontWeight(FontWeight.Medium)
                        }
                        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                        .backgroundColor('rgba(255, 107, 53, 0.1)')
                        .borderRadius(14)
                        .border({
                          width: 1,
                          color: 'rgba(255, 107, 53, 0.3)'
                        })
                        .alignItems(VerticalAlign.Center)
                      }
                    }
                    .width('100%')
                    .justifyContent(FlexAlign.SpaceBetween)
                    .alignItems(VerticalAlign.Center)
                    .margin({ bottom: 20 })

                    // 题目内容区域 - 支持混合内容渲染
                    Column() {
                      // 题目标题
                      Row() {
                        Text('📋')
                          .fontSize(16)
                          .margin({ right: 8 })
                        
                        Text('题目内容')
                          .fontSize(16)
                          .fontColor('#333333')
                          .fontWeight(FontWeight.Bold)
                      }
                      .alignItems(VerticalAlign.Center)
                      .margin({ bottom: 12 })

                      // 题目内容（支持文本和图片混合显示）
                      Column({ space: 12 }) {
                        ForEach(this.parseQuestionContent(), (item: ContentItem) => {
                          if (item.type === 'text') {
                            // 显示文本内容
                            Text(item.content)
                              .fontSize(16)
                              .fontColor('#1F2937')
                              .lineHeight(26)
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
                            // 显示填空项（底部横线），content表示横线数量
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
                      .padding(16)
                      .backgroundColor('#F9FAFB')
                      .borderRadius(12)
                      .border({
                        width: 1,
                        color: '#E5E7EB'
                      })
                      .alignItems(HorizontalAlign.Start)
                    }
                    .width('100%')
                    .margin({ bottom: 20 })

                    // 选项区域 - 已隐藏选择题选项
                    // if (this.getCurrentQuestion()!.options && this.getCurrentQuestion()!.options !== '{}') {
                    //   // 选择题选项已被隐藏
                    // }

                    // 答案对比 - 上下结构设计
                    Column({ space: 12 }) {
                      // 您的答案卡片（放在上面）
                      Column() {
                        Row() {
                          Text('✗')
                            .fontSize(16)
                            .fontColor('#DC3545')
                            .margin({ right: 6 })
                          
                          Text('您的答案')
                            .fontSize(12)
                            .fontColor('#666666')
                            .fontWeight(FontWeight.Medium)
                        }
                        .alignItems(VerticalAlign.Center)
                        .margin({ bottom: 8 })
                        
                        this.renderUserAnswerContent(this.getCurrentQuestion()!)
                      }
                      .alignItems(HorizontalAlign.Center)
                      .width('100%')
                      .padding(16)
                      .backgroundColor('#FFF5F5')
                      .borderRadius(12)
                      .border({
                        width: 1,
                        color: 'rgba(220, 53, 69, 0.2)'
                      })

                      // 正确答案卡片（放在下面）
                      Column() {
                        Row() {
                          Text('✓')
                            .fontSize(16)
                            .fontColor('#28A745')
                            .margin({ right: 6 })
                          
                          Text('正确答案')
                            .fontSize(12)
                            .fontColor('#666666')
                            .fontWeight(FontWeight.Medium)
                        }
                        .alignItems(VerticalAlign.Center)
                        .margin({ bottom: 8 })
                        
                        this.renderCorrectAnswerContent(this.getCurrentQuestion()!)
                      }
                      .alignItems(HorizontalAlign.Center)
                      .width('100%')
                      .padding(16)
                      .backgroundColor('#F0F9F0')
                      .borderRadius(12)
                      .border({
                        width: 1,
                        color: 'rgba(40, 167, 69, 0.2)'
                      })
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Center)
                    .margin({ bottom: 20 })

                    // 解析区域 - 可折叠显示
                    if (this.getCurrentQuestion()!.analysis || this.getQuestionAnalysisPic(this.getCurrentQuestion()!)) {
                      Column() {
                        // 解析标题（可点击展开/收起）
                        Row() {
                          Stack() {
                            Circle()
                              .width(20)
                              .height(20)
                              .fill('linear-gradient(135deg, #4A90E2 0%, #357ABD 100%)')
                            
                            Text('?')
                              .fontSize(12)
                              .fontColor('#FFFFFF')
                              .fontWeight(FontWeight.Bold)
                          }
                          .margin({ right: 8 })
                          
                          Text('题目解析')
                            .fontSize(16)
                            .fontColor('#333333')
                            .fontWeight(FontWeight.Bold)
                            .layoutWeight(1)
                          
                          // 折叠/展开图标
                          Text(this.isAnalysisExpanded ? '▲' : '▼')
                            .fontSize(14)
                            .fontColor('#4A90E2')
                            .fontWeight(FontWeight.Bold)
                            .margin({ left: 8 })
                            .rotate({ angle: this.isAnalysisExpanded ? 0 : 0 })
                            .animation({
                              duration: 300,
                              curve: Curve.EaseInOut
                            })
                        }
                        .width('100%')
                        .height(44)
                        .padding({ left: 16, right: 16 })
                        .backgroundColor('#F8F9FA')
                        .borderRadius(12)
                        .border({
                          width: 1,
                          color: '#E5E7EB'
                        })
                        .alignItems(VerticalAlign.Center)
                        .onClick(() => {
                          this.isAnalysisExpanded = !this.isAnalysisExpanded;
                        })

                        // 解析内容（可折叠，支持文本和图片混合显示）
                        if (this.isAnalysisExpanded) {
                          Column({ space: 12 }) {
                            if (this.getQuestionAnalysisPic(this.getCurrentQuestion()!)) {
                              // 显示解析图片（优先显示图片版本）
                              Image(this.getQuestionAnalysisPic(this.getCurrentQuestion()!))
                                .width('100%')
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
                            } else {
                              // 渲染混合内容的解析
                              ForEach(this.parseAnalysisContent(), (item: ContentItem) => {
                                if (item.type === 'text') {
                                  // 显示文本内容
                                  Text(item.content)
                                    .fontSize(15)
                                    .fontColor('#374151')
                                    .lineHeight(22)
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
                                } else if (item.type === 'gap') {
                                  // 显示填空项（底部横线），content表示横线数量
                                  Text(this.generateGapText(item.content))
                                    .fontSize(15)
                                    .fontColor('#666666')
                                    .fontWeight(FontWeight.Medium)
                                    .lineHeight(22)
                                    .textAlign(TextAlign.Start)
                                    .fontFamily('monospace') // 使用等宽字体让横线更整齐
                                    .letterSpacing(1) // 字符间距
                                    .margin({ top: 4, bottom: 4 })
                                }
                              })
                            }
                          }
                          .width('100%')
                          .padding(16)
                          .backgroundColor('#F9FAFB')
                          .borderRadius(12)
                          .border({
                            width: 1,
                            color: '#E5E7EB'
                          })
                          .alignItems(HorizontalAlign.Start)
                          .margin({ top: 8 })
                          .opacity(this.isAnalysisExpanded ? 1 : 0)
                          .animation({
                            duration: 300,
                            curve: Curve.EaseInOut
                          })
                        }
                      }
                      .width('100%')
                      .alignItems(HorizontalAlign.Start)
                      .margin({ bottom: 20 })
                    }

                    // 底部信息和操作区域 - 美化设计
                    Column() {

                      // 操作按钮
                      Button() {
                        Row() {
                          Text('📝')
                            .fontSize(14)
                            .margin({ right: 6 })
                          
                          Text('添加笔记')
                            .fontSize(14)
                            .fontColor('#4A90E2')
                            .fontWeight(FontWeight.Medium)
                        }
                        .alignItems(VerticalAlign.Center)
                        .justifyContent(FlexAlign.Center)
                      }
                      .width('100%')
                      .height(44)
                      .backgroundColor('#F0F8FF')
                      .borderRadius(8)
                      .margin({ bottom: 40 })
                      .border({
                        width: 1,
                        color: '#4A90E2'
                      })
                      .onClick(() => this.gotoAddErrorNote(this.getCurrentQuestion()!))
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Center)
                  }
                  .width('100%')
                  .padding(24)
                  .backgroundColor('#FFFFFF')
                  .borderRadius(16)
                  .alignItems(HorizontalAlign.Start)
                  .shadow({
                    radius: 16,
                    color: 'rgba(0, 0, 0, 0.08)',
                    offsetX: 0,
                    offsetY: 4
                  })
                  .border({
                    width: 1,
                    color: 'rgba(0, 0, 0, 0.05)'
                  })
                  .margin({ bottom: 120 }) // 为底部自评按钮留出空间
                }
              }
              .scrollable(ScrollDirection.Vertical)
              .scrollBar(BarState.Auto)
              .width('95%')
              .layoutWeight(1)
            }
          }
          .width('100%')
          .height('100%')
          .alignItems(HorizontalAlign.Center)
        } else {
          // 空状态
          Column() {
            Text('😊')
              .fontSize(48)
              .margin({ bottom: 16 })

            Text('暂无错题记录')
              .fontSize(16)
              .fontColor('#FFFFFF')
              .margin({ bottom: 8 })

            Text('继续努力，保持好成绩！')
              .fontSize(14)
              .fontColor('rgba(255, 255, 255, 0.8)')
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        }
      }
      .width('100%')
      .height('100%')
      .margin({ top: 70 })

      // 底部自评按钮区域 - 美化设计
      if (this.wrongQuestions.length > 0) {
        // 底部背景卡片
        Column() {
          // 当前题目已评价状态提示
          if (this.getCurrentEvaluation()) {
            Row() {
              Text('当前评价：')
                .fontSize(12)
                .fontColor('#666666')
                .margin({ right: 4 })
              
              Text(this.getCurrentEvaluation() === 'correct' ? '✅ 答对了' : 
                   this.getCurrentEvaluation() === 'partial' ? '🟡 部分对' : '❌ 答错了')
                .fontSize(12)
                .fontColor(this.getCurrentEvaluation() === 'correct' ? '#28A745' : 
                           this.getCurrentEvaluation() === 'partial' ? '#FFA500' : '#DC3545')
                .fontWeight(FontWeight.Medium)
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .margin({ bottom: 12 })
          }

          // 三个自评按钮
          Row({ space: 8 }) {
            // 答对了按钮
            Button() {
              Column() {
                Text('✅')
                  .fontSize(18)
                  .margin({ bottom: 4 })
                
                Text('答对了')
                  .fontSize(13)
                  .fontColor(this.getCurrentEvaluation() === 'correct' ? '#FFFFFF' : '#28A745')
                  .fontWeight(FontWeight.Medium)
              }
              .alignItems(HorizontalAlign.Center)
            }
            .width('30%')
            .height(56)
            .backgroundColor(this.getCurrentEvaluation() === 'correct' ? 
              'linear-gradient(135deg, #28A745 0%, #20803F 100%)' : '#FFFFFF')
            .borderRadius(16)
            .border({
              width: 2,
              color: '#28A745'
            })
            .shadow({
              radius: this.getCurrentEvaluation() === 'correct' ? 8 : 4,
              color: this.getCurrentEvaluation() === 'correct' ? 
                'rgba(40, 167, 69, 0.3)' : 'rgba(40, 167, 69, 0.1)',
              offsetX: 0,
              offsetY: 4
            })
            .onClick(() => this.onUserEvaluation('correct'))

            // 部分对按钮
            Button() {
              Column() {
                Text('🟡')
                  .fontSize(18)
                  .margin({ bottom: 4 })
                
                Text('部分对')
                  .fontSize(13)
                  .fontColor(this.getCurrentEvaluation() === 'partial' ? '#FFFFFF' : '#FFA500')
                  .fontWeight(FontWeight.Medium)
              }
              .alignItems(HorizontalAlign.Center)
            }
            .width('30%')
            .height(56)
            .backgroundColor(this.getCurrentEvaluation() === 'partial' ? 
              'linear-gradient(135deg, #FFA500 0%, #E6940A 100%)' : '#FFFFFF')
            .borderRadius(16)
            .border({
              width: 2,
              color: '#FFA500'
            })
            .shadow({
              radius: this.getCurrentEvaluation() === 'partial' ? 8 : 4,
              color: this.getCurrentEvaluation() === 'partial' ? 
                'rgba(255, 165, 0, 0.3)' : 'rgba(255, 165, 0, 0.1)',
              offsetX: 0,
              offsetY: 4
            })
            .onClick(() => this.onUserEvaluation('partial'))

            // 答错了按钮
            Button() {
              Column() {
                Text('❌')
                  .fontSize(18)
                  .margin({ bottom: 4 })
                
                Text('答错了')
                  .fontSize(13)
                  .fontColor(this.getCurrentEvaluation() === 'wrong' ? '#FFFFFF' : '#DC3545')
                  .fontWeight(FontWeight.Medium)
              }
              .alignItems(HorizontalAlign.Center)
            }
            .width('30%')
            .height(56)
            .backgroundColor(this.getCurrentEvaluation() === 'wrong' ? 
              'linear-gradient(135deg, #DC3545 0%, #C82333 100%)' : '#FFFFFF')
            .borderRadius(16)
            .border({
              width: 2,
              color: '#DC3545'
            })
            .shadow({
              radius: this.getCurrentEvaluation() === 'wrong' ? 8 : 4,
              color: this.getCurrentEvaluation() === 'wrong' ? 
                'rgba(220, 53, 69, 0.3)' : 'rgba(220, 53, 69, 0.1)',
              offsetX: 0,
              offsetY: 4
            })
            .onClick(() => this.onUserEvaluation('wrong'))
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)


        }
        .width('85%')
        .padding({ left: 20, right: 20, top: 16, bottom: 16 })
        .backgroundColor('rgba(255, 255, 255, 0.95)')
        .borderRadius(16)
        .border({
          width: 1,
          color: 'rgba(0, 0, 0, 0.08)'
        })
        .shadow({
          radius: 12,
          color: 'rgba(0, 0, 0, 0.1)',
          offsetX: 0,
          offsetY: 4
        })
        .backdropBlur(10)
        .position({
          x: '50%',
          y: '100%'
        })
        .translate({
          x: '-50%',
          y: -108  // 距离底部108px（增加高度）
        })
        .zIndex(100)
      }

      // AI智能助手悬浮按钮
      Stack() {
        // 外层光晕脉动效果
        Circle()
          .width(this.aiButtonPressed ? 72 : 68)
          .height(this.aiButtonPressed ? 72 : 68)
          .fill('#4A90E2')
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
          .fill('linear-gradient(135deg, rgba(74, 144, 226, 0.3) 0%, rgba(53, 122, 189, 0.3) 100%)')
          .blur(2)

        // 按钮主体
        Button() {
          Stack() {
            // 背景层
            Circle()
              .width(56)
              .height(56)
              .fill('linear-gradient(135deg, #4A90E2 0%, #357ABD 100%)')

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
          color: this.aiButtonPressed ? 'rgba(74, 144, 226, 0.3)' : 'rgba(74, 144, 226, 0.6)',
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
        x: -84,  // 距离右边84px（考虑新的尺寸）
        y: -160  // 距离底部160px
      })
      .zIndex(1000)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}