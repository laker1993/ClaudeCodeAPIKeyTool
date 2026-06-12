#!/bin/bash
# ============================================
# Claude Code API Key 工具 - 一键安装脚本
# ============================================

clear
echo "=========================================="
echo "  🔑 Claude Code API Key 工具 - 安装程序"
echo "=========================================="
echo ""

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
APP_NAME="ClaudeCodeAPIKeyTool.app"
APP_SOURCE="${SCRIPT_DIR}/${APP_NAME}"
APP_DEST="/Applications/${APP_NAME}"

# 检查应用是否存在
if [ ! -d "$APP_SOURCE" ]; then
    echo "❌ 未找到 ${APP_NAME}"
    echo "   请确保此脚本和 ${APP_NAME} 在同一目录下"
    echo ""
    read -p "按回车键退出..."
    exit 1
fi

echo "📋 安装信息："
echo "   来源: ${APP_SOURCE}"
echo "   目标: ${APP_DEST}"
echo ""

# 复制到 Applications
echo "📦 正在复制应用到 Applications 文件夹..."
if [ -d "$APP_DEST" ]; then
    echo "   ⚠️  已存在旧版本，将被覆盖"
    rm -rf "$APP_DEST"
fi
cp -R "$APP_SOURCE" "$APP_DEST"

# 移除隔离属性（解决 Gatekeeper 问题）
echo "🔓 正在解除安全限制..."
xattr -cr "$APP_DEST"

# 设置执行权限
echo "🔧 正在设置权限..."
chmod +x "${APP_DEST}/Contents/MacOS/ClaudeCodeAPIKeyTool"

echo ""
echo "✅ 安装完成！"
echo ""
echo "🚀 正在启动应用..."
open "$APP_DEST"

echo ""
echo "=========================================="
echo "  后续你可以从 Launchpad 或 Applications"
echo "  文件夹直接打开此应用"
echo "=========================================="
echo ""
read -p "按回车键关闭此窗口..."
