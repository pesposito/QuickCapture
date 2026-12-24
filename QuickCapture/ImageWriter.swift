import Foundation
import ImageIO
import UniformTypeIdentifiers

enum CaptureError: LocalizedError {
    case permission, nothingToDo, invalidImage, encodingFailed, clipboardChanged, captureFailed(String)
    var errorDescription: String? {
        switch self {
        case .permission: return L("Screen recording permission is required. Enable QuickCapture in System Settings, then relaunch. If it is already enabled, remove it from the list with the minus button, relaunch and allow it again.")
        case .nothingToDo: return L("Enable copying, saving, or both in Settings.")
        case .invalidImage: return L("The capture did not contain a readable image.")
        case .encodingFailed: return L("The image could not be encoded in the selected format.")
        case .clipboardChanged: return L("The clipboard no longer contains the captured image. Please try again.")
        case .captureFailed(let message): return message
        }
    }
}

enum ImageWriter {
    static func encoded(_ data: Data, format: ImageFormat, quality: Double) throws -> Data {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            throw CaptureError.invalidImage
        }
        let type = format == .png ? UTType.png.identifier : UTType.jpeg.identifier
        // Preserve the original PNG bytes when possible; JPEG quality is explicit.
        if format == .png, let sourceType = CGImageSourceGetType(source),
           (sourceType as String) == type { return data }
        let result = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(result as CFMutableData, type as CFString, 1, nil) else {
            throw CaptureError.encodingFailed
        }
        let properties: [String: Any] = format == .jpeg ?
            [kCGImageDestinationLossyCompressionQuality as String: min(1, max(0.1, quality))] : [:]
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { throw CaptureError.encodingFailed }
        return result as Data
    }

    static func save(_ data: Data, options: CaptureOptions, date: Date) throws -> URL {
        try FileManager.default.createDirectory(at: options.folder, withIntermediateDirectories: true)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH.mm.ss.SSS"
        let base = "Screenshot " + formatter.string(from: date)
        let bytes = try encoded(data, format: options.format, quality: options.jpegQuality)
        var file = options.folder.appendingPathComponent(base).appendingPathExtension(options.format.fileExtension)
        var suffix = 2
        while FileManager.default.fileExists(atPath: file.path) {
            file = options.folder.appendingPathComponent("\(base)-\(suffix)").appendingPathExtension(options.format.fileExtension)
            suffix += 1
        }
        try bytes.write(to: file, options: .atomic)
        return file
    }
}
