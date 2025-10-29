import Foundation

class TerminalProcess: ObservableObject {
    @Published var isRunning: Bool = false
    @Published var output: String = ""
    @Published var error: String = ""
    
    private var process: Process?
    private let outputQueue = DispatchQueue(label: "terminal.output", qos: .userInitiated)
    
    func execute(_ command: String, in directory: URL, completion: @escaping (Bool) -> Void) {
        outputQueue.async {
            self.runProcess(command, in: directory, completion: completion)
        }
    }
    
    private func runProcess(_ command: String, in directory: URL, completion: @escaping (Bool) -> Void) {
        DispatchQueue.main.async {
            self.isRunning = true
            self.output = ""
            self.error = ""
        }
        
        let process = Process()
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        
        self.process = process
        
        // Configure process
        process.currentDirectoryURL = directory
        process.standardOutput = outputPipe
        process.standardError = errorPipe
        
        // Parse command into executable and arguments
        let components = parseCommand(command)
        guard !components.isEmpty else {
            DispatchQueue.main.async {
                self.error = "Invalid command"
                self.isRunning = false
                completion(false)
            }
            return
        }
        
        let executable = components[0]
        let arguments = Array(components.dropFirst())
        
        // Set up executable path
        if executable.hasPrefix("/") {
            process.executableURL = URL(fileURLWithPath: executable)
        } else {
            process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            process.arguments = [executable] + arguments
        }
        
        if process.executableURL?.path == "/usr/bin/env" {
            // For env, arguments are already set
        } else {
            process.arguments = arguments
        }
        
        do {
            // Start process
            try process.run()
            
            // Read output asynchronously
            let outputHandle = outputPipe.fileHandleForReading
            let errorHandle = errorPipe.fileHandleForReading
            
            outputHandle.readabilityHandler = { handle in
                let data = handle.availableData
                if !data.isEmpty {
                    let output = String(data: data, encoding: .utf8) ?? ""
                    DispatchQueue.main.async {
                        self.output += output
                    }
                }
            }
            
            errorHandle.readabilityHandler = { handle in
                let data = handle.availableData
                if !data.isEmpty {
                    let error = String(data: data, encoding: .utf8) ?? ""
                    DispatchQueue.main.async {
                        self.error += error
                    }
                }
            }
            
            // Wait for completion
            process.waitUntilExit()
            
            // Clean up handlers
            outputHandle.readabilityHandler = nil
            errorHandle.readabilityHandler = nil
            
            // Final read
            let remainingOutput = outputHandle.readDataToEndOfFile()
            let remainingError = errorHandle.readDataToEndOfFile()
            
            DispatchQueue.main.async {
                if !remainingOutput.isEmpty {
                    let output = String(data: remainingOutput, encoding: .utf8) ?? ""
                    self.output += output
                }
                
                if !remainingError.isEmpty {
                    let error = String(data: remainingError, encoding: .utf8) ?? ""
                    self.error += error
                }
                
                self.isRunning = false
                self.process = nil
                completion(process.terminationStatus == 0)
            }
            
        } catch {
            DispatchQueue.main.async {
                self.error = "Failed to execute: \(error.localizedDescription)"
                self.isRunning = false
                self.process = nil
                completion(false)
            }
        }
    }
    
    private func parseCommand(_ command: String) -> [String] {
        var components: [String] = []
        var currentComponent = ""
        var inQuotes = false
        var escapeNext = false
        
        for char in command {
            if escapeNext {
                currentComponent.append(char)
                escapeNext = false
            } else if char == "\\" {
                escapeNext = true
            } else if char == "\"" || char == "'" {
                inQuotes.toggle()
            } else if char == " " && !inQuotes {
                if !currentComponent.isEmpty {
                    components.append(currentComponent)
                    currentComponent = ""
                }
            } else {
                currentComponent.append(char)
            }
        }
        
        if !currentComponent.isEmpty {
            components.append(currentComponent)
        }
        
        return components
    }
    
    func terminate() {
        process?.terminate()
        DispatchQueue.main.async {
            self.isRunning = false
            self.process = nil
        }
    }
    
    func interrupt() {
        process?.interrupt()
    }
    
    deinit {
        terminate()
    }
}