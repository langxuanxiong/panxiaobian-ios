# 盘小编 iOS MVP

原生 SwiftUI + SwiftData 版本，复刻 Web MVP 的四个主入口：日报、小编、收盘以后、自选。

## 本地联调

1. 在 Web 项目 `/Users/xlx/Desktop/作如品/pandashi` 启动 Next.js：

   ```bash
   npm run dev
   ```

2. 在 Xcode 打开 `PanXiaobian.xcodeproj`，选择 iPhone 模拟器运行。

3. iOS 端默认请求：

   ```text
   http://localhost:3000
   ```

DeepSeek key 只留在 Next.js 后端，iOS 客户端不会保存模型密钥。
