// 单词朗读界面
import router from '@ohos.router';
import { RequestAxios } from '../http/axios';
import { TextReader, TextReaderIcon, ReadStateCode } from '@kit.SpeechKit';
import { JSON } from '@kit.ArkTS';

// 定义单词接口
interface PaginatedData<T> {
  records: T[];
  total: number;
  size: number;
  current: number;
  pages: number;
}

interface WordItem {
  id: number; // 单词ID
  word: string; // 单词
  phonetic: string; // 音标
  chineseDefinition: string; // 中文意思
  example: string; // 例句
  translation: string; // 例句翻译
  tags: string; // 分类
  difficultyLevel: number; // 难度等级 1-5
  mastered: boolean; // 是否已掌握
}

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

// 定义单词列表响应数据接口
interface WordParams {
  currentPage: number;
  pageSize: number;
}

// 定义单词查询请求体接口
interface WordSearchRequest {
  id: number;
  word: string;
  partOfSpeech: string;
  chineseDefinition: string;
  phoneticSymbol: string;
  difficultyLevel: number;
  tags: string;
  extraData: string;
}

interface Pagination {
  total: number;
  current: number;
  size: number;
}

@Entry
@Component
struct WordRecite {
  @State pagination: Pagination = {
    total: 0,
    current: 1,
    size: 10
  };
  // 当前页面状态
  @State currentIndex: number = 0; // 当前单词索引
  @State currentPage: number = 1; // 当前页码
  @State isShowMeaning: boolean = false; // 是否显示单词释义
  @State isShowExample: boolean = false; // 是否显示例句
  @State isPlayingSound: boolean = false; // 是否正在播放发音
  @State isMastered: boolean = false; // 当前单词是否标记为已掌握
  @State learnProgress: number = 0; // 学习进度
  @State reciteProgress: number = 0; // 背诵进度
  @State isLoading: boolean = true; // 是否正在加载数据
  @State isLoadingMore: boolean = false; // 是否正在加载更多数据
  @State hasMoreData: boolean = true; // 是否还有更多数据

  @State wordList: Array<WordItem> = []; // 单词列表
  @State readState: ReadStateCode = ReadStateCode.WAITING; // 朗读状态
  @State isInit: boolean = false; // 是否已初始化
  @State readInfoList: TextReader.ReadInfo[] = []; // 朗读信息列表
  @State selectedReadInfo: TextReader.ReadInfo = {
    id: '',
    title: {
      text: '',
      isClickable: true
    },
    bodyInfo: ''
  }; // 当前选中的朗读信息

  // 获取单词列表（首次加载）
  async fetchWordList() {
    try {
      this.isLoading = true;
      this.currentPage = 1; // 重置到第一页
      // 将currentPage和pageSize拼接到路径上
      const url = `/service/word/list?currentPage=${this.currentPage}&pageSize=20`;
      
      // 固定的请求体参数
      const requestBody: WordSearchRequest = {
        "id": 0,
        "word": "",
        "partOfSpeech": "",
        "chineseDefinition": "",
        "phoneticSymbol": "",
        "difficultyLevel": 0,
        "tags": "",
        "extraData": ""
      };

      const response = await RequestAxios.post<ApiResponse<PaginatedData<WordItem>>>(url, requestBody);
     
      console.log('response==',JSON.stringify(response))

      if (response && response.code === 200) {
        this.wordList = response.data?.records || [];
        this.pagination = {
          total: response.data?.total || 0,
          current: response.data?.current || 1,
          size: response.data?.size || 20
        };
        
        // 检查是否还有更多数据
        this.hasMoreData = this.pagination.current < this.pagination.total / this.pagination.size;
        
        this.updateProgress();
        console.log(`成功获取 ${this.wordList.length} 个单词，当前页: ${this.pagination.current}`);
      } else {
        console.error('获取单词列表失败:', response.message);
      }
    } catch (error) {
      console.error('获取单词列表失败:', error);
    } finally {
      this.isLoading = false;
    }
  }

