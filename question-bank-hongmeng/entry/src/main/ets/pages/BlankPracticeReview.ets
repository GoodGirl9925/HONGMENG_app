// 再次练习答题界面
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';
import { JSON } from '@kit.ArkTS';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';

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

// 定义再次练习参数接口
interface RestartParams {
  recordId: number;
  mode: string; // 'restart' 表示再次练习模式
}

// 定义再次练习接口请求参数
interface TestRestartParams {
  recordId: number;
}

// 定义再次练习接口响应数据
interface TestRestartData {
  recordId: number;
  subjectId: number;
  topicId: number;
  questionType: number;
  questionNum: number;
  questionMethod: number;
  quesitonRecordDetailVoList: QuestionRecordDetail[];
}

// 定义再次练习接口响应
interface TestRestartResponse {
  code: number;
  msg: string;
  data: TestRestartData;
}

// 定义题目记录详情接口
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
  analysisTxt: string; // 解析文本版本
  answerTxt: string; // 答案文本版本
  optionsTxt: string; // 选项文本版本
  contentTxt: string; // 题目内容文本版本
  analysisPic: string; // 解析图片版本
  answerPic: string; // 答案图片版本
  optionsPic: string; // 选项图片版本
  contentPic: string; // 题目内容图片版本
}

@Entry
@Component
struct BlankPracticeQuestions {
  // 接收路由参数 - 仅支持再次练习模式
  @State routeParams: RestartParams = router.getParams() as RestartParams;

  // 题目数据状态
  @State questions: QuestionRecordDetail[] = [];
  @State totalQuestions: number = 0;
  @State loading: boolean = false;
  @State recordId: number = 0; // 记录ID

  // 当前题目索引
  @State currentQuestionIndex: number = 0;

  aboutToAppear() {
    // 打印接收到的参数
    console.info('再次练习页面接收到的参数：', JSON.stringify(this.routeParams));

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

  // 获取题目数据 - 仅支持再次练习模式
  async fetchQuestionData() {
    try {
      this.loading = true;

      const requestParams: TestRestartParams = {
        recordId: this.routeParams.recordId
      };

      console.info('请求再次练习参数：', JSON.stringify(requestParams));

      const result = await RequestAxios.get<TestRestartResponse>('/service/question/testReStart', requestParams);

      console.log('再次练习接口返回结果：', JSON.stringify(result));

      if (result.code === 200 && result.data && result.data.quesitonRecordDetailVoList) {
        this.questions = result.data.quesitonRecordDetailVoList;
        this.totalQuestions = this.questions.length;
        this.recordId = result.data.recordId || 0;

        console.log(`成功加载 ${this.totalQuestions} 道题目，记录ID: ${this.recordId}`);

        if (this.totalQuestions === 0) {
          promptAction.showToast({
            message: '暂无题目数据',
            duration: 3000
          });
        }
      } else {
        console.error('获取再次练习数据失败：', result.msg);
        promptAction.showToast({
          message: result.msg || '获取题目数据失败',
          duration: 3000
        });
      }
    } catch (error) {
      console.error('获取题目数据失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '获取题目失败，请稍后再试',
        duration: 3000
      });
    } finally {
      this.loading = false;
    }
  }

  // 安全获取科目名称
  getSubjectName(): string {
    return '练习复习'; // 再次练习模式的固定显示
  }

  // 安全获取题目类型名称
  getQuestionTypeName(): string {
    return '综合练习'; // 再次练习模式的固定显示
  }

