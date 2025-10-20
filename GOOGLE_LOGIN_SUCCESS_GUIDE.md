# ✅ Google 登录成功指南

## 🎉 好消息

你已经成功完成 Google 认证了！错误 "Could not connect to the server" 说明：

1. ✅ Google Sign-In SDK 配置成功
2. ✅ Google 认证成功（你已经授权了）
3. ✅ 应用成功从 Google 跳转回来
4. ❌ 但是无法连接到后端服务器

---

## 🔍 问题原因

你在**真机（iPhone）**上测试，iPhone 需要使用 Mac 的 IP 地址才能连接后端。

**我已经配置好了条件编译**：
- 模拟器：使用 `localhost:3000`
- 真机：使用 `192.168.86.34:3000`（你的 Mac IP）

---

## ✅ 后端状态

我刚刚重启了后端服务，现在状态：

```
✅ 后端正在运行
✅ localhost:3000/health - 正常
✅ 192.168.86.34:3000/health - 正常
✅ 数据库连接 - 正常
```

---

## 🧪 现在请重新测试

### 1. 确保 iPhone 和 Mac 在同一 WiFi

检查：
- Mac WiFi: 系统偏好设置 → 网络
- iPhone WiFi: 设置 → WiFi
- **必须连接到同一个 WiFi 网络**

### 2. 在 iPhone Safari 测试连接

在 iPhone 上打开 Safari，访问：
```
http://192.168.86.34:3000/health
```

**应该看到**：
```json
{
  "status": "ok",
  "timestamp": "...",
  "environment": "development",
  "services": {
    "database": true,
    "transcriptService": true
  }
}
```

**如果看不到**：
- 检查 Mac 防火墙设置
- 确认在同一 WiFi

### 3. 重新运行应用

在 Xcode 中：
```
Cmd + R
```

### 4. 重新测试 Google 登录

1. 点击 "使用 Google 登录"
2. 选择账号 `yululiuwork@gmail.com`
3. 授权
4. 跳转回应用

**应该成功登录！**

---

## 📊 调试信息

### 查看 Xcode 控制台日志

应该看到：
```
✅ Google Sign-In 已配置，Client ID: 829589228131-d0acco2...
✅ 已获取视图控制器: UIHostingController<ContentView>
🔵 开始 Google 登录流程...
✅ Google 登录成功，ID Token: ya29.a0...
正在连接: http://192.168.86.34:3000/api/auth/google
```

### 后端日志应该显示

```
🔵 Google OAuth request received
✅ Google token verified for user: 829589228131
   Email: yululiuwork@gmail.com
✅ Created new user via Google OAuth: <UUID>
```

---

## 🔧 如果还是连接失败

### 检查清单

1. **WiFi 连接**
   - [ ] iPhone 和 Mac 在同一 WiFi
   - [ ] 不是 5G 网络（使用 WiFi）

2. **IP 地址**
   - [ ] Mac IP 是 `192.168.86.34`
   - [ ] iPhone Safari 可以访问 `http://192.168.86.34:3000/health`

3. **防火墙**
   - [ ] Mac 防火墙允许 Node.js 连接
   - [ ] 系统偏好设置 → 安全性与隐私 → 防火墙

4. **后端服务**
   - [ ] 后端正在运行
   - [ ] 端口 3000 没有被其他程序占用

---

## 🆘 防火墙配置

如果 iPhone Safari 无法访问 `http://192.168.86.34:3000/health`：

### 1. 检查防火墙

```bash
# 查看防火墙状态
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# 如果开启了，允许 Node.js
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --add /usr/local/bin/node
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --unblockapp /usr/local/bin/node
```

### 2. 或者临时关闭防火墙测试

系统偏好设置 → 安全性与隐私 → 防火墙 → 关闭防火墙

测试成功后再开启。

---

## 💡 IP 地址变化

如果 Mac 重新连接 WiFi，IP 地址可能会变。

### 查看当前 IP

```bash
ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}'
```

### 如果 IP 变了

需要更新代码中的 IP：
- 文件：`UserManager.swift`
- 位置：`let baseURL = "http://192.168.86.34:3000/api"`
- 改为新的 IP 地址

---

## ✅ 成功标志

登录成功后：

1. **应用界面**
   - ✅ 自动跳转到主界面（MainTabView）
   - ✅ Settings 显示 `yululiuwork@gmail.com`
   - ✅ 显示 "已登录" 状态

2. **控制台日志**
   ```
   ✅ Google 登录成功
   ✅ 用户已创建/登录
   ✅ JWT Token 已保存
   ```

3. **后端日志**
   ```
   ✅ Google token verified
   ✅ Created new user via Google OAuth
   ```

4. **数据库**
   ```bash
   # 查看新用户
   PGPASSWORD="Maomilaoshi123!!" psql -h localhost -U postgres -d insightsphere \
     -c "SELECT id, email, google_id FROM users WHERE email = 'yululiuwork@gmail.com';"
   ```

---

## 🎯 快速测试步骤

1. ✅ 后端已重启并运行
2. 🧪 iPhone Safari 测试：`http://192.168.86.34:3000/health`
3. 📱 Xcode: `Cmd + R` 重新运行应用
4. 🔐 点击 "使用 Google 登录"
5. ✅ 应该成功！

---

**现在在 iPhone Safari 测试连接，然后重新运行应用！** 🚀

如果 Safari 可以访问 health 端点但应用还是连接失败，截图发给我！
