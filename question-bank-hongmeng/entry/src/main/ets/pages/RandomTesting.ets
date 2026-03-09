import router from '@ohos.router';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import { RequestAxios } from '../http/axios';

// 随机测试界面
import { QuestionData, QuestionOption } from '../common/QuestionInterfaces';

// 定义用户学习记录数据接口
interface StudyRecordData {
  memberId: number;
  quesitonNum: number; // 注意：这里保持原始拼写错误
  wrongNum: number;
  favNum: number;
  noteNum: number;
}

// 定义用户学习记录响应接口
interface StudyRecordResponse {
  code: number;
  msg: string;
  data: StudyRecordData;
}

// 定义科目接口返回数据结构
interface SubjectResponse {
  code: number;
  msg: string;
  data: Array<SubjectItem>;
}

// 定义章节列表请求参数
class TopicRequestParams {
  subjectId: number = 0;

  constructor(subjectId: number) {
    this.subjectId = subjectId;
  }
}

// 定义章节接口返回数据结构
interface TopicResponse {
  code: number;
  msg: string;
  data: Array<TopicItem>;
}

// 定义题型接口返回数据结构
interface QuestionTypeResponse {
  code: number;
  msg: string;
  data: Array<QuestionTypeItem>;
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

// 定义章节数据类
class TopicItem {
  topicId: number = 0;
  subject: string = '';
  topicName: string = '';
  sortOrder: number = 0;
  coverImg: string | null = null;
  createdAt: string = '';
  updatedAt: string = '';
  selected: boolean = false;

  constructor(
    topicId: number = 0,
    subject: string = '',
    topicName: string = '',
    sortOrder: number = 0,
    coverImg: string | null = null,
    createdAt: string = '',
    updatedAt: string = '',
    selected: boolean = false
  ) {
    this.topicId = topicId;
    this.subject = subject;
    this.topicName = topicName;
    this.sortOrder = sortOrder;
    this.coverImg = coverImg;
    this.createdAt = createdAt;
    this.updatedAt = updatedAt;
    this.selected = selected;
  }
}

// 定义题型数据类
class QuestionTypeItem {
  id: number = 0;
  title: string = '';
  selected: boolean = false;

  constructor(
    id: number = 0,
    title: string = '',
    selected: boolean = false
  ) {
    this.id = id;
    this.title = title;
    this.selected = selected;
  }
}

// 定义练习参数类
class PracticeParams {
  subjectId: number = 0;
  topicId: number = 0;
  questionType: number = 0;
  questionNum: number = 0;
  questionMethod: number = 1; // 固定为1

  constructor(
    subjectId: number = 0,
    topicId: number = 0,
    questionType: number = 0,
    questionNum: number = 0,
    questionMethod: number = 1
  ) {
    this.subjectId = subjectId;
    this.topicId = topicId;
    this.questionType = questionType;
    this.questionNum = questionNum;
    this.questionMethod = questionMethod;
  }
}

@Entry
@Component
struct RandomTest {
  // 用户学习记录数据
  @State totalQuestions: number = 0; // quesitonNum：题目总数
  @State completedQuestions: number = 0; // 这个字段在接口中没有，保留原逻辑
  @State errorQuestions: number = 0; // wrongNum：错误题目数
  @State collectedQuestions: number = 0; // favNum：收藏题目数
  @State notes: number = 0; // noteNum：笔记数
  @State studyTime: number = 20; // 学习时间（分钟），接口中没有此字段，保留原逻辑
  @State studyRecordLoading: boolean = false; // 学习记录加载状态

  // 科目列表
  @State subjects: SubjectItem[] = [];
  // 当前选中的科目索引
  @State currentSubjectIndex: number = 0;

  // 章节列表
  @State topics: TopicItem[] = [];
  // 当前选中的章节索引
  @State currentTopicIndex: number = 0;

  // 题型列表
  @State questionTypes: QuestionTypeItem[] = [];
  // 当前选中的题型索引
  @State currentQuestionTypeIndex: number = 0;

  // 题目数量
  @State questionCount: number = 20;
  @State maxQuestionCount: number = 20;

