import router from '@ohos.router';

interface TabsItem {
  title: string,
  icon: string,
  iconActive: string,
  url: string
}

@Entry
@Component
export struct Tarbar {
  @Prop selectedIndex: number = 0
  @State tabs: Array<TabsItem> = [
    {
      title: '首页',
      icon: '/img/tar/tar1.png',
      iconActive: '/img/tar/tarAct1.png',
      url: 'pages/Index'
    },
    {
      title: '社区',
      icon: '/img/tar/tar2.png',
      iconActive: '/img/tar/tarAct2.png',
      url: 'pages/Community'
    },
    {
      title: '知识',
      icon: '/img/tar/tar3.png',
      iconActive: '/img/tar/tar3.png',
      url: 'pages/Knowledge'
    },
    {
      title: '笔记',
      icon: '/img/tar/tar4.png',
      iconActive: '/img/tar/tarAct4.png',
      url: 'pages/note/NoteList'
    },
    {
      title: '我的',
      icon: '/img/tar/tar5.png',
      iconActive: '/img/tar/tarAct5.png',
      url: 'pages/my/Index'
    }
  ]

  // 功能导航项点击
  onNavItemClick(index: number): void {
    if (this.selectedIndex === index) {
      return
    }

    if (this.tabs[index].url) {
      this.selectedIndex = index
      router.pushUrl({
        url: this.tabs[index].url
      })
    }
  }

  build() {
    Row({ space: 0 }) {
      ForEach(this.tabs, (tab: TabsItem, index: number) => {
        Column({ space: 0 }) {
          if (index === 2) {
            Stack() {
              // 外层白色圆
              Circle().width(54).height(54).fill('#fff')
              // 内层蓝色圆
              Circle().width(48).height(48).fill('#3388FF')
              // 图标
              Image(this.selectedIndex === index ? tab.iconActive : tab.icon)
                .width(28)
                .height(28)
            }
            .margin({ bottom: 2 })
            .translate({ y: -20 })

            Text(tab.title)
              .fontSize(14)
              .fontColor(this.selectedIndex === index ? '#3388FF' : '#888888')
              .margin({ top: 4 })
              .translate({ y: -22 })
          } else {
            Image(this.selectedIndex === index ? tab.iconActive : tab.icon)
              .width(28)
              .height(28)
            Text(tab.title)
              .fontSize(14)
              .fontColor(this.selectedIndex === index ? '#3388FF' : '#888888')
              .margin({ top: 4 })
          }
        }
        .width('20%')
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.onNavItemClick(index)
          // 这里可以添加页面跳转逻辑
        })
      }, (tab: TabsItem) => tab.title)
    }
    .height(60)
    .backgroundColor('#fff')
    .align(Alignment.Bottom)
  }
}
