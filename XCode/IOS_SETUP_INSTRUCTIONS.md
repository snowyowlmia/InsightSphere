# iOS项目设置说明

## 📁 已创建的文件

我已经为你创建了所有必要的Swift文件，现在需要在Xcode中添加它们到项目中。

### 文件列表：

```
XCode/InsightSphere/InsightSphere/
├── Models/
│   ├── Source.swift            ✅ 已创建
│   └── APIModels.swift          ✅ 已创建
├── Services/
│   └── InsightService.swift     ✅ 已创建
├── Views/
│   └── HomeView.swift           ✅ 已创建
├── Utils/
│   └── AppColors.swift          ✅ 已创建
└── ContentView.swift            ✅ 已更新
```

---

## 🔧 在Xcode中添加文件

### 方法1: 拖拽添加（推荐）

1. **打开Xcode项目**
   - 双击 `XCode/InsightSphere/InsightSphere.xcodeproj`

2. **创建文件夹结构**
   - 右键点击 `InsightSphere` 文件夹（蓝色图标）
   - 选择 `New Group` 创建以下文件夹：
     - `Models`
     - `Services`
     - `Views`
     - `Utils`

3. **添加文件**
   - 从Finder中拖拽对应的Swift文件到Xcode中的相应文件夹
   - 确保勾选 ✅ "Copy items if needed"
   - Target应该选中 ✅ "InsightSphere"

### 方法2: 使用Xcode添加

1. **选中文件夹** (比如 Models)
2. **File → Add Files to "InsightSphere"...**
3. **导航到对应的.swift文件并选择**
4. **确保勾选**:
   - ✅ Copy items if needed
   - ✅ InsightSphere (在Targets中)

---

## ✅ 验证安装

### 1. 检查文件是否正确添加

在Xcode左侧导航栏中，应该看到:

```
InsightSphere/
├── Models/
│   ├── Source.swift
│   └── APIModels.swift
├── Services/
│   └── InsightService.swift
├── Views/
│   └── HomeView.swift
├── Utils/
│   └── AppColors.swift
├── ContentView.swift
└── InsightSphereApp.swift
```

### 2. 编译项目

按 `Cmd + B` 编译项目，确保没有错误。

---

## 🚀 运行应用

### 前提条件

确保后端服务正在运行：

```bash
# Terminal 1: Backend (Port 3000)
cd backend
npm run dev

# Terminal 2: Transcript Service (Port 8000)
cd transcript-service
source venv/bin/activate
export OPENAI_API_KEY="your-key-here"
export AZURE_SPEECH_KEY="your-azure-key"
export AZURE_SPEECH_REGION="westus2"
python3 main_final.py
```

### 运行步骤

1. **选择模拟器**
   - 点击Xcode顶部工具栏的设备选择器
   - 选择 `iPhone 15 Pro` 或任意iOS 17+设备

2. **运行应用**
   - 按 `Cmd + R` 或点击 ▶️ 按钮

3. **测试端到端流程**
   - 点击"快速测试"按钮（自动填入测试URL）
   - 或粘贴YouTube链接: `https://www.youtube.com/watch?v=jMfuV-m-R_w`
   - 点击"生成洞见"
   - 等待处理完成（缓存的话1-2秒，新视频30-120秒）

---

## 🎨 功能预览

### HomeView界面包含：

✅ **顶部标题** "洞见寰宇" (Morandi Blue配色)
✅ **URL输入框** (支持粘贴YouTube链接)
✅ **快速测试按钮** (一键填入测试URL)
✅ **生成洞见按钮** (带加载状态)
✅ **系统状态指示器** (后端/转录服务/数据库)
✅ **结果卡片** (显示transcript信息、来源、成本)
✅ **错误提示** (友好的错误消息)
✅ **缓存标识** (区分cached vs新生成)

### 设计特点：

- ✅ Morandi Blue配色系统
- ✅ 卡片式布局
- ✅ 圆角阴影
- ✅ 清晰的视觉层级
- ✅ 加载动画

---

## 🐛 常见问题

### 问题1: "Cannot find 'AppColors' in scope"

**解决**: 确保 `Utils/AppColors.swift` 已正确添加到项目中，并且Target为 InsightSphere

### 问题2: "Cannot find 'InsightService' in scope"

**解决**: 确保 `Services/InsightService.swift` 已正确添加到项目中

### 问题3: 网络请求失败 "The resource could not be loaded"

**解决**:
1. 确保后端正在运行 (localhost:3000)
2. iOS模拟器可以访问Mac的localhost，无需额外配置

### 问题4: 编译错误 "Missing argument for parameter 'from' in call"

**解决**: Clean Build Folder (Cmd + Shift + K)，然后重新编译

---

## 📱 下一步

文件都添加成功后，你可以：

1. **测试基本功能**
   - 输入YouTube URL
   - 验证API调用
   - 查看返回的transcript信息

2. **查看实际效果**
   - 使用测试视频 (已在数据库缓存，秒回)
   - 测试新视频 (会触发Whisper转录)

3. **准备下一阶段**
   - 显示transcript文本 (创建详情页)
   - 集成Claude生成洞见
   - 实现3层渐进式披露

---

## 💡 提示

- 使用 `Cmd + Shift + O` 快速打开文件 (Open Quickly)
- 使用 `Cmd + Click` 查看类型定义
- Preview功能: 在任意View文件底部有 `#Preview`，可以实时预览UI

**现在就在Xcode中添加这些文件，然后运行应用吧！** 🚀
