import Foundation
import os.log

class Logger {
    static let shared = Logger()
    
    private let subsystem = "com.writerscompany.editor"
    private let category = "general"
    
    private lazy var osLog = OSLog(subsystem: subsystem, category: category)
    
    private init() {}
    
    func debug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(message)"
        
        os_log("%{public}@", log: osLog, type: .debug, logMessage)
        
        #if DEBUG
        print("🐛 DEBUG: \(logMessage)")
        #endif
    }
    
    func info(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(message)"
        
        os_log("%{public}@", log: osLog, type: .info, logMessage)
        
        #if DEBUG
        print("ℹ️ INFO: \(logMessage)")
        #endif
    }
    
    func warning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(message)"
        
        os_log("%{public}@", log: osLog, type: .default, logMessage)
        
        #if DEBUG
        print("⚠️ WARNING: \(logMessage)")
        #endif
    }
    
    func error(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(message)"
        
        os_log("%{public}@", log: osLog, type: .error, logMessage)
        
        print("❌ ERROR: \(logMessage)")
    }
    
    func fault(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(message)"
        
        os_log("%{public}@", log: osLog, type: .fault, logMessage)
        
        print("💥 FAULT: \(logMessage)")
    }
}

// MARK: - Convenience Extensions
extension Logger {
    static func debug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        shared.debug(message, file: file, function: function, line: line)
    }
    
    static func info(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        shared.info(message, file: file, function: function, line: line)
    }
    
    static func warning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        shared.warning(message, file: file, function: function, line: line)
    }
    
    static func error(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        shared.error(message, file: file, function: function, line: line)
    }
    
    static func fault(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        shared.fault(message, file: file, function: function, line: line)
    }
}