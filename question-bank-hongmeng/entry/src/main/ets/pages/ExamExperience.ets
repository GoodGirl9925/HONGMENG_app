// 考试记录界面
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { RequestAxios } from '../http/axios';

// 定义考试记录接口
interface ExamRecord {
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
  recordStatus: number; // 1: 未评分, 2: 已评分
}

// 定义分页数据接口
interface ExamRecordPageData {
  records: ExamRecord[];
  total: number;
  size: number;
  current: number;
  pages: number;
}

// 定义API响应接口
interface ExamRecordResponse {
  code: number;
  msg: string;
  data: ExamRecordPageData;
}

// 定义请求参数接口
interface ExamListParams {
  currentPage: number;
  pageSize: number;
}

// 定义请求体参数接口
interface ExamRecordSearchBody {
  recordId: number;
  examId: number;
  examName: string;
  subjectId: number;
  subjectName: string;
  answerTime: number;
  sumRecords: number;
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
  audioAttachmentPath: string;
  recordStatus: number;
}

@Entry
@Component
struct ExamRecordList {
  // 页面状态
  @State loading: boolean = false;
  @State refreshing: boolean = false;
  @State loadingMore: boolean = false;
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State total: number = 0;
  @State hasMore: boolean = true;
  
  // 考试记录列表
  @State examRecords: ExamRecord[] = [];

  aboutToAppear() {
    this.loadExamRecords(true);
  }

