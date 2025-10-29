import SwiftUI

struct EditorView: View {
    let selectedFile: URL?
    @State private var fileContent: String = ""
    @State private var isLoading: Bool = false
    @State private var hasUnsavedChanges: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            if isLoading {
                LoadingView()
            } else if let file = selectedFile {
                if FileManagerHelper.isMarkdownFile(file) {
                    MarkdownEditorView(
                        file: file,
                        content: $fileContent,
                        hasUnsavedChanges: $hasUnsavedChanges
                    )
                } else {
                    TextEditorView(
                        file: file,
                        content: $fileContent,
                        hasUnsavedChanges: $hasUnsavedChanges
                    )
                }
            } else {
                WelcomeView()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SaveCurrentFile"))) { _ in
            saveFile()
        }
        .onChange(of: selectedFile) { newFile in
            loadFileContent(newFile)
        }
    }
    
    private func loadFileContent(_ file: URL?) {
        guard let file = file else {
            fileContent = ""
            hasUnsavedChanges = false
            return
        }
        
        isLoading = true
        FileManagerHelper.loadFileContent(from: file) { result in
            switch result {
            case .success(let content):
                fileContent = content
                hasUnsavedChanges = false
                isLoading = false
            case .failure(let error):
                fileContent = "Error loading file: \(error.localizedDescription)"
                hasUnsavedChanges = false
                isLoading = false
            }
        }
    }
    
    private func saveFile() {
        guard let file = selectedFile else { return }
        
        FileManagerHelper.saveFileContent(fileContent, to: file) { result in
            switch result {
            case .success():
                hasUnsavedChanges = false
            case .failure(let error):
                print("Error saving file: \(error)")
            }
        }
    }
}

#Preview {
    EditorView(selectedFile: nil)
        .frame(width: 800, height: 600)
}