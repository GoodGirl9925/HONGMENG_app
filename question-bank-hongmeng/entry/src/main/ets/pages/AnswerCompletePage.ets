import router from '@ohos.router';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { RequestAxios } from '../http/axios';
import { JSON } from '@kit.ArkTS';

// 定义用户答题记录详情接口
interface MemberAnswerQuest {
  questionId: number;        // 题目ID
  userAnswer: string;        // 用户答案
  userAnswerPath?: string[]; // 用户答案图片（可选）
}

// 定义答题完成页面接收的参数接口
interface AnswerCompleteParams {
  totalQuestions: number;                      // 总题目数
  usedTime: string;                           // 用时
  subjectName: string;                        // 科目名称
  questionTypeName: string;                   // 题型名称
  questionType?: number;                      // 题目类型：1-单选，2-多选，3-填空，4-判断等
  correctCount?: number;                      // 答对题数（可选）
  wrongCount?: number;                        // 答错题数（可选）
  recordId?: number;                          // 练习记录ID（用于错题回顾）
  recordTitle?: string;                       // 答题记录标题
  quesitonRecordDetailVoList: MemberAnswerQuest[]; // 用户答题记录详情
}

// 定义上传答题记录请求参数接口
interface UploadRecordParams {
  recordId: number;
  recordTitle: string;
  answerTime:string;
  quesitonRecordDetailVoList: MemberAnswerQuest[];
}

// 定义上传答题记录响应数据接口
interface UploadRecordData {
  memberId: number;
  recordId: number;
  recordTitle: string | null;
  quesitonRecordDetailVoList: MemberAnswerQuest[];
}

// 定义上传答题记录响应接口
interface UploadRecordResponse {
  code: number;
  msg: string;
  data?: UploadRecordData;
}

@Entry
@Component
struct AnswerCompletePage {
  // 接收路由参数
  @State params: AnswerCompleteParams = router.getParams() as AnswerCompleteParams;
  // 答题标题输入状态
  @State recordTitle: string = this.params.recordTitle || '';
  // 上传状态
  @State isUploading: boolean = false;
  // 是否已上传
  @State isUploaded: boolean = false;

  aboutToAppear() {
    // 设置状态栏为透明
    try {
      const context = getContext(this) as common.UIAbilityContext;
      window.getLastWindow(context).then((win) => {
        win.setWindowSystemBarEnable(['status']);
        win.setWindowSystemBarProperties({
          statusBarColor: '#00000000', // 完全透明
          navigationBarColor: '#FFFFFF',
          statusBarContentColor: '#FFFFFF', // 状态栏内容为白色
          navigationBarContentColor: '#000000'
        });
      }).catch(() => {
        console.error('设置状态栏失败');
      });
    } catch (error) {
      console.error('设置状态栏失败: ' + error);
    }
  }

  // 返回首页
  async goHome(): Promise<void> {
    try {
      // 先上传答题记录
      await this.uploadAnswerRecord();
      
      // 上传成功或已上传后返回首页
      router.back();
    } catch (error) {
      console.error('返回首页前上传答题记录失败:', error);
      // 即使上传失败也允许返回，但给用户提示
      promptAction.showToast({
        message: '答题记录上传失败，但仍可返回',
        duration: 2000
      });
      router.back();
    }
  }

