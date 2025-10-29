import Foundation
import WebKit

class WYSIWYGCoordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
    let parent: WYSIWYGView
    var webView: WKWebView?
    
    init(_ parent: WYSIWYGView) {
        self.parent = parent
        super.init()
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        self.webView = webView
        
        // Set up message handlers
        webView.configuration.userContentController.add(self, name: "contentChanged")
        webView.configuration.userContentController.add(self, name: "consoleLog")
        
        // Set initial content after editor loads
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            let escapedContent = JavaScriptBridge.escapeForJavaScript(self.parent.content)
            let script = "if (window.updateEditorContent) { window.updateEditorContent(`\(escapedContent)`); }"
            webView.evaluateJavaScript(script) { _, error in
                if let error = error {
                    WYSIWYGLogger.log("Error setting initial content: \(error)")
                } else {
                    WYSIWYGLogger.log("Successfully set initial content")
                }
            }
        }
        
        // Set up console logging
        let consoleScript = """
            console.log = (function(originalLog) {
                return function(...args) {
                    originalLog.apply(console, args);
                    window.webkit.messageHandlers.consoleLog.postMessage({
                        level: 'log',
                        message: args.join(' ')
                    });
                };
            })(console.log);
            
            console.error = (function(originalError) {
                return function(...args) {
                    originalError.apply(console, args);
                    window.webkit.messageHandlers.consoleLog.postMessage({
                        level: 'error',
                        message: args.join(' ')
                    });
                };
            })(console.error);
        """
        
        let userScript = WKUserScript(
            source: consoleScript,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: false
        )
        webView.configuration.userContentController.addUserScript(userScript)
    }
    
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        switch message.name {
        case "contentChanged":
            if let content = message.body as? String {
                DispatchQueue.main.async {
                    self.parent.content = content
                }
            }
            
        case "consoleLog":
            if let logData = message.body as? [String: Any],
               let level = logData["level"] as? String,
               let logMessage = logData["message"] as? String {
                WYSIWYGLogger.log("JS Console [\(level.uppercased())]: \(logMessage)")
            }
            
        default:
            break
        }
    }
    
    func executeAction(_ action: String) {
        guard let webView = webView else { return }
        
        let script = "if (window.executeAction) { window.executeAction('\(action)'); }"
        webView.evaluateJavaScript(script) { _, error in
            if let error = error {
                WYSIWYGLogger.log("Error executing action \(action): \(error)")
            } else {
                WYSIWYGLogger.log("Successfully executed action: \(action)")
            }
        }
    }
}