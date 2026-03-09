import { RequestAxios } from '../http/axios';
import router from '@ohos.router';
import { saveLoginInfo, getLoginInfo } from './StorageService'

// 定义验证码响应接口
interface EmailCodeResponse {
  code: number;
  msg?: string;
  data?: EmailCodeData;
}

// 定义数据接口，使用具体属性替代索引签名
interface EmailCodeData {
  email?: string;
  code?: string;
  expireTime?: number;
  accountType?: number; // 添加accountType
  uuid?: string; // 添加uuid
  // 添加其他可能的属性
}

// 定义请求参数接口
interface EmailCodeParams {
  email: string;
  codeType: number; // 增加验证码类型参数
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

// 定义错误接口，使用命名接口而非对象字面量
interface ApiError {
  message: string;
  response?: ErrorResponse;
}

// 定义账号密码登录参数接口
interface AccountLoginParams {
  account: string;
  password: string;
  accountType: number; // 添加账号类型参数
}

// 定义登录参数接口
interface LoginParams {
  account: string;
  accountType: number;
  code: string;
  uuid: string;
}

// 定义登录响应接口
interface LoginResponse {
  code: number;
  msg?: string;
  data?: Object;
}

@Entry
@Component
struct Login {
  @State countdown: number = 0
  @State buttonText: string = '获取验证码'
  @State email: string = ''
  @State verificationCode: string = ''
  @State isAgreementChecked: boolean = false
  @State isRequestingCode: boolean = false
  @State accountType: number = 0 // 添加accountType状态
  @State uuid: string = '' // 添加uuid状态
  @State loginType: 'email' | 'account' = 'email' // 登录方式：邮箱验证码或账号密码
  @State account: string = '' // 账号
  @State password: string = '' // 密码
  @State isPasswordVisible: boolean = false // 密码是否可见
  @State isLogging: boolean = false // 是否正在登录中
  private timer: number = -1

