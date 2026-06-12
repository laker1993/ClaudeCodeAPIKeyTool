import Cocoa

// MARK: - 应用入口
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()

// MARK: - AppDelegate
class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var urlField: NSTextField!
    var keyField: NSTextField!
    var statusLabel: NSTextField!
    var injectButton: NSButton!
    var checkButton: NSButton!
    var clearButton: NSButton!
    var eyeButton: NSButton!
    var isKeyVisible = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenu()
        setupWindow()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    // MARK: - 菜单栏
    func setupMenu() {
        let mainMenu = NSMenu()

        // 应用菜单
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "关于 Claude Code API Key 工具", action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: "退出", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu

        app.mainMenu = mainMenu
    }

    // MARK: - 窗口和UI
    func setupWindow() {
        // 窗口尺寸
        let windowWidth: CGFloat = 520
        let windowHeight: CGFloat = 420

        // 屏幕居中
        let screenFrame = NSScreen.main?.frame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let windowRect = NSRect(
            x: (screenFrame.width - windowWidth) / 2,
            y: (screenFrame.height - windowHeight) / 2,
            width: windowWidth,
            height: windowHeight
        )

        // 创建窗口
        window = NSWindow(
            contentRect: windowRect,
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Claude Code API Key 注入工具"
        window.backgroundColor = NSColor(red: 0.96, green: 0.96, blue: 0.97, alpha: 1.0)

        // 主容器
        let contentView = NSView(frame: window.contentView!.bounds)
        contentView.wantsLayer = true
        window.contentView = contentView

        var y: CGFloat = windowHeight - 50

        // ===== 标题 =====
        let titleLabel = createLabel(
            text: "🔑 Claude Code API Key 注入工具",
            frame: NSRect(x: 30, y: y, width: 460, height: 30),
            fontSize: 18,
            bold: true,
            alignment: .center
        )
        contentView.addSubview(titleLabel)
        y -= 40

        // 分隔线
        let separator1 = NSBox(frame: NSRect(x: 30, y: y, width: 460, height: 1))
        separator1.boxType = .separator
        contentView.addSubview(separator1)
        y -= 30

        // ===== API 端点地址 =====
        let urlLabel = createLabel(
            text: "API 端点地址 (Base URL):",
            frame: NSRect(x: 30, y: y, width: 460, height: 20),
            fontSize: 13,
            bold: true
        )
        contentView.addSubview(urlLabel)
        y -= 30

        urlField = NSTextField(frame: NSRect(x: 30, y: y, width: 460, height: 28))
        urlField.placeholderString = "https://api.example.com（留空使用官方地址）"
        urlField.font = NSFont.systemFont(ofSize: 13)
        urlField.bezelStyle = .roundedBezel
        contentView.addSubview(urlField)
        y -= 22

        let urlHint = createLabel(
            text: "💡 如果使用 Claude 官方 API，此项留空即可",
            frame: NSRect(x: 30, y: y, width: 460, height: 16),
            fontSize: 11,
            color: NSColor.secondaryLabelColor
        )
        contentView.addSubview(urlHint)
        y -= 35

        // ===== API Key =====
        let keyLabel = createLabel(
            text: "API Key:",
            frame: NSRect(x: 30, y: y, width: 460, height: 20),
            fontSize: 13,
            bold: true
        )
        contentView.addSubview(keyLabel)
        y -= 30

        // API Key 输入框 + 显示/隐藏按钮的容器
        let keyContainer = NSView(frame: NSRect(x: 30, y: y, width: 460, height: 28))

        keyField = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 420, height: 28))
        keyField.placeholderString = "sk-ant-xxxxxxxxxxxxx"
        keyField.font = NSFont.systemFont(ofSize: 13)
        keyField.bezelStyle = .roundedBezel
        keyContainer.addSubview(keyField)

        eyeButton = NSButton(frame: NSRect(x: 425, y: 0, width: 35, height: 28))
        eyeButton.title = "👁"
        eyeButton.bezelStyle = .rounded
        eyeButton.target = self
        eyeButton.action = #selector(toggleKeyVisibility)
        eyeButton.toolTip = "显示/隐藏 API Key"
        keyContainer.addSubview(eyeButton)

        contentView.addSubview(keyContainer)
        y -= 22

        let keyHint = createLabel(
            text: "💡 请输入你的 Anthropic API Key",
            frame: NSRect(x: 30, y: y, width: 460, height: 16),
            fontSize: 11,
            color: NSColor.secondaryLabelColor
        )
        contentView.addSubview(keyHint)
        y -= 45

        // ===== 按钮区域 =====
        let buttonWidth: CGFloat = 140
        let buttonGap: CGFloat = 20
        let totalButtonsWidth = buttonWidth * 3 + buttonGap * 2
        let buttonStartX = (windowWidth - totalButtonsWidth) / 2

        // 注入按钮
        injectButton = NSButton(frame: NSRect(x: buttonStartX, y: y, width: buttonWidth, height: 36))
        injectButton.title = "💉 注入环境"
        injectButton.bezelStyle = .rounded
        injectButton.font = NSFont.systemFont(ofSize: 13, weight: .medium)
        injectButton.target = self
        injectButton.action = #selector(injectAction)
        injectButton.keyEquivalent = "\r"  // 回车键快捷键
        contentView.addSubview(injectButton)

        // 检查按钮
        checkButton = NSButton(frame: NSRect(x: buttonStartX + buttonWidth + buttonGap, y: y, width: buttonWidth, height: 36))
        checkButton.title = "🔍 检查生效"
        checkButton.bezelStyle = .rounded
        checkButton.font = NSFont.systemFont(ofSize: 13, weight: .medium)
        checkButton.target = self
        checkButton.action = #selector(checkAction)
        contentView.addSubview(checkButton)

        // 清除按钮
        clearButton = NSButton(frame: NSRect(x: buttonStartX + (buttonWidth + buttonGap) * 2, y: y, width: buttonWidth, height: 36))
        clearButton.title = "🗑️ 清除配置"
        clearButton.bezelStyle = .rounded
        clearButton.font = NSFont.systemFont(ofSize: 13, weight: .medium)
        clearButton.target = self
        clearButton.action = #selector(clearAction)
        contentView.addSubview(clearButton)
        y -= 50

        // ===== 状态显示 =====
        let statusBoxLabel = createLabel(
            text: "状态:",
            frame: NSRect(x: 30, y: y, width: 460, height: 20),
            fontSize: 13,
            bold: true
        )
        contentView.addSubview(statusBoxLabel)
        y -= 55

        // 状态背景框
        let statusBg = NSView(frame: NSRect(x: 30, y: y, width: 460, height: 45))
        statusBg.wantsLayer = true
        statusBg.layer?.backgroundColor = NSColor.white.cgColor
        statusBg.layer?.cornerRadius = 6
        statusBg.layer?.borderWidth = 1
        statusBg.layer?.borderColor = NSColor.separatorColor.cgColor
        contentView.addSubview(statusBg)

        statusLabel = createLabel(
            text: "⏳ 等待操作...",
            frame: NSRect(x: 40, y: y + 10, width: 440, height: 25),
            fontSize: 13,
            color: NSColor.secondaryLabelColor
        )
        contentView.addSubview(statusLabel)
        y -= 35

        // ===== 底部提示 =====
        let bottomHint = createLabel(
            text: "⚠️ 注入后需要重启 Claude Code 和终端才能生效",
            frame: NSRect(x: 30, y: y, width: 460, height: 16),
            fontSize: 11,
            color: NSColor.systemOrange,
            alignment: .center
        )
        contentView.addSubview(bottomHint)

        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    // MARK: - 辅助方法：创建标签
    func createLabel(text: String, frame: NSRect, fontSize: CGFloat, bold: Bool = false, color: NSColor? = nil, alignment: NSTextAlignment = .left) -> NSTextField {
        let label = NSTextField(frame: frame)
        label.stringValue = text
        label.isEditable = false
        label.isBordered = false
        label.drawsBackground = false
        label.font = bold ? NSFont.boldSystemFont(ofSize: fontSize) : NSFont.systemFont(ofSize: fontSize)
        label.textColor = color ?? NSColor.labelColor
        label.alignment = alignment
        label.maximumNumberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        return label
    }

    // MARK: - 显示/隐藏 API Key
    @objc func toggleKeyVisibility() {
        let key = keyField.stringValue
        if isKeyVisible {
            // 切换为密码框
            let secureField = NSSecureTextField(frame: keyField.frame)
            secureField.stringValue = key
            secureField.placeholderString = "sk-ant-xxxxxxxxxxxxx"
            secureField.font = NSFont.systemFont(ofSize: 13)
            secureField.bezelStyle = .roundedBezel
            keyField.superview?.addSubview(secureField)
            keyField.removeFromSuperview()
            keyField = secureField
            eyeButton.title = "👁"
            isKeyVisible = false
        } else {
            // 切换为明文框
            let plainField = NSTextField(frame: keyField.frame)
            plainField.stringValue = key
            plainField.placeholderString = "sk-ant-xxxxxxxxxxxxx"
            plainField.font = NSFont.systemFont(ofSize: 13)
            plainField.bezelStyle = .roundedBezel
            keyField.superview?.addSubview(plainField)
            keyField.removeFromSuperview()
            keyField = plainField
            eyeButton.title = "🔒"
            isKeyVisible = true
        }
    }

    // MARK: - 注入操作
    @objc func injectAction() {
        let apiKey = keyField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let baseURL = urlField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)

        // 验证 API Key
        guard !apiKey.isEmpty else {
            updateStatus("❌ 请输入 API Key", color: .systemRed)
            showAlert(title: "提示", message: "请先输入 API Key！")
            return
        }

        // 读取现有 zshrc 内容
        let zshrcPath = NSString(string:"~/.zshrc").expandingTildeInPath
        var existingContent = ""
        if FileManager.default.fileExists(atPath: zshrcPath) {
            existingContent = (try? String(contentsOfFile: zshrcPath, encoding: .utf8)) ?? ""
        }

        // 移除旧的注入内容
        var lines = existingContent.components(separatedBy: "\n")
        lines.removeAll { line in
            line.contains("# Claude Code API Key Tool - START") ||
            line.contains("ANTHROPIC_API_KEY=") ||
            line.contains("ANTHROPIC_BASE_URL=") ||
            line.contains("# Claude Code API Key Tool - END")
        }

        // 构建新的注入内容
        var injectLines: [String] = []
        injectLines.append("")
        injectLines.append("# Claude Code API Key Tool - START")
        injectLines.append("export ANTHROPIC_API_KEY=\"\(apiKey)\"")
        if !baseURL.isEmpty {
            injectLines.append("export ANTHROPIC_BASE_URL=\"\(baseURL)\"")
        }
        injectLines.append("# Claude Code API Key Tool - END")
        injectLines.append("")

        // 合并内容
        let newContent = lines.joined(separator: "\n") + injectLines.joined(separator: "\n")

        // 写入文件
        do {
            try newContent.write(toFile: zshrcPath, atomically: true, encoding: .utf8)
            updateStatus("✅ 注入成功！请重启终端和 Claude Code", color: .systemGreen)
            showAlert(title: "注入成功", message: "API Key 已写入 ~/.zshrc\n\n请重启终端和 Claude Code 以使配置生效。")
        } catch {
            updateStatus("❌ 写入失败: \(error.localizedDescription)", color: .systemRed)
            showAlert(title: "注入失败", message: "写入 ~/.zshrc 时出错：\(error.localizedDescription)")
        }
    }

    // MARK: - 检查操作
    @objc func checkAction() {
        let zshrcPath = NSString(string:"~/.zshrc").expandingTildeInPath

        guard FileManager.default.fileExists(atPath: zshrcPath) else {
            updateStatus("❌ 未找到 ~/.zshrc 文件", color: .systemRed)
            return
        }

        guard let content = try? String(contentsOfFile: zshrcPath, encoding: .utf8) else {
            updateStatus("❌ 无法读取 ~/.zshrc 文件", color: .systemRed)
            return
        }

        // 检查是否有注入标记
        guard content.contains("# Claude Code API Key Tool - START") else {
            updateStatus("❌ 未检测到注入配置，请先点击「注入环境」", color: .systemRed)
            return
        }

        // 提取注入的值
        var foundKey = false
        var foundURL = false
        var keyValue = ""
        var urlValue = ""

        for line in content.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("export ANTHROPIC_API_KEY=") {
                foundKey = true
                keyValue = extractValue(from: trimmed)
            }
            if trimmed.hasPrefix("export ANTHROPIC_BASE_URL=") {
                foundURL = true
                urlValue = extractValue(from: trimmed)
            }
        }

        if foundKey {
            // 显示部分 Key（隐藏中间部分）
            let maskedKey = maskKey(keyValue)
            var msg = "✅ API Key 已注入: \(maskedKey)"
            if foundURL {
                msg += "\n✅ Base URL 已注入: \(urlValue)"
            }
            updateStatus(msg, color: .systemGreen)

            // 尝试测试 API 连通性
            testAPIConnectivity(baseURL: urlValue, apiKey: keyValue)
        } else {
            updateStatus("⚠️ 检测到注入标记，但未找到有效的 API Key", color: .systemOrange)
        }
    }

    // MARK: - 测试 API 连通性
    func testAPIConnectivity(baseURL: String, apiKey: String) {
        let testURL = baseURL.isEmpty ? "https://api.anthropic.com" : baseURL
        // 去掉末尾斜杠
        let cleanURL = testURL.hasSuffix("/") ? String(testURL.dropLast()) : testURL
        let endpoint = cleanURL + "/v1/messages"

        guard let url = URL(string: endpoint) else {
            DispatchQueue.main.async {
                self.appendStatus("\n⚠️ URL 格式不正确，跳过连通性测试")
            }
            return
        }

        DispatchQueue.main.async {
            self.appendStatus("\n🔄 正在测试 API 连通性...")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.timeoutInterval = 10

        let body: [String: Any] = [
            "model": "claude-haiku-4-5-20251001",
            "max_tokens": 10,
            "messages": [["role": "user", "content": "hi"]]
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        let task = URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.appendStatus("\n⚠️ 连通性测试失败: \(error.localizedDescription)")
                    return
                }

                if let httpResponse = response as? HTTPURLResponse {
                    switch httpResponse.statusCode {
                    case 200:
                        self?.appendStatus("\n✅ API 连通性测试通过！")
                    case 401:
                        self?.appendStatus("\n❌ API Key 无效（401 未授权）")
                    case 403:
                        self?.appendStatus("\n❌ API Key 权限不足（403 禁止访问）")
                    case 404:
                        self?.appendStatus("\n⚠️ API 端点未找到（404），请检查 Base URL")
                    case 429:
                        self?.appendStatus("\n⚠️ 请求过于频繁（429），但 API Key 有效")
                    default:
                        self?.appendStatus("\n⚠️ API 返回状态码: \(httpResponse.statusCode)")
                    }
                }
            }
        }
        task.resume()
    }

    // MARK: - 清除操作
    @objc func clearAction() {
        let zshrcPath = NSString(string:"~/.zshrc").expandingTildeInPath

        guard FileManager.default.fileExists(atPath: zshrcPath) else {
            updateStatus("ℹ️ ~/.zshrc 文件不存在，无需清除", color: .secondaryLabelColor)
            return
        }

        guard let content = try? String(contentsOfFile: zshrcPath, encoding: .utf8) else {
            updateStatus("❌ 无法读取 ~/.zshrc 文件", color: .systemRed)
            return
        }

        guard content.contains("# Claude Code API Key Tool - START") else {
            updateStatus("ℹ️ 未检测到注入配置，无需清除", color: .secondaryLabelColor)
            return
        }

        // 移除注入内容
        let lines = content.components(separatedBy: "\n")
        var newLines: [String] = []
        var inBlock = false

        for line in lines {
            if line.contains("# Claude Code API Key Tool - START") {
                inBlock = true
                continue
            }
            if line.contains("# Claude Code API Key Tool - END") {
                inBlock = false
                continue
            }
            if !inBlock {
                // 也移除独立的 ANTHROPIC_ 行（以防用户手动添加过）
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                if trimmed.hasPrefix("export ANTHROPIC_API_KEY=") || trimmed.hasPrefix("export ANTHROPIC_BASE_URL=") {
                    continue
                }
                newLines.append(line)
            }
        }

        let newContent = newLines.joined(separator: "\n")

        do {
            try newContent.write(toFile: zshrcPath, atomically: true, encoding: .utf8)
            updateStatus("✅ 配置已清除", color: .systemGreen)
            showAlert(title: "清除成功", message: "已从 ~/.zshrc 中移除 API 配置。\n\n请重启终端和 Claude Code。")
        } catch {
            updateStatus("❌ 清除失败: \(error.localizedDescription)", color: .systemRed)
        }
    }

    // MARK: - 工具方法
    func extractValue(from line: String) -> String {
        // 提取 export KEY="value" 中的 value
        if let startQuote = line.firstIndex(of: "\""),
           let endQuote = line.lastIndex(of: "\""),
           startQuote != endQuote {
            let valueStart = line.index(after: startQuote)
            return String(line[valueStart..<endQuote])
        }
        // 尝试不带引号的情况 export KEY=value
        if let eqIndex = line.firstIndex(of: "=") {
            let valueStart = line.index(after: eqIndex)
            return String(line[valueStart...]).trimmingCharacters(in: .whitespaces)
        }
        return ""
    }

    func maskKey(_ key: String) -> String {
        guard key.count > 10 else { return "****" }
        let prefix = key.prefix(6)
        let suffix = key.suffix(4)
        return "\(prefix)****\(suffix)"
    }

    func updateStatus(_ text: String, color: NSColor) {
        statusLabel.stringValue = text
        statusLabel.textColor = color
    }

    func appendStatus(_ text: String) {
        statusLabel.stringValue += text
    }

    func showAlert(title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .informational
        alert.addButton(withTitle: "好的")
        alert.runModal()
    }
}
