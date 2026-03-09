import axios, { AxiosError, AxiosResponse, InternalAxiosRequestConfig, AxiosHeaders } from '@ohos/axios';
import { promptAction } from '@kit.ArkUI';
import { getLoginInfo,clearLoginInfo } from '../pages/StorageService'

import router from '@ohos.router'
import request from '@ohos.request'

// 创建Axios实例
export const instance = axios.create({
  // 请求基地址 替换为自己项目的请求基地址
  baseURL: 'http://172.25.214.219:8080', // 本机局域网IP，真机/模拟器通过此地址访问后端
});

// 请求拦截器  发请求之前进入这里
instance.interceptors.request.use(async (config: InternalAxiosRequestConfig) => {
  // 注入请求头
  if (!config.headers) {
    config.headers = new AxiosHeaders(); // 使用 AxiosHeaders 初始化
  }

  // 设置Content-Type
  config.headers['Content-Type'] = 'application/json';

  // 从storage获取token，注入到 x-token 请求头（本地后端鉴权用）
  const token = await getLoginInfo('token', '')
  if (token) {
    const jwtToken: string = JSON.parse(JSON.parse(JSON.stringify(token)));
    config.headers['x-token'] = jwtToken;
    config.headers['Authorization'] = jwtToken;
  }

  if(config.url === '/service/member/uploadImg'){
    config.headers['Content-Type'] =  'multipart/form-data'
  }

  // 打印完整请求信息
  //   console.log('Request URL:', config.url);
  //   console.log('Request Method:', config.method);
  //   console.log('Request Headers:', config.headers);
  //   console.log('Request Data:', config.data);
   console.log('请求调试打印=====',JSON.stringify(config, null, 2))

  return config;

  return config;
}, (error: AxiosError) => {
  return Promise.reject(error);
});

// 响应拦截器
instance.interceptors.response.use((response: AxiosResponse) => {
  // 响应成功进入这里
  console.log('请求结果调试=====',JSON.stringify(response, null, 2))
  console.log(JSON.stringify(response, null, 2));
  // 这里根据自己业务码进行判断  比如code为'ok'则返回数据  否则弹出错误提示
  if (response.data.code === 401) {
    clearLoginInfo('token')
    router.pushUrl({
      url: 'pages/Login'
    })
    promptAction.showToast({ message: '登录失败，请检查账号密码后重新登录！！' });
    return Promise.reject(new Error('登录失败，请检查账号密码后重新登录！！'));
  }
  if (response.data.code === 200) {
    console.log(response.data)
    return response.data;
  }

  // 提示错误信息  msg字段根据自己服务端返回的字段进行修改
  promptAction.showToast({ message: response.data.msg });
  return Promise.reject(new Error(response.data.msg));
}, (error: AxiosError) => {
  console.log('请求报错===',JSON.stringify(error, null, 2))

  // 请求失败进入这里
  console.log(JSON.stringify(error, null, 2));
  // 这里可以根据自己的业务逻辑进行修改 比如判断错误码进行错误提示 401 404 等等
  const res = error.response?.data as object;
  if (res) {
    // 提示服务端返回的错误信息
    promptAction.showToast({ message: res["msg"] });
  }
  return Promise.reject(error);
});

// 定义上传图片的返回类型
class UploadData {
  url: string = '';
  width: number = 0;
  height: number = 0;
  size: number = 0;
  type: string = '';
}

interface UploadBody {
  code: number;
  msg: string;
  data: string;
}


class UploadResponse {
  code: number = 0;
  msg: string = '';
  data: UploadData = new UploadData();
  body: UploadBody = {} as UploadBody; // 使用具体的接口
}

export class RequestAxios {
  // get请求
  static get<T>(url: string, params?: object): Promise<T> {
    return instance.get<null, T>(url, { params });
  }

  // post请求
  static post<T>(url: string, data?: object): Promise<T> {
    return instance.post<null, T>(url, data);
  }

  // delete请求
  static delete<T>(url: string, data?: object): Promise<T> {
    return instance.delete<null, T>(url, { data });
  }

  // put请求
  static put<T>(url: string, data?: object): Promise<T> {
    return instance.put<null, T>(url, data);
  }

  // 上传图片请求
  static async uploadImage(filePath: string, fileName: string, fileType: string): Promise<UploadResponse> {
    try {
      const token = await getLoginInfo('token', '');
      const uploader = await request.uploadFile(getContext(), {
        url: instance.defaults.baseURL + '/service/member/uploadImg',
        method: 'PUT',
        header: {
          'Content-Type': 'multipart/form-data',
          'Authorization': token ? JSON.parse(JSON.parse(JSON.stringify(token))) : '',
          'x-token': token ? JSON.parse(JSON.parse(JSON.stringify(token))) : ''
        },
        files: [{
          filename: fileName,
          type: fileType,
          name: 'file',
          uri: `internal://cache/${fileName}`
        }],
        data: []
      });

      return new Promise<UploadResponse>((resolve, reject) => {
        // 监控上传进度
        uploader.on('progress', (uploadSize, totalSize) => {
          console.log('上传进度--->', uploadSize, totalSize);
        });

        // 监控上传错误
        uploader.on('fail', (err) => {
          console.log('上传错误--->', JSON.stringify(err));
          reject(err);
        });

        // 获取服务器返回数据
        uploader.on('headerReceive', (res) => {
          console.log('上传结果--->', JSON.stringify(res));
          resolve(res as UploadResponse);
        });
      });
    } catch (error) {
      console.error('上传图片失败:', error);
      return Promise.reject(error);
    }
  }

  // 上传真题练习图片请求
  static async uploadImageQuestion(filePath: string, fileName: string, fileType: string): Promise<UploadResponse> {
    try {
      const token = await getLoginInfo('token', '');
      const uploader = await request.uploadFile(getContext(), {
        url: instance.defaults.baseURL + '/service/question/uploadFiles',
        method: 'PUT',
        header: {
          'Content-Type': 'multipart/form-data',
          'Authorization': token ? JSON.parse(JSON.parse(JSON.stringify(token))) : '',
          'x-token': token ? JSON.parse(JSON.parse(JSON.stringify(token))) : ''
        },
        files: [{
          filename: fileName,
          type: fileType,
          name: 'files',
          uri: `internal://cache/${fileName}`
        }],
        data: []
      });

      return new Promise<UploadResponse>((resolve, reject) => {
        // 监控上传进度
        uploader.on('progress', (uploadSize, totalSize) => {
          console.log('上传进度--->', uploadSize, totalSize);
        });

        // 监控上传错误
        uploader.on('fail', (err) => {
          console.log('上传错误--->', JSON.stringify(err));
          reject(err);
        });

        // 获取服务器返回数据
        uploader.on('headerReceive', (res) => {
          console.log('上传结果--->', JSON.stringify(res));
          resolve(res as UploadResponse);
        });
      });
    } catch (error) {
      console.error('上传图片失败:', error);
      return Promise.reject(error);
    }
  }
}