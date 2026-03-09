import router from '@ohos.router';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import { ExamType, RegionRange, TimeRange, ExamTypeService } from '../model/ExamType';
import promptAction from '@ohos.promptAction';

import { QuestionData, QuestionOption } from '../common/QuestionInterfaces';
import { RequestAxios } from '../http/axios';

// 定义科目接口
interface Subject {
  createBy: string;
  createTime: string;
  updateBy: string | null;
  updateTime: string | null;
  remark: string | null;
  subjectId: number;
  subjectName: string;
  subjectStatus: string;
}

// 定义科目列表响应接口
interface SubjectListResponse {
  code: number;
  msg: string;
  data: Subject[];
}

// 定义题型接口
interface QuestionType {
  name: string;
  selected: boolean;
}

// 定义做题次数
interface DoQuestionTimesType {
  id: string;
  name: string;
  selected: boolean;
}

// 定义收藏类型
interface QuestionCollectType {
  id: string;
  name: string;
  selected: boolean;
}


// 定义时间范围
interface TimeRangeType {
  id: string;
  name: string;
  selected: boolean;
}

// 定义分页响应数据接口
interface PageResponse<T> {
  records: T[];
  total: number;
  size: number;
  current: number;
  pages: number;
}

// 定义API响应接口
interface ApiResponse<T> {
  code: number;
  msg: string;
  data: T;
}

// 定义统计数据接口
interface StatisticsData {
  questionNum: number; // 待复习
  complateNum: number; // 已掌握
  wrongNum: number; // 总错题数
}

// 定义错题列表请求参数接口
interface ErrorQuestionListParams {
  currentPage: number;
  pageSize: number;
  subjectId?: number; // 添加科目ID参数
}

// 定义错题列表项接口（更新为新的数据格式）
interface ErrorQuestionItem {
  wrongId: number; // 错题记录ID
  questionId: number; // 题目ID
  questionType: string; // 题目类型
  content: string; // 题目内容
  options: string; // 选项（JSON字符串格式）
  answer: string; // 正确答案
  memberId: number; // 会员ID
  userAnswer: string; // 用户答案
  analysis: string; // 解析
  difficulty: number; // 难度
  createdAt: string | null; // 创建时间
  reviewNum: number; // 复习次数
  wrongStatus: number; // 错题状态（1-待复习，0-已掌握）
  isFav: number; // 是否收藏（1-已收藏，0-未收藏）
  subjectId: number | null; // 科目ID
  wrongNum: number; // 错误次数
}

/**
 * 定义按钮类型
 */
class DialogButton {
  text: string;
  color: string;

  constructor(text: string, color: string) {
    this.text = text;
    this.color = color;
  }
}

@Entry
@Component
struct RandomTest {
  @State totalQuestions: number = 0; // 总错题数
  @State completedQuestions: number = 0; // 已掌握
  @State errorQuestions: number = 0; // 待复习
  @State notes: number = 34;
  @State studyTime: number = 20; // 单位：分钟
  @State selectedSubject: string = '全部';
  // @State selectedSubject: string = '做错1次';
  // @State selectedRange: string = '已收藏';
  // @State selectedRange1: string = '今日';
  // @State selectedRegion: string = '全国卷';


  // @State selectedRegionIndex: number = 0;
  @State selectedTimeRangeIndex: number = 0;
  @State selectedTimesIndex: number = 0;
  @State selectedCollectIndex: number = 0;
  // 下拉选项数据源
  private regionRangeLabels: string[] = ExamTypeService.getRegionRanges().map(item => item.name);
  private timeRangeLabels: string[] = ExamTypeService.getTimeRanges().map(item => item.name);
  // 做题次数数据源
  private doTimesLabels: string[] = ['做错1次', '做错2次', '做错3次', '做错4次以上'];
  // 收藏状态数据源
  private collectLabels: string[] = ['已收藏', '未收藏'];
  // 时间范围数据源
  private dateRangeLabels: string[] = ['今日', '昨日', '本周', '本月', '选择日期'];
  
