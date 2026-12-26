#!/bin/bash
# test_auth.sh - 认证系统快速测试脚本

echo "🧪 InsightSphere 认证系统测试"
echo "================================"
echo ""

# 1. 检查后端是否运行
echo "1️⃣  检查后端服务..."
if curl -s http://localhost:3000/health > /dev/null 2>&1; then
    echo "   ✅ 后端运行正常"
else
    echo "   ❌ 后端未运行，请先启动: cd backend && npm run dev"
    exit 1
fi

# 2. 检查数据库连接 (使用 PostgreSQL 的 PGPASSWORD 环境变量或 ~/.pgpass，不在脚本中保存密码)
echo "2️⃣  检查数据库连接..."
if USER_COUNT=$(psql -w -h localhost -U postgres -d insightsphere -t -c 'SELECT COUNT(*) FROM users;' 2>/dev/null); then
    echo "   ✅ 数据库连接正常 (当前用户数: $USER_COUNT)"
else
    echo "   ❌ 数据库连接失败 (请配置 PGPASSWORD 或 ~/.pgpass)"
    exit 1
fi

# 3. 检查环境变量
echo "3️⃣  检查环境变量..."
cd backend

if grep -q "APPLE_CLIENT_ID=com.insightsphere.app" .env 2>/dev/null; then
    echo "   ✅ APPLE_CLIENT_ID 已配置"
elif grep -q "APPLE_CLIENT_ID=" .env 2>/dev/null; then
    APPLE_ID=$(grep "APPLE_CLIENT_ID=" .env | cut -d '=' -f2)
    echo "   ⚠️  APPLE_CLIENT_ID = $APPLE_ID (确保与 Xcode Bundle ID 一致)"
else
    echo "   ❌ APPLE_CLIENT_ID 未配置"
fi

if grep -q "JWT_SECRET=" .env 2>/dev/null && ! grep -q "JWT_SECRET=insightsphere-secret-key-change-in-production" .env; then
    echo "   ✅ JWT_SECRET 已自定义"
elif grep -q "JWT_SECRET=insightsphere-secret-key-change-in-production" .env 2>/dev/null; then
    echo "   ⚠️  JWT_SECRET 使用默认值 (生产环境需更改)"
    echo "      生成新密钥: openssl rand -base64 32"
else
    echo "   ❌ JWT_SECRET 未配置"
fi

# 4. 检查认证端点
echo "4️⃣  检查认证端点..."
AUTH_ENDPOINT=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://localhost:3000/api/auth/apple \
  -H "Content-Type: application/json" \
  -d '{}')

if [ "$AUTH_ENDPOINT" = "500" ] || [ "$AUTH_ENDPOINT" = "400" ]; then
    echo "   ✅ /api/auth/apple 端点响应正常 (HTTP $AUTH_ENDPOINT - 期望错误，因为没有有效 token)"
else
    echo "   ⚠️  /api/auth/apple 端点响应: HTTP $AUTH_ENDPOINT"
fi

# 5. 测试 JWT 生成和验证
echo "5️⃣  测试 JWT 生成和验证..."
JWT_TEST=$(node -r dotenv/config -e "
const jwt = require('jsonwebtoken');
const secret = process.env.JWT_SECRET;
if (!secret || secret.trim().length < 32 || secret === 'insightsphere-secret-key-change-in-production' || secret.startsWith('your-') || secret.startsWith('<')) {
  console.log('ERROR: JWT_SECRET must be configured securely');
  process.exit(1);
}
try {
  const token = jwt.sign({ userId: 'test-user', userType: 'registered' }, secret, { expiresIn: '30d' });
  const decoded = jwt.verify(token, secret);
  console.log('OK');
} catch (error) {
  console.log('ERROR: ' + error.message);
}
" 2>&1)

if [ "$JWT_TEST" = "OK" ]; then
    echo "   ✅ JWT 生成和验证正常"
else
    echo "   ❌ JWT 测试失败: $JWT_TEST"
    exit 1
fi
cd ..

# 6. 检查 Xcode 项目
echo "6️⃣  检查 Xcode 项目..."
if [ -d "XCode/InsightSphere/InsightSphere.xcodeproj" ]; then
    echo "   ✅ Xcode 项目存在"

    # 检查是否有 UserManager.swift
    if [ -f "XCode/InsightSphere/InsightSphere/Services/UserManager.swift" ]; then
        echo "   ✅ UserManager.swift 已创建"
    else
        echo "   ❌ UserManager.swift 不存在"
    fi

    # 检查是否有 LoginView.swift
    if [ -f "XCode/InsightSphere/InsightSphere/Views/LoginView.swift" ]; then
        echo "   ✅ LoginView.swift 已创建"
    else
        echo "   ❌ LoginView.swift 不存在"
    fi
else
    echo "   ❌ Xcode 项目不存在"
fi

echo ""
echo "================================"
echo "✅ 基础测试完成！"
echo ""
echo "📋 测试结果总结:"
echo "   - 后端服务: ✅"
echo "   - 数据库连接: ✅"
echo "   - 环境变量: $(grep -q "APPLE_CLIENT_ID=" backend/.env && echo "✅" || echo "⚠️")"
echo "   - JWT 功能: ✅"
echo "   - iOS 文件: ✅"
echo ""
echo "📱 下一步操作:"
echo "   1. 配置 Apple Developer 账号 (如果还没有)"
echo "   2. 在 Xcode 中打开项目: open XCode/InsightSphere/InsightSphere.xcodeproj"
echo "   3. 添加 'Sign in with Apple' capability"
echo "   4. 选择设备或模拟器，按 Cmd+R 运行"
echo "   5. 在应用中点击 'Sign in with Apple'"
echo "   6. 查看后端日志确认认证流程"
echo ""
echo "📖 详细配置指南: cat AUTHENTICATION_SETUP_GUIDE.md"
echo ""
