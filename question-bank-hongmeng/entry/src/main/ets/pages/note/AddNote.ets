import router from '@ohos.router';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';
import { RequestAxios } from '../../http/axios';
import promptAction from '@ohos.promptAction';
import { JSON } from '@kit.ArkTS';

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

// 定义笔记接口
interface Note {
  noteId?: number;
  noteTitle: string;
  noteContent: string;
  subjectId: number;
  questionId: number;
  noteType: number;
}

// 定义Select选项接口
interface SelectOption {
  value: string;
  text?: string;
}

// 定义路由参数接口
interface RouteParams {
  noteId?: number;
  subjectId?: number;
  questionId?: number;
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
  noteType?: number;
}

@Entry
@Component
struct AddNote {
  @State note: Note = {
    noteTitle: '',
    noteContent: '',
    subjectId: 0,
    questionId: 0,
    noteType: 2
  }
  @State title: string = '';
  @State subjects: Subject[] = [];
  @State selectedSubject: string = '';
  @State loading: boolean = false;
  @State saving: boolean = false;
  private isEdit: boolean = false;

  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as RouteParams;
    if (params && params.noteId) {
      this.isEdit = true;
      this.getNoteDetail(params.noteId);
    }
    
    // 获取科目列表
    this.getSubjectList();
    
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
        console.error('设置状态栏失败');
      });
    } catch (error) {
      console.error('设置状态栏失败: ' + error);
    }
  }

  // 获取科目列表
  async getSubjectList() {
    try {
      this.loading = true;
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
      promptAction.showToast({
        message: '获取科目列表失败',
        duration: 2000
      });
    } finally {
      this.loading = false;
    }
  }

  // 获取笔记详情
  async getNoteDetail(noteId: number) {
    try {
      this.loading = true;
      const response = await RequestAxios.get<ApiResponse<Note>>(`/service/note/${noteId}`);
      if (response && response.code === 200) {
        this.note = response.data;
        this.title = `编辑笔记`;
        // 设置选中的科目
        const subject = this.subjects.find(s => s.subjectId === this.note.subjectId);
        if (subject) {
          this.selectedSubject = subject.subjectName;
          // 设置笔记类型
          this.note.noteType = subject.noteType || 1;
        }
      }
    } catch (error) {
      console.error('获取笔记详情失败:', error);
      promptAction.showToast({
        message: '获取笔记详情失败',
        duration: 2000
      });
    } finally {
      this.loading = false;
    }
  }

  // 返回上一页
  goBack(): void {
    router.back();
  }

  // 保存笔记
  async saveNote() {
    if (this.note.noteTitle.trim() === '') {
      promptAction.showToast({
        message: '标题不能为空',
        duration: 2000
      });
      return;
    }
    if (this.note.noteContent.trim() === '') {
      promptAction.showToast({
        message: '笔记内容不能为空',
        duration: 2000
      });
      return;
    }
    if (this.note.subjectId === 0) {
      promptAction.showToast({
        message: '请选择所属科目',
        duration: 2000
      });
      return;
    }

    try {
      this.saving = true;
      let response: ApiResponse<Note>;  
      console.log('note===',JSON.stringify(this.note))
      if (this.isEdit) {
        // 编辑笔记
        response = await RequestAxios.put<ApiResponse<Note>>('/service/note', this.note);
      } else {
        // 新增笔记
        response = await RequestAxios.post<ApiResponse<Note>>('/service/note', this.note);
      }
      console.log('新增笔记返回==',JSON.stringify(response))

      if (response && response.code === 200) {
        promptAction.showToast({
          message: this.isEdit ? '编辑成功' : '添加成功',
          duration: 2000
        });
        
        // 延迟返回，让用户看到成功提示
        setTimeout(() => {
          router.back();
        }, 1500);
      } else {
        promptAction.showToast({
          message: response.message || '保存失败，请重试',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('保存笔记失败:', error);
      promptAction.showToast({
        message: '保存失败，请重试',
        duration: 2000
      });
    } finally {
      this.saving = false;
    }
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景颜色 - 使用项目风格的渐变背景
      Column() {
      }
      .width('100%')
      .height('100%')
      .linearGradient({
        angle: 180, // 从上到下渐变
        colors: [
          ['#367cfc', 0.0], // 顶部开始为蓝色
          ['#f5f5f5', 0.35], // 35%位置过渡到浅灰色
          ['#f5f5f5', 1.0]// 剩余部分保持浅灰色
        ]
      })

      // 顶部导航栏 - 优化设计
      Row() {
        // 返回按钮 - 添加圆形背景
        Row() {
          Image($rawfile('left_icon.png'))
            .width(16)
            .height(16)
            .fillColor('#FFFFFF')
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)

        .onClick(() => this.goBack())

        // 标题
        Text(this.isEdit ? '编辑笔记' : '新增笔记')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')

        // 右侧空白占位，保持导航栏布局平衡
        Row()
          .width(40)
          .height(40)
      }
      .width('90%')
      .height(60)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .margin({ top: 20 })
      .zIndex(999) // 确保导航栏在最上层

      // 主要内容区域
      if (this.loading) {
        // 加载状态 - 优化设计
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
            .color('#FFFFFF')
            .margin({ bottom: 20 })

          Text('正在加载...')
            .fontSize(16)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeight.Medium)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        // 表单内容
        Scroll() {
          Column() {
            // 表单卡片 - 优化设计
            Column() {
              // 表单标题
              Row() {
                Image($rawfile('Frame.png'))
                  .width(20)
                  .height(20)
                  .fillColor('#4e90ff')
                  .margin({ right: 8 })
                
                Text('笔记信息')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .margin({ bottom: 24 })

              // 标题输入 - 优化设计
              Column() {
                Text('笔记标题')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#555555')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 10 })

                TextInput({ 
                  placeholder: '请输入笔记标题...', 
                  text: this.note.noteTitle 
                })
                  .height(50)
                  .width('100%')
                  .fontSize(15)
                  .fontColor('#333333')
                  .backgroundColor('#fafbff')
                  .borderRadius(12)
                  .border({
                    width: 1.5,
                    color: this.note.noteTitle.trim() !== '' ? '#4e90ff' : '#e6f0ff'
                  })
                  .padding({ left: 16, right: 16 })
                  .placeholderColor('#999999')
                  .onChange((value: string) => {
                    this.note.noteTitle = value;
                  })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .margin({ bottom: 24 })

              // 笔记类型选择 - 优化设计
              Column() {
                Text('笔记类型')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#555555')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 10 })

                Row() {
                  Select([
                    { value: '自定义笔记' } as SelectOption,
                    { value: '错题笔记' } as SelectOption
                  ])
                    .selected(this.note.noteType === 3 ? 1 : 0)
                    .value(this.note.noteType === 3 ? '错题笔记' : '自定义笔记')
                    .width('100%')
                    .height(50)
                    
                    .fontColor('#333333')
                    .backgroundColor('#fafbff')
                    .borderRadius(12)
                    .border({
                      width: 1.5,
                      color: '#e6f0ff'
                    })
                    .onSelect((index: number, value: string) => {
                      // 0: 自定义笔记 -> noteType = 2
                      // 1: 错题笔记 -> noteType = 3
                      this.note.noteType = index === 1 ? 3 : 2;
                    })
                }
                .width('100%')
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .margin({ bottom: 24 })

              // 科目选择 - 优化设计
              Column() {
                Text('所属科目')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#555555')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 10 })

                Row() {
                  Select(this.subjects.map(subject => ({
                    value: subject.subjectName,
                    text: subject.subjectId.toString()
                  } as SelectOption)))
                    .selected(this.subjects.findIndex(s => s.subjectId === this.note.subjectId))
                    .value(this.subjects.find(s => s.subjectId === this.note.subjectId)?.subjectName || '请选择科目')
                    .width('100%')
                    .height(50)
                  
                    .fontColor('#333333')
                    .backgroundColor('#fafbff')
                    .borderRadius(12)
                    .border({
                      width: 1.5,
                      color: this.note.subjectId > 0 ? '#4e90ff' : '#e6f0ff'
                    })
                    .onSelect((index: number, value: string) => {
                      const selectedSubject = this.subjects.find(s => s.subjectName === value);
                      if (selectedSubject) {
                        this.note.subjectId = selectedSubject.subjectId;
                        this.selectedSubject = selectedSubject.subjectName;
                      }
                    })
                }
                .width('100%')
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .margin({ bottom: 24 })

              // 笔记内容输入 - 优化设计
              Column() {
                Text('笔记内容')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#555555')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 10 })

                TextArea({ 
                  placeholder: '请输入笔记内容...', 
                  text: this.note.noteContent 
                })
                  .height(220)
                  .width('100%')
                  .fontSize(15)
                  .fontColor('#333333')
                  .backgroundColor('#fafbff')
                  .borderRadius(12)
                  .border({
                    width: 1.5,
                    color: this.note.noteContent.trim() !== '' ? '#4e90ff' : '#e6f0ff'
                  })
                  .padding(16)
                  .placeholderColor('#999999')
                  .onChange((value: string) => {
                    this.note.noteContent = value;
                  })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .margin({ bottom: 32 })

              // 保存按钮 - 优化设计
              Button() {
                if (this.saving) {
                  Row() {
                    LoadingProgress()
                      .width(22)
                      .height(22)
                      .color('#FFFFFF')
                      .margin({ right: 10 })
                    
                    Text('保存中...')
                      .fontSize(16)
                      .fontColor('#FFFFFF')
                      .fontWeight(FontWeight.Medium)
                  }
                } else {
                  Row() {
                    Image($rawfile('Frame.png'))
                      .width(18)
                      .height(18)
                      .fillColor('#FFFFFF')
                      .margin({ right: 8 })
                    
                    Text('保存笔记')
                      .fontSize(16)
                      .fontColor('#FFFFFF')
                      .fontWeight(FontWeight.Medium)
                  }
                }
              }
              .width('100%')
              .height(52)
              .borderRadius(26)
              .enabled(!this.saving)
              .stateEffect(true)
              .linearGradient({
                angle: 90,
                colors: [
                  ['#4e90ff', 0.0],
                  ['#367cfc', 1.0]
                ]
              })
              .shadow({
                radius: 8,
                color: 'rgba(78, 144, 255, 0.3)',
                offsetX: 0,
                offsetY: 4
              })
              .onClick(() => {
                this.saveNote();
              })
            }
            .width('100%')
            .padding(28)
            .backgroundColor('#FFFFFF')
            .borderRadius(20)
            .margin({ top: 90, bottom: 30 })
            .shadow({
              radius: 16,
              color: 'rgba(78, 144, 255, 0.12)',
              offsetX: 0,
              offsetY: 6
            })
          }
          .width('92%')
          .alignSelf(ItemAlign.Center)
          .padding({ bottom: 60 }) // 添加底部内边距
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .align(Alignment.Top)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}