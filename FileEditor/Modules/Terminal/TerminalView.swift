import SwiftUI
import Foundation

struct TerminalView: View {
    let currentDirectory: URL
    @StateObject private var terminalModel = TerminalModel()
    @State private var currentCommand: String = ""
    @State private var isCollapsed: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Terminal Header
            TerminalHeader(
                isCollapsed: $isCollapsed,
                currentDirectory: currentDirectory
            )
            
            if !isCollapsed {
                Divider()
                
                // Terminal Output
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 2) {
                            ForEach(terminalModel.outputLines.indices, id: \.self) { index in
                                TerminalLineView(line: terminalModel.outputLines[index])
                                    .id(index)
                            }
                        }
                        .padding(8)
                    }
                    .background(Color.black)
                    .onChange(of: terminalModel.outputLines.count) { _ in
                        withAnimation {
                            proxy.scrollTo(terminalModel.outputLines.count - 1, anchor: .bottom)
                        }
                    }
                }
                
                Divider()
                
                // Command Input
                TerminalInputView(
                    command: $currentCommand,
                    currentDirectory: currentDirectory,
                    onExecute: { command in
                        terminalModel.executeCommand(command, in: currentDirectory)
                        currentCommand = ""
                    }
                )
            }
        }
        .background(Color(.controlBackgroundColor))
        .frame(minHeight: isCollapsed ? 40 : 200)
    }
}

struct TerminalHeader: View {
    @Binding var isCollapsed: Bool
    let currentDirectory: URL
    
    var body: some View {
        HStack {
            Button(action: { isCollapsed.toggle() }) {
                Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
                    .font(.system(size: 12, weight: .medium))
            }
            .buttonStyle(.borderless)
            
            Image(systemName: "terminal")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
            
            Text("Terminal")
                .font(.system(size: 13, weight: .medium))
            
            Spacer()
            
            Text(currentDirectory.lastPathComponent)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.controlBackgroundColor))
    }
}

struct TerminalLineView: View {
    let line: TerminalOutputLine
    
    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            if line.isCommand {
                Text("$")
                    .foregroundColor(.green)
                    .font(.system(.caption, design: .monospaced))
            }
            
            Text(line.content)
                .foregroundColor(line.isError ? .red : (line.isCommand ? .green : .white))
                .font(.system(.caption, design: .monospaced))
                .textSelection(.enabled)
            
            Spacer()
        }
    }
}

struct TerminalInputView: View {
    @Binding var command: String
    let currentDirectory: URL
    let onExecute: (String) -> Void
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            Text("$")
                .foregroundColor(.green)
                .font(.system(.body, design: .monospaced))
            
            TextField("Enter command...", text: $command)
                .textFieldStyle(.plain)
                .font(.system(.body, design: .monospaced))
                .focused($isInputFocused)
                .onSubmit {
                    if !command.isEmpty {
                        onExecute(command)
                    }
                }
            
            Button("Run") {
                if !command.isEmpty {
                    onExecute(command)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
        .padding(8)
        .background(Color.black)
        .onAppear {
            isInputFocused = true
        }
    }
}

#Preview {
    TerminalView(currentDirectory: Foundation.FileManager.default.homeDirectoryForCurrentUser)
        .frame(width: 400, height: 300)
}