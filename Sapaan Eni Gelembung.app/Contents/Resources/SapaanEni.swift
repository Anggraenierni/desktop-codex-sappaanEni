import AppKit
import WebKit

struct Encouragement {
    let hanzi: String
    let zhuyin: String
}

let encouragements: [Encouragement] = [
    Encouragement(hanzi: "加油！", zhuyin: "ㄐㄧㄚ ㄧㄡˊ"),
    Encouragement(hanzi: "你很棒！", zhuyin: "ㄋㄧˇ ㄏㄣˇ ㄅㄤˋ"),
    Encouragement(hanzi: "慢慢來。", zhuyin: "ㄇㄢˋ ㄇㄢˋ ㄌㄞˊ"),
    Encouragement(hanzi: "別放棄！", zhuyin: "ㄅㄧㄝˊ ㄈㄤˋ ㄑㄧˋ"),
    Encouragement(hanzi: "相信自己！", zhuyin: "ㄒㄧㄤ ㄒㄧㄣˋ ㄗˋ ㄐㄧˇ"),
    Encouragement(hanzi: "你做得到！", zhuyin: "ㄋㄧˇ ㄗㄨㄛˋ ˙ㄉㄜ ㄉㄠˋ"),
    Encouragement(hanzi: "繼續努力！", zhuyin: "ㄐㄧˋ ㄒㄩˋ ㄋㄨˇ ㄌㄧˋ"),
    Encouragement(hanzi: "勇敢向前！", zhuyin: "ㄩㄥˇ ㄍㄢˇ ㄒㄧㄤˋ ㄑㄧㄢˊ"),
    Encouragement(hanzi: "明天會更好！", zhuyin: "ㄇㄧㄥˊ ㄊㄧㄢ ㄏㄨㄟˋ ㄍㄥˋ ㄏㄠˇ"),
    Encouragement(hanzi: "你很勇敢！", zhuyin: "ㄋㄧˇ ㄏㄣˇ ㄩㄥˇ ㄍㄢˇ")
]

let speechBubbleScale: CGFloat = 1.1
let speechBubbleSize = NSSize(width: 164 * speechBubbleScale, height: 70.4)

func randomMessageIndex(count: Int, excluding previous: Int?) -> Int {
    precondition(count > 0)
    guard count > 1, let previous = previous, (0..<count).contains(previous) else {
        return Int.random(in: 0..<count)
    }
    let candidate = Int.random(in: 0..<(count - 1))
    return candidate >= previous ? candidate + 1 : candidate
}

struct AnnotatedCharacter {
    let character: Character
    let zhuyin: String?
}

func annotatedCharacters(_ message: Encouragement) -> [AnnotatedCharacter] {
    let readings = message.zhuyin.split(separator: " ").map(String.init)
    var index = 0
    return message.hanzi.map { character in
        let isHanzi = character.unicodeScalars.contains {
            (0x3400...0x4DBF).contains($0.value) || (0x4E00...0x9FFF).contains($0.value)
        }
        guard isHanzi else { return AnnotatedCharacter(character: character, zhuyin: nil) }
        let reading = index < readings.count ? readings[index] : nil
        index += 1
        return AnnotatedCharacter(character: character, zhuyin: reading)
    }
}

final class SpeechBubbleView: NSView {
    private var message: Encouragement?
    var pointsLeft = false { didSet { needsDisplay = true } }
    override var isFlipped: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.isOpaque = false
        layer?.backgroundColor = NSColor.clear.cgColor
        setAccessibilityElement(true)
        setAccessibilityRole(.staticText)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    func setMessage(_ message: Encouragement) {
        self.message = message
        let accessibilityText = annotatedCharacters(message).map { item in
            item.zhuyin.map { "\(item.character) \($0)" } ?? String(item.character)
        }.joined(separator: " ")
        setAccessibilityLabel(accessibilityText)
        needsDisplay = true
    }

