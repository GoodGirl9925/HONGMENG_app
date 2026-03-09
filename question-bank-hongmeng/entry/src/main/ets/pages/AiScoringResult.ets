import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { JSON } from '@kit.ArkTS';

// 定义接收参数的接口
interface AiScoringParams {
  questionData: string; // 题目数据
  aiResponse: string; // AI分析结果
  scoringDate?: string; // 评分日期
}

// 定义分析结果接口
interface AnalysisSection {
  title: string;
  content: string;
  icon: string;
  color: string;
}

// 定义配置接口
interface SectionConfig {
  title: string;
  icon: string;
  color: string;
  keywords: string[];
}

@Entry
@Component
struct AiScoringResult {
  // 接收的参数
  @State params: AiScoringParams = {
    questionData: '',
    aiResponse: '',
    scoringDate: ''
  };
  
  // 页面状态
  @State isLoading: boolean = false;
  @State expandedSections: boolean[] = []; // 控制各部分的展开状态
  @State analysisData: AnalysisSection[] = []; // 解析后的分析数据

  aboutToAppear() {
    // 获取路由参数
    const routeParams = router.getParams() as Record<string, Object>;
    if (routeParams) {
      this.params = {
        questionData: (routeParams.questionData as string) || '',
        aiResponse: (routeParams.aiResponse as string) || '',
        scoringDate: (routeParams.scoringDate as string) || new Date().toLocaleDateString()
      };
      
      console.info('接收到AI评分参数:', this.params);
      this.parseAnalysisData();
    }
  }

  // 解析AI分析数据
  parseAnalysisData() {
    const analysisText = this.params.aiResponse;
    
    // 预设的分析部分配置
    const sectionConfigs: SectionConfig[] = [
      { title: '题目考点分析', icon: '📋', color: '#4080FF', keywords: ['考点', '知识点', '考查'] },
      { title: '正确答案解析', icon: '✅', color: '#50C878', keywords: ['正确答案', '标准答案', '解析'] },
      { title: '错误原因分析', icon: '❌', color: '#FF6B6B', keywords: ['错误', '问题', '原因'] },
      { title: '解题思路指导', icon: '💡', color: '#FFA500', keywords: ['思路', '方法', '步骤'] },
      { title: '学习建议', icon: '📚', color: '#9370DB', keywords: ['建议', '提升', '学习'] }
    ];

    this.analysisData = [];
    this.expandedSections = [];

    // 尝试解析AI回复中的不同部分
    sectionConfigs.forEach((config, index) => {
      let content = '';
      
      // 通过关键词匹配提取相关内容
      const lines = analysisText.split('\n');
      let isInSection = false;
      let sectionLines: string[] = [];
      
      for (const line of lines) {
        const trimmedLine = line.trim();
        
        // 检查是否是当前section的开始
        if (config.keywords.some(keyword => trimmedLine.includes(keyword))) {
          if (trimmedLine.includes('：') || trimmedLine.includes(':') || 
              trimmedLine.match(/^\d+\./) || trimmedLine.includes('##')) {
            isInSection = true;
            sectionLines = [trimmedLine];
            continue;
          }
        }
        
        // 如果在当前section中，继续收集内容
        if (isInSection) {
          if (trimmedLine === '' || 
              sectionConfigs.some(otherConfig => 
                otherConfig !== config && 
                otherConfig.keywords.some(keyword => trimmedLine.includes(keyword))
              )) {
            // 遇到空行或其他section的关键词，结束当前section
            isInSection = false;
          } else {
            sectionLines.push(trimmedLine);
          }
        }
      }
      
      content = sectionLines.join('\n').trim();
      
      // 如果没有找到特定内容，使用整体回复的一部分
      if (!content) {
        const startIndex = Math.floor(index * analysisText.length / sectionConfigs.length);
        const endIndex = Math.floor((index + 1) * analysisText.length / sectionConfigs.length);
        content = analysisText.substring(startIndex, endIndex).trim();
      }
      
      if (content) {
        this.analysisData.push({
          title: config.title,
          content: content,
          icon: config.icon,
          color: config.color
        });
        this.expandedSections.push(index === 0); // 默认展开第一个部分
      }
    });

    // 如果解析失败，直接显示完整回复
    if (this.analysisData.length === 0) {
      this.analysisData.push({
        title: 'AI分析结果',
        content: analysisText,
        icon: '🤖',
        color: '#4080FF'
      });
      this.expandedSections.push(true);
    }
  }

  // 切换部分展开状态
  toggleSection(index: number) {
    this.expandedSections[index] = !this.expandedSections[index];
  }



  // 分享评分结果
  shareResult() {
    promptAction.showToast({
      message: '🔗 评分结果分享链接已生成',
      duration: 2000
    });
  }

  // 返回上一页
  goBack() {
    router.back();
  }

