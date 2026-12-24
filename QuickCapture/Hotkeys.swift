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
                errors[mode] = "Hotkey handler failed (\(handlerStatus))."
                continue
            }
            guard used.insert(label).inserted else {
                errors[mode] = "\(label) is already assigned in QuickCapture."
                continue
            }
            let id = EventHotKeyID(signature: signature, id: mode.rawValue)
            var reference: EventHotKeyRef?
            let status = RegisterEventHotKey(hotkey.key.code, hotkey.modifiers.mask, id,
                                             GetApplicationEventTarget(), 0, &reference)
            if status == noErr, let reference {
                references.append(reference)
            } else {
                errors[mode] = "\(label) unavailable (\(status)). Disable conflicting system shortcuts or choose another."
            }
        }
        return errors
    }
}
