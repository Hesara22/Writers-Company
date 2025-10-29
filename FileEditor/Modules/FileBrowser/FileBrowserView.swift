import SwiftUI
import UniformTypeIdentifiers

struct FileBrowserView: View {
    @Binding var selectedFile: URL?
    let onDirectoryChanged: (URL) -> Void
    @StateObject private var model = FileBrowserModel()
    @State private var showingFolderPicker = false
    
    var body: some View {
        VStack(spacing: 0) {
            // File Browser Header
            FileActionToolbar(
                currentDirectory: $model.currentDirectory,
                showingFolderPicker: $showingFolderPicker,
                onNavigateUp: {
                    model.navigateUp()
                },
                onRefresh: {
                    model.loadFiles()
                }
            )
            
            Divider()
            
            // File Tree
            SimpleTreeView(model: model)
        }
        .background(Color(.controlBackgroundColor))
        .onAppear {
            if selectedFile != model.selectedFile {
                selectedFile = model.selectedFile
            }
        }
        .onChange(of: model.selectedFile) { _, newValue in
            selectedFile = newValue
        }
        .onChange(of: model.currentDirectory) { _, newValue in
            onDirectoryChanged(newValue)
        }
        .fileImporter(
            isPresented: $showingFolderPicker,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    model.navigateToDirectory(url)
                }
            case .failure(let error):
                print("Error selecting folder: \(error)")
            }
        }
    }
}

#Preview {
    FileBrowserView(
        selectedFile: .constant(nil),
        onDirectoryChanged: { _ in }
    )
    .frame(width: 300, height: 600)
}