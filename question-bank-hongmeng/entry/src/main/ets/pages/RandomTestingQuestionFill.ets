// 真题练习答题界面
import { QuestionData } from '../common/QuestionInterfaces';
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';
import { JSON } from '@kit.ArkTS';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import { BusinessError } from '@ohos.base';
import { image } from '@kit.ImageKit';

// 定义上传图片的返回类型
interface UploadImageResponse {
  code: number;
  msg: string;
  data: string | string[]; // 支持字符串或字符串数组
}



// 定义接收参数的接口（真题练习专用）
interface RealExamParams {
  subjectId?: number;
  topicId?: number;
  subjectName?: string;
  questionType?: number;
  questionTypeName?: string;
  questionNum?: number;
  questionMethod?: number;
  recordId?: number; // 添加练习记录ID，用于再次练习
  mode?: string; // 添加模式字段，用于区分是否为再次练习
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

// 定义新的题目记录详情接口（对应新接口返回的数据结构）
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
  analysisTxt: string; // 解析文本版本
  answerTxt: string; // 答案文本版本
  optionsTxt: string; // 选项文本版本
  contentTxt: string; // 题目内容文本版本
  analysisPic: string; // 解析图片版本
  answerPic: string; // 答案图片版本
  optionsPic: string; // 选项图片版本
  contentPic: string; // 题目内容图片版本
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
  correctAnswer: string;
  analysis: string;
}

// 定义题目类型
enum QuestionType {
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
  userAnswerPath: string[];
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
  answerTime: string; // 答题时间（单位：秒），字符串格式，不含中文
  quesitonRecordDetailVoList: TestEndQuestionDetail[];
}

// 定义完成答题题目详情接口
interface TestEndQuestionDetail {
  questionId: number;
  userAnswer: string; // 固定为空字符串，用于接口兼容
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

// 定义再次练习接口参数
interface TestRestartParams {
  recordId: number;
}

// 定义再次练习接口响应
interface TestRestartResponse {
  code: number;
  msg: string;
  data: QuestionRecordData;
}

// 定义答题完成页面参数接口
interface AnswerCompleteParams {
  totalQuestions: number;                      // 总题目数
  usedTime: string;                           // 用时
  subjectName: string;                        // 科目名称
  questionTypeName: string;                   // 题型名称
  questionType?: number;                      // 题目类型：3-填空，4-简答等
  correctCount?: number;                      // 答对题数（可选）
  wrongCount?: number;                        // 答错题数（可选）
  recordId?: number;                          // 练习记录ID（用于错题回顾）
  recordTitle?: string;                       // 答题记录标题
  quesitonRecordDetailVoList: TestEndQuestionDetail[]; // 用户答题记录详情
}

@Entry
@Component
struct BlankPracticeQuestions {
  // 接收路由参数
  @State params: RealExamParams = router.getParams() as RealExamParams;

  // 题目数据状态
  @State questions: QuestionRecordDetail[] = [];
  @State totalQuestions: number = 0;
  @State loading: boolean = false;
  @State recordId: number = 0; // 添加记录ID

  // 答题相关状态
  @State currentQuestionIndex: number = 0; // 当前题目索引
  @State userAnswers: string[] = []; // 用户答案数组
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
  @State showExitDialog: boolean = false; // 是否显示退出确认弹窗
  @State exitLoading: boolean = false; // 退出时的加载状态
  @State showImagePreview: boolean = false; // 是否显示图片预览弹窗
  @State previewImageUrl: string = ''; // 预览图片的URL
  @State showHandwriteDialog: boolean = false; // 是否显示手写弹窗
  @State currentGapIndex: number = -1; // 当前填空项索引
  // 添加新的填空选项弹窗状态
  @State showGapOptionDialog: boolean = false; // 是否显示填空选项弹窗
  @State gapInputText: string = ''; // 填空框输入的文本
  @State selectedInputMode: 'text' | 'handwrite' = 'text'; // 当前选择的输入模式

  // 计时器相关状态
  @State currentTime: string = '00:00'; // 当前计时显示
  @State timer: number = -1; // 计时器ID

  // 手写相关状态
  private canvasContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(); // Canvas上下文
  private offscreenCanvas: OffscreenCanvas = new OffscreenCanvas(300, 200); // 离屏Canvas用于保存
  private offscreenContext: OffscreenCanvasRenderingContext2D = this.offscreenCanvas.getContext("2d"); // 离屏Canvas上下文
  @State isDrawing: boolean = false; // 是否正在绘制
  @State handwriteImageUrl: string = ''; // 手写生成的图片URL
  private lastX: number = 0; // 上一次触摸的X坐标
  private lastY: number = 0; // 上一次触摸的Y坐标
  private canvasWidth: number = 300; // 画布宽度
  private canvasHeight: number = 200; // 画布高度
  @State gapHandwriteImages: Map<string, string> = new Map(); // 存储每个题目每个填空框的手写图片，key格式: "题目索引_填空索引"
  @State gapTextAnswers: Map<string, string> = new Map(); // 存储每个题目每个填空框的文字答案，key格式: "题目索引_填空索引"

  // 收藏相关状态
  @State collectUpdateFlag: number = 0; // 收藏状态更新标志，用于强制触发UI更新
  @State currentQuestionCollected: boolean = false; // 当前题目的收藏状态
  // @State isCollected: boolean = false; // 移除单个收藏状态，改为使用题目列表中的hasFav字段

  // 添加答题进度统计状态
  @State answeredCount: number = 0;  // 已答题数量
  @State reviewedCount: number = 0;  // 已刷题数量（查看过的题目数量）

