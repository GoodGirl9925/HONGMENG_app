import router from '@ohos.router';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';

// 定义错题详情接口（根据新的API返回格式）
interface ErrorQuestionData {
  wrongId: number; // 错题记录ID
  questionId: number; // 题目ID
  typeId: number | null; // 类型ID
  content: string; // 题目内容
  options: string; // 选项（JSON字符串）
  answer: string; // 正确答案
  userRemark: string | null; // 用户备注
  memberId: number; // 会员ID
  userAnswer: string; // 用户答案
  analysis: string; // 解析
  difficulty: number; // 难度
  isImportant: number; // 是否重要
  source: string; // 来源
  createdAt: string; // 创建时间
  updatedAt: string; // 更新时间
  questionType: string; // 题目类型
  year: string | null; // 年份
  reviewNum: number; // 复习次数
  wrongStatus: number; // 错题状态（1-待复习，0-已掌握）
  isFav: number; // 是否收藏（1-已收藏，0-未收藏）
  isDel: number; // 是否删除
  subjectId: number | null; // 科目ID
  wrongNum: number; // 错误次数
  region: string | null; // 地区
}

// 定义API响应接口
interface ApiResponse<T> {
  code: number;
  msg: string;
  data: T;
}

// 定义路由参数接口
interface ErrorDetailParams {
  questionId: number;
  wrongId: number;
}

@Entry
@Component
struct ErrorQuestionDetail {
  // 接收路由参数
  @State routeParams: ErrorDetailParams = router.getParams() as ErrorDetailParams;
  
  // 错题详情数据
  @State errorQuestion: ErrorQuestionData | null = null;
  @State isLoading: boolean = true;
  
  aboutToAppear() {
    // 设置状态栏为透明
    try {
      const context = getContext(this) as common.UIAbilityContext;
      window.getLastWindow(context).then((win) => {
        win.setWindowSystemBarEnable(['status']);
        win.setWindowSystemBarProperties({
          statusBarColor: '#00000000', // 完全透明
          navigationBarColor: '#FFFFFF',
          statusBarContentColor: '#FFFFFF', // 状态栏内容为白色
          navigationBarContentColor: '#000000'
        });
      }).catch(() => {
        console.error('设置状态栏失败');
      });
    } catch (error) {
      console.error('设置状态栏失败: ' + error);
    }

    // 加载错题详情
    this.loadErrorQuestionDetail();
  }