  // 错题回顾功能
  async reviewWrongQuestions(): Promise<void> {
    try {
      // 先上传答题记录
      await this.uploadAnswerRecord();
      
      // 上传成功后检查是否有recordId参数
      if (this.params.recordId) {
        console.info('错题回顾，记录ID:', this.params.recordId);
        // 跳转到BlankPracticeErrorReview界面，携带recordId和科目名称参数
        router.pushUrl({
          url: 'pages/BlankPracticeErrorReviewNew',
          params: {
            recordId: this.params.recordId,
            subjectName: this.params.subjectName || '未知科目'
          }
        }).catch((error: Error) => {
          console.error('跳转错题回顾页面失败:', error.message);
          promptAction.showToast({
            message: '跳转失败，请稍后再试',
            duration: 2000
          });
        });
      } else {
        // 没有recordId时提示用户
        console.info('错题回顾功能：缺少recordId参数');
        promptAction.showToast({
          message: '暂无错题记录可回顾',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('错题回顾前上传答题记录失败:', error);
      // 即使上传失败也允许跳转，但给用户提示
      promptAction.showToast({
        message: '答题记录上传失败，但仍可查看错题',
        duration: 2000
      });
      
      // 检查是否有recordId参数
      if (this.params.recordId) {  
        router.pushUrl({
          url: 'pages/BlankPracticeErrorReviewNew',
          params: {
            recordId: this.params.recordId,
            subjectName: this.params.subjectName || '未知科目'
          }
        }).catch((error: Error) => {
          console.error('跳转错题回顾页面失败:', error.message);
          promptAction.showToast({
            message: '跳转失败，请稍后再试',
            duration: 2000
          });
        });
      } else {
        promptAction.showToast({
          message: '暂无错题记录可回顾',
          duration: 2000
        });
      }
    }
  }

  // 查看答题记录功能
  async viewAnswerRecord(): Promise<void> {
    try {
      // 先上传答题记录
      await this.uploadAnswerRecord();
      
      // 上传成功后跳转到答题记录页面
      if (this.params.recordId) {
        console.info('查看答题记录，记录ID:', this.params.recordId);
        // 跳转到答题记录页面，可以跳转到BlankPracticeCount页面或其他记录页面
        router.pushUrl({
          url: 'pages/BlankPracticeCount'
        }).catch((error: Error) => {
          console.error('跳转答题记录页面失败:', error.message);
          promptAction.showToast({
            message: '跳转失败，请稍后再试',
            duration: 2000
          });
        });
      } else {
        router.pushUrl({
          url: 'pages/BlankPracticeCount'
        }).catch((error: Error) => {
          console.error('跳转答题记录页面失败:', error.message);
          promptAction.showToast({
            message: '跳转失败，请稍后再试',
            duration: 2000
          });
        });
      }
    } catch (error) {
      console.error('查看答题记录前上传答题记录失败:', error);
      // 即使上传失败也允许跳转，但给用户提示
      promptAction.showToast({
        message: '答题记录上传失败，但仍可查看记录',
        duration: 2000
      });
      
      router.pushUrl({
        url: 'pages/BlankPracticeCount'
      }).catch((error: Error) => {
        console.error('跳转答题记录页面失败:', error.message);
        promptAction.showToast({
          message: '跳转失败，请稍后再试',
          duration: 2000
        });
      });
    }
  }

  // 判断是否为选择题（单选或多选）
  isChoiceQuestion(): boolean {
    // questionType: 1-单选，2-多选
    return this.params.questionType === 1 || this.params.questionType === 2;
  }

  // 上传答题记录
  async uploadAnswerRecord(): Promise<void> {
    // 如果已经上传过，直接返回
    if (this.isUploaded) {
      console.info('答题记录已上传，跳过重复上传');
      return;
    }

    // 如果正在上传中，等待上传完成
    if (this.isUploading) {
      console.info('答题记录正在上传中，等待完成');
      // 等待上传状态结束
      return new Promise((resolve, reject) => {
        const checkUploadStatus = () => {
          if (!this.isUploading) {
            if (this.isUploaded) {
              resolve();
            } else {
              reject(new Error('上传失败'));
            }
          } else {
            setTimeout(checkUploadStatus, 100);
          }
        };
        checkUploadStatus();
      });
    }

    // 自动生成默认标题
    if (!this.recordTitle.trim()) {
      const currentTime = new Date();
      const month = String(currentTime.getMonth() + 1).padStart(2, '0');
      const day = String(currentTime.getDate()).padStart(2, '0');
      const hour = String(currentTime.getHours()).padStart(2, '0');
      const minute = String(currentTime.getMinutes()).padStart(2, '0');
      
      this.recordTitle = `${this.params.subjectName || '练习'}-${month}${day}-${hour}${minute}`;
    }

    // 检查答题记录详情数据是否存在
    if (!this.params.quesitonRecordDetailVoList || this.params.quesitonRecordDetailVoList.length === 0) {
      const error = new Error('答题记录数据为空，无法上传');
      console.error(error.message);
      throw error;
    }

    // 验证答题记录详情数据的完整性
    const invalidRecord = this.params.quesitonRecordDetailVoList.find(record => 
      !record.questionId || record.userAnswer === undefined || record.userAnswer === null
    );
    
    if (invalidRecord) {
      const error = new Error('答题记录数据不完整，无法上传');
      console.error('发现无效的答题记录:', invalidRecord);
      throw error;
    }

    try {
      this.isUploading = true;
      
      const uploadParams: UploadRecordParams = {
        recordId: this.params.recordId || 0,
        recordTitle: this.recordTitle.trim(),
        answerTime:this.params.usedTime,
        quesitonRecordDetailVoList: this.params.quesitonRecordDetailVoList
      };

      console.info('开始上传答题记录:', JSON.stringify({
        recordId: uploadParams.recordId,
        recordTitle: uploadParams.recordTitle,
        answerTime:this.params.usedTime,
        quesitonRecordDetailVoList: `${uploadParams.quesitonRecordDetailVoList.length}条答题记录`
      }));
      
      // 调用上传接口
      const result = await RequestAxios.post<UploadRecordResponse>('/service/question/testEnd', uploadParams);

      if (result.code === 200) {
        this.isUploaded = true;
        console.info('答题记录上传成功', JSON.stringify(result));
        // 静默上传，不显示Toast提示
      } else {
        const error = new Error(result.msg || '上传失败，请稍后再试');
        console.error('上传答题记录失败:', result.msg);
        throw error;
      }
    } catch (error) {
      console.error('上传答题记录异常:', error);
    
    } finally {
      this.isUploading = false;
    }
  }

  // 完成答题功能 - 上报答题记录并返回BlankPracticeCount
  async completeAnswer(): Promise<void> {
    try {
      // 先上传答题记录（不需要在这里设置isUploading，uploadAnswerRecord内部会处理）
      await this.uploadAnswerRecord();
      
      // 上传成功后返回BlankPracticeCount界面
      promptAction.showToast({
        message: '答题记录保存成功！',
        duration: 1500
      });
      
      // 延迟跳转让用户看到成功提示
      setTimeout(() => {
        // 使用router.back()返回到BlankPracticeCount界面
        router.back({
          url: 'pages/BlankPracticeCount'
        })
      }, 1000);
      
    } catch (error) {
      console.error('完成答题失败:', error);
      promptAction.showToast({
        message: '保存答题记录失败，请稍后再试',
        duration: 3000
      });
    }
  }

  build() {
    Stack() {
      // 背景图
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      // 主要内容区域
      Scroll() {
        Column() {
          // 顶部导航栏
          Row() {
            Image($rawfile('left_icon.png'))
              .width(14)
              .height(14)
              .fillColor('#FFFFFF')
              .onClick(() => this.goHome())

            Text('答题完成')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')

            Blank()
              .width(14)
              .height(14)
          }
          .width('100%')
          .height(50)
          .justifyContent(FlexAlign.SpaceBetween)
          .padding({ left: 16, right: 16 })

          // 完成状态图标
          Column() {
            // 使用文字图标替代可能不存在的图片资源
            Text('✅')
              .fontSize(60)
              .margin({ bottom: 16 })

            Text('恭喜完成！')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#4CAF50')
              .margin({ bottom: 8 })

            Text('您已成功完成本次练习')
              .fontSize(14)
              .fontColor('#666666')
          }
          .alignItems(HorizontalAlign.Center)
          .margin({ top: 40, bottom: 32 })

          // 答题统计卡片
          Column() {
            // 卡片标题
            Row() {
              Divider()
                .vertical(true)
                .height(16)
                .width(3)
                .color('#367cfc')
                .margin({ right: 8 })
              
              Text('答题统计')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
            }
            .width('100%')
            .margin({ bottom: 20 })
            .justifyContent(FlexAlign.Start)

            // 统计数据
            Column({ space: 16 }) {
              // 完成题数
              Row() {
                Row() {
                  Text('📝')
                    .fontSize(16)
                    .margin({ right: 8 })
                  
                  Text('完成题数')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                
                Blank()
                
                Text(`${this.params.totalQuestions} 题`)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
              }
              .width('100%')
              .height(24)
              .alignItems(VerticalAlign.Center)

              // 用时
              Row() {
                Row() {
                  Text('⏱️')
                    .fontSize(16)
                    .margin({ right: 8 })
                  
                  Text('用时')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                
                Blank()
                
                Text(this.params.usedTime)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
              }
              .width('100%')
              .height(24)
              .alignItems(VerticalAlign.Center)

              // 科目
              Row() {
                Row() {
                  Text('📚')
                    .fontSize(16)
                    .margin({ right: 8 })
                  
                  Text('科目')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                
                Blank()
                
                Text(this.params.subjectName)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
              }
              .width('100%')
              .height(24)
              .alignItems(VerticalAlign.Center)

              // 题型
              Row() {
                Row() {
                  Text('🎯')
                    .fontSize(16)
                    .margin({ right: 8 })
                  
                  Text('题型')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                
                Blank()
                
                Text(this.params.questionTypeName)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
              }
              .width('100%')
              .height(24)
              .alignItems(VerticalAlign.Center)

              // 如果有正确率信息则显示
              if (this.params.correctCount !== undefined && this.params.wrongCount !== undefined) {
                Row() {
                  Row() {
                    Text('📊')
                      .fontSize(16)
                      .margin({ right: 8 })
                    
                    Text('正确率')
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                  
                  Blank()
                  
                  Text(`${Math.round((this.params.correctCount / this.params.totalQuestions) * 100)}%`)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                }
                .width('100%')
                .height(24)
                .alignItems(VerticalAlign.Center)
              }
            }
            .padding({ top: 8, bottom: 8 })
          }
          .width('95%')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .padding(20)
          .shadow({
            radius: 8,
            color: 'rgba(0, 0, 0, 0.1)',
            offsetX: 0,
            offsetY: 2
          })
          .margin({ bottom: 24 })

          // 答题标题输入区域
          Column() {
            // 卡片标题
            Row() {
              Divider()
                .vertical(true)
                .height(16)
                .width(3)
                .color('#367cfc')
                .margin({ right: 8 })
              
              Text('答题记录标题')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
            }
            .width('100%')
            .margin({ bottom: 16 })
            .justifyContent(FlexAlign.Start)

            // 标题输入框
            Column({ space: 8 }) {
              Text('请为本次答题记录起一个标题')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)

              // 显示答题记录信息
              Row() {
                Text(`📊 本次共答题 ${this.params.quesitonRecordDetailVoList?.length || 0} 题`)
                  .fontSize(14)
                  .fontColor('#666666')
                
                Blank()
                
                Text(`完成 ${this.params.totalQuestions} 题`)
                  .fontSize(14)
                  .fontColor('#666666')
              }
              .width('100%')
              .padding({ top: 4, bottom: 4 })
              .backgroundColor('#F0F8FF')
              .borderRadius(6)
              .padding({ left: 12, right: 12, top: 8, bottom: 8 })

              TextInput({
                placeholder: '例如：第一次语文练习、模拟考试等',
                text: this.recordTitle
              })
                .width('100%')
                .height(48)
                .fontSize(16)
                .borderRadius(8)
                .backgroundColor('#F8F9FA')
                .placeholderColor('#999999')
                .placeholderFont({ size: 14 })
                .onChange((value: string) => {
                  this.recordTitle = value;
                })
                .maxLength(50) // 限制最大长度

              // 字符计数
              Text(`${this.recordTitle.length}/50`)
                .fontSize(12)
                .fontColor('#999999')
                .alignSelf(ItemAlign.End)

              // 提示信息
              Text('💡 点击"错题回顾"或"返回首页"时将自动保存答题记录')
                .fontSize(12)
                .fontColor('#999999')
                .alignSelf(ItemAlign.Start)
                .margin({ top: 8 })
            }
            .width('100%')
          }
          .width('95%')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .padding(20)
          .shadow({
            radius: 8,
            color: 'rgba(0, 0, 0, 0.1)',
            offsetX: 0,
            offsetY: 2
          })
          .margin({ bottom: 24 })

          // 操作按钮区域
          Column({ space: 12 }) {

            // 错题回顾按钮（所有题型都显示）
            Button() {
              Row() {
                Text('🔍')
                  .fontSize(16)
                  .margin({ right: 8 })
                
                Text('错题回顾')
                  .fontSize(16)
                  .fontColor('#FFFFFF')
                  .fontWeight(FontWeight.Medium)
              }
            }
            .width('95%')
            .height(48)
            .backgroundColor('#FF9800')
            .borderRadius(24)
            .shadow({
              radius: 6,
              color: 'rgba(255, 152, 0, 0.3)',
              offsetX: 0,
              offsetY: 2
            })
            .onClick(() => this.reviewWrongQuestions())
          }
          .margin({ bottom: 40 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 30, bottom: 20 })
      }
      .width('100%')
      .height('100%')
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .edgeEffect(EdgeEffect.Spring)
      .align(Alignment.TopStart)
    }
    .height('100%')
  }
} 