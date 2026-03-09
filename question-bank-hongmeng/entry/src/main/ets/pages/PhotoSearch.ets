import router from '@ohos.router';
import { PhotoClass } from '../utils/PhotoClass';
import { permission } from '../utils/Permission';
import { instance } from '../http/axios';
import { promptAction } from '@kit.ArkUI';
import { fileIo } from '@kit.CoreFileKit';
import request from '@ohos.request';

// 定义选项接口
interface QuestionOption {
  label: string;
  content: string;
}

// 定义搜索结果接口
interface SearchResult {
  id: string;
  question: string;
  answer: string;
  analysis: string;
  subject: string;
  type: string;
  options?: QuestionOption[];
}

// 定义OCR数据接口
interface OCRData {
  text: string;
  confidence: number;
}

// 定义OCR识别结果接口
interface OCRResult {
  code: number;
  msg: string;
  data: OCRData;
}

// 定义搜索响应数据接口
interface SearchResponseData {
  records: SearchResult[];
  total: number;
}

// 定义搜索响应接口
interface SearchResponse {
  code: number;
  msg: string;
  data: SearchResponseData;
}

// 定义上传响应接口
interface UploadResponse {
  code: number;
  data: string;
}

// 定义OCR请求数据接口
interface OCRRequestData {
  imageUrl: string;
}

// 定义搜索请求数据接口
interface SearchRequestData {
  keyword: string;
  pageNum: number;
  pageSize: number;
}

@Entry
@Component
struct PhotoSearch {
  @State selectedImageUri: string = ''; // 选择的图片URI
  @State recognizedText: string = ''; // 识别的文字
  @State searchResults: SearchResult[] = []; // 搜索结果
  @State isLoading: boolean = false; // 是否正在加载
  @State currentStep: number = 1; // 当前步骤：1-选择图片，2-识别中，3-显示结果
  @State searchKeyword: string = ''; // 搜索关键词

  // 选择图片（从相册）
  async selectFromAlbum() {
    try {
      const uri: string = await permission.updateAvatar();
      if (uri) {
        this.selectedImageUri = uri;
        this.currentStep = 2;
        await this.uploadAndRecognizeImage(uri);
      }
    } catch (error) {
      console.error('选择图片失败:', JSON.stringify(error));
      promptAction.showToast({ message: '选择图片失败' });
    }
  }

  // 拍照
  async takePhoto() {
    try {
      const uri: string | undefined = await PhotoClass.requestCameraPermission();
      if (uri) {
        this.selectedImageUri = uri;
        this.currentStep = 2;
        await this.uploadAndRecognizeImage(uri);
      }
    } catch (error) {
      console.error('拍照失败:', JSON.stringify(error));
      promptAction.showToast({ message: '拍照失败' });
    }
  }

  // 上传图片并进行OCR识别
  async uploadAndRecognizeImage(uri: string) {
    this.isLoading = true;
    try {
      // 1. 上传图片到服务器
      const uploadResult: string | null = await this.uploadImage(uri);
      if (!uploadResult) {
        throw new Error('图片上传失败');
      }

      // 2. 调用OCR接口识别文字
      const ocrResult: OCRResult | null = await this.performOCR(uploadResult);
      if (ocrResult && ocrResult.code === 200) {
        this.recognizedText = ocrResult.data.text;
        this.searchKeyword = ocrResult.data.text;
        // 3. 根据识别的文字搜索题目
        await this.searchQuestions(ocrResult.data.text);
      } else {
        throw new Error('文字识别失败');
      }
    } catch (error) {
      console.error('识别失败:', JSON.stringify(error));
      promptAction.showToast({ message: '识别失败，请重试' });
      this.currentStep = 1;
    } finally {
      this.isLoading = false;
    }
  }

