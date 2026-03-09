import router from '@ohos.router';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';

// 定义用户学习记录数据接口
interface StudyRecordData {
  quesitonNum: number;
  studyNum: number; 
  wrongNum: number;
  favNum: number;
  noteNum: number;
}

// 定义用户学习记录响应接口
interface StudyRecordResponse {
  code: number;
  msg: string;
  data: StudyRecordData;
}

// 定义学习记录请求参数接口
interface StudyRecordParams {
  questionMethod: number;
}

// 定义最近练习列表请求参数接口
interface PracticeListParams {
  currentPage: number;
  pageSize: number;
}

// 定义练习记录数据接口
interface PracticeRecord {
  recordId: number;
  subjectName: string;
  recordTitle: string; // 记录标题
  questionType: string;
  questionNum: number;
  okNum: number;
  accuracyRate: number;

}

// 定义分页排序接口
interface PageOrder {
  column: string;
  asc: boolean;
}

// 定义分页数据接口
interface PageData {
  records: PracticeRecord[];
  total: number;
  size: number;
  current: number;
  orders: PageOrder[];
  optimizeCountSql: Record<string, object>;
  searchCount: Record<string, object>;
  optimizeJoinOfCountSql: boolean;
  maxLimit: number;
  countId: string;
  pages: number;
}

// 定义最近练习列表响应接口
interface PracticeListResponse {
  code: number;
  msg: string;
  data: PageData;
}



@Entry
@Component
struct RandomTest {
  // 用户学习记录数据
  @State totalQuestions: number = 0; // quesitonNum：题目总数
  @State completedQuestions: number = 0; // 这个字段在接口中没有，保留原逻辑
  @State errorQuestions: number = 0; // wrongNum：错误题目数
  @State collectedQuestions: number = 0; // favNum：收藏题目数
  @State notes: number = 0; // noteNum：笔记数
  @State studyTime: number = 20; // 学习时间（分钟），接口中没有此字段，保留原逻辑
  @State studyRecordLoading: boolean = false; // 学习记录加载状态

  // 最近练习列表数据
  @State practiceList: PracticeRecord[] = []; // 练习记录列表
  @State practiceListLoading: boolean = false; // 练习列表加载状态
  @State currentPage: number = 1; // 当前页码
  @State pageSize: number = 10; // 每页数量
  @State totalRecords: number = 0; // 总记录数
  @State hasMoreData: boolean = true; // 是否还有更多数据
  @State isLoadingMore: boolean = false; // 是否正在加载更多
  @State isRefreshing: boolean = false; // 是否正在刷新



