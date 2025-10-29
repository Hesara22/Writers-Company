import SwiftUI

struct TopToolbarView: View {
    @State private var showingSettings = false
    
    var body: some View {
        HStack(spacing: 16) {
            Spacer()
            
            // Toolbar Actions
            HStack(spacing: 12) {
                // New File
                Button(action: {
                    // TODO: Implement new file creation
                }) {
                    Image(systemName: "doc.badge.plus")
                        .font(.system(size: 16))
                }
                .buttonStyle(.borderless)
                .help("New File")
                
                // Open File
                Button(action: {
                    // TODO: Implement file opening
                }) {
                    Image(systemName: "folder")
                        .font(.system(size: 16))
                }
                .buttonStyle(.borderless)
                .help("Open File")
                .keyboardShortcut("o", modifiers: .command)
                
                // Save
                Button(action: {
                    NotificationCenter.default.post(name: NSNotification.Name("SaveCurrentFile"), object: nil)
                }) {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 16))
                }
                .buttonStyle(.borderless)
                .help("Save")
                .keyboardShortcut("s", modifiers: .command)
                
                Divider()
                    .frame(height: 20)
                
                // Settings
                Button(action: {
                    showingSettings = true
                }) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 16))
                }
                .buttonStyle(.borderless)
                .help("Settings")
                .keyboardShortcut(",", modifiers: .command)
                
                Divider()
                    .frame(height: 20)
                
                // App Title
                Text("Writers & Company")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color(.controlBackgroundColor))
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Settings")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Settings panel coming soon...")
                .foregroundColor(.secondary)
            
            Button("Close") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(40)
        .frame(width: 400, height: 300)
    }
}

#Preview {
    TopToolbarView()
        .frame(width: 800, height: 50)
}