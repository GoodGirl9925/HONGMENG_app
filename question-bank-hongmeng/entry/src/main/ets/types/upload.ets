/**
 * 上传图片返回的数据类型
 */
export class UploadData {
  url: string = '';
  width: number = 0;
  height: number = 0;
  size: number = 0;
  type: string = '';
}

/**
 * 上传图片的响应类型
 */
export class UploadResponse {
  code: number = 0;
  msg: string = '';
  data: UploadData = new UploadData();

  constructor(code: number = 0, msg: string = '', data: UploadData = new UploadData()) {
    this.code = code;
    this.msg = msg;
    this.data = data;
  }
} 