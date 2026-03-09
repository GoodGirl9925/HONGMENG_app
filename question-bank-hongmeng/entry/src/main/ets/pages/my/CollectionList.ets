import router from '@ohos.router';
import { RequestAxios } from '../../http/axios';
import promptAction from '@ohos.promptAction';

// 收藏类型枚举 - 只保留题库题目
enum CollectType {
  QUESTION = 1    // 题库题目
}

// 收藏项接口
interface CollectionItem {
  collectId: number;
  title: string;
  content: string;
  collectType: number;
  sourceId: number;
  createTime: string;
  updateTime: string;
}

// 分页响应接口
interface PageResponse<T> {
  records: T[];
  total: number;
  size: number;
  current: number;
  pages: number;
}

// API响应接口
interface ApiResponse<T> {
  code: number;
  msg: string;
  data: T;
}

// 查询参数接口
interface ExamMemberCollect {
  collectType: number;
  sourceId?: number;
  memberId: number;
}

// 收藏列表查询参数
interface CollectListParams {
  currentPage: number;
  pageSize: number;
  examMemberCollect: string; // JSON字符串
}

@Entry
@Component
struct CollectionList {
  // 收藏列表数据
  @State collectionList: CollectionItem[] = [];
  @State loading: boolean = false;
  @State refreshing: boolean = false;
  
  // 分页参数
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State totalPages: number = 0;
  @State totalCount: number = 0;
  @State hasMore: boolean = true;
  
  // 收藏类型固定为题库题目
  @State selectedCollectType: number = 1; // 固定为题库题目

  aboutToAppear() {
    this.loadCollectionList();
  }

