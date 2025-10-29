import Foundation
import SwiftUI

struct TerminalOutputLine {
    let content: String
    let isCommand: Bool
    let isError: Bool
    let timestamp: Date
    
    init(content: String, isCommand: Bool = false, isError: Bool = false) {
        self.content = content
        self.isCommand = isCommand
        self.isError = isError
        self.timestamp = Date()
    }
}

class TerminalModel: ObservableObject {
    @Published var outputLines: [TerminalOutputLine] = []
    @Published var isExecuting: Bool = false
    
    private var currentProcess: Process?
    
    init() {
        addWelcomeMessage()
    }
    
    private func addWelcomeMessage() {
        outputLines.append(TerminalOutputLine(content: "Writers & Company Terminal"))
        outputLines.append(TerminalOutputLine(content: "Type commands to interact with your files"))
        outputLines.append(TerminalOutputLine(content: ""))
    }
    
    func executeCommand(_ command: String, in directory: URL) {
        // Add command to output
        addLine(TerminalOutputLine(content: command, isCommand: true))
        
        isExecuting = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            self.runCommand(command, in: directory)
        }
    }
    
    private func runCommand(_ command: String, in directory: URL) {
        let process = Process()
        let pipe = Pipe()
        let errorPipe = Pipe()
        
        currentProcess = process
        
        // Set up process
        process.standardOutput = pipe
        process.standardError = errorPipe
        process.currentDirectoryURL = directory
        
        // Parse command
        let components = command.components(separatedBy: " ")
        guard let executable = components.first else {
            addError("Invalid command")
            return
        }
        
        let arguments = Array(components.dropFirst())
        
        // Handle built-in commands
        if handleBuiltInCommand(executable, arguments: arguments, in: directory) {
            DispatchQueue.main.async {
                self.isExecuting = false
            }
            return
        }
        
        // Set up process for external commands
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = [executable] + arguments
        
        do {
            try process.run()
            
            // Read output
            let outputData = pipe.fileHandleForReading.readDataToEndOfFile()
            let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
            
            process.waitUntilExit()
            
            DispatchQueue.main.async {
                // Add output
                if !outputData.isEmpty {
                    let output = String(data: outputData, encoding: .utf8) ?? ""
                    self.addOutput(output)
                }
                
                // Add errors
                if !errorData.isEmpty {
                    let error = String(data: errorData, encoding: .utf8) ?? ""
                    self.addError(error)
                }
                
                self.isExecuting = false
                self.currentProcess = nil
            }
            
        } catch {
            DispatchQueue.main.async {
                self.addError("Failed to execute command: \(error.localizedDescription)")
                self.isExecuting = false
                self.currentProcess = nil
            }
        }
    }
    
    private func handleBuiltInCommand(_ command: String, arguments: [String], in directory: URL) -> Bool {
        switch command.lowercased() {
        case "clear":
            DispatchQueue.main.async {
                self.outputLines.removeAll()
                self.addWelcomeMessage()
            }
            return true
            
        case "pwd":
            DispatchQueue.main.async {
                self.addOutput(directory.path)
            }
            return true
            
        case "ls":
            let files = FileManagerHelper.listDirectoryContents(directory)
            let fileNames = files.map { $0.lastPathComponent }.joined(separator: "\n")
            DispatchQueue.main.async {
                self.addOutput(fileNames)
            }
            return true
            
        case "help":
            let helpText = """
            Available commands:
            • ls - List directory contents
            • pwd - Print current directory
            • clear - Clear terminal
            • cat <file> - Display file contents
            • touch <file> - Create empty file
            • mkdir <dir> - Create directory
            • rm <file> - Remove file
            • help - Show this help
            """
            DispatchQueue.main.async {
                self.addOutput(helpText)
            }
            return true
            
        default:
            return false
        }
    }
    
    private func addLine(_ line: TerminalOutputLine) {
        DispatchQueue.main.async {
            self.outputLines.append(line)
        }
    }
    
    private func addOutput(_ text: String) {
        let lines = text.components(separatedBy: .newlines)
        for line in lines {
            if !line.isEmpty {
                addLine(TerminalOutputLine(content: line))
            }
        }
    }
    
    private func addError(_ text: String) {
        addLine(TerminalOutputLine(content: text, isError: true))
    }
    
    func cancelCurrentCommand() {
        currentProcess?.terminate()
        currentProcess = nil
        DispatchQueue.main.async {
            self.isExecuting = false
            self.addError("Command cancelled")
        }
    }
}