import SwiftUI

@main
struct FileEditorApp: App {
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(after: .toolbar) {
                Button("Save") {
                    NotificationCenter.default.post(name: NSNotification.Name("SaveCurrentFile"), object: nil)
                }
                .keyboardShortcut("s", modifiers: .command)
            }
        }
    }
}