// 帖子发布界面
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import { promptAction } from '@kit.ArkUI';
import fs from '@ohos.file.fs';
import { photoAccessHelper } from '@kit.MediaLibraryKit';

// 定义接口响应格式
interface ApiResponse<T> {
  code: number;
  msg: string;
  data: T;
}

// 定义上传图片响应接口
interface UploadImageResponse {
  code: number;
  msg: string;
  data: string;
}

// 定义发布帖子响应数据接口
interface PublishResponse {
  postId: number; // 帖子ID
}

// 定义科目选项
interface SubjectOption {
  id: number,
  name: string,
  selected: boolean
}

// 定义标签选项
interface TagOption {
  value: string,
  label: string,
  selected: boolean
}

// 定义帖子数据接口
interface PostData {
  title: string,
  content: string,
  subject: string,
  createTime?: string,
  author?: string
}

// 定义发布帖子请求参数接口
class PublishPostParams {
  postTitle: string // 帖子标题
  postContent: string // 帖子内容
  postSubject: number // 科目类型
  postTag: string // 标签
  imageUrl: string // 图片URL

  constructor(title: string, content: string, subject: number, tag: string, imageUrl: string = '') {
    this.postTitle = title
    this.postContent = content
    this.postSubject = subject
    this.postTag = tag
    this.imageUrl = imageUrl
  }
}

// 定义科目接口返回数据结构
interface SubjectResponse {
  code: number;
  msg: string;
  data: Array<SubjectItem>;
}

// 定义科目数据类
class SubjectItem {
  createBy: string = '';
  createTime: string = '';
  updateBy: string = '';
  updateTime: string | null = null;
  remark: string | null = null;
  subjectId: number = 0;
  subjectName: string = '';
  subjectStatus: string = '';
  selected: boolean = false;

  constructor(
    createBy: string = '',
    createTime: string = '',
    updateBy: string = '',
    updateTime: string | null = null,
    remark: string | null = null,
    subjectId: number = 0,
    subjectName: string = '',
    subjectStatus: string = '',
    selected: boolean = false
  ) {
    this.createBy = createBy;
    this.createTime = createTime;
    this.updateBy = updateBy;
    this.updateTime = updateTime;
    this.remark = remark;
    this.subjectId = subjectId;
    this.subjectName = subjectName;
    this.subjectStatus = subjectStatus;
    this.selected = selected;
  }
}

// 定义默认的构建函数
@Builder
function DefaultBuilder() {
  Text('默认内容')
}

@CustomDialog
struct SubjectSelectDialog {
  controller: CustomDialogController = new CustomDialogController({
    builder: SubjectSelectDialog({
      subjectOptions: [],
      onSelectedChange: () => {
      }
    }),
    alignment: DialogAlignment.Bottom
  });
  @State subjectOptions: Array<SubjectItem> = [];
  onSelectedChange: (id: number) => void = () => {
  };

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('选择科目')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')

        Blank()

        Button() {
          Image($rawfile('left_icon.png'))
            .width(24)
            .height(24)
            .fillColor('#999999')
            .rotate({ angle: 90 })
        }
        .width(32)
        .height(32)
        .type(ButtonType.Circle)
        .backgroundColor('transparent')
        .onClick(() => {
          this.controller.close();
        })
      }
      .width('100%')
      .padding({
        left: 20,
        right: 10,
        top: 15,
        bottom: 15
      })
      .justifyContent(FlexAlign.SpaceBetween)

      // 分隔线
      Divider()
        .width('100%')
        .height(1)
        .color('#EEEEEE')

      // 选项列表
      List() {
        ForEach(this.subjectOptions, (subject: SubjectItem) => {
          ListItem() {
            Row() {
              Text(subject.subjectName)
                .fontSize(16)
                .fontColor(subject.selected ? '#4e90ff' : '#333333')
                .fontWeight(subject.selected ? FontWeight.Medium : FontWeight.Normal)

              if (subject.selected) {
                Image($rawfile('select_line.png'))
                  .width(20)
                  .height(20)
                  .fillColor('#4e90ff')
              }
            }
            .width('100%')
            .height(54)
            .padding({ left: 20, right: 20 })
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
            .backgroundColor(subject.selected ? '#F0F7FF' : '#FFFFFF')
            .onClick(() => {
              this.onSelectedChange(subject.subjectId);
              this.controller.close();
            })
          }
        })
      }
      .width('100%')
      .layoutWeight(1)

      // 底部按钮
      Button('取消')
        .width('90%')
        .height(48)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .backgroundColor('#F5F5F5')
        .borderRadius(24)
        .margin({ bottom: 20, top: 10 })
        .onClick(() => {
          this.controller.close();
        })
    }
    .width('100%')
    .height(450)
    .backgroundColor('#FFFFFF')
    .borderRadius({ topLeft: 16, topRight: 16 })
  }
}

