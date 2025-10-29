import Foundation

class WYSIWYGLogger {
    private static let logQueue = DispatchQueue(label: "wysiwyg.logger", qos: .utility)
    private static let dateFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        return formatter
    }()
    
    static func log(_ message: String, level: LogLevel = .info) {
        logQueue.async {
            let timestamp = dateFormatter.string(from: Date())
            let logMessage = "[\(timestamp)] [\(level.rawValue.uppercased())] \(message)\n"
            
            // Print to console
            print(logMessage.trimmingCharacters(in: .whitespacesAndNewlines))
            
            // Write to log file
            writeToFile(logMessage)
        }
    }
    
    private static func writeToFile(_ message: String) {
        guard let documentsPath = Foundation.FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return
        }
        
        let logFileURL = documentsPath.appendingPathComponent("wysiwyg_editor.log")
        
        guard let data = message.data(using: .utf8) else { return }
        
        if Foundation.FileManager.default.fileExists(atPath: logFileURL.path) {
            if let fileHandle = try? FileHandle(forWritingTo: logFileURL) {
                fileHandle.seekToEndOfFile()
                fileHandle.write(data)
                fileHandle.closeFile()
            }
        } else {
            try? data.write(to: logFileURL)
        }
    }
    
    static func clearLog() {
        logQueue.async {
            guard let documentsPath = Foundation.FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
                return
            }
            
            let logFileURL = documentsPath.appendingPathComponent("wysiwyg_editor.log")
            try? Foundation.FileManager.default.removeItem(at: logFileURL)
        }
    }
    
    static func getLogFileURL() -> URL? {
        guard let documentsPath = Foundation.FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        
        return documentsPath.appendingPathComponent("wysiwyg_editor.log")
    }
}

enum LogLevel: String {
    case debug = "debug"
    case info = "info"
    case warning = "warning"
    case error = "error"
}