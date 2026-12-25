import AppKit
import SwiftUI
import UserNotifications

@main
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate, NSWindowDelegate {
    private let settings = Settings()
    private let capture = CaptureService()
    private let hotkeys = HotkeyManager()
    private let thumbnail = ThumbnailController()
    private var statusItem: NSStatusItem!
    private var settingsWindow: NSWindow?

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "camera.viewfinder", accessibilityDescription: "QuickCapture")
            button.image?.isTemplate = true
            button.toolTip = "QuickCapture"
        }
        let menu = NSMenu()
        menu.delegate = self
        menu.autoenablesItems = false
        statusItem.menu = menu

        hotkeys.onCapture = { [weak self] mode in self?.startCapture(mode) }
        settings.onHotkeysChanged = { [weak self] in self?.registerHotkeys() }
        settings.onLanguageChanged = { [weak self] in
            self?.settingsWindow?.title = L("QuickCapture Settings")
        }
        capture.onEvent = { [weak self] event, options in self?.handle(event, options: options) }
        registerHotkeys()

        if !settings.shortcutSetupCompleted {
            settings.showShortcutGuide = true
            showSettings()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettings()
        return true
    }

    private func registerHotkeys() {
        guard settings.shortcutSetupCompleted else { return }
        settings.hotkeyErrors = hotkeys.register(settings)
    }

    private func startCapture(_ mode: CaptureMode) {
        guard settings.shortcutSetupCompleted else { return }
        capture.capture(mode, options: settings.options)
    }

    func menuWillOpen(_ menu: NSMenu) {
        menu.removeAllItems()
        if !settings.shortcutSetupCompleted {
            _ = add(menu, L("Complete required shortcut setup…"), #selector(showShortcutSetup))
            menu.addItem(.separator())
            _ = add(menu, L("Cancel Installation"), #selector(quit))
            return
        }
        for mode in CaptureMode.allCases {
            let item = NSMenuItem(title: mode.title, action: #selector(captureFromMenu(_:)), keyEquivalent: "")
            let hotkey = settings.hotkey(for: mode)
            if hotkey.enabled && settings.hotkeyErrors[mode] == nil {
                item.title += "    " + hotkey.label
            }
            item.tag = Int(mode.rawValue)
            item.target = self
            item.isEnabled = !capture.isCapturing
            menu.addItem(item)
        }
        menu.addItem(.separator())
        let copy = add(menu, L("Copy to Clipboard"), #selector(toggleCopy))
        copy.state = settings.copyToClipboard ? .on : .off
        let save = add(menu, L("Save to Disk"), #selector(toggleSave))
        save.state = settings.saveToDisk ? .on : .off
        menu.addItem(.separator())
        let status = add(menu, settings.status, nil)
        status.isEnabled = false
        if !settings.hotkeyErrors.isEmpty {
            let item = add(menu, L("Shortcut conflict — open Settings…"), #selector(showSettings))
            item.image = NSImage(systemSymbolName: "exclamationmark.triangle", accessibilityDescription: nil)
        }
        _ = add(menu, L("Open Screenshot Folder"), #selector(openFolder))
        menu.addItem(.separator())
        _ = add(menu, L("Shortcut Setup…"), #selector(showShortcutSetup))
        _ = add(menu, L("Settings…"), #selector(showSettings))
        _ = add(menu, L("Check for Updates (v%@)…", version), #selector(checkForUpdates))
        _ = add(menu, L("About QuickCapture"), #selector(about))
        _ = add(menu, L("Quit QuickCapture"), #selector(quit))
    }

    @discardableResult
    private func add(_ menu: NSMenu, _ title: String, _ action: Selector?) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        menu.addItem(item)
        return item
    }

    @objc private func captureFromMenu(_ sender: NSMenuItem) {
        guard let mode = CaptureMode(rawValue: UInt32(sender.tag)) else { return }
        // Allow this application's own dropdown to close before screen capture.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in self?.startCapture(mode) }
    }

    @objc private func toggleCopy() { settings.copyToClipboard.toggle() }
    @objc private func toggleSave() { settings.saveToDisk.toggle() }

    @objc private func showShortcutSetup() {
        settings.showShortcutGuide = true
        showSettings()
    }

    @objc private func showSettings() {
        if settingsWindow == nil {
            let controller = NSHostingController(rootView: SettingsView(settings: settings))
            let window = NSWindow(contentViewController: controller)
            window.title = L("QuickCapture Settings")
            window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            window.setContentSize(NSSize(width: 570, height: 720))
            window.minSize = NSSize(width: 530, height: 630)
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center()
            settingsWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard !settings.shortcutSetupCompleted else { return true }
        let alert = NSAlert()
        alert.messageText = L("Cancel QuickCapture installation?")
        alert.informativeText = L("Setup is required. QuickCapture will quit without enabling capture. You can reopen it to try again.")
        alert.addButton(withTitle: L("Continue setup"))
        alert.addButton(withTitle: L("Cancel installation"))
        if alert.runModal() == .alertSecondButtonReturn { NSApp.terminate(nil) }
        return false
    }

    @objc private func openFolder() {
        do {
            let folder = settings.options.folder
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            NSWorkspace.shared.open(folder)
        } catch { showError(error) }
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    }

    /// Opens the page in the browser. QuickCapture itself never connects to the network.
    @objc private func checkForUpdates() {
        guard let page = URL(string: "https://github.com/pesposito/QuickCapture/releases/latest") else { return }
        NSWorkspace.shared.open(page)
    }

    @objc private func about() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(options: [
            .applicationName: "QuickCapture",
            .credits: NSAttributedString(string: L("Clipboard first. Save second.") + "\n" + L("Open source • MIT"))
        ])
    }

    @objc private func quit() { NSApp.terminate(nil) }

    private func handle(_ event: CaptureService.Event, options: CaptureOptions) {
        switch event {
        case .capturing:
            thumbnail.dismiss()
            settings.status = L("Capturing…")
        case .cancelled: settings.status = L("Capture cancelled")
        case .copied: settings.status = options.save ? L("Copied · saving…") : L("Copied to clipboard")
        case .saved(let url):
            settings.status = L("Saved: %@", url.lastPathComponent)
            // A new capture may already be running: never show anything on top of it.
            if settings.showThumbnail && !capture.isCapturing { thumbnail.show(url) }
            if options.notifications {
                let content = UNMutableNotificationContent()
                content.title = L("Screenshot saved")
                content.body = url.lastPathComponent
                let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
                UNUserNotificationCenter.current().add(request) { _ in }
            }
        case .failed(let error):
            settings.status = error.localizedDescription
            showError(error)
        }
    }

    private func showError(_ error: Error) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert(error: error)
        alert.messageText = "QuickCapture"
        alert.runModal()
    }
}