    private func drawAnnotatedMessage(_ message: Encouragement) {
        let items = annotatedCharacters(message)
        let hanziAttributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 13, weight: .semibold),
            .foregroundColor: NSColor(calibratedRed: 0.25, green: 0.19, blue: 0.27, alpha: 1)
        ]
        let zhuyinAttributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 5.6, weight: .medium),
            .foregroundColor: NSColor(calibratedRed: 0.38, green: 0.29, blue: 0.39, alpha: 1)
        ]
        let toneMarks: Set<Character> = ["ˊ", "ˇ", "ˋ", "˙"]
        let gap: CGFloat = 1.3
        let readingWidth: CGFloat = 9.8
        let widths = items.map { item -> CGFloat in
            let width = (String(item.character) as NSString).size(withAttributes: hanziAttributes).width
            return width + (item.zhuyin == nil ? 0 : readingWidth) + gap
        }
        let totalWidth = max(0, widths.reduce(0, +) - gap)
        var x = (pointsLeft ? 18 : 8) + max(0, (138 - totalWidth) / 2)
        let lineY = bounds.midY / speechBubbleScale - 10
        for (item, width) in zip(items, widths) {
            let text = String(item.character) as NSString
            let characterWidth = text.size(withAttributes: hanziAttributes).width
            text.draw(at: NSPoint(x: x, y: lineY), withAttributes: hanziAttributes)
            if let reading = item.zhuyin {
                let symbols = reading.filter { !toneMarks.contains($0) }
                let step: CGFloat = 5.2
                let symbolHeight: CGFloat = 6.7
                let stackHeight = symbolHeight + CGFloat(max(0, symbols.count - 1)) * step
                let top = lineY + max(0, (16 - stackHeight) / 2)
                let readingX = x + characterWidth + 0.4
                for (index, symbol) in symbols.enumerated() {
                    (String(symbol) as NSString).draw(at: NSPoint(x: readingX, y: top + CGFloat(index) * step),
                                                     withAttributes: zhuyinAttributes)
                }
                if let tone = reading.first(where: { toneMarks.contains($0) }) {
                    let toneY = tone == "˙" ? top - 1 : top + max(0, (stackHeight - symbolHeight) / 2)
                    (String(tone) as NSString).draw(at: NSPoint(x: readingX + 5.8, y: toneY),
                                                   withAttributes: zhuyinAttributes)
                }
            }
            x += width
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        NSGraphicsContext.saveGraphicsState()
        let scale = NSAffineTransform()
        scale.scale(by: speechBubbleScale)
        scale.concat()
        defer { NSGraphicsContext.restoreGraphicsState() }
        let bubble = NSBezierPath()
        bubble.move(to: NSPoint(x: 14, y: 4))
        bubble.line(to: NSPoint(x: 140, y: 4))
        bubble.curve(to: NSPoint(x: 154, y: 18), controlPoint1: NSPoint(x: 149, y: 4), controlPoint2: NSPoint(x: 154, y: 9))
        bubble.line(to: NSPoint(x: 154, y: 30))
        bubble.line(to: NSPoint(x: 163, y: 40))
        bubble.line(to: NSPoint(x: 154, y: 49))
        bubble.line(to: NSPoint(x: 154, y: 62))
        bubble.curve(to: NSPoint(x: 140, y: 76), controlPoint1: NSPoint(x: 154, y: 71), controlPoint2: NSPoint(x: 149, y: 76))
        bubble.line(to: NSPoint(x: 14, y: 76))
        bubble.curve(to: NSPoint(x: 1, y: 62), controlPoint1: NSPoint(x: 5, y: 76), controlPoint2: NSPoint(x: 1, y: 71))
        bubble.line(to: NSPoint(x: 1, y: 18))
        bubble.curve(to: NSPoint(x: 14, y: 4), controlPoint1: NSPoint(x: 1, y: 9), controlPoint2: NSPoint(x: 5, y: 4))
        bubble.close()
        if pointsLeft {
            let mirror = NSAffineTransform()
            mirror.translateX(by: 164, yBy: 0)
            mirror.scaleX(by: -1, yBy: 1)
            bubble.transform(using: mirror as AffineTransform)
        }
        let verticalScale = NSAffineTransform()
        verticalScale.scaleX(by: 1, yBy: bounds.height / (80 * speechBubbleScale))
        bubble.transform(using: verticalScale as AffineTransform)
        NSColor(calibratedRed: 1, green: 0.97, blue: 0.91, alpha: 0.97).setFill()
        bubble.fill()
        NSColor(calibratedRed: 0.78, green: 0.66, blue: 0.70, alpha: 0.85).setStroke()
        bubble.lineWidth = 1
        bubble.stroke()
        if let message = message { drawAnnotatedMessage(message) }
    }
}

