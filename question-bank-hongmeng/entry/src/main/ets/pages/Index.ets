import router from '@ohos.router';
import { Tarbar } from './tarbar';
import { Navbar } from './navbar';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';

// 定义科目接口
interface SubjectItem {
  subjectId: number;
  subjectName: string;
  subjectStatus: number;
  sortOrder: number;
  coverImg: string | null;
  createdAt: string;
  updatedAt: string;
}

// 定义科目列表响应接口
interface SubjectResponse {
  code: number;
  msg: string;
  data: SubjectItem[];
}

// 定义试卷信息接口
interface ExamPaper {
  examId: number;
  examName: string;
  subject: string;
  year: string;
  region: string;
  ossUrl: string;
  answerOssPath: string;
  audioAttachmentPath: string | null;
}

// 定义分页数据接口
interface PageData<T> {
  records: T[];
  total: number;
  size: number;
  current: number;
  pages: number;
}

// 定义试卷列表响应接口
interface ExamListResponse {
  code: number;
  msg: string;
  data: PageData<ExamPaper>;
}

// 定义试卷查询参数接口
interface ExamPaperParams {
  examId: number;
  examName: string;
  subjectId: number;
  year: string;
  region: string;
  ossUrl: string;
  answerOssPath: string;
  audioAttachmentPath: string;
  answerTime: number;
  sumRecords: number;
}

// 定义试卷项的接口
interface PaperItem {
  id: number,
  title: string,
  subtitle: string,
  background: string
}

// 定义选项卡接口
interface TabItem {
  name: string,
  active: boolean
}

// 定义功能导航项接口
interface NavItem {
  id: number,
  title: string,
  icon: string,
  color: string
}

// 定义轮播图接口
interface ImageItem {
  advertTitle: string,
  advertImage: string,
  advertPage: number,
  advertSort: number
}

// 定义轮播图项接口
interface BannerItem {
  id: number,
  image: string
}

interface imageParams {
  advertPage: number
}

// 定义轮播图API数据接口
interface AdvertItem {
  advertId: number;
  advertTitle: string;
  advertImage: string;
  advertPage: number;
  advertSort: number;
}

// 定义轮播图API响应接口
interface BannerResponse {
  code: number;
  msg: string;
  data: AdvertItem[];
}

// 定义错误接口
interface RouterError {
  code: number;
  message: string;
}

// 定义接口响应格式
interface ApiResponse<T> {
  code: number;
  msg: string;
  data: T;
}

@Entry
@Component
struct Index {
  // 轮播图状态
  @State currentBannerIndex: number = 0;
  @State bannerInterval: number = 3000; // 轮播间隔，单位毫秒
  private swiperController: SwiperController = new SwiperController();
  @State bannerLoading: boolean = false; // 轮播图加载状态
  
  // 科目列表相关状态
  @State subjects: SubjectItem[] = [];
  @State loading: boolean = false;
  // 试卷列表相关状态
  @State examPapers: ExamPaper[] = [];
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State total: number = 0;
  @State papersLoading: boolean = false;
  @State selectedSubjectId: number = 0;
  @State loadingMore: boolean = false; // 加载更多状态
  @State hasMore: boolean = true; // 是否还有更多数据
  // 轮播图数据数组
  @State bannerList: Array<BannerItem> = [
    // 默认数据，接口获取成功后会被替换
  ];
  // 图片列表数据
  @State imageList: Array<ImageItem> = [];
  
