#!/bin/bash

# Google Sign-In 配置脚本
# 此脚本将帮助你完成 Info.plist 和后端环境变量的配置

echo "================================================"
echo "   Google Sign-In 配置助手"
echo "================================================"
echo ""

# 检查是否提供了参数
if [ "$#" -ne 2 ]; then
    echo "❌ 错误：需要提供两个客户端 ID"
    echo ""
    echo "用法："
    echo "  bash configure_google_signin.sh <iOS客户端ID> <Web客户端ID>"
    echo ""
    echo "示例："
    echo "  bash configure_google_signin.sh \\"
    echo "    123456789-abc.apps.googleusercontent.com \\"
    echo "    987654321-xyz.apps.googleusercontent.com"
    echo ""
    echo "请先完成 Google Cloud Console 配置，然后再运行此脚本。"
    echo "详细步骤请查看：GOOGLE_CLOUD_SETUP_STEPS.md"
    exit 1
fi

IOS_CLIENT_ID="$1"
WEB_CLIENT_ID="$2"

echo "📋 配置信息："
echo "   iOS 客户端 ID: $IOS_CLIENT_ID"
echo "   Web 客户端 ID: $WEB_CLIENT_ID"
echo ""

# 验证客户端 ID 格式
if [[ ! "$IOS_CLIENT_ID" =~ apps.googleusercontent.com$ ]]; then
    echo "❌ 错误：iOS 客户端 ID 格式不正确"
    echo "   应该以 .apps.googleusercontent.com 结尾"
    exit 1
fi

if [[ ! "$WEB_CLIENT_ID" =~ apps.googleusercontent.com$ ]]; then
    echo "❌ 错误：Web 客户端 ID 格式不正确"
    echo "   应该以 .apps.googleusercontent.com 结尾"
    exit 1
fi

# 提取 URL Scheme（去掉 .apps.googleusercontent.com，加上前缀）
# 例如：123456789-abc.apps.googleusercontent.com → com.googleusercontent.apps.123456789-abc
URL_SCHEME_SUFFIX=$(echo "$IOS_CLIENT_ID" | sed 's/.apps.googleusercontent.com$//')
URL_SCHEME="com.googleusercontent.apps.${URL_SCHEME_SUFFIX}"

echo "📱 自动生成的 URL Scheme: $URL_SCHEME"
echo ""

# ============================================
# 步骤 1: 更新后端 .env 文件
# ============================================

BACKEND_ENV_FILE="backend/.env"

echo "🔧 步骤 1: 配置后端环境变量"
echo "   文件: $BACKEND_ENV_FILE"

if [ ! -f "$BACKEND_ENV_FILE" ]; then
    echo "❌ 错误：找不到 backend/.env 文件"
    exit 1
fi

# 检查是否已经存在 GOOGLE_CLIENT_ID
if grep -q "^GOOGLE_CLIENT_ID=" "$BACKEND_ENV_FILE"; then
    echo "   ⚠️  GOOGLE_CLIENT_ID 已存在，正在更新..."
    # 使用 sed 更新现有配置（macOS 兼容）
    sed -i '' "s|^GOOGLE_CLIENT_ID=.*|GOOGLE_CLIENT_ID=$WEB_CLIENT_ID|" "$BACKEND_ENV_FILE"
else
    echo "   ➕ 添加 GOOGLE_CLIENT_ID 配置..."
    echo "" >> "$BACKEND_ENV_FILE"
    echo "# Google OAuth Configuration" >> "$BACKEND_ENV_FILE"
    echo "GOOGLE_CLIENT_ID=$WEB_CLIENT_ID" >> "$BACKEND_ENV_FILE"
fi

echo "   ✅ 后端配置完成"
echo ""

# ============================================
# 步骤 2: 更新 iOS Info.plist
# ============================================

INFO_PLIST_FILE="XCode/InsightSphere/InsightSphere/Info.plist"

echo "🔧 步骤 2: 配置 iOS Info.plist"
echo "   文件: $INFO_PLIST_FILE"

