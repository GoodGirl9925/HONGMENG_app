import {  SubjectService } from '../model/Subject';
import { ExamType, RegionRange, ExamTypeService } from '../model/ExamType';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import json from '@ohos.util.json';

/**
 * 定义按钮类型
 */
class DialogButton {
  text: string;
  color: string;
  
  constructor(text: string, color: string) {
    this.text = text;
    this.color = color;
  }
}

// 自定义弹窗状态
class DialogState {
  isRegionDialogOpen: boolean = false;
  isYearDialogOpen: boolean = false;
}

// 定义试卷查询参数接口
interface ExamPaperExams {
  examId: number;
  examName: string;
  subjectId: number;
  year: string;
  region: string;
  ossUrl: string;
  answerOssPath: string;
  audioAttachmentPath: string;
  answerTime: number;
  sumRecords: number;
}

// 注：currentPage和pageSize参数通过query方式传递，不再包含在请求体中

// 定义试卷信息接口
interface ExamPaper {
  examId: number;
  examName: string;
  subjectName: string;
  year: string;
  useRegion: string;
  ossUrl: string;
  answerOssPath: string;
  audioAttachmentPath: string | null;
}

// 定义分页数据接口
interface PageData<T> {
  records: T[];
  total: number;
  size: number;
  current: number;
  pages: number;
}

// 定义接口响应接口
interface ExamListResponse {
  code: number;
  msg: string;
  data: PageData<ExamPaper>;
}

// 定义科目信息接口
interface Subject {
  subjectId: number;
  subjectName: string;
  subjectStatus: string;
  createBy: string;
  createTime: string;
  updateBy: string | null;
  updateTime: string | null;
  remark: string | null;
}

// 定义科目列表响应接口
interface SubjectListResponse {
  code: number;
  msg: string;
  data: Subject[];
}

@Entry
@Component
struct ExamSimulation {
  @State searchText: string = '';
  @State selectedSubject: string = '语文';
  @State selectedRegion: string = '全部';
  @State selectedYear: string = '全部';
  
  @State selectedRegionIndex: number = 0;
  @State selectedYearIndex: number = 0;
  
  // 下拉选项数据源
  private regionRangeLabels: string[] = ExamTypeService.getRegionRanges().map(item => item.name);
  private yearLabels: string[] = ['全部'];
  
  // 科目列表
  @State subjects: Subject[] = [];
  @State subjectNames: string[] = [];
  
  private regionRanges: RegionRange[] = ExamTypeService.getRegionRanges();
  
  // 试卷列表数据
  @State examList: ExamPaper[] = [];
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State total: number = 0;
  @State loading: boolean = false;
  
  // 添加弹窗控制状态
  @State dialogState: DialogState = new DialogState();

