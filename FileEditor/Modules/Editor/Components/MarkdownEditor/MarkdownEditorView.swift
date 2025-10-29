import SwiftUI

struct MarkdownEditorView: View {
    let file: URL
    @Binding var content: String
    @Binding var hasUnsavedChanges: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Markdown Toolbar
            MarkdownToolbar(fileName: file.lastPathComponent)
            
            Divider()
            
            // WYSIWYG Editor
            WYSIWYGView(
                content: Binding(
                    get: { content },
                    set: { newValue in
                        content = newValue
                        hasUnsavedChanges = true
                    }
                )
            )
        }
        .background(Color(.textBackgroundColor))
    }
}

#Preview {
    MarkdownEditorView(
        file: URL(fileURLWithPath: "/tmp/test.md"),
        content: .constant("# Hello World\n\nThis is a **markdown** document."),
        hasUnsavedChanges: .constant(false)
    )
    .frame(width: 800, height: 600)
}