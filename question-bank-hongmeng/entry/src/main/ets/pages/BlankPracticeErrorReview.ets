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

// 定义错题数据接口
interface WrongQuestionItem {
  wrongId: number;
  questionId: number;
  content: string;
  options: string; // JSON字符串格式的选项
  answer: string;
  memberId: number;
  userAnswer: string;
  analysis: string;
  difficulty: number;
  createdAt: string;
  reviewNum: number;
  wrongStatus: number;
  isFav: number;
  subjectId: number | null;
  wrongNum: number;
  // 添加解析后的选项数组
  parsedOptions?: string[];
  // 添加图片字段
  analysisTxt: string; // 解析文本版本
  answerTxt: string; // 答案文本版本
  optionsTxt: string; // 选项文本版本
  contentTxt: string; // 题目内容文本版本
  analysisPic: string; // 解析图片版本
  answerPic: string; // 答案图片版本
  optionsPic: string; // 选项图片版本
  contentPic: string; // 题目内容图片版本
}

// 定义错题列表响应数据接口
interface WrongListData {
  records: WrongQuestionItem[];
  total: number;
  size: number;
  current: number;
  pages: number;
}

// 定义错题列表响应接口
interface WrongListResponse {
  code: number;
  msg: string;
  data: WrongListData;
}

// 定义请求参数接口
interface WrongListParams {
  currentPage: number;
  pageSize: number;
  questionMethod: number; // 固定为2
  recordId: number;
}

// 定义选项对象接口
interface OptionsObject {
  A?: string;
  B?: string;
  C?: string;
  D?: string;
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

  // 错题数据状态
  @State wrongQuestions: WrongQuestionItem[] = [];
  @State loading: boolean = false;
  @State refreshing: boolean = false;
  @State loadingMore: boolean = false;
  @State hasMore: boolean = true;

  // 分页相关状态
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State total: number = 0;
  @State totalPages: number = 0;

