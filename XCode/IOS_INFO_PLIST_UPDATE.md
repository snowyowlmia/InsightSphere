# iOS Info.plist 配置更新

## 问题诊断

"no such process" 错误可能是以下原因之一：

1. **App Transport Security (ATS) 阻止HTTP请求**
2. **iOS模拟器网络权限问题**
3. **localhost解析问题**

## 解决方案：更新 Info.plist

### 方法1: 在Xcode中手动添加（推荐）

1. **打开项目设置**
   - 在Xcode左侧，点击蓝色的 `InsightSphere` 项目图标
   - 选择 `InsightSphere` Target
   - 点击 `Info` 标签页

2. **添加 App Transport Security 配置**
   - 找到 `Custom iOS Target Properties`
   - 点击 `+` 添加新行
   - 输入: `App Transport Security Settings`
   - 类型自动为 `Dictionary`
   - 展开这一行，点击旁边的 `+`

3. **允许 Localhost 连接**
   - 在 `App Transport Security Settings` 下添加:
     - Key: `Allow Arbitrary Loads in Web Content`
     - Type: `Boolean`
     - Value: `YES` (勾选)

4. **添加 localhost 例外**
   - 在 `App Transport Security Settings` 下再添加:
     - Key: `Exception Domains`
     - Type: `Dictionary`
   - 展开 `Exception Domains`，添加:
     - Key: `localhost`
     - Type: `Dictionary`
   - 展开 `localhost`，添加:
     - Key: `NSExceptionAllowsInsecureHTTPLoads`
     - Type: `Boolean`
     - Value: `YES`

### 方法2: 直接编辑 Info.plist XML

找到项目中的 `Info.plist` 文件，添加以下配置：

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
    <key>NSExceptionDomains</key>
    <dict>
        <key>localhost</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <true/>
        </dict>
    </dict>
</dict>
```

### Info.plist 文件路径

通常在：
```
/Users/yululiu/Documents/InsightSphere/XCode/InsightSphere/InsightSphere/Info.plist
```

---

## 其他可能的解决方案

### 如果上述方法不work，尝试以下步骤：

### 1. 检查 Xcode 控制台完整错误

在Xcode底部控制台查看完整错误信息，特别关注：
- `URLSession` 错误
- `NSURLError` 相关信息
- 任何 `POSIX` 错误代码

### 2. 测试网络连接

在 `HomeView.swift` 中添加打印语句：

```swift
private func generateInsight() {
    print("🔍 DEBUG: Starting request to \(service.baseURL)")

    // ... 现有代码
}
```

### 3. 尝试使用 127.0.0.1 代替 localhost

修改 `InsightService.swift`:

```swift
// 从
private let baseURL = "http://localhost:3000/api"

// 改为
private let baseURL = "http://127.0.0.1:3000/api"
```

---

## 验证配置

配置完成后：

1. **Clean Build** (Cmd + Shift + K)
2. **重新运行** (Cmd + R)
3. **点击"生成洞见"按钮**
4. **查看 Xcode 控制台输出**

如果看到网络请求日志（URL, Method等），说明配置成功。

---

## 预期结果

配置正确后，iOS应用应该能够：
- ✅ 成功连接到 `http://localhost:3000`
- ✅ 发送 POST 请求到 `/api/insights/generate`
- ✅ 接收并解析 JSON 响应
- ✅ 显示结果卡片

---

**请先尝试方法1，然后告诉我结果！**
