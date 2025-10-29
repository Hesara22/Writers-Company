import SwiftUI

struct LoadingView: View {
    @State private var isAnimating = false
    
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: 16) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .scaleEffect(1.2)
                    .opacity(isAnimating ? 1.0 : 0.6)
                
                Text("Loading file...")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .opacity(isAnimating ? 1.0 : 0.6)
            }
            
            Spacer()
        }
        .background(Color(.textBackgroundColor))
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }
}

#Preview {
    LoadingView()
        .frame(width: 600, height: 400)
}