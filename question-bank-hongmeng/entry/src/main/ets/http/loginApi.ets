import { httpRequest } from './http';

interface getEmailCodeEmit {
  email: string;
  codeType: number;
}

// 定义重置密码参数接口
interface ResetPasswordParams {
  password: string;     // 新密码
  rePassword: string;   // 重复新密码
  token: string;        // 验证邮箱验证码接口返回的token
}

// 定义账号密码登录参数接口
interface AccountLoginParams {
  account: string;
  password: string;
  accountType: number;
}

// 定义注册参数接口
interface RegisterParams {
  memberPwd: string;  // 密码
  realeMail: string;  // 邮箱
  param2: string;     // 账号
  param3: string;     // 邮箱验证码
  param4: string;     // uuid（获取验证码时返回的uuid）
}

// 定义登录参数接口
interface LoginParams {
  account: string;
  accountType: number;
  code: string;
  uuid: string;
}

interface response {
  code: number;
  msg?: string;
  data?: object;
}

// 获取验证码
export async function getEmailCode(email: string): Promise<response> {
  try {
    const params: getEmailCodeEmit = { 
      email,
      codeType: 2
    };
    const res = await httpRequest('/getEmailCode', params, 'get');
    console.info('GET请求成功:', JSON.stringify(res));
    // 从HttpResponse中提取响应数据
    return res.result as response;
  } catch (error) {
    console.error('GET请求失败:', JSON.stringify(error));
    return {
      code: -1,
      msg: error instanceof Error ? error.message : '未知错误'
    };
  }
}

// 重置密码
export async function resetPassword(resetPasswordParams: ResetPasswordParams): Promise<response> {
  try {
    const res = await httpRequest('/resetPwd', resetPasswordParams, 'get');
    console.info('重置密码请求成功:', JSON.stringify(res));
    // 从HttpResponse中提取响应数据
    return res.result as response;
  } catch (error) {
    console.error('重置密码请求失败:', JSON.stringify(error));
    return {
      code: -1,
      msg: error instanceof Error ? error.message : '重置密码失败'
    };
  }
}

// 账号密码登录
export async function loginByAccount(accountLoginParams: AccountLoginParams): Promise<response> {
  try {
    const res = await httpRequest('/loginByAccount', accountLoginParams, 'get');
    console.info('账号密码登录请求成功:', JSON.stringify(res));
    // 从HttpResponse中提取响应数据
    return res.result as response;
  } catch (error) {
    console.error('账号密码登录请求失败:', JSON.stringify(error));
    return {
      code: -1,
      msg: error instanceof Error ? error.message : '登录失败'
    };
  }
}

// 用户注册
export async function register(registerParams: RegisterParams): Promise<response> {
  try {
    const res = await httpRequest('/register', registerParams, 'post');
    console.info('注册请求成功:', JSON.stringify(res));
    // 从HttpResponse中提取响应数据
    return res.result as response;
  } catch (error) {
    console.error('注册请求失败:', JSON.stringify(error));
    return {
      code: -1,
      msg: error instanceof Error ? error.message : '注册失败'
    };
  }
}

// 用户登录（邮箱验证码登录）
export async function login(loginParams: LoginParams): Promise<response> {
  try {
    const res = await httpRequest('/login', loginParams, 'post');
    console.info('邮箱验证码登录请求成功:', JSON.stringify(res));
    // 从HttpResponse中提取响应数据
    return res.result as response;
  } catch (error) {
    console.error('邮箱验证码登录请求失败:', JSON.stringify(error));
    return {
      code: -1,
      msg: error instanceof Error ? error.message : '登录失败'
    };
  }
}