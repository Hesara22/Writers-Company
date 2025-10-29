import SwiftUI

struct FileActionToolbar: View {
    @Binding var currentDirectory: URL
    @Binding var showingFolderPicker: Bool
    var onNavigateUp: () -> Void
    var onRefresh: () -> Void
    
    var body: some View {
        HStack(spacing: 8) {
            // Current Directory Path
            ScrollView(.horizontal, showsIndicators: false) {
                Text(currentDirectory.lastPathComponent)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Change Folder Button
            Button(action: { showingFolderPicker = true }) {
                Image(systemName: "folder")
                    .font(.system(size: 14, weight: .medium))
            }
            .buttonStyle(.borderless)
            .help("Choose folder")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.controlBackgroundColor))
    }
}

#Preview {
    FileActionToolbar(
        currentDirectory: .constant(Foundation.FileManager.default.homeDirectoryForCurrentUser),
        showingFolderPicker: .constant(false),
        onNavigateUp: { print("Navigate up") },
        onRefresh: { print("Refresh") }
    )
    .frame(width: 300, height: 40)
}