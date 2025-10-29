import Foundation
import SwiftUI

class FileInfo: ObservableObject, Identifiable {
    let id = UUID()
    let url: URL
    let name: String
    let isDirectory: Bool
    let lastModified: Date
    @Published var wordCount: Int? = nil
    @Published var isWordCountLoading: Bool = false
    
    init(url: URL) {
        self.url = url
        self.name = url.lastPathComponent
        
        var isDir: ObjCBool = false
        Foundation.FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir)
        self.isDirectory = isDir.boolValue
        
        if let attributes = try? Foundation.FileManager.default.attributesOfItem(atPath: url.path),
           let modDate = attributes[.modificationDate] as? Date {
            self.lastModified = modDate
        } else {
            self.lastModified = Date()
        }
    }
}

enum SortType {
    case name, wordCount, lastModified
}

enum SortOrder {
    case ascending, descending
}

class FileBrowserModel: ObservableObject {
    @Published var fileInfos: [FileInfo] = []
    @Published var currentDirectory: URL
    @Published var selectedFile: URL?
    @Published var isLoading = false
    @Published var sortType: SortType = .name
    @Published var sortOrder: SortOrder = .ascending
    @Published var nameColumnWidth: CGFloat = 150
    @Published var wordsColumnWidth: CGFloat = 60
    @Published var modifiedColumnWidth: CGFloat = 80
    
    // Backward compatibility
    var files: [URL] {
        return fileInfos.map { $0.url }
    }
    
    private let lastDirectoryKey = "LastOpenedDirectory"
    private let lastSelectedFileKey = "LastSelectedFile"
    private let nameColumnWidthKey = "NameColumnWidth"
    private let wordsColumnWidthKey = "WordsColumnWidth"
    private let modifiedColumnWidthKey = "ModifiedColumnWidth"
    
    init(initialDirectory: URL? = nil) {
        if let directory = initialDirectory {
            self.currentDirectory = directory
        } else {
            if let lastPath = UserDefaults.standard.string(forKey: lastDirectoryKey),
               let lastURL = URL(string: lastPath),
               Foundation.FileManager.default.fileExists(atPath: lastURL.path) {
                self.currentDirectory = lastURL
            } else {
                self.currentDirectory = Foundation.FileManager.default.homeDirectoryForCurrentUser
            }
        }
        loadFiles()
        loadLastSelectedFile()
        loadColumnWidths()
    }
    
    private func loadColumnWidths() {
        let savedNameWidth = UserDefaults.standard.double(forKey: nameColumnWidthKey)
        if savedNameWidth > 50 {
            nameColumnWidth = savedNameWidth
        }
        
        let savedWordsWidth = UserDefaults.standard.double(forKey: wordsColumnWidthKey)
        if savedWordsWidth > 30 {
            wordsColumnWidth = savedWordsWidth
        }
        
        let savedModifiedWidth = UserDefaults.standard.double(forKey: modifiedColumnWidthKey)
        if savedModifiedWidth > 50 {
            modifiedColumnWidth = savedModifiedWidth
        }
    }
    
    func saveColumnWidth(_ width: CGFloat, for column: String) {
        switch column {
        case "name":
            nameColumnWidth = width
            UserDefaults.standard.set(Double(width), forKey: nameColumnWidthKey)
        case "words":
            wordsColumnWidth = width
            UserDefaults.standard.set(Double(width), forKey: wordsColumnWidthKey)
        case "modified":
            modifiedColumnWidth = width
            UserDefaults.standard.set(Double(width), forKey: modifiedColumnWidthKey)
        default:
            break
        }
    }
    
    private func loadLastSelectedFile() {
        if let lastFilePath = UserDefaults.standard.string(forKey: lastSelectedFileKey),
           let lastFileURL = URL(string: lastFilePath),
           Foundation.FileManager.default.fileExists(atPath: lastFileURL.path) {
            self.selectedFile = lastFileURL
        }
    }
    
