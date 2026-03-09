// 定义选择类型项接口
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';

interface TypeItem {
  id: string,
  name: string
}

// 定义请求参数接口
interface LiteratureListParams {
  currentPage: number,
  pageSize: number,
  type?: string,
  title?: string
}

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

// 定义列表响应数据接口
interface LiteratureListResponse {
  records: ReviewItem[];
  total: number;
}

// 定义复习项目接口
interface ReviewItem {
  id: number; // 唯一标识
  title: string; // 标题
  type: string; // 类型
  content: string; // 正文内容
  author: string; // 作者
  annotation: string; // 注释解析
  translation: string; // 白话译文
}

@Entry
@Component
struct ReviewList {
  // 状态栏高度
  @State statusBarHeight: number = 24;
  // 当前选中的类型索引
  @State currentTypeIndex: number = 0;
  // 搜索按钮点击状态
  @State isSearchBtnPressed: boolean = false;
  // 分页相关状态
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State total: number = 0;
  @State isLoading: boolean = false;
  @State searchText: string = '';
  // 类型选择数据，更加贴合实际学科分类
  @State typeList: Array<string> = [
    '全部', '语文', '数学', '英语',
    '物理', '化学', '生物', '历史',
    '地理', '政治'
  ]
  // 当前显示的复习列表（经过筛选后）
  @State reviewList: Array<ReviewItem> = [];

  // 获取复习列表数据
  async fetchReviewList(isLoadMore: boolean = false) {
    if (this.isLoading) {
      return;
    }

    this.isLoading = true;
    try {
      const selectedType = this.typeList[this.currentTypeIndex];
      const params: LiteratureListParams = {
        currentPage: this.currentPage,
        pageSize: this.pageSize,
        type: selectedType === '全部' ? undefined : selectedType,
        title: this.searchText || undefined
      };

      const response = await RequestAxios.post<ApiResponse<LiteratureListResponse>>('/service/literature/list', params);

      if (response && response.data) {
        const responseData = response.data
        this.total = responseData.total;

        if (isLoadMore) {
          this.reviewList = [...this.reviewList, ...responseData.records];
        } else {
          this.reviewList = responseData.records;
        }
      } else {
        console.error('获取复习列表失败:', response?.message || '未知错误');
      }
    } catch (error) {
      console.error('获取复习列表失败:', error);
    } finally {
      this.isLoading = false;
    }
  }

  // 选择类型
  selectType(index: number): void {
    this.currentTypeIndex = index;
    this.currentPage = 1; // 重置页码
    this.fetchReviewList(); // 重新获取数据
  }

  // 执行搜索操作
  search(): void {
    this.currentPage = 1; // 重置页码
    this.fetchReviewList(); // 重新获取数据
  }

  // 加载更多数据
  loadMore() {
    if (this.reviewList.length >= this.total) {
      return;
    }
    this.currentPage += 1;
    this.fetchReviewList(true);
  }

  // 返回上一页
  goBack(): void {
    // 使用路由返回上一页
    router.back();
  }

  // 跳转到详情页面
  navigateToDetail(item: ReviewItem): void {
    router.pushUrl({
      url: 'pages/ReviewRecite',
      params: {
        id: item.id,
        title: item.title,
        author: item.author,
        type: item.type,
        content: item.content,
        annotation: item.annotation,
        translation: item.translation
      }
    });
  }

