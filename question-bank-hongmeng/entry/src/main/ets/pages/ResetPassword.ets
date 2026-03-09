import { RequestAxios } from '../http/axios';
import router from '@ohos.router';

// 定义重置密码请求参数接口
interface ResetPasswordParams {
  password: string;     // 新密码
  rePassword: string;   // 重复新密码
  token: string;        // 验证邮箱验证码接口返回的token
}

// 定义重置密码响应接口
interface ResetPasswordResponse {
  code: number;
  msg?: string;
  data?: Object;
}

// 错误响应数据接口
interface ErrorResponseData {
  code?: number;
  msg?: string;
}

// 错误响应接口
interface ErrorResponse {
  status: number;
  data: ErrorResponseData;
}

// 定义错误接口
interface ApiError {
  message: string;
  response?: ErrorResponse;
}

@Entry
@Component
struct ResetPassword {
  @State newPassword: string = ''
  @State confirmPassword: string = ''
  @State isNewPasswordVisible: boolean = false
  @State isConfirmPasswordVisible: boolean = false
  @State token: string = '' // 从前一个页面传递过来的token

  // 页面即将显示时获取路由参数
  aboutToAppear() {
    try {
      const params = router.getParams() as Record<string, Object>;
      if (params && params.token) {
        this.token = params.token as string;
      }
    } catch (error) {
      console.error('获取路由参数失败:', error);
    }
  }

  // 验证密码强度（至少6位，包含字母和数字）
  validatePassword(password: string): boolean {
    const passwordRegex = /^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d@$!%*#?&]{6,}$/;
    return passwordRegex.test(password);
  }

  // 处理重置密码
  async handleResetPassword() {
    // 验证新密码
    if (!this.newPassword.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请输入新密码',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    if (!this.validatePassword(this.newPassword)) {
      AlertDialog.show({
        title: '提示',
        message: '密码格式不正确，至少6位且包含字母和数字',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    // 验证确认密码
    if (!this.confirmPassword.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请再次输入新密码',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    if (this.newPassword !== this.confirmPassword) {
      AlertDialog.show({
        title: '提示',
        message: '两次输入的密码不一致',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    // 验证token
    if (!this.token.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '验证信息已过期，请重新验证',
        confirm: {
          value: '确定',
          action: () => {
            router.back()
          }
        }
      })
      return
    }

    try {
      const resetPasswordParams: ResetPasswordParams = {
        password: this.newPassword,
        rePassword: this.confirmPassword,
        token: this.token
      };

      const response = await RequestAxios.get<ResetPasswordResponse>('resetPwd', resetPasswordParams);

      if (response && response.code === 200) {
        // 重置密码成功
        AlertDialog.show({
          title: '提示',
          message: '密码重置成功！请使用新密码登录',
          confirm: {
            value: '确定',
            action: () => {
              // 跳转到登录页面
              router.replaceUrl({
                url: 'pages/Login'
              });
            }
          }
        })
      } else {
        // 重置密码失败
        let errorMsg = '密码重置失败，请稍后重试'
        if (response && response.msg) {
          errorMsg = response.msg
        }

        AlertDialog.show({
          title: '提示',
          message: errorMsg,
          confirm: {
            value: '确定',
            action: () => {}
          }
        })
      }
    } catch (error) {
      console.error('重置密码异常:', error)
      AlertDialog.show({
        title: '提示',
        message: '网络异常，请稍后重试',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
    }
  }

  build() {
    Column({ space: 0 }) {


      // 欢迎语
      Row() {
        Column() {
          Text('Reset!')
            .fontSize(40)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2F77FB')
            .margin({ top: 10 })
          Text('重置密码')
            .fontSize(22)
            .fontColor('#2F77FB')
            .margin({ bottom: 20 })
        }
        .align(Alignment.Start)
        .margin({ left: 32 })

        // 顶部插画
        Image('/img/loginTop.png')
          .width(200)
          .height(200)
          .margin({ top: 20, bottom: 8 })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .align(Alignment.Center)

      // 重置密码表单卡片
      Scroll() {
        Column() {
          // 提示信息
          Text('请设置您的新密码')
            .fontSize(16)
            .fontColor('#666666')
            .margin({ bottom: 20 })
            .textAlign(TextAlign.Center)

          // 新密码输入框
          Row() {
            Image('/img/loginIcon2.png').width(17).height(17).margin({ left: 16, right: 8 })
            TextInput({ placeholder: '请输入新密码（至少6位含字母数字）', text: this.newPassword })
              .backgroundColor('#fff')
              .borderRadius(24)
              .height(48)
              .fontSize(16)
              .type(this.isNewPasswordVisible ? InputType.Normal : InputType.Password)
              .padding({ left: 0, right: 40 })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.newPassword = value
              })
            

          }
          .backgroundColor('#fff')
          .border({ color: '#2979FF', width: 1 })
          .borderRadius(24)
          .height(48)
          .margin({ bottom: 16 })
          .align(Alignment.Center)

          // 确认新密码输入框
          Row() {
            Image('/img/loginIcon2.png').width(17).height(17).margin({ left: 16, right: 8 })
            TextInput({ placeholder: '请再次输入新密码', text: this.confirmPassword })
              .backgroundColor('#fff')
              .borderRadius(24)
              .height(48)
              .fontSize(16)
              .type(this.isConfirmPasswordVisible ? InputType.Normal : InputType.Password)
              .padding({ left: 0, right: 40 })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.confirmPassword = value
              })
            

          }
          .backgroundColor('#fff')
          .border({ color: '#2979FF', width: 1 })
          .borderRadius(24)
          .height(48)
          .margin({ bottom: 20 })
          .align(Alignment.Center)

          // 确认重置按钮
          Button('确认重置')
            .linearGradient({
              angle: 90,
              colors: [
                ['#5CAEFF', 0.2],
                ['#2979FF', 1.0]
              ]
            })
            .fontColor('#fff')
            .fontSize(20)
            .borderRadius(24)
            .width(300)
            .height(48)
            .margin({top:30, bottom: 16 })
            .onClick(() => {
              this.handleResetPassword()
            })

          // 返回登录
          Row() {
            Text('记起密码了？')
              .fontColor('#666666')
              .fontSize(14)

            Text('返回登录')
              .fontColor('#2979FF')
              .fontSize(14)
              .onClick(() => {
                // 返回登录页面
                router.back();
              })
          }
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 16 })
        }
      }
      .backgroundColor('rgba(255,255,255,0.5)')
      .borderRadius(32)
      .padding(24)
      .margin({ left: 16, right: 16, top: -40 })
      .shadow({ color: '#00000020', radius: 24, offsetY: 8 })
      .scrollBar(BarState.Off)

    }
    .backgroundImage('/img/loginBack.png')
    .width('100%')
    .height('100%')
    .align(Alignment.Center)
  }
} 