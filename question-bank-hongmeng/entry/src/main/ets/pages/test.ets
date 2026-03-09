import display from '@ohos.display';

// 定义图片尺寸接口
interface ImageSize {
  width: string | number;
  height: string | number;
}

// 定义选项内容项的接口
interface OptionItem {
  index: number;
  type: 'text' | 'image';
  content: string;
  width?: string | '';
  height?: string | '';
}

// 定义选项的接口
interface Options {
  A: OptionItem[];
  B: OptionItem[];
  C: OptionItem[];
  D: OptionItem[];
}

// 定义题目内容项的接口
interface Item {
  index: number;
  type: 'text' | 'image';
  content: string;
  width?: string;
  height?: string;
}

// 题目内容数据
const data: Item[] = [
  {"index":1,"type":"text","content":"15、（2021年上海夏季卷）已知"},
  {"index":2,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-shuxue/1747740703403_77ab2794_e96d0fca.png","width":"177","height":"27"},
  {"index":3,"type":"text","content":"则"},
  {"index":4,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-shuxue/1747740703614_3b7f4c19_1c3eebb8.png","width":"39","height":"25"},
  {"index":5,"type":"text","content":"="},
  {"index":6,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-shuxue/1747740703120_cc322da5_b6ca45cc.png","width":"124","height":"128"}
];

// 答题选项数据
const options: Options = {
  "A":[{"index":1,"type":"text","content":"有机物"},{"index":2,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115356A005.png","width":'',"height":''},{"index":3,"type":"text","content":"E与"},{"index":4,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115400A007.png","width":'',"height":''},{"index":5,"type":"text","content":"金属钠反应"},{"index":6,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115358A006.png","width":'',"height":''},{"index":7,"type":"text","content":"比水与金属钠反应要剧烈"}],
  "B":[{"index":1,"type":"text","content":"有机物D、E、F"},{"index":2,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115352A004.png","width":'',"height":''},{"index":3,"type":"text","content":"可用饱和Na 2 CO 3 溶液鉴别"}],
  "C":[{"index":1,"type":"text","content":"实"},{"index":2,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115405A009.png","width":'',"height":''},{"index":3,"type":"text","content":"验室制"},{"index":4,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115405A008.png","width":'',"height":''},{"index":5,"type":"text","content":"备F时，"},{"index":6,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115345A001.png","width":'',"height":''},{"index":7,"type":"text","content":"浓硫酸主要"},{"index":8,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115347A002.png","width":'',"height":''},{"index":9,"type":"text","content":"起氧化作用"},{"index":10,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115349A003.png","width":'',"height":''}],
  "D":[{"index":1,"type":"text","content":"有机"},{"index":2,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115407A010.png","width":'',"height":''},{"index":3,"type":"text","content":"物C能被新"},{"index":4,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115408A011.png","width":'',"height":''},{"index":5,"type":"text","content":"制碱性氢氧化"},{"index":6,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115409A012.png","width":'',"height":''},{"index":7,"type":"text","content":"铜悬浊液、酸性K"},{"index":8,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/img/20250610115410A013.png","width":'',"height":''},{"index":9,"type":"text","content":"MnO 4 溶液氧化．"}]
};

// 解析数据
const analysis: Item[] = [
  {"index":443,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-huaxue/1747737626035_8858942f_fc828ff3.png","width":"20","height":"52"},{"index":444,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-huaxue/1747737626069_c044d30b_45300a66.png","width":"16","height":"41"},{"index":445,"type":"text","content":"反应进行缓慢；"},{"index":446,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-huaxue/1747737626103_80adc574_9816dee2.png","width":"20","height":"52"},{"index":447,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-huaxue/1747737626134_83cc4cba_ff001d52.png","width":"16","height":"41"},{"index":448,"type":"text","content":"反应是可逆的乙酸乙酷产率较低。"},{"index":449,"type":"text","content":"9.羧酸衍生物"},{"index":450,"type":"text","content":"（1）油脂的组成和结构"},{"index":451,"type":"text","content":"①定义：高级脂肪酸和甘油形成的酯，属于酯类化合物。"},{"index":452,"type":"text","content":"②分类"},{"index":453,"type":"text","content":"a.油：常温下呈液态的油脂，含较多不饱和脂肪酸成分的甘油酯，如花生油、豆油等植物油。"},{"index":454,"type":"text","content":"b.脂肪：常温下呈固态的油脂，含较多饱和脂肪酸成分的甘油酯，如牛油、羊油等动物油。"},{"index":455,"type":"text","content":"③组成和结构"},{"index":456,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-huaxue/1747737626169_3fcfc99f_d04bb761.png","width":"342","height":"127"},{"index":457,"type":"text","content":"（2）油脂的性质"},{"index":458,"type":"text","content":"①油脂的物理性质"},{"index":459,"type":"text","content":"a.油脂一般不溶于水，易溶于有机溶剂，其密度比水小。"},{"index":460,"type":"text","content":"b.天然油脂都是混合物，没有固定的熔、沸点。"},{"index":461,"type":"text","content":"②油脂的水解反应"},{"index":462,"type":"text","content":"A.酸性水解"},{"index":463,"type":"text","content":"a.反应："},{"index":464,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-huaxue/1747737626295_be01d1c2_3282f239.png","width":"387","height":"66"},{"index":465,"type":"text","content":"b.应用：制备高级脂肪酸和甘油。"},{"index":466,"type":"text","content":"B.碱性水解（皂化反应）-"},{"index":467,"type":"text","content":"a.反应"},{"index":468,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-huaxue/1747737626380_f9620e19_758c7f28.png","width":"352","height":"64"},{"index":469,"type":"text","content":"b.应用：制备高级脂肪酸盐和甘油。"},
  {"index":470,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-huaxue/1747737626460_52c58ab6_e0b54111.png","width":"343","height":"84"},{"index":471,"type":"image","content":"https://exam-system-66.oss-cn-guangzhou.aliyuncs.com/txkdlimg-huaxue/1747737627077_3a3625e1_5383d15d.png","width":"516","height":"138"}
];

// 渲染选项内容的函数需要传入组件实例以访问getImageSize方法
@Builder function renderOptionContent(optionItems: OptionItem[], component: ContentView) {
  Flex({ 
    wrap: FlexWrap.Wrap, 
    direction: FlexDirection.Row,
    alignItems: ItemAlign.Start
  }) {
    ForEach(optionItems, (item: OptionItem) => {
      if (item.type === 'text') {
        Text(item.content)
          .fontSize(16)
          .textAlign(TextAlign.Start)
          .padding({ top: 2, bottom: 2, left: 2, right: 2 })
          .flexShrink(1)
          .maxLines(10)
          .textOverflow({ overflow: TextOverflow.Clip })
          .wordBreak(WordBreak.BREAK_ALL)
      } else if (item.type === 'image') {
        Image(item.content)
          .width(component.getImageSize(item.width, item.height).width)
          .height(component.getImageSize(item.width, item.height).height)
          .objectFit(ImageFit.Contain)
          .margin({ top: 2, bottom: 2, left: 2, right: 2 })
          .flexShrink(0)
      }
    })
  }
  .width('100%')
}

// 定义页面布局
@Entry
@Component
struct ContentView {
  @State selectedOption: string = '' // 存储选中的选项
  @State screenWidth: number = 0 // 存储屏幕宽度

  // 获取屏幕宽度
  aboutToAppear() {
    try {
      const displayInfo = display.getDefaultDisplaySync();
      
      // 获取屏幕信息，转化单位为vp
      const screenWidthVp = px2vp(displayInfo.width);
      const screenHeightVp = px2vp(displayInfo.height);
      
      // 获取竖屏宽度（取较小的那个值）
      this.screenWidth = Math.min(screenWidthVp, screenHeightVp);
      
      // 存储屏幕信息到AppStorage
      AppStorage.setOrCreate('screenWidth', screenWidthVp);
      AppStorage.setOrCreate('screenHeight', screenHeightVp);
      AppStorage.setOrCreate('portraitWidth', this.screenWidth);
      
      console.log('屏幕尺寸====', `宽度: ${screenWidthVp}vp, 高度: ${screenHeightVp}vp`);
      console.log('竖屏宽度====', `${this.screenWidth}vp`);
    } catch (error) {
      console.error('获取屏幕信息失败:', error);
      this.screenWidth = 360; // 设置默认宽度（vp）
    }
  }

  // 计算图片显示尺寸的函数
  getImageSize(originalWidth?: string | null, originalHeight?: string | null): ImageSize {
    if (!originalWidth || !originalHeight) {
      return { width: 60, height: 30 }; // 默认尺寸
    }
    
    // 直接使用原始尺寸数值
    const imgWidth = parseInt(originalWidth);
    const imgHeight = parseInt(originalHeight);
    
    // 考虑页面边距，可用宽度大约是竖屏宽度的85%
    const availableWidth = this.screenWidth * 0.85;
    
    if (imgWidth > availableWidth) {
      // 图片宽度超过可用宽度，设置为100%并保持高宽比
      return { 
        width: '100%', 
        height: 'auto'
      };
    } else {
      // 图片宽度未超过，使用原始尺寸
      return { 
        width: imgWidth, 
        height: imgHeight 
      };
    }
  }

  build() {
    Scroll() {
      Column() {
        // 题目内容部分
        Flex({ 
          wrap: FlexWrap.Wrap, 
          direction: FlexDirection.Row,
          alignItems: ItemAlign.Start
        }) {
          ForEach(data, (item: Item) => {
            if (item.type === 'text') {
              Text(item.content)
                .fontSize(16)
                .textAlign(TextAlign.Start)
                .padding({ top: 2, bottom: 2, left: 2, right: 2 })
                .flexShrink(1)
                .maxLines(10)
                .textOverflow({ overflow: TextOverflow.Clip })
                .wordBreak(WordBreak.BREAK_ALL)
            } else if (item.type === 'image') {
              Image(item.content)
                .width(this.getImageSize(item.width, item.height).width)
                .height(this.getImageSize(item.width, item.height).height)
                .objectFit(ImageFit.Contain)
                .margin({ top: 2, bottom: 2, left: 2, right: 2 })
                .flexShrink(0)
            }
          })
        }
        .padding({ top: 20, bottom: 10, left: 15, right: 15 })

        // 答题选项部分
        Column() {
          // 选项A
          Row() {
            Radio({ value: 'A', group: 'optionGroup' })
              .checked(this.selectedOption === 'A')
              .onChange((isChecked: boolean) => {
                if (isChecked) {
                  this.selectedOption = 'A'
                }
              })
              .margin({ right: 12 })
            Text('A. ')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.selectedOption === 'A' ? '#007AFF' : '#333333')
              .margin({ right: 8 })
            Column() {
              renderOptionContent(options.A, this)
            }
            .layoutWeight(1)
          }
          .alignItems(VerticalAlign.Top)
          .width('100%')
          .padding({ top: 15, bottom: 15, left: 15, right: 15 })
          .margin({ bottom: 12 })
          .backgroundColor(this.selectedOption === 'A' ? '#F0F8FF' : '#F8F9FA')
          .borderRadius(12)
          .border({
            width: 2,
            color: this.selectedOption === 'A' ? '#007AFF' : '#E5E5E5'
          })
          .shadow({
            radius: 4,
            color: '#00000010',
            offsetX: 0,
            offsetY: 2
          })
          .onClick(() => {
            this.selectedOption = 'A'
          })

          // 选项B
          Row() {
            Radio({ value: 'B', group: 'optionGroup' })
              .checked(this.selectedOption === 'B')
              .onChange((isChecked: boolean) => {
                if (isChecked) {
                  this.selectedOption = 'B'
                }
              })
              .margin({ right: 12 })
            Text('B. ')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.selectedOption === 'B' ? '#007AFF' : '#333333')
              .margin({ right: 8 })
            Column() {
              renderOptionContent(options.B, this)
            }
            .layoutWeight(1)
          }
          .alignItems(VerticalAlign.Top)
          .width('100%')
          .padding({ top: 15, bottom: 15, left: 15, right: 15 })
          .margin({ bottom: 12 })
          .backgroundColor(this.selectedOption === 'B' ? '#F0F8FF' : '#F8F9FA')
          .borderRadius(12)
          .border({
            width: 2,
            color: this.selectedOption === 'B' ? '#007AFF' : '#E5E5E5'
          })
          .shadow({
            radius: 4,
            color: '#00000010',
            offsetX: 0,
            offsetY: 2
          })
          .onClick(() => {
            this.selectedOption = 'B'
          })

          // 选项C
          Row() {
            Radio({ value: 'C', group: 'optionGroup' })
              .checked(this.selectedOption === 'C')
              .onChange((isChecked: boolean) => {
                if (isChecked) {
                  this.selectedOption = 'C'
                }
              })
              .margin({ right: 12 })
            Text('C. ')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.selectedOption === 'C' ? '#007AFF' : '#333333')
              .margin({ right: 8 })
            Column() {
              renderOptionContent(options.C, this)
            }
            .layoutWeight(1)
          }
          .alignItems(VerticalAlign.Top)
          .width('100%')
          .padding({ top: 15, bottom: 15, left: 15, right: 15 })
          .margin({ bottom: 12 })
          .backgroundColor(this.selectedOption === 'C' ? '#F0F8FF' : '#F8F9FA')
          .borderRadius(12)
          .border({
            width: 2,
            color: this.selectedOption === 'C' ? '#007AFF' : '#E5E5E5'
          })
          .shadow({
            radius: 4,
            color: '#00000010',
            offsetX: 0,
            offsetY: 2
          })
          .onClick(() => {
            this.selectedOption = 'C'
          })

          // 选项D
          Row() {
            Radio({ value: 'D', group: 'optionGroup' })
              .checked(this.selectedOption === 'D')
              .onChange((isChecked: boolean) => {
                if (isChecked) {
                  this.selectedOption = 'D'
                }
              })
              .margin({ right: 12 })
            Text('D. ')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.selectedOption === 'D' ? '#007AFF' : '#333333')
              .margin({ right: 8 })
            Column() {
              renderOptionContent(options.D, this)
            }
            .layoutWeight(1)
          }
          .alignItems(VerticalAlign.Top)
          .width('100%')
          .padding({ top: 15, bottom: 15, left: 15, right: 15 })
          .margin({ bottom: 12 })
          .backgroundColor(this.selectedOption === 'D' ? '#F0F8FF' : '#F8F9FA')
          .borderRadius(12)
          .border({
            width: 2,
            color: this.selectedOption === 'D' ? '#007AFF' : '#E5E5E5'
          })
          .shadow({
            radius: 4,
            color: '#00000010',
            offsetX: 0,
            offsetY: 2
          })
          .onClick(() => {
            this.selectedOption = 'D'
          })
        }
        .padding({ top: 20, bottom: 20, left: 15, right: 15 })

        // 解析部分
        Column() {
          // 解析标题
          Text('解析')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .margin({ bottom: 15 })
            .width('100%')
            .textAlign(TextAlign.Start)

          // 解析内容
          Flex({ 
            wrap: FlexWrap.Wrap, 
            direction: FlexDirection.Row,
            alignItems: ItemAlign.Start
          }) {
            ForEach(analysis, (item: Item) => {
              if (item.type === 'text') {
                Text(item.content)
                  .fontSize(16)
                  .textAlign(TextAlign.Start)
                  .padding({ top: 2, bottom: 2, left: 2, right: 2 })
                  .flexShrink(1)
                  .maxLines(10)
                  .textOverflow({ overflow: TextOverflow.Clip })
                  .wordBreak(WordBreak.BREAK_ALL)
                  .fontColor('#555555')
                             } else if (item.type === 'image') {
                 Image(item.content)
                   .width(this.getImageSize(item.width, item.height).width)
                   .height(this.getImageSize(item.width, item.height).height)
                   .objectFit(ImageFit.Contain)
                   .margin({ top: 2, bottom: 2, left: 2, right: 2 })
                   .flexShrink(0)
               }
            })
          }
          .width('100%')
        }
        .width('100%')
        .padding({ top: 25, bottom: 20, left: 15, right: 15 })
        .margin({ top: 20 })
        .backgroundColor('#FAFBFC')
        .borderRadius(12)
        .border({
          width: 1,
          color: '#E8E9EA'
        })
      }
      .backgroundColor('#FFFFFF')
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }
}