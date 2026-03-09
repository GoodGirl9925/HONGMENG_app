import { Navbar } from '../navbar';
import router from '@ohos.router';
import { clearLoginInfo } from '../StorageService'

@Entry
@Component
struct System {
  build() {
    Stack() {
      Navbar({ title: '系统设置', bColor: '#53A5FF', textColor: '#ffffff' })
      Column() {
        Blank()
          .width('100%')
          .height(56)

        Row() {
          Text('版本号')
            .fontSize(16)
            .width('30%')
          Text('1.0.0')
            .width('70%')
        }
        .width('100%')
        .padding(15)
        .backgroundColor('#FFFFFF')
        .margin({ top: 1 })

        // 保存按钮
        Button('退出登录')
          .width('90%')
          .height(50)
          .margin({ top: 40 })
          .linearGradient({
            angle: 90,
            colors: [
              ['#5CAEFF', 0.2],
              ['#2979FF', 1.0]
            ]
          })
          .onClick(() => {
            AlertDialog.show({
              title: "提示",
              message: "您确定要退出登录嘛?",
              autoCancel: true, //点击遮障层时，是否关闭弹窗。默认值：true
              alignment: DialogAlignment.Center, //弹窗在竖直方向上的对齐方式。默认值：DialogAlignment.Default
              primaryButton: {
                value: "取消",
                action: () => {

                }
              },
              secondaryButton: {
                value: "确定",
                action: () => {
                  clearLoginInfo('token')
                  router.pushUrl({
                    url: 'pages/Login'
                  })
                }
              },
              cornerRadius: 12, //弹窗边框弧度
              width: '80%', //弹窗宽度
              cancel: () => {
              }
            })
          })
      }
      .backgroundColor('#F5F5F5')
    }
  }
}