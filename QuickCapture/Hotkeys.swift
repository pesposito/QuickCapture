import Carbon.HIToolbox
import Foundation

/// Registers only explicitly selected shortcuts; never installs a keylogger or event tap.
final class HotkeyManager {
    private var handler: EventHandlerRef?
    private var references: [EventHotKeyRef] = []
    private let signature: OSType = 0x51434150 // QCAP
    var onCapture: ((CaptureMode) -> Void)?
    private var handlerStatus: OSStatus = noErr

    init() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                 eventKind: UInt32(kEventHotKeyPressed))
        handlerStatus = InstallEventHandler(GetApplicationEventTarget(), { _, event, context in
            guard let event, let context else { return OSStatus(eventNotHandledErr) }
            let manager = Unmanaged<HotkeyManager>.fromOpaque(context).takeUnretainedValue()
            var id = EventHotKeyID()
            let status = GetEventParameter(event, EventParamName(kEventParamDirectObject),
                                           EventParamType(typeEventHotKeyID), nil,
                                           MemoryLayout<EventHotKeyID>.size, nil, &id)
            guard status == noErr, id.signature == manager.signature,
                  let mode = CaptureMode(rawValue: id.id) else { return OSStatus(eventNotHandledErr) }
            DispatchQueue.main.async { [weak manager] in manager?.onCapture?(mode) }
            return noErr
        }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), &handler)
    }

    deinit {
        unregister()
        if let handler { RemoveEventHandler(handler) }
    }

    private func unregister() {
        for reference in references { UnregisterEventHotKey(reference) }
        references.removeAll()
    }

    func register(_ settings: Settings, modes: [CaptureMode] = CaptureMode.allCases) -> [CaptureMode: String] {
        unregister()
        var errors: [CaptureMode: String] = [:]
        var used = Set<String>()
        for mode in modes {
            let hotkey = settings.hotkey(for: mode)
            guard hotkey.enabled else { continue }
            let label = hotkey.label
            guard handlerStatus == noErr else {
                errors[mode] = L("Hotkey handler failed (%d).", handlerStatus)
                continue
            }
            guard used.insert(label).inserted else {
                errors[mode] = L("%@ is already assigned in QuickCapture.", label)
                continue
            }
            let id = EventHotKeyID(signature: signature, id: mode.rawValue)
            var reference: EventHotKeyRef?
            let status = RegisterEventHotKey(hotkey.key.code, hotkey.modifiers.mask, id,
                                             GetApplicationEventTarget(), 0, &reference)
            if status == noErr, let reference {
                references.append(reference)
            } else {
                errors[mode] = L("%@ unavailable (%d). Disable conflicting system shortcuts or choose another.", label, status)
            }
        }
        return errors
    }
}

/// Read-only check of Apple's own screenshot shortcuts. Never changes preferences.
enum NativeShortcuts {
    /// Modes whose default key (⌘⇧3 or ⌘⇧4) is still used by macOS,
    /// or nil when the system does not provide the information.
    static func conflicts() -> Set<CaptureMode>? {
        var reference: Unmanaged<CFArray>?
        guard CopySymbolicHotKeys(&reference) == noErr,
              let items = reference?.takeRetainedValue() as? [[String: Any]] else { return nil }
        var result = Set<CaptureMode>()
        for item in items {
            guard (item[kHISymbolicHotKeyEnabled] as? Bool) == true,
                  let code = item[kHISymbolicHotKeyCode] as? Int,
                  let modifiers = item[kHISymbolicHotKeyModifiers] as? Int,
                  modifiers == cmdKey | shiftKey else { continue }
            if code == kVK_ANSI_3 { result.insert(.fullScreen) }
            if code == kVK_ANSI_4 { result.insert(.region) }
        }
        return result
    }
}