@CustomDialog
struct TagSelectDialog {
  controller: CustomDialogController = new CustomDialogController({
    builder: TagSelectDialog({
      tagOptions: [],
      onSelectedChange: () => {
      }
    }),
    alignment: DialogAlignment.Bottom
  });
  @State tagOptions: Array<TagOption> = [];
  onSelectedChange: (value: string) => void = () => {
  };

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('选择标签')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')

        Blank()

        Button() {
          Image($rawfile('left_icon.png'))
            .width(24)
            .height(24)
            .fillColor('#999999')
            .rotate({ angle: 90 })
        }
        .width(32)
        .height(32)
        .type(ButtonType.Circle)
        .backgroundColor('transparent')
        .onClick(() => {
          this.controller.close();
        })
      }
      .width('100%')
      .padding({
        left: 20,
        right: 10,
        top: 15,
        bottom: 15
      })
      .justifyContent(FlexAlign.SpaceBetween)

      // 分隔线
      Divider()
        .width('100%')
        .height(1)
        .color('#EEEEEE')

      // 选项列表
      List() {
        ForEach(this.tagOptions, (tag: TagOption) => {
          ListItem() {
            Row() {
              Text(tag.label)
                .fontSize(16)
                .fontColor(tag.selected ? '#4e90ff' : '#333333')
                .fontWeight(tag.selected ? FontWeight.Medium : FontWeight.Normal)

              if (tag.selected) {
                Image($rawfile('select_line.png'))
                  .width(20)
                  .height(20)
                  .fillColor('#4e90ff')
              }
            }
            .width('100%')
            .height(54)
            .padding({ left: 20, right: 20 })
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
            .backgroundColor(tag.selected ? '#F0F7FF' : '#FFFFFF')
            .onClick(() => {
              this.onSelectedChange(tag.value);
              this.controller.close();
            })
          }
        })
      }
      .width('100%')
      .layoutWeight(1)

      // 底部按钮
      Button('取消')
        .width('90%')
        .height(48)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .backgroundColor('#F5F5F5')
        .borderRadius(24)
        .margin({ bottom: 20, top: 10 })
        .onClick(() => {
          this.controller.close();
        })
    }
    .width('100%')
    .height(450)
    .backgroundColor('#FFFFFF')
    .borderRadius({ topLeft: 16, topRight: 16 })
  }
}

@Entry
@Component
struct PublishPost {
  // 状态变量
  @State postTitle: string = ''; // 帖子标题
  @State postContent: string = ''; // 帖子内容
  @State isPublishing: boolean = false; // 是否正在发布
  @State showSubjectDialog: boolean = false; // 是否显示科目选择弹窗
  @State showTagDialog: boolean = false; // 是否显示标签选择弹窗
  @State isUploading: boolean = false; // 是否正在上传图片
  @State uploadedImages: string[] = []; // 已上传的图片URL数组
  // 科目选项
  @State subjectOptions: SubjectOption[] = [
  // { id: 0, name: '求助', selected: false },
  // { id: 1, name: '真题', selected: false }
  ];
  // 科目列表
  @State subjects: SubjectItem[] = [];
  // 当前选中的科目索引
  @State currentSubjectIndex: number = 0;
  // 标签选项
  @State tagOptions: TagOption[] = [
    { value: 'help', label: '求助', selected: false },
    { value: 'exam', label: '真题', selected: false }
  ];
  // 当前选中的科目和标签
  @State selectedSubject: number = -1;
  @State selectedTag: string = '';
  // 对话框控制器
  private subjectDialogController: CustomDialogController = new CustomDialogController({
    builder: SubjectSelectDialog({
      subjectOptions: this.subjects,
      onSelectedChange: (id: number) => this.selectSubject(id)
    }),
    alignment: DialogAlignment.Bottom,
    offset: { dx: 0, dy: -20 },
    customStyle: true,
    maskColor: 'rgba(0, 0, 0, 0.4)'
  });
  private tagDialogController: CustomDialogController = new CustomDialogController({
    builder: TagSelectDialog({
      tagOptions: this.tagOptions,
      onSelectedChange: (value: string) => this.selectTag(value)
    }),
    alignment: DialogAlignment.Bottom,
    offset: { dx: 0, dy: -20 },
    customStyle: true,
    maskColor: 'rgba(0, 0, 0, 0.4)'
  });