  // 上传图片
  async uploadImage(uri: string): Promise<string | null> {
    try {
      // 使用 request 模块上传文件
      const uploadConfig: request.UploadConfig = {
        url: 'http://localhost:8080/service/member/uploadImg', // 本地后端地址，若使用真机/模拟器请改为本机局域网IP
        header: {
          'Content-Type': 'multipart/form-data',
          'x-token': '12cEB2RtJIGAqTo8QkmS4zNfMRBAamUl'
        },
        method: 'POST',
        files: [{
          filename: 'image.jpg',
          name: 'file',
          uri: uri,
          type: 'image/jpeg'
        }],
        data: []
      };

      const uploadTask: request.UploadTask = await request.uploadFile(getContext(), uploadConfig);

      return new Promise((resolve, reject) => {
        uploadTask.on('complete', (data: request.TaskState[]) => {
          try {
            // 检查数组是否为空
             if (data && data.length > 0) {
               // 尝试访问 data[0] 的不同可能属性
                const taskState = data[0];
                // 由于不知道确切的属性名，我们尝试直接访问可能的属性
                // 根据 HarmonyOS 文档，TaskState 可能有不同的结构
                // 先尝试直接访问 response 属性
                let responseBody: string;
                
                try {
                  // 尝试获取响应体 - 具体属性名可能因API版本而异
                  responseBody = JSON.stringify(taskState);
                } catch (e) {
                  responseBody = '';
                }
               
               const response: UploadResponse = JSON.parse(responseBody) as UploadResponse;
               if (response.code === 200) {
                 resolve(response.data);
               } else {
                 resolve(null);
               }
             } else {
               resolve(null);
             }
          } catch (e) {
            reject(e);
          }
        });

        uploadTask.on('fail', (data: request.TaskState[]) => {
          console.error('上传失败:', data);
          reject(new Error('上传失败'));
        });
      });
    } catch (error) {
      console.error('上传图片失败:', JSON.stringify(error));
      return null;
    }
  }

  // 执行OCR识别
  async performOCR(imageUrl: string): Promise<OCRResult | null> {
    try {
      const requestData: OCRRequestData = {
        imageUrl: imageUrl
      };
      const response = await instance.post('/service/question/ocr', requestData) as OCRResult;
      return response;
    } catch (error) {
      console.error('OCR识别失败:', JSON.stringify(error));
      return null;
    }
  }

  // 搜索题目
  async searchQuestions(keyword: string) {
    if (!keyword.trim()) {
      promptAction.showToast({ message: '请输入搜索内容' });
      return;
    }

    this.isLoading = true;
    try {
      const requestData: SearchRequestData = {
        keyword: keyword,
        pageNum: 1,
        pageSize: 10
      };
      const response = await instance.post('/service/question/searchByImage', requestData) as SearchResponse;

      if (response.code === 200) {
        this.searchResults = response.data.records;
        this.currentStep = 3;
        if (this.searchResults.length === 0) {
          promptAction.showToast({ message: '未找到相关题目' });
        }
      } else {
        throw new Error(response.msg);
      }
    } catch (error) {
      console.error('搜索失败:', JSON.stringify(error));
      promptAction.showToast({ message: '搜索失败，请重试' });
    } finally {
      this.isLoading = false;
    }
  }

  // 手动搜索
  async manualSearch() {
    await this.searchQuestions(this.searchKeyword);
  }

  // 重新选择图片
  resetSelection() {
    this.selectedImageUri = '';
    this.recognizedText = '';
    this.searchResults = [];
    this.currentStep = 1;
  }

  // 查看题目详情
  viewQuestionDetail(questionId: string) {
    router.pushUrl({
      url: 'pages/ErrorQuestionDetail',
      params: { id: questionId }
    });
  }

  build() {
    Column() {
      // 顶部导航栏
      this.NavBarBuilder()

      // 内容区域
      if (this.currentStep === 1) {
        this.SelectImageBuilder()
      } else if (this.currentStep === 2) {
        this.RecognizingBuilder()
      } else {
        this.ResultsBuilder()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 导航栏
  @Builder
  NavBarBuilder() {
    Row() {
      Image($r('app.media.ic_back'))
        .width(24)
        .height(24)
        .onClick(() => {
          router.back();
        })

      Text('拍照搜题')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Blank()

      if (this.currentStep === 3) {
        Text('重新拍照')
          .fontSize(14)
          .fontColor('#4A90E2')
          .onClick(() => {
            this.resetSelection();
          })
      } else {
        Blank().width(60)
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
  }

  // 选择图片界面
  @Builder
  SelectImageBuilder() {
    Column() {
      // 提示文字
      Text('拍照或选择图片搜索题目')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ top: 40, bottom: 40 })

      // 拍照按钮
      Column() {
        Image($r('app.media.ic_search'))
          .width(48)
          .height(48)
          .fillColor('#4A90E2')

        Text('拍照')
          .fontSize(16)
          .fontColor('#333333')
          .margin({ top: 12 })
      }
      .width(200)
      .height(120)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.takePhoto();
      })

      // 从相册选择按钮
      Column() {
        Image($r('app.media.ic_search'))
          .width(48)
          .height(48)
          .fillColor('#4A90E2')

        Text('从相册选择')
          .fontSize(16)
          .fontColor('#333333')
          .margin({ top: 12 })
      }
      .width(200)
      .height(120)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .justifyContent(FlexAlign.Center)
      .margin({ top: 20 })
      .onClick(() => {
        this.selectFromAlbum();
      })

      // 使用提示
      Column() {
        Text('使用提示：')
          .fontSize(14)
          .fontColor('#333333')
          .fontWeight(FontWeight.Bold)
          .width('100%')

        Text('1. 请确保题目文字清晰可见')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 8 })
          .width('100%')

        Text('2. 尽量拍摄完整的题目内容')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 4 })
          .width('100%')