  aboutToAppear() {
    // 初始化年份列表
    this.initYearLabels();
    
    // 设置默认地区和年份为"全部"
    this.selectedRegion = '全部';
    this.selectedRegionIndex = 0;
    
    console.info(`初始化 - 默认地区: ${this.selectedRegion}, 默认年份: ${this.selectedYear}`);
    
    // 先获取科目列表，再获取试卷列表
    this.fetchSubjectList().then(() => {
      // 清空试卷列表
      this.examList = [];
      // 加载试卷列表
      this.fetchExamList();
    });
    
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
        console.error('设置状态栏失败: ' );
      });
    } catch (error) {
      console.error('设置状态栏失败: ' + error);
    }
  }
  // 返回上一页
  goBack(): void {
    // 使用路由返回上一页
    router.back();
  }

  // 获取试卷列表
  async fetchExamList(isLoadMore: boolean = false) {
    try {
      this.loading = true;
      
      // 获取选中科目的ID
      const selectedSubjectObj = this.subjects.find(item => item.subjectName === this.selectedSubject);
      // 如果找不到选中的科目，则使用第一个科目的ID
      const subjectId = selectedSubjectObj ? selectedSubjectObj.subjectId : 
                        (this.subjects.length > 0 ? this.subjects[0].subjectId : 0);
      
      // 输出日志，便于调试
      console.info(`获取试卷列表 - 选中科目: ${this.selectedSubject}, 科目ID: ${subjectId}, 是否加载更多: ${isLoadMore}`);
      
      // 获取选中的地区值，全部时传空字符串，否则传递简称
      const useRegion = this.selectedRegion === '全部' ? '' : this.getRegionShortName(this.selectedRegion);
      
      // 获取选中的年份，全部时传空字符串
      const year = this.selectedYear === '全部' ? '' : this.selectedYear;
      console.info(`选中的年份: ${year || '全部'}, 地区: ${useRegion || '全部'}`);
      
      // 创建查询参数
      const examParams: ExamPaperExams = {
        examId: 0,
        examName: this.searchText, // 使用搜索框内容作为试卷名称搜索条件
        subjectId: subjectId,
        year: year, // 使用选中的具体年份
        region: useRegion, // 使用useRegion字段
        ossUrl: "",
        answerOssPath: "",
        audioAttachmentPath: "",
        answerTime: 0,
        sumRecords: 0
      };
      
      // 构建URL查询参数，将currentPage和pageSize作为query参数
      const queryString = `?currentPage=${this.currentPage}&pageSize=${this.pageSize}`;
      console.log('examParams===',JSON.stringify(examParams))
      // 发送请求，currentPage和pageSize作为query参数，examParams作为body参数
      const result = await RequestAxios.post<ExamListResponse>(`/service/exams/list${queryString}`, examParams);
      console.log('result===',JSON.stringify(result))
      if (result.code === 200) {
        if (isLoadMore) {
          // 加载更多时，追加数据
          this.examList = [...this.examList, ...result.data.records];
        } else {
          // 首次加载时，替换数据
          this.examList = result.data.records;
        }
        this.total = result.data.total;
      } else {
        promptAction.showToast({
          message: result.msg || '获取试卷列表失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('获取试卷列表失败:', error);
      promptAction.showToast({
        message: '获取试卷列表失败，请重试',
        duration: 2000
      });
    } finally {
      this.loading = false;
    }
  }

  // 加载更多
  async loadMore() {
    if (this.loading || this.examList.length >= this.total) {
      return;
    }
    this.currentPage++;
    await this.fetchExamList(true);
  }

  // 获取科目列表
  async fetchSubjectList(): Promise<void> {
    try {
      const result = await RequestAxios.get<SubjectListResponse>('/subject/list');
      
      if (result.code === 200) {
        this.subjects = result.data;
        this.subjectNames = result.data.map(item => item.subjectName);
        
        // 如果有科目数据，默认选中第一个
        if (this.subjectNames.length > 0) {
          // 更新选中的科目
          this.selectedSubject = this.subjectNames[0];
          console.info(`初始化选中科目: ${this.selectedSubject}, ID: ${this.subjects[0]?.subjectId || 0}`);
        }
      } else {
        promptAction.showToast({
          message: result.msg || '获取科目列表失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('获取科目列表失败:', error);
      promptAction.showToast({
        message: '获取科目列表失败，请重试',
        duration: 2000
      });
    }
  }

  // 处理科目切换
  handleSubjectChange(subject: string) {
    // 设置选中的科目
    this.selectedSubject = subject;
    
    // 重置分页参数
    this.currentPage = 1;
    
    // 先清空试卷列表，避免显示之前的数据
    this.examList = [];
    
    // 重新加载试卷列表
    this.fetchExamList();
  }

  // 获取地区简称
  getRegionShortName(fullName: string): string {
    // 如果是"全部"，直接返回
    if (fullName === '全部') {
      return fullName;
    }
    
    // 地区简称映射
    const regionMap: Record<string, string> = {
      '北京市': '北京',
      '天津市': '天津',
      '河北省': '河北',
      '山西省': '山西',
      '内蒙古自治区': '内蒙古',
      '辽宁省': '辽宁',
      '吉林省': '吉林',
      '黑龙江省': '黑龙江',
      '上海市': '上海',
      '江苏省': '江苏',
      '浙江省': '浙江',
      '安徽省': '安徽',
      '福建省': '福建',
      '江西省': '江西',
      '山东省': '山东',
      '河南省': '河南',
      '湖北省': '湖北',
      '湖南省': '湖南',
      '广东省': '广东',
      '广西壮族自治区': '广西',
      '海南省': '海南',
      '重庆市': '重庆',
      '四川省': '四川',
      '贵州省': '贵州',
      '云南省': '云南',
      '西藏自治区': '西藏',
      '陕西省': '陕西',
      '甘肃省': '甘肃',
      '青海省': '青海',
      '宁夏回族自治区': '宁夏',
      '新疆维吾尔自治区': '新疆',
      '香港特别行政区': '香港',
      '澳门特别行政区': '澳门',
      '台湾省': '台湾'
    };
    
    // 返回简称，如果没有映射则返回原名称
    return regionMap[fullName] || fullName;
  }

  // 初始化年份列表
  initYearLabels() {
    const currentYear = new Date().getFullYear();
    const startYear = 2008;
    
    // 先添加"全部"选项
    this.yearLabels = ['全部'];
    
    // 从当前年份倒序添加到2008年
    for (let year = currentYear; year >= startYear; year--) {
      this.yearLabels.push(year.toString());
    }
    
    // 默认选择"全部"
    this.selectedYear = '全部';
    this.selectedYearIndex = 0;
    
    console.info(`初始化年份列表: ${this.yearLabels.join(', ')}, 默认选择: ${this.selectedYear}`);
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#f5f5f5')

      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(600) // 只在顶部显示一部分
        .position({ x: 0, y: 0 })

      Column() {
        // 顶部导航栏（透明背景以显示背景图）
        Row() {
          // 返回按钮
          Image($rawfile('left_icon.png'))
            .width(14)
            .height(14)
            .fillColor('#FFFFFF') // 白色图标
            .onClick(() => this.goBack())

          // 标题
          Text('考试模拟')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF') // 白色标题

          // 右侧空白占位，保持导航栏布局平衡
          Blank()
            .width(13)
            .height(13)
        }
        .width('90%')
        .height(50)
        .backgroundColor('transparent') // 透明背景显示背景图
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

        // 搜索框
        Row() {
          Search({ value: this.searchText, placeholder: '搜索试卷名称' })
            .searchButton('搜索')
            .backgroundColor('#FFFFFF')
            .placeholderColor('#999999')
            .textFont({ size: 16 })
            .borderRadius(20)
            .border({ width: 1, color: '#E5EFFF' })
            .onChange((value: string) => {
              this.searchText = value;
            })
            .onSubmit(() => {
              // 重置分页并重新获取数据
              this.currentPage = 1;
              // 先清空试卷列表，避免显示之前的数据
              this.examList = [];
              this.fetchExamList();
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })

        // 学科选择栏
        Row() {
          List() {
            ForEach(this.subjectNames, (subject: string) => {
              ListItem() {
                Column() {
                  Text(subject)
                    .fontSize(this.selectedSubject === subject ? 20 : 16)
                    .fontColor(this.selectedSubject === subject ? '#FFFFFF' : '#FFFFFFBF')
                    .height(32)
                    .padding({ left: 6, right: 6 })
                  
                  // 选中指示器（点和短横线）
                  if (this.selectedSubject === subject) {
                    Row() {
                      Circle({ width: 6, height: 6 })
                        .fill('#2f77fb')
                        .margin({ left: -5 })
                      Divider()
                        .vertical(false)
                        .strokeWidth(5)
                        .borderRadius(2)
                        .color('#2f77fb')
                        .width(24)
                        .margin({ left: 2 })
                    }
                    .width(20)
                    .justifyContent(FlexAlign.Center)
                  }
                }
                .alignItems(HorizontalAlign.Center)
                .onClick(() => {
                  this.handleSubjectChange(subject);
                })
              }
              .margin({ right: 8 })
            })
          }
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(42)
          .padding({ left: 16, right: 16 })
        }
        .width('100%')

        // 筛选条件栏 - 美化样式
        Column() {
          Row() {
            // 地区选择
            Row() {
              Text('地区')
                .fontSize(14)
                .fontColor('#4080FF')
                .margin({ right: 8 })
              
              Text(this.getRegionShortName(this.selectedRegion))
                .fontSize(14)
                .fontColor('#333333')
                .layoutWeight(1)
              
              Image($r('app.media.ic_dropdown'))
                .width(16)
                .height(16)
                .fillColor('#4080FF')
            }
            .width('48%')
            .height(40)
            .backgroundColor('#FFFFFF')
            .padding({ left: 12, right: 12 })
            .borderRadius(20)
            .border({ width: 1, color: '#E5EFFF' })
            .onClick(() => {
              this.showRegionMenu();
            })
            
            // 年份选择
            Row() {
              Text('年份')
                .fontSize(14)
                .fontColor('#4080FF')
                .margin({ right: 8 })
              
              Text(this.selectedYear)
                .fontSize(14)
                .fontColor('#333333')
                .layoutWeight(1)
              
              Image($r('app.media.ic_dropdown'))
                .width(16)
                .height(16)
                .fillColor('#4080FF')
            }
            .width('48%')
            .height(40)
            .backgroundColor('#FFFFFF')
            .padding({ left: 12, right: 12 })
            .borderRadius(20)
            .border({ width: 1, color: '#E5EFFF' })
            .onClick(() => {
              this.showYearMenu();
            })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10 })
        
        // 试卷列表
        if (this.examList.length === 0 && !this.loading) {
          // 空状态显示
          Column() {
            Image($rawfile('study_books.png'))
              .width(120)
              .height(120)
              .margin({ bottom: 16 })
            
            Text('暂无试卷')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#666666')
              .margin({ bottom: 8 })
            
            Text('请尝试调整筛选条件')
              .fontSize(14)
              .fontColor('#999999')
          }
          .width('100%')
          .height(300)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else if (this.examList.length === 0 && this.loading) {
          // 首次加载状态
          Column() {
            LoadingProgress()
              .width(50)
              .height(50)
              .margin({ bottom: 16 })
            
            Text('正在加载试卷列表...')
              .fontSize(16)
              .fontColor('#999999')
          }
          .width('100%')
          .height(300)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          List() {
            ForEach(this.examList, (item: ExamPaper) => {
              ListItem() {
                Column() {
                  // 试卷卡片内容
                  Column() {
                    // 试卷名称
                    Row() {
                      Image($rawfile('Frame.png'))
                        .width(24)
                        .height(24)
                        .margin({ right: 12 })
                      
                      Text(item.examName)
                        .fontSize(16)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                        .maxLines(2) // 限制最多两行
                        .textOverflow({ overflow: TextOverflow.Ellipsis }) // 超出显示省略号
                        .layoutWeight(1)
                        .lineHeight(22)
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Top)
                    .margin({ bottom: 16 })
                    
                    // 科目和年份信息行
                    Row() {
                      // 科目标签
                      Row() {
                        Text(item.subjectName)
                          .fontSize(12)
                          .fontColor('#4080FF')
                          .fontWeight(FontWeight.Medium)
                      }
                      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                      .backgroundColor('#EDF2FF')
                      .borderRadius(12)
                      
                      // 年份标签
                      Row() {
                        Text(item.year)
                          .fontSize(12)
                          .fontColor('#FF8A50')
                          .fontWeight(FontWeight.Medium)
                      }
                      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                      .backgroundColor('#FFF2E8')
                      .borderRadius(12)
                      .margin({ left: 8 })
                      
                      Blank()
                      
                      // 箭头图标
                      Image($rawfile('right_arrows.png'))
                        .width(16)
                        .height(16)
                        .fillColor('#CCCCCC')
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)
                    .margin({ bottom: 12 })
                    
                    // 地区信息单独一行
                    Row() {
                      Text('地区：')
                        .fontSize(12)
                        .fontColor('#666666')
                      
                      Text(item.useRegion)
                        .fontSize(12)
                        .fontColor('#50C878')
                        .fontWeight(FontWeight.Medium)
                        .layoutWeight(1)
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)
                  }
                  .width('100%')
                  .padding({ left: 16, right: 16, top: 20, bottom: 20 }) // 增加上下padding，让卡片更高
                }
                .width('100%')
                .backgroundColor('#FFFFFF')
                .borderRadius(16)
                .linearGradient({
                  angle: 180,
                  colors: [
                    ['#cce5ff', 0.0],
                    ['#ffffff', 0.2],
                    ['#ffffff', 1.0]
                  ]
                })
                .shadow({
                  radius: 8,
                  color: 'rgba(0, 0, 0, 0.1)',
                  offsetX: 0,
                  offsetY: 2
                })
                .margin({ bottom: 12 })
                .onClick(() => {
                  // 跳转到考试详情页
                  router.pushUrl({
                    url: 'pages/ExamDetail',
                    params: {
                      examId: item.examId
                    }
                  });
                })
              }
            })
            
            // 加载更多提示
            if (this.examList.length > 0 && this.examList.length < this.total) {
              ListItem() {
                Column() {
                  if (this.loading) {
                    Row() {
                      LoadingProgress()
                        .width(20)
                        .height(20)
                        .margin({ right: 8 })
                      
                      Text('正在加载更多...')
                        .fontSize(14)
                        .fontColor('#4080FF')
                    }
                  } else {
                    Text('上拉加载更多')
                      .fontSize(14)
                      .fontColor('#999999')
                  }
                }
                .width('100%')
                .height(50)
                .backgroundColor('#F8F9FA')
                .borderRadius(12)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .margin({ bottom: 16 })
              }
            } else if (this.examList.length > 0 && this.examList.length >= this.total) {
              ListItem() {
                Row() {
                  Text('✓')
                    .fontSize(16)
                    .fontColor('#50C878')
                    .margin({ right: 6 })
                  
                  Text('已加载全部试卷')
                    .fontSize(14)
                    .fontColor('#50C878')
                }
                .width('100%')
                .height(40)
                .backgroundColor('#F0F8F0')
                .borderRadius(12)
                .justifyContent(FlexAlign.Center)
                .alignItems(VerticalAlign.Center)
                .margin({ bottom: 16 })
              }
            }
          }
          .width('100%')
          .onReachEnd(() => this.loadMore())
          .listDirection(Axis.Vertical)
          .scrollBar(BarState.Off)
          .padding({ left: 16, right: 16, top: 16 })
        }
      }
      .width('100%')
      .height('100%')
      
      // 地区选择弹窗
      if (this.dialogState.isRegionDialogOpen) {
        this.regionSelectDialog()
      }
      
      // 年份选择弹窗
      if (this.dialogState.isYearDialogOpen) {
        this.yearSelectDialog()
      }
    }
    .width('100%')
    .height('100%')
  }

  // 地区选择弹窗组件
  @Builder
  regionSelectDialog() {
    // 半透明背景遮罩
    Column() {
      // 弹窗内容
      Column() {
        // 弹窗标题
        Row() {
          Text('选择地区')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
          
          // 关闭按钮
          Row() {
            Text('✕')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#666666')
          }
          .width(32)
          .height(32)
          .borderRadius(16)
          .backgroundColor('#F5F5F5')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.dialogState.isRegionDialogOpen = false;
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ top: 20, bottom: 16, left: 20, right: 20 })
        
        // 分割线
        Divider()
          .width('90%')
          .height(1)
          .color('#E5EFFF')
          .margin({ bottom: 8 })
        
        // 选项列表 - 可滚动
        List() {
          ForEach(this.regionRangeLabels, (region: string, index: number) => {
            ListItem() {
              Row() {
                Text(this.getRegionShortName(region))
                  .fontSize(16)
                  .fontColor(this.selectedRegionIndex === index ? '#4080FF' : '#333333')
                  .fontWeight(this.selectedRegionIndex === index ? FontWeight.Medium : FontWeight.Normal)
                
                if (this.selectedRegionIndex === index) {
                  Row() {
                    Text('✓')
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#FFFFFF')
                  }
                  .width(20)
                  .height(20)
                  .borderRadius(10)
                  .backgroundColor('#4080FF')
                  .justifyContent(FlexAlign.Center)
                }
              }
              .width('100%')
              .height(44)
              .backgroundColor(this.selectedRegionIndex === index ? '#EDF2FF' : '#FFFFFF')
              .borderRadius(8)
              .justifyContent(FlexAlign.SpaceBetween)
              .padding({ left: 16, right: 16 })
              .margin({ bottom: 4 })
              .onClick(() => {
                this.selectedRegion = this.regionRangeLabels[index];
                this.selectedRegionIndex = index;
                
                console.info(`选择了地区: ${this.selectedRegion}`);
                
                // 重置分页并重新加载试卷列表
                this.currentPage = 1;
                
                // 先清空试卷列表，避免显示之前的数据
                this.examList = [];
                
                // 关闭弹窗
                this.dialogState.isRegionDialogOpen = false;
                
                // 获取试卷列表
                this.fetchExamList();
              })
            }
          })
        }
        .width('100%')
        .height(this.regionRangeLabels.length > 8 ? 320 : null) // 根据数量决定高度
        .padding({ left: 16, right: 16, bottom: 16 })
        .scrollBar(BarState.Auto) // 显示滚动条
      }
      .width('90%')
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({
        radius: 12,
        color: 'rgba(0, 0, 0, 0.15)',
        offsetX: 0,
        offsetY: 4
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0, 0, 0, 0.5)')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.dialogState.isRegionDialogOpen = false;
    })
  }
  
  // 年份选择弹窗组件
  @Builder
  yearSelectDialog() {
    // 半透明背景遮罩
    Column() {
      // 弹窗内容
      Column() {
        // 弹窗标题
        Row() {
          Text('选择年份')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
          
          // 关闭按钮
          Row() {
            Text('✕')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#666666')
          }
          .width(32)
          .height(32)
          .borderRadius(16)
          .backgroundColor('#F5F5F5')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.dialogState.isYearDialogOpen = false;
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ top: 20, bottom: 16, left: 20, right: 20 })
        
        // 分割线
        Divider()
          .width('90%')
          .height(1)
          .color('#E5EFFF')
          .margin({ bottom: 8 })
        
        // 选项列表 - 可滚动
        List() {
          ForEach(this.yearLabels, (year: string, index: number) => {
            ListItem() {
              Row() {
                Text(year)
                  .fontSize(16)
                  .fontColor(this.selectedYearIndex === index ? '#4080FF' : '#333333')
                  .fontWeight(this.selectedYearIndex === index ? FontWeight.Medium : FontWeight.Normal)
                
                if (this.selectedYearIndex === index) {
                  Row() {
                    Text('✓')
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#FFFFFF')
                  }
                  .width(20)
                  .height(20)
                  .borderRadius(10)
                  .backgroundColor('#4080FF')
                  .justifyContent(FlexAlign.Center)
                }
              }
              .width('100%')
              .height(44)
              .backgroundColor(this.selectedYearIndex === index ? '#EDF2FF' : '#FFFFFF')
              .borderRadius(8)
              .justifyContent(FlexAlign.SpaceBetween)
              .padding({ left: 16, right: 16 })
              .margin({ bottom: 4 })
              .onClick(() => {
                this.selectedYear = this.yearLabels[index];
                this.selectedYearIndex = index;
                
                console.info(`选择了年份: ${this.selectedYear}`);
                
                // 重置分页并重新加载试卷列表
                this.currentPage = 1;
                
                // 先清空试卷列表，避免显示之前的数据
                this.examList = [];
                
                // 关闭弹窗
                this.dialogState.isYearDialogOpen = false;
                
                // 获取试卷列表
                this.fetchExamList();
              })
            }
          })
        }
        .width('100%')
        .height(this.yearLabels.length > 8 ? 320 : null) // 根据数量决定高度
        .padding({ left: 16, right: 16, bottom: 16 })
        .scrollBar(BarState.Auto) // 显示滚动条
      }
      .width('90%')
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({
        radius: 12,
        color: 'rgba(0, 0, 0, 0.15)',
        offsetX: 0,
        offsetY: 4
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0, 0, 0, 0.5)')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.dialogState.isYearDialogOpen = false;
    })
  }

  // 显示区域选择菜单
  showRegionMenu() {
    // 打开自定义地区选择弹窗
    this.dialogState.isRegionDialogOpen = true;
  }
  
  // 显示年份选择菜单
  showYearMenu() {
    // 打开自定义年份选择弹窗
    this.dialogState.isYearDialogOpen = true;
  }
}