import SwiftUI

struct TextEditorView: View {
    let file: URL
    @Binding var content: String
    @Binding var hasUnsavedChanges: Bool
    
    @State private var showLineNumbers: Bool = true
    @State private var fontSize: Double = 14
    @FocusState private var isEditorFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Text Editor Toolbar
            TextEditorToolbar(
                showLineNumbers: $showLineNumbers,
                fontSize: $fontSize,
                fileName: file.lastPathComponent
            )
            
            Divider()
            
            // Text Editor Area
            HStack(spacing: 0) {
                // Line Numbers (if enabled)
                if showLineNumbers {
                    LineNumberView(
                        content: content,
                        fontSize: fontSize
                    )
                    .frame(width: 60)
                    
                    Divider()
                }
                
                // Main Text Editor
                ScrollView([.horizontal, .vertical]) {
                    TextEditor(text: Binding(
                        get: { content },
                        set: { newValue in
                            content = newValue
                            hasUnsavedChanges = true
                        }
                    ))
                    .font(.system(size: fontSize, design: .monospaced))
                    .scrollContentBackground(.hidden)
                    .padding(16)
                    .frame(minHeight: 400)
                    .focused($isEditorFocused)
                }
                .background(Color(.textBackgroundColor))
            }
        }
        .onAppear {
            isEditorFocused = true
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("FocusEditor"))) { _ in
            isEditorFocused = true
        }
    }
}

struct LineNumberView: View {
    let content: String
    let fontSize: Double
    
    private var lineNumbers: [String] {
        let lines = content.components(separatedBy: .newlines)
        return (1...max(lines.count, 1)).map { String($0) }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .trailing, spacing: 0) {
                ForEach(lineNumbers.indices, id: \.self) { index in
                    Text(lineNumbers[index])
                        .font(.system(size: fontSize - 1, design: .monospaced))
                        .foregroundColor(.secondary)
                        .frame(height: fontSize * 1.2)
                        .padding(.trailing, 8)
                }
            }
            .padding(.top, 16)
        }
        .background(Color(.controlBackgroundColor))
    }
}

#Preview {
    TextEditorView(
        file: URL(fileURLWithPath: "/tmp/test.txt"),
        content: .constant("Hello World\nThis is a test file\nwith multiple lines"),
        hasUnsavedChanges: .constant(false)
    )
    .frame(width: 800, height: 600)
}