  // 选项卡数据 - 动态生成，第一个是推荐，后面是科目
  @State tabs: Array<TabItem> = [
    { name: '推荐', active: true }
  ]
  // 功能导航数据
  @State navItems: Array<NavItem> = [
    {
      id: 1,
      title: '学习模式',
      icon: 'index01.png', // 使用已有的图标
      color: '#5B89F9'
    },
    {
      id: 2,
      title: '真题练习',
      icon: 'index02.png', // 使用已有的图标
      color: '#F79954'
    },
    {
      id: 3,
      title: '考试模拟',
      icon: 'index03.png', // 使用已有的图标
      color: '#BC6EED'
    },
    {
      id: 4,
      title: '随机测试',
      icon: 'knowle04.png', // 使用已有的图标
      color: '#45C187'
    },
    {
      id: 5,
      title: '拍照搜题',
      icon: 'ic_search.png', // 使用搜索图标
      color: '#FF6B6B'
    }
  ]
  // 试卷数据
  @State papers: Array<PaperItem> = [
    {
      id: 1,
      title: '2021年',
      subtitle: '新高考数学模拟试卷',
      background: '#35C2C1'
    },
    {
      id: 2,
      title: '2021年',
      subtitle: '新高考英语模拟试卷(三)',
      background: '#2996D3'
    },
    {
      id: 3,
      title: '2022年',
      subtitle: '新高考物理模拟试卷',
      background: '#5772F1'
    },
    {
      id: 4,
      title: '2022年',
      subtitle: '新高考化学模拟试卷',
      background: '#F9895D'
    }
  ]

  // 选择选项卡
  selectTab(index: number): void {
    // 创建一个新数组，避免直接修改原数组可能导致的状态更新问题
    let newTabs = [...this.tabs];
    for (let i = 0; i < newTabs.length; i++) {
      newTabs[i].active = (i === index);
    }
    this.tabs = newTabs; // 重新赋值以触发UI更新

    const selectedTab = this.tabs[index];
    console.info(`切换到选项卡: ${selectedTab.name}`);

    // 如果选择的是科目选项卡（不是推荐），获取对应科目的试卷列表
    if (index > 0 && this.subjects.length > 0) {
      const selectedSubject = this.subjects[index - 1]; // 减1是因为第一个是推荐选项卡
      console.info(`选择了科目: ${selectedSubject.subjectName}, ID: ${selectedSubject.subjectId}`);

      // 更新选中的科目ID并获取试卷列表
      this.selectedSubjectId = selectedSubject.subjectId;
      this.currentPage = 1; // 重置分页
      this.hasMore = true; // 重置加载更多状态
      this.getExamPapers(selectedSubject.subjectId, false);
    } else if (index === 0) {
      // 选择推荐选项卡，显示第一个科目的试卷或默认试卷
      if (this.subjects.length > 0) {
        this.selectedSubjectId = this.subjects[0].subjectId;
        this.currentPage = 1;
        this.hasMore = true; // 重置加载更多状态
        this.getExamPapers(this.subjects[0].subjectId, false);
      }
    }
  }

  // 功能导航项点击
  onNavItemClick(id: number): void {
    console.info(`点击了功能导航项: ${id}`);

    // 根据id执行不同的跳转逻辑
    if (id === 2) {
      // 真题练习 - 跳转到BlankPractice页面
      router.pushUrl({
        url: 'pages/BlankPracticeCount'
      }).catch((error: RouterError) => {
        console.error(`导航到BlankPractice页面失败: ${error.message}`);
      });
    } else if (id === 3) {
      // 考试模拟 - 跳转到ExamDetail页面
      router.pushUrl({
        url: 'pages/ExamSimulation'
      }).catch((error: RouterError) => {
        console.error(`导航到ExamPage页面失败: ${error.message}`);
      });
    } else if (id === 1) {
      // 学习模式 - 跳转到LearningModel页面--答题界面ExamPage
      router.pushUrl({
        url: 'pages/LearningModel'
      }).catch((error: RouterError) => {
        console.error(`导航到ExamPage页面失败: ${error.message}`);
      });
    }else if (id === 4) {
      // 随机测试RandomTesting
      router.pushUrl({
        url: 'pages/RandomTesting'
      }).catch((error: RouterError) => {
        console.error(`导航到ExamPage页面失败: ${error.message}`);
      });
    } else if (id === 5) {
      // 拍照搜题
      router.pushUrl({
        url: 'pages/PhotoSearch'
      }).catch((error: RouterError) => {
        console.error(`导航到PhotoSearch页面失败: ${error.message}`);
      });
    }
  }

