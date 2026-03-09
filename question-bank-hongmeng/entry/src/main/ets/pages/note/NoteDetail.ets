// 笔记详情界面
import router from '@ohos.router';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import { RequestAxios } from '../../http/axios';
import promptAction from '@ohos.promptAction';

// 定义笔记详情数据接口（根据新的API返回格式）
interface NoteDetailData {
  noteId: number; // 笔记ID
  noteTitle: string; // 笔记标题
  noteContent: string; // 笔记内容
  memberId: number; // 会员ID
  noteType: number; // 笔记类型
  wrongReason: number; // 错误原因
  subjectId: number | null; // 科目ID
  userAnswer: string; // 用户答案
  analysis: string; // 解析
  knowledge: string; // 知识点
  content: string; // 题目内容
  options: string; // 选项（JSON字符串）
  answer: string; // 正确答案
  topicName: string; // 话题名称
}

// 定义API响应接口
interface NoteDetailResponse {
  code: number;
  msg: string;
  data: NoteDetailData;
}

// 定义路由参数接口
interface NoteDetailParams {
  noteId: number;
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

// 获取笔记类型名称
function getNoteTypeName(noteType: number): string {
  switch (noteType) {
    case 1:
      return '单选题笔记';
    case 2:
      return '多选题笔记';
    case 3:
      return '填空题笔记';
    case 4:
      return '简答题笔记';
    default:
      return '笔记';
  }
}

// 获取笔记类型颜色
function getNoteTypeColor(noteType: number): string {
  switch (noteType) {
    case 1:
      return '#2196F3'; // 蓝色 - 单选题
    case 2:
      return '#4CAF50'; // 绿色 - 多选题
    case 3:
      return '#FF9800'; // 橙色 - 填空题
    case 4:
      return '#9C27B0'; // 紫色 - 简答题
    default:
      return '#666666'; // 灰色 - 默认
  }
}

// 获取错误原因描述
function getWrongReasonText(wrongReason: number): string {
  switch (wrongReason) {
    case 1:
      return '理解错误';
    case 2:
      return '计算错误';
    case 3:
      return '粗心大意';
    case 4:
      return '知识盲点';
    case 5:
      return '方法错误';
    default:
      return '其他原因';
  }
}

// 获取错误原因颜色
function getWrongReasonColor(wrongReason: number): string {
  switch (wrongReason) {
    case 1:
      return '#F44336'; // 红色
    case 2:
      return '#FF9800'; // 橙色
    case 3:
      return '#2196F3'; // 蓝色
    case 4:
      return '#9C27B0'; // 紫色
    case 5:
      return '#4CAF50'; // 绿色
    default:
      return '#808080'; // 灰色
  }
}

// 解析选项JSON字符串
function parseOptions(optionsJson: string): Record<string, string> {
  try {
    if (!optionsJson || optionsJson.trim() === '' || optionsJson === '{}') {
      return {};
    }
    return JSON.parse(optionsJson) as Record<string, string>;
  } catch (error) {
    console.error('解析选项失败:', error);
    return {};
  }
}

// 检查字符串是否为空
function isEmptyString(str: string | null | undefined): boolean {
  return !str || str.trim() === '';
}

@Entry
@Component
struct NoteDetail {
  // 接收路由参数
  @State params: NoteDetailParams = router.getParams() as NoteDetailParams;
  
  // 笔记详情数据
  @State noteDetail: NoteDetailData | null = null;
  @State loading: boolean = false;
  @State loadError: boolean = false;

  // 折叠状态
  @State isAnalysisExpanded: boolean = false; // 解析折叠状态
  @State isCorrectAnswerExpanded: boolean = false; // 正确答案折叠状态