if [ ! -f "$INFO_PLIST_FILE" ]; then
    echo "❌ 错误：找不到 Info.plist 文件"
    echo "   期望路径: $INFO_PLIST_FILE"
    exit 1
fi

# 创建 Info.plist 的备份
cp "$INFO_PLIST_FILE" "$INFO_PLIST_FILE.backup"
echo "   📦 已创建备份: $INFO_PLIST_FILE.backup"

# 检查是否已经存在 Google 配置
if grep -q "GIDClientID" "$INFO_PLIST_FILE"; then
    echo "   ⚠️  Info.plist 中已存在 Google 配置"
    echo "   请手动检查和更新以下配置："
    echo "   - GIDClientID: $IOS_CLIENT_ID"
    echo "   - GIDServerClientID: $WEB_CLIENT_ID"
    echo "   - CFBundleURLSchemes: $URL_SCHEME"
    echo ""
else
    echo "   ➕ 添加 Google 配置到 Info.plist..."

    # 在 </dict></plist> 之前插入 Google 配置
    # 使用 Python 来处理 XML（更安全）
    python3 << EOF
import plistlib
import sys

plist_file = "$INFO_PLIST_FILE"

try:
    # 读取现有的 plist
    with open(plist_file, 'rb') as f:
        plist = plistlib.load(f)

    # 添加 Google 配置
    plist['GIDClientID'] = "$IOS_CLIENT_ID"
    plist['GIDServerClientID'] = "$WEB_CLIENT_ID"

    # 添加 URL Scheme
    if 'CFBundleURLTypes' not in plist:
        plist['CFBundleURLTypes'] = []

    # 检查是否已存在 Google URL Scheme
    google_scheme_exists = False
    for url_type in plist['CFBundleURLTypes']:
        if 'CFBundleURLSchemes' in url_type:
            for scheme in url_type['CFBundleURLSchemes']:
                if 'googleusercontent' in scheme:
                    google_scheme_exists = True
                    break

    if not google_scheme_exists:
        plist['CFBundleURLTypes'].append({
            'CFBundleTypeRole': 'Editor',
            'CFBundleURLSchemes': ["$URL_SCHEME"]
        })

    # 写回文件
    with open(plist_file, 'wb') as f:
        plistlib.dump(plist, f)

    print("   ✅ Info.plist 配置完成")

except Exception as e:
    print(f"   ❌ 错误：{e}")
    print("   请手动配置 Info.plist")
    sys.exit(1)
EOF

fi

echo ""

# ============================================
# 完成总结
# ============================================

echo "================================================"
echo "   ✅ 配置完成！"
echo "================================================"
echo ""
echo "📋 配置摘要："
echo ""
echo "1️⃣ 后端配置 (backend/.env):"
echo "   GOOGLE_CLIENT_ID=$WEB_CLIENT_ID"
echo ""
echo "2️⃣ iOS 配置 (Info.plist):"
echo "   GIDClientID: $IOS_CLIENT_ID"
echo "   GIDServerClientID: $WEB_CLIENT_ID"
echo "   CFBundleURLSchemes: $URL_SCHEME"
echo ""
echo "📝 后续步骤："
echo ""
echo "1. 在 Xcode 中打开项目："
echo "   open XCode/InsightSphere/InsightSphere.xcodeproj"
echo ""
echo "2. 确认 Info.plist 中的配置正确"
echo ""
echo "3. 重新编译并运行应用（Cmd + R）"
echo ""
echo "4. 点击 'Using Google 登录' 按钮测试"
echo ""
echo "5. 如果后端正在运行，需要重启以加载新的环境变量："
echo "   cd backend && npm run dev"
echo ""
echo "================================================"
echo ""
echo "🔍 验证配置："
echo ""
echo "查看后端配置："
echo "  grep GOOGLE_CLIENT_ID backend/.env"
echo ""
echo "查看 Info.plist 配置："
echo "  plutil -p $INFO_PLIST_FILE | grep -A 2 GID"
echo ""
echo "如需恢复 Info.plist 备份："
echo "  cp $INFO_PLIST_FILE.backup $INFO_PLIST_FILE"
echo ""
echo "================================================"