  aboutToAppear() {
    // 页面加载时获取用户学习记录和最近练习列表
    Promise.all([
      this.getMemberStudyRecord(),
      this.getPracticeList()
    ]);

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

  // 页面显示时重新获取数据
  onPageShow() {
    console.log('页面显示，重新获取数据');
    // 每次页面显示时重新获取用户学习记录和最近练习列表
    Promise.all([
      this.getMemberStudyRecord(),
      this.getPracticeList()
    ]);
  }

  // 返回上一页
  goBack(): void {
    // 使用路由返回上一页
    router.back();
  }

  // 获取用户学习记录
  async getMemberStudyRecord(): Promise<void> {
    try {
      this.studyRecordLoading = true;
      // 修改接口路径并添加固定参数questionMethod=2
      const params: StudyRecordParams = {
        questionMethod: 2
      };
      const result = await RequestAxios.get<StudyRecordResponse>('/service/question/getMemberStudyNum', params);

      if (result.code === 200) {
        // 更新学习记录数据
        this.totalQuestions = result.data.quesitonNum || 0;
        this.errorQuestions = result.data.wrongNum || 0;
        this.collectedQuestions = result.data.favNum || 0;
        this.notes = result.data.noteNum || 0;
        this.completedQuestions = result.data.studyNum || 0;

        console.log('用户学习记录获取成功:', JSON.stringify(result.data));
      } else {
        console.error('获取用户学习记录失败:', result.msg);
        // 接口失败时保持默认值0
      }
    } catch (error) {
      console.error('获取用户学习记录异常:', error);
      // 异常时保持默认值0
    } finally {
      this.studyRecordLoading = false;
    }
  }

  // 获取最近练习列表
  async getPracticeList(isLoadMore: boolean = false): Promise<void> {
    try {
      if (isLoadMore) {
        this.isLoadingMore = true;
      } else {
        this.practiceListLoading = true;
        this.currentPage = 1; // 重置页码
        this.hasMoreData = true; // 重置加载状态
      }

      const params: PracticeListParams = {
        currentPage: this.currentPage,
        pageSize: this.pageSize
      };
      const result = await RequestAxios.get<PracticeListResponse>('/service/question/list', params);

      if (result.code === 200) {
        const newRecords = result.data.records || [];
        
        console.log(`接口返回${newRecords.length}条新数据，isLoadMore: ${isLoadMore}`);
        
        if (isLoadMore) {
          // 加载更多：追加到现有列表
          const oldLength = this.practiceList.length;
          this.practiceList = [...this.practiceList, ...newRecords];
          console.log(`数据追加完成，从${oldLength}条增加到${this.practiceList.length}条`);
        } else {
          // 首次加载或刷新：替换列表
          this.practiceList = newRecords;
          console.log(`数据替换完成，共${this.practiceList.length}条`);
        }
        
        this.totalRecords = result.data.total || 0;
        
        // 检查是否还有更多数据
        const totalPages = Math.ceil(this.totalRecords / this.pageSize);
        this.hasMoreData = this.currentPage < totalPages;

        console.log(`分页信息: 当前页${this.currentPage}/${totalPages}, 总记录${this.totalRecords}, 是否有更多数据${this.hasMoreData}`);
        
        // 如果是加载更多且没有新数据，提示用户
        if (isLoadMore && newRecords.length === 0) {
          this.hasMoreData = false;
          promptAction.showToast({
            message: '没有更多数据了',
            duration: 1500
          });
        }
      } else {
        console.error('获取最近练习列表失败:', result.msg);
        if (!isLoadMore) {
          this.practiceList = [];
        }
        promptAction.showToast({
          message: result.msg || '获取练习记录失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('获取最近练习列表异常:', error);
      if (!isLoadMore) {
        this.practiceList = [];
      }
      promptAction.showToast({
        message: '网络异常，请稍后再试',
        duration: 2000
      });
    } finally {
      this.practiceListLoading = false;
      this.isLoadingMore = false;
      this.isRefreshing = false;
    }
  }

  // 下拉刷新
  async onRefresh(): Promise<void> {
    console.log('开始下拉刷新');
    
    this.isRefreshing = true;
    
    // 重置分页状态
    this.currentPage = 1;
    this.hasMoreData = true;
    
    try {
      await this.getPracticeList(false);
      
      console.log('下拉刷新完成');
      
      // 显示刷新成功提示
      promptAction.showToast({
        message: '刷新成功',
        duration: 1500
      });
    } catch (error) {
      console.error('下拉刷新失败:', error);
      
      promptAction.showToast({
        message: '刷新失败，请稍后再试',
        duration: 2000
      });
    }
  }

  // 加载更多
  async loadMoreData(): Promise<void> {
    // 防止重复加载
    if (!this.hasMoreData || this.isLoadingMore || this.practiceListLoading) {
      console.log('加载更多被阻止:', {
        hasMoreData: this.hasMoreData,
        isLoadingMore: this.isLoadingMore,
        practiceListLoading: this.practiceListLoading
      });
      return;
    }

    console.log('开始加载更多数据，当前页码:', this.currentPage);
    
    // 显示加载状态
    this.isLoadingMore = true;
    
    // 增加页码
    this.currentPage++;
    
    try {
      // 调用获取数据方法，传入true表示是加载更多
      await this.getPracticeList(true);
      
      console.log('加载更多完成，当前列表长度:', this.practiceList.length);
      
      // 显示加载成功提示
      if (this.practiceList.length > 0) {
        promptAction.showToast({
          message: `已加载第${this.currentPage}页数据`,
          duration: 1500
        });
      }
    } catch (error) {
      console.error('加载更多失败:', error);
      // 加载失败时回退页码
      this.currentPage--;
      
      promptAction.showToast({
        message: '加载失败，请稍后再试',
        duration: 2000
      });
    } finally {
      // 确保加载状态被重置
      this.isLoadingMore = false;
    }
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
          .zIndex(-99)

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
              Text('真题练习')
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
            .margin({ top: 0 }) // 添加状态栏高度的顶部间距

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
              if (this.studyRecordLoading) {
                // 学习记录加载状态
                Column() {
                  LoadingProgress()
                    .width(30)
                    .height(30)
                    .margin({ bottom: 8 })

                  Text('加载学习记录中...')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                .width('100%')
                .height('100%')
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .zIndex(1)
              } else {
                // 正常显示学习记录内容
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
                  }
                  .margin({ top: '0.00vp', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
                  .width('100.00%')
                  .justifyContent(FlexAlign.SpaceBetween)
                  .padding({ top: '0.00vp', right: '16', bottom: '0.00vp', left: '16.00vp' })

                  Progress({ value: this.totalQuestions > 0 ? this.completedQuestions : 0, total: this.totalQuestions > 0 ? this.totalQuestions : 100 })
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
                  .height('50.vp')
                  .borderRadius('7vp')
                }
                .width('100%')
                .zIndex(1)
                .borderColor('Color.Black')
              }
            }
            .width('90%')
            .height(160) // 与图片高度一致
            .margin({ top: '0', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
            .borderRadius(12)

            // 操作按钮区域
            Row({ space: 12 }) {
              // 错题解析按钮
              Button('错题解析')
                .width('45%')
                .height(44)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                .fontColor('#397efd')
                .backgroundColor('#FFFFFF')
                .borderColor('#397efd')
                .borderWidth(1)
                .borderRadius(22)
                .onClick(() => {
                  // 跳转到错题记录页面
                  console.info('点击错题解析');
                  router.pushUrl({
                    url: 'pages/WrongQuestionPage'
                  }).catch((error: Error) => {
                    console.error('跳转错题记录页面失败:', error.message);
                  });
                })

              // 开始练习按钮
              Button('开始练习')
                .width('45%')
                .height(44)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#FFFFFF')
                .backgroundColor('#397efd')
                .borderRadius(22)
                .linearGradient({
                  angle: 135,
                  colors: [
                    [0x57a9ff, 0.0],  // 起始颜色及位置
                    [0x487af1, 1.0]   // 结束颜色及位置
                  ]
                })
                .onClick(() => {
                  // 跳转到练习页面
                  console.info('点击开始练习');
                  router.pushUrl({
                    url: 'pages/BlankPractice',
                    params: {
                      questionMethod: 2 // 真题练习模式
                    }
                  }).catch((error: Error) => {
                    console.error('跳转练习页面失败:', error.message);
                  });
                })
            }
            .width('90%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ top: 16, bottom: 16 })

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
             /*  Text('查看全部 >')
                .fontSize(14)
                .fontColor('#999999') */
            }
            .width('90%')
            .margin({ top: 24, bottom: 12 })
            .justifyContent(FlexAlign.Start)
            
            // 历史记录列表
            Column() {
              if (this.practiceListLoading && this.practiceList.length === 0) {
                // 首次加载状态
                Column() {
                  LoadingProgress()
                    .width(30)
                    .height(30)
                    .margin({ bottom: 8 })

                  Text('加载练习记录中...')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                .width('100%')
                .height(100)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
              } else if (this.practiceList.length > 0) {
                // 显示真实的练习记录列表
                Refresh({ refreshing: this.isRefreshing, offset: 120, friction: 100 }) {
                  List({ space: 0 }) {
                    ForEach(this.practiceList, (record: PracticeRecord, index: number) => {
                ListItem() {
                        this.buildPracticeItem(record)
                }
                    })
            
                    // 加载更多指示器
                    if (this.hasMoreData || this.isLoadingMore) {
                ListItem() {
                        Column() {
                          if (this.isLoadingMore) {
                            // 加载中状态
                            Row() {
                              LoadingProgress()
                                .width(24)
                                .height(24)
                                .margin({ right: 8 })
                                .color('#397efd')

                              Text('正在加载更多...')
                                .fontSize(14)
                                .fontColor('#666666')
                            }
                            .justifyContent(FlexAlign.Center)
                            .alignItems(VerticalAlign.Center)
                          } else {
                            // 未加载状态
                            Text('上拉加载更多')
                              .fontSize(14)
                              .fontColor('#999999')
                              .textAlign(TextAlign.Center)
                          }
                        }
                        .width('100%')
                        .height(60)
                        .justifyContent(FlexAlign.Center)
                        .alignItems(HorizontalAlign.Center)
                        .backgroundColor('#F8F9FA')
                        .borderRadius(8)
                        .margin({ top: 8, bottom: 8 })
                      }
                      .onClick(() => {
                        if (!this.isLoadingMore && this.hasMoreData) {
                          this.loadMoreData();
                        }
                      })
                    } else if (this.practiceList.length > 0) {
                      // 没有更多数据时的提示
                ListItem() {
                        Column() {
                          Text('—— 没有更多数据了 ——')
                            .fontSize(14)
                            .fontColor('#CCCCCC')
                            .textAlign(TextAlign.Center)
                        }
                        .width('100%')
                        .height(50)
                        .justifyContent(FlexAlign.Center)
                        .alignItems(HorizontalAlign.Center)
                        .margin({ top: 10, bottom: 10 })
                      }
                    }
                  }
                  .width('100%')
                  .onReachEnd(() => {
                    // 滚动到底部时自动加载更多
                    console.log('滚动到底部，触发加载更多');
                    this.loadMoreData();
                  })
                  .onScrollIndex((first: number, last: number) => {
                    // 当滚动到倒数第3个item时，提前加载更多数据
                    const totalItems = this.practiceList.length;
                    if (totalItems > 0 && last >= totalItems - 3 && this.hasMoreData && !this.isLoadingMore) {
                      console.log(`滚动到第${last}项，总共${totalItems}项，提前触发加载更多`);
                      this.loadMoreData();
                    }
                  })
                }
                .onStateChange((refreshStatus: RefreshStatus) => {
                  console.info('刷新状态变化: ' + refreshStatus);
                })
                .onRefreshing(() => {
                  // 下拉刷新触发
                  this.onRefresh();
                })
                .width('100%')
              } else {
                // 空状态显示
                Column() {
                  Text('暂无练习记录')
                    .fontSize(16)
                    .fontColor('#999999')
                    .margin({ top: 20, bottom: 20 })

                  Button('点击刷新')
                    .fontSize(14)
                    .fontColor('#397efd')
                    .backgroundColor('#FFFFFF')
                    .borderColor('#397efd')
                    .borderWidth(1)
                    .borderRadius(16)
                    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                    .onClick(() => {
                      this.getPracticeList(false);
                    })
                }
                .width('100%')
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
              }
            }
            .width('90%')
            .margin({bottom: 24})
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Start) // 从顶部开始排列
          .borderColor('#2f77fb')
        }
        .width('100%')
        .height('100%')
        .scrollable(ScrollDirection.Vertical) // 确保可以垂直滚动
        .scrollBar(BarState.Auto) // 自动显示滚动条
        .edgeEffect(EdgeEffect.Spring) // 滚动到边缘时的效果
      }

    }

    .backgroundColor('#F5F5F5')
    .justifyContent(FlexAlign.Start) // 确保从顶部开始排列

  }

  @Builder
  buildPracticeItem(record: PracticeRecord) {
    Row() {
      // 左侧内容区域
      Column() {
        // 记录标题（新增）
        if (record.recordTitle && record.recordTitle.trim()) {
          Text(record.recordTitle)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ bottom: 8 })
            .width('100%')
        }

        // 科目信息
        Row({ space: 8 }) {
          Text(record.subjectName || '未知科目')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          Text(record.questionType || '未知题型')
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

            Text(`${record.questionNum}题`)
              .fontSize(14)
              .fontColor('#666666')
          }
          .height('30vp')
          .width('50.00vp')

          // 正确率
          Text(`正确率：${record.accuracyRate}%`)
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
          .onClick(() => {
            // 跳转到答题界面BlankPracticeQuestions，传递recordId参数
            console.info('再次练习，记录ID:', record.recordId);
            router.pushUrl({
              url: 'pages/BlankPracticeQuestions',
              params: {
                recordId: record.recordId,
                mode: 'restart' // 标识这是再次练习模式
              }
            }).catch((error: Error) => {
              console.error('跳转答题界面失败:', error.message);
              promptAction.showToast({
                message: '跳转失败，请稍后再试',
                duration: 2000
              });
            });
          })

        // 答题解析按钮
        Button('答题解析')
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
          .onClick(() => {
            // 跳转到答题解析页面，传递recordId和科目名称参数
            console.info('答题解析，记录ID:', record.recordId);
            router.pushUrl({
              url: 'pages/BlankPracticeErrorReviewNew',
              params: {
                recordId: record.recordId,
                subjectName: record.subjectName || '未知科目'
              }
            }).catch((error: Error) => {
              console.error('跳转答题解析页面失败:', error.message);
              promptAction.showToast({
                message: '跳转失败，请稍后再试',
                duration: 2000
              });
            });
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

        // 答题解析按钮
        Button('答题解析')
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
          .onClick(() => {
            // 历史记录的答题解析，提示用户查看最近练习记录
            console.info('历史记录答题解析');
            promptAction.showToast({
              message: '请在最近练习列表中查看具体的答题解析',
              duration: 2000
            });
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