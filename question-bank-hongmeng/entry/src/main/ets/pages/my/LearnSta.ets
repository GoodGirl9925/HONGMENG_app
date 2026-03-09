// 定义知识点接口
import router from '@ohos.router';
import { Echarts, EChartOptions } from '@liuming/echarts'
import { Navbar } from '../navbar';
import { RequestAxios } from '../../http/axios';
import { JSON } from '@kit.ArkTS';

interface TagItem {
  text: string,
  color: string
}

interface KnowledgeItem {
  planTitle: string,
  subjectId: number,
  subjectName: string,
  planType: number,
  taskType: number,
  studyTime: number,
  startTime: string,
  endTime: string,
  completNum: number
}

// 定义学习时长接口
interface StudyTimeResponse {
  todyTime: number;
  sumTime: number;
}

// 定义图表数据接口
interface ChartDataItem {
  memberId: number;
  todyTime: number;
  studyDate: string;
}

interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

// 定义学科分类接口
interface SubjectItem {
  id: number,
  name: string
}

// 定义API科目接口
interface ApiSubject {
  subjectId: number;
  subjectName: string;
  subjectStatus: string;
  createBy: string;
  createTime: string;
  updateBy: string;
  updateTime: string | null;
  remark: string | null;
}

interface ChartDataParams {
  subjectId: number,
  studyType: number
}

// 定义分页响应接口
interface PageResponse<T> {
  records: T[];
  total: number;
  size: number;
  current: number;
}

// 定义学习记录列表参数接口
interface StudyRecordParams {
  currentPage: number;
  pageSize: number;
}

@Entry
@Component
struct learnSta {
  // 状态栏高度
  @State statusBarHeight: number = 24;
  // 当前选中的学科索引
  @State currentSubjectIndex: number = 0;
  // 搜索按钮点击状态
  @State isSearchBtnPressed: boolean = false;
  // 时间周期选择（1为每天，2为每周）
  @State timeViewType: number = 1;
  // 今日学习时长
  @State todayStudyTime: number = 0;
  // 累计学习时长
  @State totalStudyTime: number = 0;
  // 学科分类数据
  @State subjects: Array<SubjectItem> = []
  // 知识点数据
  @State knowledgeList: Array<KnowledgeItem> = []
  // 分页相关状态
  @State currentPage: number = 1
  @State pageSize: number = 100
  @State total: number = 0
  @State isLoading: boolean = false
  @State hasMore: boolean = true
  @State practiceDays: Array<string> = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
  @State practiceValues: Array<number> = [];

  aboutToAppear() {
    this.getStudyTime();
    this.getSubjectList();
    this.getStudyRecords();
  }

  // 获取学习时长数据
  async getStudyTime() {
    try {
      const response = await RequestAxios.get<ApiResponse<StudyTimeResponse>>('/service/member/getMemberStudyTime');
      this.todayStudyTime = response.data.todyTime;
      this.totalStudyTime = response.data.sumTime;
    } catch (error) {
      console.error('获取学习时长失败:', error);
    }
  }

  // 获取科目列表
  async getSubjectList() {
    try {
      const response = await RequestAxios.get<ApiResponse<ApiSubject[]>>('/subject/list');
      if (response && response.code === 200) {
        // 将API数据转换为组件需要的格式
        this.subjects = [
          ...response.data.map(subject => ({
            id: subject.subjectId,
            name: subject.subjectName
          } as SubjectItem))
        ];
        this.getChartData();
      }
    } catch (error) {
      console.error('获取科目列表失败:', error);
    }
  }

  // 获取图表数据
  async getChartData() {
    try {
      const params: ChartDataParams = {
        subjectId: this.subjects[this.currentSubjectIndex].id,
        studyType: this.timeViewType
      };
      console.log('获取图表数据====',JSON.stringify(params))
      const response = await RequestAxios.get<ApiResponse<ChartDataItem[]>>('/service/member/statisStudyTime', params);
      console.info('获取图表数据：', JSON.stringify(response));
      if (response && response.code === 200) {
        // 更新图表数据
        this.practiceValues = response.data.map(item => item.todyTime)
      }
    } catch (error) {
      console.error('获取图表数据失败:', error);
    }
  }

