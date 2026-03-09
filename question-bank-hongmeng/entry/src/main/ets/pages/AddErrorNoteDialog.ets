// 新增错题笔记界面
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { RequestAxios } from '../http/axios';
import { JSON } from '@kit.ArkTS';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';

// 定义路由参数接口
interface ErrorNoteParams {
  questionId: number;
  questionContent: string;
  questionType: number;
  subjectId: number;
  subjectName: string;
  correctAnswer?: string;
  userAnswer?: string;
}

// 定义新增错题笔记请求参数接口
interface AddErrorNoteParams {
  questionId: number;
  noteContent: string;
  noteTitle: string;
  wrongReason: number; // 修改为数字类型：1-知识点掌握不足
}

// 定义新增错题笔记响应接口
interface AddErrorNoteResponse {
  code: number;
  msg: string;
  data: object | null;
}

// 定义题目内容项接口
interface ContentItem {
  index: number;
  type: string;
  content: string;
  width?: string;
  height?: string;
}

@Entry
@Component
struct AddErrorNoteDialog {
  // 接收路由参数
  @State params: ErrorNoteParams = router.getParams() as ErrorNoteParams;
  
  // 表单数据状态
  @State userRemark: string = ''; // 用户笔记内容
  @State noteTitle: string = ''; // 错题笔记标题
  @State isSubmitting: boolean = false; // 是否正在提交
  
  // 错题标签状态
  @State selectedErrorTag: string = ''; // 选中的错题标签
  @State errorTags: string[] = [
    '知识点掌握不足',
    '粗心大意，读题不仔细', 
    '解题思路不清晰',
    '计算/操作失误'
  ]; // 错题标签列表

  aboutToAppear() {
    // 打印接收到的参数
    console.info('新增错题笔记页面接收到的参数：', JSON.stringify(this.params));
    
    // 设置状态栏为透明
    try {
      const context = getContext(this) as common.UIAbilityContext;
      window.getLastWindow(context).then((win) => {
        win.setWindowSystemBarEnable(['status']);
        win.setWindowSystemBarProperties({
          statusBarColor: '#00000000',  // 完全透明
          navigationBarColor: '#FFFFFF',
          statusBarContentColor: '#FFFFFF',  // 状态栏内容为白色
          navigationBarContentColor: '#000000'
        });
      }).catch(() => {
        console.error('设置状态栏失败: ');
      });
    } catch (error) {
      console.error('设置状态栏失败: ' + error);
    }
  }

  // 返回上一页
  goBack(): void {
    router.back();
  }

  // 获取题目类型名称
  getQuestionTypeName(questionType: number): string {
    switch (questionType) {
      case 1:
        return '单选题';
      case 2:
        return '多选题';
      case 3:
        return '判断题';
      case 4:
        return '填空题';
      case 5:
        return '简错题';
      default:
        return '未知题型';
    }
  }

  // 解析题目内容JSON字符串
  parseQuestionContent(): ContentItem[] {
    try {
      if (this.params.questionContent) {
        return JSON.parse(this.params.questionContent) as ContentItem[];
      }
    } catch (error) {
      console.error('解析题目内容失败:', error);
      // 如果解析失败，将内容作为纯文本处理
      return [{
        index: 1,
        type: 'text',
        content: this.params.questionContent || '暂无题目内容'
      }];
    }
    return [{
      index: 1,
      type: 'text',
      content: '暂无题目内容'
    }];
  }

  // 生成填空项文本（下划线）
  generateGapText(content: string): string {
    // 根据内容长度生成对应数量的下划线
    const length = content ? Math.max(content.length, 4) : 8;
    return '_'.repeat(length);
  }

  // 打开图片预览
  openImagePreview(imageUrl: string): void {
    // 这里可以实现图片预览功能
    console.info('预览图片:', imageUrl);
  }

  // 处理笔记内容输入变化
  onUserRemarkChange(value: string) {
    this.userRemark = value;
  }

  // 处理标题输入变化
  onNoteTitleChange(value: string) {
    this.noteTitle = value;
  }

  // 选择错题标签
  selectErrorTag(tag: string) {
    this.selectedErrorTag = tag;
    console.info('选择错题标签：', tag);
  }

  // 验证表单数据
  validateForm(): boolean {
    if (!this.selectedErrorTag) {
      promptAction.showToast({
        message: '请选择错题标签',
        duration: 2000
      });
      return false;
    }

    // 只有选择"知识点掌握不足"时才需要验证笔记内容
    if (this.selectedErrorTag === '知识点掌握不足') {
      if (!this.noteTitle.trim()) {
        promptAction.showToast({
          message: '请输入笔记标题',
          duration: 2000
        });
        return false;
      }

      if (this.noteTitle.trim().length < 2) {
        promptAction.showToast({
          message: '笔记标题至少需要2个字符',
          duration: 2000
        });
        return false;
      }

      if (!this.userRemark.trim()) {
        promptAction.showToast({
          message: '选择"知识点掌握不足"需要输入笔记内容',
        duration: 2000
      });
      return false;
    }

    if (this.userRemark.trim().length < 5) {
      promptAction.showToast({
        message: '笔记内容至少需要5个字符',
        duration: 2000
      });
      return false;
      }
    }

    return true;
  }

