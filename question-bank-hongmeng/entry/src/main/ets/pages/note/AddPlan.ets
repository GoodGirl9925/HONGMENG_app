import { RequestAxios } from '../../http/axios';
import router from '@ohos.router';

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

// 定义计划接口
interface Note {
  planId?: number;
  planTitle: string;
  subjectId: number;
  planType: number;
  studyTime: number;
  completNum: number;
  taskType: number;
  completion: number;
}

// 定义Select选项接口
interface SelectOption {
  value: string;
  text?: string;
}

// 定义路由参数接口
interface RouteParams {
  planId?: number;
  subjectId?: number;
}

// 定义科目接口
interface Subject {
  subjectId: number;
  subjectName: string;
  subjectStatus: string;
  createBy: string;
  createTime: string;
  updateBy: string;
  updateTime: string | null;
  remark: string | null;
}

@Entry
@Component
struct AddNote {
  @State note: Note = {
    planTitle: '',
    subjectId: 0,
    planType: 1,
    studyTime: 0,
    completNum: 0,
    taskType: 1,
    completion: 0
  }
  @State title: string = '';
  @State subjects: Subject[] = [];
  @State selectedSubject: string = '';
  private isEdit: boolean = false;

  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as RouteParams;
    if (params && params.planId) {
      this.isEdit = true;
      this.getNoteDetail(params.planId);
    }
    // 获取科目列表
    this.getSubjectList();
  }

  // 获取科目列表
  async getSubjectList() {
    try {
      const response = await RequestAxios.get<ApiResponse<Subject[]>>('/subject/list');
      if (response && response.code === 200) {
        this.subjects = response.data;
        // 如果有默认选中的科目，设置选中状态
        if (this.note.subjectId > 0) {
          const subject = this.subjects.find(s => s.subjectId === this.note.subjectId);
          if (subject) {
            this.selectedSubject = subject.subjectName;
          }
        }
      }
    } catch (error) {
      console.error('获取科目列表失败:', error);
    }
  }

  // 获取计划详情
  async getNoteDetail(planId: number) {
    try {
      const response = await RequestAxios.get<ApiResponse<Note>>(`/service/plan/${planId}`);
      if (response && response.code === 200) {
        this.note = response.data;
        this.title = `编辑计划`;
        // 设置选中的科目
        const subject = this.subjects.find(s => s.subjectId === this.note.subjectId);
        if (subject) {
          this.selectedSubject = subject.subjectName;
        }
      }
    } catch (error) {
      console.error('获取计划详情失败:', error);
    }
  }

  // 保存计划
  async saveNote() {
    if (this.note.planTitle.trim() === '') {
      AlertDialog.show({
        title: '提示',
        message: '标题不能为空',
        confirm: {
          value: '确定',
          action: () => {
            console.info('用户点击确定');
          }
        }
      });
      return;
    }
    if (this.note.subjectId === 0) {
      AlertDialog.show({
        title: '提示',
        message: '请选择所属科目',
        confirm: {
          value: '确定',
          action: () => {
            console.info('用户点击确定');
          }
        }
      });
      return;
    }

    try {
      let response: ApiResponse<Note>;
      if (this.isEdit) {
        // 编辑计划
        response = await RequestAxios.put<ApiResponse<Note>>('/service/plan', this.note);
      } else {
        // 新增计划
        response = await RequestAxios.post<ApiResponse<Note>>('/service/plan', this.note);
      }

      if (response && response.code === 200) {
        AlertDialog.show({
          title: '提示',
          message: this.isEdit ? '编辑成功' : '添加成功',
          confirm: {
            value: '确定',
            action: () => {
              router.back();
            }
          }
        });
      }
    } catch (error) {
      console.error('保存计划失败:', error);
      AlertDialog.show({
        title: '提示',
        message: '保存失败，请重试',
        confirm: {
          value: '确定',
          action: () => {
            console.info('用户点击确定');
          }
        }
      });
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 背景颜色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#f5f5f5')
      
      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(600)
        .position({ x: 0, y: 0 })

      // 主要内容区域
      Column() {
        // 顶部导航栏（透明背景以显示背景图）
        Row() {
          // 返回按钮
          Image($rawfile('left_icon.png'))
            .width(14)
            .height(14)
            .fillColor('#FFFFFF')
            .onClick(() => {
              router.back();
            })

          // 标题
          Text(this.isEdit ? '编辑计划' : '新增计划')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .alignSelf(ItemAlign.Center)

          // 右侧空白占位，保持导航栏布局平衡
          Blank()
            .width(14)
            .height(14)
        }
        .width('90%')
        .height(50)
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ top: 40 })

        // 表单内容区域
        Scroll() {
          Column() {
            // 计划基础信息卡片
            Column() {
              // 卡片标题
              Row() {
                Divider()
                  .vertical(true)
                  .height(16)
                  .width(3)
                  .color('#367cfc')
                  .margin({ right: 8 })
                
                Text('基础信息')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
              }
              .width('100%')
              .margin({ bottom: 16 })
              .justifyContent(FlexAlign.Start)

              // 计划标题输入
              Column() {
                Text('计划标题')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 8 })

                TextInput({ placeholder: '请输入计划标题', text: this.note.planTitle })
                  .height(44)
                  .width('100%')
                  .backgroundColor('#f8f9fa')
                  .borderRadius(8)
                  .fontSize(14)
                  .placeholderColor('#999999')
                  .onChange((value: string) => {
                    this.note.planTitle = value;
                  })
              }
              .width('100%')
              .margin({ bottom: 16 })
              .alignItems(HorizontalAlign.Start)

              // 所属科目选择
              Column() {
                Text('所属科目')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 8 })

                Select(this.subjects.map(subject => ({
                  value: subject.subjectName,
                  text: subject.subjectId.toString()
                } as SelectOption)))
                  .selected(this.subjects.findIndex(s => s.subjectId === this.note.subjectId))
                  .value(this.subjects.find(s => s.subjectId === this.note.subjectId)?.subjectName || '请选择科目')
                  .width('100%')
                  .height(44)
                  .backgroundColor('#f8f9fa')
                  .borderRadius(8)
                 
                  .fontColor('#333333')
                  .onSelect((index: number, value: string) => {
                    const selectedSubject = this.subjects.find(s => s.subjectName === value);
                    if (selectedSubject) {
                      this.note.subjectId = selectedSubject.subjectId;
                      this.selectedSubject = selectedSubject.subjectName;
                    }
                  })
              }
              .width('100%')
              .margin({ bottom: 16 })
              .alignItems(HorizontalAlign.Start)
            }
            .width('95%')
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .padding(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.1)',
              offsetX: 0,
              offsetY: 2
            })
            .margin({ bottom: 16 })

            // 计划设置卡片
            Column() {
              // 卡片标题
              Row() {
                Divider()
                  .vertical(true)
                  .height(16)
                  .width(3)
                  .color('#367cfc')
                  .margin({ right: 8 })
                
                Text('计划设置')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
              }
              .width('100%')
              .margin({ bottom: 16 })
              .justifyContent(FlexAlign.Start)

              // 计划类型选择
              Column() {
                Text('计划类型')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 8 })

                Select([
                  { value: '知识学习' } as SelectOption,
                  { value: '真题练习' } as SelectOption,
                  { value: '随机测试' } as SelectOption
                ])
                  .selected(this.note.planType - 1)
                  .value(this.note.planType === 1 ? '知识学习' : this.note.planType === 2 ? '真题练习' : '随机测试')
                  .width('100%')
                  .height(44)
                  .backgroundColor('#f8f9fa')
                  .borderRadius(8)
                 
                  .fontColor('#333333')
                  .onSelect((index: number, value: string) => {
                    this.note.planType = index + 1;
                  })
              }
              .width('100%')
              .margin({ bottom: 16 })
              .alignItems(HorizontalAlign.Start)

              // 任务频率选择
              Column() {
                Text('任务频率')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 8 })

                Select([
                  { value: '每日' } as SelectOption,
                  { value: '每周' } as SelectOption
                ])
                  .selected(this.note.taskType === 2 ? 1 : 0)
                  .value(this.note.taskType === 2 ? '每周' : '每日')
                  .width('100%')
                  .height(44)
                  .backgroundColor('#f8f9fa')
                  .borderRadius(8)
                
                  .fontColor('#333333')
                  .onSelect((index: number, value: string) => {
                    this.note.taskType = index === 1 ? 2 : 1;
                  })
              }
              .width('100%')
              .margin({ bottom: 16 })
              .alignItems(HorizontalAlign.Start)

              // 学习时长输入
              Column() {
                Text('学习时长（分钟）')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 8 })

                TextInput({ placeholder: '请输入学习时长', text: this.note.studyTime.toString() })
                  .width('100%')
                  .height(44)
                  .type(InputType.Number)
                  .backgroundColor('#f8f9fa')
                  .borderRadius(8)
                  .fontSize(14)
                  .placeholderColor('#999999')
                  .onChange((value: string) => {
                    this.note.studyTime = parseInt(value) || 0;
                  })
              }
              .width('100%')
              .margin({ bottom: 16 })
              .alignItems(HorizontalAlign.Start)

              // 累计完成次数输入
              Column() {
                Text('累计完成次数')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 8 })

                TextInput({ placeholder: '请输入累计完成次数', text: this.note.completNum.toString() })
                  .width('100%')
                  .height(44)
                  .type(InputType.Number)
                  .backgroundColor('#f8f9fa')
                  .borderRadius(8)
                  .fontSize(14)
                  .placeholderColor('#999999')
                  .onChange((value: string) => {
                    this.note.completNum = parseInt(value) || 0;
                  })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
            }
            .width('95%')
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .padding(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.1)',
              offsetX: 0,
              offsetY: 2
            })
            .margin({ bottom: 24 })

            // 保存按钮
            Button('保存计划')
              .width('90%')
              .height(48)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .linearGradient({
                angle: 135,
                colors: [
                  [0x57a9ff, 0.0],
                  [0x487af1, 1.0]
                ]
              })
              .borderRadius(24)
              .onClick(() => {
                this.saveNote();
              })
              .margin({ bottom: 40 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .height('100%')
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
        .margin({ top: 20,bottom:80 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}