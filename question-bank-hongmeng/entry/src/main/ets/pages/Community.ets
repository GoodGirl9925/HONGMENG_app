import { Tarbar } from './tarbar';
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import { promptAction } from '@kit.ArkUI';

// 定义帖子项接口
interface PostItem {
  postId: number,
  postSubject: number,
  postTitle: string,
  postContent: string,
  postStatus: number,
  postAudit: string | null,
  auditBy: string | null,
  postFav: number,
  postCommit: number,
  createId: string | null,
  createTime: string | null,
  isDel: number,
  imageUrl: string | null // 添加图片URL字段
}

// 定义帖子列表接口
interface Response {
  code: number;
  data?: object;
  msg: string
}

// 定义评论列表数据接口
interface CommentItem {
  commitId: number // 评论ID
  postId: number // 帖子ID
  commitContent: string // 评论内容
  createTime: string // 创建时间
  createBy: string // 评论人
  sourceType: number // 来源类型
  commitFav: number // 点赞数
}

// 定义分页参数接口
interface PageParams {
  currentPage: number;
  pageSize: number;
  sortBy: number;
}

// 定义分页响应数据接口
interface PageResponse<T> {
  records: T[];
  total: number;
  size: number;
  current: number;
  pages: number;
}

// 定义接口响应格式
interface ApiResponse<T> {
  code: number;
  msg: string;
  data: T;
}

// 定义评论查询参数接口
interface CommentQueryParams {
  currentPage: number;
  pageSize: number;
  postId: number;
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

// 定义请求参数类
class RequestParams implements PageParams {
  currentPage: number;
  pageSize: number;
  sortBy: number;

  constructor(currentPage: number, pageSize: number, sortBy: number) {
    this.currentPage = currentPage;
    this.pageSize = pageSize;
    this.sortBy = sortBy
  }
}

// 定义评论请求参数接口
class CommitParams {
  commitContent: string
  postId: number

  constructor(content: string, postId: number) {
    this.commitContent = content
    this.postId = postId
  }
}

// 定义评论响应数据接口
interface CommitResponse {
  commitId: number // 评论ID
  postId: number // 帖子ID
  commitContent: string // 评论内容
  createTime: string // 创建时间
}

@Entry
@Component
struct Community {
  @State currentTab: number = 0;
  // 获取状态栏高度（根据设备可能有所不同，这里使用默认值）
  @State statusBarHeight: number = 24;
  // 记录每个帖子评论区的展开状态
  @State commentExpandStates: Map<number, boolean> = new Map();
  // 添加评论弹窗相关状态
  @State isCommentDialogOpen: boolean = false; // 控制评论弹窗显示/隐藏
  @State currentPostId: number = 0; // 当前选中的帖子ID
  @State commentContent: string = ''; // 评论内容
  // 添加图片预览相关状态
  @State isImagePreviewOpen: boolean = false; // 控制图片预览弹窗显示/隐藏
  @State previewImageUrl: string = ''; // 当前预览的图片URL
  // 分页参数 (sortBy: 1-最新 2-最热)
  @State pageParams: PageParams = {
    currentPage: 1,
    pageSize: 10,
    sortBy: 1  // 默认按最新排序
  }
  // 分页信息
  @State total: number = 0;
  @State pages: number = 0;
  // 加载状态
  @State loading: boolean = false;
  @State loadingMore: boolean = false; // 加载更多状态
  @State hasMore: boolean = true; // 是否还有更多数据
  // 帖子数据
  @State posts: Array<PostItem> = []
  // 评论列表数据
  @State commentsMap: Record<number, CommentItem[]> = {};
  // 轮播图数据
  @State imageList: Array<ImageItem> = [];

  // 轮播图计时器和页面创建时获取状态栏高度
  aboutToAppear() {
    // 在鸿蒙系统中，我们使用固定的状态栏高度
    // 实际开发中可以根据不同设备动态调整
    this.statusBarHeight = 24; // vp单位，大多数设备的状态栏高度

    // 初始化评论展开状态
    this.posts.forEach(post => {
      this.commentExpandStates.set(post.postId, false); // 默认所有评论区都是收起状态
    });

    // 确保页面加载时使用默认排序方式（最新）
    this.pageParams.sortBy = 1;
    this.currentTab = 0;

    // 获取帖子列表数据
    this.getPostList(false);
    // 获取轮播图数据
    this.getImageList();
  }

