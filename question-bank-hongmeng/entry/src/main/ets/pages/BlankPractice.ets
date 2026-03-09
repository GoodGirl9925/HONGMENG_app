import router from '@ohos.router';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import { RequestAxios } from '../http/axios';
import promptAction from '@ohos.promptAction';

// 随机测试界面
import { QuestionData, QuestionOption } from '../common/QuestionInterfaces';

// 定义路由参数接口
interface RouterParams {
  subjectId: number;
  topicId: number;
  questionType: number;
  questionNum: number;
  questionMethod: number;
  subjectName: string;
  topicName: string;
  questionTypeName: string;
}

// 定义状态栏属性接口
interface WindowSystemBarProperties {
  statusBarColor: string;
  navigationBarColor: string;
  statusBarContentColor: string;
  navigationBarContentColor: string;
}

// 定义新的搜索列表接口返回数据结构
interface SearchListResponse {
  code: number;
  msg: string;
  data: SearchListItem[];
}

// 定义搜索列表项（科目）
interface SearchListItem {
  id: number;
  title: string;
  level: number;
  children: SearchListChild[];
}

// 定义搜索列表子项（章节）
interface SearchListChild {
  id: number;
  title: string;
  level: number;
  children: QuestionTypeDetail[]; // 章节下的题型详情列表
}

// 定义题型详情（包含题目数量）
interface QuestionTypeDetail {
  topicId: number;
  typeId: number;
  title: string;
  questionNum: number;
}

// 定义获取章节列表的请求参数接口
interface GetTopicsParams {
  subjectId: number;
}

// 定义章节列表接口返回数据结构（已废弃，使用SearchListResponse）
interface TopicListResponse {
  code: number;
  msg: string;
  data: TopicListItem[];
}

// 定义章节列表项（包含题目数量）
interface TopicListItem {
  id: number;
  title: string;
  level: number;
  questionNums: number; // 该章节的题目总数
}

// 定义题型接口返回数据结构
interface QuestionTypeResponse {
  code: number;
  msg: string;
  data: Array<QuestionTypeItem>;
}

// 定义科目数据类
class SubjectItem {
  id: number = 0;
  title: string = '';
  level: number = 1;
  children: TopicItem[] = [];
  selected: boolean = false;

  constructor(
    id: number = 0,
    title: string = '',
    level: number = 1,
    children: TopicItem[] = [],
    selected: boolean = false
  ) {
    this.id = id;
    this.title = title;
    this.level = level;
    this.children = children;
    this.selected = selected;
  }
}

// 定义章节数据类
class TopicItem {
  id: number = 0;
  title: string = '';
  level: number = 2;
  questionNums: number = 0; // 该章节的题目总数
  selected: boolean = false;

