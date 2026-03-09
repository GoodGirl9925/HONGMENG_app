/**
 * 我的发布页面
 * @author Assistant
 * @date 2024-03-21
 */

import router from '@ohos.router';

@Entry
@Component
struct MyPosts {
  @State message: string = '我的发布';

  build() {
    Column() {
      // 顶部区域 - 导航栏和背景
      Stack({ alignContent: Alignment.Top }) {
        // 背景颜色
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#f5f5f5')

        // 背景图（仅在顶部显示）
        Image($rawfile('community_top_bg.png'))
          .width('100%')
          .height(600)
          .position({ x: 0, y: 0 })

        Column() {
          // 顶部导航栏
          Row() {
            // 返回按钮
            Image($rawfile('left_icon.png'))
              .width(14)
              .height(14)
              .fillColor('#FFFFFF')
              .onClick(() => {
                router.back()
              })

            // 标题
            Text(this.message)
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')

            // 右侧空白占位，保持布局平衡
            Blank()
              .width(14)
              .height(14)
          }
          .width('100%')
          .height(40)
          .padding({ left: 16, right: 16 })
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)
          .backgroundColor('transparent')

          // 内容区域 - 使用Scroll确保内容可滚动
          Scroll() {
            Column() {
              // 内容区域
              Column() {
                Text('暂无内容')
                  .fontSize(16)
                  .fontColor('#999999')
              }
              .width('100%')
              .padding({ top: 16, bottom: 30 })
            }
          }
        }
      }
      .width('100%')
      .height('100%')
    }
  }
} 