import { Navbar } from '../navbar'
import router from '@ohos.router';
import { RequestAxios } from '../../http/axios';

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

interface PlanListResponse {
  records: Array<jhItem>;
  total: number;
}

interface jhItem {
  planId: number;
  planTitle: string;
  memberId: number | null;
  subjectId: number;
  subjectName: string;
  planType: number;
  taskType: number | null;
  studyTime: number;
  planStatus: number | null;
  startTime: string | null;
  endTime: string | null;
  completNum: number;
  completion: number;
}

interface jhParams {
  currentPage: number,
  pageSize: number
}

// 获取学科对应的颜色
function getSubjectColor(subjectName: string): string {
  const colorMap = new Map<string, string>([
    ['语文', '#FF7F2A'],
    ['数学', '#3A8BFF'],
    ['英语', '#FF4D4F'],
    ['物理', '#52C41A'],
    ['化学', '#722ED1'],
    ['生物', '#13C2C2'],
    ['历史', '#FA8C16'],
    ['地理', '#EB2F96'],
    ['政治', '#F5222D']
  ]);

  // 如果学科名称为空或未定义，返回默认颜色
  if (!subjectName) {
    return '#447DE6';
  }

  // 尝试获取颜色，如果不存在则返回默认颜色
  return colorMap.get(subjectName) || '#447DE6';
}

@Entry
@Component
struct SchedulePlan {
  @State jhList: Array<jhItem> = [];
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State isLoading: boolean = false;
  @State hasMore: boolean = true;

  onPageShow() {
    this.isLoading = false
    this.hasMore = true
    this.jhList = []
    this.currentPage = 1
    this.loadPlanList();
  }

  // 删除计划
  async deletePlan(planId: number) {
    try {
      const response = await RequestAxios.delete<ApiResponse<null>>(`/service/plan/${planId}`);
      if (response && response.code === 200) {
        // 删除成功后重置分页并重新加载列表
        this.currentPage = 1;
        this.jhList = [];
        this.hasMore = true;
        this.loadPlanList();
        // 显示成功提示
        AlertDialog.show({
          title: '提示',
          message: '删除成功',
          confirm: {
            value: '确定',
            action: () => {
            }
          }
        });
      } else {
        AlertDialog.show({
          title: '提示',
          message: '删除失败',
          confirm: {
            value: '确定',
            action: () => {
            }
          }
        });
      }
    } catch (error) {
      console.error('删除计划失败:', error);
    }
  }