  // 科目列表
  @State subjects: Subject[] = [];
  @State subjectNames: string[] = ['全部']; // 默认包含"全部"选项
  
  // 题型列表
  @State questionTypes: QuestionType[] = [
    { name: '单选', selected: true },
    { name: '多选', selected: false },
    { name: '填空', selected: false },
    { name: '解答', selected: false }
  ];
  // 错题列表
  @State errorQuestionList: ErrorQuestionItem[] = [];
  // Add pagination and loading states
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State isLoading: boolean = false;
  @State hasMore: boolean = true;
  
  // 添加延迟加载相关状态
  @State isDelayLoading: boolean = false; // 延迟加载状态
  @State delayTimer: number = -1; // 延迟定时器ID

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
          statusBarColor: '#00000000', // 完全透明
          navigationBarColor: '#FFFFFF',
          statusBarContentColor: '#FFFFFF', // 状态栏内容为白色
          navigationBarContentColor: '#000000'
        });
      }).catch(() => {
        console.error('设置状态栏失败: ');
      });
    } catch (error) {
      console.error('设置状态栏失败: ' + error);
    }

    // Load initial data
    this.loadQuestionList();
    this.loadSubjects();
    this.loadStatistics();
  }

  // 组件销毁时清理延迟定时器
  aboutToDisappear() {
    if (this.delayTimer !== -1) {
      clearTimeout(this.delayTimer);
      this.delayTimer = -1;
    }
    this.isDelayLoading = false;
    console.info('错题收藏页面销毁，已清理延迟定时器');
  }

  // 加载学科列表
  async loadSubjects() {
    try {
      const response = await RequestAxios.get<SubjectListResponse>('/subject/list');
      
      if (response && response.code === 200) {
        this.subjects = response.data;
        
        // 在科目名称列表前面添加"全部"选项
        this.subjectNames = ['全部', ...response.data.map(subject => subject.subjectName)];
        
        // 默认选中"全部"
        this.selectedSubject = '全部';
        console.info(`初始化选中科目: ${this.selectedSubject}`);
      } else {
        // 接口失败时也要确保有"全部"选项
        this.subjectNames = ['全部'];
        this.selectedSubject = '全部';
        promptAction.showToast({
          message: response?.msg || '获取科目列表失败',
          duration: 2000
        });
      }
    } catch (error) {
      // 异常时也要确保有"全部"选项
      this.subjectNames = ['全部'];
      this.selectedSubject = '全部';
      console.error('加载学科列表失败:', error);
      promptAction.showToast({
        message: '获取科目列表失败，请重试',
        duration: 2000
      });
    }
  }

  // 延迟加载错题列表（下滑到底部时调用）
  delayLoadQuestionList() {
    // 如果已经在加载或没有更多数据，直接返回
    if (this.isLoading || !this.hasMore || this.isDelayLoading) {
      return;
    }
    
    console.info('开始延迟加载，将在2秒后调用获取更多错题接口');
    this.isDelayLoading = true;
    
    // 清除之前的定时器（防止重复调用）
    if (this.delayTimer !== -1) {
      clearTimeout(this.delayTimer);
    }
    
    // 设置2秒延迟
    this.delayTimer = setTimeout(() => {
      console.info('延迟时间到，开始调用获取更多错题接口');
      this.isDelayLoading = false;
      this.loadQuestionList();
    }, 2000); // 延迟2秒
  }

  // 修改现有的loadQuestionList方法，添加延迟状态重置
  async loadQuestionList() {
    if (this.isLoading || !this.hasMore) {
      return;
    }

    this.isLoading = true;
    // 清除延迟定时器
    if (this.delayTimer !== -1) {
      clearTimeout(this.delayTimer);
      this.delayTimer = -1;
    }
    this.isDelayLoading = false;
    
    try {
      // 获取选中科目的ID，如果选择的是"全部"则不传递subjectId
      let subjectId: number | undefined = undefined;
      if (this.selectedSubject !== '全部') {
        const selectedSubjectObj = this.subjects.find(subject => subject.subjectName === this.selectedSubject);
        subjectId = selectedSubjectObj ? selectedSubjectObj.subjectId : undefined;
      }
      
      const params: ErrorQuestionListParams = {
        currentPage: this.currentPage,
        pageSize: this.pageSize
      };
      
      // 只有当subjectId存在时才添加到参数中
      if (subjectId !== undefined) {
        params.subjectId = subjectId;
      }else{
        params.subjectId = 0;
      }
      console.log('加载错题列表参数', JSON.stringify(params))

      console.info(`加载错题列表 - 选中科目: ${this.selectedSubject}, 科目ID: ${subjectId || '全部'}, 页码: ${this.currentPage}`);

      const response =
        await RequestAxios.post<ApiResponse<PageResponse<ErrorQuestionItem>>>('/service/questions/list', params);
      console.log('获取结果',JSON.stringify(response))
      if (response && response.code === 200) {
        const newQuestions = response.data.records;

        if (this.currentPage === 1) {
          this.errorQuestionList = newQuestions;
        } else {
          this.errorQuestionList = [...this.errorQuestionList, ...newQuestions];
        }

        // 更新分页状态
        this.hasMore = newQuestions.length === this.pageSize;
        if (this.hasMore) {
          this.currentPage++;
        }

        
      } else {
        promptAction.showToast({ message: response.msg || '加载失败' });
      }
    } catch (error) {
      console.error('加载错题列表失败:', error);
      promptAction.showToast({ message: '加载失败，请重试' });
    } finally {
      this.isLoading = false;
    }
  }

  // Add loadStatistics method
  async loadStatistics() {
    try {
      const response = await RequestAxios.get<ApiResponse<StatisticsData>>('/service/questions/getStaticsWrong');

      if (response && response.code === 200) {
        const stats = response.data;
        this.totalQuestions = stats.wrongNum; // 总错题数
        this.completedQuestions = stats.complateNum; // 已掌握
        this.errorQuestions = stats.questionNum; // 待复习
      } else {
        promptAction.showToast({ message: response.msg || '加载统计数据失败' });
      }
    } catch (error) {
      console.error('加载统计数据失败:', error);
      promptAction.showToast({ message: '加载统计数据失败，请重试' });
    }
  }

  // 删除错题
  async deleteErrorQuestion(wrongId: number) {
    try {
      const response = await RequestAxios.delete<ApiResponse<string>>(`/service/questions/${wrongId}`);
      
      if (response && response.code === 200) {
        promptAction.showToast({
          message: '删除成功',
          duration: 2000
        });
        
        // 从列表中移除已删除的错题
        this.errorQuestionList = this.errorQuestionList.filter(item => item.wrongId !== wrongId);
        
        // 重新加载统计数据
        this.loadStatistics();
        
        console.info(`成功删除错题，wrongId: ${wrongId}`);
      } else {
        promptAction.showToast({
          message: response?.msg || '删除失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('删除错题失败:', error);
      promptAction.showToast({
        message: '删除失败，请重试',
        duration: 2000
      });
    }
  }

  // 显示删除确认对话框
  showDeleteConfirmDialog(wrongId: number, questionContent: string) {
    AlertDialog.show({
      title: '删除确认',
      message: `确定要删除这道错题吗？\n\n"${questionContent.length > 20 ? questionContent.substring(0, 20) + '...' : questionContent}"`,
      primaryButton: {
        value: '取消',
        action: () => {
          console.info('用户取消删除');
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#FF4444',
        action: () => {
          this.deleteErrorQuestion(wrongId);
        }
      }
    });
  }

  // 刷新错题列表
  refreshQuestionList() {
    // 清除延迟定时器
    if (this.delayTimer !== -1) {
      clearTimeout(this.delayTimer);
      this.delayTimer = -1;
    }
    this.isDelayLoading = false;
    
    this.currentPage = 1;
    this.hasMore = true;
    this.errorQuestionList = [];
    this.loadQuestionList();
  }

  // 切换科目时的处理方法
  onSubjectChange(selectedSubject: string) {
    this.selectedSubject = selectedSubject;
    console.info(`切换科目: ${selectedSubject}`);
    this.refreshQuestionList();
  }

  // 返回上一页
  goBack(): void {
    // 使用路由返回上一页
    router.back();
  }

  build() {
    // 背景和顶部栏部分
    Stack() {
      // 背景图（整页覆盖包括状态栏）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height('100%')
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
            Text('错题集')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .alignSelf(ItemAlign.Center) // 白色标题

            // 右侧空白占位，保持导航栏布局平衡
            Blank()
              .width(13)
              .height(13)
          }
          .width('100%')
          .height(50)
          .justifyContent(FlexAlign.SpaceBetween)
          .padding({ left: 16, right: 16 })

          // 学习记录卡片
          Column() {
            // 卡片标题区域
            Row() {
              Divider()
                .vertical(true)
                .height(16)
                .width(3)
                .color('#367cfc')
                .margin({ right: 8 })
              
              Text('错题统计')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
            }
            .width('100%')
            .margin({ bottom: 16 })
            .justifyContent(FlexAlign.Start)

            // 数据统计区域
            Row() {
              // 错题总数
              Column() {
                Text(`${this.totalQuestions}`)
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                Text('错题总数')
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

              // 已掌握
              Column() {
                Text(`${this.completedQuestions}`)
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#4CAF50')
                Text('已掌握')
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

              // 待复习
              Column() {
                Text(`${this.errorQuestions}`)
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FF9800')
                Text('待复习')
                  .fontSize(12)
                  .fontColor('#666666')
                  .margin({ top: 4 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Center)
            }
            .width('100%')
            .height(80)
            .backgroundColor('#F8FBFF')
            .borderRadius(8)
            .justifyContent(FlexAlign.SpaceEvenly)
            .alignItems(VerticalAlign.Center)
          }
          .width('95%')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .padding(16)
          .linearGradient({
            angle: 180,
            colors: [
              ['#d3e9ff', 0.0],
              ['#ffffff', 0.15],
              ['#ffffff', 1.0]
            ]
          })
          .shadow({
            radius: 8,
            color: 'rgba(0, 0, 0, 0.1)',
            offsetX: 0,
            offsetY: 2
          })
          .margin({ bottom: 16 })

          // 学科选择栏
          Column() {
            // 卡片标题区域
            Row() {
              Divider()
                .vertical(true)
                .height(16)
                .width(3)
                .color('#367cfc')
                .margin({ right: 8 })
              
              Text('科目筛选')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
            }
            .width('100%')
            .margin({ bottom: 12 })
            .justifyContent(FlexAlign.Start)

            // 科目选择器
            List() {
              ForEach(this.subjectNames, (subjectName: string) => {
                ListItem() {
                  Text(subjectName)
                    .fontSize(14)
                    .fontColor(this.selectedSubject === subjectName ? '#FFFFFF' : '#666666')
                    .fontWeight(this.selectedSubject === subjectName ? FontWeight.Medium : FontWeight.Normal)
                    .backgroundColor(this.selectedSubject === subjectName ? '#367cfc' : '#F5F5F5')
                    .borderRadius(18)
                    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                    .onClick(() => {
                      this.onSubjectChange(subjectName);
                    })
                }
                .margin({ right: 8 })
              })
            }
            .listDirection(Axis.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
          }
          .width('95%')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .padding(16)
          .shadow({
            radius: 6,
            color: 'rgba(0, 0, 0, 0.08)',
            offsetX: 0,
            offsetY: 2
          })
          .margin({ bottom: 16 })

          // 筛选条件栏 - 使用菜单组件
          /* Row() {
            // 做题次数选择
            Row() {
              Text(this.doTimesLabels[this.selectedTimesIndex])
                .fontSize(14)
                .fontColor('#666666')
                .margin({ right: 4 })

              Image($r('app.media.ic_dropdown'))
                .width(16)
                .height(16)
            }
            .height(24)
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              // 显示做题次数选择菜单
              this.showTimesMenu();
            })

            // 收藏状态选择
            Row() {
              Text(this.collectLabels[this.selectedCollectIndex])
                .fontSize(14)
                .fontColor('#666666')
                .margin({ right: 4 })

              Image($r('app.media.ic_dropdown'))
                .width(16)
                .height(16)
            }
            .height(24)
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              // 显示收藏状态选择菜单
              this.showCollectMenu();
            })

            // 时间选择
            Row() {
              Text(this.dateRangeLabels[this.selectedTimeRangeIndex])
                .fontSize(14)
                .fontColor('#666666')
                .margin({ right: 4 })

              Image($r('app.media.ic_dropdown'))
                .width(16)
                .height(16)
                .margin({ right: 20 })
            }
            .height(24)
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              // 显示时间范围选择菜单
              this.showDateRangeMenu();
            })
          }
          .width('100%')
          .padding({ left: 16, right: 16 }) */


          // 错题列表卡片
          List() {
            ForEach(this.errorQuestionList, (question: ErrorQuestionItem) => {
              ListItem() {
                Column() {
                  // 顶部标签区域
                  Row() {
                    // 左上角的题型标签
                    Text(question.questionType || '未知类型')
                      .fontSize(12)
                      .fontColor('#FFFFFF')
                      .backgroundColor(this.getQuestionTypeBgColor(question.questionType))
                      .padding({
                        left: 12,
                        right: 12,
                        top: 4,
                        bottom: 4
                      })
                      .borderRadius(12)
                    
                    Blank()
                    
                    // 收藏图标（如果已收藏则显示）
                    if (question.isFav === 1) {
                      Text('★')
                        .fontSize(18)
                        .fontColor('#FFC107')
                    }
                  }
                  .width('100%')
                  .margin({ bottom: 12 })

                  // 题目内容
                  Text(question.content || '暂无内容')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .width('100%')
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .maxLines(3)
                    .lineHeight(22)
                    .margin({ bottom: 16 })

                  // 统计信息行
                  Row() {
                    Row() {
                      if (question.wrongStatus === 0) {
                        // 已掌握状态
                        Text('已掌握')
                          .fontSize(12)
                          .fontColor('#4CAF50')
                          .backgroundColor('#E8F5E8')
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .borderRadius(10)

                        if (question.reviewNum > 0) {
                          Text(`复习${question.reviewNum}次`)
                          .fontSize(12)
                            .fontColor('#666666')
                            .backgroundColor('#F0F0F0')
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .borderRadius(10)
                          .margin({ left: 8 })
                        }
                      } else {
                        // 待复习状态
                        Text('待复习')
                          .fontSize(12)
                          .fontColor('#FF9800')
                          .backgroundColor('#FFF3E0')
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .borderRadius(10)

                        Text(`错误${question.wrongNum}次`)
                          .fontSize(12)
                          .fontColor('#F44336')
                          .backgroundColor('#FFEBEE')
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .borderRadius(10)
                          .margin({ left: 8 })
                      }

                      // 收藏状态
                      if (question.isFav === 1) {
                        Text('已收藏')
                          .fontSize(12)
                          .fontColor('#FFC107')
                          .backgroundColor('#FFF8E1')
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .borderRadius(10)
                          .margin({ left: 8 })
                      }
                    }

                    Blank()

                    // 操作按钮区域
                    Row({ space: 8 }) {
                      Button('去复习')
                        .fontSize(12)
                        .fontColor('#FFFFFF')
                        .linearGradient({
                          angle: 135,
                          colors: [
                            ['#57a9ff', 0.0],
                            ['#367cfc', 1.0]
                          ]
                        })
                        .width('auto')
                        .height(28)
                        .borderRadius(14)
                        .shadow({
                          radius: 4,
                          color: 'rgba(54, 124, 252, 0.3)',
                          offsetX: 0,
                          offsetY: 2
                        })
                        .onClick(() => {
                          // 跳转到错题详情页面
                          router.pushUrl({
                            url: 'pages/ErrorQuestionDetail',
                            params: {
                              questionId: question.questionId,
                              wrongId: question.wrongId
                            }
                          }).then(() => {
                            console.info(`跳转到错题详情页面，questionId: ${question.questionId}, wrongId: ${question.wrongId}`);
                          }).catch((error: Error) => {
                            console.error('跳转失败:', error);
                            promptAction.showToast({
                              message: '跳转失败，请重试',
                              duration: 2000
                            });
                          });
                        })

                      Button('删除')
                        .fontSize(12)
                        .fontColor('#FF4444')
                        .backgroundColor('#FFFFFF')
                        .borderColor('#FFE5E5')
                        .borderWidth(1)
                        .width('auto')
                        .height(28)
                        .borderRadius(14)
                        .shadow({
                          radius: 2,
                          color: 'rgba(255, 68, 68, 0.1)',
                          offsetX: 0,
                          offsetY: 1
                        })
                        .onClick(() => {
                          this.showDeleteConfirmDialog(question.wrongId, question.content || '该错题');
                        })
                    }
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)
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
                .margin({ bottom: 12 })
              }
            })

            // 加载指示器
            if (this.isLoading) {
              ListItem() {
                Row() {
                  LoadingProgress()
                    .width(24)
                    .height(24)
                    .color('#367cfc')
                  Text('加载中...')
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ left: 8 })
                }
                .width('100%')
                .justifyContent(FlexAlign.Center)
                .padding(20)
              }
            }
            
            // 延迟加载指示器
            if (this.isDelayLoading) {
              ListItem() {
                Row() {
                  LoadingProgress()
                    .width(20)
                    .height(20)
                    .color('#FF9800')
                  Text('即将加载更多...')
                    .fontSize(12)
                    .fontColor('#FF9800')
                    .margin({ left: 8 })
                }
                .width('100%')
                .justifyContent(FlexAlign.Center)
                .padding(16)
              }
            }
          }
          .width('95%')
          .layoutWeight(1)
          .onReachEnd(() => {
            // 滚动到底部时延迟加载更多
            this.delayLoadQuestionList();
          })

        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 30, bottom: 20 }) // 顶部状态栏间距，底部安全间距
      }
      .width('100%')
      .height('100%')
      .scrollable(ScrollDirection.Vertical) // 确保可以垂直滚动
      .scrollBar(BarState.Auto) // 自动显示滚动条
      .edgeEffect(EdgeEffect.Spring)
      .align(Alignment.TopStart) // 滚动到边缘时的效果
    }
    // 保持Stack大小占满全屏
    .height('100%')
  }

  // 显示区域选择菜单
  // showRegionMenu() {
  //   try {
  //     // 创建按钮数组
  //     let buttons: DialogButton[] = [];
  //     for (let i = 0; i < this.regionRangeLabels.length; i++) {
  //       buttons.push(new DialogButton(this.regionRangeLabels[i], '#007DFF'));
  //     }

  //     // 显示菜单对话框
  //     promptAction.showDialog({
  //       title: '选择考卷类型',
  //       message: '请选择您需要的考卷类型',
  //       buttons: buttons
  //     }).then((result) => {
  //       if (result && result.index >= 0) {
  //         this.selectedRegion = this.regionRangeLabels[result.index];
  //         this.selectedRegionIndex = result.index;
  //       }
  //     }).catch(() => {
  //       console.error('显示对话框失败: ' );
  //     });
  //   } catch (error) {
  //     console.error('显示对话框异常: ' + error);
  //   }
  // }

  // 显示时间范围选择菜单
  // showTimeRangeMenu() {
  //   try {
  //     // 创建按钮数组
  //     let buttons: DialogButton[] = [];
  //     for (let i = 0; i < this.timeRangeLabels.length; i++) {
  //       buttons.push(new DialogButton(this.timeRangeLabels[i], '#007DFF'));
  //     }

  //     // 显示菜单对话框
  //     promptAction.showDialog({
  //       title: '选择时间范围',
  //       message: '请选择您需要的时间范围',
  //       buttons: buttons
  //     }).then((result) => {
  //       if (result && result.index >= 0) {
  //         this.selectedRange = this.timeRangeLabels[result.index];
  //         this.selectedTimeRangeIndex = result.index;
  //       }
  //     }).catch(() => {
  //       console.error('显示对话框失败: ' );
  //     });
  //   } catch (error) {
  //     console.error('显示对话框异常: ' + error);
  //   }
  // }

  // 显示做题次数选择菜单
  showTimesMenu() {
    try {
      // 创建按钮数组
      let buttons: DialogButton[] = [];
      for (let i = 0; i < this.doTimesLabels.length; i++) {
        buttons.push(new DialogButton(this.doTimesLabels[i], '#007DFF'));
      }

      // 显示菜单对话框
      promptAction.showDialog({
        title: '选择做题次数',
        message: '请选择您需要筛选的做题次数',
        buttons: buttons
      }).then((result) => {
        if (result && result.index >= 0) {
          this.selectedTimesIndex = result.index;
        }
      }).catch(() => {
        console.error('显示对话框失败: ');
      });
    } catch (error) {
      console.error('显示对话框异常: ' + error);
    }
  }

  // 显示收藏状态选择菜单
  showCollectMenu() {
    try {
      // 创建按钮数组
      let buttons: DialogButton[] = [];
      for (let i = 0; i < this.collectLabels.length; i++) {
        buttons.push(new DialogButton(this.collectLabels[i], '#007DFF'));
      }

      // 显示菜单对话框
      promptAction.showDialog({
        title: '选择收藏状态',
        message: '请选择您需要筛选的收藏状态',
        buttons: buttons
      }).then((result) => {
        if (result && result.index >= 0) {
          this.selectedCollectIndex = result.index;
        }
      }).catch(() => {
        console.error('显示对话框失败: ');
      });
    } catch (error) {
      console.error('显示对话框异常: ' + error);
    }
  }

  // 显示日期范围选择菜单
  showDateRangeMenu() {
    try {
      // 创建按钮数组
      let buttons: DialogButton[] = [];
      for (let i = 0; i < this.dateRangeLabels.length; i++) {
        buttons.push(new DialogButton(this.dateRangeLabels[i], '#007DFF'));
      }

      // 显示菜单对话框
      promptAction.showDialog({
        title: '选择时间范围',
        message: '请选择您需要的时间范围',
        buttons: buttons
      }).then((result) => {
        if (result && result.index >= 0) {
          this.selectedTimeRangeIndex = result.index;

          // 如果选择了"选择日期"选项，则显示日期选择器
          if (result.index === this.dateRangeLabels.length - 1) {
            // 这里可以添加打开日期选择器的逻辑
            // 日期选择器的实现可能需要额外的组件或API
          }
        }
      }).catch(() => {
        console.error('显示对话框失败: ');
      });
    } catch (error) {
      console.error('显示对话框异常: ' + error);
    }
  }

  // 获取题型标签背景色
  getQuestionTypeBgColor(type: string): string {
    switch (type) {
      case '阅读理解':
        return '#FF9800';
      case '文言文':
        return '#4CAF50';
      case '古诗词':
        return '#9C27B0';
      case '现代文':
        return '#2196F3';
      default:
        return '#808080';
    }
  }
}