        Text('3. 避免光线过暗或反光')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 4 })
          .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ top: 40, left: 16, right: 16 })
    }
    .width('100%')
    .layoutWeight(1)
  }

  // 识别中界面
  @Builder
  RecognizingBuilder() {
    Column() {
      // 显示选中的图片
      if (this.selectedImageUri) {
        Image(this.selectedImageUri)
          .width('90%')
          .aspectRatio(1)
          .objectFit(ImageFit.Cover)
          .borderRadius(12)
          .margin({ top: 20 })
      }

      // 加载动画
      LoadingProgress()
        .width(60)
        .height(60)
        .color('#4A90E2')
        .margin({ top: 40 })

      Text('正在识别图片中的文字...')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ top: 20 })

      if (this.isLoading) {
        Text('正在搜索相关题目...')
          .fontSize(14)
          .fontColor('#999999')
          .margin({ top: 10 })
      }
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  // 搜索结果界面
  @Builder
  ResultsBuilder() {
    Column() {
      // 识别的文字区域
      Column() {
        Row() {
          Text('识别内容：')
            .fontSize(14)
            .fontColor('#333333')
            .fontWeight(FontWeight.Bold)

          Blank()

          Text('编辑')
            .fontSize(12)
            .fontColor('#4A90E2')
            .onClick(() => {
              // 可以弹出编辑框让用户修改识别结果
            })
        }
        .width('100%')

        TextInput({ placeholder: '识别的文字内容', text: $$this.searchKeyword })
          .width('100%')
          .height(80)
          .backgroundColor('#F5F5F5')
          .borderRadius(8)
          .margin({ top: 8 })

        Button('重新搜索')
          .width('100%')
          .height(40)
          .backgroundColor('#4A90E2')
          .fontSize(14)
          .margin({ top: 12 })
          .onClick(() => {
            this.manualSearch();
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')

      // 搜索结果列表
      Text(`找到 ${this.searchResults.length} 道相关题目`)
        .fontSize(14)
        .fontColor('#666666')
        .margin({ top: 16, left: 16, bottom: 8 })
        .width('100%')

      List() {
        ForEach(this.searchResults, (item: SearchResult, index: number) => {
          ListItem() {
            this.QuestionItemBuilder(item, index)
          }
        })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16 })
      .divider({ strokeWidth: 1, color: '#EEEEEE' })

      if (this.searchResults.length === 0) {
        Column() {
          Image($r('app.media.ic_search'))
            .width(80)
            .height(80)
            .fillColor('#CCCCCC')

          Text('未找到相关题目')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 16 })

          Text('请尝试重新拍照或手动输入搜索')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .layoutWeight(1)
  }

  // 题目项
  @Builder
  QuestionItemBuilder(item: SearchResult, index: number) {
    Column() {
      // 题目标题
      Text(`${index + 1}. ${item.question}`)
        .fontSize(14)
        .fontColor('#333333')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      // 题目类型和科目
      Row() {
        Text(item.type)
          .fontSize(12)
          .fontColor('#4A90E2')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .backgroundColor('#E3F2FD')
          .borderRadius(4)

        Text(item.subject)
          .fontSize(12)
          .fontColor('#666666')
          .margin({ left: 8 })
      }
      .width('100%')
      .margin({ top: 8 })

      // 答案预览
      Text(`答案：${item.answer}`)
        .fontSize(12)
        .fontColor('#666666')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ top: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 8, bottom: 8 })
    .onClick(() => {
      this.viewQuestionDetail(item.id);
    })
  }
}