  loadPlanList() {
    if (this.isLoading || !this.hasMore) {
      return;
    }

    this.isLoading = true;
    const params: jhParams = {
      currentPage: this.currentPage,
      pageSize: this.pageSize
    }
    RequestAxios.get<ApiResponse<PlanListResponse>>('/service/plan/list', params).then((res) => {
      console.log('日程计划数据==',JSON.stringify(res))
      if (res.code === 200 && res.data.records) {
        if (this.currentPage === 1) {
          this.jhList = res.data.records;
        } else {
          this.jhList = [...this.jhList, ...res.data.records];
        }
        this.hasMore = res.data.records.length === this.pageSize;
      }
    }).catch(() => {

    }).finally(() => {
      this.isLoading = false;
    });
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Navbar({
        title: '日程计划',
        bColor: 'rgba(255,255,255,0)',
        textColor: '#ffffff',
        showRightIcon: true,
        rightIcon: ''
      })

      // 背景颜色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#F5F5F5')

      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(300)
        .position({ x: 0, y: 0 })

      //计划列表模块
      Column() {
        List() {
          ForEach(this.jhList, (item: jhItem, idx) => {
            ListItem() {
              // 卡片
              Column() {
                // 顶部标签和标题
                Row() {
                  Text(item.subjectName)
                    .fontSize(12)
                    .fontColor('#fff')
                    .backgroundColor(getSubjectColor(item.subjectName))
                    .padding({
                      left: 15,
                      right: 15,
                      top: 4,
                      bottom: 4
                    })
                    .borderRadius({
                      topLeft: 12,
                      bottomLeft: 0,
                      topRight: 0,
                      bottomRight: 12
                    })
                    .position({ x: 0, y: 0 })// 绝对定位左上角
                    .zIndex(2)
                }
                .margin({
                  top: 8,
                  bottom: 6,
                  left: 12,
                  right: 12
                })

                ProgressCircle({ progressValue: item.completion })
                  .position({ x: 275, y: 30 })

                //标题
                Row() {
                  Text(item.planTitle)
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#333')
                    .margin({ top: 15, left: 12, bottom: 6 })
                }
                .width('100%')

                // 新增：标题下两行内容
                Column() {
                  Row() {
                    // "每日" 文字
                    Text(item.taskType == 1 ? '每日' : '每周')
                      .fontSize(12)
                      .fontColor('#999')
                      .margin({ left: 8 })
                      .backgroundColor('#F5F5F5')
                      .borderRadius(4)
                      .padding({
                        left: 8,
                        right: 8,
                        top: 4,
                        bottom: 4
                      })
                    // 铃铛icon
                    Image('/img/notice.png')
                      .width(16)
                      .height(16)
                      .margin({ right: 15, left: 6 })
                    // "累计完成8次" 文字
                    Row() {
                      Text(`累计完成${item.completNum}次`)
                        .fontSize(13)
                        .fontColor('#666')
                    }
                    .padding({ left: 10 })
                    .border({
                      width: { left: 1 },
                      color: { left: '#999999' }
                    })
                  }
                  .margin({ left: 10, bottom: 12 })
                  .width('100%')

                  Row() {
                    // 计划类型文字
                    Text(item.planType == 1 ? '真题学习' : item.planType == 2 ? '真题练习' : item.planType == 3 ? '考试模拟' : '随机测试')
                      .fontSize(12)
                      .fontColor('#8B5CF6')
                      .margin({ left: 8 })
                      .backgroundColor('#F5F0FF')
                      .borderRadius(4)
                      .padding({
                        left: 8,
                        right: 8,
                        top: 4,
                        bottom: 4
                      })
                    // 闹钟icon
                    Image('/img/time.png')
                      .width(14)
                      .height(14)
                      .margin({ right: 8, left: 15 })
                    // "120分钟" 文字
                    Text(`${item.studyTime}分钟`)
                      .fontSize(13)
                      .fontColor('#666')
                  }
                  .margin({ left: 10, bottom: 12 })
                  .width('100%')
                }

                Row() {
                  // 底部操作栏
                  Row() {
                    // 删除
                    Image('/img/del.png')
                      .width(18)
                      .height(18)
                      .onClick(() => {
                        AlertDialog.show({
                          title: '提示',
                          message: '确定要删除这条计划吗？',
                          primaryButton: {
                            value: '取消',
                            action: () => {
                              console.info('取消删除');
                            }
                          },
                          secondaryButton: {
                            value: '确定',
                            action: () => {
                              this.deletePlan(item.planId);
                            }
                          }
                        });
                      })
                    // 编辑
                    Image('/img/bj.png')
                      .width(18)
                      .height(18)
                      .margin({ left: 16 })
                      .onClick(() => {
                        router.pushUrl({
                          url: 'pages/note/AddPlan',
                          params: {
                            planId: item.planId || ''
                          }
                        })
                      })
                  }
                  .margin({
                    left: 12,
                    right: 12,
                    bottom: 10,
                    top: 2
                  })


                }
                .width('94%')
                .alignItems(VerticalAlign.Center)
                .justifyContent(FlexAlign.SpaceBetween)
                .padding({ top: 10 })
                .border({
                  width: { top: 1 },
                  color: { top: '#efefef' }
                })
              }
              .linearGradient({
                angle: 180,
                colors: [
                  ['#d2e8ff', 0.0],
                  ['#ffffff', 0.15],
                  ['#ffffff', 1.0]
                ]
              })
              .borderRadius(12)
              .margin({ bottom: 16, left: '3%' })
              .shadow({
                radius: 8,
                color: '#E5E5E5',
                offsetX: 0,
                offsetY: 2
              })
              .width('94%')
              .alignSelf(ItemAlign.Center)
            }
          })
        }
        .width('100%')
        .onReachEnd(() => {
          if (!this.isLoading && this.hasMore) {
            this.currentPage += 1;
            this.loadPlanList();
          }
        })
        .margin({ top: 56 })

        if (this.isLoading) {
          Row() {
            LoadingProgress()
              .width(24)
              .height(24)
            Text('加载中...')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ left: 8 })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .padding({ top: 16, bottom: 16 })
        }
      }

      Image('/img/add.png')
        .width(65)
        .height(65)
        .position({ x: '82%', y: '82%' })
        .zIndex(999)
        .onClick(() => {
          router.pushUrl({
            url: 'pages/note/AddPlan'
          })
        })
    }
  }
}


@Component
struct ProgressCircle {
  @Prop progressValue: number = 0;

  build() {
    Column() {
      Progress({
        value: this.progressValue,
        total: 100,
        type: ProgressType.Ring
      })
        .width(70)// Adjust size as needed to match image
        .height(70)// Adjust size as needed to match image
        .style({ strokeWidth: 6 }) // Adjust thickness as needed

      Text(`${this.progressValue}%`)
        .fontSize(16)// Adjust font size
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.Black)// .position({ x: 27, y: 26 })
        .alignSelf(ItemAlign.Center)
        .offset({ y: -44 }) // Adjust vertical position to center it
    }
    .width(70) // Give the progress circle container a fixed width
    .height(70)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .margin({ top: '0.00vp', right: '30.00vp', bottom: '0.00vp', left: '0.00vp' })
  }
}