import AppKit
import ImageIO

/// Small preview shown in the corner once a capture is saved. It is created after
/// the clipboard copy and the file write, so it never delays either of them.
final class ThumbnailController {
    private static let duration: TimeInterval = 5
    private static let maximumSize = NSSize(width: 200, height: 150)
    private static let margin: CGFloat = 20

    private let queue = DispatchQueue(label: "org.quickcapture.thumbnail", qos: .userInitiated)
    private var panel: NSPanel?
    private var timer: Timer?
    /// Incremented by every dismissal, to drop a preview that is still being prepared.
    private var generation = 0

    func show(_ file: URL) {
        dismiss()
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(NSEvent.mouseLocation) })
                ?? NSScreen.main else { return }
        let current = generation
        let scale = screen.backingScaleFactor
        queue.async { [weak self] in
            guard let image = Self.preview(of: file, pixels: Self.maximumSize.width * scale) else { return }
            DispatchQueue.main.async {
                guard let self, self.generation == current else { return }
                self.present(image, file: file, screen: screen, scale: scale)
            }
        }
    }

    /// Immediate, so that the preview never appears in the next capture.
    func dismiss() {
        generation += 1
        timer?.invalidate()
        timer = nil
        panel?.orderOut(nil)
        panel = nil
    }

    private static func preview(of file: URL, pixels: CGFloat) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(file as CFURL, nil) else { return nil }
        let options: [String: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways as String: true,
            kCGImageSourceThumbnailMaxPixelSize as String: Int(pixels)
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    private func present(_ image: CGImage, file: URL, screen: NSScreen, scale: CGFloat) {
        let width = CGFloat(image.width) / scale
        let height = CGFloat(image.height) / scale
        let ratio = min(1, Self.maximumSize.width / width, Self.maximumSize.height / height)
        let size = NSSize(width: max(60, width * ratio), height: max(44, height * ratio))
        let area = screen.visibleFrame
        let frame = NSRect(x: area.maxX - size.width - Self.margin, y: area.minY + Self.margin,
                           width: size.width, height: size.height)

        let view = ThumbnailView(frame: NSRect(origin: .zero, size: size), image: image, file: file)
        view.onClose = { [weak self] in self?.dismiss() }
        view.onHover = { [weak self] inside in
            if inside { self?.timer?.invalidate() } else { self?.startTimer() }
        }

        // A non-activating panel leaves the keyboard focus in the current app.
        let panel = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel],
                            backing: .buffered, defer: false)
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.animationBehavior = .none
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.contentView = view
        panel.alphaValue = 0
        panel.orderFrontRegardless()
        self.panel = panel
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.15
            panel.animator().alphaValue = 1
        }
        startTimer()
    }

    private func startTimer() {
        guard panel != nil else { return }
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: Self.duration, repeats: false) { [weak self] _ in
            self?.dismiss()
        }
    }
}

/// Click to edit, drag to share, secondary click for the other actions.
private final class ThumbnailView: NSView, NSDraggingSource {
    var onClose: (() -> Void)?
    var onHover: ((Bool) -> Void)?
    private let image: CGImage
    private let file: URL
    private var dragging = false

    init(frame: NSRect, image: CGImage, file: URL) {
        self.image = image
        self.file = file
        super.init(frame: frame)
        wantsLayer = true
        layer?.contentsGravity = .resizeAspect
        layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        layer?.cornerRadius = 8
        layer?.masksToBounds = true
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.6).cgColor
        toolTip = L("Click to edit, drag to share")
        setAccessibilityElement(true)
        setAccessibilityRole(.button)
        setAccessibilityLabel(L("Edit in Preview"))
        addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                       owner: self, userInfo: nil))
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    // Drawn through the layer only, so AppKit never replaces its contents.
    override var wantsUpdateLayer: Bool { true }
    override func updateLayer() { layer?.contents = image }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseEntered(with event: NSEvent) { onHover?(true) }
    override func mouseExited(with event: NSEvent) { if !dragging { onHover?(false) } }
    override func mouseDown(with event: NSEvent) { dragging = false }
    override func mouseUp(with event: NSEvent) { if !dragging { edit() } }

    override func mouseDragged(with event: NSEvent) {
        guard !dragging else { return }
        dragging = true
        onHover?(true)
        let item = NSDraggingItem(pasteboardWriter: file as NSURL)
        item.setDraggingFrame(bounds, contents: NSImage(cgImage: image, size: bounds.size))
        beginDraggingSession(with: [item], event: event, source: self)
    }

    func draggingSession(_ session: NSDraggingSession,
                         sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation { .copy }

    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {
        dragging = false
        if operation.isEmpty { onHover?(false) } else { onClose?() }
    }

    override func accessibilityPerformPress() -> Bool {
        edit()
        return true
    }

    override func menu(for event: NSEvent) -> NSMenu? {
        let menu = NSMenu()
        let actions: [(String, Selector)] = [
            (L("Edit in Preview"), #selector(edit)),
            (L("Copy image"), #selector(copyImage)),
            (L("Show in Finder"), #selector(reveal)),
            (L("Close"), #selector(close))
        ]
        for (title, action) in actions {
            menu.addItem(withTitle: title, action: action, keyEquivalent: "").target = self
        }
        return menu
    }

    @objc private func edit() {
        let workspace = NSWorkspace.shared
        if let preview = workspace.urlForApplication(withBundleIdentifier: "com.apple.Preview") {
            workspace.open([file], withApplicationAt: preview, configuration: NSWorkspace.OpenConfiguration())
        } else {
            workspace.open(file)
        }
        onClose?()
    }

    @objc private func copyImage() {
        if let image = NSImage(contentsOf: file) {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.writeObjects([image])
        }
        onClose?()
    }

    @objc private func reveal() {
        NSWorkspace.shared.activateFileViewerSelecting([file])
        onClose?()
    }

    @objc private func close() { onClose?() }
}
