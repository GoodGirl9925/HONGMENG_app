import router from '@ohos.router';
import { Navbar } from './navbar';
import { RequestAxios } from '../http/axios';
import { webview } from "@kit.ArkWeb";

// 定义路由参数接口
interface RouteParams {
  subjectId?: number;
  chapterId?: number;
}

// 定义分页数据接口
interface PageData<T> {
  records: Array<T>;
  total: number;
  size: number;
  current: number;
  pages: number;
}

// 定义请求参数接口
interface RequestParams {
  subjectId: number;
  chapterId: number;
  currentPage: number;
  pageSize: number;
}

// 定义API响应接口
interface ApiResponse<T> {
  code: number;
  msg: string;
  data: T;
}

interface PointsItem {
  id: number;
  sectionId: number;
  content: string;
  displayOrder: number;
  createdAt: string;
  updatedAt: string;
}

// 定义学科分类接口
interface PointsParams {
  subjectId: number,
  chapterId: number,
  currentPage: number,
  pageSize: number
}

@Entry
@Component
struct KnowDetail {
  controller: webview.WebviewController = new webview.WebviewController();
  @State subjectId: number = 0;
  @State chapterId: number = 0;
  @State pageData: PageData<PointsItem> = {
    records: [],
    total: 0,
    size: 10,
    current: 1,
    pages: 0
  }

  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as RouteParams;
    if (params.subjectId) {
      this.subjectId = params.subjectId
    }
    if (params.chapterId) {
      this.chapterId = params.chapterId
    }
    // 获取知识点列表数据
    this.getPointsList()
  }

  // 获取知识点列表
  async getPointsList() {
    try {
      const params: RequestParams = {
        subjectId: this.subjectId,
        chapterId: this.chapterId,
        currentPage: this.pageData.current,
        pageSize: this.pageData.size
      }
      const res = await RequestAxios.post<ApiResponse<PageData<PointsItem>>>('/service/points/list', params)
      if (res) {
        this.pageData = res.data
      }
    } catch (error) {
      console.error('获取知识点列表失败:', error)
    }
  }

  @State htmlStr: string = ''
  @State richStrHead: string = '<head><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>'
  mode: WebLayoutMode = WebLayoutMode.FIT_CONTENT;

  build() {
    Stack() {
      Navbar({ title: '章节详情', bColor: '#7EABFA', textColor: '#ffffff' })
      Column() {
        Blank()
          .width('100%')
          .height(60)
        // 显示知识点列表
        List() {
          ForEach(this.pageData.records, (item: PointsItem) => {
            ListItem() {
              // 答案解析内容
              Web({ src: '', controller: this.controller })
                .key(`analysis-${item.id}`)
                .onControllerAttached(() => {
                  this.controller.loadData(this.richStrHead + item.content, "text/html", "UTF-8", " ", " ")
                })
                .width('100%')
                .layoutMode(this.mode)
                .zoomAccess(false)
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
    }
  }
}