import router from '@ohos.router';
import { Tarbar } from '../tarbar';
import { RequestAxios } from '../../http/axios';

// 定义错误接口
interface RouterError {
  code: number;
  message: string;
}

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

// 定义用户信息接口
interface UserInfo {
  memberNo: string;
  memberLogo: string;
  nickName: string;
  param1: string;
  memberSex: number;
}

// 定义计划统计接口
interface MemberPlanCount {
  memberId: number | null;
  questionNum: number;
  complateNum: number;
  wrongNum: number;
  noteNum: number;
  commitNum: number;
  collectNum: number; // 收藏数，现在通过统一接口获取
}

// 定义工具项接口
interface ToolItemData {
  icon: string;
  label: string;
  type: string;
  url: string;
}

@Entry
@Component
struct myIndex {
  // 添加用户信息状态
  @State userInfo: UserInfo = {
    memberNo: '88888888',
    memberLogo: '/img/tx.png',
    nickName: '小c莫西',
    param1: '',
    memberSex: 0
  };
  // 添加计划统计状态
  @State planCount: MemberPlanCount = {
    memberId: null,
    questionNum: 0,
    complateNum: 0,
    wrongNum: 0,
    noteNum: 0,
    commitNum: 0,
    collectNum: 0
  };
  // 添加刷新标志，用于强制UI更新
  @State refreshFlag: number = 0;
  // 添加工具项数据
  private toolItems: ToolItemData[] = [
    {
      icon: '/img/gj1.png',
      label: '学时统计',
      type: 'cygj',
      url: 'pages/my/LearnSta'
    },
    {
      icon: '/img/gj2.png',
      label: '日程计划',
      type: 'cygj',
      url: 'pages/note/SchedulePlan'
    },
    {
      icon: '/img/gj3.png',
      label: '错题集',
      type: 'cygj',
      url: 'pages/ErrorCollection'
    },
    {
      icon: '/img/gj4.png',
      label: '个人信息',
      type: 'cygj',
      url: 'pages/my/Info'
    },
    {
      icon: '/img/gj5.png',
      label: '在线客服',
      type: 'kf',
      url: '' // 在线客服专用类型，无需URL
    },
    {
      icon: '/img/gj6.png',
      label: '我的笔记',
      type: 'cygj',
      url: 'pages/note/NoteList'
    },
    {
      icon: '/img/gj7.png',
      label: '系统设置',
      type: 'cygj',
      url: 'pages/my/System'
    },
    {
      icon: '/img/gj8.png',
      label: '更多',
      type: 'more',
      url: ''
    }
  ]
  // 二维码弹窗状态
  @State showQrCodePopup: boolean = false;
  // 二维码图片路径（需提前将图片放入 app/resources/media 目录）
  private qrCodePath: string = '/img/tj2.png'; // 本地二维码图片路径

