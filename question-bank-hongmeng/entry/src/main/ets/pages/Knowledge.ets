// 定义知识点接口
import router from '@ohos.router';
import { Tarbar } from './tarbar';
import { RequestAxios } from '../http/axios';

// 定义章节接口
interface ChapterItem {
  id: number,
  subjectId: number,
  subjectName: string,
  chapterName: string,
  chapterOrder: number
}

// 定义学科分类接口
interface SubjectItem {
  subjectId: number,
  subjectName: string
}

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

// 定义API请求参数接口
interface ChapterListParams {
  subjectId: number;
}

// 定义学习方法接口
interface MethodItem {
  id: number,
  title: string,
  icon: string,
  color: string
}

// 定义轮播图数据接口
interface ImageItem {
  advertTitle: string,
  advertImage: string,
  advertPage: number,
  advertSort: number
}

interface imageParams {
  advertPage: number
}

@Entry
@Component
struct Knowledge {
  // 状态栏高度
  @State statusBarHeight: number = 24;
  // 当前选中的学科索引
  @State currentSubjectIndex: number = 0;
  // 学科分类数据
  @State subjects: Array<SubjectItem> = [];
  // 学习方法数据
  @State methods: Array<MethodItem> = [
    {
      id: 1,
      title: '单词朗读',
      icon: 'knowle01.png',
      color: '#4285F4'
    },
    {
      id: 2,
      title: '做题理解',
      icon: 'knowle02.png',
      color: '#F9AB47'
    },
    {
      id: 3,
      title: '复习背诵',
      icon: 'knowle03.png',
      color: '#A64FDB'
    },
    {
      id: 4,
      title: '考试经验',
      icon: 'knowle04.png',
      color: '#34A853'
    }
  ]
  // 知识点数据
  @State knowledgeList: Array<ChapterItem> = []
  // 轮播图数据
  @State imageList: Array<ImageItem> = [];

  // 选择学科分类
  selectSubject(index: number): void {
    this.currentSubjectIndex = index;
    // 根据选中的学科获取对应的知识点列表
    if (this.subjects[index]) {
      this.getKnowledgeList(this.subjects[index].subjectId);
    }
  }

  // 点击学习方法项
  onMethodItemClick(method: MethodItem): void {
    // 处理学习方法点击事件
    console.info(`点击了学习方法: ${method.title}`);
  }

  aboutToAppear() {
    // 获取状态栏高度，实际开发中可以根据设备动态调整
    this.statusBarHeight = 24;
    // 获取学科分类数据
    this.getSubjectList();
    // 获取轮播图数据
    this.getImageList();
  }

