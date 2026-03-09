// 随机测试答题界面
import { QuestionData, QuestionOption } from '../common/QuestionInterfaces';
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';
import { JSON } from '@kit.ArkTS';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import { BusinessError } from '@ohos.base';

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
  A?: ContentItem[];
  B?: ContentItem[];
  C?: ContentItem[];
  D?: ContentItem[];
}

// 定义选项图片对象接口（支持字符串和数组两种格式）
interface OptionsPicObject {
  A?: string | ContentItem[];
  B?: string | ContentItem[];
  C?: string | ContentItem[];
  D?: string | ContentItem[];
}

// 定义题目内容项接口
interface ContentItem {
  index: number;
  type: string;
  content: string;
  width?: string;
  height?: string;
}

// 定义接收参数的接口（随机测试专用）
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

// 定义请求参数接口（随机测试专用）
interface RealExamRecordParams {
  subjectId: number;
  questionType: number;
  topicId: number;
  questionNum: number;
  questionMethod: number; // 随机测试固定为某种模式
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
  answerTime: string;
  recordTitle: string;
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

// 定义答题完成页面参数接口
interface AnswerCompleteParams {
  totalQuestions: number;                      // 总题目数
  usedTime: string;                           // 用时
  subjectName: string;                        // 科目名称
  questionTypeName: string;                   // 题型名称
  questionType?: number;                      // 题目类型：1-单选，2-多选，3-填空，4-判断等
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
    console.info('随机测试页面接收到的参数：', JSON.stringify(this.params));
    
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
      
      const params: RealExamRecordParams = {
        subjectId: this.params.subjectId,
        topicId: this.params.topicId, // 使用传入的topicId
        questionType: this.params.questionType,
        questionNum: this.params.questionNum,
        questionMethod: this.params.questionMethod
      };

      console.info('请求题目列表参数：', JSON.stringify(params));
      
      // 修改接口地址为 /service/question/testStart，使用GET请求
      const result = await RequestAxios.get<QuestionRecordResponse>('/service/question/testStart', params);

