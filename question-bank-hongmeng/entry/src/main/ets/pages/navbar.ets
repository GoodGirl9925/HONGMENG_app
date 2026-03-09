import router from '@ohos.router';

@Component
export struct Navbar {
  @State title: string = '标题'
  @State textColor: string = '#000000'
  @State bColor: string = '#ffffff'
  @State showBack: boolean = true // 控制返回按钮显示/隐藏
  @State showRightIcon: boolean = false // 控制右侧图标显示/隐藏
  @State rightIcon: string = '/img/bjAdd.png' // 控制右侧图标显示/隐藏

  jumpFn() {
    if (this.title === '日程计划') {
      router.pushUrl({
        url: 'pages/note/AddPlan'
      })
    }
  }

  build() {
    Row() {
      // 左侧区域
      Row() {
        if (this.showBack) {
          Image('/img/back.png')
            .width(24)
            .height(24)
            .onClick(() => {
              // 返回上一页
              router.back()
            })
        }
      }
      .width(56) // 固定宽度，与右侧对称
      .justifyContent(FlexAlign.Start)
      .padding({ left: 16 })

      // 中间标题
      Row() {
        Text(this.title)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center)
          .fontColor(this.textColor)
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)

      // 右侧占位，保持对称
      Row() {
        if (this.showRightIcon) {
          Image(this.rightIcon)
            .width(24)
            .height(24)
            .onClick(() => {
              this.jumpFn()
            })
        }
      }
      .width(56) // 与左侧区域相同宽度
      .padding({ right: 16 })
    }
    .width('100%')
    .height(56)
    .backgroundColor(this.bColor)
    .alignItems(VerticalAlign.Center)
    .position({ x: 0, y: 0 })
    .zIndex(999) // 确保导航栏在最上层
  }
}