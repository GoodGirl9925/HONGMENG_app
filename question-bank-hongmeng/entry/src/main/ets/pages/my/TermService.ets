import { Navbar } from '../navbar';
import { RequestAxios } from '../../http/axios';

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

@Entry
@Component
struct TermService {
  @State content: string = ''

  aboutToAppear() {
    this.getServiceTermContent()
  }

  async getServiceTermContent() {
    const res = await RequestAxios.post<ApiResponse<string>>('/getServiceTerm')
    if (res) {
      this.content = res.data
    }
  }

  build() {
    Stack() {
      Navbar({ title: '服务条款', bColor: '#53A5FF', textColor: '#ffffff' })
      Column() {
        Blank()
          .width('100%')
          .height(56)
        RichText(this.content)
          .padding(20)
      }
    }
  }
}