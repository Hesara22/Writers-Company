import SwiftUI

struct MarkdownToolbar: View {
    let fileName: String
    
    var body: some View {
        HStack(spacing: 12) {
            // File Info
            HStack(spacing: 8) {
                Image(systemName: "doc.richtext")
                    .foregroundColor(.blue)
                
                Text(fileName)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            // Markdown Actions
            HStack(spacing: 8) {
                // Bold
                ToolbarButton(
                    icon: "bold",
                    action: "bold",
                    tooltip: "Bold"
                )
                
                // Italic
                ToolbarButton(
                    icon: "italic",
                    action: "italic", 
                    tooltip: "Italic"
                )
                
                // Strike
                ToolbarButton(
                    icon: "strikethrough",
                    action: "strike",
                    tooltip: "Strikethrough"
                )
                
                Divider().frame(height: 16)
                
                // Heading
                ToolbarButton(
                    icon: "textformat.size",
                    action: "heading",
                    tooltip: "Heading"
                )
                
                Divider().frame(height: 16)
                
                // List
                ToolbarButton(
                    icon: "list.bullet",
                    action: "bulletList",
                    tooltip: "Bullet List"
                )
                
                // Ordered List
                ToolbarButton(
                    icon: "list.number",
                    action: "orderedList",
                    tooltip: "Numbered List"
                )
                
                Divider().frame(height: 16)
                
                // Quote
                ToolbarButton(
                    icon: "quote.opening",
                    action: "blockquote",
                    tooltip: "Quote"
                )
                
                // Link
                ToolbarButton(
                    icon: "link",
                    action: "link",
                    tooltip: "Link"
                )
                
                // Code
                ToolbarButton(
                    icon: "chevron.left.forwardslash.chevron.right",
                    action: "code",
                    tooltip: "Code"
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color(.controlBackgroundColor))
    }
}

struct ToolbarButton: View {
    let icon: String
    let action: String
    let tooltip: String
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: {
            executeMarkdownAction(action)
        }) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isHovered ? .primary : .secondary)
                .frame(width: 24, height: 24)
        }
        .buttonStyle(.borderless)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(isHovered ? Color(.controlAccentColor).opacity(0.1) : Color.clear)
        )
        .onHover { hovering in
            isHovered = hovering
        }
        .help(tooltip)
    }
    
    private func executeMarkdownAction(_ action: String) {
        NotificationCenter.default.post(
            name: NSNotification.Name("ExecuteMarkdownAction"),
            object: action
        )
    }
}

#Preview {
    MarkdownToolbar(fileName: "example.md")
        .frame(width: 600, height: 40)
}