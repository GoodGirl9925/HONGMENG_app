// 定义选择类型项接口
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';

// 定义诗词接口
interface PoemData {
  id: number; // 古诗ID
  title: string; // 诗词标题
  type: string; // 类型（如"文言文"）
  chapter: string; // 章节（如"必修"）
  content: string; // 诗词内容
  author: string; // 作者信息
  dynasty: string; // 朝代
  isCompulsory: number; // 是否必修（1为必修，0为非必修）
  category: string | null; // 分类
  sequenceNum: number; // 序号
  annotation: string | null; // 注释
  translation: string; // 翻译
  keywords: string; // 关键词（JSON字符串）
  createdTime: string; // 创建时间
  updatedTime: string; // 更新时间
}

// 定义背诵记录请求接口
interface ReciteRequest {
  answerTime: number; // 背诵时长（秒）
  postTime: string; // 背诵日期
  wordIds: number[]; // 背诵古诗文Id集合
}

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

// 定义路由参数接口
interface RouteParams {
  id?: number;
  title?: string;
  author?: string;
  type?: string;
  content?: string;
  tags?: string[];
  difficulty?: number;
}

// 定义古诗详情响应接口
interface PoemDetailResponse {
  code: number;
  msg: string;
  data: PoemData;
}

@Entry
@Component
struct ReviewRecite {
  // 从路由中获取参数
  @State itemId: number = 0;
  @State title: string = '';
  @State author: string = '';
  @State type: string = '';
  @State content: string = '';
  @State translation: string = ''; // 添加翻译字段
  @State tags: string[] = [];
  @State difficulty: number = 3;
  @State isLoading: boolean = true; // 添加加载状态
  // 添加背诵相关状态
  @State startTime: number = 0;
  @State isReciting: boolean = false;
  // 诗词数据
  @State poemData: PoemData | null = null;

  aboutToAppear() {
    // 从路由参数获取数据，使用类型安全的方式
    const params = router.getParams() as RouteParams;
    if (params) {
      if (params.id !== undefined) {
        this.itemId = params.id;
      }
      if (params.title !== undefined) {
        this.title = params.title;
      }
      if (params.author !== undefined) {
        this.author = params.author;
      }
      if (params.type !== undefined) {
        this.type = params.type;
      }
      if (params.content !== undefined) {
        this.content = params.content;
      }
      if (params.tags !== undefined) {
        this.tags = params.tags;
      }
      if (params.difficulty !== undefined) {
        this.difficulty = params.difficulty;
      }

      console.info('接收到的路由参数：', JSON.stringify(params));
    }

    // 如果有ID，通过接口获取详情；否则使用路由参数
    if (this.itemId > 0) {
      this.fetchPoemDetail();
    } else {
      // 使用路由参数初始化数据
      this.initPoemFromParams();
    }

    // 打印日志，方便调试
    console.info(`接收到的参数 - 标题: ${this.title}, 作者: ${this.author}, 类型: ${this.type}`);
  }

  // 获取古诗详情
  async fetchPoemDetail() {
    try {
      this.isLoading = true;
      const response = await RequestAxios.get<PoemDetailResponse>(`/service/literature/${this.itemId}`);
      
      if (response.code === 200) {
        this.poemData = response.data;
        this.title = response.data.title;
        this.author = response.data.author;
        this.type = response.data.type;
        this.content = response.data.content;
        this.translation = response.data.translation;
        console.info('古诗详情获取成功:', JSON.stringify(response.data));
      } else {
        console.error('获取古诗详情失败:', response.msg);
        // 失败时使用路由参数初始化
        this.initPoemFromParams();
      }
    } catch (error) {
      console.error('获取古诗详情异常:', error);
      // 异常时使用路由参数初始化
      this.initPoemFromParams();
    } finally {
      this.isLoading = false;
    }
  }

  // 使用路由参数初始化诗词数据
  initPoemFromParams() {
    this.poemData = {
      id: this.itemId,
      title: this.title,
      type: this.type,
      chapter: '',
      content: this.content,
      author: this.author,
      dynasty: this.type === '语文' ? '唐' : this.type,
      isCompulsory: 1,
      category: null,
      sequenceNum: 0,
      annotation: null,
      translation: this.translation,
      keywords: '',
      createdTime: '',
      updatedTime: ''
    };
    this.isLoading = false;
  }

