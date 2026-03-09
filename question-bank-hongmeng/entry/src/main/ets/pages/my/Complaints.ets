import { Navbar } from '../navbar';
import { RequestAxios } from '../../http/axios';
import router from '@ohos.router';

// 定义API响应接口
interface ApiResponse<T> {
  data: T;
  code: number;
  message: string;
}

interface suggestParams {
  suggestType: number;
  suggestTitle: string;
  suggestContent: string;

}

@Entry
@Component
struct Complaints {
  @State content: string = '';
  @State title: string = '';

  // 提交建议
  async submitSuggestion() {
    try {

      const params: suggestParams = {
        suggestTitle: this.title,
        suggestContent: this.content,
        suggestType: 2
      }

      const response = await RequestAxios.post<ApiResponse<string>>('/service/suggest', params);

      if (response.code === 200) {
        AlertDialog.show({
          title: '提示',
          message: '提交成功',
          confirm: {
            value: '确定',
            action: () => {
              // 清空输入
              this.title = '';
              this.content = '';
              router.back()
            }
          }
        });
      } else {
        AlertDialog.show({
          title: '提示',
          message: response.message || '提交失败',
          confirm: {
            value: '确定',
            action: () => {
              console.info('用户点击确定');
            }
          }
        });
      }
    } catch (error) {
      console.error('提交建议失败:', error);
      AlertDialog.show({
        title: '提示',
        message: '网络错误，请稍后重试',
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
    Stack() {
      Navbar({ title: '投诉与建议', bColor: '#5CAEFF', textColor: '#ffffff' })
      Column() {
        Blank()
          .width('100%')
          .height(70)

        TextInput({ placeholder: '请输入标题', text: this.title })
          .height(50)
          .width('90%')
          .margin({ bottom: 20 })
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.title = value;
          })

        TextArea({ placeholder: '请输入您的评价内容', text: this.content })
          .height(200)
          .width('90%')
          .margin({ bottom: 20 })
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.content = value;
          })

        Button('提交')
          .width('90%')
          .height(50)
          .linearGradient({
            angle: 90,
            colors: [
              ['#5CAEFF', 0.2],
              ['#2979FF', 1.0]
            ]
          })
          .fontColor(Color.White)
          .onClick(() => {
            if (this.title.trim() === '') {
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
            if (this.content.trim() === '') {
              AlertDialog.show({
                title: '提示',
                message: '评价内容不能为空',
                confirm: {
                  value: '确定',
                  action: () => {
                    console.info('用户点击确定');
                  }
                }
              });
              return;
            }

            this.submitSuggestion();
          })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')
    }
  }
}