  aboutToAppear() {
    console.info('笔记详情页面接收到的参数：', JSON.stringify(this.params));
    
    // 获取笔记详情数据
    this.getNoteDetail();
    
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
        console.error('设置状态栏失败');
      });
    } catch (error) {
      console.error('设置状态栏失败: ' + error);
    }
  }

  // 页面显示时重新获取数据
  onPageShow() {
    console.log('笔记详情页面显示，重新获取数据');
    // 每次页面显示时重新获取笔记详情
    this.getNoteDetail();
  }

  // 获取笔记详情
  async getNoteDetail() {
    if (!this.params.noteId) {
      console.error('笔记ID为空');
      this.loadError = true;
      return;
    }

    try {
      this.loading = true;
      this.loadError = false;

      console.info('请求笔记详情，ID：', this.params.noteId);

      // 调用笔记详情接口
      const result = await RequestAxios.get<NoteDetailResponse>(`/service/note/${this.params.noteId}`);

      console.log('笔记详情接口返回结果：', JSON.stringify(result));

      if (result.code === 200 && result.data) {
        this.noteDetail = result.data;
        console.log('笔记详情获取成功');
      } else {
        console.error('获取笔记详情失败：', result.msg);
        this.loadError = true;
        promptAction.showToast({
          message: result.msg || '获取笔记详情失败',
          duration: 3000
        });
      }
    } catch (error) {
      console.error('请求笔记详情失败：', JSON.stringify(error));
      this.loadError = true;
      promptAction.showToast({
        message: '网络异常，请稍后再试',
        duration: 3000
      });
    } finally {
      this.loading = false;
    }
  }

  // 返回上一页
  goBack(): void {
    router.back();
  }

  // 编辑笔记
  editNote(): void {
    if (this.noteDetail) {
      router.pushUrl({
        url: 'pages/note/AddNote',
        params: {
          noteId: this.noteDetail.noteId
        }
      }).catch((error: Error) => {
        console.error('跳转编辑页面失败:', error.message);
        promptAction.showToast({
          message: '跳转失败，请稍后再试',
          duration: 2000
        });
      });
    }
  }

  // 解析题目内容JSON字符串
  parseQuestionContent(): ContentItem[] {
    if (this.noteDetail && this.noteDetail.content) {
      try {
        return JSON.parse(this.noteDetail.content) as ContentItem[];
      } catch (error) {
        console.error('解析题目内容失败:', error);
        // 如果解析失败，返回简单的文本内容
        return [{
          index: 1,
          type: 'text',
          content: this.noteDetail.content
        }];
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
    if (this.noteDetail && this.noteDetail.analysis) {
      try {
        return JSON.parse(this.noteDetail.analysis) as ContentItem[];
      } catch (error) {
        console.error('解析题目解析内容失败:', error);
        // 如果解析失败，返回简单的文本内容
        return [{
          index: 1,
          type: 'text',
          content: this.noteDetail.analysis
        }];
      }
    }
    return [];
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
  renderCorrectAnswerContent() {
    if (this.noteDetail && !isEmptyString(this.noteDetail.answer)) {
      if (this.parseCorrectAnswer(this.noteDetail.answer)) {
        // 渲染结构化答案
        this.buildStructuredAnswerContent(this.parseCorrectAnswer(this.noteDetail.answer)!);
      } else {
        // 回退到简单文本显示
        this.buildSimpleCorrectAnswerContent(this.noteDetail.answer);
      }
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
              .fontColor('#4CAF50')
              .fontWeight(FontWeight.Bold)
              .backgroundColor('rgba(76, 175, 80, 0.1)')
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
                  .fontColor('#4CAF50')
                  .fontWeight(FontWeight.Medium)
                  .textAlign(TextAlign.Start)
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .margin({ right: 6, bottom: 4 })
                  .borderRadius(4)
                  .backgroundColor('rgba(76, 175, 80, 0.08)')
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
                    color: '#4CAF50'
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
                  .fontColor('#4CAF50')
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
      .fontColor('#4CAF50')
      .fontWeight(FontWeight.Bold)
      .textAlign(TextAlign.Center)
      .width('100%')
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

        // 标题
        Text('笔记详情')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')

        // 编辑按钮
        if (this.noteDetail && !this.loading && !this.loadError) {
          Text('编辑')
            .fontSize(16)
            .fontColor('#FFFFFF')
            .onClick(() => this.editNote())
        } else {
          Blank()
            .width(30)
            .height(16)
        }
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

          Text('正在加载笔记详情...')
            .fontSize(16)
            .fontColor('#FFFFFF')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (this.loadError || !this.noteDetail) {
        // 错误状态
        Column() {
          Text('😔')
            .fontSize(48)
            .margin({ bottom: 16 })

          Text('加载失败')
            .fontSize(18)
            .fontColor('#FFFFFF')
            .margin({ bottom: 8 })

          Text('笔记详情获取失败，请稍后再试')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ bottom: 20 })

          Button('重新加载')
            .fontSize(16)
            .fontColor('#4A90E2')
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .padding({ left: 20, right: 20, top: 10, bottom: 10 })
            .onClick(() => this.getNoteDetail())
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        // 内容区域
        Scroll() {
          Column() {
            // 笔记内容卡片
            Column() {
              // 标签区域：笔记类型、错误原因、话题名称
              Row() {
                  // 笔记类型标签
                  Text(getNoteTypeName(this.noteDetail.noteType))
                    .fontSize(12)
                    .fontColor('#FFFFFF')
                    .backgroundColor(getNoteTypeColor(this.noteDetail.noteType))
                  .borderRadius(12)
                  .padding({ left: 12, right: 12, top: 4, bottom: 4 })

                // 错误原因标签
                Text(getWrongReasonText(this.noteDetail.wrongReason))
                  .fontSize(12)
                  .fontColor('#FFFFFF')
                  .backgroundColor(getWrongReasonColor(this.noteDetail.wrongReason))
                  .borderRadius(12)
                  .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                  .margin({ left: 8 })

                Blank()

                // 话题标签（当数据不为空时展示）
                if (!isEmptyString(this.noteDetail.topicName)) {
                  Text(this.noteDetail.topicName)
                    .fontSize(12)
                    .fontColor('#4A90E2')
                    .backgroundColor('#E8F4FF')
                    .borderRadius(12)
                    .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                    .maxLines(2) // 最多显示2行
                    .textOverflow({ overflow: TextOverflow.Ellipsis }) // 超出显示省略号
                    .wordBreak(WordBreak.BREAK_ALL) // 允许单词内换行
                    .constraintSize({ maxWidth: 120 }) // 限制最大宽度
                }
              }
              .width('100%')
              .margin({ bottom: 16 })
              .alignItems(VerticalAlign.Top) // 顶部对齐，防止换行后布局问题

              // 笔记标题（当数据不为空时展示）
              if (!isEmptyString(this.noteDetail.noteTitle)) {
                Column() {
                  Text('笔记标题')
                    .fontSize(14)
                    .fontColor('#666666')
                    .fontWeight(FontWeight.Medium)
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 8 })

                  Text(this.noteDetail.noteTitle)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#333333')
                    .backgroundColor('#FFF9E6')
                    .borderRadius(6)
                    .padding(12)
                    .width('100%')
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .margin({ bottom: 20 })
              }

              // 题目内容（当数据不为空时展示）
              if (!isEmptyString(this.noteDetail.content)) {
                Column() {
                  Text('题目内容')
                    .fontSize(14)
                    .fontColor('#666666')
                    .fontWeight(FontWeight.Medium)
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 8 })

                  // 题目内容（支持文本和图片混合显示）
                  Column({ space: 12 }) {
                    ForEach(this.parseQuestionContent(), (item: ContentItem) => {
                      if (item.type === 'text') {
                        // 显示文本内容
                        Text(item.content)
                    .fontSize(15)
                    .fontColor('#333333')
                    .lineHeight(22)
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
                    .width('100%')
                    .padding(12)
                  .backgroundColor('#F8F9FA')
                  .borderRadius(8)
                  .border({
                    width: 1,
                    color: '#E5E7EB'
                  })
                  .alignItems(HorizontalAlign.Start)
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
                  .margin({ bottom: 20 })
                }

              // 选项（当数据不为空时展示）
              // if (!isEmptyString(this.noteDetail.options)) {
              //   if (Object.keys(parseOptions(this.noteDetail.options)).length > 0) {
              //     Column() {
              //       Text('选项')
              //         .fontSize(14)
              //         .fontColor('#666666')
              //         .fontWeight(FontWeight.Medium)
              //         .alignSelf(ItemAlign.Start)
              //         .margin({ bottom: 8 })

              //       Column() {
              //         // 解析并显示选项
              //         ForEach(Object.entries(parseOptions(this.noteDetail.options)), (option: [string, string]) => {
              //           Row() {
              //             Text(`${option[0]}.`)
              //               .fontSize(14)
              //               .fontColor('#666666')
              //               .width(30)
              //               .textAlign(TextAlign.Center)

              //             Text(option[1])
              //               .fontSize(14)
              //               .fontColor('#333333')
              //   .layoutWeight(1)
              //               .lineHeight(20)
              //   }
              //   .width('100%')
              //   .alignItems(VerticalAlign.Top)
              //           .margin({ bottom: 8 })
              //         })
              //       }
              //       .width('100%')
              //       .backgroundColor('#F8F9FA')
              //       .borderRadius(6)
              //       .padding(12)
              //     }
              //     .width('100%')
              //     .alignItems(HorizontalAlign.Start)
              //     .margin({ bottom: 20 })
              //   }
              // }

              // 答案对比区域（当数据不为空时展示）
              if (!isEmptyString(this.noteDetail.answer)) {
                // Row() {
                //   // 我的答案
                //   Column() {
                //     Text('我的答案')
                //       .fontSize(14)
                //       .fontColor('#666666')
                //       .fontWeight(FontWeight.Medium)
                //       .alignSelf(ItemAlign.Start)
                //       .margin({ bottom: 8 })

                //     Text(this.noteDetail.userAnswer || '未作答')
                //       .fontSize(16)
                //       .fontColor('#FF4444')
                //       .fontWeight(FontWeight.Bold)
                //       .backgroundColor('#FFEBEE')
                //       .borderRadius(6)
                //       .padding(12)
                //       .textAlign(TextAlign.Center)
                //       .width('100%')
                //   }
                //   .layoutWeight(1)

                //   // 分隔符
                //   Column() {
                //     Text('VS')
                //       .fontSize(12)
                //       .fontColor('#999999')
                //       .margin({ top: 20 })
                //   }
                //   .width(40)
                //   .alignItems(HorizontalAlign.Center)

                  // 正确答案
                  Column() {
                    // 正确答案标题（可点击展开/收起）
                    Row() {
                      Stack() {
                        Circle()
                          .width(20)
                          .height(20)
                          .fill('linear-gradient(135deg, #4CAF50 0%, #45A049 100%)')
                        
                        Text('✓')
                      .fontSize(12)
                          .fontColor('#FFFFFF')
                          .fontWeight(FontWeight.Bold)
                  }
                      .margin({ right: 8 })

                    Text('正确答案')
                      .fontSize(14)
                      .fontColor('#666666')
                      .fontWeight(FontWeight.Medium)
                        .layoutWeight(1)

                      // 折叠/展开图标
                      Text(this.isCorrectAnswerExpanded ? '▲' : '▼')
                        .fontSize(14)
                      .fontColor('#4CAF50')
                      .fontWeight(FontWeight.Bold)
                        .margin({ left: 8 })
                        .animation({
                          duration: 300,
                          curve: Curve.EaseInOut
                        })
                    }
                    .width('100%')
                    .height(44)
                    .padding({ left: 16, right: 16 })
                    .backgroundColor('#F0F8F0')
                    .borderRadius(8)
                    .border({
                      width: 1,
                      color: '#E5E7EB'
                    })
                    .alignItems(VerticalAlign.Center)
                    .onClick(() => {
                      this.isCorrectAnswerExpanded = !this.isCorrectAnswerExpanded;
                    })

                    // 正确答案内容（可折叠）
                    if (this.isCorrectAnswerExpanded) {
                      Column() {
                        this.renderCorrectAnswerContent()
                      }
                      .backgroundColor('#E8F5E8')
                      .borderRadius(6)
                      .padding(12)
                      .width('100%')
                      .alignItems(HorizontalAlign.Start)
                      .margin({ top: 8 })
                      .opacity(this.isCorrectAnswerExpanded ? 1 : 0)
                      .animation({
                        duration: 300,
                        curve: Curve.EaseInOut
                      })
                    }
                  }
                  // .layoutWeight(1)
                // }
                .width('100%')
                .margin({ bottom: 20 })
              }

              // 题目解析（当数据不为空时展示）
              if (!isEmptyString(this.noteDetail.analysis)) {
                Column() {
                  // 解析标题（可点击展开/收起）
                  Row() {
                    Stack() {
                      Circle()
                        .width(20)
                        .height(20)
                        .fill('linear-gradient(135deg, #2196F3 0%, #1976D2 100%)')
                      
                      Text('?')
                        .fontSize(12)
                        .fontColor('#FFFFFF')
                        .fontWeight(FontWeight.Bold)
                    }
                    .margin({ right: 8 })
                    
                  Text('题目解析')
                    .fontSize(14)
                    .fontColor('#666666')
                  .fontWeight(FontWeight.Medium)
                      .layoutWeight(1)
                    
                    // 折叠/展开图标
                    Text(this.isAnalysisExpanded ? '▲' : '▼')
                      .fontSize(14)
                      .fontColor('#2196F3')
                      .fontWeight(FontWeight.Bold)
                      .margin({ left: 8 })
                      .animation({
                        duration: 300,
                        curve: Curve.EaseInOut
                      })
                  }
                  .width('100%')
                  .height(44)
                  .padding({ left: 16, right: 16 })
                  .backgroundColor('#F0F8FF')
                  .borderRadius(8)
                  .border({
                    width: 1,
                    color: '#E5E7EB'
                  })
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => {
                    this.isAnalysisExpanded = !this.isAnalysisExpanded;
                  })

                  // 解析内容（可折叠）
                  if (this.isAnalysisExpanded) {
                    // 题目解析内容（支持文本和图片混合显示）
                    Column({ space: 12 }) {
                      ForEach(this.parseAnalysisContent(), (item: ContentItem) => {
                        if (item.type === 'text') {
                          // 显示文本内容
                          Text(item.content)
                    .fontSize(15)
                    .fontColor('#333333')
                    .lineHeight(22)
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
                    .width('100%')
                    .padding(12)
                    .backgroundColor('#F0F8FF')
                    .borderRadius(6)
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



              // 相关知识点（当数据不为空时展示）
              if (!isEmptyString(this.noteDetail.knowledge)) {
                Column() {
                  Text('相关知识点')
                    .fontSize(14)
                    .fontColor('#666666')
                    .fontWeight(FontWeight.Medium)
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 8 })

                  Text(this.noteDetail.knowledge)
                    .fontSize(15)
                    .fontColor('#333333')
                    .lineHeight(22)
                    .backgroundColor('#F0FFF0')
                    .borderRadius(6)
                    .padding(12)
                  .width('100%')
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .margin({ bottom: 20 })
              }

              // 详细信息
              Column() {
                Text('详细信息')
                  .fontSize(14)
                  .fontColor('#666666')
                  .fontWeight(FontWeight.Medium)
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 12 })

                // 信息列表
                Column({ space: 8 }) {
                  // 笔记ID
                  Row() {
                    Text('笔记ID：')
                      .fontSize(14)
                      .fontColor('#999999')
                      .width(80)

                    Text(this.noteDetail.noteId.toString())
                      .fontSize(14)
                      .fontColor('#333333')
                      .layoutWeight(1)
                  }
                  .width('100%')

                  // 笔记类型
                  Row() {
                    Text('笔记类型：')
                      .fontSize(14)
                      .fontColor('#999999')
                      .width(80)

                    Text(getNoteTypeName(this.noteDetail.noteType))
                      .fontSize(14)
                      .fontColor('#333333')
                      .layoutWeight(1)
                  }
                  .width('100%')

                  // 错误原因
                  Row() {
                    Text('错误原因：')
                      .fontSize(14)
                      .fontColor('#999999')
                      .width(80)

                    Text(getWrongReasonText(this.noteDetail.wrongReason))
                      .fontSize(14)
                      .fontColor('#333333')
                      .layoutWeight(1)
                  }
                  .width('100%')

                  // 话题分类（当数据不为空时展示）
                  if (!isEmptyString(this.noteDetail.topicName)) {
                    Row() {
                      Text('话题分类：')
                        .fontSize(14)
                        .fontColor('#999999')
                        .width(80)

                      Text(this.noteDetail.topicName)
                        .fontSize(14)
                        .fontColor('#333333')
                        .layoutWeight(1)
                        .maxLines(3) // 最多显示3行
                        .textOverflow({ overflow: TextOverflow.Ellipsis }) // 超出显示省略号
                        .wordBreak(WordBreak.BREAK_ALL) // 允许单词内换行
                        .lineHeight(20) // 设置行高
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Top) // 顶部对齐
                  }

                  // 科目ID（当数据不为空时展示）
                  if (this.noteDetail.subjectId && this.noteDetail.subjectId > 0) {
                    Row() {
                      Text('科目ID：')
                        .fontSize(14)
                        .fontColor('#999999')
                        .width(80)

                      Text(this.noteDetail.subjectId.toString())
                        .fontSize(14)
                        .fontColor('#333333')
                        .layoutWeight(1)
                    }
                    .width('100%')
                  }
                }
                .width('100%')
                .backgroundColor('#F8F9FA')
                .borderRadius(6)
                .padding(12)
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ top: 70, bottom: 20 })
          }
          .width('90%')
          .alignSelf(ItemAlign.Center)
          .padding({ bottom: 50 }) // 添加底部内边距
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .align(Alignment.Top)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
} 