  // 重新评分
  reScore() {
    // 返回到AI聊天页面重新评分
    router.pushUrl({
      url: 'pages/chatAi',
      params: {
        questionData: this.params.questionData
      }
    }).then(() => {
      promptAction.showToast({
        message: '🔄 返回AI助手重新评分',
        duration: 2000
      });
    }).catch((error: Error) => {
      console.error('跳转失败:', error);
      promptAction.showToast({
        message: '跳转失败，请重试',
        duration: 2000
      });
    });
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#f5f5f5')

      // 背景图（仅在顶部显示）
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height(600)
        .position({ x: 0, y: 0 })

      Column() {
        // 顶部导航栏
        Row() {
          // 返回按钮
          Image($rawfile('left_icon.png'))
            .width(14)
            .height(14)
            .fillColor('#FFFFFF')
            .onClick(() => this.goBack())

          // 标题
          Text('AI评分结果')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')

          // 分享按钮
          Image($rawfile('right2@2x.png'))
            .width(14)
            .height(14)
            .fillColor('#FFFFFF')
            .onClick(() => this.shareResult())
        }
        .width('90%')
        .height(50)
        .backgroundColor('transparent')
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

        // 主要内容区域
        Scroll() {
          Column({ space: 16 }) {
            // AI评分头部信息卡片
            Column() {
              Row() {
                Column() {
                  Row() {
                    Text('🤖')
                      .fontSize(24)
                      .margin({ right: 12 })
                    
                    Column() {
                      Text('AI智能批改')
                        .fontSize(18)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                        .margin({ bottom: 4 })
                      
                      Text(`评分时间：${this.params.scoringDate}`)
                        .fontSize(12)
                        .fontColor('#666666')
                    }
                    .alignItems(HorizontalAlign.Start)
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)
                }
                .layoutWeight(1)

                // 操作按钮
                Row({ space: 8 }) {
                  Button() {
                    Text('重新评分')
                      .fontSize(12)
                      .fontColor('#FFFFFF')
                  }
                  .height(32)
                  .backgroundColor('#4080FF')
                  .borderRadius(16)
                  .padding({ left: 12, right: 12 })
                  .onClick(() => this.reScore())
                }
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 20, bottom: 20 })
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.1)',
              offsetX: 0,
              offsetY: 2
            })

            // 题目信息卡片（如果有题目数据）
            if (this.params.questionData) {
              Column() {
                Row() {
                  Text('📝')
                    .fontSize(16)
                    .margin({ right: 8 })
                  
                  Text('题目信息')
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#333333')
                }
                .width('100%')
                .margin({ bottom: 12 })

                Text(this.params.questionData)
                  .fontSize(14)
                  .fontColor('#666666')
                  .lineHeight(20)
                  .width('100%')
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 16, bottom: 16 })
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
              .shadow({
                radius: 8,
                color: 'rgba(0, 0, 0, 0.1)',
                offsetX: 0,
                offsetY: 2
              })
            }

            // AI分析结果展示
            ForEach(this.analysisData, (section: AnalysisSection, index: number) => {
              Column() {
                // 部分标题（可点击展开/收起）
                Row() {
                  Row() {
                    Text(section.icon)
                      .fontSize(16)
                      .margin({ right: 8 })
                    
                    Text(section.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')
                  }
                  .layoutWeight(1)

                  // 展开/收起图标
                  Text(this.expandedSections[index] ? '▼' : '▶')
                    .fontSize(12)
                    .fontColor('#999999')
                    .animation({
                      duration: 200,
                      curve: Curve.EaseInOut
                    })
                }
                .width('100%')
                .height(48)
                .alignItems(VerticalAlign.Center)
                .onClick(() => this.toggleSection(index))

                // 部分内容（条件显示）
                if (this.expandedSections[index]) {
                  Column() {
                    Divider()
                      .width('100%')
                      .height(1)
                      .color('#F0F0F0')
                      .margin({ bottom: 12 })

                    Text(section.content)
                      .fontSize(14)
                      .fontColor('#333333')
                      .lineHeight(22)
                      .width('100%')
                  }
                  .width('100%')
                  .animation({
                    duration: 300,
                    curve: Curve.EaseInOut
                  })
                }
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 12, bottom: 12 })
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
              .border({ 
                width: 2, 
                color: this.expandedSections[index] ? section.color : '#F0F0F0' 
              })
              .shadow({
                radius: this.expandedSections[index] ? 12 : 6,
                color: this.expandedSections[index] ? 
                  `rgba(${this.hexToRgb(section.color)}, 0.2)` : 'rgba(0, 0, 0, 0.1)',
                offsetX: 0,
                offsetY: 2
              })
              .animation({
                duration: 200,
                curve: Curve.EaseInOut
              })
            })

            // 底部操作区域
            Column({ space: 12 }) {
              Row({ space: 12 }) {
                Button() {
                  Row() {
                    Text('💡')
                      .fontSize(16)
                      .margin({ right: 6 })
                    Text('继续学习')
                      .fontSize(14)
                      .fontColor('#FFFFFF')
                  }
                }
                .layoutWeight(1)
                .height(44)
                .backgroundColor('linear-gradient(90deg, #4080FF 0%, #2F77FB 100%)')
                .borderRadius(22)
                .onClick(() => {
                  router.back();
                  promptAction.showToast({
                    message: '💪 继续加油学习！',
                    duration: 2000
                  });
                })

                Button() {
                  Row() {
                    Text('🔄')
                      .fontSize(16)
                      .margin({ right: 6 })
                    Text('重新评分')
                      .fontSize(14)
                      .fontColor('#4080FF')
                  }
                }
                .layoutWeight(1)
                .height(44)
                .backgroundColor('#FFFFFF')
                .borderRadius(22)
                .border({ width: 1, color: '#4080FF' })
                .onClick(() => this.reScore())
              }
              .width('100%')

              Text('💡 提示：定期复习AI的分析建议，有助于提升解题能力')
                .fontSize(12)
                .fontColor('#999999')
                .textAlign(TextAlign.Center)
                .width('100%')
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 16, bottom: 16 })
            .backgroundColor('#F8F9FA')
            .borderRadius(16)

          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16, bottom: 32 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  // 辅助方法：将十六进制颜色转换为RGB
  hexToRgb(hex: string): string {
    const result = /^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i.exec(hex);
    if (result) {
      const r = parseInt(result[1], 16);
      const g = parseInt(result[2], 16);
      const b = parseInt(result[3], 16);
      return `${r}, ${g}, ${b}`;
    }
    return '64, 128, 255'; // 默认蓝色
  }
}