  aboutToAppear() {
    // 记录开始答题时间
    this.startTime = Date.now();

    // 启动计时器
    this.startTimer();

    // 初始化已刷题数量（第一题自动算作已刷）
    this.reviewedCount = 1;

    // 打印接收到的参数
    console.info('随机练习页面接收到的参数：', JSON.stringify(this.params));

    // 获取题目数据
    this.fetchQuestionData();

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

  // 获取题目数据
  async fetchQuestionData() {
    try {
      this.loading = true;

      let result: QuestionRecordResponse | TestRestartResponse;

      // 判断是否为再次练习模式
      if (this.params.mode === 'restart' && this.params.recordId) {
        // 再次练习模式，调用testReStart接口
        console.info('再次练习模式，记录ID：', this.params.recordId);

        const restartParams: TestRestartParams = {
          recordId: this.params.recordId
        };

        result = await RequestAxios.get<TestRestartResponse>('/service/question/testReStart', restartParams);
        console.log('随机练习再次练习接口返回结果：', JSON.stringify(result));
      } else {
        // 普通练习模式，调用testStart接口
        const params: RealExamRecordParams = {
          subjectId: this.params.subjectId || 0,
          topicId: this.params.topicId || 0,
          questionType: this.params.questionType || 0,
          questionNum: this.params.questionNum || 0,
          questionMethod: this.params.questionMethod || 0
        };

        console.info('请求题目列表参数：', JSON.stringify(params));
        result = await RequestAxios.get<QuestionRecordResponse>('/service/question/testStart', params);
        console.log('题目列表接口返回结果：', JSON.stringify(result));
      }

      if (result.code === 200 && result.data && result.data.quesitonRecordDetailVoList) {
        this.questions = result.data.quesitonRecordDetailVoList;

        // 为每个题目初始化hasFav字段，如果接口没有返回该字段则设置为false
        this.questions.forEach(question => {
          if (question.hasFav === undefined || question.hasFav === null) {
            question.hasFav = false;
          }
        });

        this.totalQuestions = this.questions.length;
        this.recordId = result.data.recordId || 0;

        // 初始化用户答案数组
        this.userAnswers = new Array(this.totalQuestions).fill('');

        // 初始化图片数组
        this.allQuestionImages = new Array(this.totalQuestions).fill(null).map(() => []);

        // 初始化上传图片URL数组
        this.uploadedImageUrls = new Array(this.totalQuestions).fill(null).map(() => []);

        // 更新当前题目状态
        this.updateCurrentQuestionState();

        console.log(`成功加载 ${this.totalQuestions} 道题目，记录ID: ${this.recordId}`);

        if (this.totalQuestions === 0) {
          promptAction.showToast({
            message: '暂无题目数据',
            duration: 3000
          });
        }
      } else {
        console.error('获取题目失败：', result.msg);
        promptAction.showToast({
          message: result.msg || '获取题目失败',
          duration: 3000
        });
      }
    } catch (error) {
      console.error('获取题目异常：', error);
      promptAction.showToast({
        message: '网络异常，请稍后重试',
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

      // 上传已完成的答题记录
      await this.submitPartialAnswers();

      this.showExitDialog = false;
      router.back();
    } catch (error) {
      console.error('退出时上传答题记录失败：', JSON.stringify(error));
      // 即使上传失败也允许退出
      this.showExitDialog = false;
      router.back();
    } finally {
      this.exitLoading = false; // 结束加载
    }
  }

  // 取消退出
  cancelExit(): void {
    this.showExitDialog = false;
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

  // 生成填空题的下划线文本
  generateGapText(content: string): string {
    const gapCount = parseInt(content) || 1; // 如果解析失败，默认显示1个下划线
    return '_'.repeat(gapCount * 2); // 每个空格用两个下划线表示，视觉效果更好
  }

  // 获取正确格式的图片URL
  private getImageUrl(imageUrl: string | undefined): string {
    if (!imageUrl) {
      return '';
    }
    // 如果是服务器URL（以http开头），直接返回
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }
    // 如果是本地文件路径，添加file://前缀（兼容旧数据）
    return imageUrl.startsWith('file://') ? imageUrl : `file://${imageUrl}`;
  }

  // 打开填空选项弹窗
  openGapOptionDialog(gapIndex: number): void {
    this.currentGapIndex = gapIndex;
    this.showGapOptionDialog = true;
    
    // 检查是否已有文字答案，如果有则预填到输入框
    const gapKey = this.generateGapKey(this.currentQuestionIndex, gapIndex);
    if (this.gapTextAnswers.has(gapKey)) {
      this.gapInputText = this.gapTextAnswers.get(gapKey) || '';
      this.selectedInputMode = 'text';
    } else {
      this.gapInputText = '';
      this.selectedInputMode = 'text';
    }
  }

  // 打开手写弹窗
  openHandwriteDialog(gapIndex: number): void {
    this.currentGapIndex = gapIndex;
    this.showHandwriteDialog = true;
    this.handwriteImageUrl = '';
    
    // 重置Canvas状态
    setTimeout(() => {
      this.initializeCanvas();
    }, 100);
  }

  // 选择输入框方式（不关闭弹窗，只是切换到输入模式）
  selectInputOption(): void {
    // 保持弹窗打开，让用户在同一个弹窗中进行文字输入
  }

  // 选择手绘方式
  selectHandwriteOption(): void {
    this.showGapOptionDialog = false;
    this.openHandwriteDialog(this.currentGapIndex);
  }

  // 检查填空框是否有文字答案
  hasGapTextAnswer(questionIndex: number, gapIndex: number): boolean {
    const gapKey = this.generateGapKey(questionIndex, gapIndex);
    return this.gapTextAnswers.has(gapKey);
  }

  // 检查填空框是否有手写图片
  hasGapHandwriteImage(questionIndex: number, gapIndex: number): boolean {
    const gapKey = this.generateGapKey(questionIndex, gapIndex);
    return this.gapHandwriteImages.has(gapKey);
  }

  // 获取填空框的文字答案
  getGapTextAnswer(questionIndex: number, gapIndex: number): string {
    const gapKey = this.generateGapKey(questionIndex, gapIndex);
    return this.gapTextAnswers.get(gapKey) || '';
  }

  // 获取填空框的手写图片URL
  getGapHandwriteImageUrl(questionIndex: number, gapIndex: number): string {
    const gapKey = this.generateGapKey(questionIndex, gapIndex);
    const imageUrl = this.gapHandwriteImages.get(gapKey);
    return imageUrl ? this.getImageUrl(imageUrl) : '';
  }

  // 确认文本输入
  confirmTextInput(): void {
    if (this.gapInputText.trim() !== '' && this.currentGapIndex >= 0) {
      // 保存文本答案到相应的填空框
      const gapKey = this.generateGapKey(this.currentQuestionIndex, this.currentGapIndex);
      this.gapTextAnswers.set(gapKey, this.gapInputText.trim());
      
      // 更新状态以触发UI刷新
      this.gapTextAnswers = new Map(this.gapTextAnswers);
      
      // 如果该填空框之前有手写图片，则清除手写图片（文字和手写互斥）
      if (this.gapHandwriteImages.has(gapKey)) {
        this.gapHandwriteImages.delete(gapKey);
        this.gapHandwriteImages = new Map(this.gapHandwriteImages);
      }
      
      // 更新答题计数
      this.updateAnsweredCount();
      
      promptAction.showToast({
        message: `已输入：${this.gapInputText}`,
        duration: 2000
      });
    }
    this.showGapOptionDialog = false;
    this.gapInputText = '';
    this.selectedInputMode = 'text';
  }

  // 初始化Canvas
  private initializeCanvas(): void {
    console.log('正在初始化Canvas...');
    
    // 初始化显示Canvas
    this.canvasContext.clearRect(0, 0, this.canvasWidth, this.canvasHeight);
    this.canvasContext.fillStyle = '#FFFFFF';
    this.canvasContext.fillRect(0, 0, this.canvasWidth, this.canvasHeight);
    this.canvasContext.strokeStyle = '#333333';
    this.canvasContext.lineWidth = 3;
    this.canvasContext.lineCap = 'round';
    this.canvasContext.lineJoin = 'round';
    
    // 初始化离屏Canvas
    try {
      this.offscreenCanvas = new OffscreenCanvas(this.canvasWidth, this.canvasHeight);
      this.offscreenContext = this.offscreenCanvas.getContext("2d");
      
      this.offscreenContext.fillStyle = '#FFFFFF';
      this.offscreenContext.fillRect(0, 0, this.canvasWidth, this.canvasHeight);
      this.offscreenContext.strokeStyle = '#333333';
      this.offscreenContext.lineWidth = 3;
      this.offscreenContext.lineCap = 'round';
      this.offscreenContext.lineJoin = 'round';
      
      console.log('离屏Canvas初始化完成');
    } catch (error) {
      console.error('初始化离屏Canvas失败:', error);
    }
    
    console.log('Canvas初始化完成');
  }

  // 关闭手写弹窗
  closeHandwriteDialog(): void {
    this.showHandwriteDialog = false;
    this.currentGapIndex = -1;
    this.clearCanvas();
  }

  // 确认手写内容
  async confirmHandwrite(): Promise<void> {
    if (this.canvasContext) {
      // 生成图片
      await this.generateHandwriteImage();
      
      // 直接显示预览图
      if (this.currentGapIndex >= 0) {
        const gapKey = this.generateGapKey(this.currentQuestionIndex, this.currentGapIndex);
        const imageUrl = this.gapHandwriteImages.get(gapKey);
        if (imageUrl) {
          // 直接使用服务器返回的图片URL进行预览
          this.previewImageUrl = imageUrl;
          this.showImagePreview = true;
          console.log(`自动预览手写图片: ${imageUrl}`);
        }
      }
    }
    this.closeHandwriteDialog();
  }

  // 清空画布
  clearCanvas(): void {
    try {
      // 清空显示Canvas
      this.canvasContext.clearRect(0, 0, this.canvasWidth, this.canvasHeight);
      this.canvasContext.fillStyle = '#FFFFFF';
      this.canvasContext.fillRect(0, 0, this.canvasWidth, this.canvasHeight);
      this.canvasContext.strokeStyle = '#333333';
      this.canvasContext.lineWidth = 3;
      this.canvasContext.lineCap = 'round';
      this.canvasContext.lineJoin = 'round';
      
      // 同时清空离屏Canvas
      if (this.offscreenContext) {
        this.offscreenContext.clearRect(0, 0, this.canvasWidth, this.canvasHeight);
        this.offscreenContext.fillStyle = '#FFFFFF';
        this.offscreenContext.fillRect(0, 0, this.canvasWidth, this.canvasHeight);
        this.offscreenContext.strokeStyle = '#333333';
        this.offscreenContext.lineWidth = 3;
        this.offscreenContext.lineCap = 'round';
        this.offscreenContext.lineJoin = 'round';
      }
    } catch (error) {
      console.error('清空画布失败:', error);
    }
  }

  // 删除填空框的文字答案
  deleteGapTextAnswer(gapIndex: number): void {
    try {
      const gapKey = this.generateGapKey(this.currentQuestionIndex, gapIndex);
      
      if (this.gapTextAnswers.has(gapKey)) {
        // 从Map中移除文字答案
        this.gapTextAnswers.delete(gapKey);
        
        // 更新状态以触发UI刷新
        this.gapTextAnswers = new Map(this.gapTextAnswers);
        
        // 更新答题计数
        this.updateAnsweredCount();
        
        promptAction.showToast({
          message: '文字答案已删除',
          duration: 2000
        });
        
        console.log(`填空框${gapIndex}的文字答案已删除`);
      }
    } catch (error) {
      console.error('删除文字答案失败:', error);
      promptAction.showToast({
        message: '删除失败',
        duration: 2000
      });
    }
  }

  // 删除填空框的手写图片
  deleteGapImage(gapIndex: number): void {
    try {
      // 获取图片URL
      const gapKey = this.generateGapKey(this.currentQuestionIndex, gapIndex);
      const imageUrl = this.gapHandwriteImages.get(gapKey);
      
      if (imageUrl) {
        // 从Map中移除
        this.gapHandwriteImages.delete(gapKey);
        
        // 更新状态以触发UI刷新
        this.gapHandwriteImages = new Map(this.gapHandwriteImages);
        
        // 更新答题计数
        this.updateAnsweredCount();
        
        promptAction.showToast({
          message: '手写内容已删除',
          duration: 2000
        });
        
        console.log(`填空框${gapIndex}的手写图片已删除: ${imageUrl}`);
      }
    } catch (error) {
      console.error('删除手写图片失败:', error);
      promptAction.showToast({
        message: '删除失败',
        duration: 2000
      });
    }
  }

  // 预览手写图片
  previewGapImage(gapIndex: number): void {
    const gapKey = this.generateGapKey(this.currentQuestionIndex, gapIndex);
    const imageUrl = this.gapHandwriteImages.get(gapKey);
    if (imageUrl) {
      if (imageUrl.trim() !== '') {
        // 直接使用服务器返回的图片URL进行预览
        this.previewImageUrl = imageUrl;
        this.showImagePreview = true;
        console.log(`预览手写图片: ${imageUrl}`);
      } else {
        promptAction.showToast({
          message: '图片地址无效',
          duration: 2000
        });
        
        // 清理无效的图片记录
        this.gapHandwriteImages.delete(gapKey);
        this.gapHandwriteImages = new Map(this.gapHandwriteImages);
      }
    } else {
      promptAction.showToast({
        message: '图片不存在',
        duration: 2000
      });
    }
  }

  // 生成手写图片
  async generateHandwriteImage(): Promise<void> {
    try {
      // 显示上传进度提示
      promptAction.showToast({
        message: '正在保存手写内容...',
        duration: 1000
      });

      // 保存Canvas内容为图片文件
      const imagePath = await this.saveCanvasToFile();
      
      if (imagePath && this.currentGapIndex >= 0) {
        // 上传图片到服务器
        const uploadedImageUrl = await this.uploadHandwriteImage(imagePath);
        
        if (uploadedImageUrl && uploadedImageUrl.trim() !== '') {
          // 直接保存服务器返回的图片URL到对应的填空框
          const gapKey = this.generateGapKey(this.currentQuestionIndex, this.currentGapIndex);
          this.gapHandwriteImages.set(gapKey, uploadedImageUrl);
        
          // 如果该填空框之前有文字答案，则清除文字答案（文字和手写互斥）
          if (this.gapTextAnswers.has(gapKey)) {
            this.gapTextAnswers.delete(gapKey);
            this.gapTextAnswers = new Map(this.gapTextAnswers);
          }
        
          // 更新状态以触发UI刷新
          this.gapHandwriteImages = new Map(this.gapHandwriteImages);
        
          // 将手写答案标记保存到当前题目的答案中（用于界面显示）
          this.userAnswers[this.currentQuestionIndex] = `[手写答案]_${this.currentGapIndex}`;
          this.updateAnsweredCount();
        
          console.log(`填空框${this.currentGapIndex}的手写图片已上传: ${uploadedImageUrl}`);
          console.log(`本地路径: ${imagePath}`);
        
          // 清理本地临时文件
          try {
            if (fs.accessSync(imagePath)) {
              fs.unlinkSync(imagePath);
              console.log(`已清理本地临时文件: ${imagePath}`);
            }
          } catch (cleanupError) {
            console.warn(`清理临时文件失败: ${cleanupError}`);
          }
        
          promptAction.showToast({
            message: '手写内容已保存并上传',
            duration: 2000
          });
        } else {
          throw new Error('上传图片失败');
        }
      } else {
        throw new Error('保存图片失败');
      }
    } catch (error) {
      console.error('生成手写图片失败:', error);
      promptAction.showToast({
        message: '保存失败，请重试',
        duration: 2000
      });
    }
  }

    // 上传手写图片到服务器
  private async uploadHandwriteImage(localImagePath: string): Promise<string> {
    try {
      // 从本地路径提取文件名
      const fileName = localImagePath.split('/').pop() || `handwrite_${Date.now()}.jpg`;
      const fileType = 'jpg';
      
      console.log(`开始上传手写图片: ${fileName}`);
      
      // 调用上传接口（使用题目专用的上传接口）
      const result = await RequestAxios.uploadImageQuestion(localImagePath, fileName, fileType);
      
      // 解析返回结果
      if (result && result.body) {
        const response = JSON.parse(result.body.toString()) as UploadImageResponse;
        
        if (response.code === 200 && response.data) {
          const uploadedUrl: string = Array.isArray(response.data) ? response.data[0] : response.data;
          console.log(`手写图片上传成功: ${uploadedUrl}`);
          return uploadedUrl;
        } else {
          console.error('上传失败:', response.msg);
          return ''; // 上传失败时返回空字符串
        }
      } else {
        console.error('上传接口返回数据格式错误:', result);
        return ''; // 接口返回格式错误时返回空字符串
      }
    } catch (error) {
      console.error('上传手写图片失败:', error);
      return ''; // 异常情况下返回空字符串
    }
  }

  // 保存Canvas内容到本地文件
  private async saveCanvasToFile(): Promise<string> {
    try {
      // 获取应用缓存目录
      const context = getContext(this);
      const cacheDir = context.cacheDir;
      
      // 生成唯一文件名
      const fileName = `handwrite_${this.currentQuestionIndex}_${this.currentGapIndex}_${Date.now()}.jpg`;
      const filePath = `${cacheDir}/${fileName}`;
      
      try {
        // 直接从离屏Canvas获取PixelMap（已包含手写内容）
        const pixelMap = this.offscreenContext.getPixelMap(0, 0, this.canvasWidth, this.canvasHeight);
        
        // 将PixelMap转换为图片buffer
        const imgBuffer = await this.transferPixelMap2Buffer(pixelMap);
        
        // 写入文件
        const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY);
        fs.writeSync(file.fd, imgBuffer);
        fs.closeSync(file);
        
        // 释放PixelMap资源
        pixelMap.release();
        
        console.log(`手写图片已保存到: ${filePath}`);
        return filePath;
        
      } catch (canvasError) {
        console.error('OffscreenCanvas保存失败，使用备用方案:', canvasError);
        
        // 备用方案：创建一个简单的手写标记图片
        const imgBuffer = await this.createSimpleHandwriteImage();
        const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY);
        fs.writeSync(file.fd, imgBuffer);
        fs.closeSync(file);
        
        console.log(`使用备用方案保存图片到: ${filePath}`);
        return filePath;
      }
      
    } catch (error) {
      console.error('保存Canvas到文件失败:', error);
      return '';
    }
  }

  // PixelMap转Buffer（参考提供的代码）
  private transferPixelMap2Buffer(pixelMap: image.PixelMap): Promise<ArrayBuffer> {
    return new Promise((resolve, reject) => {
      let packOpts: image.PackingOption = { format: 'image/jpeg', quality: 98 };
      // 创建ImagePacker实例
      const imagePackerApi = image.createImagePacker();
      imagePackerApi.packing(pixelMap, packOpts).then((buffer: ArrayBuffer) => {
        resolve(buffer);
      }).catch((err: BusinessError) => {
        console.error('transferPixelMap2Buffer失败:', JSON.stringify(err));
        reject(err);
      });
    });
  }

  // 创建简单的手写标记图片（备用方案）
  private async createSimpleHandwriteImage(): Promise<ArrayBuffer> {
    try {
      // 使用OffscreenCanvas创建一个简单的手写标记图片
      const offCanvas = new OffscreenCanvas(this.canvasWidth, this.canvasHeight);
      const offContext = offCanvas.getContext("2d");
      
      // 设置白色背景
      offContext.fillStyle = '#FFFFFF';
      offContext.fillRect(0, 0, this.canvasWidth, this.canvasHeight);
      
      // 绘制一个简单的手写标记
      offContext.strokeStyle = '#333333';
      offContext.lineWidth = 3;
      offContext.lineCap = 'round';
      
      // 绘制一个简单的"手写"字样
      offContext.beginPath();
      offContext.moveTo(50, 80);
      offContext.lineTo(80, 60);
      offContext.lineTo(110, 80);
      offContext.moveTo(130, 60);
      offContext.lineTo(130, 100);
      offContext.lineTo(160, 80);
      offContext.stroke();
      
      // 添加文字说明
      offContext.fillStyle = '#666666';
      offContext.font = '16px sans-serif';
      offContext.fillText('手写内容', 100, 130);
      
      // 获取PixelMap
      const pixelMap = offContext.getPixelMap(0, 0, this.canvasWidth, this.canvasHeight);
      
      // 转换为Buffer
      const buffer = await this.transferPixelMap2Buffer(pixelMap);
      
      // 释放资源
      pixelMap.release();
      
      return buffer;
    } catch (error) {
      console.error('创建简单手写图片失败:', error);
      // 如果还是失败，返回一个最小的JPEG文件头
      return new ArrayBuffer(0);
    }
  }

  // 开始绘制
  startDrawing(x: number, y: number): void {
    console.log(`开始绘制: (${x}, ${y})`);
    this.isDrawing = true;
    this.lastX = x;
    this.lastY = y;
  }

  // 绘制过程
  drawing(x: number, y: number): void {
    if (!this.isDrawing) return;
    
    console.log(`绘制线条: 从(${this.lastX}, ${this.lastY}) 到 (${x}, ${y})`);
    
    try {
      // 在显示Canvas上绘制
      this.canvasContext.strokeStyle = '#333333';
      this.canvasContext.lineWidth = 3;
      this.canvasContext.lineCap = 'round';
      this.canvasContext.beginPath();
      this.canvasContext.moveTo(this.lastX, this.lastY);
      this.canvasContext.lineTo(x, y);
      this.canvasContext.stroke();
      
      // 同时在离屏Canvas上绘制（用于保存）
      if (this.offscreenContext) {
        this.offscreenContext.strokeStyle = '#333333';
        this.offscreenContext.lineWidth = 3;
        this.offscreenContext.lineCap = 'round';
        this.offscreenContext.beginPath();
        this.offscreenContext.moveTo(this.lastX, this.lastY);
        this.offscreenContext.lineTo(x, y);
        this.offscreenContext.stroke();
      }
      
      console.log('绘制命令已执行');
    } catch (error) {
      console.error('绘制过程出错:', error);
    }
    
    // 更新最后位置
    this.lastX = x;
    this.lastY = y;
  }

  // 结束绘制
  stopDrawing(): void {
    console.log('结束绘制');
    this.isDrawing = false;
  }




  // 上一题
  gotoPreviousQuestion() {
    if (this.currentQuestionIndex > 0) {
      // 记录已刷题数量（点击上一题也算刷了一题）
      this.updateReviewedCount();

      this.currentQuestionIndex--;
      this.updateCurrentQuestionState();
    }
  }

  // 下一题
  gotoNextQuestion() {
    // 检查是否已选择答案 - 使用统一的hasCurrentAnswer方法
    if (this.currentQuestionIndex < this.totalQuestions - 1 && this.hasCurrentAnswer()) {
      // 记录已刷题数量（点击下一题算刷了一题）
      this.updateReviewedCount();

      this.currentQuestionIndex++;
      this.updateCurrentQuestionState();
    }
  }



  // 更新当前题目状态
  updateCurrentQuestionState() {
    if (this.questions.length > 0) {
      // 暂时隐藏文字输入和图片上传相关状态更新，后续可能需要使用
      /*
      const currentAnswer = this.userAnswers[this.currentQuestionIndex] || '';

      if (this.isCurrentQuestionNeedInput()) {
        // 填空题或简答题：使用输入框
        this.inputAnswer = currentAnswer;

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
      } else {
        // 其他题型：清空所有状态
        this.inputAnswer = ''; // 清空输入框状态
        this.selectedImages = []; // 清空图片状态
      }
      */

      // 更新当前题目的收藏状态
      this.currentQuestionCollected = this.questions[this.currentQuestionIndex].hasFav || false;

      // 清理手写弹窗状态，避免串题
      this.showHandwriteDialog = false;
      this.currentGapIndex = -1;

      // 更新答题统计
      this.updateAnsweredCount();
      this.updateReviewedCount();
    }
  }



  // 解析题目内容JSON字符串
  parseQuestionContent(): ContentItem[] {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      try {
        return JSON.parse(question.content) as ContentItem[];
      } catch (error) {
        console.error('解析题目内容失败:', error);
        // 如果解析失败，返回原始内容
        return [{
          index: 1,
          type: 'text',
          content: question.content
        }];
      }
    }
    return [];
  }