  // 提交错题笔记
  async submitErrorNote() {
    if (!this.validateForm()) {
      return;
    }

    try {
      this.isSubmitting = true;

      // 只有选择"知识点掌握不足"时才调用保存错题笔记接口
      if (this.selectedErrorTag === '知识点掌握不足') {
      const params: AddErrorNoteParams = {
        questionId: this.params.questionId,
          noteContent: this.userRemark.trim(),
          noteTitle: this.noteTitle.trim(),
          wrongReason: 1 // 知识点掌握不足对应数字1
      };

      console.info('新增错题笔记请求参数：', JSON.stringify(params));

      // 调用新增错题笔记接口
        const result = await RequestAxios.post<AddErrorNoteResponse>('/service/note', params);

      console.log('新增错题笔记接口返回结果：', JSON.stringify(result));

      if (result.code === 200) {
        promptAction.showToast({
          message: '错题笔记添加成功！',
          duration: 2000
        });
      } else {
        console.error('新增错题笔记失败：', result.msg);
        promptAction.showToast({
          message: result.msg || '添加失败，请稍后再试',
          duration: 3000
        });
          return;
        }
      } else {
        // 其他标签选择后直接提示完成，不调用接口
        promptAction.showToast({
          message: `已选择标签：${this.selectedErrorTag}`,
          duration: 2000
        });
      }

      // 延迟返回上一页，让用户看到提示
      setTimeout(() => {
        router.back();
      }, 1500);

    } catch (error) {
      console.error('操作失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '网络错误，请稍后再试',
        duration: 3000
      });
    } finally {
      this.isSubmitting = false;
    }
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景图
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      // 顶部导航栏
      Row() {
        // 返回按钮
        Image($rawfile('left_icon.png'))
          .width(14)
          .height(14)
          .fillColor('#FFFFFF')
          .onClick(() => this.goBack())

        // 标题
        Text('新增错题笔记')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // 占位元素，保持标题居中
        Column()
          .width(14)
          .height(14)
      }
      .width('90%')
      .height(60)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .margin({ top: 0 })
      .zIndex(999)