  // 加载错题详情
  async loadErrorQuestionDetail() {
    try {
      this.isLoading = true;
      
      // 调用接口获取错题详情，使用wrongId作为参数
      const response = await RequestAxios.get<ApiResponse<ErrorQuestionData>>(
        `/service/questions/${this.routeParams.wrongId}`
      );

      if (response && response.code === 200) {
        this.errorQuestion = response.data;
        console.info('错题详情加载成功:', JSON.stringify(this.errorQuestion));
      } else {
        promptAction.showToast({
          message: response?.msg || '获取错题详情失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('加载错题详情失败:', error);
      promptAction.showToast({
        message: '加载失败，请重试',
        duration: 2000
      });
    } finally {
      this.isLoading = false;
    }
  }

  // 返回上一页
  goBack(): void {
    router.back();
  }

  // 获取题型标签背景色
  getQuestionTypeBgColor(type: string): string {
    switch (type) {
      case '单选题':
      case '1':
        return '#2196F3';
      case '多选题':
      case '2':
        return '#4CAF50';
      case '填空题':
      case '3':
        return '#FF9800';
      case '简答题':
      case '4':
        return '#9C27B0';
      default:
        return '#808080';
    }
  }

  // 解析选项JSON字符串
  parseOptions(optionsJson: string): Record<string, string> {
    try {
      return JSON.parse(optionsJson) as Record<string, string>;
    } catch (error) {
      console.error('解析选项失败:', error);
      return {} as Record<string, string>;
    }
  }

  // 获取题型名称
  getQuestionTypeName(type: string): string {
    switch (type) {
      case '1':
        return '单选题';
      case '2':
        return '多选题';
      case '3':
        return '填空题';
      case '4':
        return '简答题';
      default:
        return type || '未知类型';
    }
  }

  // 获取难度文字
  getDifficultyText(difficulty: number): string {
    switch (difficulty) {
      case 1:
        return '简单';
      case 2:
        return '中等';
      case 3:
        return '困难';
      case 4:
        return '极难';
      default:
        return '未知';
    }
  }

  // 获取难度颜色
  getDifficultyColor(difficulty: number): string {
    switch (difficulty) {
      case 1:
        return '#4CAF50'; // 绿色
      case 2:
        return '#FF9800'; // 橙色
      case 3:
        return '#F44336'; // 红色
      case 4:
        return '#9C27B0'; // 紫色
      default:
        return '#808080'; // 灰色
    }
  }

  build() {
    Stack() {
      // 背景图（整页覆盖包括状态栏）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      // 主要内容布局
      Column() {
        // 顶部导航栏（固定在顶部）
        Row() {
          // 返回按钮
          Image($rawfile('left_icon.png'))
            .width(14)
            .height(14)
            .fillColor('#FFFFFF')
            .onClick(() => this.goBack())

          // 标题
          Text('错题详情')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')

          // 右侧空白占位，保持导航栏布局平衡
          Blank()
            .width(20)
            .height(20)
        }
        .width('100%')
        .height(50)
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ left: 16, right: 16, top: 30 }) // 顶部增加状态栏间距
        .zIndex(999) // 确保在最上层

        if (this.isLoading) {
          // 加载状态
          Column() {
            LoadingProgress()
              .width(40)
              .height(40)
              .color('#FFFFFF')
              .margin({ bottom: 16 })

            Text('正在加载错题详情...')
              .fontSize(16)
              .fontColor('#FFFFFF')
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          // 可滚动的内容区域
          Scroll() {
            Column() {
              if (this.errorQuestion) {
                // 题目信息卡片
                Column() {
                  // 题目标题区域
                  Row() {
                    // 题型标签
                    Text(this.getQuestionTypeName(this.errorQuestion.questionType))
                      .fontSize(12)
                      .fontColor('#FFFFFF')
                      .backgroundColor(this.getQuestionTypeBgColor(this.errorQuestion.questionType))
                      .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                      .borderRadius(12)

                    // 难度标签
                    Text(this.getDifficultyText(this.errorQuestion.difficulty))
                      .fontSize(12)
                      .fontColor('#FFFFFF')
                      .backgroundColor(this.getDifficultyColor(this.errorQuestion.difficulty))
                      .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                      .borderRadius(12)
                      .margin({ left: 8 })

                    Blank()

                    // 收藏图标
                    if (this.errorQuestion.isFav === 1) {
                      Text('★')
                        .fontSize(18)
                        .fontColor('#FFC107')
                    }
                  }
                  .width('100%')
                  .margin({ bottom: 16 })

                  // 题目内容
                  Column() {
                    Text('题目内容')
                      .fontSize(14)
                      .fontColor('#666666')
                      .fontWeight(FontWeight.Medium)
                      .alignSelf(ItemAlign.Start)
                      .margin({ bottom: 8 })

                    Text(this.errorQuestion.content)
                      .fontSize(15)
                      .fontColor('#333333')
                      .lineHeight(22)
                      .width('100%')
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
                  .margin({ bottom: 20 })

                  // 选项（如果存在）
                  if (this.errorQuestion.options) {
                    Column() {
                      Text('选项')
                        .fontSize(14)
                        .fontColor('#666666')
                        .fontWeight(FontWeight.Medium)
                        .alignSelf(ItemAlign.Start)
                        .margin({ bottom: 8 })

                      Column() {
                        // 解析并显示选项
                        ForEach(Object.entries(this.parseOptions(this.errorQuestion.options)), (option: [string, string]) => {
                          Row() {
                            Text(`${option[0]}.`)
                              .fontSize(14)
                              .fontColor('#666666')
                              .width(30)
                              .textAlign(TextAlign.Center)

                            Text(option[1])
                              .fontSize(14)
                              .fontColor('#333333')
                              .layoutWeight(1)
                              .lineHeight(20)
                          }
                          .width('100%')
                          .alignItems(VerticalAlign.Top)
                          .margin({ bottom: 8 })
                        })
                      }
                      .width('100%')
                      .backgroundColor('#F8F9FA')
                      .borderRadius(6)
                      .padding(12)
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Start)
                    .margin({ bottom: 20 })
                  }

                  // 答案对比区域
                  Row() {
                    // 我的答案
                    Column() {
                      Text('我的答案')
                        .fontSize(14)
                        .fontColor('#666666')
                        .fontWeight(FontWeight.Medium)
                        .alignSelf(ItemAlign.Start)
                        .margin({ bottom: 8 })

                      Text(this.errorQuestion.userAnswer)
                        .fontSize(16)
                        .fontColor('#FF4444')
                        .fontWeight(FontWeight.Bold)
                        .backgroundColor('#FFEBEE')
                        .borderRadius(6)
                        .padding(12)
                        .textAlign(TextAlign.Center)
                        .width('100%')
                    }
                    .layoutWeight(1)

                    // 分隔符
                    Column() {
                      Text('VS')
                        .fontSize(12)
                        .fontColor('#999999')
                        .margin({ top: 20 })
                    }
                    .width(40)
                    .alignItems(HorizontalAlign.Center)

                    // 正确答案
                    Column() {
                      Text('正确答案')
                        .fontSize(14)
                        .fontColor('#666666')
                        .fontWeight(FontWeight.Medium)
                        .alignSelf(ItemAlign.Start)
                        .margin({ bottom: 8 })

                      Text(this.errorQuestion.answer)
                        .fontSize(16)
                        .fontColor('#4CAF50')
                        .fontWeight(FontWeight.Bold)
                        .backgroundColor('#E8F5E8')
                        .borderRadius(6)
                        .padding(12)
                        .textAlign(TextAlign.Center)
                        .width('100%')
                    }
                    .layoutWeight(1)
                  }
                  .width('100%')
                  .margin({ bottom: 20 })

                  // 题目解析
                  if (this.errorQuestion.analysis) {
                    Column() {
                      Text('题目解析')
                        .fontSize(14)
                        .fontColor('#666666')
                        .fontWeight(FontWeight.Medium)
                        .alignSelf(ItemAlign.Start)
                        .margin({ bottom: 8 })

                      Text(this.errorQuestion.analysis)
                        .fontSize(15)
                        .fontColor('#333333')
                        .lineHeight(22)
                        .backgroundColor('#F0F8FF')
                        .borderRadius(6)
                        .padding(12)
                        .width('100%')
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Start)
                    .margin({ bottom: 20 })
                  }

                  // 统计信息区域
                  Column() {
                    Text('错题统计')
                      .fontSize(14)
                      .fontColor('#666666')
                      .fontWeight(FontWeight.Medium)
                      .alignSelf(ItemAlign.Start)
                      .margin({ bottom: 12 })

                    Row() {
                      // 错误次数
                      Column() {
                        Text(this.errorQuestion.wrongNum.toString())
                          .fontSize(20)
                          .fontWeight(FontWeight.Bold)
                          .fontColor('#F44336')
                        Text('错误次数')
                          .fontSize(12)
                          .fontColor('#666666')
                          .margin({ top: 4 })
                      }
                      .layoutWeight(1)
                      .alignItems(HorizontalAlign.Center)

                      // 分割线
                      Divider()
                        .vertical(true)
                        .height(40)
                        .strokeWidth(1)
                        .color('#E5E5E5')

                      // 复习次数
                      Column() {
                        Text(this.errorQuestion.reviewNum.toString())
                          .fontSize(20)
                          .fontWeight(FontWeight.Bold)
                          .fontColor('#4CAF50')
                        Text('复习次数')
                          .fontSize(12)
                          .fontColor('#666666')
                          .margin({ top: 4 })
                      }
                      .layoutWeight(1)
                      .alignItems(HorizontalAlign.Center)

                      // 分割线
                      Divider()
                        .vertical(true)
                        .height(40)
                        .strokeWidth(1)
                        .color('#E5E5E5')

                      // 状态
                      Column() {
                        Text(this.errorQuestion.wrongStatus === 1 ? '待复习' : '已掌握')
                          .fontSize(14)
                          .fontWeight(FontWeight.Bold)
                          .fontColor(this.errorQuestion.wrongStatus === 1 ? '#FF9800' : '#4CAF50')
                        Text('当前状态')
                          .fontSize(12)
                          .fontColor('#666666')
                          .margin({ top: 4 })
                      }
                      .layoutWeight(1)
                      .alignItems(HorizontalAlign.Center)
                    }
                    .width('100%')
                    .height(60)
                    .backgroundColor('#F8FBFF')
                    .borderRadius(8)
                    .justifyContent(FlexAlign.SpaceEvenly)
                    .alignItems(VerticalAlign.Center)
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
                  .margin({ bottom: 20 })

                  // 题目详细信息
                  Column() {
                    Text('题目信息')
                      .fontSize(14)
                      .fontColor('#666666')
                      .fontWeight(FontWeight.Medium)
                      .alignSelf(ItemAlign.Start)
                      .margin({ bottom: 12 })

                    Column({ space: 8 }) {
                      Row() {
                        Text('题目ID：')
                          .fontSize(13)
                          .fontColor('#999999')
                          .width(80)
                        Text(this.errorQuestion.questionId.toString())
                          .fontSize(13)
                          .fontColor('#333333')
                          .layoutWeight(1)
                      }
                      .width('100%')

                      Row() {
                        Text('来源：')
                          .fontSize(13)
                          .fontColor('#999999')
                          .width(80)
                        Text(this.errorQuestion.source || '未知')
                          .fontSize(13)
                          .fontColor('#333333')
                          .layoutWeight(1)
                      }
                      .width('100%')

                      Row() {
                        Text('年份：')
                          .fontSize(13)
                          .fontColor('#999999')
                          .width(80)
                        Text(this.errorQuestion.year || '未知')
                          .fontSize(13)
                          .fontColor('#333333')
                          .layoutWeight(1)
                      }
                      .width('100%')

                      Row() {
                        Text('更新时间：')
                          .fontSize(13)
                          .fontColor('#999999')
                          .width(80)
                        Text(this.errorQuestion.updatedAt || '未知')
                          .fontSize(13)
                          .fontColor('#333333')
                          .layoutWeight(1)
                      }
                      .width('100%')
                    }
                    .width('100%')
                    .backgroundColor('#F8F9FA')
                    .borderRadius(6)
                    .padding(12)
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .padding(16)
                .linearGradient({
                  angle: 180,
                  colors: [
                    ['#f8fbff', 0.0],
                    ['#ffffff', 0.1],
                    ['#ffffff', 1.0]
                  ]
                })
                .shadow({
                  radius: 8,
                  color: 'rgba(0, 0, 0, 0.08)',
                  offsetX: 0,
                  offsetY: 2
                })
                .margin({ bottom: 16 })

              } else {
                // 无数据状态
                Column() {
                  Text('😔')
                    .fontSize(48)
                    .margin({ bottom: 16 })

                  Text('暂无错题详情')
                    .fontSize(16)
                    .fontColor('#FFFFFF')
                    .margin({ bottom: 8 })

                  Text('请检查网络连接或重试')
                    .fontSize(14)
                    .fontColor('rgba(255, 255, 255, 0.8)')
                }
                .width('100%')
                .height(300)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
              }
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding({ left: 16, right: 16, top: 16, bottom: 20 }) // 左右增加间距，顶部间距，底部安全间距
          }
          .width('100%')
          .scrollable(ScrollDirection.Vertical)
          .scrollBar(BarState.Auto)
          .edgeEffect(EdgeEffect.Spring)
        }
      }
      .width('100%')
      .height('100%')
    }
    .height('100%')
  }
} 