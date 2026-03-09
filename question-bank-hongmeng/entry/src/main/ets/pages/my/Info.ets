import { Navbar } from '../navbar';
import { RequestAxios } from '../../http/axios';


import fs from '@ohos.file.fs';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { promptAction } from '@kit.ArkUI';

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

// 定义用户信息接口
interface UserInfo {
  memberNo: string;
  memberLogo: string;
  nickName: string;
  param1: string;
  memberSex: number;
}

// 定义上传图片响应接口
interface UploadImageResponse {
  code: number;
  msg: string;
  data: string;
}

@Entry
@Component
struct Info {
  @State userInfo: UserInfo = {
    memberNo: '',
    memberLogo: '/img/tx.png',
    nickName: '',
    param1: '',
    memberSex: 0
  }
  @State sex: string = ''
  @State isUploading: boolean = false; // 是否正在上传

  aboutToAppear() {
    this.getUserInfo();
  }

  // 获取用户信息
  async getUserInfo() {
    try {
      const response = await RequestAxios.get<ApiResponse<UserInfo>>('/service/member/getMeberInfo');
      if (response) {
        this.userInfo = response.data;
        this.sex = this.userInfo.memberSex == 0 ? '女' : '男'
      }
    } catch (error) {
      console.error('获取用户信息失败:', error);
    }
  }

  // 保存用户信息
  async saveUserInfo() {
    try {
      this.userInfo.memberSex = this.sex === '男' ? 1 : 0
      const response = await RequestAxios.put<ApiResponse<UserInfo>>('/service/member/edit', this.userInfo);
      console.log(JSON.stringify(response))
      if (response.code == 200) {
        // 保存成功后返回上一页
        AlertDialog.show({
          title: '提示',
          message: '保存成功',
          confirm: {
            value: '确定',
            action: () => {
              this.getUserInfo();
            }
          }
        });
      }
    } catch (error) {
      console.error('保存用户信息失败:', error);
    }
  }

  // 选择并上传图片
  async selectAndUploadImage() {
    try {
      this.isUploading = true;
      
      // 1. 选择图片
      const opts = new photoAccessHelper.PhotoSelectOptions();
      opts.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      opts.maxSelectNumber = 1;
      const photoPicker = new photoAccessHelper.PhotoViewPicker();
      const photos = await photoPicker.select(opts);
      
      if (!photos.photoUris || photos.photoUris.length === 0) {
        promptAction.showToast({ message: '未选择图片' });
        return;
      }

      // 2. 处理图片
      const selectedImageUri = photos.photoUris[0];
        const file = fs.openSync(selectedImageUri, fs.OpenMode.READ_ONLY);
      const cacheDir = getContext().cacheDir;
      const filetype = 'jpg';
      const filename = Date.now() + '.' + filetype;
      const fullPath = cacheDir + '/' + filename;

      // 3. 复制图片到缓存
      fs.copyFileSync(file.fd, fullPath);

      // 4. 上传图片
      const result = await RequestAxios.uploadImage(fullPath, filename, filetype);
      const response: UploadImageResponse = JSON.parse(result.body.toString());

      // 5. 更新用户头像
      if (response.code === 200 && response.data) {
        this.userInfo.memberLogo = response.data;
        promptAction.showToast({ message: '头像上传成功' });
      } else {
        promptAction.showToast({ message: response.msg || '头像上传失败' });
      }
    } catch (error) {
      console.error('上传图片失败:', error);
      promptAction.showToast({ message: '上传失败: ' + error.message });
    } finally {
      this.isUploading = false;
    }
  }

  build() {
    Stack() {
      Navbar({ title: '个人信息', bColor: '#5CAEFF', textColor: '#ffffff' })
      Column() {
        Blank()
          .width('100%')
          .height(56)
        // 头像
        Stack() {
        Image(this.userInfo.memberLogo)
          .width(80)
          .height(80)
          .borderRadius(40)
          .margin({ top: 20, bottom: 10 })
          
          if (this.isUploading) {
            LoadingProgress()
              .width(40)
              .height(40)
              .position({ x: 20, y: 20 })
          }
        }
          .onClick(() => {
          if (!this.isUploading) {
            this.selectAndUploadImage();
          }
          })

        // 用户信息
        Column() {
          Row() {
            Text('昵称')
              .fontSize(16)
              .width('30%')
            TextInput({ text: this.userInfo.nickName })
              .width('70%')
              .onChange((value: string) => {
                this.userInfo.nickName = value
              })
          }
          .width('100%')
          .padding(15)
          .backgroundColor('#FFFFFF')
          .margin({ top: 20 })

          Row() {
            Text('用户ID')
              .fontSize(16)
              .width('30%')
            Text(this.userInfo.memberNo)
              .width('70%')
          }
          .width('100%')
          .padding(15)
          .backgroundColor('#FFFFFF')
          .margin({ top: 1 })

          Row() {
            Text('个性签名')
              .fontSize(16)
              .width('30%')
            TextInput({ text: this.userInfo.param1 })
              .width('70%')
              .onChange((value: string) => {
                this.userInfo.param1 = value
              })
          }
          .width('100%')
          .padding(15)
          .backgroundColor('#FFFFFF')
          .margin({ top: 1 })

          Row() {
            Text('性别')
              .fontSize(16)
              .width('30%')
            Select([
              { value: '男', text: '男' } as SelectOption,
              { value: '女', text: '女' } as SelectOption
            ])
              .selected(this.userInfo.memberSex)
              .value(this.sex.toString())
              .width('70%')
              .onSelect((index: number, value: string) => {
                this.sex = value
              })
          }
          .width('100%')
          .padding(15)
          .backgroundColor('#FFFFFF')
          .margin({ top: 1 })
        }
        .width('100%')

        // 保存按钮
        Button('保存')
          .width('90%')
          .height(50)
          .margin({ top: 30 })
          .onClick(() => {
            this.saveUserInfo();
          })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')
    }
  }
}