  // 加载更多单词
  async loadMoreWords() {
    if (!this.hasMoreData || this.isLoadingMore) {
      return;
    }

    try {
      this.isLoadingMore = true;
      this.currentPage++; // 增加页码
      
      // 将currentPage和pageSize拼接到路径上
      const url = `/service/word/list?currentPage=${this.currentPage}&pageSize=20`;
      
      // 固定的请求体参数
      const requestBody: WordSearchRequest = {
        "id": 0,
        "word": "",
        "partOfSpeech": "",
        "chineseDefinition": "",
        "phoneticSymbol": "",
        "difficultyLevel": 0,
        "tags": "",
        "extraData": ""
      };

      const response = await RequestAxios.post<ApiResponse<PaginatedData<WordItem>>>(url, requestBody);
      
      console.log('loadMore response==',JSON.stringify(response))

      if (response && response.code === 200) {
        const newWords = response.data?.records || [];
        // 将新单词添加到现有列表中
        this.wordList = [...this.wordList, ...newWords];
        
        this.pagination = {
          total: response.data?.total || 0,
          current: response.data?.current || this.currentPage,
          size: response.data?.size || 20
        };
        
        // 检查是否还有更多数据
        this.hasMoreData = this.pagination.current < Math.ceil(this.pagination.total / this.pagination.size);
        
        this.updateProgress();
        console.log(`成功加载更多 ${newWords.length} 个单词，当前页: ${this.pagination.current}，总数: ${this.wordList.length}`);
      } else {
        console.error('加载更多单词失败:', response.message);
        this.currentPage--; // 回退页码
      }
    } catch (error) {
      console.error('加载更多单词失败:', error);
      this.currentPage--; // 回退页码
    } finally {
      this.isLoadingMore = false;
    }
  }



  // 返回上一页
  goBack(): void {
    router.back();
  }

  // 初始化TextReader
  async initTextReader() {
    const readerParam: TextReader.ReaderParam = {
      isVoiceBrandVisible: true,
      businessBrandInfo: {
        panelName: '单词朗读',
        panelIcon: $r('app.media.startIcon')
      }
    }
    try {
      await TextReader.init(getContext(this), readerParam);
      this.isInit = true;
      this.setActionListener();
    } catch (err) {
      console.error(`TextReader failed to init. Code: ${err.code}, message: ${err.message}`);
    }
  }

  // 设置操作监听
  setActionListener() {
    TextReader.on('stateChange', (state: TextReader.ReadState) => {
      this.onStateChanged(state)
    });
    TextReader.on('requestMore', () => this.onStateChanged);
  }

  onStateChanged = (state: TextReader.ReadState) => {
    if (this.selectedReadInfo?.id === state.id) {
      this.readState = state.state;
      this.isPlayingSound = state.state === ReadStateCode.PLAYING;
    } else {
      this.readState = ReadStateCode.WAITING;
      this.isPlayingSound = false;
    }
  }

  // 播放单词发音
  async playSound(): Promise<void> {
    const currentWord = this.wordList[this.currentIndex];
    if (!currentWord) {
      return;
    }

    const readInfo: TextReader.ReadInfo = {
      id: `word_${currentWord.id}`,
      title: {
        text: currentWord.word,
        isClickable: true
      },
      bodyInfo: currentWord.word
    };

    this.readInfoList = [readInfo];
    this.selectedReadInfo = readInfo;

    try {
      console.log('word==',JSON.stringify(this.readInfoList))
      console.log('wordid==',readInfo.id)

      await TextReader.start(this.readInfoList, readInfo.id);
    } catch (err) {
      console.error(`TextReader failed to start. Code: ${err.code}, message: ${err.message}`);
      this.readState = ReadStateCode.WAITING;
    }
  }

  // 显示或隐藏单词释义
  toggleMeaning(): void {
    this.isShowMeaning = !this.isShowMeaning;
  }

  // 显示或隐藏例句
  toggleExample(): void {
    this.isShowExample = !this.isShowExample;
  }

  // 标记为已掌握/未掌握
  toggleMastered(): void {
    this.wordList[this.currentIndex].mastered = !this.wordList[this.currentIndex].mastered;
    this.isMastered = this.wordList[this.currentIndex].mastered;
  }

