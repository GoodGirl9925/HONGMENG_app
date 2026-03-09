// AI聊天界面
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import inputMethod from '@ohos.inputMethod';
import http from '@ohos.net.http';
import preferences from '@ohos.data.preferences';
import { BusinessError } from '@ohos.base';

// 定义API配置接口
interface ApiConfig {
  baseUrl: string;
  botId: string;
  timeout: number;
  maxRetries: number;
  pollInterval: number;
}

// Coze API 配置
const API_CONFIG: ApiConfig = {
  baseUrl: 'https://api.coze.cn',  // Coze API地址
  botId: '7514939571579502629',  // Coze机器人ID
  timeout: 180000,  // 180秒超时
  maxRetries: 15,  // 最大重试次数
  pollInterval: 5000  // 轮询间隔（毫秒）
};

// API密钥配置
const API_KEY: string = 'pat_1r06zHiMhmSSyQBSrRMBX2T6FxW3M6y0WE2VhELhYVhrxvfAidTWme6UDE1B2A8L';

// 定义消息类型接口
interface ChatMessage {
  id: string;
  content: string;
  isUser: boolean; // true为用户消息，false为AI消息
  timestamp: number;
}

// 定义API消息格式
interface ApiMessage {
  role: string;
  content: string;
  content_type: string;
  type: string;
}

// 定义Coze API响应数据接口
interface CozeApiResponseData {
  conversation_id: string;
  id: string;
  status?: string;
}

// 定义API响应接口
interface CozeApiResponse {
  code: number;
  msg: string;
  data: CozeApiResponseData;
}

// 定义聊天状态数据接口
interface ChatStatusData {
  status: string;
}

// 定义聊天状态响应接口
interface ChatStatusResponse {
  code: number;
  msg: string;
  data: ChatStatusData;
}

// 定义消息项接口
interface MessageItem {
  type: string;
  content: string;
}

// 定义消息列表响应接口
interface MessageListResponse {
  code: number;
  msg: string;
  data: Array<MessageItem>;
}

// 定义学科接口
interface Subject {
  id: string;
  name: string;
  icon: string;
}

// 定义知识点接口
interface KnowledgePoint {
  id: string;
  name: string;
  subjectId: string;
  level: number;
  parentId?: string;
}

// 定义知识溯源接口
interface KnowledgeSource {
  id: string;
  type: string; // 教材、习题、解析
  title: string;
  chapter: string;
  page?: number;
}

// 定义AI回答增强接口
interface EnhancedAiResponse {
  content: string;
  subject: Subject;
  knowledgePoints: KnowledgePoint[];
  sources: KnowledgeSource[];
  confidence: number;
}

// 定义错误响应接口
interface ErrorResponse {
  status?: number;
}

interface ErrorWithResponse {
  response?: ErrorResponse;
}

interface ErrorWithMessage {
  message?: string;
}

// 定义聊天请求数据接口
interface ChatRequestData {
  bot_id: string;
  user_id: string;
  additional_messages: ApiMessage[];
  stream: boolean;
}

// 定义后端API接口地址接口
interface BackendAPI {
  AI_ASK: string;
  SUBJECT_DETECT: string;
  KNOWLEDGE_POINTS: string;
  KNOWLEDGE_DETAIL: string;
  KNOWLEDGE_SOURCES: string;
}

// 后端API接口地址
const BACKEND_API: BackendAPI = {
  AI_ASK: '/api/ai/ask',
  SUBJECT_DETECT: '/api/ai/subject-detect',
  KNOWLEDGE_POINTS: '/api/knowledge/points',
  KNOWLEDGE_DETAIL: '/api/knowledge/detail',
  KNOWLEDGE_SOURCES: '/api/knowledge/sources'
};

// 定义增强AI请求数据接口
interface EnhancedAIRequestData {
  content: string;
  subjectId: string | undefined;
  userId: string;
}

// 定义后端响应接口
interface BackendResponse {
  code?: number;
  msg?: string;
  data?: object | string | number | boolean;
}

@Entry
@Component
struct ChatAi {
  // 消息列表状态
  @State messages: ChatMessage[] = [];
  @State inputText: string = '';
  @State isLoading: boolean = false; // AI回复加载状态
  @State questionData: string = ''; // 接收的题目数据
  @State showScoreButton: boolean = false; // 是否显示评分按钮
  @State isAiScoring: boolean = false; // 是否正在AI评分
  
  // 新增状态
  @State selectedSubject: Subject | null = null; // 选中的学科
  @State subjects: Subject[] = []; // 学科列表
  @State showSubjectSelector: boolean = false; // 是否显示学科选择器
  @State knowledgePoints: KnowledgePoint[] = []; // 知识点列表
  @State knowledgeSources: KnowledgeSource[] = []; // 知识溯源
  @State showKnowledgePanel: boolean = false; // 是否显示知识点面板
  
  // 滚动控制器
  private scroller: Scroller = new Scroller();

  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as Record<string, Object>;
    if (params && params.questionData) {
      this.questionData = params.questionData as string;
      this.showScoreButton = true;
      console.info('接收到题目数据:', this.questionData);
    }
    
    // 初始化学科列表
    this.initSubjects();
    
