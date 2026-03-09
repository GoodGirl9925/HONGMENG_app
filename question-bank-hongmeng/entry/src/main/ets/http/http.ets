// 1. 导入模块
import { http } from '@kit.NetworkKit'

// 2. 创建请求对象
const req = http.createHttp();

/**
 * 将字符串HTTP方法转换为http.RequestMethod枚举
 * @param method 字符串形式的HTTP方法
 * @returns http.RequestMethod 对应的枚举值
 */
function convertHttpMethod(method: string): http.RequestMethod {
  switch (method.toLowerCase()) {
    case 'get':
      return http.RequestMethod.GET;
    case 'post':
      return http.RequestMethod.POST;
    case 'put':
      return http.RequestMethod.PUT;
    case 'delete':
      return http.RequestMethod.DELETE;
    default:
      return http.RequestMethod.GET;
  }
}

/**
 * 封装HTTP请求方法
 * @param url 请求地址
 * @param params 请求参数
 * @param method 请求方法（支持字符串或枚举）
 * @returns Promise<http.HttpResponse> 返回请求结果
 */
export function httpRequest(
  url: string,
  params: Object,
  method: string
): Promise<http.HttpResponse> {
  // 如果method是字符串，转换为对应的枚举值
  const requestMethod = typeof method === 'string' ? convertHttpMethod(method) : method;

  return new Promise((resolve, reject) => {
    req.request('http://172.25.214.219:8080/' + url, { // 本地后端地址，若使用真机/模拟器请改为本机局域网IP
      method: requestMethod,
      expectDataType: http.HttpDataType.OBJECT,
      header: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'x-token': '12cEB2RtJIGAqTo8QkmS4zNfMRBAamUl'
      },
      extraData: params
    })
      .then((res: http.HttpResponse) => {
        resolve(res);
      })
      .catch((err: Error) => {
        reject(err);
      });
  });
}