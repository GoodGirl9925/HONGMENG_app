import router from '@ohos.router';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';

// 随机测试界面
import { QuestionData, QuestionOption } from '../common/QuestionInterfaces';

// 定义科目接口
interface Subject {
  name: string;
  selected: boolean;
}

// 定义题型接口
interface QuestionType {
  name: string;
  selected: boolean;
}

@Entry
@Component
struct RandomTest {
  @State totalQuestions: number = 38888;
  @State completedQuestions: number = 2012;
  @State errorQuestions: number = 390;
  @State collectedQuestions: number = 182;
  @State notes: number = 34;
  @State studyTime: number = 20; // 单位：分钟

  // 科目列表
  @State subjects: Subject[] = [
    { name: '语文', selected: true },
    { name: '数学', selected: false },
    { name: '英语', selected: false },
    { name: '物理', selected: false },
    { name: '化学', selected: false },
    { name: '历史', selected: false },
    { name: '政治', selected: false },
    { name: '地理', selected: false },
    { name: '生物', selected: false }
  ];

  // 题型列表
  @State questionTypes: QuestionType[] = [
    { name: '单选', selected: true },
    { name: '多选', selected: false },
    { name: '填空', selected: false },
    { name: '解答', selected: false }
  ];

  // 选择科目
  selectSubject(index: number) {
    this.subjects.forEach((item, i) => {
      item.selected = (i === index);
    });
  }
  
  // 选择题型
  selectQuestionType(index: number) {
    this.questionTypes.forEach((item, i) => {
      item.selected = (i === index);
    });
  }

  // 题目数量
  @State questionCount: number = 20;
  @State maxQuestionCount: number = 20;

  aboutToAppear() {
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
    // 使用路由返回上一页
    router.back();
  }

