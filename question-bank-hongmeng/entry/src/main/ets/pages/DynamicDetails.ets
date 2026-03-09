import router from '@ohos.router';
import { RequestAxios } from '../http/axios';


// 定义用户信息接口
interface UserInfo {
  memberNo: string;
  memberLogo: string;
  nickName: string;
  param1: string;
  memberSex: number;
}

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}


// 定义评论查询参数接口
interface CommentQueryParams {
  currentPage: number;
  pageSize: number;
  postId: number;
}



// 定义分页响应数据接口
interface PageResponse<T> {
  records: T[];
  total: number;
  size: number;
  current: number;
  pages: number;
}


// 定义帖子项接口
interface PostType {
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
  isDel: number
}

interface CommentItem {
  commitId: number      // 评论ID
  postId: number       // 帖子ID
  commitContent: string // 评论内容
  createTime: string   // 创建时间
  createBy: string     // 评论人
  sourceType: number   // 来源类型
  commitFav: number    // 点赞数
}


@Entry
@Component
struct DynamicDetails {

  @State userInfo: UserInfo = {
    memberNo: '88888888',
    memberLogo: '/img/tx.png',
    nickName: '小c莫西',
    param1: '',
    memberSex: 0
  };
  // 记录每个帖子评论区的展开状态
  @State commentExpandStates: Map<number, boolean> = new Map();

  // 评论列表数据
  @State commentsMap: Record<number, CommentItem[]> = {};


  @State postData :PostType = {
    postId: 1,
    postSubject: 1,
    postTitle: "测试标题",
    postContent: "测试内容测试内容测试内容测试内容测试内容测试内容",
    postStatus: 1,
    postAudit:  null,
    auditBy:  null,
    postFav: 1,
    postCommit: 1,
    createId: null,
    createTime: "2025-05-20 01:19:30",
    isDel: 0
  }

  // 获取用户信息
  async getUserInfo() {
    try {
      const response = await RequestAxios.get<ApiResponse<UserInfo>>('/service/member/getMeberInfo');
      if (response) {
        this.userInfo = response.data;
      }
    } catch (error) {
      console.error('获取用户信息失败:', error);
    }
  }

