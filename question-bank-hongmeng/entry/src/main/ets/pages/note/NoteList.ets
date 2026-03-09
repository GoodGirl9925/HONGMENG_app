import { Navbar } from '../navbar'
import { Tarbar } from '../tarbar'
import router from '@ohos.router'
import { RequestAxios } from '../../http/axios';

// 定义学科分类接口
interface tabItem {
  id: number,
  name: string
}

interface noteItem {
  noteId: number,
  noteTitle: string,
  noteContent: string,
  subjectId: number,
  subjectName: string,
  createTime: string,
  updateTime: string
}

// 定义轮播图数据接口
interface ImageItem {
  advertTitle: string,
  advertImage: string,
  advertPage: number,
  advertSort: number
}

// 定义分页响应数据接口
interface PageResponse<T> {
  records: T[];
  total: number;
  size: number;
  current: number;
  pages: number;
}

// 定义搜索参数接口
interface SearchParams {
  noteContent: string;
  noteType: number;
}

// 定义笔记列表请求参数接口
interface NoteListParams {
  currentPage: number;
  pageSize: number;
  noteContent: string;
  noteType: number;
}

// 定义API响应接口
interface ApiResponse<T> {
  code: number;
  msg: string;
  data: T;
}

interface imageParams {
  advertPage: number
}

// 定义题目内容项接口
interface ContentItem {
  index: number;
  type: string;
  content: string;
  width?: string;
  height?: string;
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
struct NoteList {
  // 搜索按钮点击状态
  @State isSearchBtnPressed: boolean = false;
  @State searchContent: string = ''; // Add search input state
  //tab切换
  @State currentSubjectIndex: number = 0;
  @State subjects: Array<tabItem> = [
    { id: 0, name: '全部' },
    { id: 1, name: '自定义笔记' },
    { id: 2, name: '错题笔记' },
  ]
  @State notes: Array<noteItem> = [];
  @State total: number = 0;
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State loading: boolean = false;
  @State imageList: Array<ImageItem> = []; // 添加轮播图数据状态