  build() {
    Column() {
      // 背景和顶部栏部分
      Stack() {
        // 背景图（整页覆盖包括状态栏）   
        Image($rawfile('community_top_bg.png'))
          .width('100%')
          .height('100%')  // 覆盖整个页面
          .objectFit(ImageFit.Cover)

        // 内容区域使用滚动视图包裹
        Scroll() {
          Column() {
            // 顶部导航栏（透明背景以显示背景图）
            Row() {
              // 返回按钮
              Image($rawfile('left_icon.png'))
                .width(14)
                .height(14)

                .fillColor('#FFFFFF') // 白色图标
                .onClick(() => this.goBack())

              // 标题
              Text('随机测试')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#FFFFFF')
                .alignSelf(ItemAlign.Center) // 白色标题

              // 右侧空白占位，保持导航栏布局平衡
              Blank()
                .width(13)
                .height(13)

            }
            .width('90%')
            .height(50)
            .justifyContent(FlexAlign.SpaceBetween)

            // 学习记录卡片
            Stack() {
              // 背景图片，完整显示
              Image($r('app.media.learn_cord'))
                .width('100%')
                .height(160) // 可根据实际需求调整高度
                .objectFit(ImageFit.Cover)
                .zIndex(0)
                .padding({ top: '0.00vp', right: '0.00px', bottom: '0.00vp', left: '0' })

              // 内容层
              Column() {
                Row(){
                  // 标题
                  Text('学习记录')
                    .fontSize(18)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .margin({ top: '0', right: '0.00vp', bottom: '0.00vp', left: '16.00vp' })
                    .visibility(Visibility.Visible)
                    .alignSelf(ItemAlign.Center)

                  Image($r('app.media.right_arrows'))
                    .width(18)
                    .height(18)
                    .margin({ top: '0.00vp', right: '0.00vp', bottom: '0.00vp', left: '8' }) // 可根据实际需求调整高度
                }
                .margin({ top: '0', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
                .alignSelf(ItemAlign.Start)
                .height('40.00vp')


                // 学习进度
                Row() {
                  Text(`已学 ${this.completedQuestions} 题/${this.totalQuestions} 题`)
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ right: 8 })
                    .padding({ top: '0.00vp', right: '0.00vp', bottom: '0.00vp', left: '0' })
                  Text(`已学${this.studyTime}分钟`)
                    .fontSize(14)
                    .fontColor('#666666')
                }
                .margin({ top: '0.00vp', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
                .width('100.00%')
                .justifyContent(FlexAlign.SpaceBetween)
                .padding({ top: '0.00vp', right: '16', bottom: '0.00vp', left: '16.00vp' })

                Progress({ value: 8, total: 23 })
                  .color('#397efb')
                  .backgroundColor('#fff')
                  .width("90%")
                  .height(17)
                  .margin({ top: '7', right: '4.00vp', bottom: '7', left: '0.00vp' })

                // 数据统计
                Row() {
                  // 已做题
                  Column() {
                    Text(`${this.completedQuestions}`)
                      .fontSize(20)
                      .fontColor('#333333')
                    Text('已做题')
                      .fontSize(12)
                      .fontColor('#999999')
                      .margin({ top: 4 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Center)

                  // 错题
                  Column() {
                    Text(`${this.errorQuestions}`)
                      .fontSize(20)
                      .fontColor('#333333')
                    Text('错题')
                      .fontSize(12)
                      .fontColor('#999999')
                      .margin({ top: 4 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Center)

                  // 收藏题
                  Column() {
                    Text(`${this.collectedQuestions}`)
                      .fontSize(20)
                      .fontColor('#333333')
                    Text('收藏题')
                      .fontSize(12)
                      .fontColor('#999999')
                      .margin({ top: 4 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Center)

                  // 笔记
                  Column() {
                    Text(`${this.notes}`)
                      .fontSize(20)
                      .fontColor('#333333')
                    Text('笔记')
                      .fontSize(12)
                      .fontColor('#999999')
                      .margin({ top: 4 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Center)
                }
                .margin({ top: '0', right: '24.00vp', bottom: '0.00vp', left: '24.00vp' })
                .borderColor('#ff000000')
                .backgroundColor('#f1f6fe')
                .width('90.00%')
                .height('50.00vp')
                .borderRadius('7vp')
              }
              .width('100%')
              .zIndex(1)
              .borderColor('Color.Black')
            }
            .width('90%')
            .height(160) // 与图片高度一致
            .margin({ top: '0', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
            .borderRadius(12)

            // 设置选项区域
            Column() {
              // 所有选项内容区域 - 使用单个白色卡片
              Column() {
                // 科目选择区域
                Column() {
                  // 标题
                  Text('选择科目')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 16 })
                  
                  // 科目选项（两行展示，每行5个）
                  Column({ space: 10 }) {
                    // 第一行科目（前5个）
                    Row({ space: 10 }) {
                      ForEach(this.subjects.slice(0, 5), (subject: Subject, index: number) => {
                        Text(subject.name)
                          .fontSize(12)
                          .fontColor(subject.selected ? '#FFFFFF' : '#333333')
                          .backgroundColor(subject.selected ? '#367cfc' : '#f5f5f5')
                          .textAlign(TextAlign.Center)
                          .borderRadius(20)
                          .width(55)
                          .height(27)
                          .onClick(() => this.selectSubject(index))
                      })
                    }
                    .width('100%')
                    .justifyContent(FlexAlign.SpaceBetween)
                    
                    // 第二行科目（后4个）
                    Row() {
                      ForEach(this.subjects.slice(5), (subject: Subject, index: number) => {
                        Text(subject.name)
                          .fontSize(12)
                          .fontColor(subject.selected ? '#FFFFFF' : '#333333')
                          .backgroundColor(subject.selected ? '#367cfc' : '#f5f5f5')
                          .textAlign(TextAlign.Center)
                          .borderRadius(20)
                          .width(55)
                          .height(30)
                          .onClick(() => this.selectSubject(index + 5))
                      })
                    }
                    .width('100%')
                    .justifyContent(FlexAlign.Start)
                  }
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .padding(16)
                
                // 第一条分割线
                Divider()
                  .vertical(false)
                  .strokeWidth(1)
                  .color('#EEEEEE')
                
                // 题型选择区域
                Column() {
                  // 标题
                  Text('选择题型')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 16 })
                  
                  // 题型选项
                  Row({ space: 20 }) {
                    ForEach(this.questionTypes, (type: QuestionType, index: number) => {
                      Row() {
                        // 圆形选择器
                        Stack() {
                          Circle({ width: 20, height: 20 })
                            .fill(type.selected ? '#367cfc' : '#FFFFFF')
                            .stroke(type.selected ? '#367cfc' : '#CCCCCC')
                            .strokeWidth(1.5)
                          
                          // 如果被选中，显示白色小圆点
                          if (type.selected) {
                            Circle({ width: 12, height: 12 })
                              .fill('#FFFFFF')
                          }
                        }
                        
                        // 题型文字
                        Text(type.name)
                          .fontSize(14)
                          .fontColor('#333333')
                          .margin({ left: 8 })
                      }
                      .onClick(() => this.selectQuestionType(index))
                    })
                  }
                  .width('100%')
                  .justifyContent(FlexAlign.Start)
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .padding(16)
                
                // 第二条分割线
                Divider()
                  .vertical(false)
                  .strokeWidth(1)
                  .color('#EEEEEE')
                
                // 题目数量区域
                Column() {
                  // 标题
                  Text('题目数量')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 16 })
                  
                  // 题目数量滑块
                  Row() {
                    // 滑块
                    Slider({
                      value: this.questionCount,
                      min: 1,
                      max: this.maxQuestionCount,
                      step: 1,
                      style: SliderStyle.OutSet
                    })
                      .width('85%')
                      .trackColor('#E8E8E8') // 轨道颜色
                      .selectedColor('#367cfc') // 已选择部分颜色
                      .showSteps(false)
                      .showTips(false)
                      .onChange((value: number) => {
                        this.questionCount = value;
                      })
                      .height('20.00vp')
                    
                    // 显示数量
                    Text(this.questionCount + '题')
                      .fontSize(14)
                      .fontColor('#333333')
                      .margin({ left: 8 })
                  }
                  .width('100%')
                  .justifyContent(FlexAlign.SpaceBetween)
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .padding({ top: '16', right: '16.00vp', bottom: '16.00vp', left: '16.00vp' })
              }
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
            }
            .width('90%') // 内容宽度为屏幕90%
            .margin({ top: 5, bottom: 15 }) // 添加上下边距
            .alignItems(HorizontalAlign.Center)

            // 按钮区域
            Row() {
              Button('回顾错题')
                .width('40%')
                .height('36vp')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#397efd')
                .margin({ top: '10', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
                .borderRadius(24)
                .borderColor('#397efd')
                .borderWidth('1vp')
                .backgroundColor(Color.White)

              Blank()

              Button('开始练习')
                .width('40%')
                .height('36vp')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#FFFFFF')
                .margin({ top: '10', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
                .linearGradient({
                  angle: 135,
                  colors: [
                    [0x57a9ff, 0.0],  // 起始颜色及位置
                    [0x487af1, 1.0]   // 结束颜色及位置
                  ]
                })
                .borderRadius(24)
            }
            .width('90%')
            .justifyContent(FlexAlign.SpaceBetween)
            .height('45.00vp')

            // 历史记录列表标题
            Row() {
              // 左侧蓝色标记线
              Divider()
                .vertical(true)
                .height(16)
                .width('3vp')
                .color('#397efd')
                .margin({ right: 8 })
                .borderWidth('2.00vp')
                .borderRadius('2vp')
                .borderColor('#2f77fb')
                
              Text('最近练习')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                
              Blank() // 添加弹性空间
              
              // 右侧"查看全部"文本
              Text('查看全部 >')
                .fontSize(14)
                .fontColor('#999999')
            }
            .width('90%')
            .margin({ top: 24, bottom: 12 })
            .justifyContent(FlexAlign.Start)

            // 历史记录列表
            Column() {
              List(){
                ListItem() {
                  this.buildHistoryItem('2023-11-20', 90, 45)
                }

                ListItem() {
                  this.buildHistoryItem('2023-11-19', 85, 40)
                }

                ListItem() {
                  this.buildHistoryItem('2023-11-18', 92, 50)
                }

                // 添加更多历史记录示例
                ListItem() {
                  this.buildHistoryItem('2023-11-17', 88, 42)
                }

                ListItem() {
                  this.buildHistoryItem('2023-11-16', 95, 38)
                }
              }

            }
            .width('90%')
            .margin({bottom: 24})
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .borderColor('#2f77fb')
        }
        .width('100%')
        .height('100%')
        .scrollable(ScrollDirection.Vertical) // 确保可以垂直滚动
        .scrollBar(BarState.Auto) // 自动显示滚动条
        .edgeEffect(EdgeEffect.Spring) // 滚动到边缘时的效果
      }
      // 保持Stack大小占满全屏
      .height('100%')
    }
    // 保持Column大小占满全屏
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  buildHistoryItem(date: string, score: number, time: number) {
    Row() {
      // 左侧内容区域
      Column() {
        // 科目信息
        Row({ space: 8 }) {
          Text('语文')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
          
          Text('填空题')
            .fontSize(14)
            .fontColor('#666666')
            .backgroundColor('#F5F5F5')
            .borderRadius(4)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        }
        .margin({ bottom: 8 })
        
        // 题目信息
        Row({ space: 12 }) {
          // 题目数量
          Row() {
            Image($r('app.media.Vector'))  // 替换为实际的题目图标
              .width('12.00vp')
              .height('14vp')
              .margin({ top: '0.00vp', right: '5', bottom: '0.00vp', left: '0.00vp' })
              .zIndex(1)
              
            
            Text('20题')
              .fontSize(14)
              .fontColor('#666666')
          }
          .height('30vp')
          .width('50.00vp')
          
          // 正确率
          Text('正确率：50%')
            .fontSize(14)
            .fontColor('#666666')
        }
        .height('30.00vp')
      }
      .alignItems(HorizontalAlign.Start)
      
      Blank()
      
      // 右侧按钮区域
      Row({ space: 8 }) {
        // 再次练习按钮
        Button('再次练习')

          .height('26vp')
          .fontSize(12)
          .fontColor('#397efd')
          .backgroundColor('#FFFFFF')
          .borderColor('#397efd')
          .borderWidth(1)
          .borderRadius(16)

          
        // 错题回顾按钮
        Button('错题回顾')
          .height('26vp')
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor('#397efd')
          .borderRadius(16)
          .linearGradient({
            angle: 135,
            colors: [
              [0x57a9ff, 0.0],  // 起始颜色及位置
              [0x487af1, 1.0]   // 结束颜色及位置
            ]
          })

      }
      .position({top:0,right:5})
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .margin({ bottom: 12 })
  }
}