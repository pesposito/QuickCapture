import AppKit
import CoreGraphics
import Foundation

/// Uses Apple's native interactive selection UI. In clipboard mode, screencapture
/// itself publishes the image before our asynchronous file encoder is ever invoked.
final class CaptureService {
    enum Event {
        case capturing, cancelled, copied, saved(URL), failed(Error)
    }
    private let saveQueue = DispatchQueue(label: "org.quickcapture.image-save", qos: .userInitiated)
    private var process: Process?
    var onEvent: ((Event, CaptureOptions) -> Void)?

    var isCapturing: Bool { process != nil }

    func capture(_ mode: CaptureMode, options: CaptureOptions) {
        guard !isCapturing else { return }
        guard options.copy || options.save else {
            onEvent?(.failed(CaptureError.nothingToDo), options); return
        }
        guard CGPreflightScreenCaptureAccess() || CGRequestScreenCaptureAccess() else {
            onEvent?(.failed(CaptureError.permission), options); return
        }

        let pasteboard = NSPasteboard.general
        let previousChange = pasteboard.changeCount
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        var arguments = mode.arguments
        var temporary: URL?
        if options.copy {
            arguments.append("-c")
        } else {
            let file = FileManager.default.temporaryDirectory
                .appendingPathComponent("QuickCapture-\(UUID().uuidString).png")
            temporary = file
            arguments += ["-t", "png", file.path]
        }
        task.arguments = arguments
        // No pipe to fill up or deadlock; native capture errors are handled by status.
        task.standardOutput = FileHandle.nullDevice
        task.standardError = FileHandle.nullDevice
        process = task
        onEvent?(.capturing, options)

        let tempFile = temporary
        task.terminationHandler = { [weak self] task in
            DispatchQueue.main.async {
                self?.finished(status: task.terminationStatus, mode: mode,
                               previousChange: previousChange, temporary: tempFile, options: options)
            }
        }

        do {
            try task.run()
        } catch {
            process = nil
            if let temporary { try? FileManager.default.removeItem(at: temporary) }
            onEvent?(.failed(error), options)
        }
    }

    private func finished(status: Int32, mode: CaptureMode, previousChange: Int,
                          temporary: URL?, options: CaptureOptions) {
        process = nil
        defer { if let temporary { try? FileManager.default.removeItem(at: temporary) } }

        let date = Date()
        let bytes: Data
        if options.copy {
            let pasteboard = NSPasteboard.general
            // Escape leaves the previous clipboard untouched. Do not save an old image.
            guard pasteboard.changeCount != previousChange else {
                if mode == .fullScreen {
                    onEvent?(.failed(CaptureError.captureFailed(L("No new clipboard image (exit %d). Check screen recording permission.", status))), options)
                } else {
                    onEvent?(.cancelled, options)
                }
                return
            }
            guard status == 0 else {
                onEvent?(.failed(CaptureError.captureFailed(L("Screen capture exited with status %d.", status))), options)
                return
            }
            let initialCount = pasteboard.changeCount
            let jpeg = NSPasteboard.PasteboardType("public.jpeg")
            guard let data = pasteboard.data(forType: .png)
                    ?? pasteboard.data(forType: .tiff)
                    ?? pasteboard.data(forType: jpeg),
                  pasteboard.changeCount == initialCount else {
                onEvent?(.failed(CaptureError.clipboardChanged), options)
                return
            }
            bytes = data
            onEvent?(.copied, options)
            if !options.save { return }
        } else {
            guard let temporary, let data = try? Data(contentsOf: temporary), !data.isEmpty else {
                if mode == .fullScreen {
                    onEvent?(.failed(CaptureError.captureFailed(L("No screenshot file was created (exit %d).", status))), options)
                } else { onEvent?(.cancelled, options) }
                return
            }
            guard status == 0 else {
                onEvent?(.failed(CaptureError.captureFailed(L("Screen capture exited with status %d.", status))), options)
                return
            }
            bytes = data
        }

        // Snapshot bytes now. Never read or rewrite the clipboard during file encoding.
        saveQueue.async { [weak self] in
            let result: Result<URL, Error> = Result {
                try ImageWriter.save(bytes, options: options, date: date)
            }
            DispatchQueue.main.async {
                switch result {
                case .success(let url): self?.onEvent?(.saved(url), options)
                case .failure(let error): self?.onEvent?(.failed(error), options)
                }
            }
        }
    }
}
