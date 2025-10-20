# InsightSphere - 剩余待办事项清单

**最后更新**: 2025-10-17
**当前状态**: 核心功能已完成，准备测试和优化

---

## ✅ 已完成的核心功能 (90%)

### Backend (完成度: 95%)
- ✅ Express API服务器 (端口 3000)
- ✅ Python Transcript服务 (端口 8000)
- ✅ PostgreSQL数据库集成 (Supabase)
- ✅ 三层fallback transcript获取策略
  - YouTube字幕API (免费)
  - OpenAI Whisper ($0.006/min)
  - Azure Speech ($0.006/min, Free F0 tier)
- ✅ Claude AI集成 (完整实现)
  - Streaming响应
  - Prompt caching
  - 成本跟踪
  - JSON解析容错
- ✅ URL去重和缓存 (SHA-256 hash)
- ✅ 字段标准化 (emoji/icon统一)
- ✅ 完整的端到端流程：URL → Transcript → Claude → Database → API

### iOS Frontend (完成度: 85%)
- ✅ SwiftUI应用架构
- ✅ Models层 (Insight, APIModels, Source)
- ✅ Services层 (InsightService, API客户端)
- ✅ Views层 (MainTabView, HomeView, InsightDetailView)
- ✅ Morandi Blue设计系统
- ✅ MarkdownUI集成
- ✅ 底部标签导航 (Home, History, Vault, Settings)
- ✅ 渐进式披露UI (3层结构)
- ✅ API字段映射和解码

### Database (完成度: 100%)
- ✅ sources表 (URL, transcript, metadata)
- ✅ insights表 (title, tldr, layer2_insights, layer3_content)
- ✅ URL hash索引
- ✅ Migration脚本

---

## 🚧 剩余MVP功能 (10%)

### 1. iOS - 数据持久化和状态管理 ⭐ 高优先级
**预计时间**: 2-3小时

**需要实现**:
- [ ] **本地缓存** (UserDefaults/CoreData)
  - 缓存已获取的insights
  - 离线查看支持

- [ ] **History功能**
  - 存储查看历史
  - 显示最近查看的insights列表
  - 时间排序和搜索

- [ ] **Vault功能 (Favorites)**
  - 保存/取消保存功能
  - 本地存储favorites列表
  - Freemium限制 (10个免费)

**文件需要修改**:
```
XCode/InsightSphere/InsightSphere/
├── Services/
│   ├── StorageService.swift (新建)
│   └── FavoritesManager.swift (新建)
├── Views/
│   ├── HistoryView.swift (完善)
│   └── VaultView.swift (完善)
└── Models/
    └── UserPreferences.swift (新建)
```

### 2. iOS - 错误处理和用户反馈 ⭐ 高优先级
**预计时间**: 1-2小时

**需要实现**:
- [ ] **友好的错误提示**
  - 网络错误
  - 无效URL
  - 解析失败

- [ ] **加载状态优化**
  - 进度指示器
  - 预估时间显示
  - 可取消的请求

- [ ] **成功反馈**
  - 保存成功提示
  - 分享成功确认

**文件需要修改**:
```
XCode/InsightSphere/InsightSphere/
├── Views/
│   ├── HomeView.swift (改进错误处理)
│   └── Components/
│       ├── LoadingView.swift (新建)
│       └── ErrorView.swift (新建)
└── Utils/
    └── AlertManager.swift (新建)
```

### 3. iOS - 分享功能
**预计时间**: 1小时

**需要实现**:
- [ ] **分享按钮**
  - 分享insight文本
  - 分享链接
  - 系统分享表单

**文件需要修改**:
```
XCode/InsightSphere/InsightSphere/Views/
└── InsightDetailView.swift (添加分享按钮)
```

### 4. Backend - URL验证和错误处理
**预计时间**: 30分钟

**需要实现**:
- [ ] **URL格式验证**
  - 检查YouTube URL格式
  - 支持多种URL变体
  - 返回友好错误消息

**文件需要修改**:
```
backend/src/
├── index.ts (添加验证中间件)
└── utils/
    └── urlValidator.ts (新建)
```

### 5. 测试和优化
**预计时间**: 2-3小时

**需要完成**:
- [ ] **端到端测试**
  - 测试10+不同的YouTube视频
  - 验证各种edge cases
  - 测试长视频 (>1小时)