  aboutToAppear() {
    console.log('我的页面初始化开始');
    console.log('初始planCount状态：', JSON.stringify(this.planCount));
    this.getUserInfo();
    this.getMemberPlanCount();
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

  // 获取计划统计
  async getMemberPlanCount() {
    try {
      const response = await RequestAxios.get<ApiResponse<MemberPlanCount>>('/service/member/getMemberPlanCount');

      
      if (response && response.code === 200 && response.data) {
        console.log('计划统计接口返回数据：', JSON.stringify(response));
        
        // 先清空状态，然后重新赋值，确保状态变化被检测到
        this.planCount = {
          memberId: null,
          questionNum: 0,
          complateNum: 0,
          wrongNum: 0,
          noteNum: 0,
          commitNum: 0,
          collectNum: 0
        };
        
        // 使用setTimeout确保状态更新被正确处理
        setTimeout(() => {
          this.planCount = {
            memberId: response.data.memberId,
            questionNum: response.data.questionNum || 0,
            complateNum: response.data.complateNum || 0,
            wrongNum: response.data.wrongNum || 0,
            noteNum: response.data.noteNum || 0,
            commitNum: response.data.commitNum || 0,
            collectNum: response.data.collectNum || 0 // 直接使用接口返回的收藏数
          };
          
          // 强制触发UI更新
          this.refreshFlag++;
          
          console.log('更新后的planCount状态：', JSON.stringify(this.planCount));
          console.log('刷新标志：', this.refreshFlag);
        }, 10);
      } else {
        console.error('获取计划统计失败，响应格式不正确：', response);
      }
    } catch (error) {
      console.error('获取计划统计失败:', error);
    }
  }

  // 获取收藏数/计划完成数据
  async getCollectCount() {
    try {
      // 定义计划统计响应接口（包含收藏数）
      interface MemberPlanCountResponse {
        code: number;
        msg: string;
        data: MemberPlanCount;
      }
      
      const response = await RequestAxios.get<MemberPlanCountResponse>('/service/member/getMemberPlanCount');
      console.log('计划统计接口返回数据：', JSON.stringify(response));
      
      if (response && response.code === 0 && response.data) {
        // 更新完整的planCount数据
        this.planCount = {
          memberId: response.data.memberId,
          questionNum: response.data.questionNum || 0,
          complateNum: response.data.complateNum || 0,
          wrongNum: response.data.wrongNum || 0,
          noteNum: response.data.noteNum || 0,
          commitNum: response.data.commitNum || 0,
          collectNum: response.data.collectNum || 0
        };
        
        // 强制触发UI更新
        this.refreshFlag++;
        
        console.log('计划统计数据更新成功：', JSON.stringify(this.planCount));
      } else {
        console.error('获取计划统计失败，响应格式不正确：', response);
        this.planCount = {
          memberId: this.planCount.memberId,
          questionNum: this.planCount.questionNum,
          complateNum: this.planCount.complateNum,
          wrongNum: this.planCount.wrongNum,
          noteNum: this.planCount.noteNum,
          commitNum: this.planCount.commitNum,
          collectNum: 0
        };
      }
    } catch (error) {
      console.error('获取计划统计失败:', error);
      // 如果获取失败，保持默认值0
      this.planCount = {
        memberId: this.planCount.memberId,
        questionNum: this.planCount.questionNum,
        complateNum: this.planCount.complateNum,
        wrongNum: this.planCount.wrongNum,
        noteNum: this.planCount.noteNum,
        commitNum: this.planCount.commitNum,
        collectNum: 0
      };
    }
  }

  // 功能导航项点击
  onNavItemClick(type: string, url: string): void {
    if (type === 'Login' && this.userInfo.memberNo === '88888888') {
      router.pushUrl({
        url: 'pages/Login'
      }).catch((error: RouterError) => {
        console.error(`导航到Login页面失败: ${error.message}`);
      });
    } else if (type === 'cygj') { //常用工具跳转
      router.pushUrl({
        url: url
      }).catch((error: RouterError) => {
        console.error(`导航到${url}页面失败: ${error.message}`);
      });
    } else if (type === 'more') {
      AlertDialog.show({
        title: '提示',
        message: '开发中...',
        confirm: {
          value: '确定',
          action: () => {
          }
        }
      });
    } else if (type === 'kf') {
      this.showQrCodePopup = true; // 显示二维码弹窗
    }
  }

  // 关闭弹窗方法
  closePopup(): void {
    this.showQrCodePopup = false;
  }

  pageTransition() {
    PageTransitionEnter({ type: RouteType.None, duration: 0 })
    PageTransitionExit({ type: RouteType.None, duration: 0 })
  }

  build() {
    Stack() {
      // 可滚动的主要内容区域
      Scroll() {
    Column({ space: 0 }) {
      // 顶部背景渐变
      Stack() {
        // 渐变背景
        Column() {
        } // 占位
        .width('100%')
        .height(1800)
        .linearGradient({
          angle: 180,
          colors: [
            ['#337AFC', 0.0],
            ['#92B8F9', 0.53],
            ['#F5F5F5', 0.63],
            ['#FFFFFF', 1.0]
          ]
        })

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

            Column() {
              Row() {
                Text(this.userInfo.nickName)
                  .fontSize(18).fontWeight(FontWeight.Bold)
                  .fontColor('#fff')
                  .margin({ top: 6 })
              }
              .width('60%')

              Row() {
                Text(`ID：${this.userInfo.memberNo || ''}`)
                  .fontSize(14).fontColor('rgba(255,255,255,0.85)')
                  .margin({ top: 4 })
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
          .onClick(() => this.onNavItemClick('Login', ''))

          // 右上角编辑按钮
          Blank()
          Column() {
            Image('/img/edit.png')
              .width(24).height(24)
              .margin({ top: 8, bottom: 2 })
            Text('编辑')
              .fontSize(14).fontColor('#fff')
          }
          .align(Alignment.Center)
          .margin({ right: 20, top: 0 })
          .onClick(() => {
            router.pushUrl({
              url: 'pages/my/Info'
            })
          })
        }
        .width('100%')
        .height(120)
        .backgroundColor('rgba(0,0,0,0)')
        .borderRadius(16)
        .margin({ left: 16, right: 16, top: 32 })
        .zIndex(2)
      }
      .width('100%')
      .height(180)

      // 今日目标区域（单独一行展示）
      Column() {
        // 顶部渐变条
        Column() {}
          .width('100%')
          .height(15)
          .linearGradient({
            angle: 180,
            colors: [
              ['#d3e9ff', 0.0],
              ['#ffffff', 1.0]
            ]
          })
          .borderRadius({ topLeft: 12, topRight: 12 })
        
        Row() {
          Column() {
            Text('今日目标')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .margin({ bottom: 8 })
            
            Row() {
              Text(`已完成 ${this.planCount.complateNum}时长`)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#367cfc')
              
              Text(' / ')
                .fontSize(14)
                .fontColor('#999999')
              
              Text(`${this.planCount.questionNum} 时长`)
                .fontSize(14)
                .fontColor('#666666')
            }
            .width('100%')
            .justifyContent(FlexAlign.Start)
            .margin({ bottom: 8 })
            
            // 进度条
            Progress({ 
              value: this.planCount.questionNum > 0 ? this.planCount.complateNum : 0, 
              total: this.planCount.questionNum > 0 ? this.planCount.questionNum : 100 
            })
              .color('#367cfc')
              .backgroundColor('#E8E8E8')
              .width('100%')
              .height(8)
              .borderRadius(4)
            
            // 进度百分比
            Row() {
              Text(`进度：${this.planCount.questionNum > 0 ? Math.round((this.planCount.complateNum / this.planCount.questionNum) * 100) : 0}%`)
                .fontSize(12)
                .fontColor('#999999')
                .margin({ top: 6 })
            }
            .width('100%')
            .justifyContent(FlexAlign.End)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding({ top: 12, bottom: 12, left: 20, right: 20 })
      }
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: -32, bottom: 12 })
      .shadow({
        color: '#e0e6ed',
        radius: 12,
        offsetX: 0,
        offsetY: 4
      })

      // 统计数据区（移除今日目标，调整为四项）
      Column() {
        // 顶部渐变条
        Column() {}
          .width('100%')
          .height(15)
          .linearGradient({
            angle: 180,
            colors: [
              ['#d3e9ff', 0.0],
              ['#ffffff', 1.0]
            ]
          })
          .borderRadius({ topLeft: 6, topRight: 6 })
        
        Row() {
          StatItem({
            value: this.planCount.wrongNum.toString(), 
            label: '错题数'
          })
          StatItem({ 
            value: this.planCount.noteNum.toString(), 
            label: '笔记数'
          })
          StatItem({ 
            value: this.planCount.collectNum.toString(), 
            label: '收藏数',
            onItemClick: () => this.onNavItemClick('cygj', 'pages/my/CollectionList')
          })
          StatItem({ 
            value: this.planCount.commitNum.toString(), 
            label: '评论'
          })
        }
        .padding({ top: 0, bottom: 16, left: 0, right: 0 })
      }
      .backgroundColor('rgba(255,255,255,0.6)')
      .borderRadius(6)
      .border({ width: 1, color: '#FFFFFF' })
      .shadow({
        color: '#e0e6ed',
        radius: 12,
        offsetX: 0,
        offsetY: 4
      })
      .margin({ left: 16, right: 16 })
      .onAppear(() => {
        console.log('统计数据区渲染时的planCount：', JSON.stringify(this.planCount));
        console.log('当前刷新标志：', this.refreshFlag);
      })
      .key(`stats_${this.refreshFlag}`) // 使用key强制重新渲染

      // 常用工具区
      Column() {
        // 顶部渐变条
        Column() {}
          .width('100%')
          .height(15)
          .linearGradient({
            angle: 180,
            colors: [
              ['#d3e9ff', 0.0],
              ['#ffffff', 1.0]
            ]
          })
          .borderRadius({ topLeft: 14, topRight: 14 })
        
        Row() {
          Column() {
          }
          .width(4)
          .height(16)
          .backgroundColor('#337AFC')
          .borderRadius(2)
          .margin({ right: 8 })

          Text('常用工具')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
        }
        .width('100%')
        .margin({ left: 25, top: 8, bottom: 8 })

        // 使用 ForEach 循环渲染工具项
        ForEach(this.toolItems, (item: ToolItemData, index: number) => {
          if (index % 4 === 0) {
            Row() {
              ForEach(this.toolItems.slice(index, index + 4), (toolItem: ToolItemData) => {
                ToolItem({
                  icon: toolItem.icon,
                  label: toolItem.label,
                  type: toolItem.type,
                  url: toolItem.url,
                  onItemClick: (type: string, url: string) => this.onNavItemClick(type, url)
                })
              })
            }
            .margin({
              left: 16,
              right: 16,
              top: index === 0 ? 8 : 8,
              bottom: index === 4 ? 16 : 0
            })
          }
        })
      }
      .backgroundColor('#ffffff')
      .borderRadius(14)
      .shadow({
        color: '#e0e6ed',
        radius: 12,
        offsetX: 0,
        offsetY: 4
      })
      .margin({ left: 16, right: 16, top: 12 })

      // 底部功能区
      Column() {
        // 顶部渐变条
        Column() {}
          .width('100%')
          .height(15)
          .linearGradient({
            angle: 180,
            colors: [
              ['#d3e9ff', 0.0],
              ['#ffffff', 1.0]
            ]
          })
          .borderRadius({ topLeft: 12, topRight: 12 })
        
        BottomItem({ label: '应用与评价', icon: '/img/l1.png' })
          .onClick(() => {
            router.pushUrl({
              url: 'pages/my/AppEvaluation'
            })
          })
        Divider().color('#F0F1F3').height(1).margin({ left: 16, right: 16 })
        BottomItem({ label: '投诉与建议', icon: '/img/l2.png' })
          .onClick(() => {
            router.pushUrl({
              url: 'pages/my/Complaints'
            })
          })
      }
      .backgroundColor('#fff')
      .borderRadius(12)
      .shadow({
        color: '#e0e6ed',
        radius: 12,
        offsetX: 0,
        offsetY: 4
      })
      .margin({
        left: 16,
        right: 16,
        top: 16,
            bottom: 100 // 增加底部间距，为底部导航栏留出空间
      })
        }
        .backgroundColor('#F7F9FB')
        .width('100%')
      }
      .width('100%')
      .height('100%')
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .edgeEffect(EdgeEffect.Spring)

      // 固定在底部的导航栏
      Tarbar({ selectedIndex: 4 })
        .width('100%')
        .position({ x: 0, y: '100%' })
        .translate({ y: '-100%' })
        .zIndex(999) // 确保导航栏在最上层

      // 二维码弹窗
      if (this.showQrCodePopup) {
        Stack() {
          // 遮罩层
          Rect()
            .fill('#00000080')
            .width('100%')
            .height('100%')
            .onClick(() => this.closePopup())

          // 弹窗内容
          Column() {
            Image(this.qrCodePath)
              .width(280)
              .height(280)
              .objectFit(ImageFit.Contain)
              .borderRadius(16)
              .shadow({ radius: 12, color: '#0000001A' })

            Button('关闭')
              .width(300)
              .height(40)
              .linearGradient({
                angle: 90,
                colors: [
                  ['#5CAEFF', 0.2],
                  ['#2979FF', 1.0]
                ]
              })
              .fontColor('#FFFFFF')
              .fontSize(16)
              .borderRadius(20)
              .margin({ top: 20 })
              .onClick(() => this.closePopup())
          }
          .backgroundColor('#FFFFFF')
          .padding(32)
          .borderRadius(20)
          .shadow({ radius: 20, color: '#0000001A' })
        }
        .width('100%')
        .height('100%')
        .position({ x: 0, y: 0 })
        .zIndex(1000)
      }
    }
    .width('100%')
    .height('100%')
  }
}

// 统计数据子项
@Component
struct StatItem {
  @Prop value?: string;
  @Prop label?: string;
  @Prop unit?: string;
  onItemClick?: () => void;

  build() {
    Column({ space: 4 }) {
      Row() {
        Text(this.value ?? '0')
          .fontSize(18)
          .fontColor('#333333')
          .fontWeight(FontWeight.Bold)
          .onAppear(() => {
            console.log(`StatItem ${this.label} 渲染，值为: ${this.value}`);
          })
        if (this.unit) {
          Row() {
            Text(this.unit).fontSize(13).fontColor('#888888')
          }
          .margin({ left: 4, top: 4 })
        }
      }

      Text(this.label ?? '').fontSize(12).fontColor('#666666')
    }
    .width('25%')
    .align(Alignment.Center)
    .onClick(() => {
      if (this.onItemClick) {
        this.onItemClick();
      }
    })
  }
}

// 常用工具子项
@Component
struct ToolItem {
  icon?: string;
  label?: string;
  type?: string;
  url?: string;
  onItemClick?: (type: string, url: string) => void;

  build() {
    Column({ space: 6 }) {
      Image(this.icon ?? '')
        .width(40).height(40)
      Text(this.label ?? '').fontSize(13).fontColor('#666666')
    }
    .width('25%')
    .align(Alignment.Center)
    .onClick(() => {
      if (this.onItemClick) {
        this.onItemClick(this.type ?? '', this.url ?? '')
      }
    })
  }
}

// 底部功能区子项
@Component
struct BottomItem {
  label?: string;
  icon?: string;

  build() {
    Row() {
      Image(this.icon ?? '')
        .width(20)
        .height(20)
        .margin({ right: 8 })
      Text(this.label ?? '')
        .fontSize(15)
        .fontColor('#333333')
      Blank()
      Image('/img/right.png')
        .width(16)
        .height(16)
        .position({ x: '94%', y: 3 })
    }
    .width('100%')
    .padding({
      left: 16,
      right: 16,
      top: 14,
      bottom: 14
    })
  }
}