  // 显示科目选择弹窗
  showSubjectSelectDialog(): void {
    // 更新对话框数据
    this.subjectDialogController = new CustomDialogController({
      builder: SubjectSelectDialog({
        subjectOptions: this.subjects,
        onSelectedChange: (id: number) => this.selectSubject(id)
      }),
      alignment: DialogAlignment.Bottom,
      offset: { dx: 0, dy: -20 },
      customStyle: true,
      maskColor: 'rgba(0, 0, 0, 0.4)'
    });
    this.subjectDialogController.open();
  }

  // 显示标签选择弹窗
  showTagSelectDialog(): void {
    // 更新对话框数据
    this.tagDialogController = new CustomDialogController({
      builder: TagSelectDialog({
        tagOptions: this.tagOptions,
        onSelectedChange: (value: string) => this.selectTag(value)
      }),
      alignment: DialogAlignment.Bottom,
      offset: { dx: 0, dy: -20 },
      customStyle: true,
      maskColor: 'rgba(0, 0, 0, 0.4)'
    });
    this.tagDialogController.open();
  }

  // 获取当前选中的科目
  getSelectedSubject(): string {
    const selected = this.subjects.find(item => item.selected);
    return selected ? selected.subjectName : '请选择科目';
  }

  // 获取选中的标签名称
  getSelectedTag(): string {
    const selected = this.tagOptions.find(item => item.selected);
    return selected ? selected.label : '请选择标签';
  }

  // 选择科目
  selectSubject(id: number): void {
    this.subjects.forEach(item => {
      item.selected = (item.subjectId === id);
    });
    this.selectedSubject = id;
    this.showSubjectDialog = false;
  }

  // 初始化获取信息
  async aboutToAppear() {
    // 调用发布接口

    try {
      const response = await RequestAxios.get<SubjectResponse>('/subject/list');
      if (response.data) {
        // 为每个科目添加selected属性，默认第一个选中
        this.subjects = response.data.map((item, index) => {
          return new SubjectItem(
            item.createBy,
            item.createTime,
            item.updateBy,
            item.updateTime,
            item.remark,
            item.subjectId,
            item.subjectName,
            item.subjectStatus,
            index === this.currentSubjectIndex
          );
        });
      }
    } catch (error) {
      console.error('获取科目列表失败:', error);
    }

  }

