# Writers & Company - Essential Technical Guide

## Project Overview
A markdown editor with WYSIWYG interface built in SwiftUI for macOS. Uses modular architecture for independent development.

## Core Architecture

### Modular Structure
```
FileEditor/
├── Core/                    # App foundation
├── Modules/
│   ├── FileBrowser/        # Left panel - file navigation
│   ├── Terminal/           # Command line interface  
│   └── Editor/             # Main editing area
│       ├── TextEditor/     # Plain text editing
│       ├── MarkdownEditor/ # Markdown with WYSIWYG
│       └── Resources/      # JS/CSS/Assets
└── Shared/                 # Shared components
```

### Key Principles
- **Module Isolation**: Each module can be developed independently
- **Single Responsibility**: One purpose per component
- **jQuery Layout**: Use jQuery for DOM manipulation
- **Debug Independence**: Debug modules without loading others

## Editor Framework
**Toast UI Editor** (MIT License) - Primary WYSIWYG framework
- Files: `toastui-editor.js` and `toastui-editor.css`  
- WYSIWYG-only mode with hidden markdown tabs
- **Do not replace** - fix issues within framework

## Essential Technical Patterns

### SwiftUI WebView Integration
```swift
let baseURL = Bundle.main.resourceURL
webView.loadHTMLString(htmlContent, baseURL: baseURL)
```

### JavaScript-Swift Bridge
```javascript
function notifySwift(action, data) {
    if (window.webkit?.messageHandlers?.[action]) {
        window.webkit.messageHandlers[action].postMessage(data)
    }
}
```

### jQuery Layout Pattern
```javascript
// Use jQuery for DOM manipulation
$(document).ready(function() {
    $('.editor-container').resizable();
    $('.toolbar').draggable();
});
```

## Module-Specific Guidelines

### FileBrowser Module
- **Purpose**: File tree navigation and file operations
- **Key Files**: `FileBrowserView.swift`, `FileBrowserModel.swift`
- **Debug**: Focus on file system operations and UI updates

### Terminal Module  
- **Purpose**: Command line interface for file operations
- **Key Files**: `TerminalView.swift`, `TerminalProcess.swift`
- **Debug**: Process execution and terminal output display

### Editor Module
- **Purpose**: Text and markdown editing with WYSIWYG
- **Key Files**: `EditorView.swift`, WYSIWYG sub-components
- **Debug**: Content synchronization and WebView integration

## Build & Run
- **Build**: ⌘+B in Xcode
- **Run**: ⌘+R in Xcode  
- **Clean**: Product → Clean Build Folder
- **No npm/external build tools needed**

## Critical Integration Rules

### Resource Loading
1. Add new files to Xcode project target
2. Use `Bundle.main.resourceURL` for base paths
3. Local files only - no CDN dependencies

### JavaScript Best Practices
1. Start with minimal configuration
2. Add features incrementally 
3. Use jQuery for layout and DOM manipulation
4. Test in browser first, then port to Swift

### Timing Guidelines
- Toast UI Editor: 1000ms initialization delay
- Content updates: 100ms debounce
- DOM ready: Wait for $(document).ready()

## Debugging Strategy

### Module-Specific Debugging
1. **FileBrowser Issues**: Check file permissions and path resolution
2. **Terminal Issues**: Verify process execution and output capture  
3. **Editor Issues**: Check WebView console and content bridge
4. **Layout Issues**: Use jQuery selectors and CSS inspection

### Error Prevention
- Always check if objects exist before use
- Provide fallback content for empty states
- Log key variables at integration points
- Test each module independently

## Essential Files by Module

### Core Module
- `FileEditorApp.swift` - App entry point
- `ContentView.swift` - Main layout coordinator
- `FileManagerHelper.swift` - File operations

### Editor Resources
- `toastui-editor.js` - Editor library (Toast UI)
- `toastui-editor.css` - Editor styles
- `jquery.min.js` - Layout manipulation
- `editor-bridge.js` - Custom Swift-JS bridge
- `custom-editor.css` - Our custom styling

## License Compliance
- **Toast UI Editor**: MIT License (commercial use OK)
- **jQuery**: MIT License (commercial use OK)
- Attribution in `THIRD_PARTY_LICENSES.md`