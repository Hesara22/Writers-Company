import Foundation

class JavaScriptBridge {
    static func escapeForJavaScript(_ string: String) -> String {
        return string
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "`", with: "\\`")
            .replacingOccurrences(of: "$", with: "\\$")
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "\\r")
            .replacingOccurrences(of: "\t", with: "\\t")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }
    
    static func generateUpdateContentScript(content: String) -> String {
        let escapedContent = escapeForJavaScript(content)
        return """
        if (window.updateEditorContent && window.editorReady) {
            window.updateEditorContent(`\(escapedContent)`);
        } else {
            window.pendingContent = `\(escapedContent)`;
        }
        """
    }
    
    static func generateActionScript(action: String) -> String {
        return """
        if (window.executeAction && window.editorReady) {
            window.executeAction('\(action)');
        }
        """
    }
    
    static func generateContentRequestScript() -> String {
        return """
        if (window.getEditorContent && window.editorReady) {
            window.getEditorContent();
        }
        """
    }
}