import SwiftUI

struct RenameDialogView: View {
    @ObservedObject var renameManager: RenameDialogManager
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Rename")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            TextField("Enter new name", text: $renameManager.renameText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .focused($isTextFieldFocused)
                .onSubmit {
                    renameManager.performRename()
                }
            
            HStack(spacing: 12) {
                Spacer()
                
                Button("Cancel") {
                    renameManager.cancel()
                }
                .keyboardShortcut(.cancelAction)
                .buttonStyle(.borderless)
                .controlSize(.large)
                
                Button("Rename") {
                    renameManager.performRename()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(renameManager.renameText.isEmpty)
            }
        }
        .padding(20)
        .frame(width: 320, height: 160)
        .fixedSize()
        .onAppear {
            isTextFieldFocused = true
        }
    }
}

#Preview {
    RenameDialogView(renameManager: RenameDialogManager())
}