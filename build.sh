#!/bin/bash
set -e

# ============================================
# Claude Code API Key 注入工具 - 编译打包脚本
# ============================================

APP_NAME="ClaudeCodeAPIKeyTool"
BUILD_DIR="build"
APP_BUNDLE="${BUILD_DIR}/${APP_NAME}.app"

echo "🔨 开始编译 ${APP_NAME}..."
echo ""

# 清理旧的构建
if [ -d "$BUILD_DIR" ]; then
    echo "🧹 清理旧的构建目录..."
    rm -rf "$BUILD_DIR"
fi

# 创建 .app 包结构
echo "📁 创建 .app 包结构..."
mkdir -p "${APP_BUNDLE}/Contents/MacOS"
mkdir -p "${APP_BUNDLE}/Contents/Resources"

# 编译 Swift 代码
echo "⚙️  编译 Swift 代码..."
swiftc \
    -o "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}" \
    -target arm64-apple-macos11.0 \
    Sources/AppDelegate.swift \
    -framework Cocoa \
    -framework Foundation

# 复制 Info.plist 和图标
echo "📋 复制配置文件和图标..."
cp Resources/Info.plist "${APP_BUNDLE}/Contents/"
if [ -f "Resources/AppIcon.icns" ]; then
    cp Resources/AppIcon.icns "${APP_BUNDLE}/Contents/Resources/"
fi

# 签名应用（ad-hoc 签名，解决 macOS Gatekeeper "已损坏"问题）
echo "🔏 签名应用..."
codesign --force --deep --sign - "${APP_BUNDLE}"

echo ""
echo "✅ 编译完成！"
echo ""
echo "📦 应用位置: ${APP_BUNDLE}"
echo ""
echo "🚀 运行方式:"
echo "   方式1: 双击 ${APP_BUNDLE}"
echo "   方式2: open ${APP_BUNDLE}"
echo ""

# 询问是否创建 DMG
read -p "📀 是否创建 DMG 磁盘映像？(y/n): " CREATE_DMG
if [ "$CREATE_DMG" = "y" ] || [ "$CREATE_DMG" = "Y" ]; then
    DMG_NAME="${APP_NAME}.dmg"
    echo ""
    echo "📀 正在创建 DMG..."

    # 清理旧的 DMG
    [ -f "$DMG_NAME" ] && rm "$DMG_NAME"

    # 创建临时目录
    TEMP_DIR=$(mktemp -d)
    cp -R "$APP_BUNDLE" "$TEMP_DIR/"

    # 创建 DMG
    hdiutil create \
        -volname "$APP_NAME" \
        -srcfolder "$TEMP_DIR" \
        -ov \
        -format UDZO \
        "$DMG_NAME"

    # 清理
    rm -rf "$TEMP_DIR"

    echo "✅ DMG 已创建: $(pwd)/${DMG_NAME}"
fi

echo ""
echo "🎉 全部完成！"
