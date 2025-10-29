import SwiftUI

class RenameDialogManager: ObservableObject {
    @Published var isShowing = false
    @Published var renameText = ""
    
    private var onRename: ((String) -> Void)?
    private var onCancel: (() -> Void)?
    
    func showRename(currentName: String, onRename: @escaping (String) -> Void, onCancel: @escaping () -> Void) {
        self.renameText = currentName
        self.onRename = onRename
        self.onCancel = onCancel
        self.isShowing = true
    }
    
    func performRename() {
        guard !renameText.isEmpty else {
            cancel()
            return
        }
        onRename?(renameText)
        cleanup()
    }
    
    func cancel() {
        onCancel?()
        cleanup()
    }
    
    private func cleanup() {
        isShowing = false
        renameText = ""
        onRename = nil
        onCancel = nil
    }
}