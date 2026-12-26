# Azure AI Speech 快速设置指南

## 1. 创建 Azure 账户和资源

### 步骤 1: 注册 Azure 账户
- 访问: https://azure.microsoft.com/free/
- 新用户获得 $200 免费额度（30天有效）

### 步骤 2: 创建 Speech 资源
1. 登录 Azure Portal: https://portal.azure.com/
2. 点击 "Create a resource"
3. 搜索 "Speech"
4. 选择 "Speech Services"
5. 点击 "Create"

### 步骤 3: 配置资源
- **Subscription**: 选择你的订阅
- **Resource group**: 创建新的或选择现有的
- **Region**: 选择离你最近的区域（推荐: East US, West US 2, Southeast Asia）
- **Name**: 任意名称（例如: insightsphere-speech）
- **Pricing tier**:
  - **推荐开始: Free F0** ✨
    - **完全免费**: 每月 5 小时音频转录
    - 适合测试和小规模使用（约50个1小时视频/月）
    - 超过限制后自动失败，不会扣费
    - **零风险**: 不会意外产生费用
  - **大规模使用: Standard S0**
    - 按需付费: $0.006/分钟（与Whisper相同）
    - 适合超过5小时/月的使用

### 步骤 4: 获取 API 密钥
1. 资源创建完成后，进入资源页面
2. 左侧菜单选择 "Keys and Endpoint"
3. 复制以下信息:
   - **KEY 1** 或 **KEY 2**: 这是你的 AZURE_SPEECH_KEY
   - **LOCATION/REGION**: 这是你的 AZURE_SPEECH_REGION（例如: eastus）

## 2. 配置环境变量

### macOS/Linux:
```bash
export AZURE_SPEECH_KEY="your-key-here"
export AZURE_SPEECH_REGION="eastus"  # 替换为你的区域
```

### 添加到启动脚本（可选）:
```bash
# 编辑 ~/.zshrc 或 ~/.bashrc
echo 'export AZURE_SPEECH_KEY="your-key-here"' >> ~/.zshrc
echo 'export AZURE_SPEECH_REGION="eastus"' >> ~/.zshrc
source ~/.zshrc
```

### Windows (PowerShell):
```powershell
$env:AZURE_SPEECH_KEY="your-key-here"
$env:AZURE_SPEECH_REGION="eastus"
```

## 3. 测试配置

启动服务后，你应该看到:
```
✅ Whisper API enabled
✅ Azure Speech enabled (region: eastus)
✅ Transcript cache initialized
```

如果看到:
```
⚠️  Azure Speech not configured - Large file support disabled
```

检查:
1. 环境变量是否正确设置: `test -n "$AZURE_SPEECH_KEY" && echo 'SET' || echo 'NOT SET'`
2. azure-cognitiveservices-speech 是否已安装: `pip list | grep azure`

## 4. 工作流程

服务会自动选择最佳方案:

### 视频 ≤50分钟
- ✅ 使用 32kbps 音频压缩
- ✅ Whisper API (几乎都在25MB以内)
- ✅ 成本: $0.006/分钟

### 视频 >50分钟
- ✅ 使用 64kbps 音频压缩（更好的质量）
- 🔍 检查文件大小:
  - **≤25MB**: Whisper API
  - **>25MB**: 自动切换到 Azure AI Speech
- ✅ 成本: $0.006/分钟（相同）

## 5. 定价对比

| 服务 | Free Tier | 付费价格 | 文件限制 | 质量 |
|------|----------|---------|---------|------|
| OpenAI Whisper | ❌ 无 | $0.006/分钟 | 25MB | 优秀 |
| Azure AI Speech | ✅ 5小时/月 | $0.006/分钟 | 1GB | 优秀 |

**关键优势**:
- ✅ Azure提供**免费5小时/月**（Whisper没有）
- ✅ Azure支持**1GB文件**（Whisper仅25MB）
- ✅ 付费价格**完全相同** ($0.006/分钟)

**推荐策略**:
1. **启动阶段**: 使用Azure Free F0（每月5小时免费）
2. **增长阶段**: 继续使用Free F0 + Whisper组合（免费额度用完后自动切到Whisper）
3. **规模化**: 升级到Azure Standard S0（当月使用>5小时且需要处理大文件时）

## 6. 常见问题

**Q: 我必须配置Azure吗？**
A: 不是必须的。如果不配置，服务仍然可以处理大多数视频（≤50分钟）。但对于长视频（>60分钟），强烈建议配置Azure。

**Q: Free F0 tier有什么限制？**
A:
- 每月5小时转录时间（300分钟）
- 超过限制后请求会失败（不会自动扣费）
- 可以处理最大1GB的单个文件
- 与付费版质量完全相同

**Q: 超过Free tier限制怎么办？**
A: 有两个选择：
1. **等到下月重置**（推荐小规模使用）
2. **升级到Standard S0**（需要时再升级，Azure Portal一键切换）

**Q: 新用户的$200免费额度呢？**
A:
- $200额度可以用于所有Azure服务（不限于Speech）
- 如果选择付费tier (Standard S0)，会从$200额度扣除
- **建议**: 先用Free F0 tier，完全不消耗$200额度！

**Q: 支持哪些区域？**
A: 推荐区域:
- **美国**: eastus, westus2
- **亚洲**: southeastasia, eastasia
- **欧洲**: westeurope, northeurope

完整列表: https://learn.microsoft.com/en-us/azure/ai-services/speech-service/regions

**Q: 如何监控使用量？**
A: Azure Portal → 你的Speech资源 → "Monitoring" → "Metrics"