// Motion uses a slow eased path, updated only while the character is visible.
struct PetPath {
    let start: NSPoint
    let end: NSPoint
    let startTime: TimeInterval
    let duration: TimeInterval

    func point(at time: TimeInterval) -> NSPoint {
        let progress = min(1, max(0, (time - startTime) / duration))
        let eased = (1 - cos(progress * .pi)) / 2
        return NSPoint(x: start.x + (end.x - start.x) * eased,
                       y: start.y + (end.y - start.y) * eased)
    }
}

func boundedOrigin(_ point: NSPoint, size: NSSize, within area: NSRect) -> NSPoint {
    let minX = area.minX
    let minY = area.minY
    let maxX = max(minX, area.maxX - size.width)
    let maxY = max(minY, area.maxY - size.height)
    return NSPoint(x: min(max(point.x, minX), maxX),
                   y: min(max(point.y, minY), maxY))
}

final class PetInteractionView: NSView {
    override var isOpaque: Bool { false }
    var onPress: (() -> Void)?
    var onRelease: ((Bool) -> Void)?
    var onClick: (() -> Void)?
    var onMove: (() -> Void)?
    private var downMouse = NSPoint.zero
    private var downOrigin = NSPoint.zero
    private var didDrag = false

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        guard let window = window else { return }
        downMouse = NSEvent.mouseLocation
        downOrigin = window.frame.origin
        didDrag = false
        onPress?()
    }

    override func mouseDragged(with event: NSEvent) {
        guard let window = window else { return }
        let mouse = NSEvent.mouseLocation
        let dx = mouse.x - downMouse.x
        let dy = mouse.y - downMouse.y
        if hypot(dx, dy) > 3 { didDrag = true }
        guard didDrag else { return }
        let desired = NSPoint(x: downOrigin.x + dx, y: downOrigin.y + dy)
        if let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) ?? NSScreen.screens.first {
            let area = screen.frame
            window.setFrameOrigin(boundedOrigin(desired, size: window.frame.size, within: area))
            onMove?()
        }
    }

    override func mouseUp(with event: NSEvent) {
        if !didDrag {
            onClick?()
        }
        onRelease?(didDrag)
    }
}

