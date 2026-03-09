import { RequestAxios } from '../http/axios';
import router from '@ohos.router';
import { saveLoginInfo } from './StorageService'

// 定义验证码响应接口
interface EmailCodeResponse {
  code: number;
  msg?: string;
  data?: EmailCodeData;
}

// 定义数据接口
interface EmailCodeData {
  email?: string;
  code?: string;
  expireTime?: number;
  accountType?: number;
  uuid?: string;
}

// 定义邮箱验证码请求参数接口
interface EmailCodeParams {
  email: string;
  codeType: number;
}

// 定义注册请求参数接口
interface RegisterParams {
  memberPwd: string;  // 密码
  realeMail: string;  // 邮箱
  param2: string;     // 账号
  param3: string;     // 邮箱验证码
  param4: string;     // uuid（获取验证码时返回的uuid）
}

// 定义注册响应接口
interface RegisterResponse {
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
struct Register {
  @State countdown: number = 0
  @State buttonText: string = '获取验证码'
  @State account: string = ''
  @State password: string = ''
  @State confirmPassword: string = ''
  @State email: string = ''
  @State verificationCode: string = ''
  @State isAgreementChecked: boolean = false
  @State isRequestingCode: boolean = false
  @State uuid: string = ''
  @State isPasswordVisible: boolean = false
  @State isConfirmPasswordVisible: boolean = false
  private timer: number = -1

  aboutToDisappear() {
    if (this.timer !== -1) {
      clearInterval(this.timer)
    }
  }

  // 验证邮箱格式
  validateEmail(email: string): boolean {
    const emailRegex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    return emailRegex.test(email);
  }

  // 验证账号格式（只允许字母数字下划线，长度4-20位）
  validateAccount(account: string): boolean {
    const accountRegex = /^[a-zA-Z0-9_]{4,20}$/;
    return accountRegex.test(account);
  }

  // 验证密码强度（至少6位，包含字母和数字）
  validatePassword(password: string): boolean {
    const passwordRegex = /^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d@$!%*#?&]{6,}$/;
    return passwordRegex.test(password);
  }