- [ ] **性能优化**
  - 图片加载优化
  - 列表滚动性能
  - 内存管理

- [ ] **成本监控**
  - 跟踪实际API成本
  - 验证缓存命中率

---

## 🔮 MVP后续功能 (Phase 2)

### 认证系统
- [ ] Apple Sign In
- [ ] Google OAuth
- [ ] WeChat OAuth
- [ ] JWT token管理

### Freemium付费
- [ ] Paywall UI
- [ ] App Store集成
- [ ] 订阅管理
- [ ] 恢复购买

### Featured Collections
- [ ] 预处理优质内容
- [ ] 分类展示
- [ ] 推荐算法

### 高级功能
- [ ] 搜索历史
- [ ] 标签和分类
- [ ] 导出功能
- [ ] 深色模式

---

## 📊 当前测试状态

### ✅ 已测试通过的URL
1. ✅ https://www.youtube.com/watch?v=YdXG2oMhns0
2. ✅ https://www.youtube.com/watch?v=g8VgzgnskI0
3. ✅ https://www.youtube.com/watch?v=4zXTyc2ZjXM
4. ✅ https://www.youtube.com/watch?v=bCrYXDi-br0

### 待测试的场景
- [ ] 超长视频 (2小时+)
- [ ] 无字幕视频 (需要Whisper)
- [ ] 多语言视频
- [ ] 播客RSS链接
- [ ] 边缘情况 (私有视频, 删除的视频)

---

## 🎯 本周目标建议

### Day 1-2: iOS数据持久化 (高优先级)
- 实现本地缓存
- 完善History和Vault功能
- 测试基本功能

### Day 3: 错误处理和UI优化
- 添加友好的错误提示
- 改进加载状态
- 实现分享功能

### Day 4: 测试和修复
- 端到端测试
- 修复发现的bug
- 性能优化

### Day 5: 准备发布
- 最终测试
- 文档更新
- TestFlight准备

---

## 💰 当前成本估算

### 实际测试成本 (4个视频)
- Total: ~$0.50
- Average: ~$0.12/video

### 预计月度成本 (1000 MAU)
- 假设: 每用户每月生成5个insights
- 80%缓存命中率
- **月度成本**: ~$60-100/月
- **目标收入**: $499/月 (100用户 × 10% × $4.99)
- **利润率**: 80%+

---

## 🚀 快速启动指南

### 启动开发环境
```bash
# 1. 启动后端服务
cd /Users/yululiu/Documents/InsightSphere/backend
npm run dev

# 2. 启动Transcript服务
cd /Users/yululiu/Documents/InsightSphere/transcript-service
python3 main_final.py

# 3. 打开iOS项目
cd /Users/yululiu/Documents/InsightSphere/XCode/InsightSphere
open InsightSphere.xcodeproj
```

### 测试API
```bash
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://www.youtube.com/watch?v=g8VgzgnskI0"}'
```

---

## 📚 重要文档

### 技术文档
- **[CLAUDE.md](CLAUDE.md)** - 项目架构和上下文 ⭐
- **[FRONTEND_BACKEND_SYNC_FIX.md](FRONTEND_BACKEND_SYNC_FIX.md)** - 前后端同步修复指南
- **[CLAUDE_INTEGRATION_GUIDE.md](CLAUDE_INTEGRATION_GUIDE.md)** - Claude集成详细说明

### iOS开发
- **[XCode/IOS_SETUP_INSTRUCTIONS.md](XCode/IOS_SETUP_INSTRUCTIONS.md)** - iOS设置指南
- **[XCode/COMPILATION_FIX_COMPLETE.md](XCode/COMPILATION_FIX_COMPLETE.md)** - 编译问题修复

### 产品文档
- **[PRD.md](PRD.md)** - 产品需求文档
- **[PROJECT_ROADMAP.md](PROJECT_ROADMAP.md)** - 开发路线图

---

## ✅ 完成清单

当以下所有任务完成时，MVP即可准备TestFlight:

- [ ] iOS数据持久化 (History + Vault)
- [ ] 错误处理和用户反馈
- [ ] 分享功能
- [ ] 端到端测试 (10+ 视频)
- [ ] 性能优化
- [ ] 文档更新
- [ ] TestFlight配置

**预计完成时间**: 5-7天 (按每天3-4小时计算)

---

**下一步**: 开始实现iOS数据持久化功能 (StorageService.swift)
