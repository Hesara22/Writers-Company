import SwiftUI
import WebKit

struct WYSIWYGView: NSViewRepresentable {
    @Binding var content: String
    @State private var lastSentContent: String = ""
    
    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        
        // Enable debugging
        if #available(macOS 13.3, *) {
            config.preferences.isElementFullscreenEnabled = true
        }
        config.preferences.setValue(true, forKey: "developerExtrasEnabled")
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        
        let coordinator = context.coordinator
        coordinator.webView = webView
        
        // Load the WYSIWYG editor HTML
        let htmlContent = HTMLGenerator.createEditorHTML()
        let baseURL = Bundle.main.resourceURL
        webView.loadHTMLString(htmlContent, baseURL: baseURL)
        
        return webView
    }
    
    func updateNSView(_ nsView: WKWebView, context: Context) {
        guard content != lastSentContent else {
            WYSIWYGLogger.log("Content unchanged, skipping update - \(content.count) chars")
            return
        }
        
        lastSentContent = content
        let escapedContent = JavaScriptBridge.escapeForJavaScript(content)
        let script = "if (window.updateEditorContent) { window.updateEditorContent(`\(escapedContent)`); }"
        
        nsView.evaluateJavaScript(script) { result, error in
            if let error = error {
                WYSIWYGLogger.log("Error updating WYSIWYG content: \(error)")
            } else {
                WYSIWYGLogger.log("Successfully updated WYSIWYG content")
            }
        }
    }
    
    func makeCoordinator() -> WYSIWYGCoordinator {
        WYSIWYGCoordinator(self)
    }
}

#Preview {
    WYSIWYGView(content: .constant("# Hello World\n\nThis is a **test** document."))
        .frame(width: 800, height: 600)
}