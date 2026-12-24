import AppKit
import SwiftUI
import CoreGraphics
import ServiceManagement
import UserNotifications

struct SettingsView: View {
    @ObservedObject var settings: Settings
    @State private var loginStatus = SMAppService.mainApp.status
    @State private var loginError: String?
    @State private var permissionGranted = CGPreflightScreenCaptureAccess()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 34, weight: .light))
                        .foregroundStyle(Color.accentColor)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("QuickCapture").font(.title2.bold())
                        Text(L("Clipboard first. Save second.")).foregroundStyle(.secondary)
                    }
                    Spacer()
                    // Always visible, including during the required first setup.
                    Picker(L("Language"), selection: $settings.language) {
                        ForEach(AppLanguage.allCases) { Text($0.label).tag($0) }
                    }.labelsHidden().frame(width: 170)
                }
                if settings.showShortcutGuide || !settings.shortcutSetupCompleted {
                    shortcutSetupGuide
                }
                if settings.shortcutSetupCompleted {
                GroupBox(L("Output")) {
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle(L("Copy to clipboard"), isOn: $settings.copyToClipboard)
                        Toggle(L("Save to disk"), isOn: $settings.saveToDisk)
                        Toggle(L("Show a thumbnail after each saved capture"), isOn: $settings.showThumbnail)
                            .disabled(!settings.saveToDisk)
                        if !settings.copyToClipboard && !settings.saveToDisk {
                            Text(L("Enable at least one output.")).foregroundStyle(.red)
                        }
                        Divider()
                        HStack {
                            Text(L("File format"))
                            Spacer()
                            Picker(L("File format"), selection: $settings.format) {
                                ForEach(ImageFormat.allCases) { Text($0.rawValue).tag($0) }
                            }.labelsHidden().frame(width: 130)
                        }
                        if settings.format == .jpeg {
                            HStack {
                                Text(L("JPEG quality"))
                                Slider(value: $settings.jpegQuality, in: 0.1...1, step: 0.05)
                                    .accessibilityLabel(L("JPEG quality"))
                                Text("\(Int((settings.jpegQuality * 100).rounded()))%")
                                    .monospacedDigit().frame(width: 45, alignment: .trailing)
                            }
                        }
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(L("Destination"))
                                Text(settings.folderPath).font(.caption).foregroundStyle(.secondary)
                                    .lineLimit(2).truncationMode(.middle).textSelection(.enabled)
                            }
                            Spacer()
                            Button(L("Choose…"), action: chooseFolder)
                        }
                    }.padding(8)
                }
                GroupBox(L("Global keyboard shortcuts")) {
                    VStack(alignment: .leading, spacing: 10) {
                        shortcutRow(mode: .fullScreen, hotkey: $settings.fullHotkey)
                        shortcutRow(mode: .region, hotkey: $settings.areaHotkey)
                        shortcutRow(mode: .window, hotkey: $settings.windowHotkey)
                        Divider()
                        Text(L("For ⌘⇧3 and ⌘⇧4, disable the conflicting Apple shortcuts in System Settings → Keyboard → Keyboard Shortcuts → Screenshots."))
                            .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                        HStack {
                            Button(L("Retry registration")) { settings.onHotkeysChanged?() }
                            Button(L("Setup guide")) { settings.showShortcutGuide = true }
                        }
                    }.padding(8)
                }
                GroupBox(L("General")) {
                    VStack(alignment: .leading, spacing: 9) {
                        Toggle(L("Notify when a file is saved"), isOn: $settings.notify)
                            .onChange(of: settings.notify) { enabled in
                                if enabled {
                                    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
                                }
                            }
                        Toggle(L("Launch at login"), isOn: Binding(
                            get: { loginStatus == .enabled || loginStatus == .requiresApproval },
                            set: { updateLoginItem($0) }
                        ))
                        if loginStatus == .requiresApproval {
                            Text(L("Approve QuickCapture in System Settings → General → Login Items."))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        if let loginError {
                            Text(loginError).font(.caption).foregroundStyle(.red)
                        }
                        Divider()
                        HStack {
                            Label(permissionGranted ? L("Screen recording allowed") : L("Screen recording permission needed"),
                                  systemImage: permissionGranted ? "checkmark.circle" : "exclamationmark.triangle")
                                .foregroundStyle(permissionGranted ? Color.secondary : Color.orange)
                            Spacer()
                            Button(L("Request access")) {
                                permissionGranted = CGRequestScreenCaptureAccess()
                            }
                            Button(L("Refresh")) { permissionGranted = CGPreflightScreenCaptureAccess() }
                        }
                    }.padding(8)
                }
                Text(settings.status).font(.caption).foregroundStyle(.secondary)
                    .textSelection(.enabled)
                }
            }
            .padding(22)
        }
        .frame(minWidth: 520, idealWidth: 570, minHeight: 610, idealHeight: 720)
        .onAppear {
            loginStatus = SMAppService.mainApp.status
            permissionGranted = CGPreflightScreenCaptureAccess()
            settings.refreshNativeShortcuts()
        }
        // Coming back from System Settings updates the status without polling.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            permissionGranted = CGPreflightScreenCaptureAccess()
            settings.refreshNativeShortcuts()
        }
    }

    private var shortcutSetupGuide: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 16) {
                Label(L("Required: disable Apple’s screenshot shortcuts"), systemImage: "exclamationmark.triangle.fill")
                    .font(.headline)
                    .foregroundStyle(Color.orange)

                Text(L("QuickCapture will not work reliably while the native macOS screenshot shortcuts ⌘⇧3 and ⌘⇧4 remain enabled. macOS can intercept your keypress, save a file itself, and leave the previous image or text in your clipboard."))
                    .fixedSize(horizontal: false, vertical: true)
                    .fontWeight(.medium)
                Text(L("You must disable the two conflicting Apple shortcuts before continuing. QuickCapture never modifies system preferences itself. If you do not want to make this change, cancel installation."))
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)

                Divider()
                Text(L("Disable the two conflicting shortcuts")).font(.subheadline.bold())
                Text(L("System Settings → Keyboard → Keyboard Shortcuts → Screenshots"))
                    .fixedSize(horizontal: false, vertical: true)
                nativeShortcutRow(L("Save a picture of the screen as a file"), keys: "⌘⇧3", mode: .fullScreen)
                nativeShortcutRow(L("Save a picture of the selected area as a file"), keys: "⌘⇧4", mode: .region)
                Button(L("Open Keyboard Settings…"), action: openKeyboardSettings)
                    .buttonStyle(.borderedProminent)
                Text(L("Leave the Control-key clipboard shortcuts and Screenshot toolbar enabled."))
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                Divider()
                HStack {
                    Text(setupStatus).font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Button(L("Check again")) { settings.refreshNativeShortcuts() }
                }
                HStack {
                    if settings.shortcutSetupCompleted {
                        Button(L("Close guide")) { settings.showShortcutGuide = false }
                    } else {
                        Button(L("Cancel installation"), role: .cancel) { NSApp.terminate(nil) }
                    }
                    Spacer()
                    if !settings.shortcutSetupCompleted {
                        Button(L("Continue")) { settings.finishShortcutSetup() }
                            .buttonStyle(.borderedProminent)
                            .disabled(!settings.canFinishShortcutSetup)
                    }
                }
                Text(L("You can restore Apple’s shortcuts later by quitting QuickCapture and re-enabling those two save-to-file actions."))
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(8)
        }
    }

    private var setupStatus: String {
        guard let conflicts = settings.nativeConflicts else {
            return L("macOS did not report the state of these shortcuts. Continue only after disabling both.")
        }
        return conflicts.isEmpty
            ? L("Both Apple shortcuts are disabled. QuickCapture is ready.")
            : L("At least one Apple shortcut is still enabled. Disable it, then return to this window.")
    }

    private func nativeShortcutRow(_ title: String, keys: String, mode: CaptureMode) -> some View {
        let disabled = settings.nativeConflicts.map { !$0.contains(mode) } ?? false
        return HStack {
            Image(systemName: disabled ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(disabled ? Color.green : Color.secondary)
                .accessibilityLabel(disabled ? L("Disabled") : L("Not confirmed as disabled"))
            Text(title)
            Spacer()
            Text(keys).font(.system(.body, design: .monospaced))
        }
    }

    private func openKeyboardSettings() {
        // Best-effort navigation only. The visible instructions also work when a
        // macOS version ignores or changes the deep link.
        if let url = URL(string: "x-apple.systempreferences:com.apple.Keyboard-Settings.extension"),
           NSWorkspace.shared.open(url) { return }
        if let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.systempreferences") {
            NSWorkspace.shared.open(appURL)
        }
    }

    private func shortcutRow(mode: CaptureMode, hotkey: Binding<Hotkey>) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Toggle(mode.title, isOn: hotkey.enabled)
                Spacer()
                Picker(L("Modifiers"), selection: hotkey.modifiers) {
                    ForEach(ModifierChoice.allCases) { Text($0.label).tag($0) }
                }.labelsHidden().frame(width: 95)
                Picker(L("Key"), selection: hotkey.key) {
                    ForEach(KeyChoice.allCases) { Text($0.rawValue).tag($0) }
                }.labelsHidden().frame(width: 75)
            }
            if let error = settings.hotkeyErrors[mode] {
                Text(error).font(.caption).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.directoryURL = settings.options.folder
        panel.prompt = L("Choose")
        if panel.runModal() == .OK, let url = panel.url { settings.folderPath = url.path }
    }

    private func updateLoginItem(_ enable: Bool) {
        do {
            if enable { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
            loginError = nil
        } catch { loginError = error.localizedDescription }
        loginStatus = SMAppService.mainApp.status
    }
}
