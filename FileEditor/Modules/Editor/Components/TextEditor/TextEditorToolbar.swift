import SwiftUI

struct TextEditorToolbar: View {
    @Binding var showLineNumbers: Bool
    @Binding var fontSize: Double
    let fileName: String
    
    var body: some View {
        HStack(spacing: 12) {
            // File Info
            HStack(spacing: 8) {
                Image(systemName: "doc.plaintext")
                    .foregroundColor(.green)
                
                Text(fileName)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            // Editor Controls
            HStack(spacing: 12) {
                // Line Numbers Toggle
                Button(action: { showLineNumbers.toggle() }) {
                    Image(systemName: showLineNumbers ? "list.number" : "list.number")
                        .foregroundColor(showLineNumbers ? .blue : .secondary)
                }
                .buttonStyle(.borderless)
                .help("Toggle line numbers")
                
                Divider()
                    .frame(height: 16)
                
                // Font Size Controls
                HStack(spacing: 4) {
                    Button(action: { 
                        if fontSize > 10 {
                            fontSize -= 1 
                        }
                    }) {
                        Image(systemName: "minus")
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.borderless)
                    .help("Decrease font size")
                    
                    Text("\(Int(fontSize))")
                        .font(.system(size: 12, design: .monospaced))
                        .frame(minWidth: 24)
                        .foregroundColor(.secondary)
                    
                    Button(action: { 
                        if fontSize < 24 {
                            fontSize += 1 
                        }
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.borderless)
                    .help("Increase font size")
                }
                
                Divider()
                    .frame(height: 16)
                
                // Word Wrap Toggle
                Button(action: {
                    // TODO: Implement word wrap
                }) {
                    Image(systemName: "text.alignleft")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.borderless)
                .help("Toggle word wrap")
                
                // Find & Replace
                Button(action: {
                    // TODO: Implement find & replace
                }) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.borderless)
                .help("Find & Replace")
                .keyboardShortcut("f", modifiers: .command)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color(.controlBackgroundColor))
    }
}

#Preview {
    TextEditorToolbar(
        showLineNumbers: .constant(true),
        fontSize: .constant(14),
        fileName: "example.txt"
    )
    .frame(width: 600, height: 40)
}