  // 加载收藏列表
  async loadCollectionList(isRefresh: boolean = false) {
    if (this.loading) return;
    
    try {
      this.loading = true;
      if (isRefresh) {
        this.refreshing = true;
        this.currentPage = 1;
        this.collectionList = [];
      }

      const examMemberCollect: ExamMemberCollect = {
        collectType: this.selectedCollectType,
        sourceId: 0,
        memberId: 0
      };

      console.info('请求收藏列表参数：', JSON.stringify({
        currentPage: this.currentPage,
        pageSize: this.pageSize,
        examMemberCollect: examMemberCollect
      }));

      // 构建URL参数，包含examMemberCollect
      const urlParams = `currentPage=${this.currentPage}&pageSize=${this.pageSize}&examMemberCollect=${encodeURIComponent(JSON.stringify(examMemberCollect))}`;
      const url = `/service/collect/list?${urlParams}`;

      // 使用GET方式发送请求
      const response = await RequestAxios.get<ApiResponse<PageResponse<CollectionItem>>>(url);

      console.log('收藏列表接口返回结果：', JSON.stringify(response));

      if (response && response.code === 200 && response.data) {
        const pageData = response.data;
        
        if (isRefresh) {
          this.collectionList = pageData.records;
        } else {
          this.collectionList = [...this.collectionList, ...pageData.records];
        }
        
        this.totalCount = pageData.total;
        this.totalPages = pageData.pages;
        this.hasMore = this.currentPage < pageData.pages;
        
        console.log(`加载收藏列表成功，当前页：${this.currentPage}，总页数：${this.totalPages}，总数量：${this.totalCount}`);
      } else {
        console.error('获取收藏列表失败：', response?.msg);
        promptAction.showToast({
          message: response?.msg || '获取收藏列表失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('请求收藏列表失败：', JSON.stringify(error));
      promptAction.showToast({
        message: '获取收藏列表失败，请稍后再试',
        duration: 2000
      });
    } finally {
      this.loading = false;
      this.refreshing = false;
    }
  }

  // 加载更多
  loadMore() {
    if (this.hasMore && !this.loading) {
      this.currentPage++;
      this.loadCollectionList();
    }
  }

  // 刷新列表
  onRefresh() {
    this.loadCollectionList(true);
  }

  // 点击收藏项 - 只处理题库题目
  onCollectionItemClick(item: CollectionItem) {
        // 题库题目 - 跳转到题目详情
        promptAction.showToast({
          message: '跳转到题目详情页面',
          duration: 2000
        });
  }

  // 取消收藏
  async removeCollection(item: CollectionItem) {
    // 显示确认对话框
    AlertDialog.show({
      title: '确认取消收藏',
      message: `确定要取消收藏"${item.title || '此题目'}"吗？`,
      primaryButton: {
        value: '取消',
        action: () => {
          // 用户取消操作
        }
      },
      secondaryButton: {
        value: '确定',
        fontColor: '#FF6B35',
        action: async () => {
          try {
            console.log('取消收藏请求参数：', JSON.stringify(item));
            // 使用新的接口格式：/service/collect/{collectId}
            const url = `/service/collect/${item.collectId}`;
            
            console.log('取消收藏请求URL：', url);

            const response = await RequestAxios.delete<ApiResponse<string>>(url);
            
            if (response && response.code === 200) {
              promptAction.showToast({
                message: '已取消收藏',
                duration: 2000
              });
              
              // 刷新列表
              this.onRefresh();
            } else {
              promptAction.showToast({
                message: response?.msg || '取消收藏失败',
                duration: 2000
              });
            }
          } catch (error) {
            console.error('取消收藏失败：', JSON.stringify(error));
            promptAction.showToast({
              message: '取消收藏失败，请稍后再试',
              duration: 2000
            });
          }
        }
      }
    });
  }

  // 返回上一页
  goBack() {
    router.back();
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .onClick(() => this.goBack())

        Text('我的收藏')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // 占位，保持布局平衡
        Row()
          .width(24)
          .height(24)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 统计信息
      Row() {
        Text(`共 ${this.totalCount} 个收藏题目`)
          .fontSize(14)
          .fontColor('#666666')

        Blank()

        Text('题库题目')
          .fontSize(12)
          .fontColor('#4A90E2')
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor('#F8F9FA')

      // 收藏列表
      if (this.loading && this.collectionList.length === 0) {
        // 加载状态
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .margin({ bottom: 16 })

          Text('正在加载收藏列表...')
            .fontSize(14)
            .fontColor('#999999')
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (this.collectionList.length === 0) {
        // 空状态
        Column() {
          Text('📋')
            .fontSize(48)
            .margin({ bottom: 16 })

          Text('暂无收藏题目')
            .fontSize(16)
            .fontColor('#999999')
            .margin({ bottom: 8 })

          Text('快去收藏一些题目吧')
            .fontSize(14)
            .fontColor('#CCCCCC')
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        // 列表内容
        Refresh({ refreshing: this.refreshing, offset: 120, friction: 100 }) {
          List() {
            ForEach(this.collectionList, (item: CollectionItem, index: number) => {
              ListItem() {
                CollectionItemComponent({
                  item: item,
                  onItemClick: (): void => { this.onCollectionItemClick(item); },
                  onRemoveClick: (): void => { this.removeCollection(item); }
                })
              }
            })

            // 加载更多
            if (this.hasMore) {
              ListItem() {
                Row() {
                  if (this.loading) {
                    LoadingProgress()
                      .width(20)
                      .height(20)
                      .margin({ right: 8 })
                  }
                  
                  Text(this.loading ? '加载中...' : '点击加载更多')
                    .fontSize(14)
                    .fontColor('#999999')
                }
                .width('100%')
                .height(50)
                .justifyContent(FlexAlign.Center)
                .alignItems(VerticalAlign.Center)
                .onClick(() => this.loadMore())
              }
            } else if (this.collectionList.length > 0) {
              // 没有更多数据提示
              ListItem() {
                Text('没有更多数据了')
                  .fontSize(14)
                  .fontColor('#CCCCCC')
                  .width('100%')
                  .height(50)
                  .textAlign(TextAlign.Center)
              }
            }
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .onReachEnd(() => this.loadMore())
        }
        .onRefreshing(() => {
          this.onRefresh();
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}

// 收藏项组件 - 简化为只显示题库题目
@Component
struct CollectionItemComponent {
  @Prop item: CollectionItem;
  @State isPressed: boolean = false;
  onItemClick?: () => void;
  onRemoveClick?: () => void;

  build() {
    Column() {
      Row() {
        // 题库题目标签
        Text('题库题目')
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor('#4A90E2')
          .borderRadius(4)
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })

        Blank()

        // 取消收藏按钮
        Text('取消收藏')
          .fontSize(12)
          .fontColor('#FF6B35')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(4)
          .border({ width: 1, color: '#FF6B35' })
          .onClick(() => {
            if (this.onRemoveClick) {
              this.onRemoveClick();
            }
          })
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 标题
      Text(this.item.title || '无标题')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ bottom: 8 })

      // 内容预览
      if (this.item.content) {
        Text(this.item.content)
          .fontSize(14)
          .fontColor('#666666')
          .maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ bottom: 12 })
      }

      // 收藏时间
      Text(`收藏时间：${this.item.createTime || '未知'}`)
        .fontSize(12)
        .fontColor('#999999')
        .width('100%')
    }
    .width('90%')
    .padding(16)
    .backgroundColor(this.isPressed ? '#F0F8FF' : '#FFFFFF')
    .borderRadius(8)
    .margin({ left: 16, right: 16, bottom: 12 })
    .shadow({
      color: '#E0E0E0',
      radius: 4,
      offsetX: 0,
      offsetY: 2
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.isPressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false;
      }
    })
    .onClick(() => {
      if (this.onItemClick) {
        this.onItemClick();
      }
    })
  }
} 