  // 选择学科分类
  selectSubject(index: number): void {
    this.currentSubjectIndex = index;
    this.getChartData(); // 切换学科时重新获取图表数据
  }

  // 切换时间周期视图
  toggleTimeView(type: number): void {
    this.timeViewType = type;
    this.getChartData(); // 切换时间周期时重新获取图表数据
  }

  // 获取学习记录列表
  async getStudyRecords(isLoadMore: boolean = false) {
    if (this.isLoading || (!isLoadMore && !this.hasMore)) {
      return;
    }

    this.isLoading = true;
    try {
      const params: StudyRecordParams = {
        currentPage: this.currentPage,
        pageSize: this.pageSize
      };

      const response =
        await RequestAxios.get<ApiResponse<PageResponse<KnowledgeItem>>>('/service/plan/daylist', params);

      if (response && response.code === 200) {
        const records = response.data.records;
        const total = response.data.total;
        this.total = total;

        if (isLoadMore) {
          this.knowledgeList = this.knowledgeList.concat(records);
        } else {
          this.knowledgeList = records;
        }

        this.hasMore = this.knowledgeList.length < total;
        if (this.hasMore) {
          this.currentPage++;
        }
      }
    } catch (error) {
      console.error('获取学习记录失败:', error);
    } finally {
      this.isLoading = false;
    }
  }