    // 添加欢迎消息
    this.addWelcomeMessage();
  }
  
  // 初始化学科列表
  initSubjects() {
    // 模拟学科数据，实际应从后端API获取
    this.subjects = [
      { id: '1', name: '数学', icon: '📐' },
      { id: '2', name: '语文', icon: '📚' },
      { id: '3', name: '英语', icon: '🌍' },
      { id: '4', name: '物理', icon: '⚡' },
      { id: '5', name: '化学', icon: '🧪' },
      { id: '6', name: '生物', icon: '🌱' }
    ];
  }

  // 获取用户ID
  private async getUserId(): Promise<string> {
    try {
      // 这里可以从本地存储或全局状态获取用户ID
      // 暂时使用设备ID或生成随机ID
      const deviceId = Math.random().toString(36).substr(2, 9);
      return `harmony_user_${deviceId}`;
    } catch (error) {
      console.error('获取用户ID失败:', error);
      return 'anonymous_user';
    }
  }




  // 添加欢迎消息
  addWelcomeMessage() {
    const welcomeMessage: ChatMessage = {
      id: this.generateMessageId(),
      content: '您好！我是由Coze驱动的智能学习助手，可以为您提供：\n\n📚 学科知识答疑\n💡 学习方法指导\n📝 作业问题解答\n🎯 考试技巧分享\n\n请随时向我提问，我会尽力为您提供专业的帮助！',
      isUser: false,
      timestamp: Date.now()
    };
    this.messages.push(welcomeMessage);
  }

  // 生成消息ID
  generateMessageId(): string {
    return Date.now().toString() + Math.random().toString(36).substr(2, 9);
  }

  // AI评分此题
  aiScoreQuestion() {
    if (!this.questionData) {
      promptAction.showToast({
        message: '暂无题目数据',
        duration: 2000
      });
      return;
    }

    // 构建AI评分请求（发送给AI的完整请求）
    const scorePrompt = `请对以下错题进行详细分析和评分：

${this.questionData}

请从以下几个方面进行分析：
1. 题目考点分析
2. 正确答案解析
3. 学生答案错误原因分析
4. 解题思路指导
5. 给出学习建议

请提供专业、详细的分析和指导。`;

    // 添加简化的用户消息（不显示题目数据，只显示评分请求）
    const userMessage: ChatMessage = {
      id: this.generateMessageId(),
      content: '🎯 请AI评分此题并提供详细分析',
      isUser: true,
      timestamp: Date.now()
    };
    this.messages.push(userMessage);

    this.isLoading = true;
    this.isAiScoring = true; // 标记正在AI评分
    this.showScoreButton = false; // 评分后隐藏按钮

    // 隐藏键盘
    this.hideKeyboard();

    // 滚动到底部
    setTimeout(() => {
      this.scrollToBottom();
    }, 100);

    // 调用AI API进行评分（发送完整的题目数据给AI）
    this.callAiResponse(scorePrompt);
  }

  // 发送消息
  sendMessage() {
    if (this.inputText.trim() === '') {
      promptAction.showToast({
        message: '请输入消息内容',
        duration: 2000
      });
      return;
    }

    // 添加用户消息
    const userMessage: ChatMessage = {
      id: this.generateMessageId(),
      content: this.inputText.trim(),
      isUser: true,
      timestamp: Date.now()
    };
    this.messages.push(userMessage);

    const userInput = this.inputText.trim();
    this.inputText = '';
    this.isLoading = true;

    // 隐藏键盘
    this.hideKeyboard();

    // 滚动到底部以显示最新消息
    setTimeout(() => {
      this.scrollToBottom();
    }, 100);

    // 检测学科
    this.detectSubject(userInput);
    
    // 调用增强的AI API
    this.callAiResponse(userInput);
  }
  
  // 检测学科
  async detectSubject(userInput: string) {
    try {
      // 模拟学科检测，实际应调用后端API
      // const response = await this.requestBackend(BACKEND_API.SUBJECT_DETECT, { content: userInput });
      // this.selectedSubject = response.subject;
      
      // 模拟学科检测结果
      setTimeout(() => {
        // 简单的学科检测逻辑
        if (userInput.includes('数学') || userInput.includes('几何') || userInput.includes('代数') || userInput.includes('函数')) {
          this.selectedSubject = this.subjects.find(s => s.id === '1') || null;
        } else if (userInput.includes('语文') || userInput.includes('作文') || userInput.includes('阅读')) {
          this.selectedSubject = this.subjects.find(s => s.id === '2') || null;
        } else if (userInput.includes('英语') || userInput.includes('单词') || userInput.includes('语法')) {
          this.selectedSubject = this.subjects.find(s => s.id === '3') || null;
        } else if (userInput.includes('物理') || userInput.includes('力学') || userInput.includes('电学')) {
          this.selectedSubject = this.subjects.find(s => s.id === '4') || null;
        } else if (userInput.includes('化学') || userInput.includes('元素') || userInput.includes('反应')) {
          this.selectedSubject = this.subjects.find(s => s.id === '5') || null;
        } else if (userInput.includes('生物') || userInput.includes('细胞') || userInput.includes('进化')) {
          this.selectedSubject = this.subjects.find(s => s.id === '6') || null;
        }
        
        if (this.selectedSubject) {
          console.log('检测到学科:', this.selectedSubject.name);
          // 加载相关知识点
          this.loadKnowledgePoints(this.selectedSubject.id);
        }
      }, 500);
    } catch (error) {
      console.error('学科检测失败:', error);
    }
  }
  
  // 加载知识点
  async loadKnowledgePoints(subjectId: string) {
    try {
      // 模拟知识点数据，实际应从后端API获取
      // const response = await this.requestBackend(BACKEND_API.KNOWLEDGE_POINTS, { subjectId });
      // this.knowledgePoints = response.points;
      
      // 模拟知识点数据
      setTimeout(() => {
        if (subjectId === '1') { // 数学
          this.knowledgePoints = [
            { id: '101', name: '函数', subjectId: '1', level: 1 },
            { id: '102', name: '三角函数', subjectId: '1', level: 2, parentId: '101' },
            { id: '103', name: '几何', subjectId: '1', level: 1 },
            { id: '104', name: '代数', subjectId: '1', level: 1 }
          ];
        } else if (subjectId === '2') { // 语文
          this.knowledgePoints = [
            { id: '201', name: '阅读理解', subjectId: '2', level: 1 },
            { id: '202', name: '作文写作', subjectId: '2', level: 1 },
            { id: '203', name: '古诗文', subjectId: '2', level: 1 }
          ];
        } else {
          this.knowledgePoints = [];
        }
        
        console.log('加载知识点:', this.knowledgePoints.length);
      }, 300);
    } catch (error) {
      console.error('加载知识点失败:', error);
    }
  }

  // 发送消息到Coze AI API
  private async sendMessageToAI(userInput: string): Promise<string> {
    try {
      const userId = await this.getUserId();
      
      // 构建消息历史，包含当前对话的上下文
      const messages: ApiMessage[] = [];
      
      // 添加历史消息（最近几条，避免超出API限制）
      const recentMessages = this.messages.slice(-6); // 最近6条消息
      for (const msg of recentMessages) {
        messages.push({
          role: msg.isUser ? 'user' : 'assistant',
          content: msg.content,
          content_type: 'text',
          type: msg.isUser ? 'question' : 'answer'
        });
      }

      // 添加当前用户输入
      messages.push({
        role: 'user',
        content: userInput,
        content_type: 'text',
        type: 'question'
      });

      console.log('发送AI请求，用户ID:', userId);

      // 构建请求数据
      const requestData: ChatRequestData = {
        bot_id: API_CONFIG.botId,
        user_id: userId,
        additional_messages: messages,
        stream: false
      };

      // 创建HTTP请求
      const httpRequest = http.createHttp();
      
      // 发送POST请求到Coze API
      const response = await httpRequest.request(`${API_CONFIG.baseUrl}/v3/chat`, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${API_KEY}`
        },
        extraData: JSON.stringify(requestData),
        expectDataType: http.HttpDataType.STRING,
        usingCache: false,
        priority: 1,
        connectTimeout: API_CONFIG.timeout,
        readTimeout: API_CONFIG.timeout
      });

      // 销毁HTTP请求对象
      httpRequest.destroy();

      if (response.responseCode === 200) {
        const responseData = JSON.parse(response.result as string) as CozeApiResponse;
        if (responseData.code === 0 && responseData.data) {
          // 开始轮询获取回复
          const content = await this.pollForResponse(responseData.data.conversation_id, responseData.data.id);
          return content || '抱歉，我暂时无法回复您的问题，请稍后再试。';
        } else {
          throw new Error(`API请求失败: ${responseData.msg || '未知错误'}`);
        }
      } else {
        throw new Error(`HTTP请求失败: ${response.responseCode}`);
      }
    } catch (error) {
      console.error('AI API调用失败:', error);
      return this.handleApiError(error);
    }
  }

  // 轮询获取回复
  private async pollForResponse(conversationId: string, chatId: string): Promise<string | null> {
    let retryCount = 0;
    
    while (retryCount < API_CONFIG.maxRetries) {
      try {
        const isCompleted = await this.checkChatStatus(conversationId, chatId);
        
        if (isCompleted) {
          const content = await this.getChatMessages(conversationId, chatId);
          if (content) {
            return content;
          }
        }
        
        // 等待一段时间后重试
        await new Promise<void>(resolve => setTimeout(resolve, API_CONFIG.pollInterval));
        retryCount++;
        
      } catch (error) {
        console.error(`轮询失败 (${retryCount + 1}/${API_CONFIG.maxRetries}):`, error);
        retryCount++;
        await new Promise<void>(resolve => setTimeout(resolve, API_CONFIG.pollInterval));
      }
    }
    
    throw new Error('AI回复超时，请稍后再试');
  }

  // 检查对话状态
  private async checkChatStatus(conversationId: string, chatId: string): Promise<boolean> {
    try {
      // 创建HTTP请求
      const httpRequest = http.createHttp();
      
      // 发送GET请求检查状态
      const response = await httpRequest.request(
        `${API_CONFIG.baseUrl}/v3/chat/retrieve?conversation_id=${conversationId}&chat_id=${chatId}`, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${API_KEY}`
        },
        expectDataType: http.HttpDataType.STRING,
        usingCache: false,
        connectTimeout: API_CONFIG.timeout,
        readTimeout: API_CONFIG.timeout
      });

      // 销毁HTTP请求对象
      httpRequest.destroy();

      if (response.responseCode === 200) {
        const responseData = JSON.parse(response.result as string) as ChatStatusResponse;
        return responseData.code === 0 && responseData.data?.status === 'completed';
      }
      
      return false;
    } catch (error) {
      console.error('检查聊天状态失败:', error);
      return false;
    }
  }

  // 获取对话消息
  private async getChatMessages(conversationId: string, chatId: string): Promise<string | null> {
    try {
      // 创建HTTP请求
      const httpRequest = http.createHttp();
      
      // 发送GET请求获取消息
      const response = await httpRequest.request(
        `${API_CONFIG.baseUrl}/v3/chat/message/list?conversation_id=${conversationId}&chat_id=${chatId}`, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${API_KEY}`
        },
        expectDataType: http.HttpDataType.STRING,
        usingCache: false,
        connectTimeout: API_CONFIG.timeout,
        readTimeout: API_CONFIG.timeout
      });

      // 销毁HTTP请求对象
      httpRequest.destroy();

      if (response.responseCode === 200) {
        const responseData = JSON.parse(response.result as string) as MessageListResponse;
        if (responseData.code === 0 && responseData.data) {
          const answerMessages = responseData.data.filter(msg => msg.type === 'answer');
          const contents = answerMessages.map(msg => msg.content);
          return contents.join('\n');
        }
      }
      
      return null;
    } catch (error) {
      console.error('获取聊天消息失败:', error);
      return null;
    }
  }

  // 错误处理
  private handleApiError(error: Error | object): string {
    let errorMessage = '抱歉，AI服务暂时不可用，请稍后再试';
    
    // 尝试访问response属性
    try {
      const errorWithResponse = error as ErrorWithResponse;
      if (errorWithResponse.response && errorWithResponse.response.status) {
        const status = errorWithResponse.response.status;
        switch (status) {
          case 401:
            errorMessage = 'AI服务认证失败，请联系管理员';
            break;
          case 429:
            errorMessage = '请求太频繁，请稍后再试';
            break;
          case 500:
            errorMessage = 'AI服务器内部错误，请稍后再试';
            break;
          default:
            errorMessage = `AI服务请求失败 (${status})`;
        }
        return errorMessage;
      }
    } catch (e) {
      // 忽略类型转换错误，继续尝试其他方式
    }
    
    // 尝试访问message属性
    try {
      const errorWithMessage = error as ErrorWithMessage;
      if (errorWithMessage.message) {
        if (errorWithMessage.message.includes('timeout')) {
          errorMessage = 'AI服务响应超时，请重试';
        } else if (errorWithMessage.message.includes('network')) {
          errorMessage = '网络连接错误，请检查网络后重试';
        } else {
          errorMessage = errorWithMessage.message;
        }
      }
    } catch (e) {
      // 忽略类型转换错误，使用默认错误消息
    }
    
    return errorMessage;
  }

  // 后端API请求方法
  private async requestBackend(endpoint: string, data: object): Promise<BackendResponse> {
    try {
      const httpRequest = http.createHttp();

      const response = await httpRequest.request(`http://localhost:8080${endpoint}`, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json'
        },
        extraData: JSON.stringify(data),
        expectDataType: http.HttpDataType.STRING,
        usingCache: false,
        connectTimeout: 30000,
        readTimeout: 30000
      });

      httpRequest.destroy();

      if (response.responseCode === 200) {
        return JSON.parse(response.result as string) as BackendResponse;
      } else {
        throw new Error(`Backend API error: ${response.responseCode}`);
      }
    } catch (error) {
      console.error('Backend API request failed:', error);
      throw new Error(String(error));
    }
  }

  // 增强的AI回复方法
  async callEnhancedAiResponse(userInput: string) {
    try {
      // 构建增强的AI请求
      const requestData: EnhancedAIRequestData = {
        content: userInput,
        subjectId: this.selectedSubject?.id,
        userId: await this.getUserId()
      };

      // 调用后端增强API
      // const enhancedResponse = await this.requestBackend(BACKEND_API.AI_ASK, requestData);

      // 模拟增强AI响应
      const enhancedResponse: EnhancedAiResponse = this.mockEnhancedAiResponse(userInput);

      // 添加AI消息
      const aiMessage: ChatMessage = {
        id: this.generateMessageId(),
        content: enhancedResponse.content,
        isUser: false,
        timestamp: Date.now()
      };

      this.messages.push(aiMessage);
      this.isLoading = false;

      // 保存知识点和溯源信息
      this.knowledgePoints = enhancedResponse.knowledgePoints;
      this.knowledgeSources = enhancedResponse.sources;

      // 显示知识点面板
      if (this.knowledgePoints.length > 0) {
        this.showKnowledgePanel = true;
      }

      // 滚动到底部
      setTimeout(() => {
        this.scrollToBottom();
      }, 100);

    } catch (error) {
      console.error('Enhanced AI response failed:', error);
      // 回退到原始AI回复
      this.callAiResponse(userInput);
    }
  }
  
  // 模拟增强AI响应
  private mockEnhancedAiResponse(userInput: string): EnhancedAiResponse {
    // 根据用户输入模拟不同的响应
    let content = '';
    let knowledgePoints: KnowledgePoint[] = [];
    let sources: KnowledgeSource[] = [];
    
    if (userInput.includes('数学') || userInput.includes('函数')) {
      content = '关于函数的问题，我可以为你解答。函数是数学中的重要概念，它描述了两个集合之间的对应关系...';
      knowledgePoints = [
        { id: '101', name: '函数', subjectId: '1', level: 1 },
        { id: '102', name: '函数的定义', subjectId: '1', level: 2, parentId: '101' }
      ];
      sources = [
        { id: 's1', type: '教材', title: '高中数学必修1', chapter: '第一章 函数', page: 12 },
        { id: 's2', type: '习题', title: '函数练习题集', chapter: '基础函数', page: 5 }
      ];
    } else if (userInput.includes('语文') || userInput.includes('作文')) {
      content = '关于作文写作，我有以下建议。首先要确定作文的主题和结构，然后收集相关素材...';
      knowledgePoints = [
        { id: '201', name: '作文写作', subjectId: '2', level: 1 },
        { id: '202', name: '议论文结构', subjectId: '2', level: 2, parentId: '201' }
      ];
      sources = [
        { id: 's3', type: '教材', title: '高中语文必修3', chapter: '作文指导', page: 45 },
        { id: 's4', type: '解析', title: '优秀作文解析', chapter: '议论文写作', page: 23 }
      ];
    } else {
      content = '这是一个很好的问题！我会为你提供详细的解答...';
      knowledgePoints = [];
      sources = [];
    }
    
    return {
      content,
      subject: this.selectedSubject || { id: '0', name: '通用', icon: '📚' },
      knowledgePoints,
      sources,
      confidence: 0.9
    };
  }

  // AI回复方法（替换原来的模拟方法）
  async callAiResponse(userInput: string) {
    try {
      // 调用增强的AI回复方法
      await this.callEnhancedAiResponse(userInput);
      
      // 如果是AI评分完成，显示弹窗提示
      if (this.isAiScoring) {
        this.isAiScoring = false; // 重置评分状态
        this.showAiScoringCompleteDialog();
      }

    } catch (error) {
      console.error('AI回复失败:', error);
      
      const errorMessage: ChatMessage = {
        id: this.generateMessageId(),
        content: this.handleApiError(error),
        isUser: false,
        timestamp: Date.now()
      };

      this.messages.push(errorMessage);
      this.isLoading = false;

      // 如果是AI评分时出错，也重置评分状态
      if (this.isAiScoring) {
        this.isAiScoring = false;
      }

      // 滚动到底部
      setTimeout(() => {
        this.scrollToBottom();
      }, 100);
    }
  }

  // 模拟AI回复（保留作为备用）
  simulateAiResponse(userInput: string) {
    // 模拟网络延迟
    setTimeout(() => {
      let aiResponse = '';
      
      // 简单的回复逻辑，可以替换为真实的AI API
      if (userInput.toLowerCase().includes('你好') || userInput.toLowerCase().includes('hello')) {
        aiResponse = '您好！很高兴为您服务！我是专门为学习设计的AI助手，可以帮您解答各种学习问题。请问您想了解什么呢？';
      } else if (userInput.toLowerCase().includes('学习') || userInput.toLowerCase().includes('题目')) {
        aiResponse = '关于学习方面，我可以帮您：\n\n📚 解答学科问题\n📝 分析题目思路\n💡 提供学习建议\n🎯 制定学习计划\n\n您具体想了解哪个方面呢？';
      } else if (userInput.toLowerCase().includes('数学') || userInput.toLowerCase().includes('语文') || userInput.toLowerCase().includes('英语')) {
        aiResponse = '这是一个很好的学科问题！虽然我目前的功能还在完善中，但我会尽力为您提供帮助。建议您可以：\n\n• 详细描述具体问题\n• 上传相关题目图片\n• 说明遇到的困难点\n\n这样我能更好地为您答疑解惑！';
      } else if (userInput.toLowerCase().includes('考试') || userInput.toLowerCase().includes('练习')) {
        aiResponse = '关于考试和练习，我建议您：\n\n🎯 制定合理的复习计划\n📊 针对薄弱环节重点练习\n⏰ 控制好答题时间\n🔍 及时总结错题和知识点\n\n您可以使用我们的真题练习和模拟考试功能来提升自己哦！';
      } else if (userInput.includes('?') || userInput.includes('？')) {
        aiResponse = '这是一个很有价值的问题！作为AI学习助手，我会尽力为您提供准确有用的信息。\n\n如果需要更专业详细的解答，建议您：\n• 咨询相关学科老师\n• 查阅权威教材资料\n• 与同学讨论交流\n\n我会持续学习进步，为您提供更好的服务！';
      } else if (userInput.toLowerCase().includes('谢谢') || userInput.toLowerCase().includes('感谢')) {
        aiResponse = '不客气！能够帮助您学习是我的荣幸！😊\n\n如果您还有其他问题，随时可以继续问我。祝您学习进步，考试顺利！📚✨';
      } else if (userInput.toLowerCase().includes('再见') || userInput.toLowerCase().includes('拜拜')) {
        aiResponse = '再见！祝您学习愉快！💪\n\n记得经常复习巩固，有问题随时来找我哦！期待下次为您服务！👋';
      } else {
        aiResponse = '我明白您的意思！作为学习助手，我正在努力提升自己的能力。\n\n💡 您可以尝试问我：\n• 学习方法和技巧\n• 具体学科问题\n• 考试准备建议\n• 学习计划制定\n\n如果我的回答不够准确，请多多包涵，我会继续学习改进的！';
      }

      const aiMessage: ChatMessage = {
        id: this.generateMessageId(),
        content: aiResponse,
        isUser: false,
        timestamp: Date.now()
      };

      this.messages.push(aiMessage);
      this.isLoading = false;

      // 如果是AI评分完成，显示弹窗提示
      if (this.isAiScoring) {
        this.isAiScoring = false; // 重置评分状态
        this.showAiScoringCompleteDialog();
      }

      // 滚动到底部
      setTimeout(() => {
        this.scrollToBottom();
      }, 100);
    }, 1000 + Math.random() * 1000); // 1-2秒的随机延迟
  }

  // 滚动到底部
  scrollToBottom() {
    this.scroller.scrollEdge(Edge.Bottom);
  }

  // 格式化时间
  formatTime(timestamp: number): string {
    const date = new Date(timestamp);
    const hours = date.getHours().toString().padStart(2, '0');
    const minutes = date.getMinutes().toString().padStart(2, '0');
    return `${hours}:${minutes}`;
  }

  // 清空聊天记录
  clearChat() {
    this.messages = [];
    this.addWelcomeMessage();
    promptAction.showToast({
      message: '聊天记录已清空',
      duration: 2000
    });
  }

  // 隐藏键盘
  hideKeyboard() {
    try {
      const inputMethodController = inputMethod.getController();
      inputMethodController.stopInputSession();
    } catch (error) {
      console.error('隐藏键盘失败:', error);
    }
  }

  // 显示AI评分完成弹窗
  showAiScoringCompleteDialog() {
    AlertDialog.show({
      title: '🎉 AI批改完成',
      message: '智能助手已经完成了题目分析和批改，为您提供了详细的解题思路和学习建议。\n\n📋 题目考点分析\n✅ 正确答案解析\n❌ 错误原因分析\n💡 解题思路指导\n📚 学习建议\n\n您可以查看AI的分析结果，提升解题能力！',
      primaryButton: {
        value: '查看分析',
        action: () => {
          // 跳转到AI评分结果页面
          this.goToAiScoringResult();
        }
      },
      secondaryButton: {
        value: '知道了',
        action: () => {
          // 显示简单提示
          promptAction.showToast({
            message: '📚 AI批改已完成，记得查看学习建议！',
            duration: 2000
          });
        }
      },
      cancel: () => {
        // 取消操作
      }
    });
  }

  // 跳转到AI评分结果页面
  goToAiScoringResult() {
    // 获取最后一条AI消息作为分析结果
    const lastAiMessage = this.messages.filter(msg => !msg.isUser).pop();
    const aiResponse = lastAiMessage ? lastAiMessage.content : '暂无AI分析结果';
    
    router.pushUrl({
      url: 'pages/AiScoringResult',
      params: {
        questionData: this.questionData,
        aiResponse: aiResponse,
        scoringDate: new Date().toLocaleDateString()
      }
    }).then(() => {
      promptAction.showToast({
        message: '🎯 查看AI的详细分析结果！',
        duration: 2000
      });
    }).catch((error: Error) => {
      console.error('跳转失败:', error);
      promptAction.showToast({
        message: '跳转失败，请重试',
        duration: 2000
      });
      
      // 如果跳转失败，回退到原来的功能
      setTimeout(() => {
        this.scrollToBottom();
      }, 100);
      promptAction.showToast({
        message: '🎯 查看AI的详细分析，提升解题技巧！',
        duration: 3000
      });
    });
  }

  // 返回上一页
  goBack() {
    router.back();
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 背景图
      Image($rawfile('community_top_bg.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      Column() {
        // 顶部导航栏
        Row() {
          // 返回按钮
          Button() {
            Row() {
              Image($rawfile('left_icon.png'))
                .width(14)
                .height(14)
                .fillColor('#FFFFFF')
              Text('返回')
                .fontSize(16)
                .fontColor('#FFFFFF')
                .margin({ left: 6 })
            }
          }
          .backgroundColor('transparent')
          .onClick(() => this.goBack())

          // 标题
          Text('AI学习助手')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          // 学科选择按钮
          Button() {
            Row() {
              Text(this.selectedSubject ? `${this.selectedSubject.icon} ${this.selectedSubject.name}` : '📚 学科')
                .fontSize(14)
                .fontColor('rgba(255, 255, 255, 0.8)')
            }
          }
          .backgroundColor('transparent')
          .onClick(() => this.showSubjectSelector = true)
        }
        .width('90%')
        .height(60)
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .alignSelf(ItemAlign.Center)
        .margin({ top: 0, bottom: 8 })

        // AI评分按钮（当有题目数据时显示）
        if (this.showScoreButton) {
          Row() {
            Button() {
              Row() {
                Text('🎯')
                  .fontSize(16)
                  .margin({ right: 8 })
                
                Text('AI评分此题')
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .fontWeight(FontWeight.Medium)
                
                Text('→')
                  .fontSize(16)
                  .fontColor('#FFFFFF')
                  .margin({ left: 8 })
              }
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .height(44)
            .backgroundColor('linear-gradient(90deg, #FF6B6B 0%, #FF8E8E 100%)')
            .borderRadius(22)
            .shadow({
              radius: 12,
              color: 'rgba(255, 107, 107, 0.4)',
              offsetX: 0,
              offsetY: 4
            })
            .onClick(() => this.aiScoreQuestion())
          }
          .width('90%')
          .alignSelf(ItemAlign.Center)
          .margin({ bottom: 12 })
          .animation({
            duration: 300,
            curve: Curve.EaseInOut
          })
        }

        // 消息列表区域
        Scroll(this.scroller) {
          Column() {
            // 顶部间距
            Column()
              .height(20)
            ForEach(this.messages, (message: ChatMessage) => {
              Row() {
                if (message.isUser) {
                  // 用户消息，右对齐
                  Blank()
                  Column() {
                    // 用户消息气泡
                    Column() {
                      Text(message.content)
                        .fontSize(16)
                        .fontColor('#FFFFFF')
                        .lineHeight(22)
                        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                        .maxLines(999)
                        .wordBreak(WordBreak.BREAK_ALL)
                    }
                    .backgroundColor('#4A90E2')
                    .borderRadius(18)
                    .shadow({
                      radius: 8,
                      color: '#1A4A90E2',
                      offsetX: 0,
                      offsetY: 2
                    })
                    
                    Text(this.formatTime(message.timestamp))
                      .fontSize(11)
                      .fontColor('rgba(255, 255, 255, 0.6)')
                      .margin({ top: 6 })
                      .alignSelf(ItemAlign.End)
                  }
                  .alignItems(HorizontalAlign.End)
                  .margin({ left: 30 })
                } else {
                  // AI消息，左对齐
                  Row() {
                    // AI头像
                    Stack() {
                      Text('🤖')
                        .fontSize(20)
                        .width(40)
                        .height(40)
                        .textAlign(TextAlign.Center)
                        .backgroundColor('#FFFFFF')
                        .borderRadius(20)
                        .border({ width: 2, color: '#4A90E2' })
                    }
                    .margin({ right: 12 })

                    Column() {
                      // AI消息气泡
                      Column() {
                        Text(message.content)
                          .fontSize(16)
                          .fontColor('#333333')
                          .lineHeight(22)
                          .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                          .maxLines(999)
                          .wordBreak(WordBreak.BREAK_ALL)
                        
                        // 如果是AI评分回复并且有题目数据，显示查看详细分析按钮
                        if (this.questionData && message.content.length > 100) {
                          Button() {
                            Row() {
                              Text('📊')
                                .fontSize(14)
                                .margin({ right: 6 })
                              Text('查看详细分析')
                                .fontSize(12)
                                .fontColor('#4080FF')
                            }
                          }
                          .height(32)
                          .backgroundColor('#EDF2FF')
                          .borderRadius(16)
                          .margin({ top: 8, bottom: 4 })
                          .padding({ left: 12, right: 12 })
                          .onClick(() => {
                            // 跳转到AI评分结果页面，传递当前消息作为AI回复
                            router.pushUrl({
                              url: 'pages/AiScoringResult',
                              params: {
                                questionData: this.questionData,
                                aiResponse: message.content,
                                scoringDate: new Date().toLocaleDateString()
                              }
                            }).then(() => {
                              promptAction.showToast({
                                message: '🎯 查看AI的详细分析结果！',
                                duration: 2000
                              });
                            }).catch((error: Error) => {
                              console.error('跳转失败:', error);
                              promptAction.showToast({
                                message: '跳转失败，请重试',
                                duration: 2000
                              });
                            });
                          })
                        }
                        
                        // 显示知识点关联
                        if (this.knowledgePoints.length > 0) {
                          Column() {
                            Text('📚 相关知识点')
                              .fontSize(12)
                              .fontColor('#666666')
                              .margin({ top: 8, bottom: 4 })
                              .alignSelf(ItemAlign.Start)
                            
                            Flex({
                              wrap: FlexWrap.Wrap,
                              direction: FlexDirection.Row,
                              justifyContent: FlexAlign.Start
                            }) {
                              ForEach(this.knowledgePoints, (point: KnowledgePoint) => {
                                Button() {
                                  Text(point.name)
                                    .fontSize(11)
                                    .fontColor('#4080FF')
                                }
                                .height(24)
                                .backgroundColor('#EDF2FF')
                                .borderRadius(12)
                                .margin({ right: 8, bottom: 4 })
                                .padding({ left: 10, right: 10 })
                                .onClick(() => {
                                  promptAction.showToast({
                                    message: `查看知识点：${point.name}`,
                                    duration: 2000
                                  });
                                })
                              })
                            }
                          }
                        }
                        
                        // 显示知识溯源
                        if (this.knowledgeSources.length > 0) {
                          Column() {
                            Text('📖 知识来源')
                              .fontSize(12)
                              .fontColor('#666666')
                              .margin({ top: 8, bottom: 4 })
                              .alignSelf(ItemAlign.Start)
                            
                            ForEach(this.knowledgeSources, (source: KnowledgeSource) => {
                              Row() {
                                Text(`${source.type === '教材' ? '📚' : source.type === '习题' ? '✏️' : '📝'} ${source.title} - ${source.chapter}`)
                                  .fontSize(11)
                                  .fontColor('#666666')
                                  .maxLines(2)
                                  .width('100%')
                              }
                              .margin({ bottom: 2 })
                            })
                          }
                        }
                      }
                      .backgroundColor('#FFFFFF')
                      .borderRadius(18)
                      .shadow({
                        radius: 8,
                        color: '#1A000000',
                        offsetX: 0,
                        offsetY: 2
                      })
                      
                      Text(this.formatTime(message.timestamp))
                        .fontSize(11)
                        .fontColor('rgba(255, 255, 255, 0.6)')
                        .margin({ top: 6 })
                        .alignSelf(ItemAlign.Start)
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                  }
                  .alignItems(VerticalAlign.Top)
                  .margin({ right: 20 })
                  
                  Blank()
                }
              }
              .width('100%')
              .margin({ bottom: 20 })
              .padding({ left: 16, right: 16 })
            })

            // AI正在回复的加载提示
            if (this.isLoading) {
              Row() {
                // AI头像
                Stack() {
                  Text('🤖')
                    .fontSize(20)
                    .width(40)
                    .height(40)
                    .textAlign(TextAlign.Center)
                    .backgroundColor('#FFFFFF')
                    .borderRadius(20)
                    .border({ width: 2, color: '#4A90E2' })
                }
                .margin({ right: 12 })

                // 加载动画气泡
                Row() {
                  Text('AI正在思考中')
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ right: 8 })
                  
                  // 加载动画点
                  Row() {
                    ForEach([0, 1, 2], (index: number) => {
                      Text('●')
                        .fontSize(8)
                        .fontColor('#4A90E2')
                        .margin({ right: 2 })
                        .animation({
                          duration: 600,
                          delay: index * 200,
                          iterations: -1,
                          playMode: PlayMode.Alternate
                        })
                        .opacity(0.3)
                    })
                  }
                }
                .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                .backgroundColor('#FFFFFF')
                .borderRadius(18)
                .shadow({
                  radius: 8,
                  color: '#1A000000',
                  offsetX: 0,
                  offsetY: 2
                })

                Blank()
              }
              .width('100%')
              .margin({ bottom: 20 })
              .padding({ left: 16, right: 16 })
            }

            // 底部间距，避免被输入框遮挡
            Column()
              .height(120)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .justifyContent(FlexAlign.Start)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .margin({ top: 10 })
        .align(Alignment.TopStart)

        // 底部输入区域
        Row() {
          TextInput({
            text: this.inputText,
            placeholder: '请输入您的问题...'
          })
            .layoutWeight(1)
            .height(44)
            .fontSize(16)
            .fontColor('#333333')
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .padding({ left: 20, right: 20 })
            .border({ width: 1, color: '#E8E8E8' })
            .placeholderColor('#999999')
            .onChange((value: string) => {
              this.inputText = value;
            })
            .onSubmit(() => {
              if (this.inputText.trim() !== '') {
                this.sendMessage();
              } else {
                // 如果输入为空，也隐藏键盘
                this.hideKeyboard();
              }
            })

          Button() {
            if (this.isLoading) {
              LoadingProgress()
                .width(16)
                .height(16)
                .color('#FFFFFF')
            } else {
              Text('发送')
                .fontSize(14)
                .fontColor('#FFFFFF')
            }
          }
          .width(60)
          .height(44)
          .backgroundColor(this.inputText.trim() !== '' && !this.isLoading ? '#4A90E2' : '#CCCCCC')
          .borderRadius(22)
          .margin({ left: 12 })
          .enabled(this.inputText.trim() !== '' && !this.isLoading)
          .onClick(() => {
            this.sendMessage();
          })
        }
        .width('90%')
        .padding({ top: 16, bottom: 20 })
        .alignSelf(ItemAlign.Center)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Start)
      .alignItems(HorizontalAlign.Center)

      // 学科选择器
      if (this.showSubjectSelector) {
        Stack({
          alignContent: Alignment.Center
        }) {
          // 遮罩层
          Row()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.5)')
            .onClick(() => {
              this.showSubjectSelector = false;
            })

          // 选择器面板
          Column() {
            Text('选择学科')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .margin({ bottom: 20 })
          
          Grid() {
            ForEach(this.subjects, (subject: Subject) => {
              GridItem() {
                Button() {
                  Column() {
                    Text(subject.icon)
                      .fontSize(32)
                      .margin({ bottom: 8 })
                    Text(subject.name)
                      .fontSize(14)
                      .fontColor('#333333')
                  }
                  .alignItems(HorizontalAlign.Center)
                }
                .width('100%')
                .height(100)
                .backgroundColor(this.selectedSubject?.id === subject.id ? '#EDF2FF' : '#FFFFFF')
                .borderRadius(12)
                .border({ 
                  width: this.selectedSubject?.id === subject.id ? 2 : 1, 
                  color: this.selectedSubject?.id === subject.id ? '#4080FF' : '#E8E8E8' 
                })
                .onClick(() => {
                  this.selectedSubject = subject;
                  this.showSubjectSelector = false;
                  promptAction.showToast({
                    message: `已选择学科：${subject.name}`,
                    duration: 2000
                  });
                })
              }
            })
          }
          .columnsTemplate('1fr 1fr 1fr')
          .columnsGap(12)
          .rowsGap(12)
          .width('100%')
          .height(300)
          
          // 取消按钮
          Button('取消')
            .width('100%')
            .height(44)
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .border({ width: 1, color: '#E8E8E8' })
            .fontColor('#666666')
            .margin({ top: 20 })
            .onClick(() => {
              this.showSubjectSelector = false;
            })
        }
        .width('80%')
        .padding({ top: 24, bottom: 24, left: 20, right: 20 })
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .shadow({
          radius: 20,
          color: 'rgba(0, 0, 0, 0.1)',
          offsetX: 0,
          offsetY: 8
        })
      }

      // 知识点面板
      if (this.showKnowledgePanel && this.knowledgePoints.length > 0) {
        Stack({
          alignContent: Alignment.Bottom
        }) {
          // 遮罩层
          Row()
            .width('100%')
            .height('100%')
            .backgroundColor('transparent')
            .onClick(() => {
              this.showKnowledgePanel = false;
            })

          // 知识点内容面板
          Column() {
            // 标题栏
            Row() {
              Text('📚 相关知识点')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .layoutWeight(1)
              Button('×')
                .width(32)
                .height(32)
                .backgroundColor('transparent')
                .fontColor('#999999')
                .fontSize(20)
                .onClick(() => {
                  this.showKnowledgePanel = false;
                })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
            .margin({ bottom: 16 })

            // 知识点列表
            Column() {
              ForEach(this.knowledgePoints, (point: KnowledgePoint) => {
                Row() {
                  Text(point.name)
                    .fontSize(14)
                    .fontColor('#333333')
                    .layoutWeight(1)
                  Button('查看')
                    .fontSize(12)
                    .fontColor('#4080FF')
                    .backgroundColor('transparent')
                    .onClick(() => {
                      promptAction.showToast({
                        message: `查看知识点：${point.name}`,
                        duration: 2000
                      });
                    })
                }
                .width('100%')
                .padding({ top: 12, bottom: 12 })
                .border({ width: 1, color: '#F0F0F0' })
              })
            }
          }
          .width('100%')
          .height(300)
          .padding({ top: 20, bottom: 20, left: 20, right: 20 })
          .backgroundColor('#FFFFFF')
          .borderRadius({ topLeft: 20, topRight: 20 })
          .shadow({
            radius: 20,
            color: 'rgba(0, 0, 0, 0.1)',
            offsetX: 0,
            offsetY: -4
          })
        }
      }
    }
  }
}
}