  // 获取轮播图列表
  async getBannerList(): Promise<void> {
    try {
      this.bannerLoading = true;
      // 添加advertPage=1作为查询参数
      const result = await RequestAxios.get<BannerResponse>('/service/image/list?advertPage=1');
      
      if (result.code === 200) {
        // 将API数据转换为BannerItem格式
        this.bannerList = result.data
          .sort((a, b) => a.advertSort - b.advertSort) // 按排序字段排序
          .map((advert): BannerItem => ({
            id: advert.advertId,
            image: advert.advertImage // 这里假设advertImage是完整的图片URL或文件名
          }));
        
        console.log('轮播图列表获取成功:', JSON.stringify(result.data));
        
        // 如果没有轮播图数据，使用默认图片
        if (this.bannerList.length === 0) {
          this.bannerList = [{ id: 1, image: 'index_banner.png' }];
        }
      } else {
        console.error('获取轮播图列表失败:', result.msg);
        // 使用默认轮播图
        this.bannerList = [{ id: 1, image: 'index_banner.png' }];
        promptAction.showToast({
          message: result.msg || '获取轮播图失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('获取轮播图列表异常:', error);
      // 使用默认轮播图
      this.bannerList = [{ id: 1, image: 'index_banner.png' }];
      promptAction.showToast({
        message: '网络异常，请重试',
        duration: 2000
      });
    } finally {
      this.bannerLoading = false;
    }
  }

  // 获取科目列表
  async getSubjects(): Promise<void> {
    try {
      this.loading = true;
      const result = await RequestAxios.get<SubjectResponse>('/subject/list');

      if (result.code === 200) {
        this.subjects = result.data;
        console.log('科目列表获取成功:', JSON.stringify(result.data));

        // 更新选项卡，保留推荐选项卡，添加科目选项卡
        const newTabs: TabItem[] = [{ name: '推荐', active: true }];
        this.subjects.forEach((subject) => {
          newTabs.push({
            name: subject.subjectName,
            active: false
          });
        });
        this.tabs = newTabs;

        // 设置默认选中的科目ID（第一个科目）
        if (this.subjects.length > 0) {
          this.selectedSubjectId = this.subjects[0].subjectId;
        }
      } else {
        console.error('获取科目列表失败:', result.msg);
        promptAction.showToast({
          message: result.msg || '获取科目列表失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('获取科目列表异常:', error);
      promptAction.showToast({
        message: '网络异常，请重试',
        duration: 2000
      });
    } finally {
      this.loading = false;
    }
  }

  // 获取试卷列表
  async getExamPapers(subjectId?: number, isLoadMore: boolean = false) {
    try {
      if (isLoadMore) {
        this.loadingMore = true;
      } else {
        this.papersLoading = true;
        this.currentPage = 1; // 重置页码
      }

      // 使用传入的科目ID或当前选中的科目ID
      const targetSubjectId = subjectId || this.selectedSubjectId;

      // 构建查询参数
      const examParams: ExamPaperParams = {
        examId: 0,
        examName: '',
        subjectId: targetSubjectId,
        year: '',
        region: '',
        ossUrl: '',
        answerOssPath: '',
        audioAttachmentPath: '',
        answerTime: 0,
        sumRecords: 0
      };

      // 构建URL查询参数
      const queryString = `?currentPage=${this.currentPage}&pageSize=${this.pageSize}`;

      // 发送请求
      const result = await RequestAxios.post<ExamListResponse>(`/service/exams/list${queryString}`, examParams);

      if (result.code === 200) {
        if (isLoadMore) {
          // 加载更多时，追加数据
          this.examPapers = [...this.examPapers, ...result.data.records];
        } else {
          // 首次加载时，替换数据
          this.examPapers = result.data.records;
        }

        this.total = result.data.total;

        // 检查是否还有更多数据
        this.hasMore = this.examPapers.length < this.total;

        console.log(`试卷列表获取成功: 当前页${this.currentPage}, 总数${this.total}, 已加载${this.examPapers.length}条`);

        // 将获取到的试卷数据转换为首页显示的格式
        this.updatePapersDisplay();
      } else {
        console.error('获取试卷列表失败:', result.msg);
        promptAction.showToast({
          message: result.msg || '获取试卷列表失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('获取试卷列表异常:', error);
      promptAction.showToast({
        message: '网络异常，请重试',
        duration: 2000
      });
    } finally {
      this.papersLoading = false;
      this.loadingMore = false;
    }
  }

  // 更新试卷显示数据
  private updatePapersDisplay() {
    const colors = ['#35C2C1', '#2996D3', '#5772F1', '#F9895D', '#BC6EED', '#45C187'];

    // 显示所有已加载的试卷数据
    this.papers = this.examPapers.map((exam, index): PaperItem => {
      return {
        id: exam.examId,
        title: exam.year + '年',
        subtitle: exam.examName,
        background: colors[index % colors.length]
      };
    });
  }

  // 获取轮播图数据
  async getImageList() {
    try {
      const params: imageParams = {
        advertPage: 1 // 使用1作为首页的轮播图标识
      }
      const response = await RequestAxios.get<ApiResponse<ImageItem[]>>('/service/image/list', params);
      if (response && response.code === 200) {
        // 按排序字段排序
        this.imageList = response.data.sort((a, b) => a.advertSort - b.advertSort);
      }
    } catch (error) {
      console.error('获取轮播图数据失败:', error);
    }
  }

  // 轮播图自动播放
  aboutToAppear() {
    // 首先获取轮播图数据
    this.getBannerList();
    
    // 获取科目列表，然后获取试卷列表
    this.getSubjects().then(() => {
      // 科目列表获取成功后，获取默认试卷列表
      if (this.subjects.length > 0) {
        this.getExamPapers(this.subjects[0].subjectId, false);
      }
    });

    // 获取轮播图数据
    this.getImageList();

    // 设置定时器自动切换轮播图
    setInterval(() => {
      if (this.bannerList.length > 0) {
        this.currentBannerIndex = (this.currentBannerIndex + 1) % this.bannerList.length;
        this.swiperController.showNext();
      }
    }, this.bannerInterval);
  }

  pageTransition() {
    PageTransitionEnter({ type: RouteType.None, duration: 0 })
    PageTransitionExit({ type: RouteType.None, duration: 0 })
  }

  // 加载更多试卷
  async loadMorePapers() {
    // 检查是否正在加载或没有更多数据
    if (this.loadingMore || !this.hasMore || this.papersLoading) {
      return;
    }

    console.log('开始加载更多试卷...');
    this.currentPage++;
    await this.getExamPapers(this.selectedSubjectId, true);
  }

  build() {
    Stack({ alignContent: Alignment.Top }) { // 使用Stack布局，可以重叠元素

      // 背景颜色 - 使用渐变背景
      Column() {
      }
      .width('100%')
      .height('100%')
      .linearGradient({
        angle: 180, // 从上到下渐变
        colors: [
          ['#367cfc', 0.0], // 顶部开始为蓝色
          ['#f5f5f5', 0.3], // 30%位置过渡到浅灰色
          ['#f5f5f5', 1.0]// 剩余部分保持浅灰色
        ]
      })

      // 内容区域 - 使用Scroll包裹整个内容区域使其可滚动
      Scroll() {
        Column() {
          // 顶部轮播图 - 全屏宽度且底部有圆角
          Stack({ alignContent: Alignment.Bottom }) {
            // 使用简单容器添加圆角
            Column() {
              if (this.bannerLoading) {
                // 轮播图加载状态
                Stack() {
                  Column() {
                    LoadingProgress()
                      .width(40)
                      .height(40)
                      .margin({ bottom: 12 })
                    
                    Text('加载轮播图中...')
                      .fontSize(14)
                      .fontColor('#FFFFFF')
                  }
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                }
                .width('100%')
                .height('100%')
                .backgroundColor('#367cfc')
              } else {
                // 轮播图
                Swiper(this.swiperController) {
                  ForEach(this.bannerList, (item: BannerItem) => {
                    // 判断是否为网络图片（包含http/https）还是本地资源
                    if (item.image.startsWith('http://') || item.image.startsWith('https://')) {
                      // 网络图片
                      Image(item.image)
                        .width('100%')
                        .height('100%')
                        .objectFit(ImageFit.Cover)
                        .alt($rawfile('index_banner.png')) // 加载失败时的备用图片
                    } else {
                      // 本地资源图片
                      Image($rawfile(item.image))
                        .width('100%')
                        .height('100%')
                        .objectFit(ImageFit.Cover)
                    }
                  })
                }
                .width('100%')
                .height('100%')
                .autoPlay(true) // 自动播放
                .interval(this.bannerInterval) // 播放间隔
                .indicator(false) // 不显示默认指示器
                .loop(true) // 循环播放
                .curve(Curve.Linear) // 线性过渡效果
                .onChange((index: number) => {
                  this.currentBannerIndex = index;
                })
              }
            }
            .width('100%')
            .height('100%')
            .borderRadius({ bottomLeft: 46, bottomRight: 46 }) // 使用固定像素的圆角
            .clip(true) // 确保内容被裁剪到圆角内

            // 自定义指示器 - 只在非加载状态且有轮播图数据时显示
            if (!this.bannerLoading && this.bannerList.length > 1) {
              Row() {
                ForEach(this.bannerList, (item: BannerItem, index: number) => {
                  Circle({ width: 8, height: 8 })
                    .fill(this.currentBannerIndex === index ? '#FFFFFF' : 'rgba(255, 255, 255, 0.5)')
                    .margin({ right: index < this.bannerList.length - 1 ? 8 : 0 })
                })
              }
              .position({ x: '50%', y: '90%' })
              .translate({ x: '-50%' })
              .zIndex(1) // 确保指示器显示在最上层
            }
          }
          .width('100%') // 修改为100%宽度
          .height(180)
          .margin({ top: 0, bottom: 20 }) // 移除顶部边距

          // 功能导航模块
          Row() {
            ForEach(this.navItems, (item: NavItem) => {
              Column() {
                // 图标容器 - 使用颜色区分不同图标
                Stack() {
                  // 图标
                  Image($rawfile(item.icon))
                    .width(41)
                    .height(41)
                    .objectFit(ImageFit.Contain)
                }
                .margin({ bottom: 8 })

                // 导航项标题
                Text(item.title)
                  .fontSize(14)
                  .fontColor('#333333')
                  .textAlign(TextAlign.Center)
              }
              .alignItems(HorizontalAlign.Center)
              .onClick(() => this.onNavItemClick(item.id))
            })
          }
          .width('90%')
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ bottom: 20 })

          // 功能导航下方的图片
          Stack({ alignContent: Alignment.Center }) {
            Image($rawfile('Frame 1890176994.png'))
              .width('98%')
              .objectFit(ImageFit.Contain)// 确保图片完整显示
              .borderRadius(12)
          }
          .width('100%')
          .padding({ left: 10, right: 10 })
          .margin({ bottom: 20 })
          .onClick(() => {
            // 点击图片跳转到错题集页面
            router.pushUrl({
              url: 'pages/ErrorCollection'
            }).catch((error: RouterError) => {
              console.error(`导航到错题集页面失败: ${error.message}`);
            });
          })

          // 选项卡区域 - 可水平滑动
          Scroll() {
            if (this.loading) {
              // 显示加载状态
              Row() {
                LoadingProgress()
                  .width(20)
                  .height(20)
                  .margin({ right: 8 })

                Text('加载科目中...')
                  .fontSize(14)
                  .fontColor('#666666')
              }
              .padding({ left: 15 })
            } else {
              Row() {
                ForEach(this.tabs, (tab: TabItem, index: number) => {
                  Column() {
                    Text(tab.name)
                      .fontSize(tab.active ? 16 : 15)
                      .fontWeight(tab.active ? FontWeight.Bold : FontWeight.Normal)
                      .fontColor(tab.active ? '#333333' : '#666666')
                    if (tab.active) {
                      Image($rawfile('select_line.png'))
                        .width(20)
                        .height(3)
                        .margin({ top: 4 })
                    }
                  }
                  .margin({ right: index === this.tabs.length - 1 ? 15 : 25 }) // 最后一个项目右边距
                  .alignItems(HorizontalAlign.Center)
                  .onClick(() => this.selectTab(index))
                })
              }
              .padding({ left: 15 })
            }
          }
          .scrollable(ScrollDirection.Horizontal) // 设置为水平滑动
          .scrollBar(BarState.Off) // 隐藏滚动条
          .edgeEffect(EdgeEffect.Spring) // 添加弹性效果
          .width('100%')
          .height(50)

          // 试卷列表区域
          if (this.papersLoading) {
            // 试卷加载状态
            Column() {
              LoadingProgress()
                .width(40)
                .height(40)
                .margin({ bottom: 12 })

              Text('加载试卷中...')
                .fontSize(14)
                .fontColor('#666666')
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .height(200)
          } else {
            Grid() {
              ForEach(this.papers, (paper: PaperItem) => {
                GridItem() {
                  Column() {
                    // 试卷卡片
                    Column() {
                      // 卡片内容
                      Column() {
                        Text(paper.title)
                          .fontSize(16)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#FFFFFF')
                          .margin({ bottom: 6 })

                        Text(paper.subtitle)
                          .fontSize(18)
                          .fontWeight(FontWeight.Bold)
                          .fontColor('#FFFFFF')
                          .maxLines(2)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                      }
                      .alignItems(HorizontalAlign.Start)
                      .width('100%')
                      .borderRadius(10)
                      .padding(16)
                    }
                    .width('100%')
                    .height(120)
                    .backgroundColor(paper.background)
                    .borderRadius(10)

                    // 卡片详情
                    Column() {
                      // 标题
                      Text(paper.subtitle)
                        .fontSize(16)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#333333')
                        .width('100%')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ top: 8, bottom: 8 })
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Start)
                    .backgroundColor('#FFFFFF')
                    .borderRadius(15)
                    .padding({ left: 4, right: 4, bottom: 12 })
                  }
                  .width('100%')
                  .backgroundColor('#FFFFFF')
                  .borderRadius(15)
                  .onClick(() => {
                    // 跳转到试卷详情页面
                    router.pushUrl({
                      url: 'pages/ExamDetail',
                      params: {
                        examId: paper.id
                      }
                    }).catch((error: RouterError) => {
                      console.error(`导航到试卷详情页面失败: ${error.message}`);
                    });
                  })
                }
              })
            }
            .columnsTemplate('1fr 1fr') // 两列网格
            .columnsGap(16) // 列间距
            .rowsGap(16) // 行间距
            .padding(16) // 内边距
            .margin({ bottom: 10 }) // 减少底部边距

            // 加载更多状态显示
            if (this.loadingMore) {
              Column() {
                LoadingProgress()
                  .width(24)
                  .height(24)
                  .margin({ bottom: 8 })

                Text('加载更多中...')
                  .fontSize(14)
                  .fontColor('#666666')
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
              .padding({ top: 10, bottom: 20 })
            } else if (!this.hasMore && this.papers.length > 0) {
              // 没有更多数据时的提示
              Column() {
                Text('没有更多试卷了')
                  .fontSize(14)
                  .fontColor('#999999')
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
              .padding({ top: 10, bottom: 20 })
            } else {
              // 留出底部空间
              Column()
                .height(20)
            }
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center) // 内容水平居中
      }
      .width('100%')
      .layoutWeight(1) // Scroll占据剩余空间
      .scrollBar(BarState.Off) // 隐藏滚动条
      .edgeEffect(EdgeEffect.Spring) // 添加弹性效果
      .margin({ bottom: 60 }) // 为底部导航栏留出空间
      .onReachEnd(() => {
        // 滚动到底部时触发加载更多
        console.log('滚动到底部，准备加载更多');
        this.loadMorePapers();
      })

      // 添加底部导航栏
      Tarbar({ selectedIndex: 0 })
        .width('100%')
        .position({ x: 0, y: '100%' })
        .translate({ y: '-100%' })
        .zIndex(999) // 确保导航栏在最上层
    }
    .width('100%')
    .height('100%')
  }
}