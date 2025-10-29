# Writers & Company - FileEditor

A modern markdown editor with WYSIWYG interface built in SwiftUI for macOS.

## Project Structure

```
FileEditor/
├── Core/                    # App foundation
│   ├── FileEditorApp.swift  # Main app entry point
│   ├── ContentView.swift    # Main layout with sidebar functionality
│   └── Models/              # Core data models
├── Modules/
│   ├── FileBrowser/        # Left panel - file navigation
│   │   ├── FileBrowserView.swift
│   │   ├── FileBrowserModel.swift
│   │   └── Components/     # Tree view, toolbar, etc.
│   ├── Terminal/           # Command line interface  
│   │   ├── TerminalView.swift
│   │   ├── TerminalModel.swift
│   │   └── TerminalProcess.swift
│   └── Editor/             # Main editing area
│       ├── EditorView.swift
│       ├── TextEditor/     # Plain text editing
│       ├── MarkdownEditor/ # Markdown with WYSIWYG
│       └── Resources/      # JS/CSS/Assets
└── Shared/                 # Shared components
    ├── Components/         # Reusable UI components
    └── Utilities/          # Helper functions
```

## Key Features

- **Modular Architecture**: Each module can be developed independently
- **Sidebar Collapse**: Toggle-able file browser with smooth animations
- **File Type Icons**: Special icons for claude.md files and folders
- **Word Count Display**: Shows word count alongside filenames for text files
- **WYSIWYG Markdown Editor**: Toast UI Editor integration
- **Terminal Integration**: Built-in command line interface
- **File Operations**: Create, rename, delete files and folders via context menu

## Technical Details

### Dependencies
- **Toast UI Editor** (MIT License) - Primary WYSIWYG framework
- **jQuery** (MIT License) - DOM manipulation for layouts

### Build Requirements
- Xcode 15.0+
- macOS 14.0+ deployment target
- Swift 5.9+

### Build Instructions
1. Open `FileEditor.xcodeproj` in Xcode
2. Select FileEditor scheme
3. Build and Run (⌘+R)

### Key Components

#### Sidebar Functionality
- Located in `Core/ContentView.swift`
- Toggle button in navigation toolbar
- Conditional rendering with smooth animations
- Dynamic title bar (shows "W" icon when collapsed)

#### File Browser
- Tree view with expandable folders
- Custom SVG icons for different file types
- Word count display for text/markdown files
- Context menus for file operations
- Case-insensitive claude.md file detection

#### Editor Framework
- Toast UI Editor for WYSIWYG markdown editing
- WebView integration with JavaScript bridge
- HTML generation and content synchronization

### Customizations
- 14x14pt folder icons vs 12x12pt file icons
- Orange user-pen icon for claude.md files
- Word count on same line as filenames
- Simplified toolbar with just folder name and browse button
- Background image in welcome view when no file is open

## Development Notes

- Follow the existing modular pattern when adding new features
- Use jQuery for DOM manipulation in web components
- All SVG icons should be added to the Resources folder
- Maintain the existing naming conventions and file structure
- Test sidebar collapse functionality when making layout changes

## License Compliance
- Toast UI Editor: MIT License
- jQuery: MIT License
- See project for full license details