  // 获取当前题目内容（保持向后兼容）
  getCurrentQuestionContent(): string {
    const contentItems = this.parseQuestionContent();
    return contentItems.map(item => item.content).join('\n');
  }



  // 获取当前题目内容图片URL
  getCurrentQuestionContentPic(): string {
    console.info('当前题目内容图片URL：', JSON.stringify(this.questions[this.currentQuestionIndex].questionId));
    console.info('当前题目内容图片URL：', this.currentQuestionIndex);
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      const contentPic = question.contentPic || '';
      // 判断是否是有效的HTTP/HTTPS链接
      if (contentPic && (contentPic.startsWith('http://') || contentPic.startsWith('https://'))) {
        return contentPic;
      }
    }
    return '';
  }



  // 获取题目类型名称
  getQuestionTypeName(questionType: string): string {
    switch (questionType) {
      case '3':
        return '填空题';
      case '4':
        return '简答题';
      default:
        return '填空题';
    }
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
    console.log('开始检查所有题目是否都已答题');
    console.log(`总题目数量: ${this.questions.length}`);
    
    // 检查每个题目是否都有手写答案
    for (let i = 0; i < this.questions.length; i++) {
      const question = this.questions[i];
      console.log(`检查题目${i + 1}，题型: ${question.questionType}`);
      
      // 对于填空题和简答题，检查是否有手写图片、文字答案或上传的图片
      if (this.questions[i].questionType === '3' || this.questions[i].questionType === '4') {
        const hasHandwriteAnswer = this.hasHandwriteForQuestion(i);
      const hasTextAnswer = this.userAnswers[i] && this.userAnswers[i] !== '';
      const hasUploadedImages = this.uploadedImageUrls[i] && this.uploadedImageUrls[i].length > 0;

        console.log(`题目${i + 1}答题状态: 手写图片=${hasHandwriteAnswer}, 文字答案=${hasTextAnswer}, 上传图片=${hasUploadedImages}`);
        console.log(`题目${i + 1}文字答案内容: "${this.userAnswers[i] || ''}"`);
        console.log(`题目${i + 1}上传图片数量: ${this.uploadedImageUrls[i] ? this.uploadedImageUrls[i].length : 0}`);
        
        // 如果该题目没有任何形式的答案，返回false
        if (!hasHandwriteAnswer && !hasTextAnswer && !hasUploadedImages) {
          console.log(`题目${i + 1}未完成答题，返回false`);
          return false;
        }
        
        console.log(`题目${i + 1}已完成答题`);
      } else {
        // 对于其他题型（如选择题），检查是否有文字答案
        const hasTextAnswer = this.userAnswers[i] && this.userAnswers[i] !== '';
        console.log(`题目${i + 1}答题状态: 文字答案=${hasTextAnswer}`);
        console.log(`题目${i + 1}文字答案内容: "${this.userAnswers[i] || ''}"`);
        
        if (!hasTextAnswer) {
          console.log(`题目${i + 1}未完成答题，返回false`);
          return false;
        }
        
        console.log(`题目${i + 1}已完成答题`);
      }
    }
    
    console.log('所有题目都已完成答题，返回true');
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
      // 对于填空题和简答题，检查是否有手写图片、文字答案或上传的图片
      if (this.questions[i].questionType === '3' || this.questions[i].questionType === '4') {
        const hasHandwriteAnswer = this.hasHandwriteForQuestion(i);
      const hasTextAnswer = this.userAnswers[i] && this.userAnswers[i] !== '';
      const hasUploadedImages = this.uploadedImageUrls[i] && this.uploadedImageUrls[i].length > 0;

        if (hasHandwriteAnswer || hasTextAnswer || hasUploadedImages) {
          completedCount++;
        }
      } else {
        // 对于其他题型（如选择题），检查是否有文字答案
        const hasTextAnswer = this.userAnswers[i] && this.userAnswers[i] !== '';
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

  // 收藏当前题目
  async collectCurrentQuestion() {
    if (this.questions.length === 0 || this.currentQuestionIndex >= this.questions.length) {
      return;
    }

    try {
      const currentQuestion = this.questions[this.currentQuestionIndex];
      const params: CollectParams = {
        collectType: 1, // 题目收藏类型固定为1
        sourceId: currentQuestion.questionId,
      };

      console.info('收藏题目参数：', JSON.stringify(params));

      // 使用统一的收藏接口
      const result = await RequestAxios.post<CollectResponse>('/service/collect', params);

      console.log('收藏题目接口返回结果：', JSON.stringify(result));

      if (result.code === 200) {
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

  // 取消收藏当前题目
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

  // 提交部分答题记录（用于退出时上传）
  async submitPartialAnswers(): Promise<void> {
    try {
      // 只提交已回答的题目（包括文字答案或图片答案）
      const answeredQuestions: TestEndQuestionDetail[] = [];

      for (let i = 0; i < this.questions.length; i++) {
        // 检查是否有任何形式的答案（文字答案或手绘图片）
        let hasAnyAnswer = false;
        
        // 检查是否有填空框答案
        for (let gapIndex = 0; gapIndex < 10; gapIndex++) {
          const gapKey = `${i}_${gapIndex}`;
          if (this.gapTextAnswers.has(gapKey) || this.gapHandwriteImages.has(gapKey)) {
            hasAnyAnswer = true;
            break;
          }
        }

        if (hasAnyAnswer) {
          // 构建答题路径数组，按答题顺序排列
          const userAnswerPath: string[] = [];
          
          // 收集该题目所有填空框的答案，按填空框顺序
          const gapAnswers: string[] = [];
          
          // 遍历所有可能的填空框（假设最多10个填空框）
          for (let gapIndex = 0; gapIndex < 10; gapIndex++) {
            const gapKey = `${i}_${gapIndex}`;
            
            // 优先检查文字答案
            if (this.gapTextAnswers.has(gapKey)) {
              const textAnswer = this.gapTextAnswers.get(gapKey);
              if (textAnswer && textAnswer.trim() !== '') {
                gapAnswers.push(textAnswer.trim());
                continue;
              }
            }
            
            // 如果没有文字答案，检查手绘图片
            if (this.gapHandwriteImages.has(gapKey)) {
              const imageUrl = this.gapHandwriteImages.get(gapKey);
              if (imageUrl) {
                gapAnswers.push(imageUrl);
                continue;
              }
            }
          }
          
          // 将填空框答案添加到路径数组
          userAnswerPath.push(...gapAnswers);

          const detail: TestEndQuestionDetail = {
            questionId: this.questions[i].questionId,
            userAnswer: '', // 固定为空字符串，用于接口兼容
            userAnswerPath: userAnswerPath // 按答题顺序排列的答案路径数组
          };
          answeredQuestions.push(detail);
        }
      }

      // 如果没有任何答题记录，直接返回
      if (answeredQuestions.length === 0) {
        console.log('没有答题记录需要上传');
        return;
      }

      // 计算当前已用时间（单位：秒）
      const currentTime = Date.now();
      const usedTimeSeconds = Math.floor((currentTime - this.startTime) / 1000);

      const params: TestEndParams = {
        recordId: this.recordId,
        answerTime: usedTimeSeconds.toString(), // 答题时间（单位：秒），字符串格式
        quesitonRecordDetailVoList: answeredQuestions
      };

      console.info('提交部分答题记录参数：', JSON.stringify(params));

      // 使用专门的部分提交接口，或者在原接口基础上添加标识
      // 这里先尝试使用原接口，如果需要区分可以改为 '/service/question/testPartialEnd'
      const result = await RequestAxios.post<TestEndResponse>('/service/question/testEnd', params);

      console.log('提交部分答题记录接口返回结果：', JSON.stringify(result));

      if (result.code === 200) {
        console.log(`成功上传 ${answeredQuestions.length} 道题目的答题记录`);
        promptAction.showToast({
          message: `已保存答题记录`,
          duration: 2000
        });
      } else {
        console.error('提交部分答题记录失败：', result.msg);
        promptAction.showToast({
          message: '保存答题记录失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('提交部分答题记录请求失败：', JSON.stringify(error));
    }
  }

  // 完成答题
  async finishTest() {
    try {
      console.log('finishTest方法被调用');
      
      // 检查是否所有题目都已答题
      if (!this.isAllQuestionsAnswered()) {
        console.log('检查结果：存在未完成的题目，显示提示');
        promptAction.showToast({
          message: '请完成所有题目后再提交',
          duration: 3000
        });
        return;
      }

      console.log('检查结果：所有题目都已完成，开始构建提交参数');

      // 构建提交参数（用于传递给完成页面）
      const questionDetails: TestEndQuestionDetail[] = [];
      for (let i = 0; i < this.questions.length; i++) {
        // 构建答题路径数组，按答题顺序排列
        const userAnswerPath: string[] = [];
        
        // 收集该题目所有填空框的答案，按填空框顺序
        const gapAnswers: string[] = [];
        
        // 遍历所有可能的填空框（假设最多10个填空框）
        for (let gapIndex = 0; gapIndex < 10; gapIndex++) {
          const gapKey = `${i}_${gapIndex}`;
          
          // 优先检查文字答案
          if (this.gapTextAnswers.has(gapKey)) {
            const textAnswer = this.gapTextAnswers.get(gapKey);
            if (textAnswer && textAnswer.trim() !== '') {
              gapAnswers.push(textAnswer.trim());
              continue;
            }
          }
          
          // 如果没有文字答案，检查手绘图片
          if (this.gapHandwriteImages.has(gapKey)) {
            const imageUrl = this.gapHandwriteImages.get(gapKey);
            if (imageUrl) {
              gapAnswers.push(imageUrl);
              continue;
            }
          }
        }
        
        // 将填空框答案添加到路径数组
        userAnswerPath.push(...gapAnswers);

        const detail: TestEndQuestionDetail = {
          questionId: this.questions[i].questionId,
          userAnswer: '', // 固定为空字符串，用于接口兼容
          userAnswerPath: userAnswerPath // 按答题顺序排列的答案路径数组
        };
        questionDetails.push(detail);
      }

      // 停止计时器
      this.stopTimer();

      // 计算用时（以秒为单位的纯数字字符串）
      this.endTime = Date.now();
      this.usedTime = Math.floor((this.endTime - this.startTime) / 1000).toString();

      // 准备答题完成页面的参数
      const completeParams: AnswerCompleteParams = {
        totalQuestions: this.totalQuestions,
        usedTime: this.usedTime,
        subjectName: this.params.subjectName || '未知科目',
        questionTypeName: this.params.questionTypeName || '未知题型',
        questionType: this.questions.length > 0 ? parseInt(this.questions[0].questionType) : undefined,
        recordId: this.recordId,
        quesitonRecordDetailVoList: questionDetails
      };

      console.info('答题完成页面的参数：', JSON.stringify(completeParams));

      // 直接跳转到答题完成页面
      router.replaceUrl({
        url: 'pages/AnswerCompletePage',
        params: completeParams
      }).catch((error: Error) => {
        console.error('跳转到答题完成页面失败：', error);
        promptAction.showToast({
          message: '页面跳转失败，请重试',
          duration: 2000
        });
      });

    } catch (error) {
      console.error('完成答题失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '跳转失败，请重试',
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
              .margin({ top: 0, bottom: 8 }) // 添加底部间距
              .alignSelf(ItemAlign.Center)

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
                      .fontColor('#4A90E2')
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
                    .color('#4A90E2')
                    .backgroundColor('#E6F0FF')
                    .margin({ bottom: 12 })

                  // 答题统计信息
                  Row() {
                    // 已刷题数
                    Row() {
                      Text('📚')
                        .fontSize(12)
                      Text(`已刷: ${this.reviewedCount}`)
                        .fontSize(12)
                        .fontColor('#666666')
                        .margin({ left: 4 })
                    }

                    // 已答题数
                    Row() {
                      Text('✅')
                        .fontSize(12)
                      Text(`已答: ${this.answeredCount}`)
                        .fontSize(12)
                        .fontColor('#4CAF50')
                        .margin({ left: 4 })
                    }

                    // 用时统计
                    Row() {
                      Text('⏱️')
                        .fontSize(12)
                      Text(`用时: ${this.currentTime}`)
                        .fontSize(12)
                        .fontColor('#FF9500')
                        .margin({ left: 4 })
                    }
                  }
                  .width('100%')
                  .justifyContent(FlexAlign.SpaceEvenly)
                }
                .width('100%')
                .padding({ top: 12, bottom: 12, left: 16, right: 16 })
                .backgroundColor('#FFFFFF')
                .borderRadius(10)
                .margin({ bottom: 24 }) // 增加底部间距，与题目卡片分开更明显
                .shadow({
                  radius: 8,
                  color: '#1A000000',
                  offsetX: 0,
                  offsetY: 2
                })
              }
              .width('100%')
              .alignSelf(ItemAlign.Center)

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
                .margin({ bottom: 16 })

                // 题目内容（支持文本和图片混合显示）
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
                        .width(item.width ? item.width + 'px' : '100%')
                        .height(item.height ? item.height + 'px' : 'auto')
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
                        .onClick(() => {
                          // 点击图片时打开预览
                          this.openImagePreview(item.content);
                        })
                    } else if (item.type === 'gap') {
                      // 检查填空框的答案类型：文字答案或手写图片
                      if (this.hasGapTextAnswer(this.currentQuestionIndex, item.index)) {
                        // 显示文字答案
                        Column() {
                          // 文字答案容器
                          Stack() {
                            Text(this.getGapTextAnswer(this.currentQuestionIndex, item.index))
                              .fontSize(16)
                              .fontColor('#333333')
                              .fontWeight(FontWeight.Medium)
                              .lineHeight(24)
                              .textAlign(TextAlign.Center)
                              .backgroundColor('#E8F5E8')
                              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                              .borderRadius(6)
                              .border({ width: 1, color: '#4CAF50' })
                              .maxLines(2)
                              .textOverflow({ overflow: TextOverflow.Ellipsis })
                              .onClick(() => {
                                // 点击文字答案重新编辑
                                this.openGapOptionDialog(item.index);
                              })
                            
                            // 删除按钮
                            Text('×')
                              .fontSize(14)
                              .fontColor('#FF4444')
                              .fontWeight(FontWeight.Bold)
                              .width(18)
                              .height(18)
                              .textAlign(TextAlign.Center)
                              .backgroundColor('#FFFFFF')
                              .borderRadius(9)
                              .border({ width: 1, color: '#FF4444' })
                              .onClick(() => {
                                // 删除文字答案
                                this.deleteGapTextAnswer(item.index);
                              })
                          }
                          .alignContent(Alignment.TopEnd)
                          
                          Row() {
                            Text('点击编辑')
                              .fontSize(10)
                              .fontColor('#666666')
                          }
                          .margin({ top: 4 })
                        }
                        .alignItems(HorizontalAlign.Center)
                      } else if (this.hasGapHandwriteImage(this.currentQuestionIndex, item.index)) {
                        // 显示手写图片
                        Column() {
                          // 图片容器
                          Stack() {
                            Image(this.getGapHandwriteImageUrl(this.currentQuestionIndex, item.index))
                              .width(80)
                              .height(40)
                              .objectFit(ImageFit.Contain)
                              .backgroundColor('#F5F5F5')
                              .borderRadius(4)
                              .border({ width: 1, color: '#E0E0E0' })
                              .alt('手写答案')
                              .onClick(() => {
                                // 点击图片预览
                                this.previewGapImage(item.index);
                              })
                            
                            // 删除按钮
                            Text('×')
                              .fontSize(16)
                              .fontColor('#FF4444')
                              .fontWeight(FontWeight.Bold)
                              .width(20)
                              .height(20)
                              .textAlign(TextAlign.Center)
                              .backgroundColor('#FFFFFF')
                              .borderRadius(10)
                              .border({ width: 1, color: '#FF4444' })
                              .onClick(() => {
                                // 删除手写图片
                                this.deleteGapImage(item.index);
                              })
                          }
                          .alignContent(Alignment.TopEnd)
                          
                          Row() {
                            Text('点击预览')
                              .fontSize(10)
                              .fontColor('#666666')
                              .margin({ right: 8 })
                            
                            Text('重新答题')
                              .fontSize(10)
                              .fontColor('#007AFF')
                              .onClick(() => {
                                // 点击重新答题
                                this.openGapOptionDialog(item.index);
                              })
                          }
                          .margin({ top: 4 })
                        }
                        .alignItems(HorizontalAlign.Center)
                      } else {
                        // 显示填空项（下划线）
                        Text(this.generateGapText(item.content))
                          .fontSize(16)
                          .fontColor('#666666')
                          .fontWeight(FontWeight.Medium)
                          .lineHeight(24)
                          .textAlign(TextAlign.Center)
                          .backgroundColor('#F5F5F5')
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .borderRadius(4)
                          .onClick(() => {
                            // 点击填空框打开选择弹窗
                            this.openGapOptionDialog(item.index);
                          })
                      }
                    }
                  })
                }
                .width('100%')
                .margin({ bottom: 20 })
                .alignItems(HorizontalAlign.Start)

                // 根据题目类型显示不同的答题区域
                if (this.isCurrentQuestionNeedInput()) {
                  // 暂时隐藏文字输入和图片上传模块，后续可能需要使用
                  /*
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
                  */
                }
              }
              .width('100%')
              .padding(20)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .margin({ top: 16, bottom: 16 }) // 调整顶部边距，因为导航栏已经在滚动区域内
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
              .onClick(() => {
                console.log('完成按钮被点击');
                this.finishTest();
              })
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ top: 16, bottom: 20,left:10,right:10 })
        .backgroundColor('#FFFFFF')
        .alignSelf(ItemAlign.Center)
        .position({ x: '0', y: '100%' }) // 固定定位在底部
        .translate({ y: -84 }) // 向上偏移按钮高度加内边距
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
      }

      // 暂时隐藏答题方式选择弹窗，后续可能需要使用
      /*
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
      }
      */

      // 填空选项弹窗
      if (this.showGapOptionDialog) {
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

            // 选项卡按钮
            Row() {
              Button('📝 文字输入')
                .fontSize(14)
                .fontColor(this.selectedInputMode === 'text' ? '#FFFFFF' : '#4A90E2')
                .backgroundColor(this.selectedInputMode === 'text' ? '#4A90E2' : '#F0F8FF')
                .borderRadius(20)
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                .layoutWeight(1)
                .onClick(() => {
                  this.selectedInputMode = 'text';
                })

              Button('✏️ 手写输入')
                .fontSize(14)
                .fontColor(this.selectedInputMode === 'handwrite' ? '#FFFFFF' : '#4A90E2')
                .backgroundColor(this.selectedInputMode === 'handwrite' ? '#4A90E2' : '#F0F8FF')
                .borderRadius(20)
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                .layoutWeight(1)
                .margin({ left: 8 })
                .onClick(() => {
                  this.selectedInputMode = 'handwrite';
                })
            }
            .width('100%')
            .margin({ bottom: 24 })

            // 根据选择的模式显示不同的内容
            if (this.selectedInputMode === 'text') {
              // 文字输入区域
              Column() {
                Text('请输入答案：')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 8 })

                TextInput({
                  text: this.gapInputText,
                  placeholder: '请在此输入答案...'
                })
                  .width('100%')
                  .height(40)
                  .fontSize(16)
                  .fontColor('#333333')
                  .backgroundColor('#F8F9FA')
                  .borderRadius(8)
                  .border({
                    width: 1,
                    color: this.gapInputText.trim() !== '' ? '#4A90E2' : '#E0E0E0'
                  })
                  .padding({ left: 12, right: 12 })
                  .onChange((value: string) => {
                    this.gapInputText = value;
                  })
                  .margin({ bottom: 16 })

                // 文字输入按钮组
                Row() {
                  Button('取消')
                    .width('45%')
                    .height(40)
                    .fontSize(16)
                    .fontColor('#666666')
                    .backgroundColor('#F5F5F5')
                    .borderRadius(8)
                    .onClick(() => {
                      this.showGapOptionDialog = false;
                      this.gapInputText = '';
                      this.selectedInputMode = 'text';
                    })

                  Button('确认')
                    .width('45%')
                    .height(40)
                    .fontSize(16)
                    .fontColor('#FFFFFF')
                    .backgroundColor(this.gapInputText.trim() !== '' ? '#4A90E2' : '#CCCCCC')
                    .borderRadius(8)
                    .enabled(this.gapInputText.trim() !== '')
                    .onClick(() => {
                      this.confirmTextInput();
                    })
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
              }
              .width('100%')
            } else {
              // 手写输入提示区域
              Column() {
                Text('💡 温馨提示')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 8 })

                Text('点击"开始手写"将打开手写板，您可以在手写板上书写答案')
                  .fontSize(12)
                  .fontColor('#888888')
                  .lineHeight(18)
                  .margin({ bottom: 16 })

                // 手写按钮组
                Row() {
                  Button('取消')
                    .width('45%')
                    .height(40)
                    .fontSize(16)
                    .fontColor('#666666')
                    .backgroundColor('#F5F5F5')
                    .borderRadius(8)
                    .onClick(() => {
                      this.showGapOptionDialog = false;
                      this.selectedInputMode = 'text';
                    })

                  Button('开始手写')
                    .width('45%')
                    .height(40)
                    .fontSize(16)
                    .fontColor('#FFFFFF')
                    .backgroundColor('#4A90E2')
                    .borderRadius(8)
                    .onClick(() => {
                      this.selectHandwriteOption();
                    })
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
              }
              .width('100%')
            }
          }
          .width('85%')
          .padding(24)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .height('100%')
      }

      // 手写弹窗
      if (this.showHandwriteDialog) {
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
            Text('手写答案')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .margin({ bottom: 16 })

            // 画布区域
            Column() {
              Canvas(this.canvasContext)
                .width(this.canvasWidth)
                .height(this.canvasHeight)
                .backgroundColor('#FFFFFF')
                .border({ width: 1, color: '#E0E0E0' })
                .borderRadius(8)
                .onReady(() => {
                  // Canvas准备就绪后初始化
                  console.log('Canvas已准备就绪');
                  
                  // 设置画布背景为白色
                  this.canvasContext.fillStyle = '#FFFFFF';
                  this.canvasContext.fillRect(0, 0, this.canvasWidth, this.canvasHeight);
                  
                  // 设置画笔样式
                  this.canvasContext.strokeStyle = '#333333';
                  this.canvasContext.lineWidth = 3;
                  this.canvasContext.lineCap = 'round';
                  this.canvasContext.lineJoin = 'round';
                  
                  // 测试绘制一条线
                  this.canvasContext.beginPath();
                  this.canvasContext.moveTo(10, 10);
                  this.canvasContext.lineTo(50, 50);
                  this.canvasContext.stroke();
                  
                  console.log('Canvas初始化完成，已绘制测试线条');
                })
                .onTouch((event: TouchEvent) => {
                  // 获取触摸点相对于Canvas的坐标
                  const x = event.touches[0].x;
                  const y = event.touches[0].y;
                  
                  console.log(`触摸事件: ${event.type}, 坐标: (${x}, ${y})`);

                  switch (event.type) {
                    case TouchType.Down:
                      this.startDrawing(x, y);
                      break;
                    case TouchType.Move:
                      this.drawing(x, y);
                      break;
                    case TouchType.Up:
                    case TouchType.Cancel:
                      this.stopDrawing();
                      break;
                  }
                  return true;
                })

              // 操作按钮区域
              Row() {
                Button('清空')
                  .fontSize(14)
                  .fontColor('#666666')
                  .backgroundColor('#F5F5F5')
                  .borderRadius(6)
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .onClick(() => {
                    this.clearCanvas();
                    this.initializeCanvas();
                  })

                Blank()

                Text('在上方区域手写答案')
                  .fontSize(12)
                  .fontColor('#999999')
              }
              .width('100%')
              .margin({ top: 12 })
            }
            .width('100%')
            .margin({ bottom: 24 })

            // 按钮组
            Row() {
              Button('取消')
                .width('45%')
                .height(40)
                .fontSize(16)
                .fontColor('#666666')
                .backgroundColor('#F5F5F5')
                .borderRadius(8)
                .onClick(() => {
                  this.closeHandwriteDialog();
                })

              Button('确认')
                .width('45%')
                .height(40)
                .fontSize(16)
                .fontColor('#FFFFFF')
                .backgroundColor('#4A90E2')
                .borderRadius(8)
                .onClick(() => {
                  this.confirmHandwrite();
                })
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
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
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

  // 生成手写图片的key
  private generateGapKey(questionIndex: number, gapIndex: number): string {
    return `${questionIndex}_${gapIndex}`;
  }

  // 检查当前题目是否有手写图片
  private hasHandwriteForCurrentQuestion(): boolean {
    for (const key of this.gapHandwriteImages.keys()) {
      if (key.startsWith(`${this.currentQuestionIndex}_`)) {
        return true;
      }
    }
    return false;
  }

  // 检查指定题目是否有手写图片
  private hasHandwriteForQuestion(questionIndex: number): boolean {
    console.log(`检查题目${questionIndex}是否有手写图片`);
    console.log(`当前gapHandwriteImages的keys:`, Array.from(this.gapHandwriteImages.keys()));
    
    for (const key of this.gapHandwriteImages.keys()) {
      console.log(`检查key: ${key}, 是否以"${questionIndex}_"开头: ${key.startsWith(`${questionIndex}_`)}`);
      if (key.startsWith(`${questionIndex}_`)) {
        console.log(`题目${questionIndex}有手写图片，返回true`);
        return true;
      }
    }
    
    console.log(`题目${questionIndex}没有手写图片，返回false`);
    return false;
  }

  // 格式化时间（秒转换为分秒格式）
  formatTime(totalSeconds: number): string {
    const minutes = Math.floor(totalSeconds / 60);
    const seconds = totalSeconds % 60;

    if (minutes > 0) {
      return `${minutes}分${seconds}秒`;
    } else {
      return `${seconds}秒`;
    }
  }

  // 判断当前题目是否有答案
  hasCurrentAnswer(): boolean {
    if (this.isCurrentQuestionNeedInput()) {
      // 填空题或简答题：检查是否有手写图片
      // 暂时隐藏文字输入和图片上传检查，后续可能需要使用
      /*
      const hasTextAnswer = this.inputAnswer.trim() !== '';
      const hasUploadedImages = this.uploadedImageUrls[this.currentQuestionIndex] &&
        this.uploadedImageUrls[this.currentQuestionIndex].length > 0;
      return hasTextAnswer || hasUploadedImages;
      */
      
      // 检查当前题目是否有手写图片
      return this.hasHandwriteForCurrentQuestion();
    } else {
      // 其他题型默认返回false
      return false;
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
      // 暂时隐藏文字输入检查，后续可能需要使用
      /*
      // 填空题或简答题：使用输入框内容
      userAnswer = this.inputAnswer.trim();
      */
      
      // 如果当前题目有手写图片，显示提示信息
      if (this.hasHandwriteForCurrentQuestion()) {
        userAnswer = '用户已提供手写答案';
      }
    }

    // 准备路由参数
    const errorNoteParams: ErrorNoteParams = {
      questionId: currentQuestion.questionId,
      questionContent: questionContent,
      questionType: parseInt(currentQuestion.questionType),
      subjectId: this.params.subjectId || 0,
      subjectName: this.params.subjectName || '未知科目',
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

  // 更新已答题数量
  private updateAnsweredCount() {
    let count = 0;
    for (let i = 0; i < this.totalQuestions; i++) {
      // 暂时隐藏文字输入和图片上传检查，后续可能需要使用
      /*
      // 检查文字答案
      const hasTextAnswer = this.userAnswers[i] && this.userAnswers[i] !== '';
      // 检查图片答案
      const hasImageAnswer = this.uploadedImageUrls[i] && this.uploadedImageUrls[i].length > 0;

      if (hasTextAnswer || hasImageAnswer) {
        count++;
      }
      */
      
      // 检查第i题是否有手写图片
      if (this.hasHandwriteForQuestion(i)) {
        count++;
      }
    }
    this.answeredCount = count;
  }

  // 更新已刷题数量
  private updateReviewedCount() {
    // 计算已刷题数量，包括当前题目
    const maxReviewedIndex = Math.max(this.reviewedCount - 1, this.currentQuestionIndex);
    this.reviewedCount = maxReviewedIndex + 1;
    console.info(`已刷题数量更新：${this.reviewedCount} 题，当前题目索引：${this.currentQuestionIndex}`);
  }
}