final class WidgetDelegate: NSObject, NSApplicationDelegate {
    private var panel: NSPanel!
    private var webView: WKWebView!
    private var statusItem: NSStatusItem!
    private var visibilityItem: NSMenuItem!
    private var motionItem: NSMenuItem!
    private var motionTimer: Timer?
    private var speechTimer: Timer?
    private var speechHideTimer: Timer?
    private var moodTimer: Timer?
    private var displayedMood: String?
    private var preferRight = false
    private var speechPanel: NSPanel!
    private var speechView: SpeechBubbleView!
    private var lastMessageIndex: Int?
    private var path: PetPath?
    private var resumeAt: TimeInterval = 0
    private var isPressed = false
    private var motionPaused = false
    private let widgetSize = NSSize(width: 104, height: 128)
    private let moveInterval: TimeInterval = 60

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        let relatedBundles = ["id.sapaaneni.widget", "id.sapaaneni.widget.gelembung"]
        for identifier in relatedBundles {
            for old in NSRunningApplication.runningApplications(withBundleIdentifier: identifier) {
                if old.processIdentifier != ProcessInfo.processInfo.processIdentifier {
                    old.terminate()
                }
            }
        }
        makePanel()
        makeSpeechPanel()
        makeMenu()
        positionPanel()
        panel.orderFrontRegardless()
        resumeAt = Date.timeIntervalSinceReferenceDate + moveInterval
        updateMotionTimer()
        updateSpeechTimer()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.showMessage()
        }
        NotificationCenter.default.addObserver(self, selector: #selector(screenChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        guard panel != nil else { return false }
        if !panel.isVisible {
            panel.orderFrontRegardless()
            visibilityItem.title = "Sembunyikan karakter"
            path = nil
            resumeAt = Date.timeIntervalSinceReferenceDate + moveInterval
            updateMotionTimer()
            updateSpeechTimer()
        }
        showMessage()
        return false
    }

    private func makePanel() {
        panel = NSPanel(contentRect: NSRect(origin: .zero, size: widgetSize),
                        styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isReleasedWhenClosed = false

        let configuration = WKWebViewConfiguration()

        webView = WKWebView(frame: NSRect(origin: .zero, size: widgetSize), configuration: configuration)
        webView.setValue(false, forKey: "drawsBackground")
        if #available(macOS 12.0, *) { webView.underPageBackgroundColor = .clear }
        webView.wantsLayer = true
        webView.layer?.isOpaque = false
        webView.layer?.backgroundColor = NSColor.clear.cgColor
        webView.autoresizingMask = [.width, .height]
        let interaction = PetInteractionView(frame: NSRect(origin: .zero, size: widgetSize))
        interaction.wantsLayer = true
        interaction.layer?.isOpaque = false
        interaction.layer?.backgroundColor = NSColor.clear.cgColor
        interaction.autoresizingMask = [.width, .height]
        interaction.onPress = { [weak self] in
            guard let self = self else { return }
            self.isPressed = true
            self.path = nil
            self.updateMotionTimer()
        }
        interaction.onRelease = { [weak self] didDrag in
            guard let self = self else { return }
            self.isPressed = false
            if didDrag {
                self.resumeAt = Date.timeIntervalSinceReferenceDate + self.moveInterval
            }
            self.updateMotionTimer()
        }
        interaction.onClick = { [weak self] in
            guard let self = self else { return }
            self.webView.evaluateJavaScript("window.flashLantern && window.flashLantern()", completionHandler: nil)
            self.showMessage()
        }
        interaction.onMove = { [weak self] in self?.positionSpeechBubble() }
        let container = NSView(frame: NSRect(origin: .zero, size: widgetSize))
        container.wantsLayer = true
        container.layer?.isOpaque = false
        container.layer?.backgroundColor = NSColor.clear.cgColor
        container.addSubview(webView)
        container.addSubview(interaction)
        panel.contentView = container
        if let page = Bundle.main.url(forResource: "sapaan", withExtension: "html") {
            webView.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        }
    }

    private func makeSpeechPanel() {
        speechPanel = NSPanel(contentRect: NSRect(origin: .zero, size: speechBubbleSize),
                              styleMask: [.borderless, .nonactivatingPanel],
                              backing: .buffered, defer: false)
        speechPanel.level = .statusBar
        speechPanel.isOpaque = false
        speechPanel.backgroundColor = .clear
        speechPanel.hasShadow = false
        speechPanel.hidesOnDeactivate = false
        speechPanel.ignoresMouseEvents = true
        speechPanel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        speechPanel.isReleasedWhenClosed = false
        speechView = SpeechBubbleView(frame: NSRect(origin: .zero, size: speechBubbleSize))
        speechPanel.contentView = speechView
    }

    private func positionSpeechBubble() {
        guard speechPanel != nil, panel != nil else { return }
        let frame = panel.frame
        let center = NSPoint(x: frame.midX, y: frame.midY)
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(center) }) ?? NSScreen.screens.first else { return }
        let area = screen.visibleFrame
        let rightFits = frame.maxX + speechBubbleSize.width <= area.maxX
        let leftFits = frame.minX - speechBubbleSize.width >= area.minX
        let right = preferRight ? (rightFits || !leftFits) : (!leftFits && rightFits)
        speechView.pointsLeft = right
        let x = right ? frame.maxX : frame.minX - speechBubbleSize.width
        let y = min(max(frame.midY - speechBubbleSize.height / 2, area.minY), max(area.minY, area.maxY - speechBubbleSize.height))
        speechPanel.setFrameOrigin(NSPoint(x: min(max(x, area.minX), max(area.minX, area.maxX - speechBubbleSize.width)), y: y))
    }

    private func updateSpeechForMood(force: Bool = false) {
        guard panel.isVisible, speechPanel.isVisible else { return }
        webView.evaluateJavaScript("['sleepy','energetic','tired','playful','sad','angry'].find(m => document.documentElement.classList.contains('mood-' + m)) || 'neutral'") { [weak self] value, _ in
            guard let self = self, self.panel.isVisible, self.speechPanel.isVisible else { return }
            let mood = value as? String ?? "neutral"
            guard force || self.displayedMood != mood else { return }
            self.displayedMood = mood
            let choices: [Int]
            switch mood {
            case "sleepy", "tired": choices = [2, 8]
            case "energetic": choices = [0, 1, 3, 4, 5, 6, 7, 9]
            case "playful": choices = [1, 5, 9]
            case "sad": choices = [2, 4, 8, 9]
            case "angry": choices = [2, 4, 9]
            default: choices = Array(self.encouragementIndices)
            }
            let available = choices.filter { $0 != self.lastMessageIndex }
            let index = (available.isEmpty ? choices : available).randomElement() ?? 0
            self.lastMessageIndex = index
            self.speechView.setMessage(encouragements[index])
        }
    }

    private var encouragementIndices: Range<Int> { 0..<encouragements.count }

    private func hideSpeechBubble() {
        moodTimer?.invalidate()
        moodTimer = nil
        speechHideTimer?.invalidate()
        speechHideTimer = nil
        if speechPanel.parent === panel {
            panel.removeChildWindow(speechPanel)
        }
        speechPanel.orderOut(nil)
    }

    private func updateSpeechTimer() {
        speechTimer?.invalidate()
        speechTimer = nil
        guard panel.isVisible else {
            hideSpeechBubble()
            return
        }
        let timer = Timer(timeInterval: 60, target: self, selector: #selector(showMessage), userInfo: nil, repeats: true)
        timer.tolerance = 1
        RunLoop.main.add(timer, forMode: .common)
        speechTimer = timer
    }

    @objc private func showMessage() {
        guard panel.isVisible else { return }
        preferRight.toggle()
        positionSpeechBubble()
        if speechPanel.parent !== panel {
            panel.addChildWindow(speechPanel, ordered: .above)
        }
        speechPanel.orderFrontRegardless()
        updateSpeechForMood(force: true)
        moodTimer?.invalidate()
        moodTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.updateSpeechForMood()
        }
        speechHideTimer?.invalidate()
        speechHideTimer = Timer.scheduledTimer(withTimeInterval: 15, repeats: false) { [weak self] _ in
            self?.hideSpeechBubble()
        }
    }

    private func makeMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "✦ Eni 💬"
        statusItem.button?.toolTip = "Sapaan Eni"
        let menu = NSMenu()
        visibilityItem = NSMenuItem(title: "Sembunyikan karakter", action: #selector(toggleVisibility), keyEquivalent: "")
        visibilityItem.target = self
        menu.addItem(visibilityItem)
        let messageItem = NSMenuItem(title: "Tampilkan pesan", action: #selector(showMessage), keyEquivalent: "")
        messageItem.target = self
        menu.addItem(messageItem)
        motionItem = NSMenuItem(title: "Jeda gerakan", action: #selector(toggleMotion), keyEquivalent: "")
        motionItem.target = self
        menu.addItem(motionItem)
        menu.addItem(.separator())
        let quitItem = NSMenuItem(title: "Keluar dari Sapaan Eni", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        statusItem.menu = menu
    }

    private func positionPanel() {
        guard let screen = NSScreen.screens.first else { return }
        let area = screen.frame
        panel.setFrameOrigin(boundedOrigin(NSPoint(x: area.maxX - widgetSize.width - 12,
                                                  y: area.maxY - widgetSize.height - 12),
                                          size: widgetSize, within: area))
    }

    private func updateMotionTimer() {
        motionTimer?.invalidate()
        motionTimer = nil
        guard panel.isVisible && !motionPaused && !isPressed else { return }
        let remaining = resumeAt - Date.timeIntervalSinceReferenceDate
        let waiting = path == nil && remaining > 0
        let timer = Timer(timeInterval: waiting ? remaining : 1.0 / 15.0,
                          target: self, selector: #selector(moveTick), userInfo: nil, repeats: !waiting)
        timer.tolerance = waiting ? 1.0 : 0.01
        RunLoop.main.add(timer, forMode: .common)
        motionTimer = timer
    }

    @objc private func moveTick() {
        guard !isPressed else { return }
        let now = Date.timeIntervalSinceReferenceDate
        if now < resumeAt {
            updateMotionTimer()
            return
        }
        if path == nil {
            let center = NSPoint(x: panel.frame.midX, y: panel.frame.midY)
            guard let screen = NSScreen.screens.first(where: { $0.frame.contains(center) }) ?? NSScreen.screens.first else { return }
            let area = screen.frame
            let minX = area.minX
            let minY = area.minY
            let maxX = max(minX, area.maxX - widgetSize.width)
            let maxY = max(minY, area.maxY - widgetSize.height)
            let end: NSPoint
            if Int.random(in: 0..<5) == 0 {
                end = NSPoint(x: Bool.random() ? minX : maxX, y: Bool.random() ? minY : maxY)
            } else {
                end = NSPoint(x: CGFloat.random(in: minX...maxX), y: CGFloat.random(in: minY...maxY))
            }
            let start = panel.frame.origin
            let distance = hypot(end.x - start.x, end.y - start.y)
            path = PetPath(start: start, end: end, startTime: now, duration: max(6, min(30, distance / 30)))
            updateMotionTimer()
        }
        guard let current = path else { return }
        panel.setFrameOrigin(current.point(at: now))
        if speechPanel.isVisible { positionSpeechBubble() }
        if now >= current.startTime + current.duration {
            path = nil
            resumeAt = max(now + 1, current.startTime + moveInterval)
            updateMotionTimer()
        }
    }

    @objc private func screenChanged() {
        path = nil
        resumeAt = Date.timeIntervalSinceReferenceDate + moveInterval
        if let screen = NSScreen.screens.first {
            let area = screen.frame
            panel.setFrameOrigin(boundedOrigin(panel.frame.origin, size: widgetSize, within: area))
            positionSpeechBubble()
        }
        updateMotionTimer()
    }

    @objc private func toggleVisibility() {
        if panel.isVisible {
            panel.orderOut(nil)
            visibilityItem.title = "Tampilkan karakter"
        } else {
            panel.orderFrontRegardless()
            visibilityItem.title = "Sembunyikan karakter"
            resumeAt = Date.timeIntervalSinceReferenceDate + moveInterval
        }
        path = nil
        updateMotionTimer()
        updateSpeechTimer()
        if panel.isVisible { showMessage() }
    }

    @objc private func toggleMotion() {
        motionPaused.toggle()
        path = nil
        resumeAt = Date.timeIntervalSinceReferenceDate + moveInterval
        motionItem.title = motionPaused ? "Lanjutkan gerakan" : "Jeda gerakan"
        let operation = motionPaused ? "add" : "remove"
        webView.evaluateJavaScript("document.documentElement.classList.\(operation)('motion-paused')", completionHandler: nil)
        updateMotionTimer()
    }

    @objc private func quit() { NSApp.terminate(nil) }
}

if CommandLine.arguments.contains("--self-test") {
    let path = PetPath(start: NSPoint(x: 10, y: 20), end: NSPoint(x: 110, y: 220), startTime: 5, duration: 10)
    precondition(path.point(at: 5) == NSPoint(x: 10, y: 20))
    precondition(path.point(at: 15) == NSPoint(x: 110, y: 220))
    let middle = path.point(at: 10)
    precondition(abs(middle.x - 60) < 0.01 && abs(middle.y - 120) < 0.01)
    let bounded = boundedOrigin(NSPoint(x: -100, y: 900), size: NSSize(width: 220, height: 240), within: NSRect(x: 0, y: 0, width: 1000, height: 800))
    precondition(bounded == NSPoint(x: 0, y: 560))
    precondition(encouragements.count == 10)
    precondition(Set(encouragements.map { $0.hanzi }).count == 10)
    precondition(encouragements.allSatisfy { !$0.hanzi.isEmpty && !$0.zhuyin.isEmpty })
    for message in encouragements {
        let items = annotatedCharacters(message)
        let actual = items.compactMap { $0.zhuyin }
        let expected = message.zhuyin.split(separator: " ").map(String.init)
        precondition(actual == expected)
        precondition(items.count == message.hanzi.count)
        precondition(items.filter { $0.character.isLetter }.allSatisfy { $0.zhuyin != nil })
    }
    let neutral = annotatedCharacters(Encouragement(hanzi: "你做得到！", zhuyin: "ㄋㄧˇ ㄗㄨㄛˋ ˙ㄉㄜ ㄉㄠˋ"))
    precondition(neutral[2].character == "得" && neutral[2].zhuyin == "˙ㄉㄜ")
    var previous: Int? = nil
    for _ in 0..<200 {
        let index = randomMessageIndex(count: encouragements.count, excluding: previous)
        precondition(index != previous)
        previous = index
    }
    let fullScreen = NSRect(x: 0, y: 0, width: 1000, height: 800)
    let petSize = NSSize(width: 104, height: 128)
    precondition(boundedOrigin(.zero, size: petSize, within: fullScreen) == .zero)
    precondition(boundedOrigin(NSPoint(x: 1000, y: 800), size: petSize, within: fullScreen) == NSPoint(x: 896, y: 672))
    let container = NSView(frame: NSRect(x: 0, y: 0, width: 104, height: 128))
    let back = NSView(frame: container.bounds)
    let interaction = PetInteractionView(frame: container.bounds)
    container.addSubview(back)
    container.addSubview(interaction)
    precondition(container.hitTest(NSPoint(x: 52, y: 64)) === interaction)
    precondition(!interaction.isOpaque && interaction.acceptsFirstMouse(for: nil))
    var receivedClick = false
    interaction.onClick = { receivedClick = true }
    guard let event = NSEvent.mouseEvent(with: .leftMouseUp, location: .zero,
                                         modifierFlags: [], timestamp: 0, windowNumber: 0,
                                         context: nil, eventNumber: 0, clickCount: 1, pressure: 0) else {
        fatalError("Could not create test click")
    }
    interaction.mouseUp(with: event)
    precondition(receivedClick)
    print("Uji klik, gerakan, ruang balon, dan 10 pesan berhasil.")
    exit(0)
}

let application = NSApplication.shared
let delegate = WidgetDelegate()
application.delegate = delegate
application.run()
