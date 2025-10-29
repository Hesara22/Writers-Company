import SwiftUI

struct WelcomeView: View {
    var body: some View {
        ZStack {
            // Background
            Color(.textBackgroundColor)
                .ignoresSafeArea()
            
            // Writers & Company background image
            if let logoImage = NSImage(named: "writers&company") {
                Image(nsImage: logoImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 300, maxHeight: 300)
                    .opacity(0.1)
                    .offset(x: -50, y: 0)
            }
            
            VStack {
                Spacer()
                
                VStack(spacing: 24) {
                    // Company logo (smaller version)
                    if let logoImage = NSImage(named: "writers&company") {
                        Image(nsImage: logoImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 80, height: 80)
                    } else {
                        Image(systemName: "doc.text.image")
                            .font(.system(size: 64))
                            .foregroundColor(.blue)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Welcome to Writers & Company")
                            .font(.title)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("Select a file from the browser to start editing")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    HStack(spacing: 16) {
                        FileTypeIndicator(
                            icon: "doc.richtext",
                            label: "Markdown",
                            color: .blue
                        )
                        
                        FileTypeIndicator(
                            icon: "doc.plaintext", 
                            label: "Text",
                            color: .green
                        )
                        
                        FileTypeIndicator(
                            icon: "swift",
                            label: "Code",
                            color: .orange
                        )
                    }
                    .padding(.top, 16)
                }
                
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct FileTypeIndicator: View {
    let icon: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    WelcomeView()
        .frame(width: 600, height: 400)
}