  // 加载更多数据
  loadMore() {
    if (this.hasMore && !this.isLoading) {
      this.getStudyRecords(true);
    }
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Navbar({ title: '学习统计', bColor: 'rgba(255,255,255,0)', textColor: '#ffffff' })
      // 背景颜色
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [
            ['#337AFC', 0.0],
            ['#92B8F9', 0.2],
            ['#F5F5F5', 0.4],
            ['#FFFFFF', 1.0]
          ]
        })

      // 背景图（仅在顶部显示）
      // Image('/img/l1.png')
      //   .width('100%')
      //   .height(300)// 只在顶部显示一部分
      //   .position({ x: 0, y: 0 })

      // 内容区域
      Scroll() {
        Column() {
          // 顶部区域
          Column() {
            // 标题区域
            Blank()
              .height(56)

            // 学习时长记录卡片
            Stack() {
              // 背景图
              Image('/img/tj1.png')
                .width('100%')
                .height(140)
                .position({ x: 0, y: 0 })
                .zIndex(1)

              // 右上角时间图片
              Image('/img/tj2.png')
                .width(100)
                .height(70)
                .position({ x: '63%', y: -18 })
                .zIndex(2)

              // 内容
              Column() {
                Row() {
                  // 今日学习时长
                  Column() {
                    Text('今日学习时长')
                      .fontSize(14)
                      .fontColor('#333')
                      .fontWeight(FontWeight.Bold)
                      .margin({ bottom: 4 })
                    Row() {
                      Text(this.todayStudyTime.toString())
                        .fontSize(22)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#337AFC')
                      Text('分钟')
                        .fontSize(12)
                        .fontColor('#999')
                        .margin({ left: 4 })
                    }
                  }
                  .alignItems(HorizontalAlign.Center)
                  .layoutWeight(1)

                  // 累计学习时长
                  Column() {
                    Text('累计学习时长')
                      .fontSize(14)
                      .fontColor('#333')
                      .fontWeight(FontWeight.Bold)
                      .margin({ bottom: 4 })
                    Row() {
                      Text(this.totalStudyTime.toString())
                        .fontSize(22)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#FF6B00')
                      Text('分钟')
                        .fontSize(12)
                        .fontColor('#999')
                        .margin({ left: 4 })
                    }
                  }
                  .alignItems(HorizontalAlign.Center)
                  .layoutWeight(1)
                }
                .margin({
                  left: 10,
                  right: 10,
                  bottom: 8,
                  top: 33
                })
                .backgroundColor('rgba(255,255,255,0.8)')
                .padding({ top: 23, bottom: 20 })
                .borderRadius(12)
                .zIndex(3)
              }
              .width('100%')
              .padding({ top: 8, bottom: 8 })
              .zIndex(2)
            }
            .width('94%')
            .margin({ top: 0, bottom: 12 })

            // 内容卡片
            Column() {
              // 学科分类选项卡
              Column() {
                Scroll() {
                  Row() {
                    ForEach(this.subjects, (subject: SubjectItem, index: number) => {
                      Column() {
                        Text(subject.name)
                          .fontSize(this.currentSubjectIndex === index ? 16 : 15)
                          .fontWeight(this.currentSubjectIndex === index ? FontWeight.Bold : FontWeight.Normal)
                          .fontColor(this.currentSubjectIndex === index ? '#333333' : '#666666')
                          .margin({ bottom: 5 })

                        // 添加选中指示线 - 使用图片
                        if (this.currentSubjectIndex === index) {
                          Image('/img/line.png')
                            .width(20)
                            .height(3)
                        } else {
                          Blank()
                            .width(20)
                            .height(3)
                        }
                      }
                      .padding({ left: 15, right: 15 })
                      .alignItems(HorizontalAlign.Center)
                      .onClick(() => this.selectSubject(index))
                    })
                  }
                  .height(50)
                }
                .scrollable(ScrollDirection.Horizontal)
                .scrollBar(BarState.Off)
                .edgeEffect(EdgeEffect.Spring)
              }
              .width('100%')

              // 练习时长模块
              Column() {
                // 切换按钮
                Row() {
                  // 每天
                  Text('每天')
                    .fontSize(12)
                    .fontColor(this.timeViewType === 1 ? '#fff' : '#337AFC')
                    .backgroundColor(this.timeViewType === 1 ? '#337AFC' : '#EAF3FF')
                    .borderRadius(10)
                    .padding({
                      left: 10,
                      right: 10,
                      top: 2,
                      bottom: 2
                    })

                    .margin({ right: 6 })
                    .onClick(() => {
                      this.toggleTimeView(1)
                    })
                  // 每周
                  Text('每周')
                    .fontSize(12)
                    .fontColor(this.timeViewType === 2 ? '#fff' : '#337AFC')
                    .backgroundColor(this.timeViewType === 2 ? '#337AFC' : '#EAF3FF')
                    .borderRadius(10)
                    .padding({
                      left: 10,
                      right: 10,
                      top: 2,
                      bottom: 2
                    })
                    .onClick(() => {
                      this.toggleTimeView(2)
                    })
                }
                .position({ right: 10, top: 10 })
                .zIndex(99)

                // 标题和切换按钮
                Row() {
                  Text('练习时长(分钟)')
                    .fontSize(14)
                    .fontColor('#333')
                    .fontWeight(FontWeight.Bold)
                }
                .width('100%')
                .margin({
                  bottom: 10,
                  top: 10,
                  left: 40,
                  right: 10
                })

                // 柱状图
                Row() {
                  if (this.practiceValues.length) {
                    barCharts({ practiceValues: this.practiceValues })
                  }
                }
                .height(180)
                .margin({ left: 10, right: 10, bottom: 10 })
              }
              .backgroundColor('#fff')
              .borderRadius(12)
              .margin({ top: 10, bottom: 10 })
              .width('94%')
              .padding({
                top: 6,
                bottom: 6
              })
              .linearGradient({
                angle: 180, // 从上到下的渐变，角度为180度
                colors: [
                  ['#d2e8ff', 0.0], // 顶部开始为淡蓝色
                  ['#ffffff', 0.15], // 在15%位置过渡到白色
                  ['#ffffff', 1.0]// 剩余部分保持白色
                ]
              })

              // 学习时长记录卡片
              Grid() {
                ForEach(this.knowledgeList, (item: KnowledgeItem) => {
                  GridItem() {
                    Stack() {
                      // 学科标签，绝对定位左上角
                      Text(item.subjectName)
                        .fontSize(12)
                        .fontColor('#fff')
                        .backgroundColor(this.getSubjectColor(item.subjectId))
                        .padding({
                          left: 12,
                          right: 12,
                          top: 4,
                          bottom: 4
                        })
                        .borderRadius({
                          topLeft: 12,
                          bottomLeft: 0,
                          topRight: 0,
                          bottomRight: 12
                        })
                        .position({ x: 0, y: 0 })
                        .zIndex(2)

                      // 其余内容
                      Column() {
                        Row() {
                          // 标题
                          Text(item.planTitle)
                            .fontSize(15)
                            .fontWeight(FontWeight.Bold)
                            .fontColor('#333')
                            .margin({ top: 23, bottom: 10 })
                            .textAlign(TextAlign.Start)
                        }
                        .width('100%')

                        Row() {
                          Text(this.getPlanTypeText(item.planType))
                            .fontSize(12)
                            .fontColor('#fff')
                            .backgroundColor(this.getPlanTypeColor(item.planType))
                            .borderRadius(4)
                            .padding({
                              left: 8,
                              right: 8,
                              top: 4,
                              bottom: 4
                            })
                            .margin({ right: 6 })
                        }
                        .width('100%')
                      }
                      .padding(12)
                      .backgroundColor('#fff')
                      .borderRadius(12)
                      .margin({ bottom: 12 })

                      Column() {
                        Row() {
                          Image('/img/time.png')
                            .width(16)
                            .height(16)
                            .margin({ right: 6 })
                          Text(item.studyTime + '分钟')
                            .fontSize(14)
                            .fontColor('#666')
                        }

                        Row() {
                          Text(item.startTime)
                            .fontSize(12)
                            .fontColor('#999')
                            .margin({ top: 8 })
                        }
                      }
                      .position({ x: '76%', y: 30 })
                      .zIndex(2)
                    }
                    .width('100%')
                  }
                })
              }
              .width('94%')
              .layoutWeight(1)
              .margin({ top: 10 })
              .onReachEnd(() => {
                this.loadMore()
              })
            }
            .width('100%')
            .layoutWeight(1)
            .borderRadius({ topLeft: 20, topRight: 20 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
  }

  // 获取学科颜色
  getSubjectColor(subjectId: number): string {
    const colors = ['#6DD400', '#FF8A65', '#337AFC', '#FF6B00', '#92B8F9'];
    return colors[subjectId % colors.length];
  }

  // 获取计划类型文本
  getPlanTypeText(planType: number): string {
    switch (planType) {
      case 1:
        return '真题学习';
      case 2:
        return '真题练习';
      case 3:
        return '考试模拟';
      case 4:
        return '随机测试';
      case 5:
        return '背单词';
      case 6:
        return '背古诗文';
      case 7:
        return '错题复习';
      default:
        return '未知类型';
    }
  }

  // 获取计划类型颜色
  getPlanTypeColor(planType: number): string {
    return '#E3D7FF';
  }
}


@Component
struct barCharts {
  @Prop practiceValues: Array<number>;
  @State option: EChartOptions = {
    xAxis: {
      type: 'category',
      data: ['周一', '周二', '周三', '周四', '周五', '周六', '周日']
    },
    yAxis: {
      type: 'value'
    },
    series: [
      {
        data: [],
        type: 'bar',
        itemStyle: {
          color: {
            type: 'linear',
            x: 0,
            y: 0,
            x2: 0,
            y2: 1,
            colorStops: [{
              offset: 0,
              color: '#B2CDFF'
            }, {
              offset: 1,
              color: '#3078FB'
            }]
          }
        }
      }
    ]
  };

  aboutToAppear() {
    if (this.option.series?.[0]) {
      this.option.series[0].data = this.practiceValues;
    }
  }

  build() {
    Column() {
      Echarts({ options: this.option })
    }
    .width('100%')
    .height(260)
  }
}