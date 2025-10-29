import SwiftUI

struct ContentView: View {
    @State private var selectedFile: URL?
    @State private var currentDirectory: URL = Foundation.FileManager.default.homeDirectoryForCurrentUser
    @State private var isSidebarCollapsed: Bool = false
    @StateObject private var renameManager = RenameDialogManager()
    
    var body: some View {
        VStack(spacing: 0) {
            // Main Content
            HSplitView {
                // Left Panel - File Browser
                if !isSidebarCollapsed {
                    FileBrowserView(
                        selectedFile: $selectedFile,
                        onDirectoryChanged: { newDirectory in
                            currentDirectory = newDirectory
                        }
                    )
                    .frame(minWidth: 200, idealWidth: 250, maxWidth: 500)
                }
                
                // Right Panel Container
                VSplitView {
                    // Top Right - Enhanced Editor
                    EditorView(selectedFile: selectedFile)
                        .frame(minHeight: 300, idealHeight: 400)
                    
                    // Bottom Right - Terminal
                    TerminalView(currentDirectory: currentDirectory)
                        .frame(minHeight: 150, idealHeight: 200)
                        .id(currentDirectory.path) // Force recreation on directory change
                }
                .frame(minWidth: 400)
            }
        }
        .frame(minWidth: 800, minHeight: 600)
        .environmentObject(renameManager)
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isSidebarCollapsed.toggle()
                    }
                }) {
                    Image(systemName: "sidebar.left")
                        .font(.system(size: 14, weight: .medium))
                }
                .buttonStyle(.borderless)
                .help("Toggle sidebar")
            }
            
            ToolbarItem(placement: .principal) {
                HStack {
                    if !isSidebarCollapsed {
                        Text(windowTitle)
                            .font(.headline)
                            .fontWeight(.medium)
                    } else {
                        Image(systemName: "w.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .sheet(isPresented: $renameManager.isShowing) {
            RenameDialogView(renameManager: renameManager)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TerminalDirectoryChanged"))) { notification in
            if let newDirectory = notification.object as? URL {
                currentDirectory = newDirectory
            }
        }
    }
    
    private var windowTitle: String {
        if let file = selectedFile {
            return "\(file.lastPathComponent) - Writers & Company"
        } else {
            return "Writers & Company"
        }
    }
}

#Preview {
    ContentView()
}