  // 切换到下一个单词
  async nextWord(): Promise<void> {
    if (this.currentIndex < this.wordList.length - 1) {
      this.currentIndex++;
      this.resetCardState();
      
      // 当接近当前列表末尾时，自动加载更多数据（提前3个单词开始加载）
      if (this.currentIndex >= this.wordList.length - 3 && this.hasMoreData && !this.isLoadingMore) {
        await this.loadMoreWords();
      }
    } else if (this.hasMoreData && !this.isLoadingMore) {
      // 如果已经是最后一个单词，但还有更多数据，直接加载更多
      await this.loadMoreWords();
      if (this.wordList.length > this.currentIndex + 1) {
        this.currentIndex++;
        this.resetCardState();
      }
    }
  }

  // 切换到上一个单词
  prevWord(): void {
    if (this.currentIndex > 0) {
      this.currentIndex--;
      this.resetCardState();
    }
  }

  // 重置卡片状态
  resetCardState(): void {
    this.isShowMeaning = false;
    this.isShowExample = false;
    this.isMastered = this.wordList[this.currentIndex].mastered;
    this.updateProgress();
  }

  // 更新学习进度
  updateProgress(): void {
    // 计算已掌握的单词比例
    const masteredCount = this.wordList.filter(item => item.mastered).length;
    this.learnProgress = Math.floor((masteredCount / this.wordList.length) * 100);

    // 计算背诵进度 - 当前是第几个单词
    this.reciteProgress = Math.floor(((this.currentIndex + 1) / this.wordList.length) * 100);
  }

  // 刷新重新开始
  async refreshWordList(): Promise<void> {
    this.currentIndex = 0;
    this.currentPage = 1;
    this.hasMoreData = true;
    this.isLoadingMore = false;
    this.wordList = [];
    await this.fetchWordList();
    this.resetCardState();
  }

