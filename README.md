# 🔑 Claude Code API Key 注入工具

一个简单的 macOS 桌面工具，帮助小白用户一键将 API Key 注入到本地环境，让 Claude Code 桌面版使用自定义 API。

## 📸 界面预览

```
┌──────────────────────────────────────────────┐
│     🔑 Claude Code API Key 注入工具           │
│──────────────────────────────────────────────│
│                                              │
│  API 端点地址 (Base URL):                     │
│  ┌────────────────────────────────────────┐  │
│  │ https://api.example.com               │  │
│  └────────────────────────────────────────┘  │
│                                              │
│  API Key:                                    │
│  ┌────────────────────────────────────────┐  │
│  │ sk-ant-xxxxxxxxxxxx                   │  │
│  └────────────────────────────────────────┘  │
│                                              │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │ 💉 注入  │  │ 🔍 检查  │  │ 🗑️ 清除  │   │
│  └──────────┘  └──────────┘  └──────────┘   │
│                                              │
│  状态: ✅ 已成功注入并生效                     │
└──────────────────────────────────────────────┘
```

## 🚀 快速开始

### 方式一：下载 DMG（推荐）

1. 前往 [Releases](https://github.com/laker1993/ClaudeCodeAPIKeyTool/releases) 页面下载 `ClaudeCodeAPIKeyTool.dmg`
2. 双击打开 DMG
3. **右键点击应用 → 选择「打开」**（首次需要这样操作）
4. 在弹出的对话框中点击「打开」

### 方式二：直接编译运行

```bash
# 1. 进入项目目录
cd ~/ClaudeCodeAPIKeyTool

# 2. 给脚本加执行权限
chmod +x build.sh

# 3. 编译打包
./build.sh

# 4. 运行
open build/ClaudeCodeAPIKeyTool.app
```

## 📖 使用说明

### 第一步：填写配置

1. **API 端点地址**：如果你使用 Claude 官方 API，此项留空；如果使用第三方代理/中转服务，填入对应的 URL
2. **API Key**：填入你的 Anthropic API Key（以 `sk-ant-` 开头）

### 第二步：注入环境

点击 **💉 注入环境** 按钮，工具会自动将配置写入 `~/.zshrc` 文件。

### 第三步：检查生效

点击 **🔍 检查生效** 按钮，工具会：
- 验证配置是否正确写入
- 自动测试 API 连通性
- 显示测试结果

### 第四步：重启生效

**⚠️ 重要：注入后必须重启终端和 Claude Code 才能生效！**

## 🔧 工作原理

工具将以下内容写入 `~/.zshrc`：

```bash
# Claude Code API Key Tool - START
export ANTHROPIC_API_KEY="你的API密钥"
export ANTHROPIC_BASE_URL="你的API地址"  # 可选
# Claude Code API Key Tool - END
```

Claude Code 启动时会自动读取这些环境变量。

## 🗑️ 卸载/清除

1. 打开工具，点击 **🗑️ 清除配置** 按钮
2. 或者手动编辑 `~/.zshrc`，删除 `Claude Code Key Tool` 相关的几行

## ⚠️ 首次打开提示「无法验证开发者」

macOS 会对未签名的应用显示安全警告，这是正常的。解决方法：

**方式一（推荐）：右键打开**
- 在 Finder 中找到应用，**右键点击 → 打开**
- 在弹出的对话框中点击「打开」

**方式二：系统设置**
- 打开 系统设置 → 隐私与安全性
- 往下滚动，找到被阻止的应用
- 点击「仍要打开」

**方式三：终端命令**
```bash
xattr -cr /Applications/ClaudeCodeAPIKeyTool.app
```

## ❓ 常见问题

### Q: 注入后 Claude Code 还是没生效？
A: 请确保：
- 完全退出并重新打开 Claude Code（不是刷新，是退出重开）
- 如果在终端使用 Claude Code，需要打开新的终端窗口

### Q: API 连通性测试失败？
A: 可能原因：
- API Key 无效或过期
- Base URL 地址不正确
- 网络连接问题
- 使用了 VPN/代理但未正确配置

### Q: 这个工具安全吗？
A: 工具只是将配置写入你的本地 `~/.zshrc` 文件，不会上传任何信息到网络。API Key 只存储在你的电脑上。

## 📋 系统要求

- macOS 11.0 (Big Sur) 或更高版本
- Xcode Command Line Tools（用于编译 Swift 代码）

安装 Command Line Tools：
```bash
xcode-select --install
```