  aboutToAppear() {
    // 获取状态栏高度，实际开发中可以根据设备动态调整
    this.statusBarHeight = 24;

    // 初始加载数据，默认显示全部
    this.fetchReviewList();
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 背景颜色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#f7f7f7') // 修改背景色为#f7f7f7

      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(580)// 只在顶部显示一部分
        .position({ x: 0, y: 0 })

      // 主要内容区域
      Column() {
        // 顶部导航栏（透明背景以显示背景图）
        Row() {
          // 返回按钮
          Image($rawfile('left_icon.png'))
            .width(14)
            .height(14)

            .fillColor('#FFFFFF')// 白色图标
            .onClick(() => this.goBack())

          // 标题
          Text('复习背诵')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF') // 白色标题

          // 右侧空白占位，保持导航栏布局平衡
          Blank()
            .width(13)
            .height(13)

        }
        .width('90%')
        .height(50)

        .backgroundColor('transparent') // 透明背景显示背景图
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween) // 使用space-around排列

        // 搜索栏
        Row() {
          // 搜索图标
          Image($rawfile('search_icon.png'))
            .width(16)
            .height(16)
            .margin({ right: 8 })
            .fillColor('#999999')

          // 搜索输入框
          TextInput({ placeholder: '搜索题目/关键词', text: this.searchText })
            .fontSize(12)
            .fontColor('#333333')
            .layoutWeight(1)
            .backgroundColor('#F5F5F5')
            .onChange((value: string) => {
              this.searchText = value;
            })

          // 搜索按钮
          Text('搜索')
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor(this.isSearchBtnPressed ? '#3060DD' : '#4080FF')
            .width(55)
            .height(28)
            .borderRadius(12.5)
            .textAlign(TextAlign.Center)
            .onTouch((event) => {
              if (event.type === TouchType.Down) {
                this.isSearchBtnPressed = true;
              } else if (event.type === TouchType.Up) {
                this.isSearchBtnPressed = false;
                this.search();
              }
            })
        }
        .width('92%')
        .height(34)
        .padding({ left: 12, right: 3 })
        .margin({ top: 10, bottom: 10 })
        .borderRadius(17)
        .backgroundColor('#F5F5F5')
        .alignItems(VerticalAlign.Center)

        // 类型选择卡片
        // Column() {
        //   // 类型选择标题
        //   Text('选择类型')
        //     .fontSize(14)
        //     .fontWeight(FontWeight.Medium)
        //     .fontColor('#333333')
        //     .alignSelf(ItemAlign.Start)
        //     .margin({ left: 16, top: 12, bottom: 8 })
        //
        //   // 类型网格 - 使用Flex布局模拟网格，更符合图片效果
        //   Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
        //     ForEach(this.typeList, (name: string, index: number) => {
        //       Text(name)
        //         .fontSize(13)
        //         .fontColor(this.currentTypeIndex === index ? '#FFFFFF' : '#333333')// 选中时文字颜色改为白色
        //         .textAlign(TextAlign.Center)
        //         .width('22%')// 每行4个，考虑间距
        //         .height(32)
        //         .margin(4)
        //         .backgroundColor(this.currentTypeIndex === index ? '#4080fe' : '#FFFFFF')// 修改选中背景色为#4080fe
        //         .borderRadius(16)// 圆角矩形
        //         .onClick(() => this.selectType(index))
        //     })
        //   }
        //   .padding({ left: 12, right: 12, bottom: 12 })
        // }
        // .width('92%')
        // .backgroundColor('#FFFFFF')
        // .borderRadius(8)
        // .margin({ bottom: 10 })
        // .linearGradient({
        //   angle: 180, // 从上到下的渐变，角度为180度
        //   colors: [
        //     ['#d2e8ff', 0.0], // 顶部开始为淡蓝色
        //     ['#ffffff', 0.15], // 在15%位置过渡到白色
        //     ['#ffffff', 1.0]// 剩余部分保持白色
        //   ]
        // })

        // 复习内容列表
        List() {
          // 使用ForEach循环展示列表项
          ForEach(this.reviewList, (item: ReviewItem) => {
            ListItem() {
              Column() {
                // 标题和作者信息
                Row() {
                  Column() {
                    Text(item.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')

                    Row() {
                      Text(item.type)
                        .fontSize(12)
                        .fontColor('#4080FF')
                        .backgroundColor('#EDF2FF')
                        .borderRadius(4)
                        .padding({
                          left: 6,
                          right: 6,
                          top: 2,
                          bottom: 2
                        })
                        .margin({ right: 8, top: 6 })

                      Text(item.author)
                        .fontSize(12)
                        .fontColor('#999999')
                        .margin({ top: 6 })
                    }
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)

                // 内容摘要
                if (item.content) {
                  Text(item.content)
                    .fontSize(13)
                    .fontColor('#666666')
                    .opacity(0.85)
                    .margin({ top: 8 })
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }

                // 注释解析摘要
                if (item.annotation) {
                  Text(item.annotation)
                    .fontSize(13)
                    .fontColor('#666666')
                    .opacity(0.85)
                    .margin({ top: 8 })
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
              }
              .width('100%')
              .padding({
                left: 16,
                right: 16,
                top: 14,
                bottom: 14
              })
              .onClick(() => this.navigateToDetail(item)) // 添加点击跳转事件
            }
            .backgroundColor('#FFFFFF')
            .width('92%')
            .margin({
              left: 0,
              right: 0,
              top: 4,
              bottom: 4
            })
            .borderRadius(10)
          })

          // 加载更多
          if (this.reviewList.length > 0 && this.reviewList.length < this.total) {
            ListItem() {
              Row() {
                if (this.isLoading) {
                  LoadingProgress()
                    .width(24)
                    .height(24)
                    .margin({ right: 8 })
                  Text('加载中...')
                    .fontSize(14)
                    .fontColor('#999999')
                } else {
                  Text('上拉加载更多')
                    .fontSize(14)
                    .fontColor('#999999')
                }
              }
              .width('100%')
              .height(50)
              .justifyContent(FlexAlign.Center)
              .onClick(() => this.loadMore())
            }
          }
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('transparent')
        .divider({
          strokeWidth: 0.5,
          color: '#EEEEEE',
          startMargin: 16,
          endMargin: 16
        })
        .listDirection(Axis.Vertical)
        .alignListItem(ListItemAlign.Center)
        .onReachEnd(() => this.loadMore()) // 添加滚动到底部加载更多

        // 加载中遮罩
        if (this.isLoading && this.reviewList.length === 0) {
          Column() {
            LoadingProgress()
              .width(36)
              .height(36)
              .margin({ bottom: 12 })
            Text('加载中...')
              .fontSize(14)
              .fontColor('#999999')
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#FFFFFF')
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
} 