  aboutToAppear() {
    // 页面加载时获取用户学习记录、科目列表和题型列表
    Promise.all([
      this.getMemberStudyRecord(), // 获取用户学习记录
      this.getSubjects().then(() => {
        // 如果有科目数据，获取第一个科目的章节列表
        if (this.subjects.length > 0) {
          this.getTopics(this.subjects[0].subjectId);
        }
      }),
      this.getQuestionTypes()
    ])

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
    // 使用路由返回上一页
    router.back();
  }

  // 开始练习
  startPractice() {
    // 获取当前选中的科目
    const selectedSubject = this.subjects.find(item => item.selected);
    // 获取当前选中的章节
    const selectedTopic = this.topics.find(item => item.selected);
    // 获取当前选中的题型
    const selectedQuestionType = this.questionTypes.find(item => item.selected);


    const value = new PracticeParams(
      selectedSubject ? selectedSubject.subjectId : 0,
      selectedTopic ? selectedTopic.topicId : 0,
      selectedQuestionType ? selectedQuestionType.id : 0,
      this.questionCount,
      3  // questionMethod 固定为1
    );
    /*
    const value = new PracticeParams(
      selectedSubject ? 2 : 0,
      selectedTopic ? 154 : 0,
      selectedQuestionType ? 3 : 0,
      this.questionCount,
      2  // questionMethod 固定为1
    );
    * */
    console.info('开始练习，选择的内容：', JSON.stringify(value));

    // 根据题目类型跳转到不同的答题页面
    let targetUrl = '';
    if (selectedQuestionType) {
      // 选择题(1)和判断题(3)跳转到RandomTestingQuestion
      if (selectedQuestionType.id === 1 || selectedQuestionType.id === 3) {
        targetUrl = 'pages/RandomTestingQuestion';
      }
      // 填空题(4)和简答题(5)跳转到RandomTestingQuestionFill
      else if (selectedQuestionType.id === 4 || selectedQuestionType.id === 5) {
        targetUrl = 'pages/RandomTestingQuestionFill';
      }
      // 其他题型默认跳转到RandomTestingQuestion
      else {
        targetUrl = 'pages/RandomTestingQuestion';
      }
    } else {
      // 没有选择题型时默认跳转到RandomTestingQuestion
      targetUrl = 'pages/RandomTestingQuestion';
    }

    // 跳转到对应的答题页面
    router.pushUrl({
      url: targetUrl,
      params: {
        subjectId: value.subjectId,
        topicId: value.topicId,
        questionType: value.questionType,
        questionNum: value.questionNum,
        questionMethod: value.questionMethod,
        // 额外传递一些显示信息
        subjectName: selectedSubject ? selectedSubject.subjectName : '',
        topicName: selectedTopic ? selectedTopic.topicName : '',
        questionTypeName: selectedQuestionType ? selectedQuestionType.title : ''
      }
    })
  }

  // 获取用户学习记录
  async getMemberStudyRecord(): Promise<void> {
    try {
      this.studyRecordLoading = true;
      const result = await RequestAxios.get<StudyRecordResponse>('/service/record/getMemberStudyNum');

      if (result.code === 200) {
        // 更新学习记录数据
        this.totalQuestions = result.data.quesitonNum || 0;
        this.errorQuestions = result.data.wrongNum || 0;
        this.collectedQuestions = result.data.favNum || 0;
        this.notes = result.data.noteNum || 0;

        console.log('用户学习记录获取成功:', JSON.stringify(result.data));
      } else {
        console.error('获取用户学习记录失败:', result.msg);
        // 接口失败时保持默认值0
      }
    } catch (error) {
      console.error('获取用户学习记录异常:', error);
      // 异常时保持默认值0
    } finally {
      this.studyRecordLoading = false;
    }
  }