  // 选择标签
  selectTag(value: string): void {
    this.tagOptions.forEach(item => {
      item.selected = (item.value === value);
    });
    this.selectedTag = value;
    this.showTagDialog = false;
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

      // 5. 更新已上传图片列表
      if (response.code === 200 && response.data) {
        this.uploadedImages.push(response.data);
        promptAction.showToast({ message: '图片上传成功' });
      } else {
        promptAction.showToast({ message: response.msg || '图片上传失败' });
      }
    } catch (error) {
      console.error('上传图片失败:', error);
      promptAction.showToast({ message: '上传失败: ' + error.message });
    } finally {
      this.isUploading = false;
    }
  }

  // 删除已上传的图片
  deleteImage(index: number) {
    this.uploadedImages.splice(index, 1);
  }

  // 发布帖子
  async publishPost() {
    // 验证输入
    if (!this.postTitle.trim()) {
      promptAction.showToast({ message: '请输入帖子标题' })
      return
    }
    if (!this.postContent.trim()) {
      promptAction.showToast({ message: '请输入帖子内容' })
      return
    }
    if (this.selectedSubject === -1) {
      promptAction.showToast({ message: '请选择科目' })
      return
    }
    if (!this.selectedTag) {
      promptAction.showToast({ message: '请选择标签' })
      return
    }

    try {
      this.isPublishing = true
      // 创建请求参数
      const params = new PublishPostParams(
        this.postTitle.trim(),
        this.postContent.trim(),
        this.selectedSubject,
        this.selectedTag,
        this.uploadedImages.length > 0 ? this.uploadedImages[0] : ''
      )

      // 调用发布接口
      const response = await RequestAxios.post<ApiResponse<PublishResponse>>('/service/post', params)

      if (response && response.code === 200) {
        // 发布成功
        promptAction.showToast({ message: '发布成功' })
        // 返回社区页面
        router.back()
      } else {
        // 发布失败
        promptAction.showToast({ message: response?.msg || '发布失败' })
      }
    } catch (error) {
      console.error('发布帖子失败:', error)
      promptAction.showToast({ message: '发布失败，请稍后重试' })
    } finally {
      this.isPublishing = false
    }
  }

  @Builder
  SubjectDialog(): void {
    Column() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.4)')
        .onClick(() => {
          this.showSubjectDialog = false;
        })

      // 弹窗内容
      Column() {
        // 标题
        Text('选择科目')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .margin({ top: 16, bottom: 16 })

        // 选项列表
        ForEach(this.subjectOptions, (item: SubjectOption) => {
          Row() {
            Text(item.name)
              .fontSize(14)
              .fontColor(item.selected ? '#4e90ff' : '#333333')

            if (item.selected) {
              // Image($rawfile('check.png'))
              //   .width(16)
              //   .height(16)
              //   .margin({ left: 8 })
            }
          }
          .width('100%')
          .height(44)
          .padding({ left: 16, right: 16 })
          .backgroundColor('#FFFFFF')
          .onClick(() => {
            this.selectSubject(item.id);
          })
        })
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius({ topLeft: 16, topRight: 16 })
      .position({ x: 0, y: '100%' })
      .translate({ y: -200 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  TagDialog(): void {
    Column() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.4)')
        .onClick(() => {
          this.showTagDialog = false;
        })

      // 弹窗内容
      Column() {
        // 标题
        Text('选择标签')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .margin({ top: 16, bottom: 16 })

        // 选项列表
        ForEach(this.tagOptions, (item: TagOption) => {
          Row() {
            Text(item.label)
              .fontSize(14)
              .fontColor(item.selected ? '#4e90ff' : '#333333')

            if (item.selected) {
              // Image($rawfile('check.png'))
              //   .width(16)
              //   .height(16)
              //   .margin({ left: 8 })
            }
          }
          .width('100%')
          .height(44)
          .padding({ left: 16, right: 16 })
          .backgroundColor('#FFFFFF')
          .onClick(() => {
            this.selectTag(item.value);
          })
        })
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius({ topLeft: 16, topRight: 16 })
      .position({ x: 0, y: '100%' })
      .translate({ y: -200 })
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Column() {
      // 顶部区域 - 导航栏和背景
      Stack({ alignContent: Alignment.Top }) {
        // 背景颜色
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#f5f5f5') // 设置整体背景颜色

        // 背景图（仅在顶部显示）
        Image($rawfile('community_top_bg.png'))
          .width('100%')
          .height(600)// 只在顶部显示一部分
          .position({ x: 0, y: 0 })

        Column() {
          // 顶部导航栏
          Row() {
            // 返回按钮
            Image($rawfile('left_icon.png'))
              .width(14)
              .height(14)
              .fillColor('#FFFFFF')// 在蓝色背景上使用白色图标
              .onClick(() => {
                router.back()
              })

            // 标题
            Text('发布')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF') // 改为白色，便于在蓝色背景上显示

            // 右侧空白占位，保持布局平衡
            Blank()
              .width(14)
              .height(14)
          }
          .width('100%')
          .height(40)
          .padding({ left: 16, right: 16 })
          .justifyContent(FlexAlign.SpaceBetween) // 两端对齐
          .alignItems(VerticalAlign.Center) // 垂直居中
          .backgroundColor('transparent') // 改为透明背景

          // 内容区域 - 使用Scroll确保内容可滚动
          Scroll() {
            Column() {
              // 内容卡片
              Column() {
                // 标题输入区域
                Column() {
                  Row() {
                    Text('标题')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')

                    Text('*')
                      .fontSize(16)
                      .fontColor('#FF4d4f')
                  }
                  .width('100%')
                  .margin({ bottom: 8 })

                  TextInput({ placeholder: '请输入帖子标题（必填）' })
                    .fontSize(16)
                    .height(48)
                    .backgroundColor('#F5F5F5')
                    .padding({ left: 16, right: 16 })
                    .width('100%')
                    .borderRadius(8)
                    .onChange((value: string) => {
                      this.postTitle = value
                    })
                }
                .backgroundColor('#FFFFFF')
                .margin({ top: 12 })

                // 科目和标签选择
                Row() {
                  // 科目选择
                  Row() {
                    Text(this.getSelectedSubject())
                      .fontSize(14)
                      .fontColor(this.selectedSubject === -1 ? '#999999' : '#333333')

                    Image($rawfile('right2@2x.png'))
                      .width(12)
                      .height(12)
                      .margin({ left: 4 })
                  }
                  .onClick(() => {
                    this.showSubjectSelectDialog();
                  })
                  .padding({
                    left: 16,
                    right: 16,
                    top: 12,
                    bottom: 12
                  })
                  .backgroundColor('#FFFFFF')
                  .borderRadius(4)

                  // 标签选择
                  Row() {
                    Text(this.getSelectedTag())
                      .fontSize(14)
                      .fontColor(this.selectedTag === '' ? '#999999' : '#333333')

                    Image($rawfile('right2@2x.png'))
                      .width(12)
                      .height(12)
                      .margin({ left: 4 })
                  }
                  .onClick(() => {
                    this.showTagSelectDialog();
                  })
                  .padding({
                    left: 16,
                    right: 16,
                    top: 12,
                    bottom: 12
                  })
                  .backgroundColor('#FFFFFF')
                  .borderRadius(4)
                  .margin({ left: 12 })
                }
                .width('100%')
                .padding({ top: 12, bottom: 12 })

                // 图片上传区域
                Column() {
                  Row() {
                    Text('图片')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')
                  }
                  .width('100%')
                  .margin({ bottom: 8 })

                  // 已上传图片展示区域
                  if (this.uploadedImages.length > 0) {
                    Grid() {
                      ForEach(this.uploadedImages, (imageUrl: string, index: number) => {
                        GridItem() {
                          Stack() {
                            Image(imageUrl)
                              .width('100%')
                              .height('100%')
                              .objectFit(ImageFit.Cover)

                            Button() {
                              Image($rawfile('del.png'))
                                .width(20)
                                .height(20)
                            }
                            .width(24)
                            .height(24)
                            .position({ x: '100%', y: 0 })
                            .translate({ x: -20, y: -4 })
                            .backgroundColor('rgba(0, 0, 0, 0)')
                            .borderRadius(12)
                            .onClick(() => {
                              this.deleteImage(index);
                            })
                          }
                        }
                        .width('100%')
                        .height(100)
                        .borderRadius(8)
                        .margin(4)
                      })
                    }
                    .columnsTemplate('1fr 1fr 1fr')
                    .columnsGap(8)
                    .rowsGap(8)
                    .width('100%')
                    .margin({ bottom: 12 })
                  } else {
                    // 上传按钮
                    Button() {
                      Row() {
                        Image($rawfile('upload.png'))
                          .width(24)
                          .height(24)
                          .margin({ right: 8 })

                        Text('添加图片')
                          .fontSize(14)
                          .fontColor('#666666')
                      }
                      .width('100%')
                      .height('100%')
                      .justifyContent(FlexAlign.Center)
                      .alignItems(VerticalAlign.Center)
                    }
                    .width('100%')
                    .height(100)
                    .backgroundColor('#F5F5F5')
                    .enabled(!this.isUploading)
                    .onClick(() => {
                      this.selectAndUploadImage();
                    })
                  }
                }
                .backgroundColor('#FFFFFF')
                .margin({ top: 12 })

                // 内容输入区域
                Column() {
                  Row() {
                    Text('内容')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')

                    Text('*')
                      .fontSize(16)
                      .fontColor('#FF4d4f')
                  }
                  .width('100%')
                  .margin({ bottom: 8 })

                  TextArea({ placeholder: '请输入帖子内容（必填）' })
                    .fontSize(16)
                    .height(200)
                    .backgroundColor('#F5F5F5')
                    .padding(16)
                    .width('100%')
                    .borderRadius(8)
                    .onChange((value: string) => {
                      this.postContent = value
                    })
                }
                .backgroundColor('#FFFFFF')
                .margin({ top: 12 })

                // 发布按钮
                Button('发布')
                  .width('90%')
                  .height(44)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .backgroundColor('#4e90ff')
                  .margin({ top: 32 })
                  .enabled(!this.isPublishing)
                  .onClick(() => {
                    this.publishPost()
                  })
              }
              .width('90%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
            }
            .width('100%')
            .padding({ top: 16, bottom: 30 })
          }
        }
      }
    }
    .width('100%')
    .height('100%')
  }
}
