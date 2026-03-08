# API 测试集合 - 用于Postman或其他API测试工具

## 1. 文件上传测试
POST http://localhost:8080/service/member/uploadImg
Headers:
  Content-Type: multipart/form-data
  x-token: your_token_here
Files:
  file: [选择jpg/png文件]

Response:
{
  "code": 200,
  "msg": "success",
  "data": "https://localhost:8080/uploads/xxx.jpg"
}

---

## 2. OCR识别测试
POST http://localhost:8080/api/ocr/recognize
Headers:
  Content-Type: application/json
  x-token: your_token_here
Body:
{
  "imageUrl": "https://localhost:8080/uploads/xxx.jpg"
}

Response:
{
  "code": 200,
  "msg": "success",
  "data": {
    "text": "识别的文本",
    "confidence": 0.95,
    "processedImageUrl": "..."
  }
}

---

## 3. 题目搜索测试
POST http://localhost:8080/api/question/search
Headers:
  Content-Type: application/json
  x-token: your_token_here
Body:
{
  "keywords": "二次函数",
  "subject": "数学",
  "grade": "高一",
  "limit": 10,
  "offset": 0
}

Response:
{
  "code": 200,
  "msg": "success",
  "data": {
    "total": 3,
    "questions": [...]
  }
}

---

## 4. 获取题目详情测试
GET http://localhost:8080/api/question/1
Headers:
  x-token: your_token_here

---

## 5. 获取收藏列表测试
POST http://localhost:8080/service/collect/list?currentPage=1&pageSize=10
Headers:
  Content-Type: application/json
  x-token: your_token_here
Body:
{
  "collectType": 0
}

---

## 6. 获取收藏数量测试
GET http://localhost:8080/service/collect/count
Headers:
  x-token: your_token_here

---

## 7. 添加收藏测试
POST http://localhost:8080/service/collect
Headers:
  Content-Type: application/json
  x-token: your_token_here
Body:
{
  "sourceId": 1,
  "collectType": 1,
  "sourceTitle": "二次函数的顶点坐标"
}

---

## 8. 取消收藏测试
DELETE http://localhost:8080/service/collect
Headers:
  Content-Type: application/json
  x-token: your_token_here
Body:
{
  "sourceId": 1,
  "collectType": 1
}

---

## 9. 验证题目有效性测试
POST http://localhost:8080/api/photo-search/validate
Headers:
  Content-Type: application/json
  x-token: your_token_here
Body:
{
  "questionText": "求函数 f(x) = x^2 - 2x + 1 的顶点坐标。"
}

---

## 10. 分析知识点测试
POST http://localhost:8080/api/photo-search/analyze-knowledge-points
Headers:
  Content-Type: application/json
  x-token: your_token_here
Body:
{
  "questionText": "求函数 f(x) = x^2 - 2x + 1 的顶点坐标。",
  "subject": "数学"
}

---

## 11. 生成分步引导测试
POST http://localhost:8080/api/photo-search/guiding-analysis
Headers:
  Content-Type: application/json
  x-token: your_token_here
Body:
{
  "questionText": "求函数 f(x) = x^2 - 2x + 1 的顶点坐标。"
}

---

## 12. 完整拍照搜题流程测试
POST http://localhost:8080/api/photo-search/process
Headers:
  Content-Type: application/json
  x-token: your_token_here
Body:
{
  "questionText": "求函数 f(x) = x^2 - 2x + 1 的顶点坐标。",
  "subject": "数学"
}

---

## 13. 分析心理状态测试
POST http://localhost:8080/api/psychological/analyze
Headers:
  Content-Type: application/json
  x-token: your_token_here
Body:
{
  "answerTime": 600,
  "errorPathCount": 2,
  "difficulty": "中等",
  "errorRate": 0.3,
  "continuousTime": 1800,
  "operationCount": 50,
  "correctRate": 0.7,
  "askedForHelp": false,
  "knowledgePointCount": 3
}

---

## 14. 获取最新心理状态测试
GET http://localhost:8080/api/psychological/latest
Headers:
  x-token: your_token_here

---

## 15. 检查是否需要心理干预测试
GET http://localhost:8080/api/psychological/needs-intervention
Headers:
  x-token: your_token_here

---

## 16. 获取干预建议测试
GET http://localhost:8080/api/psychological/intervention-suggestion
Headers:
  x-token: your_token_here

---

## 环境变量配置

# JWT Token 示例 (需要使用真实的token)
# 默认过期时间: 604800000毫秒 (7天)
# 生成token的命令可以通过登录接口获得

# API 调用频率限制建议
# 单个用户: 最多每分钟100个请求
# 全局: 最多每秒1000个请求