    private func saveSelectedFile() {
        if let file = selectedFile {
            UserDefaults.standard.set(file.absoluteString, forKey: lastSelectedFileKey)
        } else {
            UserDefaults.standard.removeObject(forKey: lastSelectedFileKey)
        }
    }
    
    private func saveCurrentDirectory() {
        UserDefaults.standard.set(currentDirectory.absoluteString, forKey: lastDirectoryKey)
    }
    
    func loadFiles() {
        isLoading = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let urls = FileManagerHelper.listDirectoryContents(self.currentDirectory)
            let fileInfos = urls.map { FileInfo(url: $0) }
            
            DispatchQueue.main.async {
                self.fileInfos = fileInfos
                self.sortFiles()
                self.isLoading = false
                
                // Start word counting for text files in background
                self.startWordCounting()
            }
        }
    }
    
    private func startWordCounting() {
        for fileInfo in fileInfos {
            if !fileInfo.isDirectory && isTextFile(fileInfo.url) {
                fileInfo.isWordCountLoading = true
                
                DispatchQueue.global(qos: .background).async {
                    let count = self.countWords(in: fileInfo.url)
                    
                    DispatchQueue.main.async {
                        fileInfo.wordCount = count
                        fileInfo.isWordCountLoading = false
                        self.sortFiles() // Re-sort if sorting by word count
                    }
                }
            }
        }
    }
    
    private func isTextFile(_ url: URL) -> Bool {
        let textExtensions = [
            // Text files
            "txt", "text", "log", "readme",
            // Markdown
            "md", "markdown", "mdown", "mkd", "mdwn", "mkdn", "mdtxt", "mdtext",
            // Programming languages
            "swift", "js", "ts", "jsx", "tsx", "css", "scss", "sass", "less",
            "html", "htm", "xml", "xhtml", "vue", "php", "asp",
            "py", "pyw", "rb", "rbw", "rake", "gemspec",
            "java", "class", "kt", "kts", "scala", "groovy",
            "c", "cpp", "cc", "cxx", "h", "hpp", "hxx", "m", "mm",
            "cs", "vb", "fs", "fsx", "fsi", "rs", "go", "dart",
            "r", "R", "sql", "lua", "perl", "pl", "sh", "bash", "zsh", "fish",
            // Config files
            "json", "yaml", "yml", "toml", "ini", "cfg", "conf", "config",
            "env", "properties", "props", "plist", "gitignore", "gitconfig",
            "editorconfig", "eslintrc", "prettierrc", "babelrc",
            // Build files
            "makefile", "dockerfile", "vagrantfile", "gemfile", "podfile",
            "csproj", "vbproj", "sln", "xcodeproj", "pbxproj",
            // Web
            "htaccess", "nginx", "apache"
        ]
        return textExtensions.contains(url.pathExtension.lowercased()) || 
               url.lastPathComponent.lowercased() == "makefile" ||
               url.lastPathComponent.lowercased() == "dockerfile" ||
               url.lastPathComponent.lowercased() == "vagrantfile" ||
               url.lastPathComponent.lowercased() == "gemfile" ||
               url.lastPathComponent.lowercased() == "podfile"
    }
    
    private func countWords(in url: URL) -> Int {
        guard let content = try? String(contentsOf: url, encoding: .utf8) else { return 0 }
        
        let words = content.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
        
        return words.count
    }
    
    func sortFiles() {
        fileInfos.sort { file1, file2 in
            // Always put directories first
            if file1.isDirectory != file2.isDirectory {
                return file1.isDirectory
            }
            
            let result: Bool
            switch sortType {
            case .name:
                result = file1.name.localizedCaseInsensitiveCompare(file2.name) == .orderedAscending
            case .wordCount:
                let count1 = file1.wordCount ?? 0
                let count2 = file2.wordCount ?? 0
                result = count1 < count2
            case .lastModified:
                result = file1.lastModified < file2.lastModified
            }
            
            return sortOrder == .ascending ? result : !result
        }
    }
    
    func setSortType(_ type: SortType) {
        if sortType == type {
            sortOrder = sortOrder == .ascending ? .descending : .ascending
        } else {
            sortType = type
            sortOrder = .ascending
        }
        sortFiles()
    }
    
    func navigateToDirectory(_ url: URL) {
        currentDirectory = url
        selectedFile = nil
        saveCurrentDirectory()
        loadFiles()
    }
    
    func selectFile(_ url: URL) {
        selectedFile = url
        saveSelectedFile()
    }
    
    func canNavigateUp() -> Bool {
        return currentDirectory.path != "/"
    }
    
    func navigateUp() {
        if canNavigateUp() {
            navigateToDirectory(currentDirectory.deletingLastPathComponent())
        }
    }
    
    func isDirectory(_ url: URL) -> Bool {
        var isDirectory: ObjCBool = false
        Foundation.FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory)
        return isDirectory.boolValue
    }
    
    func fileIcon(for url: URL) -> String {
        if isDirectory(url) {
            return "folder"
        }
        
        switch url.pathExtension.lowercased() {
        case "md", "markdown":
            return "doc.richtext"
        case "txt":
            return "doc.plaintext"
        case "swift":
            return "swift"
        case "js", "json":
            return "doc.text"
        case "css":
            return "paintbrush"
        case "png", "jpg", "jpeg", "gif":
            return "photo"
        default:
            return "doc"
        }
    }
    
    // MARK: - File Operations
    
    func createNewFolder(name: String) throws {
        let newFolderURL = currentDirectory.appendingPathComponent(name)
        
        if FileManager.default.fileExists(atPath: newFolderURL.path) {
            throw FileOperationError.fileExists(name)
        }
        
        try FileManager.default.createDirectory(at: newFolderURL, withIntermediateDirectories: false, attributes: nil)
        loadFiles() // Refresh the view
    }
    
    func createNewFile(name: String, content: String = "") throws -> URL {
        let newFileURL = currentDirectory.appendingPathComponent(name)
        
        if FileManager.default.fileExists(atPath: newFileURL.path) {
            throw FileOperationError.fileExists(name)
        }
        
        try content.write(to: newFileURL, atomically: true, encoding: .utf8)
        loadFiles() // Refresh the view
        
        return newFileURL
    }
    
    func deleteFile(_ url: URL) throws {
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw FileOperationError.fileNotFound(url.lastPathComponent)
        }
        
        // If it's the currently selected file, clear selection
        if selectedFile == url {
            selectedFile = nil
            saveSelectedFile()
        }
        
        try FileManager.default.removeItem(at: url)
        loadFiles() // Refresh the view
    }
    
    func deleteFolder(_ url: URL) throws {
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw FileOperationError.fileNotFound(url.lastPathComponent)
        }
        
        var isDirectory: ObjCBool = false
        FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory)
        
        guard isDirectory.boolValue else {
            throw FileOperationError.notADirectory(url.lastPathComponent)
        }
        
        try FileManager.default.removeItem(at: url)
        loadFiles() // Refresh the view
    }
    
    func renameItem(_ url: URL, newName: String) throws {
        let newURL = url.deletingLastPathComponent().appendingPathComponent(newName)
        
        if FileManager.default.fileExists(atPath: newURL.path) {
            throw FileOperationError.fileExists(newName)
        }
        
        try FileManager.default.moveItem(at: url, to: newURL)
        
        // Update selected file if it was the renamed item
        if selectedFile == url {
            selectedFile = newURL
            saveSelectedFile()
        }
        
        loadFiles() // Refresh the view
    }
}

enum FileOperationError: LocalizedError {
    case fileExists(String)
    case fileNotFound(String)
    case notADirectory(String)
    case permissionDenied(String)
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .fileExists(let name):
            return "A file or folder named '\(name)' already exists."
        case .fileNotFound(let name):
            return "The file or folder '\(name)' could not be found."
        case .notADirectory(let name):
            return "'\(name)' is not a directory."
        case .permissionDenied(let name):
            return "Permission denied for '\(name)'."
        case .unknown(let message):
            return "An error occurred: \(message)"
        }
    }
}