  // 获取科目列表
  async getSubjects() {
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

  // 获取题型列表
  async getQuestionTypes() {
    try {
      const response = await RequestAxios.get<QuestionTypeResponse>('/service/question/questionTypList');
      if (response.data) {
        // 为每个题型添加selected属性，默认第一个选中
        this.questionTypes = response.data.map((item, index) => {
          return new QuestionTypeItem(
            item.id,
            item.title,
            index === this.currentQuestionTypeIndex
          );
        });
      }
    } catch (error) {
      console.error('获取题型列表失败:', error);
    }
  }

  // 获取章节列表
  async getTopics(subjectId: number) {
    try {
      const params = new TopicRequestParams(subjectId);
      const response = await RequestAxios.get<TopicResponse>('/service/question/specialList', params);
      if (response.data) {
        // 为每个章节添加selected属性，默认第一个选中
        this.topics = response.data.map((item, index) => {
          return new TopicItem(
            item.topicId,
            item.subject,
            item.topicName,
            item.sortOrder,
            item.coverImg,
            item.createdAt,
            item.updatedAt,
            index === this.currentTopicIndex
          );
        });
      }
    } catch (error) {
      console.error('获取章节列表失败:', error);
    }
  }

  // 选择科目
  selectSubject(index: number) {
    // 更新选中的索引
    this.currentSubjectIndex = index;
    // 创建新的数组以触发UI更新
    let newSubjects = this.subjects.map((item, i) => {
      return new SubjectItem(
        item.createBy,
        item.createTime,
        item.updateBy,
        item.updateTime,
        item.remark,
        item.subjectId,
        item.subjectName,
        item.subjectStatus,
        i === index
      );
    });
    this.subjects = newSubjects;

    // 打印选中科目的信息
    console.info(`选中科目: ID=${this.subjects[index].subjectId}, 名称=${this.subjects[index].subjectName}`);

    // 获取选中科目的章节列表
    this.getTopics(this.subjects[index].subjectId);
  }

  // 选择章节
  selectTopic(index: number) {
    this.currentTopicIndex = index;
    let newTopics = this.topics.map((item, i) => {
      return new TopicItem(
        item.topicId,
        item.subject,
        item.topicName,
        item.sortOrder,
        item.coverImg,
        item.createdAt,
        item.updatedAt,
        i === index
      );
    });
    this.topics = newTopics;

    // 打印选中章节的信息
    console.info(`选中章节: ID=${this.topics[index].topicId}, 名称=${this.topics[index].topicName}`);
  }

  // 选择题型
  selectQuestionType(index: number) {
    this.currentQuestionTypeIndex = index;
    let newQuestionTypes = this.questionTypes.map((item, i) => {
      return new QuestionTypeItem(
        item.id,
        item.title,
        i === index
      );
    });
    this.questionTypes = newQuestionTypes;

    // 打印选中题型的信息
    console.info(`选中题型: ID=${this.questionTypes[index].id}, 名称=${this.questionTypes[index].title}`);
  }

  build() {
    Column() {
      // 背景和顶部栏部分
      Stack() {
        // 背景图（整页覆盖包括状态栏）
        Image($rawfile('community_top_bg.png'))
          .width('100%')
          .height('100%')  // 覆盖整个页面
          .objectFit(ImageFit.Cover)

        // 内容区域使用滚动视图包裹
        Scroll() {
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
              Text('随机测试')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#FFFFFF')
                .alignSelf(ItemAlign.Center) // 白色标题

              // 右侧空白占位，保持导航栏布局平衡
              Blank()
                .width(13)
                .height(13)

            }
            .width('90%')
            .height(50)
            .justifyContent(FlexAlign.SpaceBetween)

            // 学习记录卡片
            Stack() {
              // 背景图片，完整显示
              Image($r('app.media.learn_cord'))
                .width('100%')
                .height(160) // 可根据实际需求调整高度
                .objectFit(ImageFit.Cover)
                .zIndex(0)
                .padding({ top: '0.00vp', right: '0.00px', bottom: '0.00vp', left: '0' })

              // 内容层
              if (this.studyRecordLoading) {
                // 学习记录加载状态
                Column() {
                  LoadingProgress()
                    .width(30)
                    .height(30)
                    .margin({ bottom: 8 })

                  Text('加载学习记录中...')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                .width('100%')
                .height('100%')
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .zIndex(1)
              } else {
                // 正常显示学习记录内容
                Column() {
                  Row(){
                    // 标题
                    Text('学习记录')
                      .fontSize(18)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')
                      .margin({ top: '0', right: '0.00vp', bottom: '0.00vp', left: '16.00vp' })
                      .visibility(Visibility.Visible)
                      .alignSelf(ItemAlign.Center)

                    // Image($r('app.media.right_arrows'))
                    //   .width(18)
                    //   .height(18)
                    //   .margin({ top: '0.00vp', right: '0.00vp', bottom: '0.00vp', left: '8' }) // 可根据实际需求调整高度
                  }
                  .margin({ top: '0', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
                  .alignSelf(ItemAlign.Start)
                  .height('40.00vp')

                  // 学习进度
                  Row() {
                    Text(`已学 ${this.completedQuestions} 题/${this.totalQuestions} 题`)
                      .fontSize(14)
                      .fontColor('#666666')
                      .margin({ right: 8 })
                      .padding({ top: '0.00vp', right: '0.00vp', bottom: '0.00vp', left: '0' })

                    /*
                     Row(){  Image($r('app.media.ic_time'))
                        .width(14)
                        .height(14)
                        .margin({ top: '0.00vp', right: '4.00vp', bottom: '0.00vp', left: '0' }) // 可根据实际需求调整高度

                        Text(`已学${this.studyTime}分钟`)
                          .fontSize(14)
                          .fontColor('#666666')
                      }
                    */
                  }
                  .margin({ top: '0.00vp', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
                  .width('100.00%')
                  .justifyContent(FlexAlign.SpaceBetween)
                  .padding({ top: '0.00vp', right: '16', bottom: '0.00vp', left: '16.00vp' })

                  Progress({ value: this.totalQuestions > 0 ? this.completedQuestions : 0, total: this.totalQuestions > 0 ? this.totalQuestions : 100 })
                    .color('#397efb')
                    .backgroundColor('#fff')
                    .width("90%")
                    .height(17)
                    .margin({ top: '7', right: '4.00vp', bottom: '7', left: '0.00vp' })

                  // 数据统计
                  Row() {
                    // 已做题
                    Column() {
                      Text(`${this.completedQuestions}`)
                        .fontSize(20)
                        .fontColor('#333333')
                      Text('已做题')
                        .fontSize(12)
                        .fontColor('#999999')
                        .margin({ top: 4 })
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Center)

                    // 错题
                    Column() {
                      Text(`${this.errorQuestions}`)
                        .fontSize(20)
                        .fontColor('#333333')
                      Text('错题')
                        .fontSize(12)
                        .fontColor('#999999')
                        .margin({ top: 4 })
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Center)

                    // 收藏题
                    Column() {
                      Text(`${this.collectedQuestions}`)
                        .fontSize(20)
                        .fontColor('#333333')
                      Text('收藏题')
                        .fontSize(12)
                        .fontColor('#999999')
                        .margin({ top: 4 })
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Center)

                    // 笔记
                    Column() {
                      Text(`${this.notes}`)
                        .fontSize(20)
                        .fontColor('#333333')
                      Text('笔记')
                        .fontSize(12)
                        .fontColor('#999999')
                        .margin({ top: 4 })
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Center)
                  }
                  .margin({ top: '0', right: '24.00vp', bottom: '0.00vp', left: '24.00vp' })
                  .borderColor('#ff000000')
                  .backgroundColor('#f1f6fe')
                  .width('90.00%')
                  .height('50.vp')
                  .borderRadius('7vp')
                }
                .width('100%')
                .zIndex(1)
                .borderColor('Color.Black')
              }
            }
            .width('90%')
            .height(160) // 与图片高度一致
            .margin({ top: '0', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
            .borderRadius(12)

            // 设置选项区域
            Column() {
              // 所有选项内容区域 - 使用单个白色卡片
              Column() {
                // 科目选择区域
                Column() {
                  // 标题
                  Text('选择科目')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 16 })

                  // 科目选项（两行展示，每行5个）
                  Column({ space: 10 }) {
                    // 第一行科目（前5个）
                    Row({ space: 10 }) {
                      ForEach(this.subjects.slice(0, 5), (subject: SubjectItem, index: number) => {
                        Text(subject.subjectName)
                          .fontSize(12)
                          .fontColor(subject.selected ? '#FFFFFF' : '#333333')
                          .backgroundColor(subject.selected ? '#367cfc' : '#f5f5f5')
                          .textAlign(TextAlign.Center)
                          .borderRadius(20)
                          .width(55)
                          .height(27)

                          .onClick(() => this.selectSubject(index))
                      })
                    }
                    .width('100%')
                    .justifyContent(FlexAlign.SpaceBetween)

                    // 第二行科目（后4个）
                    Row() {
                      ForEach(this.subjects.slice(5), (subject: SubjectItem, index: number) => {
                        Text(subject.subjectName)
                          .fontSize(12)
                          .fontColor(subject.selected ? '#FFFFFF' : '#333333')
                          .backgroundColor(subject.selected ? '#367cfc' : '#f5f5f5')
                          .textAlign(TextAlign.Center)
                          .borderRadius(20)
                          .width(55)
                          .height(30)
                          .onClick(() => this.selectSubject(index + 5))
                      })
                    }
                    .width('100%')
                    .justifyContent(FlexAlign.Start)
                  }
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .padding(16)

                // 第一条分割线
                Divider()
                  .vertical(false)
                  .strokeWidth(1)
                  .color('#EEEEEE')
                // 选择章节区域
                Column() {
                  // 标题
                  Text('选择章节')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 16 })

                  // 章节列表一行一个
                  Column() {
                    ForEach(this.topics, (topic: TopicItem, index: number) => {
                      Row() {
                        Text(topic.topicName)
                          .fontSize(14)
                          .fontColor(topic.selected ? '#FFFFFF' : '#333333')
                          .backgroundColor(topic.selected ? '#367cfc' : '#f5f5f5')

                          .borderRadius(20)
                          .padding({ top: 8, bottom: 8, left: 16, right: 16 })
                          .width('100%')
                          .onClick(() => this.selectTopic(index))
                      }
                      .width('100%')
                      .margin({ bottom: 8 })
                    })
                  }
                  .width('100%')
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .padding(16)

                // 第二条分割线
                Divider()
                  .vertical(false)
                  .strokeWidth(1)
                  .color('#EEEEEE')

                // 题型选择区域
                Column() {
                  // 标题
                  Text('选择题型')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 16 })

                  // 题型选项 - 使用Flex容器替换Row
                  Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start, alignItems: ItemAlign.Center }) {
                    ForEach(this.questionTypes, (type: QuestionTypeItem, index: number) => {
                      Row() {
                        // 圆形选择器
                        Stack() {
                          Circle({ width: 20, height: 20 })
                            .fill(type.selected ? '#367cfc' : '#FFFFFF')
                            .stroke(type.selected ? '#367cfc' : '#CCCCCC')
                            .strokeWidth(1.5)

                          // 如果被选中，显示白色小圆点
                          if (type.selected) {
                            Circle({ width: 12, height: 12 })
                              .fill('#FFFFFF')
                          }
                        }

                        // 题型文字
                        Text(type.title)
                          .fontSize(14)
                          .fontColor('#333333')
                          .margin({ left: 8 })
                      }
                      .onClick(() => this.selectQuestionType(index))
                      .margin({ right: 20, bottom: 12 }) // 添加右边距和底部边距
                    })
                  }
                  .width('100%')
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .padding(16)

                // 第三条分割线
                Divider()
                  .vertical(false)
                  .strokeWidth(1)
                  .color('#EEEEEE')

                // 题目数量区域
                Column() {
                  // 标题
                  Text('题目数量')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 16 })

                  // 题目数量滑块
                  Row() {
                    // 滑块
                    Slider({
                      value: this.questionCount,
                      min: 1,
                      max: this.maxQuestionCount,
                      step: 1,
                      style: SliderStyle.OutSet
                    })
                      .width('85%')
                      .trackColor('#E8E8E8') // 轨道颜色
                      .selectedColor('#367cfc') // 已选择部分颜色
                      .showSteps(false)
                      .showTips(false)
                      .onChange((value: number) => {
                        this.questionCount = value;
                      })
                      .height('20.00vp')

                    // 显示数量
                    Text(this.questionCount + '题')
                      .fontSize(14)
                      .fontColor('#333333')
                      .margin({ left: 8 })
                  }
                  .width('100%')
                  .justifyContent(FlexAlign.SpaceBetween)
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .padding({ top: '16', right: '16.00vp', bottom: '16.00vp', left: '16.00vp' })
              }
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
            }
            .width('90%') // 内容宽度为屏幕90%
            .margin({ top: 5, bottom: 15 }) // 添加上下边距
            .alignItems(HorizontalAlign.Center)

            // 按钮区域
            Row() {
              Button('开始练习')
                .width('80%')
                .height('36vp')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#FFFFFF')
                .margin({ top: '10', right: '0.00vp', bottom: '0.00vp', left: '0.00vp' })
                .linearGradient({
                  angle: 135,
                  colors: [
                    [0x57a9ff, 0.0],  // 起始颜色及位置
                    [0x487af1, 1.0]   // 结束颜色及位置
                  ]
                })
                .borderRadius(24)
                .alignSelf(ItemAlign.Center)
                .onClick(() => this.startPractice())
            }
            .width('90%')
            .justifyContent(FlexAlign.Center)
            .height('45.00vp')
            .margin({bottom:50})

            // 历史记录列表标题
            // Row() {
            //   // 左侧蓝色标记线
            //   Divider()
            //     .vertical(true)
            //     .height(16)
            //     .width('3vp')
            //     .color('#397efd')
            //     .margin({ right: 8 })
            //     .borderWidth('2.00vp')
            //     .borderRadius('2vp')
            //     .borderColor('#2f77fb')
            //
            //   Text('最近练习')
            //     .fontSize(16)
            //     .fontWeight(FontWeight.Medium)
            //     .fontColor('#333333')
            //
            //   Blank() // 添加弹性空间
            //
            //   // 右侧"查看全部"文本
            //   Text('查看全部 >')
            //     .fontSize(14)
            //     .fontColor('#999999')
            // }
            // .width('90%')
            // .margin({ top: 24, bottom: 12 })
            // .justifyContent(FlexAlign.Start)
            //
            // // 历史记录列表
            // Column() {
            //   List(){
            //     ListItem() {
            //       this.buildHistoryItem('2023-11-20', 90, 45)
            //     }
            //
            //     ListItem() {
            //       this.buildHistoryItem('2023-11-19', 85, 40)
            //     }
            //
            //     ListItem() {
            //       this.buildHistoryItem('2023-11-18', 92, 50)
            //     }
            //
            //     // 添加更多历史记录示例
            //     ListItem() {
            //       this.buildHistoryItem('2023-11-17', 88, 42)
            //     }
            //
            //     ListItem() {
            //       this.buildHistoryItem('2023-11-16', 95, 38)
            //     }
            //   }
            //
            // }
            // .width('90%')
            // .margin({bottom: 24})
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .borderColor('#2f77fb')
        }
        .width('100%')
        .height('100%')
        .scrollable(ScrollDirection.Vertical) // 确保可以垂直滚动
        .scrollBar(BarState.Auto) // 自动显示滚动条
        .edgeEffect(EdgeEffect.Spring) // 滚动到边缘时的效果
      }
      // 保持Stack大小占满全屏
      .height('100%')
    }
    // 保持Column大小占满全屏
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  buildHistoryItem(date: string, score: number, time: number) {
    Row() {
      // 左侧内容区域
      Column() {
        // 科目信息
        Row({ space: 8 }) {
          Text('语文')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          Text('填空题')
            .fontSize(14)
            .fontColor('#666666')
            .backgroundColor('#F5F5F5')
            .borderRadius(4)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        }
        .margin({ bottom: 8 })

        // 题目信息
        Row({ space: 12 }) {
          // 题目数量
          Row() {
            Image($r('app.media.Vector'))  // 替换为实际的题目图标
              .width('12.00vp')
              .height('14vp')
              .margin({ top: '0.00vp', right: '5', bottom: '0.00vp', left: '0.00vp' })
              .zIndex(1)


            Text('20题')
              .fontSize(14)
              .fontColor('#666666')
          }
          .height('30vp')
          .width('50.00vp')

          // 正确率
          Text('正确率：50%')
            .fontSize(14)
            .fontColor('#666666')
        }
        .height('30.00vp')
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      // 右侧按钮区域
      Row({ space: 8 }) {
        // 再次练习按钮
        Button('再次练习')

          .height('26vp')
          .fontSize(12)
          .fontColor('#397efd')
          .backgroundColor('#FFFFFF')
          .borderColor('#397efd')
          .borderWidth(1)
          .borderRadius(16)


        // 错题回顾按钮
        Button('错题回顾')
          .height('26vp')
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor('#397efd')
          .borderRadius(16)
          .linearGradient({
            angle: 135,
            colors: [
              [0x57a9ff, 0.0],  // 起始颜色及位置
              [0x487af1, 1.0]   // 结束颜色及位置
            ]
          })

      }
      .position({top:0,right:5})
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .margin({ bottom: 12 })
  }
}