  aboutToAppear() {
    this.getUserInfo();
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


  // 获取帖子评论列表
  async getPostComments(postId: number) {
    try {
      // 创建查询参数
      const params: CommentQueryParams = {
        currentPage: 1,
        pageSize: 3,  // 只获取3条评论
        postId: postId
      }

      const response = await RequestAxios.get<ApiResponse<PageResponse<CommentItem>>>(`/service/post/commit/list`, params);

      if (response && response.code === 200) {
        // 更新评论列表，只取前3条数据
        this.commentsMap[postId] = response.data.records || [];
      } else {
        console.error('获取评论列表失败:', response);
      }
    } catch (error) {
      console.error('获取评论列表异常:', error);
    }
  }

  // 打开评论弹窗
  openCommentDialog(postId: number) {
    this.currentPostId = postId;
    this.commentContent = '';
    this.isCommentDialogOpen = true;
  }

  // 添加评论弹窗相关状态
  @State isCommentDialogOpen: boolean = false; // 控制评论弹窗显示/隐藏
  @State currentPostId: number = 0; // 当前选中的帖子ID
  @State commentContent: string = ''; // 评论内容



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
              Text('动态详情')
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
            .alignSelf(ItemAlign.Center)


            // 用户信息卡片
            Row() {
              // 头像+昵称+ID
              Row() {
                // 头像加白色边框
                Stack() {
                  Image(this.userInfo.memberLogo ?? '/img/tx.png')
                    .width(64).height(64)
                    .borderRadius(100)
                }
                .margin({
                  left: 16,
                  right: 12,
                  top: 12,
                  bottom: 12
                })

                // 用户信息
                Column() {
                  Row() {
                    Text(this.userInfo.nickName)
                      .fontSize(18).fontWeight(FontWeight.Bold)
                      .fontColor('#fff')
                      .margin({ top: 6 })
                  }
                  .width('60%')

                  Row() {
                    Text(this.postData.postSubject === 0 ? '求助' : '分享')
                      .fontSize(12)
                      .fontColor('#FFA500')
                      .backgroundColor('#FFF2E5')
                      .borderRadius(4)
                      .padding({ left: 5, right: 5, top: 5, bottom: 2 })
                      .margin({ right: 10 })
                  }
                  .width('60%')

                  if (this.userInfo.param1) {
                    Text(this.userInfo.param1)
                      .fontSize(12)
                      .fontColor('rgba(255,255,255,0.7)')
                      .margin({ top: 4 })
                  }
                }
              }
              .align(Alignment.Center)


              // 帖子内容



              // 右上角编辑按钮
              Blank()
              // 右侧空白占位，保持导航栏布局平衡
              Blank()
                .width(13)
                .height(13)
            }
            .width('100%')
            .height(120)
            .backgroundColor('rgba(0,0,0,0)')
            .borderRadius(16)
            .margin({ top: '0', right: '16.00vp', bottom: '0.00vp', left: '16.00vp' })
            .zIndex(2)

            Column() {
              // 帖子标签和标题
              Row() {
                // Text(this.postData.postSubject === 0 ? '求助' : '分享')
                //   .fontSize(12)
                //   .fontColor('#FFA500')
                //   .backgroundColor('#FFF2E5')
                //   .borderRadius(4)
                //   .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                //   .margin({ right: 10 })

                Text(this.postData.postTitle)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .margin({ bottom: 8 })

              // 帖子内容
              Text(this.postData.postContent)
                .fontSize(14)
                .fontColor('#666666')
                .width('100%')
                .maxLines(3)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ bottom: 10 })

              // 底部评论信息和评论区
              Column() {
                // 收起/展开评论标题
                Row() {
                  // 查看/收起评论文本和箭头
                  Row() {
                    Text(this.commentExpandStates.get(this.postData.postId) ?? false ? '收起评论' : '查看评论')
                      .fontSize(14)
                      .fontColor('#666666')

                    // 添加折叠图标 - 展开时箭头朝上，隐藏时箭头朝下
                    Image($rawfile('right2@2x.png'))
                      .width(13)
                      .height(13)
                      .margin({ left: 4 })
                      .rotate({ angle: this.commentExpandStates.get(this.postData?.postId) ?? false ? 180 : 360 })
                  }
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => this.toggleCommentExpand(this.postData.postId))

                  // 评论数量与图标
                  Row() {
                    // 添加评论图标在左侧
                    Image($rawfile('Frame.png'))
                      .width(16)
                      .height(16)
                      .margin({ right: 4 })

                    Text(`${this.postData.postCommit}`)
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => this.openCommentDialog(this.postData.postId))
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)

                // 评论列表区域 - 只在展开状态下显示
                if (this.commentExpandStates.get(this.postData.postId) ?? false) {
                  Column() {
                    // 显示评论列表
                    if (this.commentsMap[this.postData.postId]?.length > 0) {
                      ForEach(this.commentsMap[this.postData.postId], (comment: CommentItem) => {
                        Row() {
                          // 用户头像
                          Image($rawfile('Ellipse 1575.png'))
                            .width(36)
                            .height(36)
                            .borderRadius(18)
                            .backgroundColor('#f2f2f2')
                            .margin({ right: 10 })

                          // 评论内容区域
                          Column() {
                            // 用户名和时间
                            Row() {
                              Text(comment.createBy)
                                .fontSize(14)
                                .fontWeight(FontWeight.Medium)
                                .fontColor('#333333')

                              Blank()

                              Text(this.formatDate(comment.createTime))
                                .fontSize(12)
                                .fontColor('#999999')
                            }
                            .width('100%')
                            .margin({ bottom: 4 })

                            // 评论内容
                            Text(comment.commitContent)
                              .fontSize(14)
                              .fontColor('#666666')
                              .width('100%')
                          }
                          .layoutWeight(1)
                        }
                        .width('100%')
                        .padding({ top: 10, bottom: 10 })
                      })
                    } else {
                      // 显示暂无评论的提示
                      Row() {
                        Text('暂无评论')
                          .fontSize(14)
                          .fontColor('#999999')
                      }
                      .width('100%')
                      .justifyContent(FlexAlign.Center)
                      .padding({ top: 20, bottom: 20 })
                    }

                    // 添加评论按钮
                    Row() {
                      Button('写评论...')
                        .fontSize(14)
                        .fontColor('#666666')
                        .backgroundColor('#f5f5f5')
                        .borderRadius(20)
                        .height(36)
                        .padding({ left: 15, right: 15 })
                        .onClick(() => this.openCommentDialog(this.postData.postId))
                    }
                    .width('100%')
                    .justifyContent(FlexAlign.Center)
                    .margin({ top: 10 })
                  }
                  .width('100%')
                  .margin({ top: 10 })
                  .padding(10)
                  .backgroundColor('#F5F5F5')
                  .borderRadius(8)
                }
              }
              .width('100%')
            }
            .width('100%')
            .padding(15)
            .borderRadius(15)
            .margin({ bottom: 15 })
            .linearGradient({
              angle: 180,  // 从上到下的渐变，角度为180度
              colors: [
                ['#cfe6ff', 0.0],   // 顶部开始为浅蓝色
                ['#ffffff', 0.14],  // 在14%位置过渡到白色
                ['#ffffff', 1.0]    // 剩余部分保持白色
              ]
            })


          }
          .width('100%')
          // .alignItems(HorizontalAlign.Center)
          .borderColor('#2f77fb')

        }
        .width('100%')
        .height('100%')
        .scrollable(ScrollDirection.Vertical) // 确保可以垂直滚动
        .scrollBar(BarState.Auto) // 自动显示滚动条
        .edgeEffect(EdgeEffect.Spring)
        .align(Alignment.Top) // 滚动到边缘时的效果


      }
      // 保持Stack大小占满全屏
      .height('100%')

    }
    // 保持Column大小占满全屏
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}