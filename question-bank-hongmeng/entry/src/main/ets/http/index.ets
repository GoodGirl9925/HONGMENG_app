import { httpRequest } from './http';

// 定义请求参数类型
interface ProvinceParams {
  pname: string;
}

interface UserParams {
  name: string;
  age: number;
}

interface UpdateUserParams {
  name?: string;
  age?: number;
}

/**
 * 示例：发送GET请求
 * @param province 省份名称
 */
export async function getProvinceData(province: string) {
  try {
    const params: ProvinceParams = { pname: province };
    const result = await httpRequest('https://api.example.com/data', params, 'get');
    console.info('GET请求成功:', JSON.stringify(result));
    return result;
  } catch (error) {
    console.error('GET请求失败:', error);
    return error;
  }
}

/**
 * 示例：发送POST请求
 * @param name 用户名
 * @param age 年龄
 */
export async function createUser(name: string, age: number) {
  try {
    const params: UserParams = { name, age };
    const result = await httpRequest(
      'https://api.example.com/users',
      params,
      'post'
    );
    console.info('POST请求成功:', JSON.stringify(result));
    return result;
  } catch (error) {
    console.error('POST请求失败:', error);
    return error;
  }
}

/**
 * 示例：发送PUT请求
 * @param id 用户ID
 * @param data 更新数据
 */
export async function updateUser(id: number, data: UpdateUserParams) {
  try {
    const result = await httpRequest(
      `https://api.example.com/users/${id}`,
      data,
      'put'
    );
    console.info('PUT请求成功:', JSON.stringify(result));
    return result;
  } catch (error) {
    console.error('PUT请求失败:', error);
    return error;
  }
}

/**
 * 示例：发送DELETE请求
 * @param id 用户ID
 */
export async function deleteUser(id: number) {
  try {
    const result = await httpRequest(
      `https://api.example.com/users/${id}`,
      '',
      'delete'
    );
    console.info('DELETE请求成功:', JSON.stringify(result));
    return result;
  } catch (error) {
    console.error('DELETE请求失败:', error);
    return error;
  }
}
