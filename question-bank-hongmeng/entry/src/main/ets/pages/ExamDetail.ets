import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import { RequestAxios } from '../http/axios';
import web_webview from '@ohos.web.webview';
import { BusinessError, request } from '@kit.BasicServicesKit';
import { picker } from '@kit.CoreFileKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { buffer } from '@kit.ArkTS';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { getLoginInfo } from './StorageService';

// 定义路由参数接口
interface ExamDetailParams {
  examId: number;
}

// 定义试卷详情接口
interface ExamDetailInfo {
  examId: number;
  examName: string;
  subject: string;
  subjectId: number;
  subjectName: string;
  year: string;
  region: string;
  useRegion?: string; // 添加useRegion字段，可选
  ossUrl: string;
  answerOssPath: string;
  audioAttachmentPath: string | null;
  answerTime: number | null;
  sumRecords: number;
}

// 定义接口响应接口
interface ExamDetailResponse {
  code: number;
  msg: string;
  data: ExamDetailInfo;
}

// 定义上传答题卡响应接口
interface UploadAnswerResponse {
  code: number;
  msg: string;
  data: object | null;
}

// 定义图片上传响应接口
interface ImageUploadResponse {
  code: number;
  msg: string;
  data: string; // 图片URL
}



// 定义答题卡提交参数接口
interface SubmitAnswerParams {
  examId: number;
  answerTime: number;
  files: string;
}

// 定义上传文件项接口
interface UploadFileItem {
  filename: string;
  type: string;
  name: string;
  uri: string;
}

// 定义考试记录数据接口
interface ExamRecordData {
  recordId: number;
  examId: number;
  examName: string;
  subjectId: number;
  subjectName: string;
  answerTime: number | null;
  sumRecords: number | null;
  memberId: number;
  year: string;
  region: string;
  ossUrl: string;
  answerOssPath: string;
  memberRecords: object | null;
  memberTime: number;
  recordType: number;
  recordContent: string | null;
  recordStatics: object | null;
  memberPath: string;
  audioAttachmentPath: string | null;
  recordStatus: number;
}

// 定义headerReceive回调的响应接口
interface HeaderReceiveResponse {
  headers: object;
  body: string; // body是JSON字符串
}

// 定义解析后的响应数据接口
interface ParsedResponseData {
  code: number;
  msg: string;
  data: ExamRecordData;
}

@Entry
@Component
struct ExamDetail {
  // 接收路由参数
  @State examId: number = 0;
  // 试卷详情数据
  @State examDetail: ExamDetailInfo | null = null;
  @State loading: boolean = false;

  @State isPreviewVisible: boolean = false;
  controller: web_webview.WebviewController = new web_webview.WebviewController();

  @State downloadLog: string = '';

  @State isDownloading: boolean = false;
  @State downloadProgress: number = 0;

  // 添加上传答题卡相关状态
  @State isUploading: boolean = false;
  @State uploadedImages: string[] = []; // 已上传的图片路径

  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as ExamDetailParams;
    if (params) {
      this.examId = params.examId;
      console.info('接收到的试卷ID:', this.examId);
      // 获取试卷详情
      this.fetchExamDetail();
    }