  // 加载考试记录
  async loadExamRecords(isRefresh: boolean = false) {
    if (this.loading || this.loadingMore) {
      return;
    }

    try {
      if (isRefresh) {
        this.refreshing = true;
        this.currentPage = 1;
      } else {
        this.loadingMore = true;
      }

      // 准备query参数
      const queryParams: ExamListParams = {
        currentPage: this.currentPage,
        pageSize: this.pageSize
      };

      // 准备请求体参数（使用默认值进行搜索）
      const requestBody: ExamRecordSearchBody = {
        recordId: 0,
        examId: 0,
        examName: "",
        subjectId: 0,
        subjectName: "",
        answerTime: 0,
        sumRecords: 0,
        year: "",
        region: "",
        ossUrl: "",
        answerOssPath: "",
        memberRecords: 0,
        memberTime: 0,
        recordType: 0,
        recordContent: "",
        recordStatics: "",
        memberPath: "",
        audioAttachmentPath: "",
        recordStatus: 0
      };

      // 构建完整的URL（包含query参数）
      const url = `/service/points/examList?currentPage=${queryParams.currentPage}&pageSize=${queryParams.pageSize}`;
      
      const result = await RequestAxios.post<ExamRecordResponse>(url, requestBody);

      if (result.code === 200) {
        if (isRefresh) {
          this.examRecords = result.data.records;
        } else {
          this.examRecords = [...this.examRecords, ...result.data.records];
        }
        
        this.total = result.data.total;
        this.hasMore = this.currentPage < result.data.pages;
        
        if (!isRefresh) {
          this.currentPage++;
        }
      } else {
        promptAction.showToast({
          message: result.msg || '获取考试记录失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('获取考试记录失败:', error);
      promptAction.showToast({
        message: '获取考试记录失败，请重试',
        duration: 2000
      });
    } finally {
      this.loading = false;
      this.refreshing = false;
      this.loadingMore = false;
    }
  }

  // 下拉刷新
  onRefresh() {
    this.loadExamRecords(true);
  }

  // 上拉加载更多
  onLoadMore() {
    if (this.hasMore && !this.loadingMore) {
      this.loadExamRecords(false);
    }
  }

  // 返回上一页
  goBack(): void {
    router.back();
  }

  // 格式化时间（秒转换为分钟）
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
        return '#FF9500'; // 橙色
      case 2:
        return '#4CAF50'; // 绿色
      default:
        return '#999999'; // 灰色
    }
  }

  // 点击记录项
  onRecordClick(record: ExamRecord) {
    // 跳转到考试记录详情页面
    router.pushUrl({
      url: 'pages/ExamRecordDetail',
      params: {
        recordId: record.recordId,
        examId: record.examId,
        examName: record.examName,
        subjectId: record.subjectId,
        subjectName: record.subjectName,
        answerTime: record.answerTime,
        sumRecords: record.sumRecords,
        memberId: record.memberId,
        year: record.year,
        region: record.region,
        ossUrl: record.ossUrl,
        answerOssPath: record.answerOssPath,
        memberRecords: record.memberRecords,
        memberTime: record.memberTime,
        recordType: record.recordType,
        recordContent: record.recordContent,
        recordStatics: record.recordStatics,
        memberPath: record.memberPath,
        audioAttachmentPath: record.audioAttachmentPath,
        recordStatus: record.recordStatus
      }
    }).catch((error: Error) => {
      console.error('跳转到考试记录详情失败:', error);
      promptAction.showToast({
        message: '跳转失败，请重试',
        duration: 2000
      });
    });
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 背景颜色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#F5F5F5')
        
      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(200)
        .objectFit(ImageFit.Cover)
        .position({ x: 0, y: 0 })
      
      // 主要内容区域
      Column() {
        // 顶部导航栏
        Row() {
          Image($rawfile('left_icon.png'))
            .width(14)
            .height(14)
            .fillColor('#FFFFFF')
            .onClick(() => this.goBack())
          
          Text('考试记录')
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
        
        // 统计信息卡片
        Column() {
          Text(`共有 ${this.total} 条考试记录`)
            .fontSize(16)
            .fontColor('#666666')
            .textAlign(TextAlign.Center)
        }
        .width('90%')
        .height(50)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)
        .margin({ top: 20, bottom: 16 })
        .justifyContent(FlexAlign.Center)
        
        // 考试记录列表
        if (this.loading && this.examRecords.length === 0) {
          // 初始加载状态
          Column() {
            LoadingProgress()
              .width(30)
              .height(30)
              .color('#2f77fb')
            Text('加载中...')
              .fontSize(14)
              .fontColor('#999999')
              .margin({ top: 8 })
          }
          .width('100%')
          .height(200)
          .justifyContent(FlexAlign.Center)
        } else if (this.examRecords.length === 0) {
          // 空状态
          Column() {
            Text('📝')
              .fontSize(48)
            Text('暂无考试记录')
              .fontSize(16)
              .fontColor('#999999')
              .margin({ top: 12 })
          }
          .width('100%')
          .height(200)
          .justifyContent(FlexAlign.Center)
        } else {
          // 记录列表
          Refresh({ refreshing: this.refreshing }) {
            List() {
              ForEach(this.examRecords, (record: ExamRecord, index: number) => {
                ListItem() {
                  this.buildRecordCard(record, index)
                }
                .onClick(() => this.onRecordClick(record))
              })
              
              // 加载更多指示器
              if (this.hasMore) {
                ListItem() {
                  Column() {
                    if (this.loadingMore) {
                      Row() {
                        LoadingProgress()
                          .width(20)
                          .height(20)
                          .color('#2f77fb')
                        Text('加载中...')
                          .fontSize(14)
                          .fontColor('#999999')
                          .margin({ left: 8 })
                      }
                    } else {
                      Text('上拉加载更多')
                        .fontSize(14)
                        .fontColor('#999999')
                    }
                  }
                  .width('100%')
                  .height(50)
                  .justifyContent(FlexAlign.Center)
                }
                .onClick(() => this.onLoadMore())
              } else if (this.examRecords.length > 0) {
                ListItem() {
                  Text('— 已显示全部记录 —')
                    .fontSize(12)
                    .fontColor('#CCCCCC')
                    .width('100%')
                    .textAlign(TextAlign.Center)
                    .height(40)
                    .margin({ top: 10, bottom: 20 })
                }
              }
            }
            .width('100%')
            .layoutWeight(1)
            .onReachEnd(() => {
              this.onLoadMore();
            })
          }
          .onRefreshing(() => {
            this.onRefresh();
          })
          .width('100%')
          .layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  // 构建记录卡片
  @Builder
  buildRecordCard(record: ExamRecord, index: number) {
    Column() {
      // 卡片头部 - 试卷名称和状态
      Row() {
        Text(record.examName)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        
        Text(this.getScoreStatusText(record.recordStatus))
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor(this.getScoreStatusColor(record.recordStatus))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(10)
          .margin({ left: 8 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)
      .margin({ bottom: 12 })
      
      // 基本信息行1 - 学科和年份地区
      Row() {
        Text(record.subjectName)
          .fontSize(12)
          .fontColor('#4080FF')
          .backgroundColor('#EDF2FF')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(4)
        
        Text(`${record.year.substring(0, 4)}年 · ${record.region}`)
          .fontSize(12)
          .fontColor('#666666')
          .margin({ left: 8 })
      }
      .width('100%')
      .margin({ bottom: 8 })
      
      // 基本信息行2 - 答题时长和总分
      Row() {
        Row() {
          Text('⏱️')
            .fontSize(12)
            .margin({ right: 4 })
          Text(`答题时长: ${this.formatTime(record.memberTime)}`)
            .fontSize(12)
            .fontColor('#666666')
        }
        
        Row() {
          Text('📊')
            .fontSize(12)
            .margin({ right: 4 })
          Text(`总分: ${record.memberRecords || 0}分`)
            .fontSize(12)
            .fontColor('#666666')
        }
        .margin({ left: 16 })
      }
      .width('100%')
      .margin({ bottom: 8 })
      
      // 记录详情（仅已评分记录显示）
      if (record.recordStatus === 2 && record.recordContent) {
        Text(record.recordContent)
          .fontSize(12)
          .fontColor('#999999')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: 8 })
          .padding({ top: 8 })
          .border({ width: { top: 1 }, color: '#F0F0F0' })
      }
    }
    .width('90%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 8, left: '5%', right: '5%' })
    .shadow({
      radius: 4,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
  }
}