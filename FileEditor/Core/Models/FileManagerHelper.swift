import Foundation

class FileManagerHelper: ObservableObject {
    static func loadFileContent(from url: URL, completion: @escaping (Result<String, Error>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let content = try String(contentsOf: url, encoding: .utf8)
                DispatchQueue.main.async {
                    completion(.success(content))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    static func saveFileContent(_ content: String, to url: URL, completion: @escaping (Result<Void, Error>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try content.write(to: url, atomically: true, encoding: .utf8)
                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    static func isMarkdownFile(_ url: URL) -> Bool {
        let markdownExtensions = ["md", "markdown", "mdown", "mkd", "mdwn", "mkdn", "mdtxt", "mdtext", "txt", "text"]
        return markdownExtensions.contains(url.pathExtension.lowercased())
    }
    
    static func listDirectoryContents(_ url: URL) -> [URL] {
        do {
            let contents = try Foundation.FileManager.default.contentsOfDirectory(
                at: url,
                includingPropertiesForKeys: [.isDirectoryKey, .nameKey],
                options: [.skipsHiddenFiles]
            )
            
            // Filter to only show directories and markdown/text files
            let filteredContents = contents.filter { fileURL in
                // Check if it's a directory
                var isDirectory: ObjCBool = false
                Foundation.FileManager.default.fileExists(atPath: fileURL.path, isDirectory: &isDirectory)
                if isDirectory.boolValue {
                    return true
                }
                
                // Check if it's a markdown or text file
                return isMarkdownFile(fileURL)
            }
            
            return filteredContents.sorted { $0.lastPathComponent < $1.lastPathComponent }
        } catch {
            print("Error listing directory contents: \(error)")
            return []
        }
    }
}