  // 删除笔记
  async deleteNote(noteId: number) {
    try {
      const response = await RequestAxios.delete<ApiResponse<null>>(`/service/note/${noteId}`);
      if (response && response.code === 200) {
        // 删除成功后刷新列表
        this.getNoteList();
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
      console.error('删除笔记失败:', error);
    }
  }

  onPageShow() {
    this.getNoteList();
    this.getImageList(); // 获取轮播图数据
  }

  // 获取笔记列表
  async getNoteList() {
    if (this.loading) {
      return;
    }

    this.loading = true;
    try {
      const params: NoteListParams = {
        currentPage: this.currentPage,
        pageSize: this.pageSize,
        noteContent: this.searchContent,
        noteType: this.currentSubjectIndex + 1
      };

      const response = await RequestAxios.post<ApiResponse<PageResponse<noteItem>>>('/service/note/list', params);

      if (response && response.code === 200) {
        this.notes = response.data.records;
        this.total = response.data.total;
      }
    } catch (error) {
      console.error('获取笔记列表失败:', error);
    } finally {
      this.loading = false;
    }
  }

  // 获取轮播图数据
  async getImageList() {
    try {
      const params: imageParams = {
        advertPage: 4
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

  // 执行搜索操作
  search(): void {
    this.currentPage = 1; // Reset to first page when searching
    this.getNoteList();
  }

  // 选择学科分类
  selectSubject(index: number): void {
    this.currentSubjectIndex = index;
    this.currentPage = 1; // Reset to first page when changing tab
    this.getNoteList(); // Refresh list with new noteType
  }

  // 解析笔记内容JSON字符串
  parseNoteContent(noteContent: string): ContentItem[] {
    console.info('正在解析笔记内容:', noteContent);
    
    // 为了测试混合内容渲染，先创建一个测试用例
    if (noteContent && noteContent.includes('测试')) {
      console.info('使用测试混合内容');
      return [
        {
          index: 1,
          type: 'text',
          content: '这是一段测试文本内容'
        },
        {
          index: 2,
          type: 'gap',
          content: '填空项'
        },
        {
          index: 3,
          type: 'text',
          content: '后续文本内容'
        }
      ];
    }
    
    try {
      if (noteContent) {
        // 尝试解析JSON格式
        const parsed = JSON.parse(noteContent) as ContentItem[];
        console.info('JSON解析成功:', JSON.stringify(parsed));
        return parsed;
      }
    } catch (error) {
      console.info('JSON解析失败，作为纯文本处理:', error);
      // 如果解析失败，将内容作为纯文本处理
      return [{
        index: 1,
        type: 'text',
        content: noteContent || ''
      }];
    }
    return [{
      index: 1,
      type: 'text',
      content: ''
    }];
  }

  // 生成填空项文本（下划线）
  generateGapText(content: string): string {
    // 根据内容长度生成对应数量的下划线
    const length = content ? Math.max(content.length, 4) : 8;
    return '_'.repeat(length);
  }

  // 打开图片预览
  openImagePreview(imageUrl: string): void {
    // 这里可以实现图片预览功能
    console.info('预览图片:', imageUrl);
  }

  jumpFn(index: number): void {
    if (index === 1) { //错题本
      router.pushUrl({
        url: 'pages/ErrorCollection'
      })
    } else if (index === 2) { //日程计划
      router.pushUrl({
        url: 'pages/note/SchedulePlan'
      })
    }
  }

  pageTransition() {
    PageTransitionEnter({ type: RouteType.None, duration: 0 })
    PageTransitionExit({ type: RouteType.None, duration: 0 })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Navbar({
        title: '笔记',
        showBack: false,
        bColor: 'rgba(255,255,255,0)',
        textColor: '#ffffff',
        showRightIcon: true,
        rightIcon: '/img/bjAdd.png'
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

      // 主要内容区域
      Column() {
        // 顶部区域
        Column() {
          // 搜索框
        /*   Row() {
            // 搜索图标和输入区域
            Row() {
              Image($rawfile('search_icon.png'))
                .width(20)
                .height(20)
                .margin({ right: 10 })
                .fillColor('#999999')

              TextInput({ placeholder: '搜索题目/关键词', text: this.searchContent })
                .fontSize(14)
                .fontColor('#333333')
                .backgroundColor('transparent')
                .width('100%')
                .height('100%')
                .onChange((value: string) => {
                  this.searchContent = value;
                })
            }
            .layoutWeight(1)
            .height('100%')
            .alignItems(VerticalAlign.Center)

            // 搜索按钮
            Button('搜索')
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor(this.isSearchBtnPressed ? '#3968C9' : '#447DE6')
              .width(60)
              .height(32)
              .borderRadius(16)
              .stateEffect(true)
              .onTouch((event) => {
                if (event.type === TouchType.Down) {
                  this.isSearchBtnPressed = true;
                } else if (event.type === TouchType.Up) {
                  this.isSearchBtnPressed = false;
                  this.search();
                }
              })
          }
          .width('94%')
          .height(34)
          .backgroundColor('#FFFFFF')
          .borderRadius(20)
          .padding({ left: 15, right: 2 })
          .margin({ top: 56, bottom: 15 })
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.SpaceBetween) */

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
              Image('/img/bjLb.png')
                .width('100%')
                .borderRadius(15)
            }
          }
          .width('94%')
          .height(120)
          .margin({ bottom: 15 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .margin({top:60})
        // 错题本 工程计划
        Row() {
          // 错题本卡片
          Stack() {
            Image('/img/ctbBack.png')
              .width('100%')
              .height('100%')
              .borderRadius(16)


            Column() {
              Text('错题本')
                .fontSize(12)
                .fontColor('#fff')
                .backgroundColor('#FF7F2A')
                .borderRadius(4)
                .padding({
                  left: 8,
                  right: 8,
                  top: 4,
                  bottom: 4
                })
                .margin({ bottom: 16 })

              Text('错题终结，高分护航')
                .fontSize(15)
                .fontColor('#FF7F2A')
                .fontWeight(FontWeight.Bold)
                .margin({ bottom: 10 })

              Text('立刻查看 >')
                .fontSize(13)
                .fontColor('#999')
                .margin({ bottom: 10 })
            }
            .margin({ left: -10, top: 0 })
            .alignItems(HorizontalAlign.Start)
          }
          .width('48%')
          .height(120)
          .margin({ right: 8 })
          .onClick(() => {
            this.jumpFn(1)
          })

          // 日程计划卡片
          Stack() {
            Image('/img/gcjhBack.png')
              .width('100%')
              .height('100%')
              .borderRadius(16)

            Column() {
              Text('日程计划')
                .fontSize(12)
                .fontColor('#fff')
                .backgroundColor('#3A8BFF')
                .borderRadius(4)
                .padding({
                  left: 8,
                  right: 8,
                  top: 4,
                  bottom: 4
                })
                .margin({ bottom: 16 })

              Text('每日积累与正向反馈')
                .fontSize(15)
                .fontColor('#3A8BFF')
                .fontWeight(FontWeight.Bold)
                .margin({ bottom: 10 })

              Text('立刻查看 >')
                .fontSize(13)
                .fontColor('#999')
                .margin({ bottom: 10 })
            }
            .margin({ left: -10, top: 0 })
            .alignItems(HorizontalAlign.Start)
          }
          .width('48%')
          .height(120)
          .margin({ left: 8 })
          .onClick(() => {
            this.jumpFn(2)
          })
        }
        .width('94%')

        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

        // Tab模块
        Row() {
          Scroll() {
            Row() {
              ForEach(this.subjects, (subject: tabItem, index: number) => {
                Column() {
                  Text(subject.name)
                    .fontSize(this.currentSubjectIndex === index ? 16 : 15)
                    .fontWeight(this.currentSubjectIndex === index ? FontWeight.Bold : FontWeight.Normal)
                    .fontColor(this.currentSubjectIndex === index ? '#333333' : '#666666')
                    .margin({ bottom: 5 })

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
            .width('80%')
            .height(50)
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)

          // Row() {
          //   Text('查看全部')
          //     .fontSize(12)
          //     .fontColor('#666666')
          //   Image('/img/right.png')
          //     .width(15)
          //     .height(15)
          //     .margin({ left: 2 })
          // }
          // .margin({ bottom: 6 })
        }
        .width('100%')

        // 笔记列表模块 - 可滚动区域
        Scroll() {
          Column() {
            if (this.loading) {
              Row() {
                LoadingProgress()
                  .width(24)
                  .height(24)
                  .margin({ right: 8 })
                Text('加载中...')
                  .fontSize(14)
                  .fontColor('#666666')
              }
              .width('100%')
              .height(100)
              .justifyContent(FlexAlign.Center)
              .alignItems(VerticalAlign.Center)
            } else if (this.notes.length === 0) {
              Column() {
                Image('/img/empty.png')
                  .width(120)
                  .height(120)
                  .margin({ bottom: 16 })
                Text('暂无笔记')
                  .fontSize(16)
                  .fontColor('#999999')
              }
              .width('100%')
              .height(200)
              .justifyContent(FlexAlign.Start)
              .alignItems(HorizontalAlign.Center)
              .margin({ top: 20 })
            } else {
              ForEach(this.notes, (item: noteItem, idx) => {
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
                      .position({ x: 0, y: 0 })
                      .zIndex(2)
                  }
                  .margin({
                    top: 8,
                    bottom: 6,
                    left: 12,
                    right: 12
                  })

                  Row() {
                    Text(item.noteTitle)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333')
                      .margin({ top: 15, left: 12, bottom: 6 })
                  }
                  .width('100%')

                  // 内容（支持文本和图片混合显示）
                  Column() {
                    ForEach(this.parseNoteContent(item.noteContent), (contentItem: ContentItem, index: number) => {

                      if (contentItem.type === 'text') {
                        // 显示文本内容
                        Text(contentItem.content)
                          .fontSize(14)
                          .fontColor('#666')
                          .lineHeight(20)
                          .width('100%')
                          .maxLines(2)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                          .margin({ bottom: 2 })
                      } else if (contentItem.type === 'image') {
                        // 显示图片内容
                        Image(contentItem.content)
                          .width(contentItem.width ? contentItem.width : '100%')
                          .height(contentItem.height ? contentItem.height : 80)
                          .objectFit(ImageFit.Cover)
                          .backgroundColor('#F8F9FA')
                          .borderRadius(6)
                          .margin({ bottom: 4 })
                          .alt('笔记图片')
                          .border({ width: 1, color: '#E8E8E8' })
                          .onComplete(() => {
                            console.log('笔记图片加载成功');
                          })
                          .onError(() => {
                            console.error('笔记图片加载失败');
                          })
                          .onClick(() => {
                            // 点击图片时打开预览
                            this.openImagePreview(contentItem.content);
                          })
                      } else if (contentItem.type === 'gap') {
                        // 显示填空项（下划线）
                        Text(this.generateGapText(contentItem.content))
                          .fontSize(14)
                          .fontColor('#999')
                          .fontWeight(FontWeight.Medium)
                          .lineHeight(20)
                          .textAlign(TextAlign.Center)
                          .backgroundColor('#F5F5F5')
                          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                          .borderRadius(4)
                          .margin({ bottom: 2 })
                      }
                    })
                  }
                  .width('100%')
                  .margin({ left: 12, right: 12, bottom: 12 })
                  .alignItems(HorizontalAlign.Start)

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
                            message: '确定要删除这条笔记吗？',
                            primaryButton: {
                              value: '取消',
                              action: () => {
                                console.info('取消删除');
                              }
                            },
                            secondaryButton: {
                              value: '确定',
                              action: () => {
                                this.deleteNote(item.noteId);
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
                            url: 'pages/note/AddNote',
                            params: {
                              noteId: item.noteId || ''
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

                    // 查看按钮
                    Row() {
                      Button('查看')
                        .fontSize(14)
                        .fontColor('#2F77FB')
                        .backgroundColor('#F2F6FF')
                        .width(60)
                        .height(28)
                        .borderRadius(14)
                        .onClick(() => {
                          router.pushUrl({
                            url: 'pages/note/NoteDetail',
                            params: {
                              noteId: item.noteId || 0
                            }
                          })
                        })
                    }
                    .margin({ left: 12, right: 12, bottom: 8 })
                  }
                  .width('94%')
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
                .margin({ bottom: 16 })
                .shadow({
                  radius: 8,
                  color: '#E5E5E5',
                  offsetX: 0,
                  offsetY: 2
                })
                .width('94%')
                .onClick(() => {
                  // 点击整个笔记卡片跳转到详情页面
                  router.pushUrl({
                    url: 'pages/note/NoteDetail',
                    params: {
                      noteId: item.noteId || 0
                    }
                  }).catch((error: Error) => {
                    console.error('跳转笔记详情页面失败:', error.message);
                   
                  });
                })

              })
            }
          }
          .justifyContent(FlexAlign.Start)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .height(300) // 设置滚动区域高度
        .align(Alignment.Top) // 设置Scroll内容从顶部开始对齐且水平居中
        .scrollBar(BarState.Off) // 隐藏滚动条
        .edgeEffect(EdgeEffect.Spring) // 添加弹性滚动效果
      }
      .width('100%')

      // 悬浮添加按钮
      Image('/img/addNote.png') 
        .width(65)
        .height(65)
        .position({ x: '82%', y: '75%' })
        .zIndex(999)
        .onClick(() => {
          router.pushUrl({
            url: 'pages/note/AddNote'
          })
        })

      // 添加底部导航栏
      Tarbar({ selectedIndex: 3 })
        .width('100%')
        .position({ x: 0, y: '100%' })
        .translate({ y: '-100%' })
        .zIndex(999)
    }
  }
}