      console.log('题目列表接口返回结果：', JSON.stringify(result.data.quesitonRecordDetailVoList[0].contentPic));
      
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
        console.error('获取题目数据失败：', result.msg);
        promptAction.showToast({
          message: result.msg || '获取题目数据失败',
          duration: 3000
        });
      
      }
    } catch (error) {
      console.error('请求题目列表失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '获取题目失败，请稍后再试',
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
    
    // 更新答题统计
    this.updateAnsweredCount();
  }

  // 处理输入框内容变化
  onInputChange(value: string) {
    this.inputAnswer = value;
    this.userAnswers[this.currentQuestionIndex] = value;
    
    // 更新答题统计
    this.updateAnsweredCount();
  }

  // 选择图片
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
          message: `正在上传 ${photoSelectResult.photoUris.length} 张图片...`,
          duration: 2000
        });
        
        // 上传每张图片
        const uploadedUrls: string[] = [];
        for (let i = 0; i < photoSelectResult.photoUris.length; i++) {
          const imageUri = photoSelectResult.photoUris[i];
          try {
            // 处理图片文件
            const file = fs.openSync(imageUri, fs.OpenMode.READ_ONLY);
            const cacheDir = getContext().cacheDir;
            const filetype = 'jpg';
            const filename = `question_${Date.now()}_${i}.${filetype}`;
            const fullPath = cacheDir + '/' + filename;

            // 复制图片到缓存目录
            fs.copyFileSync(file.fd, fullPath);
            fs.closeSync(file);

            // 上传图片
            const result = await RequestAxios.uploadImageQuestion(fullPath, filename, filetype);
            const response = JSON.parse(result.body.toString()) as UploadImageResponse;

            if (response.code === 200 && response.data) {
              uploadedUrls.push(response.data[0]);
            } else {
              console.error(`图片 ${i + 1} 上传失败:`, response.msg);
              promptAction.showToast({
                message: `图片 ${i + 1} 上传失败: ${response.msg}`,
                duration: 2000
              });
            }
          } catch (error) {
            console.error(`图片 ${i + 1} 处理失败:`, JSON.stringify(error));
            promptAction.showToast({
              message: `图片 ${i + 1} 处理失败`,
              duration: 2000
            });
          }
        }
        
        if (uploadedUrls.length > 0) {
          // 将新选择的图片添加到当前题目的图片数组中
          this.selectedImages = [...this.selectedImages, ...photoSelectResult.photoUris];
          this.allQuestionImages[this.currentQuestionIndex] = this.selectedImages;
          
          // 保存上传成功的图片URL
          this.uploadedImageUrls[this.currentQuestionIndex] = [...this.uploadedImageUrls[this.currentQuestionIndex], ...uploadedUrls];
          
          // 切换到图片答题模式
          this.answerType = 'image';
          
          // 清空文字答案
          this.inputAnswer = '';
          this.userAnswers[this.currentQuestionIndex] = '';
          
          // 更新答题统计
          this.updateAnsweredCount();
          
          promptAction.showToast({
            message: `成功上传 ${uploadedUrls.length} 张图片`,
            duration: 2000
          });
        } else {
          promptAction.showToast({
            message: '所有图片上传失败，请重试',
            duration: 2000
          });
        }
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
    
    // 更新答题统计
    this.updateAnsweredCount();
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
    
    // 更新答题统计
    this.updateAnsweredCount();
  }

  // 显示答题方式选择弹窗
  showAnswerTypeSelection() {
    this.showAnswerTypeDialog = true;
  }

  // 上一题
  gotoPreviousQuestion() {
    if (this.currentQuestionIndex > 0) {
      this.currentQuestionIndex--;
      this.updateReviewedCount();
      this.updateCurrentQuestionState();
    }
  }

  // 下一题
  gotoNextQuestion() {
    // 检查是否已选择答案 - 使用统一的hasCurrentAnswer方法
    if (this.currentQuestionIndex < this.totalQuestions - 1 && this.hasCurrentAnswer()) {
      this.currentQuestionIndex++;
      this.updateReviewedCount();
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

      console.log(typeof parsedObj)
      console.log('parsedObj====',JSON.stringify(parsedObj))

      // 检查解析结果是否有效
      if (parsedObj && typeof parsedObj === 'object') {
        const optionsObj = parsedObj as OptionsObject;
        console.log(JSON.stringify(optionsObj))
        console.log('分析选项',JSON.stringify(optionsObj))
        // 按照A、B、C、D的顺序提取选项
        if (optionsObj.A && optionsObj.A.length > 0) {
          // 提取选项内容，将ContentItem数组转换为字符串
          const optionContent = optionsObj.A.map(item => item.content).join('');
          options.push(optionContent);
        }
        if (optionsObj.B && optionsObj.B.length > 0) {
          const optionContent = optionsObj.B.map(item => item.content).join('');
          options.push(optionContent);
        }
        if (optionsObj.C && optionsObj.C.length > 0) {
          const optionContent = optionsObj.C.map(item => item.content).join('');
          options.push(optionContent);
        }
        if (optionsObj.D && optionsObj.D.length > 0) {
          const optionContent = optionsObj.D.map(item => item.content).join('');
          options.push(optionContent);
        }
      }
    } catch (error) {
      console.error('解析选项JSON失败：', error);
    }

    // 如果没有解析到选项，使用默认选项
    if (options.length === 0) {
      options.push('选项A', '选项B', '选项C', '选项D');
    }

    // 确保至少有4个选项
    while (options.length < 4) {
      options.push(`选项${String.fromCharCode(65 + options.length)}`);
    }

    return { question, options: options.slice(0, 4) };
  }

  // 解析题目内容JSON字符串
  parseQuestionContent(): ContentItem[] {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      try {
        return JSON.parse(question.content) as ContentItem[];
      } catch (error) {
        console.error('解析题目内容失败:', error);
        // 如果解析失败，尝试使用旧的解析方式作为备选
        const parsed = this.parseQuestionOptions(question.content, question.options);
        return [{
          index: 1,
          type: 'text',
          content: parsed.question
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

  // 获取当前题目选项
  getCurrentQuestionOption(index: number): string {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      const parsed = this.parseQuestionOptions(question.content, question.options);
      return parsed.options[index] || `选项${String.fromCharCode(65 + index)}`;
    }
    return `选项${String.fromCharCode(65 + index)}`;
  }

  // 获取选项的详细内容（包括文本和图片）
  getOptionContentItems(optionKey: string): ContentItem[] {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      try {
        const optionsObj = JSON.parse(question.options) as OptionsObject;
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

  // 获取当前题目内容图片URL（保留以防其他地方使用，但已被新的渲染方式替代）
  getCurrentQuestionContentPic(): string {
    // 新的混合内容渲染方式已经替代了这个方法
    // 但为了保持兼容性，暂时保留此方法
    return '';
  }

  // 获取当前题目选项图片URL
  getCurrentQuestionOptionPic(option: string): string {
    console.info('当前题目选项option：', JSON.stringify(option));
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      if (question.optionsPic) {
        console.info('当前题目选项图片URL：', JSON.stringify(question.optionsPic));
        try {
          // 选项图片可能是简单的字符串格式 {A: "url", B: "url"} 或者复杂的数组格式
          const optionsPicObj = JSON.parse(question.optionsPic) as OptionsPicObject;
          let optionPicUrl = '';
          
          // 检查是否是简单的字符串格式或数组格式
          let optionValue: string | ContentItem[] | undefined = undefined;
          switch (option) {
            case 'A':
              optionValue = optionsPicObj.A;
              break;
            case 'B':
              optionValue = optionsPicObj.B;
              break;
            case 'C':
              optionValue = optionsPicObj.C;
              break;
            case 'D':
              optionValue = optionsPicObj.D;
              break;
            default:
              break;
          }
          
          if (optionValue && typeof optionValue === 'string') {
            optionPicUrl = optionValue;
          } else if (optionValue && Array.isArray(optionValue)) {
            // 如果是数组格式，取第一个图片类型的内容
            const optionItems = optionValue as ContentItem[];
            const imageItem = optionItems.find(item => item.type === 'image');
            if (imageItem) {
              optionPicUrl = imageItem.content;
            }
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
    }
    return '';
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

  // 生成填空项的文本显示
  generateGapText(content: string): string {
    if (content && content.trim() !== '') {
      return `___${content}___`;
    }
    return '___________';
  }

  // 检查当前题目是否已答题
  hasCurrentAnswer(): boolean {
    if (this.questions.length === 0 || this.currentQuestionIndex >= this.questions.length) {
      return false;
    }

    const hasTextAnswer = !!(this.userAnswers[this.currentQuestionIndex] && 
                            this.userAnswers[this.currentQuestionIndex] !== '');
    const hasUploadedImages = !!(this.uploadedImageUrls[this.currentQuestionIndex] && 
                                this.uploadedImageUrls[this.currentQuestionIndex].length > 0);

    // 对于需要输入的题目（填空题、简答题），检查是否有文字答案或图片答案
    if (this.isCurrentQuestionNeedInput()) {
      return hasTextAnswer || hasUploadedImages;
    } else {
      // 对于选择题，只检查文字答案
      return hasTextAnswer;
    }
  }

  // 检查是否所有题目都已答题
  isAllQuestionsAnswered(): boolean {
    for (let i = 0; i < this.questions.length; i++) {
      const hasTextAnswer = !!(this.userAnswers[i] && this.userAnswers[i] !== '');
      const hasUploadedImages = !!(this.uploadedImageUrls[i] && this.uploadedImageUrls[i].length > 0);
      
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
      const hasTextAnswer = !!(this.userAnswers[i] && this.userAnswers[i] !== '');
      const hasUploadedImages = !!(this.uploadedImageUrls[i] && this.uploadedImageUrls[i].length > 0);
      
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
        const hasTextAnswer = this.userAnswers[i] && this.userAnswers[i] !== '';
        const hasImageAnswer = this.uploadedImageUrls[i] && this.uploadedImageUrls[i].length > 0;
        
        if (hasTextAnswer || hasImageAnswer) {
          const detail: TestEndQuestionDetail = {
            questionId: this.questions[i].questionId,
            userAnswer: this.userAnswers[i] || '', // 文字答案
            userAnswerPath: this.uploadedImageUrls[i] || [] // 上传后的图片URL数组
          };
          answeredQuestions.push(detail);
        }
      }

      // 如果没有任何答题记录，直接返回
      if (answeredQuestions.length === 0) {
        console.log('没有答题记录需要上传');
        return;
      }

      // 计算当前用时（以秒为单位）
      const currentUsedTime = Math.floor((Date.now() - this.startTime) / 1000).toString();
      console.log('this.usedTime====',currentUsedTime)
      const params: TestEndParams = {
        recordId: this.recordId,
        answerTime: currentUsedTime,
        recordTitle:'随机测试',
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
          message: `已保存 ${answeredQuestions.length} 道题目的答题记录`,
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
      // 检查是否所有题目都已答题
      if (!this.isAllQuestionsAnswered()) {
        promptAction.showToast({
          message: '请完成所有题目后再提交',
          duration: 3000
        });
        return;
      }

      // 构建提交参数（用于传递给完成页面）
      const questionDetails: TestEndQuestionDetail[] = [];
      for (let i = 0; i < this.questions.length; i++) {
        const detail: TestEndQuestionDetail = {
          questionId: this.questions[i].questionId,
          userAnswer: this.userAnswers[i] || '', // 文字答案
          userAnswerPath: this.uploadedImageUrls[i] || [] // 上传后的图片URL数组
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
          Text('随机测试')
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
          // 固定的统计模块区域 - 不参与滚动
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
            .shadow({
              radius: 8,
              color: '#1A000000',
              offsetX: 0,
              offsetY: 2
            })
          }
          .width('90%')
          .alignSelf(ItemAlign.Center)
          .margin({ top: 70 }) // 为顶部导航栏留出空间
          .zIndex(998) // 确保统计模块在内容上方，但低于导航栏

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
                
                // 题目内容 - 渲染混合内容（文本 + 图片）
                Column() {
                  ForEach(this.parseQuestionContent(), (item: ContentItem) => {
                    if (item.type === 'text') {
                      // 显示文本内容
                      Text(item.content)
                        .fontSize(16)
                        .fontColor('#333333')
                        .lineHeight(24)
                        .width('100%')
                        .margin({ bottom: 4 })
                    } else if (item.type === 'image') {
                      // 显示图片内容
                      Image(item.content)
                        .width(item.width ? item.width : '100%')
                        .height(item.height ? item.height : 200)
                        .objectFit(ImageFit.Contain)
                        .backgroundColor('#F8F9FA')
                        .borderRadius(8)
                        .margin({ bottom: 8 })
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
                          // this.openImagePreview(item.content);
                        })
                    } else if (item.type === 'gap') {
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
                    }
                  })
                }
                .width('100%')
                .margin({ bottom: 20 })
                .alignItems(HorizontalAlign.Start)
              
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

                          // 渲染选项的混合内容
                          Column() {
                            // 优先渲染混合内容
                            if (this.getOptionContentItems(option).length > 0) {
                              ForEach(this.getOptionContentItems(option), (item: ContentItem) => {
                                if (item.type === 'text') {
                                  Text(item.content)
                                    .fontSize(16)
                                    .fontColor('#333333')
                                    .lineHeight(24)
                                    .width('100%')
                                    .margin({ bottom: 4 })
                                } else if (item.type === 'image') {
                                  Image(item.content)
                                    .width(item.width ? item.width : '100%')
                                    .height(item.height ? item.height : 40)
                                    .objectFit(ImageFit.Contain)
                                    .backgroundColor('#F8F9FA')
                                    .borderRadius(4)
                                    .margin({ bottom: 4 })
                                    .alt(`选项${option}图片`)
                                    .onComplete(() => {
                                      console.log(`选项${option}图片加载成功`);
                                    })
                                    .onError(() => {
                                      console.error(`选项${option}图片加载失败`);
                                    })
                                }
                              })
                            } else {
                              // 回退到显示纯文本选项
                              Text(this.getCurrentQuestionOption(index))
                                .fontSize(16)
                                .fontColor('#333333')
                                .lineHeight(24)
                                .width('100%')
                            }
                          }
                          .layoutWeight(1)
                          .alignItems(HorizontalAlign.Start)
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
              .margin({ top: 10, bottom: 16 })
            }
            .width('90%')
            .alignSelf(ItemAlign.Center)
            .padding({ top: 16, bottom: 100 }) // 添加顶部和底部内边距
          }
        
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .layoutWeight(1) // 使用layoutWeight而不是固定height
        .margin({ top: 8,bottom: 100 }) // 减少与统计模块的间距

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
              Text(`科目：${this.params.subjectName}`)
                .fontSize(16)
                .fontColor('#666666')

              Text(`题目类型：${this.params.questionTypeName}`)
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


    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 更新已答题数量
  private updateAnsweredCount() {
    let count = 0;
    for (let i = 0; i < this.totalQuestions; i++) {
      // 检查文字答案
      const hasTextAnswer = this.userAnswers[i] && this.userAnswers[i] !== '';
      // 检查图片答案
      const hasImageAnswer = this.uploadedImageUrls[i] && this.uploadedImageUrls[i].length > 0;

      if (hasTextAnswer || hasImageAnswer) {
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