  constructor(
    id: number = 0,
    title: string = '',
    level: number = 2,
    questionNums: number = 0,
    selected: boolean = false
  ) {
    this.id = id;
    this.title = title;
    this.level = level;
    this.questionNums = questionNums;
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
  questionMethod: number = 2; // 真题练习模式

  constructor(
    subjectId: number = 0,
    topicId: number = 0,
    questionType: number = 0,
    questionNum: number = 0,
    questionMethod: number = 2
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
  // 数据加载状态
  @State isLoading: boolean = false; // 数据加载状态
  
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

  // 保存原始的搜索列表响应数据
  private originalSearchData: SearchListItem[] = [];

  aboutToAppear() {
    // 页面加载时获取科目章节列表（题型从章节数据中获取）
    this.getSearchList();

    // 设置状态栏为透明
    try {
      const context = getContext(this) as common.UIAbilityContext;
      window.getLastWindow(context).then((win) => {
        win.setWindowSystemBarEnable(['status']);
        const barProperties: WindowSystemBarProperties = {
          statusBarColor: '#00000000',  // 完全透明
          navigationBarColor: '#FFFFFF',
          statusBarContentColor: '#FFFFFF',  // 状态栏内容为白色
          navigationBarContentColor: '#000000'
        };
        win.setWindowSystemBarProperties(barProperties);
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

  // 开始练习
  startPractice() {
    // 获取当前选中的科目
    const selectedSubject = this.subjects.find(item => item.selected);
    // 获取当前选中的章节
    const selectedTopic = this.topics.find(item => item.selected);
    // 获取当前选中的题型
    const selectedQuestionType = this.questionTypes.find(item => item.selected);

    // 验证选择
    if (!selectedSubject) {
      promptAction.showToast({
        message: '请选择科目',
        duration: 2000
      });
      return;
    }

    if (!selectedTopic) {
      promptAction.showToast({
        message: '请选择章节',
        duration: 2000
      });
      return;
    }

    if (!selectedQuestionType) {
      promptAction.showToast({
        message: '请选择题型',
        duration: 2000
      });
      return;
    }

    const value = new PracticeParams(
      selectedSubject.id,
      selectedTopic.id,
      selectedQuestionType.id,
      this.questionCount,
      2  // questionMethod 固定为2（真题练习）
    );

    console.info('开始练习，选择的内容：', JSON.stringify(value));

    // 根据题型选择不同的跳转页面
    const params: RouterParams = {
      subjectId: value.subjectId,
      topicId: value.topicId,
      questionType: value.questionType,
      questionNum: value.questionNum,
      questionMethod: value.questionMethod,
      // 额外传递一些显示信息
      subjectName: selectedSubject.title,
      topicName: selectedTopic.title,
      questionTypeName: selectedQuestionType.title
    };

    // 根据题型ID选择不同的页面
    let targetPage = 'pages/BlankPracticeQuestions';
    if (selectedQuestionType.id === 3) { // 填空题
      targetPage = 'pages/BlankPracticeQuestionsFill';
    }

    // 跳转到对应的答题页面
    router.pushUrl({
      url: targetPage,
      params: params
    });
  }

  // 获取搜索列表（科目和章节的层级数据）
  async getSearchList() {
    try {
      this.isLoading = true; // 开始加载
      
      const response = await RequestAxios.get<SearchListResponse>('/service/question/getSearchList');
      console.log('获取搜索列表接口返回结果：', JSON.stringify(response));
      
      if (response.code === 200 && response.data) {
        // 保存原始数据
        this.originalSearchData = response.data;

        // 处理科目数据
        this.subjects = response.data.map((item, index) => {
          // 处理章节数据
          const topics = item.children.map((child, childIndex) => {
            // 计算该章节的总题目数量（所有题型的题目数量之和）
            const totalQuestionNums = child.children.reduce((sum, questionType) => {
              return sum + questionType.questionNum;
            }, 0);

            return new TopicItem(
              child.id,
              child.title,
              child.level,
              totalQuestionNums, // 使用计算出的总题目数量
              childIndex === 0 && index === 0 // 默认选中第一个科目的第一个章节
            );
          });

          return new SubjectItem(
            item.id,
            item.title,
            item.level,
            topics,
            index === 0 // 默认选中第一个科目
          );
        });

        // 如果有科目数据，设置第一个科目的章节列表和题型列表
        if (this.subjects.length > 0 && this.subjects[0].children.length > 0) {
          this.topics = this.subjects[0].children;
          this.currentSubjectIndex = 0;
          this.currentTopicIndex = 0;
          
          // 根据第一个章节的题型数据更新题型列表
          this.updateQuestionTypesForTopic(0, 0);
        }

        console.log(`成功加载 ${this.subjects.length} 个科目`);
      } else {
        console.error('获取搜索列表失败：', response.msg);
        promptAction.showToast({
          message: response.msg || '获取科目章节列表失败',
          duration: 3000
        });
      }
    } catch (error) {
      console.error('获取搜索列表失败:', JSON.stringify(error));
      promptAction.showToast({
        message: '获取科目章节列表失败，请稍后再试',
        duration: 3000
      });
    } finally {
      this.isLoading = false; // 结束加载
    }
  }

  // 选择科目
  selectSubject(index: number) {
    // 更新选中的索引
    this.currentSubjectIndex = index;
    
    // 创建新的数组以触发UI更新
    let newSubjects = this.subjects.map((item, i) => {
      return new SubjectItem(
        item.id,
        item.title,
        item.level,
        item.children,
        i === index
      );
    });
    this.subjects = newSubjects;

    // 打印选中科目的信息
    console.info(`选中科目: ID=${this.subjects[index].id}, 名称=${this.subjects[index].title}`);

    // 更新章节列表为选中科目的章节
    if (this.subjects[index].children.length > 0) {
      this.topics = this.subjects[index].children.map((child, childIndex) => {
        return new TopicItem(
          child.id,
          child.title,
          child.level,
          child.questionNums,
          childIndex === 0 // 默认选中第一个章节
        );
      });
      this.currentTopicIndex = 0;
      
      // 根据新选中的科目和第一个章节更新题型列表
      this.updateQuestionTypesForTopic(index, 0);
    } else {
      this.topics = [];
      this.currentTopicIndex = 0;
      this.questionTypes = [];
      this.currentQuestionTypeIndex = 0;
    }
  }

  // 选择章节
  selectTopic(index: number) {
    this.currentTopicIndex = index;
    let newTopics = this.topics.map((item, i) => {
      return new TopicItem(
        item.id,
        item.title,
        item.level,
        item.questionNums,
        i === index
      );
    });
    this.topics = newTopics;

    // 根据新选中的章节更新题型列表
    this.updateQuestionTypesForTopic(this.currentSubjectIndex, index);

    // 打印选中章节的信息
    const selectedTopic = this.topics[index];
    console.info(`选中章节: ID=${selectedTopic.id}, 名称=${selectedTopic.title}, 题目数量=${selectedTopic.questionNums}`);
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

    // 根据选中的题型更新最大题目数量
    if (this.originalSearchData.length > this.currentSubjectIndex && 
        this.originalSearchData[this.currentSubjectIndex].children.length > this.currentTopicIndex) {
      
      const topicData = this.originalSearchData[this.currentSubjectIndex].children[this.currentTopicIndex];
      const selectedQuestionType = topicData.children.find(qt => qt.typeId === this.questionTypes[index].id);
      
      if (selectedQuestionType) {
        this.maxQuestionCount = selectedQuestionType.questionNum;
        this.questionCount = Math.min(this.questionCount, this.maxQuestionCount);
      }
    }

    // 打印选中题型的信息
    console.info(`选中题型: ID=${this.questionTypes[index].id}, 名称=${this.questionTypes[index].title}, 最大题目数=${this.maxQuestionCount}`);
  }

  // 根据选中的科目和章节更新题型列表
  updateQuestionTypesForTopic(subjectIndex: number, topicIndex: number) {
    // 从原始数据中获取对应章节的题型信息
    if (this.originalSearchData.length > subjectIndex && 
        this.originalSearchData[subjectIndex].children.length > topicIndex) {
      
      const topicData = this.originalSearchData[subjectIndex].children[topicIndex];
      
      // 根据章节的题型数据创建题型列表
      this.questionTypes = topicData.children.map((questionType, index) => {
        return new QuestionTypeItem(
          questionType.typeId,
          questionType.title,
          index === 0 // 默认选中第一个题型
        );
      });
      
      this.currentQuestionTypeIndex = 0;
      
      // 更新最大题目数量为当前选中章节和题型的题目数量
      if (topicData.children.length > 0) {
        this.maxQuestionCount = topicData.children[0].questionNum;
        this.questionCount = Math.min(this.questionCount, this.maxQuestionCount);
      }
    } else {
      // 如果没有找到对应的数据，使用默认的题型列表
      this.questionTypes = [
        new QuestionTypeItem(1, '单选', true),
        new QuestionTypeItem(2, '多选', false),
        new QuestionTypeItem(3, '填空', false),
        new QuestionTypeItem(4, '简答', false)
      ];
      this.currentQuestionTypeIndex = 0;
      this.maxQuestionCount = 20;
      this.questionCount = Math.min(this.questionCount, this.maxQuestionCount);
    }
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
            // 数据加载状态或内容显示
            if (this.isLoading) {
              // 加载动画
              Column() {
                LoadingProgress()
                  .width(40)
                  .height(40)
                  .color('#FFFFFF')
                  .margin({ bottom: 16 })

                Text('正在加载科目信息...')
                  .fontSize(16)
                  .fontColor('#FFFFFF')
                  .fontWeight(FontWeight.Medium)
              }
              .width('100%')
              .height('100%')
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
            }
            else {
              // 顶部导航栏（透明背景以显示背景图）
              Row() {
                // 返回按钮
                Image($rawfile('left_icon.png'))
                  .width(14)
                  .height(14)
                  .fillColor('#FFFFFF') // 白色图标
                  .onClick(() => this.goBack())

                // 标题
                Text('真题练习')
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
              .margin({ top: 0 }) // 添加状态栏高度的顶部间距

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
                          Text(subject.title)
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
                          Text(subject.title)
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
                          // 左侧图标
                          Stack() {
                            Circle({ width: 40, height: 40 })
                              .fill(topic.selected ? 
                                'linear-gradient(135deg, #5ba3ff 0%, #367cfc 100%)' : '#f8faff')
                              .stroke(topic.selected ? 'transparent' : '#e6f0ff')
                              .strokeWidth(1.5)

                            Text((index + 1).toString())
                              .fontSize(14)
                              .fontWeight(FontWeight.Bold)
                              .fontColor(topic.selected ? '#FFFFFF' : '#367cfc')
                          }
                          .margin({ right: 14 })

                          // 中间内容区域
                          Column() {
                            Text(topic.title)
                              .fontSize(15)
                              .fontColor(topic.selected ? '#000000' : '#999999')
                              .fontWeight(topic.selected ? FontWeight.Medium : FontWeight.Normal)
                              .textAlign(TextAlign.Start)
                              .width('100%')
                              .maxLines(2)
                              .textOverflow({ overflow: TextOverflow.Ellipsis })
                              .lineHeight(22)

                            Row() {
                              // 题目数量标签
                              Row() {
                                Text('📚')
                                  .fontSize(10)
                                  .margin({ right: 4 })

                                Text(`${topic.questionNums}题`)
                                  .fontSize(11)
                                  .fontWeight(FontWeight.Medium)
                                  .fontColor(topic.selected ? '#000000' : '#5a6c7d')
                              }
                              .backgroundColor(topic.selected ? 'rgba(255,255,255,0.25)' : '#f0f6ff')
                              .borderRadius(12)
                              .padding({ left: 8, right: 8, top: 3, bottom: 3 })

                              Blank()


                            }
                            .margin({ top: 8 })
                            .width('100%')
                          }
                          .alignItems(HorizontalAlign.Start)
                          .layoutWeight(1)

                          // 右侧选中指示器
                          Column() {
                            if (topic.selected) {
                              Stack() {
                                Circle({ width: 20, height: 20 })
                                  .fill('#FFFFFF')
                                  .opacity(0.9)

                                Text('✓')
                                  .fontSize(12)
                                  .fontColor('#367cfc')
                                  .fontWeight(FontWeight.Bold)
                              }
                            } else {
                              Circle({ width: 20, height: 20 })
                                .stroke('#d1d9e6')
                                .strokeWidth(1.5)
                                .fill('transparent')
                            }
                          }
                          .justifyContent(FlexAlign.Center)
                          .margin({ left: 12 })
                        }
                        .backgroundColor(topic.selected ? 
                          'linear-gradient(135deg, #4a90e2 0%, #367cfc 100%)' : '#FFFFFF')
                        .borderRadius(16)
                        .padding({ top: 18, bottom: 18, left: 18, right: 18 })
                        .width('100%')
                        .onClick(() => this.selectTopic(index))
                        .margin({ bottom: 12 })
                        .border({
                          width: topic.selected ? 0 : 1,
                          color: '#f0f4ff',
                          style: BorderStyle.Solid
                        })
                        .shadow({
                          radius: topic.selected ? 12 : 6,
                          color: topic.selected ? 'rgba(54, 124, 252, 0.25)' : 'rgba(0, 0, 0, 0.08)',
                          offsetX: 0,
                          offsetY: topic.selected ? 6 : 3
                        })
                        .animation({
                          duration: 250,
                          curve: Curve.EaseInOut
                        })
                        .scale({ x: topic.selected ? 1.01 : 1, y: topic.selected ? 1.01 : 1 })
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
                    Row() {
                      Text('题目数量')
                        .fontSize(16)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#333333')

                      if (this.maxQuestionCount > 0) {
                        Text(`(最多${this.maxQuestionCount}题)`)
                          .fontSize(12)
                          .fontColor('#999999')
                          .margin({ left: 8 })
                      }
                    }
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
              .margin({ top: 20, bottom: 15 }) // 添加上下边距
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
              .margin({ bottom: 50 })
            }

          }
          .width('100%')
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
}