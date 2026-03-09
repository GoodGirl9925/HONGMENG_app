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
struct PrivacyPolicy {
  @State content: string = ''

  aboutToAppear() {
    this.getPrivacyContent()
  }

  async getPrivacyContent() {
    const res = await RequestAxios.post<ApiResponse<string>>('/getPrivate')
    if (res) {
      this.content = res.data
    }
  }

  build() {
    Stack() {
      Navbar({ title: '隐私政策', bColor: '#5CAEFF', textColor: '#ffffff' })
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