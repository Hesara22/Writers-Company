import Foundation

class HTMLGenerator {
    static func createEditorHTML() -> String {
        return """
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <title>Writers & Company Editor</title>
            
            <!-- jQuery (required for layout) -->
            <script src="jquery.min.js"></script>
            
            <!-- Toast UI Editor CSS -->
            <link rel="stylesheet" href="toastui-editor.css">
            
            <!-- Custom CSS -->
            <link rel="stylesheet" href="custom-editor.css">
            
            <style>
                body {
                    margin: 0;
                    padding: 0;
                    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
                    background-color: #ffffff;
                    overflow: hidden;
                    height: 100vh;
                }
                
                .editor-container {
                    width: 100%;
                    height: 100vh;
                    background-color: #ffffff;
                    overflow: hidden;
                }
                
                #editor {
                    width: 100%;
                    height: 100vh;
                    overflow: hidden;
                }
                
                /* Hide mode switching tabs */
                .toastui-editor .te-mode-switch-section,
                .toastui-editor .te-mode-switch,
                .toastui-editor .te-switch-button,
                .toastui-editor .te-tab-section,
                .toastui-editor .te-tab,
                .toastui-editor .te-tabs,
                .toastui-editor .te-tab-item {
                    display: none !important;
                    visibility: hidden !important;
                    height: 0 !important;
                    width: 0 !important;
                    overflow: hidden !important;
                    opacity: 0 !important;
                }
                
                /* Ensure only WYSIWYG mode is visible */
                .toastui-editor .te-md-container,
                .toastui-editor .te-preview {
                    display: none !important;
                }
                
                .toastui-editor .te-ww-container {
                    display: block !important;
                    width: 100% !important;
                    height: 100% !important;
                }
            </style>
        </head>
        <body>
            <div class="editor-container">
                <div id="editor"></div>
            </div>
            
            <!-- Toast UI Editor JavaScript -->
            <script src="toastui-editor.js"></script>
            
            <!-- Custom Editor Bridge -->
            <script src="editor-bridge.js"></script>
            
            <!-- Editor Configuration -->
            <script src="editor-config.js"></script>
        </body>
        </html>
        """
    }
}