  // 获取邮箱验证码
  async startCountdown() {
    if (this.countdown > 0 || this.isRequestingCode) {
      return
    }

    // 验证邮箱
    if (!this.email.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请输入邮箱',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    // 验证邮箱格式
    if (!this.validateEmail(this.email)) {
      AlertDialog.show({
        title: '提示',
        message: '请输入正确的邮箱格式',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    this.isRequestingCode = true

    try {
      // 调用获取验证码接口
      const params: EmailCodeParams = { 
        email: this.email,
        codeType: 2 // 固定传递 codeType 为 2
      };
      const response = await RequestAxios.get<EmailCodeResponse>('getEmailCode', params)

      console.info('验证码请求响应:', JSON.stringify(response))

      if (response && response.code === 200) {
        // 保存uuid
        if (response.data) {
          this.uuid = response.data.uuid || '';
        }

        // 开始倒计时
        this.countdown = 60
        this.buttonText = `${this.countdown}s`
        this.timer = setInterval(() => {
          this.countdown--
          if (this.countdown <= 0) {
            clearInterval(this.timer)
            this.buttonText = '获取验证码'
            this.countdown = 0
          } else {
            this.buttonText = `${this.countdown}s`
          }
        }, 1000)

        AlertDialog.show({
          title: '提示',
          message: '验证码已发送到您的邮箱，请注意查收',
          confirm: {
            value: '确定',
            action: () => {}
          }
        })
      } else {
        let errorMsg = '获取验证码失败，请稍后重试'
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
      console.error('获取验证码异常:', error)
      AlertDialog.show({
        title: '提示',
        message: '网络异常，请稍后重试',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
    } finally {
      this.isRequestingCode = false
    }
  }

  // 处理注册
  async handleRegister() {
    // 验证账号
    if (!this.account.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请输入账号',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    if (!this.validateAccount(this.account)) {
      AlertDialog.show({
        title: '提示',
        message: '账号格式不正确，只允许字母、数字和下划线，长度4-20位',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    // 验证密码
    if (!this.password.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请输入密码',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    if (!this.validatePassword(this.password)) {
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
    if (this.password !== this.confirmPassword) {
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

    // 验证邮箱
    if (!this.email.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请输入邮箱',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    if (!this.validateEmail(this.email)) {
      AlertDialog.show({
        title: '提示',
        message: '请输入正确的邮箱格式',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    // 验证验证码
    if (!this.verificationCode.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请输入邮箱验证码',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    // 验证协议
    if (!this.isAgreementChecked) {
      AlertDialog.show({
        title: '提示',
        message: '请阅读并同意用户协议',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }

    try {
      const registerParams: RegisterParams = {
        memberPwd: this.password,
        realeMail: this.email,
        param2: this.account,
        param3: this.verificationCode,
        param4: this.uuid
      };

      const response = await RequestAxios.post<RegisterResponse>('/register', registerParams);

      if (response && response.code === 200) {
        // 注册成功
        AlertDialog.show({
          title: '提示',
          message: '注册成功！请使用账号密码登录',
          confirm: {
            value: '确定',
            action: () => {
              // 跳转到登录页面
              router.back();
            }
          }
        })
      } else {
        // 注册失败
        let errorMsg = '注册失败，请稍后重试'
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
      console.error('注册异常:', error)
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
          Text('Register!')
            .fontSize(40)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2F77FB')
            .margin({ top: 10 })
          Text('欢迎注册')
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

      // 注册表单卡片 - 使用Scroll包装
      Scroll() {
        Column() {
          // 账号输入框
          Row() {
            Image('/img/loginIcon1.png').width(17).height(17).margin({ left: 16, right: 8 })
            TextInput({ placeholder: '请输入账号（4-20位字母数字下划线）', text: this.account })
              .backgroundColor('#fff')
              .borderRadius(24)
              .height(48)
              .fontSize(16)
              .padding({ left: 0, right: 0 })
              .onChange((value: string) => {
                this.account = value
              })
          }
          .backgroundColor('#fff')
          .border({ color: '#2979FF', width: 1 })
          .borderRadius(24)
          .height(48)
          .margin({ top: 16, bottom: 12 })
          .align(Alignment.Center)

          // 密码输入框
          Row() {
            Image('/img/loginIcon2.png').width(17).height(17).margin({ left: 16, right: 8 })
            TextInput({ placeholder: '请输入密码（至少6位含字母数字）', text: this.password })
              .backgroundColor('#fff')
              .borderRadius(24)
              .height(48)
              .fontSize(16)
              .type(this.isPasswordVisible ? InputType.Normal : InputType.Password)
              .padding({ left: 0, right: 40 })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.password = value
              })
            

          }
          .backgroundColor('#fff')
          .border({ color: '#2979FF', width: 1 })
          .borderRadius(24)
          .height(48)
          .margin({ bottom: 12 })
          .align(Alignment.Center)

          // 确认密码输入框
          Row() {
            Image('/img/loginIcon2.png').width(17).height(17).margin({ left: 16, right: 8 })
            TextInput({ placeholder: '请再次输入密码', text: this.confirmPassword })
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
          .margin({ bottom: 12 })
          .align(Alignment.Center)

          // 邮箱输入框
          Row() {
            Image('/img/loginIcon1.png').width(17).height(17).margin({ left: 16, right: 8 })
            TextInput({ placeholder: '请输入邮箱', text: this.email })
              .backgroundColor('#fff')
              .borderRadius(24)
              .height(48)
              .fontSize(16)
              .padding({ left: 0, right: 0 })
              .onChange((value: string) => {
                this.email = value
              })
          }
          .backgroundColor('#fff')
          .border({ color: '#2979FF', width: 1 })
          .borderRadius(24)
          .height(48)
          .margin({ bottom: 12 })
          .align(Alignment.Center)

          // 邮箱验证码输入框
          Row() {
            Image('/img/loginIcon2.png').width(17).height(17).margin({ left: 16, right: 8 })
            TextInput({ placeholder: '请输入邮箱验证码', text: this.verificationCode })
              .backgroundColor('#fff')
              .borderRadius(0)
              .height(48)
              .width('45%')
              .fontSize(16)
              .padding({ left: 0, right: 0 })
              .onChange((value: string) => {
                this.verificationCode = value
              })
            Button(this.buttonText)
              .fontColor(this.countdown > 0 ? '#999999' : '#2979FF')
              .backgroundColor('#fff')
              .fontSize(16)
              .width(120)
              .height(36)
              .margin({ right: 16, left: 8 })
              .enabled(this.countdown === 0 && !this.isRequestingCode)
              .onClick(() => {
                this.startCountdown()
              })
          }
          .backgroundColor('#fff')
          .border({ color: '#2979FF', width: 1 })
          .borderRadius(24)
          .height(48)
          .margin({ bottom: 12 })
          .align(Alignment.Center)

          // 返回登录
          Row() {
            Text('已有账号？')
              .fontColor('#666666')
              .fontSize(14)

            Text('立即登录')
              .fontColor('#2979FF')
              .fontSize(14)
              .onClick(() => {
                // 返回登录页面
                router.back();
              })
          }
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 12 })

          // 注册按钮
          Button('注册')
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
            .margin({ bottom: 12 })
            .onClick(() => {
              this.handleRegister()
            })

          // 协议勾选
          Row() {
            Checkbox()
              .width(17)
              .height(17)
              .margin({ right: 8 })
              .select(this.isAgreementChecked)
              .onChange((value: boolean) => {
                this.isAgreementChecked = value
              })
            Text('我已经阅读并同意').fontColor('#BDBDBD').fontSize(14)
            Text('《隐私政策》').fontColor('#2979FF').fontSize(14)
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/my/PrivacyPolicy'
                })
              })
            Text('与').fontColor('#BDBDBD').fontSize(14)
            Text('《服务条款》').fontColor('#2979FF').fontSize(14)
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/my/TermService'
                })
              })
          }
          .margin({ bottom: 16 })
          .align(Alignment.Center)
        }
      }
      .backgroundColor('rgba(255,255,255,0.5)')
      .borderRadius(32)
      .padding(20)
      .margin({ left: 16, right: 16, top: -40 })
      .shadow({ color: '#00000020', radius: 24, offsetY: 8 })
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }
    .backgroundImage('/img/loginBack.png')
    .width('100%')
    .height('100%')

  }
} 