  // 根据题目类型ID获取题目类型名称
  getQuestionTypeNameById(questionType: string): string {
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

  // 返回上一页
  goBack(): void {
    router.back();
  }

  // 上一题
  gotoPreviousQuestion(): void {
    if (this.currentQuestionIndex > 0) {
      this.currentQuestionIndex--;
    }
  }

  // 下一题
  gotoNextQuestion(): void {
    if (this.currentQuestionIndex < this.totalQuestions - 1) {
      this.currentQuestionIndex++;
    }
  }

  // 获取选项标签
  getOptionLabel(index: number): string {
    return String.fromCharCode(65 + index); // A, B, C, D...
  }

  // 获取当前题目内容
  getCurrentQuestionContent(): string {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      const parsed = this.parseQuestionOptions(question.content, question.options);
      return parsed.question;
    }
    return '';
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

  // 获取当前题目内容图片URL
  getCurrentQuestionContentPic(): string {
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

  // 获取当前题目选项图片URL
  getCurrentQuestionOptionPic(option: string): string {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      if (question.optionsPic) {
        try {
          const optionsPicObj = JSON.parse(question.optionsPic) as OptionsObject;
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
    }
    return '';
  }

  // 获取当前题目解析图片URL
  getCurrentQuestionAnalysisPic(): string {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const question = this.questions[this.currentQuestionIndex];
      const analysisPic = question.analysisPic || '';
      // 判断是否是有效的HTTP/HTTPS链接
      if (analysisPic && (analysisPic.startsWith('http://') || analysisPic.startsWith('https://'))) {
        return analysisPic;
      }
    }
    return '';
  }

  // 判断当前题目是否为多选题
  isCurrentQuestionMultiple(): boolean {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      return this.questions[this.currentQuestionIndex].questionType === '2';
    }
    return false;
  }

  // 判断当前题目是否为填空题或简答题
  isCurrentQuestionNeedInput(): boolean {
    if (this.questions.length > 0 && this.currentQuestionIndex >= 0 && this.currentQuestionIndex < this.questions.length) {
      const questionType = this.questions[this.currentQuestionIndex].questionType;
      return questionType === '3' || questionType === '4'; // 填空题或简答题
    }
    return false;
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

        // 标题
        Text('再次练习')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')

        // 右侧占位
        Blank()
          .width(14)
          .height(14)
      }
      .width('90%')
      .height(60)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .margin({ top: 0 })
      .zIndex(999)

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
        // 题目显示界面
        Column() {
          // 滚动内容区域
          Scroll() {
            Column() {
              // 题目卡片
              Column() {
                // 题目标题
                Row() {
                  Text(`${String(this.currentQuestionIndex + 1).padStart(2, '0')}. ${this.getQuestionTypeNameById(this.questions[this.currentQuestionIndex].questionType)}`)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#4A90E2')
                }
                .width('100%')
                .margin({ bottom: 16 })

                // 题目内容（优先显示图片）
                if (this.getCurrentQuestionContentPic()) {
                  // 显示题目内容图片
                  Image(this.getCurrentQuestionContentPic())
                    .width('100%')
                    .objectFit(ImageFit.Contain)
                    .backgroundColor('#FFFFFF')
                    .borderRadius(8)
                    .margin({ bottom: 20 })
                    .alt('题目内容图片')
                    .onComplete(() => {
                      console.log('题目内容图片加载成功');
                    })
                    .onError(() => {
                      console.error('题目内容图片加载失败');
                    })
                } else {
                  // 显示题目内容文本
                  Text(this.getCurrentQuestionContent())
                    .fontSize(16)
                    .fontColor('#333333')
                    .lineHeight(24)
                    .width('100%')
                    .margin({ bottom: 20 })
                }

                // 根据题目类型显示选项或答案区域
                if (this.isCurrentQuestionNeedInput()) {
                  // 填空题和简答题：显示答案区域
                  Column() {
                    Text('答案：')
                      .fontSize(14)
                      .fontColor('#666666')
                      .alignSelf(ItemAlign.Start)
                      .margin({ bottom: 8 })

                    Text(this.questions[this.currentQuestionIndex].answer || '暂无答案')
                      .fontSize(16)
                      .fontColor('#333333')
                      .backgroundColor('#F8F9FA')
                      .borderRadius(8)
                      .padding(12)
                      .width('100%')

                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
                } else {
                  // 单选题和多选题：显示选项列表
                  Column({ space: 12 }) {
                    ForEach(['A', 'B', 'C', 'D'], (option: string, index: number) => {
                      Row() {
                        // 选项标记
                        Text(option)
                          .fontSize(16)
                          .fontColor('#4A90E2')
                          .fontWeight(FontWeight.Medium)
                          .width(20)
                          .textAlign(TextAlign.Center)
                          .margin({ right: 12 })

                        // 选项内容（优先显示图片）
                        if (this.getCurrentQuestionOptionPic(option)) {
                          // 显示选项图片
                          Image(this.getCurrentQuestionOptionPic(option))
                            .width('90%')
                            .height(40)
                            .objectFit(ImageFit.Contain)
                            .backgroundColor('#F8F9FA')
                            .borderRadius(4)
                            .alt(`选项${option}图片`)
                            .onComplete(() => {
                              console.log(`选项${option}图片加载成功`);
                            })
                            .onError(() => {
                              console.error(`选项${option}图片加载失败`);
                            })
                        } else {
                          // 显示选项文本
                          Text(this.getCurrentQuestionOption(index))
                            .fontSize(16)
                            .fontColor('#333333')
                            .layoutWeight(1)
                        }
                      }
                      .width('100%')
                      .padding({ top: 8, bottom: 8 })
                    })

                    // 显示正确答案
                    if (this.questions[this.currentQuestionIndex].answer) {
                      Column() {
                        Text('正确答案：')
                          .fontSize(14)
                          .fontColor('#666666')
                          .alignSelf(ItemAlign.Start)
                          .margin({ top: 16, bottom: 8 })

                        Text(this.questions[this.currentQuestionIndex].answer)
                          .fontSize(16)
                          .fontColor('#4A90E2')
                          .fontWeight(FontWeight.Medium)
                          .alignSelf(ItemAlign.Start)
                      }
                      .width('100%')
                      .alignItems(HorizontalAlign.Start)
                    }
                  }
                  .width('100%')
                }

                // 显示解析（优先显示图片）
                if (this.questions[this.currentQuestionIndex].analysis || this.getCurrentQuestionAnalysisPic()) {
                  Column() {
                    Text('解析：')
                      .fontSize(14)
                      .fontColor('#666666')
                      .alignSelf(ItemAlign.Start)
                      .margin({ top: 20, bottom: 8 })

                    if (this.getCurrentQuestionAnalysisPic()) {
                      // 显示解析图片
                      Image(this.getCurrentQuestionAnalysisPic())
                        .width('100%')
                        .objectFit(ImageFit.Contain)
                        .backgroundColor('#FFFFFF')
                        .borderRadius(8)
                        .alt('解析图片')
                        .onComplete(() => {
                          console.log('解析图片加载成功');
                        })
                        .onError(() => {
                          console.error('解析图片加载失败');
                        })
                    } else {
                      // 显示解析文本
                      Text(this.questions[this.currentQuestionIndex].analysis)
                        .fontSize(14)
                        .fontColor('#666666')
                        .lineHeight(20)
                        .width('100%')
                    }
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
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
            .padding({ bottom: 100 })
          }
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .height('100%')

        // 底部导航按钮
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

          // 下一题按钮
          Button('下一题')
            .width('45%')
            .height(44)
            .fontSize(16)
            .fontColor(this.currentQuestionIndex < this.totalQuestions - 1 ? '#FFFFFF' : '#CCCCCC')
            .backgroundColor(this.currentQuestionIndex < this.totalQuestions - 1 ? '#4A90E2' : '#F5F5F5')
            .borderRadius(8)
            .enabled(this.currentQuestionIndex < this.totalQuestions - 1)
            .onClick(() => this.gotoNextQuestion())
        }
        .width('90%')
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ top: 16, bottom: 20 })
        .backgroundColor('#FFFFFF')
        .alignSelf(ItemAlign.Center)
        .position({ x: '5%', y: '100%' })
        .translate({ y: -84 })
        .zIndex(100)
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

          Text('请检查练习记录')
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
    .backgroundColor('#F5F5F5')
  }
}