  aboutToAppear() {
    // 初始化状态
    this.fetchWordList();
    this.initTextReader();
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
        .height(600)// 只在顶部显示一部分
        .position({ x: 0, y: 0 })

      // 主要内容区域
      Column() {
        // 顶部导航栏（透明背景以显示背景图）
        Row() {
          // 返回按钮
          Image($rawfile('left_icon.png'))
            .width(14)
            .height(14)
            .fillColor('#FFFFFF')// 白色图标
            .onClick(() => this.goBack())

          // 标题
          Text('单词朗读')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF') // 白色标题

          // 右侧刷新按钮
          Text('刷新')
            .fontSize(14)
            .fontColor('#FFFFFF')
            .onClick(async () => await this.refreshWordList())
        }
        .width('90%')
        .height(50)
        .backgroundColor('transparent') // 透明背景显示背景图
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

        // 添加今日学习卡片
        Stack() {
          //   // 背景图片
          //   Image($rawfile('Frame 1890177009.png'))
          //     .width('95%')
          //     .height('100%')
          //     .objectFit(ImageFit.Contain)
          //     .alignSelf(ItemAlign.Center)
          //
          //   // 内容层
          //   Column() {
          //     // 顶部标题
          //     Text('今日学习')
          //       .fontSize(16)
          //       .fontColor('#333333')
          //       .width('100%')
          //       .margin({ top: '8%' })
          //       .align(Alignment.Start)
          //
          //     // 底部内容区域
          //     Row() {
          //       // 左侧时钟图标和学习时长
          //       Row() {
          //         Image($rawfile('clock_icon.png'))
          //           .width(16)
          //           .height(16)
          //           .margin({ right: 4 })
          //
          //         Text('已学15分钟')
          //           .fontSize(12)
          //           .fontColor('#666666')
          //       }
          //       .align(Alignment.Start)
          //       .margin({ top: 7, bottom: 5 })
          //
          //     }
          //     .width('100%')
          //     .margin({ bottom: 8 })
          //     .justifyContent(FlexAlign.SpaceBetween)
          //
          //     // 进度条
          //     Row() {
          //       Row() {
          //         // 蓝色进度
          //         Blank()
          //           .backgroundColor('#338BFF')
          //           .height(6)
          //           .width(`${this.reciteProgress}%`)// 使用背诵进度
          //           .borderRadius(3)
          //
          //         // 灰色底
          //         Blank()
          //           .backgroundColor('#E5EFFF')
          //           .height(6)
          //           .width(`${100 - this.reciteProgress}%`)// 使用背诵进度的补充值
          //           .borderRadius(3)
          //       }
          //       .width('65%')
          //     }
          //     .width('100%')
          //     .align(Alignment.Start)
          //   }
          //   .width('90%')
          //   .height('100%')
          //   .padding({ left: 16 })
        }
        .width('100%')
        .height(30)

        // .margin({ bottom: 20 })

        // 单词卡片
        if (this.isLoading) {
          // 加载中显示
          Column() {
            LoadingProgress()
              .width(50)
              .height(50)
            Text('加载中...')
              .fontSize(16)
              .margin({ top: 10 })
          }
          .width('100%')
          .height(400)
          .justifyContent(FlexAlign.Center)
        } else if (this.wordList.length === 0) {
          // 无数据时显示
          Column() {
            Text('暂无单词数据')
              .fontSize(16)
              .fontColor('#666666')
          }
          .width('100%')
          .height(400)
          .justifyContent(FlexAlign.Center)
        } else {
          // 原有的单词卡片内容
          Column() {
            // 单词卡片
            Stack({ alignContent: Alignment.Center }) {
              // 主卡片内容
              Column() {
                // 单词和音标
                Row() {
                  // 左侧标记已掌握图标
                  // Image($rawfile(this.isMastered ? 'check_circle.png' : 'circle_outline.png'))
                  //   .width(22)
                  //   .height(22)
                  //   .fillColor(this.isMastered ? '#4CAF50' : '#CCCCCC')
                  //   .onClick(() => this.toggleMastered())

                  // 右侧单词和音标
                  Column() {
                    Row() {
                      // 英文单词
                      Text(this.wordList?.[this.currentIndex]?.word || '单词加载中')
                        .fontSize(28)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                        .margin({ bottom: 6 })
                        .textAlign(TextAlign.Center)

                      // 播放发音图标
                      Image($rawfile('play_icon.png'))
                        .width(18)
                        .height(18)
                        .margin({ left: 10 })
                        .onClick(async () => {
                          try {
                            if (!this.isInit) {
                              await this.initTextReader();
                            }
                            await this.playSound();
                          } catch (err) {
                            console.error(`TextReader failed to start. Code: ${err.code}, message: ${err.message}`);
                          }
                        })
                    }
                    .justifyContent(FlexAlign.Center)


                    // 音标
                    Row() {
                      Text(this.wordList[this.currentIndex].phonetic)
                        .fontSize(16)
                        .fontColor('#666666')
                        .margin({ right: 8 })
                    }
                    .justifyContent(FlexAlign.Center)
                  }
                  .layoutWeight(1)
                }
                .width('90%')
                .padding({ top: 20, bottom: 20 })
                .justifyContent(FlexAlign.SpaceBetween)

                // 点击显示中文释义按钮
                Button('点击显示释义')
                  .fontColor(this.isShowMeaning ? '#FFFFFF' : '#4080FF')
                  .fontSize(16)
                  .backgroundColor(this.isShowMeaning ? '#4080FF' : 'transparent')
                  .width('90%')
                  .height(40)
                  .margin({ bottom: 15 })
                  .borderRadius(20)
                  .border({ width: 1, color: '#4080FF' })
                  .onClick(() => this.toggleMeaning())

                // 中文释义 (有条件显示)
                if (this.isShowMeaning) {
                  Text(this.wordList[this.currentIndex].chineseDefinition)
                    .fontSize(18)
                    .fontColor('#333333')
                    .width('90%')
                    .textAlign(TextAlign.Center)
                    .margin({ bottom: 20 })
                    .animation({
                      duration: 300,
                      curve: Curve.EaseInOut
                    })
                }

                // 点击显示例句按钮
                // Button('点击显示例句')
                //   .fontColor(this.isShowExample ? '#FFFFFF' : '#4080FF')
                //   .fontSize(16)
                //   .backgroundColor(this.isShowExample ? '#4080FF' : 'transparent')
                //   .width('90%')
                //   .height(40)
                //   .margin({ bottom: 15 })
                //   .borderRadius(20)
                //   .border({ width: 1, color: '#4080FF' })
                //   .onClick(() => this.toggleExample())

                // 例句和翻译 (有条件显示)
                if (this.isShowExample) {
                  Column() {
                    // 英文例句
                    Text(this.wordList?.[this.currentIndex]?.example || '例句加载中')
                      .fontSize(16)
                      .fontColor('#333333')
                      .width('90%')
                      .margin({ bottom: 8 })
                      .fontStyle(FontStyle.Italic)

                    // 中文翻译
                    Text(this.wordList[this.currentIndex].translation)
                      .fontSize(16)
                      .fontColor('#666666')
                      .width('90%')
                  }
                  .animation({
                    duration: 300,
                    curve: Curve.EaseInOut
                  })
                  .margin({ bottom: 20 })
                }

                // 分类和难度标签
                Row() {
                  // 分类标签
                  Text(this.wordList[this.currentIndex].tags)
                    .fontSize(12)
                    .fontColor('#4080FF')
                    .backgroundColor('#EDF2FF')
                    .padding({
                      left: 8,
                      right: 8,
                      top: 4,
                      bottom: 4
                    })
                    .borderRadius(4)
                    .margin({ right: 8 })

                  // 难度标签
                  Row() {
                    ForEach([1, 2, 3, 4, 5], (star: number) => {
                      Text('★')
                        .fontSize(12)
                        .fontColor(star <= this.wordList[this.currentIndex].difficultyLevel ? '#F9AB47' : '#DDDDDD')
                        .margin({ right: 2 })
                    })
                  }
                }
                .width('90%')
                .margin({ bottom: 20 })
                .justifyContent(FlexAlign.SpaceBetween)

                // 卡片底部的上一个/下一个按钮
                Row() {
                  // 上一个按钮
                  Button('上一个')
                    .fontSize(14)
                    .fontColor('#666666')
                    .backgroundColor(this.currentIndex > 0 ? '#F0F0F0' : '#DDDDDD')
                    .width(100)
                    .height(36)
                    .borderRadius(18)
                    .opacity(this.currentIndex > 0 ? 1.0 : 0.5)
                    .enabled(this.currentIndex > 0)
                    .onClick(() => this.prevWord())

                  // 下一个按钮
                  Button('下一个')
                    .fontSize(14)
                    .fontColor('#FFFFFF')
                    .backgroundColor('#4080FF')
                    .width(100)
                    .height(36)
                    .borderRadius(18)
                    .opacity((this.currentIndex < this.wordList.length - 1 || this.hasMoreData) ? 1.0 : 0.5)
                    .enabled(this.currentIndex < this.wordList.length - 1 || this.hasMoreData)
                    .onClick(async () => await this.nextWord())
                }
                .width('90%')
                .justifyContent(FlexAlign.SpaceBetween)
                .margin({ bottom: 20 })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Center)
            }
            .width('95%')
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
          }
          .width('95%')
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
          .width('100%')
          .margin({ bottom: 20 })
        }

        // 底部进度和分页信息
        Column() {
          // 进度显示
          Row() {
            Text(`${this.currentIndex + 1}/${this.wordList.length}`)
              .fontSize(14)
              .fontColor('#666666')

            Text(`背诵: ${this.reciteProgress}% | 掌握: ${this.learnProgress}%`)
              .fontSize(14)
              .fontColor('#4080FF')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ bottom: 10 })

          // 分页信息和加载更多
          Row() {
            // 左侧分页信息
            Text(`第${this.pagination.current}页 | 总计${this.pagination.total}个单词`)
              .fontSize(12)
              .fontColor('#999999')

            // 右侧加载状态
            if (this.isLoadingMore) {
              Row() {
                LoadingProgress()
                  .width(16)
                  .height(16)
                  .margin({ right: 4 })
                Text('加载中...')
                  .fontSize(12)
                  .fontColor('#4080FF')
              }
            } else if (!this.hasMoreData) {
              Text('已加载全部')
                .fontSize(12)
                .fontColor('#999999')
            } else {
              // 手动加载更多按钮
              Text('加载更多')
                .fontSize(12)
                .fontColor('#4080FF')
                .onClick(async () => {
                  await this.loadMoreWords();
                })
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .width('90%')
        .margin({ bottom: 20 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}