    // 设置状态栏为透明
    try {
      const context = getContext(this) as common.UIAbilityContext;
      window.getLastWindow(context).then((win) => {
        win.setWindowSystemBarEnable(['status']);
        win.setWindowSystemBarProperties({
          statusBarColor: '#00000000',  // 完全透明
          navigationBarColor: '#FFFFFF',
          statusBarContentColor: '#000000',  // 状态栏内容为黑色
          navigationBarContentColor: '#000000'
        });
      }).catch(() => {
        console.error('设置状态栏失败');
      });
    } catch (error) {
      console.error('设置状态栏失败: ' + error);
    }
  }

  aboutToDisappear() {
    // 页面销毁时的清理工作
  }

  // 获取试卷详情
  async fetchExamDetail() {
    try {
      this.loading = true;
      const result = await RequestAxios.get<ExamDetailResponse>(`/service/exams/${this.examId}`);
      
      if (result.code === 200) {
        console.log('试卷详情==',JSON.stringify(result.data))
        this.examDetail = result.data;
        // 自动开始预览
        if (this.examDetail.ossUrl) {
          this.isPreviewVisible = true;
        }
      } else {
        promptAction.showToast({
          message: result.msg || '获取试卷详情失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('获取试卷详情失败:', error);
      promptAction.showToast({
        message: '获取试卷详情失败，请重试',
        duration: 2000
      });
    } finally {
      this.loading = false;
    }
  }

  // 返回上一页
  goBack(): void {
    // 检查是否已上传答题卡
    if (this.uploadedImages.length === 0) {
      // 显示提示对话框
      promptAction.showDialog({
        title: '⚠️ 提醒',
        message: '请完成答题后上传答题卡再进行退出。\n\n确定要退出吗？',
        buttons: [
          {
            text: '继续答题',
            color: '#2f77fb'
          },
          {
            text: '强制退出',
            color: '#ff0000'
          }
        ]
      }).then((result) => {
        if (result.index === 1) { // 用户选择强制退出
          this.forceExit();
        }
        // 用户选择继续答题，不做任何操作
      }).catch(() => {
        // 对话框关闭，不做任何操作
      });
    } else {
      // 已上传答题卡，直接退出
      this.forceExit();
    }
  }

  // 强制退出方法
  private forceExit(): void {
    router.back();
  }

  //关闭预览
  closePreview(): void {
    this.isPreviewVisible = false;
  }

  // 上传答题卡
  async uploadAnswerSheet() {
    try {
      this.isUploading = true;
      this.appendLogText('开始选择答题卡图片...');
      
      // 1. 选择图片
      const opts = new photoAccessHelper.PhotoSelectOptions();
      opts.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      opts.maxSelectNumber = 20; // 允许选择最多20张图片
      const photoPicker = new photoAccessHelper.PhotoViewPicker();
      const photos = await photoPicker.select(opts);
      
      if (!photos.photoUris || photos.photoUris.length === 0) {
        this.appendLogText('❌ 未选择图片');
        promptAction.showToast({ message: '未选择图片' });
        return;
      }

      this.appendLogText(`📸 已选择 ${photos.photoUris.length} 张图片，准备提交...`);

      // 2. 直接提交图片和数据到服务器
      const submitResult = await this.submitAnswerSheetWithFiles(photos.photoUris);

      if (submitResult) {
        this.uploadedImages = photos.photoUris; // 保存选择的图片URI
        this.appendLogText(`🎉 答题卡上传完成！共上传 ${photos.photoUris.length} 张图片`);
        
        // 显示AI批改引导提示
        promptAction.showDialog({
          title: '🤖 AI智能批改',
          message: `答题卡上传成功！\n\n📋 本次批改使用AI智能体批改\n⏱️ 预计需要3-5分钟完成\n📊 请在「考试记录」中查看考试结果\n\n感谢您的耐心等待！`,
          buttons: [
            {
              text: '我知道了',
              color: '#2f77fb'
            }
          ]
        }).then(() => {
          // 用户点击确认后显示简短提示
          promptAction.showToast({
            message: `答题卡上传成功！共上传 ${photos.photoUris.length} 张图片`,
            duration: 2000 
          });
        }).catch(() => {
          // 弹窗关闭，显示简短提示
    promptAction.showToast({
          message: `答题卡上传成功！共上传 ${photos.photoUris.length} 张图片`,
            duration: 2000 
          });
        });
      } else {
        this.appendLogText('❌ 答题卡提交失败');
        promptAction.showToast({ message: '答题卡提交失败，请重试' });
      }

    } catch (error) {
      console.error('上传答题卡失败:', error);
      this.appendLogText(`❌ 上传失败: ${error.message || error}`);
      promptAction.showToast({ message: '上传失败: ' + (error.message || error) });
    } finally {
      this.isUploading = false;
    }
  }

  // 将图片文件和数据一起提交到服务器
  async submitAnswerSheetWithFiles(imageUris: string[]): Promise<boolean> {
    try {
      this.appendLogText('📋 提交参数:');
      this.appendLogText(`examId: ${this.examId}`);
      this.appendLogText(`图片数量: ${imageUris.length} 张`);

      // 获取token
      const token = await getLoginInfo('token', '');
      
      // 处理图片文件
      const cacheDir = getContext().cacheDir;
      const filesList: Array<UploadFileItem> = [];
      
      for (let i = 0; i < imageUris.length; i++) {
        const selectedImageUri = imageUris[i];
        this.appendLogText(`正在处理第 ${i + 1} 张图片...`);

        try {
          // 打开图片文件
          const file = fs.openSync(selectedImageUri, fs.OpenMode.READ_ONLY);
          const filetype = 'jpg';
          const filename = `answer_sheet_${Date.now()}_${i}.${filetype}`;
          const fullPath = cacheDir + '/' + filename;

          // 复制图片到缓存目录
          fs.copyFileSync(file.fd, fullPath);
          fs.closeSync(file);

          // 添加到文件列表
          filesList.push({
            filename: filename,
            type: filetype,
            name: 'files', // 表单字段名为 files
            uri: `internal://cache/${filename}`
          });

          this.appendLogText(`✅ 第 ${i + 1} 张图片准备完成`);
        } catch (error) {
          this.appendLogText(`❌ 处理第 ${i + 1} 张图片失败: ${error.message}`);
        }
      }

      if (filesList.length === 0) {
        this.appendLogText('❌ 没有图片处理成功');
        return false;
      }

      this.appendLogText('📤 正在提交答题卡到服务器...');
      
      // 使用request.uploadFile一次性提交图片和数据
      const uploader = await request.uploadFile(getContext(), {
        url: 'http://localhost:8080/service/exams', // 本地后端地址，若使用真机/模拟器请改为本机局域网IP
        method: 'PUT',
        header: {
          'Content-Type': 'multipart/form-data',
          'Authorization': token ? JSON.parse(JSON.parse(JSON.stringify(token))) : '',
          'x-token': '12cEB2RtJIGAqTo8QkmS4zNfMRBAamUl'
        },
        files: filesList, // 图片文件数组
        data: [
          { name: 'examId', value: this.examId.toString() }
        ]
      });

      return new Promise<boolean>((resolve, reject) => {
        // 监控上传进度
        uploader.on('progress', (uploadSize, totalSize) => {
          console.log('提交进度--->', uploadSize, totalSize);
          const progress = Math.floor((uploadSize / totalSize) * 100);
          this.appendLogText(`📤 提交进度: ${progress}%`);
        });

        // 监控上传错误
        uploader.on('fail', (err) => {
          console.log('提交错误--->', JSON.stringify(err));
          this.appendLogText(`❌ 提交失败: ${JSON.stringify(err)}`);
          reject(err);
        });

        // 获取服务器返回数据
        uploader.on('headerReceive', (res: object) => {
          console.log('提交结果--->', JSON.stringify(res));
          this.appendLogText(`📨 服务器响应: ${JSON.stringify(res)}`);
          
          try {
            // 将object类型转换为我们定义的接口类型
            const headerResponse = res as HeaderReceiveResponse;

            console.log('提交成功===',JSON.stringify(res))
            
            // 解析body中的JSON字符串
            const response: ParsedResponseData = JSON.parse(headerResponse.body);
            
            // 检查响应数据结构
            if (response.code === 200) {
              // 显示详细的成功信息
              this.appendLogText(`✅ 提交成功！`);
              this.appendLogText(`📋 记录ID: ${response.data.recordId}`);
              this.appendLogText(`⏱️ 答题时间: ${response.data.memberTime}秒`);
              this.appendLogText(`🎯 记录状态: ${response.data.recordStatus === 1 ? '已完成' : '待完成'}`);
              if (response.data.memberPath) {
                this.appendLogText(`🖼️ 答题卡路径: ${response.data.memberPath}`);
              }
              console.log('提交成功===',JSON.stringify(res))


              resolve(true);
            } else {
              this.appendLogText(`❌ 服务器返回错误: ${response.msg || '未知错误'}`);
              resolve(false);
            }
          } catch (parseError) {
            this.appendLogText(`❌ 处理响应失败: ${parseError}`);
            resolve(false);
          }
        });
      });

    } catch (error) {
      console.error('提交答题卡信息失败:', error);
      this.appendLogText(`❌ 提交失败: ${error.message || error}`);
      return false;
    }
  }

  // 添加日志
  appendLogText(log: string) {
    this.downloadLog = `${this.downloadLog}\n${log}`;
  }

  // 获取下载文件路径
  getDownloadFilePath(): string {
    const context = getContext(this) as common.UIAbilityContext;
    const filesDir = context.filesDir;
    // 从URL中获取文件名，如果没有则使用默认名称
    const fileName = this.examDetail?.ossUrl.split('/').pop() || 'exam.doc';
    // 确保文件名是合法的
    const safeFileName = fileName.replace(/[^a-zA-Z0-9.-]/g, '_');
    return `${filesDir}/${safeFileName}`;
  }

  // 检查并删除已存在的文件
  async checkAndRemoveFile(path: string) {
    try {
      const exist = await fs.access(path);
      if (exist) {
        this.appendLogText('文件已存在，正在删除...');
        await fs.unlink(path);
        this.appendLogText('文件已删除');
      }
    } catch (error) {
      console.error('检查文件失败:', error);
    }
  }

  // 读取下载的文件
  readDownloadedFile(filePath: string) {
    try {
      this.appendLogText('准备打开本地文件');
      const file = fs.openSync(filePath, fs.OpenMode.READ_WRITE);
      const arrayBuffer = new ArrayBuffer(1024);
      const readLen = fs.readSync(file.fd, arrayBuffer);
      const buf = buffer.from(arrayBuffer, 0, readLen);
      console.info(`文件内容: ${buf.toString()}`);
      this.appendLogText('文件内容：\n------\n\n' + buf.toString());
      fs.closeSync(file);
    } catch (error) {
      console.error('读取文件失败:', error);
      this.appendLogText('读取文件失败: ' + error);
    }
  }

  // 下载试卷
  async downloadExam() {
    if (!this.examDetail?.ossUrl) {
      promptAction.showToast({
        message: '文档地址无效',
        duration: 2000
      });
      return;
    }

    try {
      const context = getContext(this) as common.UIAbilityContext;
      const fileName = this.examDetail.ossUrl.split('/').pop() || `${this.examDetail.examName}.doc`;
      const cachePath = `${context.cacheDir}/${fileName}`;

      // 下载前先删除已存在的同名文件
      try {
        const exist = await fs.access(cachePath);
        if (exist) {
          await fs.unlink(cachePath);
          this.appendLogText('已删除旧的同名文件');
        }
      } catch (e) {
        // 文件不存在时会报错，忽略即可
      }

      this.isDownloading = true;
      this.downloadProgress = 0;
      this.appendLogText('开始下载试卷文件...');

      await new Promise<void>((resolve, reject) => {
        request.downloadFile(context, {
          url: this.examDetail!.ossUrl,
          filePath: cachePath
        }).then((downloadTask: request.DownloadTask) => {
          downloadTask.on('progress', (receivedSize: number, totalSize: number) => {
            this.downloadProgress = Math.floor((receivedSize / totalSize) * 100);
            this.appendLogText(`下载进度: ${this.downloadProgress}% (${Math.floor(receivedSize/1024)}KB/${Math.floor(totalSize/1024)}KB)`);
          });
          
          downloadTask.on('complete', () => {
            this.isDownloading = false;
            this.appendLogText(`✅ 下载完成！文件已保存至: ${cachePath}`);
            promptAction.showToast({
              message: '下载完成，文件已保存在应用缓存目录',
              duration: 3000
            });
            resolve();
          });

        }).catch((err: BusinessError) => {
          this.isDownloading = false;
          this.appendLogText(`❌ 下载失败: ${err.message}`);
          promptAction.showToast({
            message: '下载失败，请重试',
            duration: 2000
          });
          reject(err);
        });
      });
    } catch (error) {
      this.isDownloading = false;
      this.appendLogText(`❌ 下载出错: ${error}`);
      promptAction.showToast({
        message: '下载出错，请重试',
        duration: 2000
      });
    }
  }

  // 合并下载和导出功能
  async downloadAndExportExam() {
    if (!this.examDetail?.ossUrl) {
      promptAction.showToast({
        message: '文档地址无效',
        duration: 2000
      });
      return;
    }

    try {
      this.isDownloading = true;
      this.downloadProgress = 0;
      this.appendLogText('开始下载试卷...');

      // 先下载文件
      await this.downloadExam();
      
      // 下载完成后直接导出
      this.appendLogText('下载完成，正在导出到本地...');
      await this.exportFileToUser();
      
    } catch (error) {
      console.error('下载导出失败:', error);
      this.appendLogText(`❌ 操作失败: ${error}`);
      promptAction.showToast({
        message: '操作失败，请重试',
        duration: 2000
      });
    } finally {
      this.isDownloading = false;
    }
  }

  // 导出文件到用户选择的位置
  async exportFileToUser() {
    if (!this.examDetail?.ossUrl) {
      promptAction.showToast({
        message: '文档地址无效',
        duration: 2000
      });
      return;
    }

    try {
      const context = getContext(this) as common.UIAbilityContext;
      const fileName = this.examDetail.ossUrl.split('/').pop() || `${this.examDetail.examName}.doc`;
      const cachePath = `${context.cacheDir}/${fileName}`;

      // 检查缓存文件是否存在
      const exist = await fs.access(cachePath);
      if (!exist) {
        promptAction.showToast({
          message: '请先下载文件到缓存',
          duration: 2000
        });
        return;
      }

      // 让用户选择导出位置
      const documentSaveOptions = new picker.DocumentSaveOptions();
      documentSaveOptions.newFileNames = [fileName];
      documentSaveOptions.fileSuffixChoices = ['.pdf', '.doc', '.docx'];
      const documentViewPicker = new picker.DocumentViewPicker(context);
      const documentSaveResult = await documentViewPicker.save(documentSaveOptions);
      const saveUri = documentSaveResult[0];

      this.appendLogText('正在导出文件到用户选择的位置...');

      // 读取缓存文件内容
      const file = await fs.open(cachePath, fs.OpenMode.READ_ONLY);
      const stat = await fs.stat(cachePath);
      const arrayBuffer = new ArrayBuffer(stat.size);
      await fs.read(file.fd, arrayBuffer);
      await fs.close(file.fd);

      // 写入到用户选择的位置
      const outFile = await fs.open(saveUri, fs.OpenMode.WRITE_ONLY);
      await fs.write(outFile.fd, arrayBuffer);
      await fs.close(outFile.fd);

      this.appendLogText('✅ 文件已成功导出到本地');
      promptAction.showToast({
        message: '文件已导出到本地',
        duration: 2000
      });
    } catch (error) {
      console.error('导出文件失败:', error);
      this.appendLogText(`❌ 导出失败: ${error}`);
      promptAction.showToast({
        message: '导出失败，请重试',
        duration: 2000
      });
    }
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景图（整页覆盖包括状态栏）   
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      Column() {
        // 顶部导航栏
        Row() {
          Image($rawfile('left_icon.png'))
            .width(14)
            .height(14)
            .fillColor('#FFFFFF')
            .onClick(() => this.goBack())

          Text('考试详情')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .alignSelf(ItemAlign.Center)

          Blank()
            .width(13)
            .height(13)
        }
        .width('90%')
        .height(50)
        .justifyContent(FlexAlign.SpaceBetween)

        // 内容区域
        Scroll() {
          Column() {
            if (this.loading) {
              LoadingProgress()
                .width(24)
                .height(24)
                .margin({ top: 16 })
            } else if (this.examDetail) {
              // 试卷信息卡片
              Column() {
                // 试卷名称
                Text(this.examDetail.examName)
                  .fontSize(20)
                  .fontWeight(FontWeight.Medium)
                  .margin({ bottom: 16 })
                
                // 试卷信息
                Column() {
                  // 第一行：科目和年份
                Row() {
                  Column() {
                    Text('科目')
                      .fontSize(14)
                      .fontColor('#999999')
                      Text(this.examDetail.subjectName)
                      .fontSize(16)
                      .fontColor('#333333')
                      .margin({ top: 4 })
                  }
                  .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)

                  Column() {
                    Text('年份')
                      .fontSize(14)
                      .fontColor('#999999')
                    Text(this.examDetail.year)
                      .fontSize(16)
                      .fontColor('#333333')
                      .margin({ top: 4 })
                  }
                  .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)
                  }
                  .width('100%')
                  .margin({ bottom: 16 })

                  // 第二行：地区单独一行
                  Column() {
                    Text('地区')
                      .fontSize(14)
                      .fontColor('#999999')
                      .width('100%')
                    Text(this.examDetail.useRegion || this.examDetail.region)
                      .fontSize(16)
                      .fontColor('#333333')
                      .margin({ top: 4 })
                      .width('100%')
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .margin({ bottom: 24 })

                // 按钮组
                Column() {
                  Row() {
                    // 上传答题卡按钮
                    Button(this.isUploading ? '⏫ 上传中...' : this.uploadedImages.length > 0 ? `✅ 已上传 ${this.uploadedImages.length} 张` : '📤 上传答题卡')
                      .width('48%')
                      .height(44)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .backgroundColor(this.isUploading ? '#999999' : this.uploadedImages.length > 0 ? '#4CAF50' : '#2f77fb')
                      .borderRadius(8)
                      .enabled(!this.isUploading)
                      .onClick(() => this.uploadAnswerSheet())

                    // 下载试卷按钮（合并下载和导出功能）
                    Button(this.isDownloading ? `⏬ ${this.downloadProgress}%` : '⬇️ 下载试卷')
                      .width('48%')
                      .height(44)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .backgroundColor(this.isDownloading ? '#999999' : '#2f77fb')
                      .borderRadius(8)
                      .enabled(!this.isDownloading)
                      .onClick(() => this.downloadAndExportExam())
                  }
                  .width('100%')
                  .justifyContent(FlexAlign.SpaceBetween)
                }
                .width('100%')
                .margin({ top: 16 })

                // 已上传图片信息
                if (this.uploadedImages.length > 0) {
                  Column() {
                    Text('📷 已上传答题卡图片')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')
                      .width('100%')
                      .margin({ bottom: 8 })
                    
                    Text(`共上传 ${this.uploadedImages.length} 张图片`)
                      .fontSize(14)
                      .fontColor('#4CAF50')
                      .width('100%')
                      .backgroundColor('#E8F5E8')
                      .padding(12)
                      .borderRadius(8)
                      .border({ width: 1, color: '#4CAF50' })
                  }
                  .width('100%')
                  .margin({ top: 16 })
                }

                // 预览区域
                Column() {
                  // 预览内容
                  Web({
                    src: `https://view.officeapps.live.com/op/embed.aspx?src=${encodeURIComponent(this.examDetail?.ossUrl || '')}`,
                    controller: this.controller
                  })
                    .width('100%')
                    .height(500) // 设置固定高度
                }
                .width('100%')
                .margin({ top: 16 })
                .backgroundColor('#FFFFFF')
                .borderRadius(8)
                .padding({top:16})
              }
              .width('95%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .margin({ top: 16, left: 16, right: 16 })
            }
          }
          .width('100%')
        }
        .width('100%')
      }
      .width('100%')
      .height('100%')
    }
    .backgroundColor('#F5F5F5')
    .width('100%')
    .height('100%')
  }
} 