  // 获取轮播图数据
  async getImageList() {
    try {
      const params: imageParams = {
        advertPage: 3 // 使用3作为知识点页面的轮播图标识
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

  // 获取学科分类列表
  async getSubjectList() {
    try {
      const response = await RequestAxios.get<ApiResponse<Array<SubjectItem>>>('/subject/list');
      if (response) {
        this.subjects = response.data;
        if (this.subjects.length) {
          this.getKnowledgeList(this.subjects[0].subjectId);
        }
      }
    } catch (error) {
      console.error('获取学科分类失败:', error);
    }
  }

  // 获取知识点列表
  async getKnowledgeList(subjectId: number) {
    try {
      const params: ChapterListParams = { subjectId };
      const response = await RequestAxios.get<ApiResponse<Array<ChapterItem>>>('/service/points/chapterList', params);
     

      if (response) {
        this.knowledgeList = response.data;
      }
    } catch (error) {
      console.error('获取知识点列表失败:', error);
    }
  }

  pageTransition() {
    PageTransitionEnter({ type: RouteType.None, duration: 0 })
    PageTransitionExit({ type: RouteType.None, duration: 0 })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景颜色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#f5f5f5') // 蓝色背景

      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(300)// 只在顶部显示一部分
        .position({ x: 0, y: 0 })

      // 内容区域
      Column() {
        // 顶部区域
        Column() {
          // 标题区域
          Text('知识')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 15, bottom: 15 })
            .fontColor('#FFFFFF') // 白色文字，更好地显示在背景图上

          // 知识点总览图
          Stack({ alignContent: Alignment.Center }) {
            if (this.imageList.length > 0) {
              Image(this.imageList[0].advertImage)
                .width('100%')
                .borderRadius(15)
                .onClick(() => {
                  // 如果需要处理点击事件，可以根据 advertPage 进行相应处理
                  console.info('图片位置:', this.imageList[0].advertPage);
                })
            } else {
              Image($rawfile('Frame_1420075608.png'))
                .width('100%')
                .objectFit(ImageFit.Contain)
                .borderRadius(15)
            }
          }
          .width('94%')
          .height(120)
          .margin({ bottom: 15 })

          // 四大方法技巧全解模块
          Column() {
            // 标题
            Row() {
              Divider()
                .vertical(false)
                .width(4)
                .height(16)
                .backgroundColor('#447DE6')
                .margin({ right: 8 })
                .borderRadius(6)


              Text('四大方法技巧全解')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .margin({ bottom: 12 })
            .padding({ left: 10 })

            // 四大方法图标
            Row() {
              // 单词朗读图标
              Column() {
                Image($rawfile('knowle01.png'))
                  .width(41)
                  .height(41)
                  .margin({ bottom: 8 })

                Text('单词朗读')
                  .fontSize(14)
                  .fontColor('#333333')
                  .textAlign(TextAlign.Center)
              }
              .width('27%')
              .alignItems(HorizontalAlign.Center)
              .onClick(() => {
                this.onMethodItemClick(this.methods[0])
                router.pushUrl({ url: 'pages/WordRecite' });
              })

              // 做题理解图标
              Column() {
                Image($rawfile('knowle02.png'))
                  .width(41)
                  .height(41)
                  .margin({ bottom: 8 })

                Text('做题理解')
                  .fontSize(14)
                  .fontColor('#333333')
                  .textAlign(TextAlign.Center)
              }
              .width('25%')
              .alignItems(HorizontalAlign.Center)
              .onClick(() => {
                this.onMethodItemClick(this.methods[1])
                router.pushUrl({ url: 'pages/UnderstandingProblem' });
              })

              // 复习背诵图标
              Column() {
                Image($rawfile('knowle03.png'))
                  .width(41)
                  .height(41)
                  .margin({ bottom: 8 })

                Text('复习背诵')
                  .fontSize(14)
                  .fontColor('#333333')
                  .textAlign(TextAlign.Center)
              }
              .width('25%')
              .alignItems(HorizontalAlign.Center)
              .onClick(() => {
                // 跳转到复习背诵列表页面
                console.log('跳转到复习背诵')
                this.onMethodItemClick(this.methods[2]);
                router.pushUrl({ url: 'pages/ReviewList' }); // 删除前导斜杠，修复路径问题
              })

              // 考试经验图标
              Column() {
                Image($rawfile('knowle04.png'))
                  .width(41)
                  .height(41)
                  .margin({ bottom: 8 })

                Text('考试记录')
                  .fontSize(14)
                  .fontColor('#333333')
                  .textAlign(TextAlign.Center)
              }
              .width('25%')
              .alignItems(HorizontalAlign.Center)
              .onClick(() => {
                this.onMethodItemClick(this.methods[3]);
                router.pushUrl({ url: 'pages/ExamExperience' });
              })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceAround)
            .padding({ left: 8, right: 8 })
          }
          .width('94%')
          .padding(12)
          .borderRadius(12)
          .margin({ bottom: 15 })
          .linearGradient({
            angle: 180, // 从上到下的渐变，角度为180度
            colors: [
              ['#cce5ff', 0.0], // 顶部开始为浅蓝色
              ['#ffffff', 0.2], // 在10%位置过渡到白色
              ['#ffffff', 1.0]// 剩余部分保持白色
            ]
          })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)

        // 内容卡片
        Column() {
          // 学科分类选项卡
          Column() {
            Scroll() {
              Row() {
                ForEach(this.subjects, (subject: SubjectItem, index: number) => {
                  Column() {
                    Text(subject.subjectName)
                      .fontSize(this.currentSubjectIndex === index ? 16 : 15)
                      .fontWeight(this.currentSubjectIndex === index ? FontWeight.Bold : FontWeight.Normal)
                      .fontColor(this.currentSubjectIndex === index ? '#333333' : '#666666')
                      .margin({ bottom: 5 })

                    // 添加选中指示线 - 使用图片
                    if (this.currentSubjectIndex === index) {
                      Image($rawfile('select_line.png'))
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
              .width('100%')
              .height(50)
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
          }
          .width('100%')

          .margin({ bottom: 0 })

          // 知识点列表
          List() {
            ForEach(this.knowledgeList, (item: ChapterItem) => {
              ListItem() {
                // 新的知识点卡片布局
                Row() {
                  // 左侧图片区域 - 使用Stack将标题叠加在图片上
                  Stack({ alignContent: Alignment.BottomStart }) {
                    // 背景图片
                    Image($rawfile('knowle_list.png'))
                      .width(130)
                      .height(80)
                      .borderRadius(8)
                      .objectFit(ImageFit.Cover)

                    // 标题叠加在图片上
                    Text(item.chapterName)
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#FFFFFF')
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .padding({ left: 8, right: 8, bottom: 6, top: 6 })
                      .backgroundColor('rgba(0, 0, 0, 0.5)') // 半透明黑色背景，增强文字可读性
                      .width('100%')
                      .borderRadius({ bottomLeft: 8, bottomRight: 8 })
                  }
                  .width(130)
                  .height(80)
                  .margin({ right: 12 })

                  // 右侧内容区
                  Column() {
                    // 描述文本（原来的标题移到图片上了，这里显示学科名称）
                    Text(item.subjectName)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')
                      .margin({ bottom: 8 })

                    // 扩展描述内容
                    Text('知识点详细讲解，包含重点难点分析')
                      .fontSize(14)
                      .fontColor('#666666')
                      .maxLines(2)
                      .width('100%')
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ bottom: 8 })

                    // 底部按钮和图标
                    Row() {
                      Image($rawfile('comment_icon.svg'))
                        .width(16)
                        .height(16)
                        .margin({ right: 4 })
                        .fillColor('#999999')

                      Text(`共5节`)
                        .fontSize(12)
                        .fontColor('#999999')

                      Blank()

                      // 渐变色"去学习"按钮
                      Button('去学习')
                        .fontSize(12)
                        .fontColor('#FFFFFF')
                        .height(24)
                        .width(80)
                        .borderRadius(12)
                        .linearGradient({
                          angle: 90,
                          colors: [
                            ['#57a9ff', 0.0],
                            ['#487af1', 1.0]
                          ]
                        })
                        .onClick(() => {
                          router.pushUrl({
                            url: 'pages/KnowDetail',
                            params: {
                              subjectId: item.subjectId,
                              chapterId: item.id
                            }
                          });
                        })
                    }
                    .width('100%')
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .padding(10)
                .borderRadius(15)
                .backgroundColor('#FFFFFF')
                .margin({ bottom: 10 })
              }
            })
          }
          .width('94%')
          .layoutWeight(1)
          .margin({ top: 10, bottom: 80 }) // 添加底部边距50，避免被底部导航栏遮盖
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#F5F5F5')
        .borderRadius({ topLeft: 20, topRight: 20 })
      }
      .width('100%')
      .height('100%')

      // 添加底部导航栏
      Tarbar({ selectedIndex: 2 })
        .width('100%')
        .position({ x: 0, y: '100%' })
        .translate({ y: '-100%' })
        .zIndex(999) // 确保导航栏在最上层
    }
    .width('100%')
    .height('100%')
  }
} 