  // 返回上一页
  goBack(): void {
    // 使用路由返回上一页
    router.back();
  }

  // 开始背诵
  startRecite() {
    if (!this.isReciting) {
      this.isReciting = true;
      this.startTime = new Date().getTime();
    }
  }

  // 结束背诵并提交数据
  async submitRecite() {
    if (this.isReciting) {
      const endTime = new Date().getTime();
      const answerTime = Math.floor((endTime - this.startTime) / 1000); // 转换为秒
      
      // 格式化日期时间
      const now = new Date();
      const postTime = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')} ${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}:${String(now.getSeconds()).padStart(2, '0')}`;
      
      const requestData: ReciteRequest = {
        answerTime: answerTime,
        postTime: postTime,
        wordIds: [this.itemId]
      };
      
      try {
        const response = await RequestAxios.put<ApiResponse<string>>('/service/literature', requestData);
        
        if (response.code === 200) {
          console.info('背诵记录提交成功');
          // 显示成功提示
          promptAction.showToast({
            message: '背诵完成！',
            duration: 2000
          });
        } else {
          console.error('背诵记录提交失败:', response.message);
          // 显示失败提示
          promptAction.showToast({
            message: '背诵记录提交失败',
            duration: 2000
          });
        }
      } catch (error) {
        console.error('背诵记录提交出错:', error);
        // 显示错误提示
        promptAction.showToast({
          message: '提交出错，请重试',
          duration: 2000
        });
      }
      
      this.isReciting = false;
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {

      // 背景颜色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#f5f5f5') // 修改背景色为#f7f7f7
      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(600)// 只在顶部显示一部分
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

        // 添加今日推荐卡片
        Stack() {
          // // 背景图片，95%宽度自适应
          // Image($rawfile('Frame 1890177009.png'))
          //   .width('95%')
          //   .height('100%')
          //   .objectFit(ImageFit.Contain)// 改为Contain确保完全展示
          //   .alignSelf(ItemAlign.Center) // 水平居中
          //
          //
          // // 内容层，使用Column纵向排列
          // Column() {
          //   // 顶部标题
          //   Text('今日推荐')
          //     .fontSize(16)
          //     .fontColor('#333333')
          //     .width('100%')
          //     .margin({ top: '8%' })// 距顶部8%
          //     .align(Alignment.Start)
          //
          //   // 底部内容区域
          //   Row() {
          //     // 左侧时钟图标和学习时长
          //     Row() {
          //       // 时钟图标（可替换为你自己的icon）
          //       Image($rawfile('clock_icon.png'))// 这里建议换成时钟icon
          //         .width(16)
          //         .height(16)
          //         .margin({ right: 4 })
          //       Text('已学20分钟')
          //         .fontSize(12)
          //         .fontColor('#666666')
          //     }
          //     .align(Alignment.Start)
          //     .margin({ top: 7, bottom: 5 })
          //   }
          //   .width('100%')
          //   .margin({ bottom: 8 })
          //
          //   // 进度条
          //   Row() {
          //     Row() {
          //       // 蓝色进度
          //       Blank()
          //         .backgroundColor('#338BFF')
          //         .height(6)
          //         .width('25%')// 进度百分比
          //         .borderRadius(3)
          //       // 灰色底
          //       Blank()
          //         .backgroundColor('#E5EFFF')
          //         .height(6)
          //         .width('75%')
          //         .borderRadius(3)
          //     }
          //     .width('65%')
          //   }
          //   .width('100%')
          //   .align(Alignment.Start)
          // }
          // .width('90%')
          // .height('100%')
          // .padding({ left: 16 })
        }
        .width('100%')
        .height(15) // 主要内容区域高度可根据实际调整
        // .margin({ bottom: 20 })

        // 添加诗词展示卡片
        Scroll() {
          Column() {
            // 加载状态
            if (this.isLoading) {
              Column() {
                LoadingProgress()
                  .width(48)
                  .height(48)
                  .color('#367cfc')
                
                Text('加载中...')
                  .fontSize(16)
                  .fontColor('#666666')
                  .margin({ top: 16 })
              }
              .width('100%')
              .height(200)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
            } else {
              // 诗词卡片
              Column() {
                // 诗词标题
                Text(this.poemData?.title || '')
                  .fontSize(20)
                  .fontWeight(FontWeight.Medium)
                  .margin({ top: 16, bottom: 8 })
                  .textAlign(TextAlign.Center)
                  .width('85%')

                // 作者信息
                Text(`【${this.poemData?.type}】${this.poemData?.author}`)
                  .fontSize(18)
                  .fontColor('#666666')
                  .margin({ bottom: 12 })
                  .textAlign(TextAlign.Center)
                  .width('85%')

                // 诗词内容
                Column() {
                  Text(this.poemData?.content || '')
                    .fontSize(18)
                    .fontColor('#333333')
                    .lineHeight(28)
                    .textAlign(TextAlign.Start)
                    .width('100%')
                }
                .width('85%')
                .margin({ bottom: 16 })

                // 添加虚线分割线
                Divider()
                  .width('90%')
                  .height(0)
                  .border({
                    width: {
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: 2
                    },
                    color: '#FFE8E8E8',
                    style: BorderStyle.Dashed
                  })
                  .margin({ top: 15, bottom: 15 })
                  .borderColor('#ffe8e8e8')
                  .opacity(0.38)

                // 底部按钮区域
                Row() {
                  // 开始背诵按钮
                  /*   Row() {
                      Image($rawfile('play_icon.png'))// 播放图标
                        .width(17)
                        .height(17)
                        .fillColor('#FFFFFF')
                        .margin({ left: 15, right: 5 })
                      Text(this.isReciting ? '结束背诵' : '开始背诵')
                        .fontSize(15)
                        .fontColor('#397EFB')
                    }
                    .onClick(() => {
                      if (this.isReciting) {
                        this.submitRecite();
                      } else {
                        this.startRecite();
                      }
                    })
                  */
                }
                .width('85%')
                .justifyContent(FlexAlign.End) // 设置为右对齐
                .alignItems(VerticalAlign.Center)
                .margin({ top: 16, bottom: 16 })
              }
              .width('95%')
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
              .padding({ top: 0, bottom: 0 })
              .linearGradient({
                angle: 180, // 从上到下的渐变，角度为180度
                colors: [
                  ['#cce5ff', 0.0], // 顶部开始为浅蓝色
                  ['#ffffff', 0.2], // 在10%位置过渡到白色
                  ['#ffffff', 1.0]// 剩余部分保持白色
                ]
              })
              .shadow({
                radius: 8, // 阴影半径
                color: 'rgba(0, 0, 0, 0.1)', // 阴影颜色，透明度较低的黑色
                offsetX: 0, // 水平偏移为0
                offsetY: 2             // 垂直偏移2个单位，产生轻微的下方阴影
              })
              .margin({ bottom: 20 })

              // 译文模块
              Column() {
                // 译文标题
                Text('译文')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .margin({ top: 16, bottom: 12 })
                  .width('90%')
                  .textAlign(TextAlign.Start)
                  .fontColor('#2F77FB')

                // 译文内容
                Text(this.poemData?.translation || '')
                  .fontSize(15)
                  .fontColor('#666666')
                  .margin({ bottom: 16 })
                  .width('90%')
                  .textAlign(TextAlign.Start)
                  .lineHeight(24) // 增加行高，提高可读性
              }
              .width('95%')
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
              .padding({ top: 0, bottom: 16 })
              .shadow({
                radius: 8, // 阴影半径
                color: 'rgba(0, 0, 0, 0.1)', // 阴影颜色，透明度较低的黑色
                offsetX: 0, // 水平偏移为0
                offsetY: 2             // 垂直偏移2个单位，产生轻微的下方阴影
              })
              .margin({ bottom: 100 })
            }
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
    .width('100%')
    .height('100%')
  }
} 