  // 获取轮播图数据
  async getImageList() {
    try {
      const params: imageParams = {
        advertPage: 2 // 使用2作为社区页面的轮播图标识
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

  // 获取帖子列表数据
  async getPostList(isLoadMore: boolean = false) {
    try {
      // 设置加载状态
      if (isLoadMore) {
        this.loadingMore = true;
      } else {
        this.loading = true;
        this.pageParams.currentPage = 1; // 重置页码
      }

      // 创建请求参数对象
      let params = new RequestParams(this.pageParams.currentPage, this.pageParams.pageSize, this.pageParams.sortBy);

      console.info(`获取帖子列表 - 页码: ${this.pageParams.currentPage}, 排序方式: ${this.pageParams.sortBy === 1 ?
        '最新' : '最热'}, 加载更多: ${isLoadMore}`);

      // 调用接口获取帖子列表
      const response = await RequestAxios.get<ApiResponse<PageResponse<PostItem>>>('/service/post/list', params);

      // 更新帖子数据和分页信息
      if (response && response.data) {
        if (isLoadMore) {
          // 加载更多时，追加数据
          this.posts = [...this.posts, ...response.data.records];
        } else {
          // 首次加载时，替换数据
          this.posts = response.data.records;
        }

        // 更新分页信息
        this.total = response.data.total;
        this.pages = response.data.pages;
        this.pageParams.currentPage = response.data.current;

        // 检查是否还有更多数据
        this.hasMore = this.posts.length < this.total;

        // 初始化新获取的帖子的评论展开状态
        this.posts.forEach(post => {
          this.commentExpandStates.set(post.postId, false);
        });

        console.log(`帖子列表获取成功: 当前页${this.pageParams.currentPage}, 总数${this.total}, 已加载${this.posts.length}条, 还有更多: ${this.hasMore}`);
      }
    } catch (error) {
      console.error('获取帖子列表失败:', error);
      // 显示错误提示
      promptAction.showToast({
        message: '获取帖子列表失败，请重试',
        duration: 2000
      });
    } finally {
      // 无论成功还是失败，都将加载状态设置为false
      this.loading = false;
      this.loadingMore = false;
    }
  }

  // 加载更多帖子
  async loadMorePosts() {
    // 检查是否正在加载或没有更多数据
    if (this.loadingMore || !this.hasMore || this.loading) {
      return;
    }

    console.log('开始加载更多帖子...');
    this.pageParams.currentPage++;
    await this.getPostList(true);
  }

  pageTransition() {
    PageTransitionEnter({ type: RouteType.None, duration: 0 })
    PageTransitionExit({ type: RouteType.None, duration: 0 })
  }

  // 获取帖子评论列表
  async getPostComments(postId: number) {
    try {
      // 创建查询参数
      const params: CommentQueryParams = {
        currentPage: 1,
        pageSize: 3, // 只获取3条评论
        postId: postId
      }

      const response =
        await RequestAxios.get<ApiResponse<PageResponse<CommentItem>>>(`/service/post/commit/list`, params);

      if (response && response.code === 200) {
        // 更新评论列表，只取前3条数据
        this.commentsMap[postId] = response.data.records || [];
      } else {
        console.error('获取评论列表失败:', response?.msg);
      }
    } catch (error) {
      console.error('获取评论列表异常:', error);
    }
  }

  // 切换评论区展开状态
  async toggleCommentExpand(postId: number) {
    let currentState = this.commentExpandStates.get(postId) || false;
    let newState = !currentState;
    this.commentExpandStates.set(postId, newState);

    // 如果是展开评论区，则获取评论列表
    if (newState) {
      await this.getPostComments(postId);
    }
  }

  // 打开评论弹窗
  openCommentDialog(postId: number) {
    this.currentPostId = postId;
    this.commentContent = '';
    this.isCommentDialogOpen = true;
  }

  // 提交评论
  async submitComment() {
    if (this.commentContent.trim() === '') {
      promptAction.showToast({ message: '请输入评论内容' })
      return
    }

    try {
      // 创建评论参数
      const params = new CommitParams(this.commentContent.trim(), this.currentPostId)

      // 调用评论接口
      const response = await RequestAxios.post<ApiResponse<CommitResponse>>('/service/post/commit', params)

      if (response && response.code === 200) {
        // 评论成功
        promptAction.showToast({ message: '评论成功' })

        // 查找当前帖子并更新评论数
        const postIndex = this.posts.findIndex(post => post.postId === this.currentPostId)
        if (postIndex !== -1) {
          // 增加评论数量
          this.posts[postIndex].postCommit += 1

          // 确保评论区展开显示
          this.commentExpandStates.set(this.currentPostId, true)
        }

        // 重置并关闭弹窗
        this.commentContent = ''
        this.isCommentDialogOpen = false
      } else {
        // 评论失败
        promptAction.showToast({ message: response?.msg || '评论失败' })
      }
    } catch (error) {
      console.error('提交评论失败:', error)
      promptAction.showToast({ message: '评论失败，请稍后重试' })
    }
  }

  // 格式化日期为 "yyyy-MM-dd HH:mm:ss" 格式
  formatDate(dateStr: string): string {
    // 处理接口返回的时间格式 "2025-05-19T02:33:52.000+00:00"
    const date = new Date(dateStr);
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    const hours = String(date.getHours()).padStart(2, '0');
    const minutes = String(date.getMinutes()).padStart(2, '0');
    const seconds = String(date.getSeconds()).padStart(2, '0');

    return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`;
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景颜色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#fafafa')

      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(600)// 只在顶部显示一部分
        .position({ x: 0, y: 0 })

      // 内容区域
      Column() {
        // 页面标题 - 透明背景
        Text('社区')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 15, bottom: 15 })
          .fontColor('#FFFFFF') // 白色文字，更好地显示在背景图上

        // 社区Banner
        Stack({ alignContent: Alignment.BottomStart }) {
          // 使用API返回的轮播图
          if (this.imageList.length > 0) {
            Image(this.imageList[0].advertImage)
              .width('94%')
              .objectFit(ImageFit.Contain)
              .borderRadius(15)
              .onClick(() => {
                // 如果需要处理点击事件，可以根据 advertPage 进行相应处理
                console.info('图片位置:', this.imageList[0].advertPage);
              })
          } else {
            Image($rawfile('Frame_14200756081.png'))
              .width('94%')
              .objectFit(ImageFit.Contain)
              .borderRadius(15)
          }
        }
        .width('100%')
        .height(120)
        .margin({ bottom: 0 })
        .alignContent(Alignment.Center)

        // 帖子分类选项卡
        Row() {
          Column() {
            Text('最新')
              .fontSize(16)
              .fontWeight(this.currentTab === 0 ? FontWeight.Bold : FontWeight.Normal)
              .fontColor(this.currentTab === 0 ? '#333333' : '#666666')

            // 添加选中指示线
            if (this.currentTab === 0) {
              Image($rawfile('select_line.png'))
                .width(20)
                .height(3)
                .margin({ top: 4 })
            }
          }
          .alignItems(HorizontalAlign.Center)
          .margin({ right: '20vp' }) // 使用vp单位适配鸿蒙
          .onClick(() => {
            this.currentTab = 0
            // 设置排序方式为"最新"(1)
            this.pageParams.sortBy = 1
            // 重置页码和加载更多状态
            this.pageParams.currentPage = 1
            this.hasMore = true
            // 重新获取数据
            this.getPostList(false)
          })

          Column() {
            Text('最热')
              .fontSize(16)
              .fontWeight(this.currentTab === 1 ? FontWeight.Bold : FontWeight.Normal)
              .fontColor(this.currentTab === 1 ? '#333333' : '#666666')

            // 添加选中指示线
            if (this.currentTab === 1) {
              Image($rawfile('select_line.png'))
                .width(20)
                .height(3)
                .margin({ top: 4 })
            }
          }
          .alignItems(HorizontalAlign.Center)
          .onClick(() => {
            this.currentTab = 1
            // 设置排序方式为"最热"(2)
            this.pageParams.sortBy = 2
            // 重置页码和加载更多状态
            this.pageParams.currentPage = 1
            this.hasMore = true
            // 重新获取数据
            this.getPostList(false)
          })
        }
        .width('94%')
        .justifyContent(FlexAlign.Start)
        .padding(10)
        .margin({ bottom: 10 })
        .backgroundColor('transparent') // 透明背景

        // 帖子列表
        Stack() {
          Scroll() {
            Column() {
              ForEach(this.posts, (post: PostItem) => {
                Column() {
                  // 帖子标签和标题
                  Row() {
                    Text(post.postSubject === 0 ? '求助' : '分享')
                      .fontSize(12)
                      .fontColor('#FFA500')
                      .backgroundColor('#FFF2E5')
                      .borderRadius(4)
                      .padding({
                        left: 5,
                        right: 5,
                        top: 2,
                        bottom: 2
                      })
                      .margin({ right: 10 })

                    Text(post.postTitle)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)
                  .margin({ bottom: 8 })

                  // 帖子内容
                  Text(post.postContent)
                    .fontSize(14)
                    .fontColor('#666666')
                    .width('100%')
                    .maxLines(3)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ bottom: 10 })

                  // 帖子图片 - 如果有图片则显示
                  if (post.imageUrl) {
                    Row() {
                      Image(post.imageUrl)
                        .width(100)
                        .height(100)
                        .objectFit(ImageFit.Cover)
                        .borderRadius(8)
                        .margin({ bottom: 10 })
                        .onClick(() => {
                          if (post.imageUrl) {
                            this.previewImageUrl = post.imageUrl;
                            this.isImagePreviewOpen = true;
                          }
                        })
                    }
                    .width('100%')
                  }

                  // 底部评论信息和评论区
                  Column() {
                    // 收起/展开评论标题 - 优化样式
                    Row() {
                      // 查看/收起评论文本和箭头 - 添加圆角背景
                      Row() {
                        Text(this.commentExpandStates.get(post.postId) ?? false ? '收起评论' : '查看评论')
                          .fontSize(13)
                          .fontColor('#4e90ff')
                          .fontWeight(FontWeight.Medium)

                        // 添加折叠图标 - 展开时箭头朝上，隐藏时箭头朝下
                        Image($rawfile('right2@2x.png'))
                          .width(12)
                          .height(12)
                          .margin({ left: 6 })
                          .fillColor('#4e90ff')
                          .rotate({ angle: this.commentExpandStates.get(post.postId) ?? false ? 180 : 360 })
                      }
                      .alignItems(VerticalAlign.Center)
                      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .backgroundColor('#f0f7ff')
                      .borderRadius(16)
                      .onClick(() => this.toggleCommentExpand(post.postId))

                      // 评论数量与图标 - 优化样式
                      Row() {
                        // 添加评论图标在左侧
                        Image($rawfile('Frame.png'))
                          .width(16)
                          .height(16)
                          .margin({ right: 6 })
                          .fillColor('#4e90ff')

                        Text(`${post.postCommit}`)
                          .fontSize(13)
                          .fontColor('#4e90ff')
                          .fontWeight(FontWeight.Medium)
                      }
                      .alignItems(VerticalAlign.Center)
                      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .backgroundColor('#f0f7ff')
                      .borderRadius(16)
                      .onClick(() => this.openCommentDialog(post.postId))
                    }
                    .width('100%')
                    .justifyContent(FlexAlign.SpaceBetween)
                    .margin({ top: 8 })

                    // 评论列表区域 - 只在展开状态下显示
                    if (this.commentExpandStates.get(post.postId) ?? false) {
                      Column() {
                        // 显示评论列表
                        if (this.commentsMap[post.postId]?.length > 0) {
                          ForEach(this.commentsMap[post.postId], (comment: CommentItem, index: number) => {
                            Column() {
                              Row() {
                                // 用户头像 - 优化样式
                                Image($rawfile('Ellipse 1575.png'))
                                  .width(40)
                                  .height(40)
                                  .borderRadius(20)
                                  .backgroundColor('#e8f4ff')
                                  .margin({ right: 12 })

                                // 评论内容区域
                                Column() {
                                  // 用户名和时间
                                  Row() {
                                    Text(comment.createBy)
                                      .fontSize(14)
                                      .fontWeight(FontWeight.Medium)
                                      .fontColor('#333333')
                                      .maxLines(1)
                                      .textOverflow({ overflow: TextOverflow.Ellipsis })

                                    Blank()

                                    Text(this.formatDate(comment.createTime))
                                      .fontSize(11)
                                      .fontColor('#999999')
                                  }
                                  .width('100%')
                                  .alignItems(VerticalAlign.Center)
                                  .margin({ bottom: 6 })

                                  // 评论内容 - 优化样式
                                  Text(comment.commitContent)
                                    .fontSize(14)
                                    .fontColor('#555555')
                                    .lineHeight(20)
                                    .width('100%')
                                }
                                .layoutWeight(1)
                                .alignItems(HorizontalAlign.Start)
                              }
                              .width('100%')
                              .alignItems(VerticalAlign.Top)
                              .padding({ top: 12, bottom: 12, left: 2, right: 2 })

                              // 添加分割线（除了最后一项）
                              if (index < this.commentsMap[post.postId].length - 1) {
                                Divider()
                                  .width('85%')
                                  .height(0.5)
                                  .color('#f0f0f0')
                                  .margin({ left: 52 })
                              }
                            }
                            .width('100%')
                          })
                        } else {
                          // 显示暂无评论的提示 - 优化样式
                          Column() {
                            Image($rawfile('Frame.png'))
                              .width(32)
                              .height(32)
                              .fillColor('#cccccc')
                              .margin({ bottom: 8 })
                              
                            Text('暂无评论，快来抢沙发吧~')
                              .fontSize(13)
                              .fontColor('#999999')
                          }
                          .width('100%')
                          .justifyContent(FlexAlign.Center)
                          .alignItems(HorizontalAlign.Center)
                          .padding({ top: 24, bottom: 24 })
                        }

                        // 添加评论按钮 - 优化样式
                        Row() {
                          Button() {
                            Row() {
                              Image($rawfile('Frame.png'))
                                .width(16)
                                .height(16)
                                .fillColor('#4e90ff')
                                .margin({ right: 6 })
                              
                              Text('写评论...')
                                .fontSize(13)
                                .fontColor('#4e90ff')
                                .fontWeight(FontWeight.Medium)
                            }
                            .alignItems(VerticalAlign.Center)
                          }
                          .backgroundColor('#f0f7ff')
                          .borderRadius(20)
                          .height(40)
                          .padding({ left: 16, right: 16 })
                          .border({ width: 1, color: '#e0f0ff' })
                          .onClick(() => this.openCommentDialog(post.postId))
                        }
                        .width('100%')
                        .justifyContent(FlexAlign.Center)
                        .margin({ top: 16, bottom: 8 })
                      }
                      .width('100%')
                      .margin({ top: 12 })
                      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                      .backgroundColor('#fafbff')
                      .borderRadius(12)
                      .border({ width: 0.5, color: '#e6f0ff' })
                    }
                  }
                  .width('100%')
                }
                .width('100%')
                .padding(15)
                .borderRadius(15)
                .margin({ bottom: 15 })
                .linearGradient({
                  angle: 180, // 从上到下的渐变，角度为180度
                  colors: [
                    ['#cfe6ff', 0.0], // 顶部开始为浅蓝色
                    ['#ffffff', 0.14], // 在14%位置过渡到白色
                    ['#ffffff', 1.0]// 剩余部分保持白色
                  ]
                })

              })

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
              } else if (!this.hasMore && this.posts.length > 0) {
                // 没有更多数据时的提示
                Column() {
                  Text('没有更多帖子了')
                    .fontSize(14)
                    .fontColor('#999999')
                }
                .width('100%')
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .padding({ top: 10, bottom: 20 })
              }

              // 底部间距，避免被底部栏遮盖
              Column()
                .height(80) // 预留底部导航栏和悬浮按钮的空间
            }
            .width('100%')
          }
          .width('94%')
          .height('80%')
          .layoutWeight(1)
          .scrollBar(BarState.Off) // 隐藏滚动条
          .edgeEffect(EdgeEffect.Spring) // 添加弹性效果
          .onScrollEdge((side: Edge) => {
            // 滚动到底部时触发加载更多
            if (side === Edge.Bottom) {
              console.log('滚动到底部，准备加载更多帖子');
              this.loadMorePosts();
            }
          })

          // 加载指示器 - 覆盖在列表上显示
          if (this.loading) {
            Column() {
              LoadingProgress()
                .width(36)
                .height(36)
                .color('#4e90ff')

              Text('加载中...')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ top: 10 })
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .backgroundColor('rgba(255, 255, 255, 0.7)') // 半透明背景
          }
        }
      }
      .width('100%')
      .margin({ bottom: 160 }) // 为底部导航栏留出空间

      // 评论弹窗 - 在Stack最上层显示，只有当isCommentDialogOpen为true时才显示
      if (this.isCommentDialogOpen) {
        // 半透明遮罩层
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.4)')
          .onClick(() => {
            // 点击空白区域关闭弹窗
            this.isCommentDialogOpen = false;
          })

        // 评论弹窗内容
        Column() {
          // 弹窗标题
          Row() {
            Text('发表评论')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')

            // 使用文字替代图标
            Text('×')
              .fontSize(22)
              .fontColor('#666666')
              .onClick(() => {
                this.isCommentDialogOpen = false;
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)
          .padding({
            top: 15,
            bottom: 15,
            left: 20,
            right: 20
          })
          .borderRadius({ topLeft: 16, topRight: 16 })

          // 分割线
          Divider()
            .width('100%')
            .height(1)
            .color('#EEEEEE')

          // 评论输入框 - 支持中文输入的配置
          TextArea({
            text: this.commentContent,
            placeholder: '请输入评论内容...'
          })
            .placeholderColor('#999999')
            .placeholderFont({ size: 15 })
            .width('90%')
            .height(120)
            .fontSize(15)
            .backgroundColor('#F5F5F5')
            .borderRadius(8)
            .padding(10)
            .margin({ top: 15, bottom: 15 })
            .onChange((value: string) => {
              this.commentContent = value;
            })

          // 提交按钮
          Button('发表评论')
            .width('90%')
            .height(40)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .borderRadius(20)
            .backgroundColor('#4e90ff')
            .margin({ bottom: 30 })
            .onClick(() => {
              this.submitComment();
            })
        }
        .width('100%')
        .position({ left: 0, bottom: 60 })
        .backgroundColor('#FFFFFF')
        .borderRadius({ topLeft: 16, topRight: 16 })
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          // 在鸿蒙OS中，返回false来防止事件冒泡
          return false;
        })
      }

      // 图片预览弹窗
      if (this.isImagePreviewOpen) {
        // 半透明遮罩层
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.9)')
          .onClick(() => {
            this.isImagePreviewOpen = false;
          })

        // 预览图片
        Image(this.previewImageUrl)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Contain)
          .onClick(() => {
            this.isImagePreviewOpen = false;
          })
      }

      // 添加底部导航栏
      Tarbar({ selectedIndex: 1 })
        .width('100%')
        .position({ x: 0, y: '100%' })
        .translate({ y: '-100%' })
        .zIndex(999) // 确保导航栏在最上层
 
      // 添加发布帖子的悬浮按钮
      Column() {
        Button({ type: ButtonType.Circle }) {
          // 使用+字符作为图标
          Text('+')
            .fontSize(30)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF') // 白色文字
        }
        .width(56)
        .height(56)
        .backgroundColor('#4e90ff') // 使用蓝色背景
        .shadow({
          radius: 6,
          color: 'rgba(0, 0, 0, 0.2)',
          offsetX: 0,
          offsetY: 2
        }) // 添加阴影效果
        .onClick(() => {
          // 跳转到发布页面
          router.pushUrl({ url: 'pages/PublishPost' })
        })
      }
      .width(60)
      .height(60)
      .justifyContent(FlexAlign.Center)
      .position({ x: '85%', y: '80%' }) // 固定位置
      .translate({ x: -30, y: -30 }) // 基于百分比位置的微调
      .zIndex(998) // 确保按钮在一个较高的层级
    }
    .width('100%')
    .height('100%')
  }
} 