import SwiftUI
import Foundation

enum ContextMenuAction {
    case rename
    case delete
    case newFolder
}


// MARK: - Data Models
struct TreeNode: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let url: URL
    let isDirectory: Bool
    var children: [TreeNode] = []
    var isExpanded: Bool = false
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: TreeNode, rhs: TreeNode) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Tree View
struct SimpleTreeView: View {
    @ObservedObject var model: FileBrowserModel
    @EnvironmentObject var renameManager: RenameDialogManager
    @State private var selectedNodeId: UUID?
    @State private var expandedNodes: Set<UUID> = []
    @State private var rootNode: TreeNode?
    @State private var showingNewFolderAlert = false
    @State private var showingNewFileAlert = false
    @State private var showingRenameAlert = false
    @State private var showingDeleteAlert = false
    @State private var newItemName = ""
    @State private var alertErrorMessage = ""
    @State private var showingErrorAlert = false
    @State private var contextMenuNode: TreeNode?
    @State private var renameNodeId: UUID?
    
    var body: some View {
        ScrollView {
            if let rootNode = rootNode {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(rootNode.children, id: \.id) { node in
                        TreeNodeRow(
                            node: node,
                            level: 0,
                            selectedNodeId: $selectedNodeId,
                            expandedNodes: $expandedNodes,
                            onSelect: { selectedNode in
                                if selectedNode.isDirectory {
                                    toggleExpansion(for: selectedNode.id)
                                } else {
                                    model.selectFile(selectedNode.url)
                                }
                            },
                            onContextMenu: { node, action in
                                contextMenuNode = node
                                switch action {
                                case .rename:
                                    startRename(for: node)
                                case .delete:
                                    showingDeleteAlert = true
                                case .newFolder:
                                    newItemName = ""
                                    showingNewFolderAlert = true
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
            }
        }
        .onAppear {
            loadDirectoryTree()
        }
        .onChange(of: model.currentDirectory) { _, _ in
            loadDirectoryTree()
        }
        .alert("New Folder", isPresented: $showingNewFolderAlert) {
            TextField("Folder name", text: $newItemName)
            Button("Create") {
                createNewFolder()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Enter a name for the new folder")
        }
        .alert("New File", isPresented: $showingNewFileAlert) {
            TextField("File name", text: $newItemName)
            Button("Create") {
                createNewFile()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Enter a name for the new file")
        }
        .alert("Rename", isPresented: $showingRenameAlert) {
            TextField("New name", text: $newItemName)
            Button("Rename") {
                renameItem()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Enter a new name")
        }
        .alert("Delete", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                deleteItem()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            if let node = contextMenuNode {
                Text("Are you sure you want to delete '\(node.name)'?")
            }
        }
        .alert("Error", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text(alertErrorMessage)
        }
    }
    
    private func loadDirectoryTree() {
        // Store currently expanded paths before rebuilding
        let expandedPaths = getExpandedPaths()
        rootNode = createTreeNode(for: model.currentDirectory)
        // Restore expansion state after rebuilding
        restoreExpansionState(expandedPaths: expandedPaths)
    }
    
    private func createTreeNode(for url: URL) -> TreeNode {
        let name = url.lastPathComponent.isEmpty ? url.path : url.lastPathComponent
        var node = TreeNode(name: name, url: url, isDirectory: true)
        
        // Load children
        do {
            let contents = try FileManager.default.contentsOfDirectory(
                at: url,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles]
            )
            
            let filteredContents = contents.filter { fileURL in
                var isDirectory: ObjCBool = false
                FileManager.default.fileExists(atPath: fileURL.path, isDirectory: &isDirectory)
                
                if isDirectory.boolValue {
                    return true
                } else {
                    let extensions = ["md", "markdown", "mdown", "mkd", "mdwn", "mkdn", "mdtxt", "mdtext", "txt", "text"]
                    return extensions.contains(fileURL.pathExtension.lowercased())
                }
            }
            
            let sortedContents = filteredContents.sorted { url1, url2 in
                var isDir1: ObjCBool = false
                var isDir2: ObjCBool = false
                FileManager.default.fileExists(atPath: url1.path, isDirectory: &isDir1)
                FileManager.default.fileExists(atPath: url2.path, isDirectory: &isDir2)
                
                // Directories first, then files
                if isDir1.boolValue && !isDir2.boolValue {
                    return true
                } else if !isDir1.boolValue && isDir2.boolValue {
                    return false
                } else {
                    return url1.lastPathComponent.localizedCaseInsensitiveCompare(url2.lastPathComponent) == .orderedAscending
                }
            }
            
            node.children = sortedContents.map { childURL in
                var isDirectory: ObjCBool = false
                FileManager.default.fileExists(atPath: childURL.path, isDirectory: &isDirectory)
                
                if isDirectory.boolValue {
                    return createTreeNode(for: childURL)
                } else {
                    return TreeNode(name: childURL.lastPathComponent, url: childURL, isDirectory: false)
                }
            }
        } catch {
            print("Error loading directory contents: \(error)")
        }
        
        return node
    }
    
    private func toggleExpansion(for nodeId: UUID) {
        if expandedNodes.contains(nodeId) {
            expandedNodes.remove(nodeId)
        } else {
            expandedNodes.insert(nodeId)
        }
    }
    
    // MARK: - File Operations
    
    private func createNewFolder() {
        guard !newItemName.isEmpty else { return }
        
        do {
            try model.createNewFolder(name: newItemName)
            loadDirectoryTree()
        } catch {
            alertErrorMessage = error.localizedDescription
            showingErrorAlert = true
        }
    }
    
    private func createNewFile() {
        guard !newItemName.isEmpty else { return }
        
        do {
            let newFileURL = try model.createNewFile(name: newItemName)
            loadDirectoryTree()
            // Select the newly created file
            model.selectFile(newFileURL)
        } catch {
            alertErrorMessage = error.localizedDescription
            showingErrorAlert = true
        }
    }
    
    private func renameItem() {
        guard !newItemName.isEmpty, let node = contextMenuNode else { return }
        
        do {
            try model.renameItem(node.url, newName: newItemName)
            loadDirectoryTree()
        } catch {
            alertErrorMessage = error.localizedDescription
            showingErrorAlert = true
        }
    }
    
    private func deleteItem() {
        guard let node = contextMenuNode else { return }
        
        do {
            if node.isDirectory {
                try model.deleteFolder(node.url)
            } else {
                try model.deleteFile(node.url)
            }
            loadDirectoryTree()
        } catch {
            alertErrorMessage = error.localizedDescription
            showingErrorAlert = true
        }
    }
    
    // MARK: - Rename Functions
    
    private func startRename(for node: TreeNode) {
        renameNodeId = node.id
        
        // For files, only edit the name part without extension
        let currentName: String
        if !node.isDirectory {
            currentName = node.url.deletingPathExtension().lastPathComponent
        } else {
            // For directories, edit the full name
            currentName = node.name
        }
        
        renameManager.showRename(
            currentName: currentName,
            onRename: { newName in
                self.finishRename(for: node, newName: newName)
            },
            onCancel: {
                self.cancelRename()
            }
        )
    }
    
    private func finishRename(for node: TreeNode, newName: String) {
        guard !newName.isEmpty else {
            cancelRename()
            return
        }
        
        let finalName: String
        
        if !node.isDirectory {
            // For files, preserve the original extension
            let originalExtension = node.url.pathExtension
            if !originalExtension.isEmpty {
                finalName = "\(newName).\(originalExtension)"
            } else {
                finalName = newName
            }
        } else {
            // For directories, use the new name as-is
            finalName = newName
        }
        
        // Check if the name actually changed
        guard finalName != node.name else {
            cancelRename()
            return
        }
        
        do {
            try model.renameItem(node.url, newName: finalName)
            loadDirectoryTree()
            cancelRename()
        } catch {
            alertErrorMessage = error.localizedDescription
            showingErrorAlert = true
            cancelRename()
        }
    }
    
    private func cancelRename() {
        renameNodeId = nil
    }
    
    // Helper function to find a node by ID recursively
    private func findNode(by id: UUID, in nodes: [TreeNode]) -> TreeNode? {
        for node in nodes {
            if node.id == id {
                return node
            }
            if let foundNode = findNode(by: id, in: node.children) {
                return foundNode
            }
        }
        return nil
    }
    
    // Get currently expanded folder paths
    private func getExpandedPaths() -> Set<String> {
        guard let rootNode = rootNode else { return Set() }
        var expandedPaths = Set<String>()
        collectExpandedPaths(from: rootNode, expandedNodes: expandedNodes, into: &expandedPaths)
        return expandedPaths
    }
    
    // Recursively collect expanded folder paths
    private func collectExpandedPaths(from node: TreeNode, expandedNodes: Set<UUID>, into paths: inout Set<String>) {
        if node.isDirectory && expandedNodes.contains(node.id) {
            paths.insert(node.url.path)
        }
        for child in node.children {
            collectExpandedPaths(from: child, expandedNodes: expandedNodes, into: &paths)
        }
    }
    
    // Restore expansion state based on folder paths
    private func restoreExpansionState(expandedPaths: Set<String>) {
        guard let rootNode = rootNode else { return }
        var newExpandedNodes = Set<UUID>()
        restoreExpansionStateRecursive(node: rootNode, expandedPaths: expandedPaths, expandedNodes: &newExpandedNodes)
        expandedNodes = newExpandedNodes
    }
    
    // Recursively restore expansion state
    private func restoreExpansionStateRecursive(node: TreeNode, expandedPaths: Set<String>, expandedNodes: inout Set<UUID>) {
        if node.isDirectory && expandedPaths.contains(node.url.path) {
            expandedNodes.insert(node.id)
        }
        for child in node.children {
            restoreExpansionStateRecursive(node: child, expandedPaths: expandedPaths, expandedNodes: &expandedNodes)
        }
    }
}

// MARK: - Tree Node Row
struct TreeNodeRow: View {
    let node: TreeNode
    let level: Int
    @Binding var selectedNodeId: UUID?
    @Binding var expandedNodes: Set<UUID>
    let onSelect: (TreeNode) -> Void
    let onContextMenu: (TreeNode, ContextMenuAction) -> Void
    
    private var isSelected: Bool {
        selectedNodeId == node.id
    }
    
    private var isExpanded: Bool {
        expandedNodes.contains(node.id)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Current node row
            HStack(spacing: 4) {
                // Indentation
                Spacer()
                    .frame(width: CGFloat(level * 16))
                
                // Icon
                if node.isDirectory {
                    if let imagePath = Bundle.main.path(forResource: isExpanded ? "folder-open" : "folder", ofType: "svg"),
                       let svgImage = NSImage(contentsOfFile: imagePath) {
                        Image(nsImage: svgImage)
                            .resizable()
                            .frame(width: 14, height: 14)
                            .foregroundColor(.blue)
                    } else {
                        Image(systemName: isExpanded ? "folder.fill" : "folder")
                            .foregroundColor(.blue)
                            .font(.system(size: 14))
                    }
                } else {
                    // Special icon for claude.md files (case insensitive)
                    if node.name.lowercased() == "claude.md" {
                        if let imagePath = Bundle.main.path(forResource: "user-pen", ofType: "svg"),
                           let svgImage = NSImage(contentsOfFile: imagePath) {
                            Image(nsImage: svgImage)
                                .resizable()
                                .frame(width: 12, height: 12)
                                .foregroundColor(.orange)
                        } else {
                            Image(systemName: "person.crop.circle.fill")
                                .foregroundColor(.orange)
                                .font(.system(size: 12))
                        }
                    } else {
                        Image(systemName: "doc.text")
                            .foregroundColor(.secondary)
                            .font(.system(size: 12))
                    }
                }
                
                // File/folder name and word count
                HStack(spacing: 4) {
                    Text(node.name)
                        .font(.system(size: 13, weight: isSelected ? .medium : .regular))
                        .foregroundColor(isSelected ? .blue : .primary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    
                    // Show word count for text/markdown files
                    if !node.isDirectory {
                        let fileExtension = node.url.pathExtension.lowercased()
                        let textExtensions = ["md", "markdown", "mdown", "mkd", "mdwn", "mkdn", "mdtxt", "mdtext", "txt", "text"]
                        
                        if textExtensions.contains(fileExtension) {
                            Text("(\(self.wordCount(for: node.url)) words)")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                                .opacity(0.7)
                        }
                    }
                }
                
                Spacer()
            }
            .frame(height: 20)
            .contentShape(Rectangle())
            .onTapGesture {
                selectedNodeId = node.id
                onSelect(node)
            }
            .background(
                isSelected ? Color.blue.opacity(0.1) : Color.clear
            )
            .cornerRadius(4)
            .contextMenu {
                Button("New Folder") {
                    onContextMenu(node, .newFolder)
                }
                Divider()
                Button("Rename") {
                    onContextMenu(node, .rename)
                }
                Button("Delete", role: .destructive) {
                    onContextMenu(node, .delete)
                }
            }
            
            // Children (if expanded)
            if node.isDirectory && isExpanded {
                ForEach(node.children, id: \.id) { childNode in
                    TreeNodeRow(
                        node: childNode,
                        level: level + 1,
                        selectedNodeId: $selectedNodeId,
                        expandedNodes: $expandedNodes,
                        onSelect: onSelect,
                        onContextMenu: onContextMenu
                    )
                }
            }
        }
    }
    
    // Calculate word count for a file
    private func wordCount(for url: URL) -> Int {
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            let words = content.components(separatedBy: .whitespacesAndNewlines)
                .filter { !$0.isEmpty }
            return words.count
        } catch {
            return 0
        }
    }
}

#Preview {
    SimpleTreeView(model: FileBrowserModel())
        .environmentObject(RenameDialogManager())
        .frame(width: 300, height: 400)
}