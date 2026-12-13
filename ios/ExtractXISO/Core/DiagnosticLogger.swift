import Foundation
import UIKit

/// Persistent diagnostic logger writing directly into Documents/ExtractXISO_log.txt
/// (visible in iOS Files -> On My iPhone -> Extract-XISO -> ExtractXISO_log.txt).
final class XISOLogger {
    static let shared = XISOLogger()

    private let queue = DispatchQueue(label: "com.xboxdev.extractxiso.logger", qos: .utility)
    private let dateFormatter: ISO8601DateFormatter
    private let maxLogSizeBytes: UInt64 = 2 * 1024 * 1024 // 2 MB

    let logFileURL: URL

    private init() {
        let df = ISO8601DateFormatter()
        df.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        self.dateFormatter = df

        let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        try? FileManager.default.createDirectory(at: docsDir, withIntermediateDirectories: true)
        self.logFileURL = docsDir.appendingPathComponent("ExtractXISO_log.txt")
    }

    func logSessionStart() {
        let iosVer = UIDevice.current.systemVersion
        let model = UIDevice.current.model
        let screenBounds = UIScreen.main.bounds
        let scale = UIScreen.main.scale
        let bundleID = Bundle.main.bundleIdentifier ?? "unknown"
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        let bundlePath = Bundle.main.bundlePath
        let homeDir = NSHomeDirectory()
        let envKeys = ProcessInfo.processInfo.environment.keys
        let isLiveContainer = bundlePath.localizedCaseInsensitiveContains("LiveContainer")
            || homeDir.localizedCaseInsensitiveContains("LiveContainer")
            || envKeys.contains(where: { $0.localizedCaseInsensitiveContains("LC_") || $0.localizedCaseInsensitiveContains("LIVECONTAINER") })

        log("============================================================")
        log("APP LAUNCH Extract-XISO v\(version) (build \(build))")
        log("BundleID=\(bundleID) | iOS=\(iosVer) | Model=\(model)")
        log("Screen=\(Int(screenBounds.width))x\(Int(screenBounds.height)) @\(Int(scale))x | Runtime=\(isLiveContainer ? "LiveContainer" : "Native/Feather")")
        log("Documents=\(logFileURL.deletingLastPathComponent().path)")
        log("LogFile=\(logFileURL.path)")
        log("============================================================")
    }

    func log(_ message: String) {
        let ts = dateFormatter.string(from: Date())
        let threadTag = Thread.isMainThread ? "MAIN" : "BG"
        let line = "[\(ts)] [\(threadTag)] \(message)\n"

        queue.async { [weak self] in
            guard let self = self else { return }
            self.appendLineLocked(line)
        }
    }

    /// Synchronous flush variant for critical transitions right before picker/USB I/O
    func logSync(_ message: String) {
        let ts = dateFormatter.string(from: Date())
        let threadTag = Thread.isMainThread ? "MAIN" : "BG"
        let line = "[\(ts)] [\(threadTag)] \(message)\n"

        queue.sync {
            self.appendLineLocked(line)
        }
    }

    func readAll() -> String {
        queue.sync {
            (try? String(contentsOf: logFileURL, encoding: .utf8)) ?? "(Log file is empty)"
        }
    }

    func clear() {
        queue.sync {
            try? "".write(to: logFileURL, atomically: true, encoding: .utf8)
        }
        log("Log cleared by user.")
    }

    private func appendLineLocked(_ line: String) {
        guard let data = line.data(using: .utf8) else { return }
        let fm = FileManager.default

        if !fm.fileExists(atPath: logFileURL.path) {
            fm.createFile(atPath: logFileURL.path, contents: data, attributes: nil)
            return
        }

        if let attrs = try? fm.attributesOfItem(atPath: logFileURL.path),
           let size = attrs[.size] as? UInt64,
           size > maxLogSizeBytes {
            if let existing = try? Data(contentsOf: logFileURL), existing.count > 262_144 {
                let tail = existing.suffix(262_144)
                try? tail.write(to: logFileURL, options: .atomic)
            }
        }

        if let handle = try? FileHandle(forWritingTo: logFileURL) {
            defer {
                try? handle.synchronize()
                try? handle.close()
            }
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        }
    }
}
