// 考试记录详情界面
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import web_webview from '@ohos.web.webview';

// 定义路由参数接口
interface ExamRecordDetailParams {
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
  memberRecords: number;
  memberTime: number;
  recordType: number;
  recordContent: string;
  recordStatics: string;
  memberPath: string;
  audioAttachmentPath: string | null;
  recordStatus: number;
}

// 定义题目统计接口
interface QuestionStatistic {
  question_number: string;
  remark: string;
  score: number;
  standard_answer: string;
  student_answer: string;
}

@Entry
@Component
struct ExamRecordDetail {
  // 页面参数
  @State recordData: ExamRecordDetailParams | null = null;
  @State loading: boolean = false;
  
  // 题目统计数据
  @State questionStats: QuestionStatistic[] = [];
  @State totalScore: number = 0;
  @State correctCount: number = 0;
  @State totalQuestions: number = 0;
  
  // Web预览相关
  @State isPreviewVisible: boolean = false;
  @State previewUrl: string = '';
  controller: web_webview.WebviewController = new web_webview.WebviewController();

  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as ExamRecordDetailParams;
    if (params) {
      this.recordData = params;
      this.parseQuestionStats();
    }
  }

  // 解析题目统计数据
  parseQuestionStats() {
    if (this.recordData && this.recordData.recordStatics) {
      try {
        this.questionStats = JSON.parse(this.recordData.recordStatics);
        this.totalQuestions = this.questionStats.length;
        this.correctCount = this.questionStats.filter(q => q.score > 0).length;
        this.totalScore = this.questionStats.reduce((sum, q) => sum + q.score, 0);
      } catch (error) {
        console.error('解析题目统计失败:', error);
        this.questionStats = [];
      }
    }
  }

  // 返回上一页
  goBack(): void {
    router.back();
  }

  // 格式化时间
  formatTime(seconds: number): string {
    if (seconds < 60) {
      return `${seconds}秒`;
    } else if (seconds < 3600) {
      const minutes = Math.floor(seconds / 60);
      const remainingSeconds = seconds % 60;
      return remainingSeconds > 0 ? `${minutes}分${remainingSeconds}秒` : `${minutes}分钟`;
    } else {
      const hours = Math.floor(seconds / 3600);
      const minutes = Math.floor((seconds % 3600) / 60);
      return `${hours}小时${minutes}分钟`;
    }
  }

  // 获取评分状态文本
  getScoreStatusText(recordStatus: number): string {
    switch (recordStatus) {
      case 1:
        return '未评分';
      case 2:
        return '已评分';
      default:
        return '未知状态';
    }
  }

  // 获取评分状态颜色
  getScoreStatusColor(recordStatus: number): string {
    switch (recordStatus) {
      case 1:
        return '#FF9500';
      case 2:
        return '#4CAF50';
      default:
        return '#999999';
    }
  }

  // 预览试卷
  previewExam() {
    if (this.recordData && this.recordData.ossUrl) {
      this.previewUrl = `https://view.officeapps.live.com/op/embed.aspx?src=${encodeURIComponent(this.recordData.ossUrl)}`;
      this.isPreviewVisible = true;
    }
  }

  // 预览答案
  previewAnswer() {
    if (this.recordData && this.recordData.answerOssPath) {
      this.previewUrl = `https://view.officeapps.live.com/op/embed.aspx?src=${encodeURIComponent(this.recordData.answerOssPath)}`;
      this.isPreviewVisible = true;
    }
  }

  // 查看答题卡
  viewAnswerSheet() {
    if (this.recordData && this.recordData.memberPath) {
      // 这里可以实现图片预览功能
      promptAction.showToast({
        message: '查看答题卡图片',
        duration: 2000
      });
    }
  }

  // 关闭预览
  closePreview(): void {
    this.isPreviewVisible = false;
    this.previewUrl = '';
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#F5F5F5')
        
      // 背景图
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(200)
        .objectFit(ImageFit.Cover)
        .position({ x: 0, y: 0 })
      
      // 主要内容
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
            
          Blank()
            .width(13)
            .height(13)
        }
        .width('90%')
        .height(50)
        .backgroundColor('transparent')
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ top: 0 })
        
        // 内容区域
        if (this.recordData) {
          Scroll() {
            Column() {
              // 基本信息卡片
              this.buildBasicInfoCard()
              
              // 成绩统计卡片
              if (this.recordData.recordStatus === 2) {
                this.buildScoreCard()
              }
              
              // 操作按钮卡片
              // this.buildActionCard()
              
              // 题目详情卡片（已评分时显示）
              if (this.recordData.recordStatus === 2 && this.questionStats.length > 0) {
                this.buildQuestionDetailCard()
              }
              
              // 评价建议卡片
              if (this.recordData.recordStatus === 2 && this.recordData.recordContent) {
                this.buildSuggestionCard()
              }
            }
            .width('100%')
            .padding({ bottom: 20 })
          }
          .layoutWeight(1)
          .width('100%')
          .margin({ top: 20 })
        }
      }
      .width('100%')
      .height('100%')
      
      // Web预览遮罩层
      if (this.isPreviewVisible) {
        Stack({ alignContent: Alignment.TopEnd }) {
          // 黑色背景
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('#000000')
          
          // Web组件
          Web({
            src: this.previewUrl,
            controller: this.controller
          })
            .width('100%')
            .height('100%')
          
          // 关闭按钮
          Button('✕')
            .width(40)
            .height(40)
            .fontSize(20)
            .fontColor('#FFFFFF')
            .backgroundColor('#00000080')
            .borderRadius(20)
            .margin({ top: 50, right: 20 })
            .onClick(() => this.closePreview())
        }
        .width('100%')
        .height('100%')
        .position({ x: 0, y: 0 })
        .zIndex(1000)
      }
    }
    .width('100%')
    .height('100%')
  }

  // 基本信息卡片
  @Builder
  buildBasicInfoCard() {
    Column() {
      // 试卷标题和状态
      Row() {
        Text(this.recordData!.examName)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        
        Text(this.getScoreStatusText(this.recordData!.recordStatus))
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor(this.getScoreStatusColor(this.recordData!.recordStatus))
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .borderRadius(12)
          .margin({ left: 12 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)
      .margin({ bottom: 16 })
      
      // 基本信息网格
      Column() {
        // 第一行
        Row() {
          this.buildInfoItem('📚', '学科', this.recordData!.subjectName)
          this.buildInfoItem('📅', '年份', this.recordData!.year.substring(0, 4) + '年')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: 12 })
        
        // 第二行
        Row() {
          this.buildInfoItem('🌍', '地区', this.recordData!.region)
          this.buildInfoItem('⏱️', '答题时长', this.formatTime(this.recordData!.memberTime))
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
    }
    .width('90%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 12, left: '5%', right: '5%' })
    .shadow({
      radius: 4,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  // 信息项组件
  @Builder
  buildInfoItem(icon: string, label: string, value: string) {
    Column() {
      Text(icon)
        .fontSize(20)
        .margin({ bottom: 4 })
      
      Text(label)
        .fontSize(12)
        .fontColor('#999999')
        .margin({ bottom: 2 })
      
      Text(value)
        .fontSize(14)
        .fontColor('#333333')
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width('45%')
    .alignItems(HorizontalAlign.Center)
  }

  // 成绩统计卡片
  @Builder
  buildScoreCard() {
    Column() {
      Text('📊 成绩统计')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ bottom: 16 })
      
      // 成绩数据
      Row() {
        // 总分
        Column() {
          Text(this.totalScore.toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4CAF50')
          
          Text('总分')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
        
        // 分隔线
        Line()
          .width(1)
          .height(40)
          .backgroundColor('#E5E5E5')
        
        // 正确题数
        Column() {
          Text(`${this.correctCount}/${this.totalQuestions}`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2196F3')
          
          Text('正确题数')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
        
        // 分隔线
        Line()
          .width(1)
          .height(40)
          .backgroundColor('#E5E5E5')
        
        // 正确率
        Column() {
          Text(`${this.totalQuestions > 0 ? Math.round((this.correctCount / this.totalQuestions) * 100) : 0}%`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF9800')
          
          Text('正确率')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .height(60)
    }
    .width('90%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 12, left: '5%', right: '5%' })
    .shadow({
      radius: 4,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  // 操作按钮卡片
  @Builder
  buildActionCard() {
    Column() {
      Text('🔧 查看内容')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ bottom: 16 })
      
      // 按钮组
      Column() {
        // 第一行按钮
        Row() {
          Button('📄 查看试卷')
            .width('48%')
            .height(44)
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor('#2196F3')
            .borderRadius(8)
            .onClick(() => this.previewExam())
          
          Button('📋 查看答案')
            .width('48%')
            .height(44)
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor('#4CAF50')
            .borderRadius(8)
            .onClick(() => this.previewAnswer())
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        
        // 第二行按钮
        if (this.recordData!.memberPath) {
          Button('🖼️ 查看答题卡')
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor('#FF9800')
            .borderRadius(8)
            .margin({ top: 12 })
            .onClick(() => this.viewAnswerSheet())
        }
      }
    }
    .width('90%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 12, left: '5%', right: '5%' })
    .shadow({
      radius: 4,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  // 题目详情卡片
  @Builder
  buildQuestionDetailCard() {
    Column() {
      Text('📝 题目详情')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ bottom: 16 })
      
      List() {
        ForEach(this.questionStats, (question: QuestionStatistic, index: number) => {
          ListItem() {
            this.buildQuestionItem(question, index)
          }
        })
      }
      .width('100%')

      .divider({
        strokeWidth: 1,
        color: '#F0F0F0',
        startMargin: 0,
        endMargin: 0
      })
    }
    .width('90%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 12, left: '5%', right: '5%' })
    .shadow({
      radius: 4,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  // 题目项组件
  @Builder
  buildQuestionItem(question: QuestionStatistic, index: number) {
    Column() {
      // 题目头部
      Row() {
        Text(`第${question.question_number}题`)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        
        Blank()
        
        Text(`${question.score}分`)
          .fontSize(12)
          .fontColor(question.score > 0 ? '#4CAF50' : '#F44336')
          .backgroundColor(question.score > 0 ? '#E8F5E8' : '#FFEBEE')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .borderRadius(10)
      }
      .width('100%')
      .margin({ bottom: 8 })
      
      // 答案对比
      Row() {
        Column() {
          Text('我的答案')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ bottom: 2 })
          
          Text(question.student_answer || '未作答')
            .fontSize(14)
            .fontColor('#333333')
            .backgroundColor('#F5F5F5')
            .padding(8)
            .borderRadius(4)
            .width('100%')
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        
        Column() {
          Text('标准答案')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ bottom: 2 })
          
          Text(question.standard_answer)
            .fontSize(14)
            .fontColor('#333333')
            .backgroundColor('#E8F5E8')
            .padding(8)
            .borderRadius(4)
            .width('100%')
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 8 })
      }
      .width('100%')
      
      // 评语
      if (question.remark) {
        Text(question.remark)
          .fontSize(12)
          .fontColor('#666666')
          .backgroundColor('#FFF3E0')
          .padding(8)
          .borderRadius(4)
          .width('100%')
          .margin({ top: 8 })
      }
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
  }

  // 评价建议卡片
  @Builder
  buildSuggestionCard() {
    Column() {
      Text('💡 学习建议')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ bottom: 16 })
      
      Text(this.recordData!.recordContent)
        .fontSize(14)
        .fontColor('#666666')
        .lineHeight(22)
        .width('100%')
        .backgroundColor('#F8F9FA')
        .padding(16)
        .borderRadius(8)
        .border({ width: 1, color: '#E5E7EB' })
    }
    .width('90%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 12, left: '5%', right: '5%' })
    .shadow({
      radius: 4,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
  }
} 