  aboutToAppear() {
    // 打印接收到的参数
    console.info('错题回顾页面接收到的参数：', JSON.stringify(this.params));
    
    // 获取错题列表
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

  // 获取错题列表
  async fetchWrongQuestions(isRefresh: boolean = false, isLoadMore: boolean = false) {
    try {
      if (isRefresh) {
        this.refreshing = true;
        this.currentPage = 1;
      } else if (isLoadMore) {
        this.loadingMore = true;
        this.currentPage++;
      } else {
        this.loading = true;
      }

     const params: WrongListParams = {
        currentPage: this.currentPage,  
        pageSize: this.pageSize,
        questionMethod: 2, // 固定为2
        recordId: this.params.recordId
      };

      console.info('请求错题列表参数：', JSON.stringify(params));

      // 调用错题列表接口
      const result = await RequestAxios.get<WrongListResponse>('/service/question/wrongList', params);

      console.log('错题列表接口返回结果：', JSON.stringify(result));

      if (result.code === 200 && result.data && result.data.records) {
        // 预处理选项数据
        const processedRecords = result.data.records.map((item: WrongQuestionItem) => {
          const options = this.parseOptions(item.options);
          const parsedOptions: string[] = [];
          
          // 按顺序提取A、B、C、D选项
          if (options.A) parsedOptions.push(`A. ${options.A}`);
          if (options.B) parsedOptions.push(`B. ${options.B}`);
          if (options.C) parsedOptions.push(`C. ${options.C}`);
          if (options.D) parsedOptions.push(`D. ${options.D}`);
          
          // 明确创建新的对象，不使用展开操作符
          const processedItem: WrongQuestionItem = {
            wrongId: item.wrongId,
            questionId: item.questionId,
            content: item.content,
            options: item.options,
            answer: item.answer,
            memberId: item.memberId,
            userAnswer: item.userAnswer,
            analysis: item.analysis,
            difficulty: item.difficulty,
            createdAt: item.createdAt,
            reviewNum: item.reviewNum,
            wrongStatus: item.wrongStatus,
            isFav: item.isFav,
            subjectId: item.subjectId,
            wrongNum: item.wrongNum,
            parsedOptions: parsedOptions,
            analysisTxt: item.analysisTxt || '',
            answerTxt: item.answerTxt || '',
            optionsTxt: item.optionsTxt || '',
            contentTxt: item.contentTxt || '',
            analysisPic: item.analysisPic || '',
            answerPic: item.answerPic || '',
            optionsPic: item.optionsPic || '',
            contentPic: item.contentPic || ''
          };
          
          return processedItem;
        });

        if (isRefresh || !isLoadMore) {
          // 刷新或首次加载：替换数据
          this.wrongQuestions = processedRecords;
        } else {
          // 加载更多：追加数据
          this.wrongQuestions = [...this.wrongQuestions, ...processedRecords];
        }
        
        this.total = result.data.total;
        this.totalPages = result.data.pages;
        this.hasMore = this.currentPage < this.totalPages;

        console.log(`成功加载错题列表，当前页：${this.currentPage}，总页数：${this.totalPages}，总数：${this.total}`);

        if (this.wrongQuestions.length === 0 && !isRefresh && !isLoadMore) {
          promptAction.showToast({
            message: '暂无错题记录',
            duration: 2000
          });
        }
      } else {
        console.error('获取错题列表失败：', result.msg);
        promptAction.showToast({
          message: result.msg || '获取错题列表失败',
          duration: 3000
        });

        if (isLoadMore) {
          // 加载更多失败时回退页码
          this.currentPage--;
        }
      }
    } catch (error) {
      console.error('请求错题列表失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '网络错误，请稍后再试',
        duration: 3000
      });

      if (isLoadMore) {
        // 加载更多失败时回退页码
        this.currentPage--;
      }
    } finally {
      this.loading = false;
      this.refreshing = false;
      this.loadingMore = false;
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
  getQuestionContentPic(item: WrongQuestionItem): string {
    const contentPic = item.contentPic || '';
    // 判断是否是有效的HTTP/HTTPS链接
    if (contentPic && (contentPic.startsWith('http://') || contentPic.startsWith('https://'))) {
      return contentPic;
    }
    return '';
  }

  // 获取题目选项图片URL
  getQuestionOptionPic(item: WrongQuestionItem, option: string): string {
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
  getQuestionAnalysisPic(item: WrongQuestionItem): string {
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
        updatedQuestions[index].isFav = 1;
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
    updatedQuestions[index].isFav = 0;
    this.wrongQuestions = updatedQuestions;

    promptAction.showToast({
      message: '已取消收藏',
      duration: 2000
    });
  }

  // 下拉刷新
  onRefresh() {
    this.fetchWrongQuestions(true, false);
  }

  // 加载更多
  onLoadMore() {
    if (this.hasMore && !this.loadingMore) {
      this.fetchWrongQuestions(false, true);
    }
  }

  // 跳转到新增错题笔记页面
  gotoAddErrorNote(item: WrongQuestionItem) {
    const errorNoteParams: ErrorNoteParams = {
      questionId: item.questionId,
      questionContent: item.content,
      questionType: 1, // 根据实际情况设置题目类型
      subjectId: item.subjectId || 0,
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

  // 构建选项显示组件
  @Builder
  buildOptionItem(optionText: string, item: WrongQuestionItem) {
    Row() {
      Column() {
        // 获取选项标识（A、B、C、D）
        if (this.getQuestionOptionPic(item, optionText.charAt(0))) {
          // 显示选项图片，宽度设置为60%
          Image(this.getQuestionOptionPic(item, optionText.charAt(0)))
            .width('60%') // 选项图片宽度为60%
            .objectFit(ImageFit.Contain)
            .backgroundColor('#FFFFFF')
            .border({
              width: 1,
              color: '#E0E0E0'
            })
            .padding(8)
            .borderRadius(6)
            .onComplete((event) => {
              console.log(`选项${optionText.charAt(0)}图片加载成功`);
            })
            .onError((event) => {
              console.error(`选项${optionText.charAt(0)}图片加载失败`);
            })
        } else {
          // 显示选项文本
          Text(optionText)
            .fontSize(14)
            .fontColor('#333333')
            .width('100%')
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ top: 4, bottom: 4 })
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
        Text('错题回顾')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // 统计信息
        Column() {
          Text(`${this.total}`)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeight.Bold)
          
          Text('题')
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.8)')
        }
        .alignItems(HorizontalAlign.Center)
        .width(40)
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
          // 错题列表
          Refresh({ refreshing: this.refreshing }) {
            List({ space: 12 }) {
              ForEach(this.wrongQuestions, (item: WrongQuestionItem, index: number) => {
                ListItem() {
                  // 错题卡片
                  Column() {
                    // 卡片头部
                    Row() {
                      // 题目序号和状态
                      Row() {
                        Text(`第${index + 1}题`)
                          .fontSize(16)
                          .fontColor('#333333')
                          .fontWeight(FontWeight.Medium)
                          .margin({ right: 12 })

                        Text(this.getWrongStatusText(item.wrongStatus))
                          .fontSize(12)
                          .fontColor('#FFFFFF')
                          .backgroundColor(this.getWrongStatusColor(item.wrongStatus))
                          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                          .borderRadius(10)
                          .margin({ right: 8 })

                        Text(this.getDifficultyText(item.difficulty))
                          .fontSize(12)
                          .fontColor('#FFFFFF')
                          .backgroundColor(this.getDifficultyColor(item.difficulty))
                          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                          .borderRadius(10)
                      }
                      .alignItems(VerticalAlign.Center)
                      .layoutWeight(1)

                      // 收藏按钮
                      Text(item.isFav ? '★' : '☆')
                        .fontSize(18)
                        .fontColor(item.isFav ? '#FF4444' : '#CCCCCC')
                        .onClick(() => {
                          if (item.isFav) {
                            this.uncollectQuestion(index);
                          } else {
                            this.collectQuestion(item.questionId, index);
                          }
                        })
                    }
                    .width('100%')
                    .margin({ bottom: 16 })

                    // 题目内容（优先显示图片）
                    if (this.getQuestionContentPic(item)) {
                      // 显示题目内容图片，宽度设置为100%
                      Image(this.getQuestionContentPic(item))
                        .width('100%') // 题目图片宽度为100%
                        .objectFit(ImageFit.Contain)
                        .backgroundColor('#FFFFFF')
                        .border({
                          width: 1,
                          color: '#E0E0E0'
                        })
                        .padding(10)
                        .borderRadius(8)
                        .margin({ bottom: 16 })
                        .onComplete((event) => {
                          console.log('题目内容图片加载成功');
                        })
                        .onError((event) => {
                          console.error('题目内容图片加载失败');
                        })
                    } else {
                      // 显示题目内容文本
                      Text(item.content)
                        .fontSize(16)
                        .fontColor('#333333')
                        .lineHeight(24)
                        .width('100%')
                        .margin({ bottom: 16 })
                    }

                    // 选项（如果有）
                    if (item.options && item.options !== '{}') {
                      Column({ space: 8 }) {
                        ForEach(item.parsedOptions || [], (optionText: string) => {
                          this.buildOptionItem(optionText, item);
                        })
                      }
                      .width('100%')
                      .alignItems(HorizontalAlign.Start)
                      .margin({ bottom: 16 })
                    }

                    // 答案对比
                    Row() {
                      Column() {
                        Text('您的答案')
                          .fontSize(12)
                          .fontColor('#666666')
                          .margin({ bottom: 4 })
                        
                        Text(item.userAnswer || '未答')
                          .fontSize(16)
                          .fontColor('#DC3545')
                          .fontWeight(FontWeight.Medium)
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)

                      Column() {
                        Text('正确答案')
                          .fontSize(12)
                          .fontColor('#666666')
                          .margin({ bottom: 4 })
                        
                        Text(item.answer)
                          .fontSize(16)
                          .fontColor('#28A745')
                          .fontWeight(FontWeight.Medium)
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                    }
                    .width('100%')
                    .margin({ bottom: 16 })

                    // 解析（优先显示图片）
                    if (item.analysis || this.getQuestionAnalysisPic(item)) {
                      Column() {
                        Text('解析')
                          .fontSize(14)
                          .fontColor('#666666')
                          .alignSelf(ItemAlign.Start)
                          .margin({ bottom: 8 })

                        if (this.getQuestionAnalysisPic(item)) {
                          // 显示解析图片，宽度设置为100%
                          Image(this.getQuestionAnalysisPic(item))
                            .width('100%') // 解析图片宽度为100%
                            .objectFit(ImageFit.Contain)
                            .backgroundColor('#F8F9FA')
                            .border({
                              width: 1,
                              color: '#E0E0E0'
                            })
                            .padding(12)
                            .borderRadius(8)
                            .onComplete((event) => {
                              console.log('解析图片加载成功');
                            })
                            .onError((event) => {
                              console.error('解析图片加载失败');
                            })
                        } else if (item.analysis) {
                          // 显示解析文本
                          Text(item.analysis)
                            .fontSize(14)
                            .fontColor('#333333')
                            .lineHeight(20)
                            .width('100%')
                            .padding(12)
                            .backgroundColor('#F8F9FA')
                            .borderRadius(8)
                        }
                      }
                      .width('100%')
                      .alignItems(HorizontalAlign.Start)
                      .margin({ bottom: 16 })
                    }

                    // 底部信息和操作按钮
                    Row() {
                      Column() {
                        Text(`错误次数：${item.wrongNum}`)
                          .fontSize(12)
                          .fontColor('#999999')
                        
                        Text(`回顾次数：${item.reviewNum}`)
                          .fontSize(12)
                          .fontColor('#999999')
                        
                        Text(`创建时间：${item.createdAt}`)
                          .fontSize(12)
                          .fontColor('#999999')
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)

                      Button('添加笔记')
                        .fontSize(12)
                        .fontColor('#4A90E2')
                        .backgroundColor('#F0F8FF')
                        .borderRadius(4)
                        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                        .onClick(() => this.gotoAddErrorNote(item))
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Top)
                  }
                  .width('100%')
                  .padding(20)
                  .backgroundColor('#FFFFFF')
                  .borderRadius(12)
                  .alignItems(HorizontalAlign.Start)
                }
              })

              // 加载更多指示器
              if (this.hasMore) {
                ListItem() {
                  Row() {
                    if (this.loadingMore) {
                      LoadingProgress()
                        .width(20)
                        .height(20)
                        .margin({ right: 8 })
                    }
                    
                    Text(this.loadingMore ? '正在加载...' : '上拉加载更多')
                      .fontSize(14)
                      .fontColor('#999999')
                  }
                  .width('100%')
                  .height(50)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(VerticalAlign.Center)
                }
                .onClick(() => this.onLoadMore())
              } else if (this.wrongQuestions.length > 0) {
                ListItem() {
                  Text('已加载全部错题')
                    .fontSize(14)
                    .fontColor('#999999')
                    .width('100%')
                    .height(50)
                    .textAlign(TextAlign.Center)
                    .alignSelf(ItemAlign.Center)
                }
              }
            }
            .width('95%')
            .alignSelf(ItemAlign.Center)
            .padding({ top: 16, bottom: 20 })
            .onReachEnd(() => this.onLoadMore())
          }
          .onRefreshing(() => this.onRefresh())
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
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}