  // 页面即将显示时的生命周期方法
  async aboutToAppear() {
    // 检查本地缓存中的用户信息
    try {
      const userInfo = await getLoginInfo('token', '');
      
      // 如果用户信息存在且不为空，说明已登录
      if (userInfo && userInfo.toString().trim() !== '') {
        console.info('检测到用户已登录，自动跳转到首页');
        
        // 关闭当前界面并跳转到首页
        router.replaceUrl({
          url: 'pages/Index'
        });
        return;
      }
      
      console.info('用户未登录，显示登录界面');
    } catch (error) {
      console.error('检查用户登录状态失败:', error);
      // 如果检查失败，继续显示登录界面
    }
  }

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
          action: () => {
            console.info('点击确定')
          }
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
          action: () => {
            console.info('邮箱格式错误')
          }
        }
      })
      return
    }

    this.isRequestingCode = true // 开始请求，设置状态

    try {
      // 使用axios调用获取验证码接口
      const params: EmailCodeParams = { 
        email: this.email,
        codeType: 1 // 固定传递 codeType 为 2
      };
      const response = await RequestAxios.get<EmailCodeResponse>('getEmailCode', params)

      console.info('验证码请求响应:', JSON.stringify(response))

      // 处理响应
      if (response && response.code === 200) {
        // 保存accountType和uuid
        if (response.data) {
          this.accountType = response.data.accountType || 0;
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
          message: '验证码已发送，请注意查收',
          confirm: {
            value: '确定',
            action: () => {
              console.info('验证码已发送成功')
            }
          }
        })
      } else {
        // 处理失败情况
        let errorMsg = '获取验证码失败，请稍后重试'
        if (response && response.msg) {
          errorMsg = response.msg
        }

        AlertDialog.show({
          title: '提示',
          message: errorMsg,
          confirm: {
            value: '确定',
            action: () => {
              console.info('获取验证码失败:', errorMsg)
            }
          }
        })
      }
    } catch (error) {
      console.log(error)
      const err = error as ApiError;
      console.error('获取验证码异常:', err.message)
      // 显示错误提示
      AlertDialog.show({
        title: '提示',
        message: '网络异常，请稍后重试',
        confirm: {
          value: '确定',
          action: () => {
            console.info('网络异常')
          }
        }
      })
    } finally {
      this.isRequestingCode = false // 请求结束，重置状态
    }
  }

  // 账号密码登录处理
  async handleAccountLogin() {
    // 防止重复点击
    if (this.isLogging) {
      return
    }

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

    // 设置登录中状态
    this.isLogging = true

    try {
      const accountLoginParams: AccountLoginParams = {
        account: this.account,
        password: this.password,
        accountType: 2 // 固定设置为 2
      };

      const response = await RequestAxios.get<LoginResponse>('loginByAccount', accountLoginParams);

      if (response && response.code === 200) {
        // 登录成功处理
        try {
          // 存储token
          saveLoginInfo('token', JSON.stringify(response.data))

          AlertDialog.show({
            title: '提示',
            message: '登录成功',
            confirm: {
              value: '确定',
              action: () => {
                console.info('登录成功')
                // 跳转到首页
                router.pushUrl({
                  url: 'pages/Index'
                })
              }
            }
          })
        } catch (error) {
          console.error('存储token失败:', error);
        }
      } else {
        // 登录失败处理
        let errorMsg = '登录失败，请稍后重试'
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
      console.error('登录异常:', error)
      AlertDialog.show({
        title: '提示',
        message: '网络异常，请稍后重试',
        confirm: {
          value: '确定',
          action: () => {}
        }
      })
    } finally {
      // 重置登录中状态
      this.isLogging = false
    }
  }

  // 邮箱验证码登录处理（原handleLogin函数重命名）
  async handleEmailLogin() {
    // 防止重复点击
    if (this.isLogging) {
      return
    }

    if (!this.email.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请输入邮箱',
        confirm: {
          value: '确定',
          action: () => {
            console.info('点击确定')
          }
        }
      })
      return
    }
    if (!this.verificationCode.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请输入验证码',
        confirm: {
          value: '确定',
          action: () => {
            console.info('点击确定')
          }
        }
      })
      return
    }
    if (!this.isAgreementChecked) {
      AlertDialog.show({
        title: '提示',
        message: '请阅读并同意用户协议',
        confirm: {
          value: '确定',
          action: () => {
            console.info('点击确定')
          }
        }
      })
      return
    }

    // 设置登录中状态
    this.isLogging = true

    try {
      const loginParams: LoginParams = {
        account: this.email,
        accountType: 2, // 固定设置为 2
        code: this.verificationCode,
        uuid: this.uuid
      };

      const response = await RequestAxios.post<LoginResponse>('/login', loginParams);

      if (response && response.code === 200) {
        // 登录成功处理
        try {
          // 存储token
          saveLoginInfo('token', JSON.stringify(response.data))

          AlertDialog.show({
            title: '提示',
            message: '登录成功',
            confirm: {
              value: '确定',
              action: () => {
                console.info('登录成功')
                // 跳转到首页
                router.pushUrl({
                  url: 'pages/Index'
                })
              }
            }
          })
        } catch (error) {
          console.error('存储token失败:', error);
        }
      } else {
        // 登录失败处理
        let errorMsg = '登录失败，请稍后重试'
        if (response && response.msg) {
          errorMsg = response.msg
        }

        AlertDialog.show({
          title: '提示',
          message: errorMsg,
          confirm: {
            value: '确定',
            action: () => {
              console.info('登录失败:', errorMsg)
            }
          }
        })
      }
    } catch (error) {
      console.error('登录异常:', error)
      AlertDialog.show({
        title: '提示',
        message: '网络异常，请稍后重试',
        confirm: {
          value: '确定',
          action: () => {
            console.info('网络异常')
          }
        }
      })
    } finally {
      // 重置登录中状态
      this.isLogging = false
    }
  }

  build() {
    Column({ space: 0 }) {

      // 欢迎语
      Row() {
        Column() {
          Text('Hello!')
            .fontSize(40)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2F77FB')
            .margin({ top: 10 })
          Text('欢迎登录')
            .fontSize(22)
            .fontColor('#2F77FB')
            .margin({ bottom: 20 })
        }
        .align(Alignment.Start)
        .margin({ left: 32 })

        // 顶部插画
        Image('/img/loginTop.png')
          .width(280)
          .height(280)
          .margin({ top: 48, bottom: 8 })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .align(Alignment.Center)

      // 登录表单卡片
      Column() {
        // 账号密码登录输入框
        Column() {
          // 账号输入框
          Row() {
            Image('/img/loginIcon1.png').width(17).height(17).margin({ left: 16, right: 8 })
            TextInput({ placeholder: '请输入账号', text: this.account })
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
          .margin({ bottom: 16 })
          .align(Alignment.Center)

          // 密码输入框
          Row() {
            Image('/img/loginIcon2.png').width(17).height(17).margin({ left: 16, right: 8 })
            TextInput({ placeholder: '请输入密码', text: this.password })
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
          .margin({ bottom: 8 })
          .align(Alignment.Center)
        }

        // 忘记密码和注册账号
        Row() {
          Text('忘记密码?')
            .fontColor('#2979FF')
            .fontSize(14)
            .onClick(() => {
              // 跳转到重置密码页面
              router.pushUrl({
                url: 'pages/ResetPassword',
                params: {
                  token: '' // 这里需要先通过验证邮箱获取token，暂时传空字符串
                }
              }).catch((error: Error) => {
                console.error('跳转到重置密码页面失败：', error);
                AlertDialog.show({
                  title: '提示',
                  message: '页面跳转失败，请重试',
                  confirm: {
                    value: '确定',
                    action: () => {}
                  }
                })
              })
            })

          Text('注册账号')
            .fontColor('#2979FF')
            .fontSize(14)
            .onClick(() => {
              // 跳转到注册页面
              router.pushUrl({
                url: 'pages/Register'
              })
            })
        }
        .width('100%')
        .padding({ left: 8, right: 8 })
        .margin({ top: 8, bottom: 16,left:10 })

        // 登录按钮
        Button(this.isLogging ? '登录中...' : '登录')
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
          .margin({ top: 8, bottom: 16 })
          .enabled(!this.isLogging) // 登录中时禁用按钮
          .onClick(() => {
            // 直接调用账号密码登录
            this.handleAccountLogin()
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
        .margin({ top: 8, bottom: 8 })
        .align(Alignment.Center)

        // 注册按钮
        // Button('注册')
        //   .backgroundColor('#F5F5F5')
        //   .fontColor('#BDBDBD')
        //   .fontSize(20)
        //   .borderRadius(24)
        //   .width(300)
        //   .height(48)
        //   .margin({ top: 32, left: 32, right: 32 })
      }
      .backgroundColor('rgba(255,255,255,0.5)')
      .borderRadius(32)
      .padding(24)
      .margin({ left: 16, right: 16, top: -85 })
      .shadow({ color: '#00000020', radius: 24, offsetY: 8 })
    }
    .backgroundImage('/img/loginBack.png')
    .width('100%')
    .height('100%')
    .align(Alignment.Center)
  }
}