      // 主要内容区域
      Column() {
        // 滚动内容区域
        Scroll() {
          Column() {
            // 题目信息卡片
            Column() {
              // 卡片标题
              Row() {
                Text('题目信息')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Text(this.getQuestionTypeName(this.params.questionType))
                  .fontSize(14)
                  .fontColor('#4A90E2')
                  .backgroundColor('#F0F8FF')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .borderRadius(4)
              }
              .width('100%')
              .margin({ bottom: 16 })

              // 科目信息
              Row() {
                Text('所属科目：')
                  .fontSize(14)
                  .fontColor('#666666')

                Text(this.params.subjectName || '未知科目')
                  .fontSize(14)
                  .fontColor('#333333')
                  .fontWeight(FontWeight.Medium)
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .margin({ bottom: 12 })

              // 题目内容
              Text('题目内容：')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 8 })

              // 题目内容（支持文本和图片混合显示）
              Column() {
                ForEach(this.parseQuestionContent(), (item: ContentItem, index: number) => {
                  if (item.type === 'text') {
                    // 显示文本内容
                    Text(item.content)
                      .fontSize(15)
                      .fontColor('#333333')
                      .lineHeight(22)
                      .width('100%')
                      .margin({ bottom: 4 })
                  } else if (item.type === 'image') {
                    // 显示图片内容
                    Image(item.content)
                      .width(item.width ? item.width : '100%')
                      .height(item.height ? item.height : 200)
                      .objectFit(ImageFit.Contain)
                      .backgroundColor('#FFFFFF')
                      .borderRadius(8)
                      .margin({ bottom: 8 })
                      .alt('题目图片')
                      .border({ width: 1, color: '#E8E8E8' })
                      .onComplete(() => {
                        console.log('题目图片加载成功');
                      })
                      .onError(() => {
                        console.error('题目图片加载失败');
                      })
                      .onClick(() => {
                        // 点击图片时打开预览
                        this.openImagePreview(item.content);
                      })
                  } else if (item.type === 'gap') {
                    // 显示填空项（下划线）
                    Text(this.generateGapText(item.content))
                      .fontSize(15)
                      .fontColor('#666666')
                      .fontWeight(FontWeight.Medium)
                      .lineHeight(22)
                      .textAlign(TextAlign.Center)
                      .backgroundColor('#F5F5F5')
                      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                      .borderRadius(4)
                      .margin({ bottom: 4 })
                  }
                })
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#F8F9FA')
              .borderRadius(8)
              .border({
                width: 1,
                color: '#E0E0E0'
              })
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ bottom: 16 })

            // 错题标签选择卡片
            Column() {
              Text('错题标签')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 16 })

              Text('请选择错题类型：')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 12 })

              // 标签选择网格
              Grid() {
                ForEach(this.errorTags, (tag: string, index: number) => {
                  GridItem() {
                    Text(tag)
                      .fontSize(14)
                      .fontColor(this.selectedErrorTag === tag ? '#FFFFFF' : '#333333')
                      .textAlign(TextAlign.Center)
                      .width('100%')
                      .height(40)
                      .backgroundColor(this.selectedErrorTag === tag ? '#4A90E2' : '#F8F9FA')
                      .borderRadius(8)
                      .border({
                        width: 1,
                        color: this.selectedErrorTag === tag ? '#4A90E2' : '#E0E0E0'
                      })
                      .padding({ left: 8, right: 8 })
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .onClick(() => this.selectErrorTag(tag))
                  }
                })
              }
              .columnsTemplate('1fr 1fr')
              .rowsTemplate('1fr 1fr')
              .columnsGap(12)
              .rowsGap(12)
              .width('100%')
              .height(96)
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ bottom: 46 })
            .alignItems(HorizontalAlign.Start)

            // 标题输入卡片（仅在选择"知识点掌握不足"时显示）
            if (this.selectedErrorTag === '知识点掌握不足') {
              Column() {
                Text('笔记标题')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 16 })

                Text('请输入笔记标题：')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 8 })

                TextInput({
                  text: this.noteTitle,
                  placeholder: '例如：光合作用易错点、化学方程式配平要点...'
                })
                  .width('100%')
                  .height(44)
                  .fontSize(15)
                  .fontColor('#333333')
                  .backgroundColor('#F8F9FA')
                  .borderRadius(8)
                  .border({
                    width: 1,
                    color: this.noteTitle.trim() !== '' ? '#4A90E2' : '#E0E0E0'
                  })
                  .padding({ left: 12, right: 12 })
                  .onChange((value: string) => this.onNoteTitleChange(value))

                // 字数统计
                Row() {
                  Text(`${this.noteTitle.trim().length} 字符`)
                    .fontSize(12)
                    .fontColor(this.noteTitle.trim().length >= 2 ? '#28A745' : '#999999')
                    .layoutWeight(1)

                  Text('至少2个字符')
                    .fontSize(12)
                    .fontColor('#999999')
                }
                .width('100%')
                .margin({ top: 8 })
              }
              .width('100%')
              .padding(20)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .margin({ bottom: 16 })
              .alignItems(HorizontalAlign.Start)
            }

            // 笔记内容输入卡片（仅在选择"知识点掌握不足"时显示）
            if (this.selectedErrorTag === '知识点掌握不足') {
              Column() {
                Text('笔记内容')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 16 })

              Text('请输入您的学习笔记：')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 8 })

              TextArea({
                text: this.userRemark,
                placeholder: '请记录您对这道题的理解、易错点、解题思路等...\n\n例如：\n• 这道题考查的知识点是...\n• 我做错的原因是...\n• 正确的解题思路应该是...\n• 需要注意的地方...'
              })
                .width('100%')
                .height(150)
                .fontSize(15)
                .fontColor('#333333')
                .backgroundColor('#F8F9FA')
                .borderRadius(8)
                .border({
                  width: 1,
                  color: this.userRemark.trim() !== '' ? '#4A90E2' : '#E0E0E0'
                })
                .padding(12)
                .onChange((value: string) => this.onUserRemarkChange(value))

              // 字数统计
              Row() {
                Text(`${this.userRemark.trim().length} 字符`)
                  .fontSize(12)
                  .fontColor(this.userRemark.trim().length >= 5 ? '#28A745' : '#999999')
                  .layoutWeight(1)

                Text('至少5个字符')
                  .fontSize(12)
                  .fontColor('#999999')
              }
              .width('100%')
              .margin({ top: 8 })
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ bottom: 16 })
            .alignItems(HorizontalAlign.Start)
            }
          }
          .width('90%')
          .alignSelf(ItemAlign.Center)
          .padding({ bottom: 100 })
        }
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .margin({ top: 70 })

      // 底部提交按钮 - 固定在界面底部
      Row() {
        Button() {
          if (this.isSubmitting) {
            Row() {
              LoadingProgress()
                .width(20)
                .height(20)
                .color('#FFFFFF')
                .margin({ right: 8 })
              
              Text('处理中...')
                .fontSize(16)
                .fontColor('#FFFFFF')
            }
          } else {
            Text(this.selectedErrorTag === '知识点掌握不足' ? '保存错题笔记' : '确认选择')
              .fontSize(16)
              .fontColor('#FFFFFF')
          }
        }
        .width('90%')
        .height(48)
        .backgroundColor(this.isSubmitting ? '#CCCCCC' : '#4A90E2')
        .borderRadius(8)
        .enabled(!this.isSubmitting)
        .onClick(() => this.submitErrorNote())
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 16, bottom: 20 })
      .backgroundColor('#FFFFFF')
      .position({ x: 0, y: '100%' })
      .translate({ y: -84 })
      .zIndex(100)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
} 