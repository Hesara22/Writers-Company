# Writers & Company - Windows Version

## Migration from SwiftUI to WPF

This is the Windows version of the Writers & Company file editor, migrated from SwiftUI to C# WPF.

## Project Structure

```
WritersCompany.Windows/
├── MainWindow.xaml              # Main window layout
├── MainWindow.xaml.cs           # Main window code-behind
├── App.xaml                     # Application configuration
├── App.xaml.cs                  # Application startup
├── ViewModels/                  # MVVM ViewModels
│   ├── MainWindowViewModel.cs   # Main window logic
│   ├── FileBrowserViewModel.cs  # File browser logic
│   ├── EditorViewModel.cs       # Editor logic
│   └── TerminalViewModel.cs     # Terminal logic
├── Views/                       # WPF User Controls
│   ├── FileBrowserView.xaml     # File browser UI
│   ├── EditorView.xaml          # Editor UI
│   └── TerminalView.xaml        # Terminal UI
├── Models/                      # Data models
│   └── RenameDialogManager.cs   # Rename dialog logic
├── Converters/                  # Data binding converters
│   └── InverseBooleanToVisibilityConverter.cs
└── WritersCompany.Windows.csproj # Project file
```

## Key Conversions

### SwiftUI → WPF Equivalents

| SwiftUI | WPF |
|---------|-----|
| `@State` | `INotifyPropertyChanged` properties |
| `@Binding` | Data binding with `{Binding}` |
| `HSplitView` | `Grid` with `GridSplitter` |
| `VSplitView` | `Grid` with `GridSplitter` |
| `VStack` | `StackPanel` or `Grid` |
| `HStack` | `StackPanel` or `Grid` |
| `Button` | `Button` |
| `Text` | `TextBlock` |
| `Image` | `Image` |

### Architecture Changes

- **SwiftUI Views** → **WPF UserControls**
- **@StateObject** → **ViewModel instances**
- **@State/@Binding** → **INotifyPropertyChanged properties**
- **SwiftUI modifiers** → **WPF Styles and Templates**

## Current Status

✅ **Completed:**
- Main window layout with split panels
- MVVM architecture setup
- Basic ViewModels for all modules
- Data binding infrastructure
- Project structure and build configuration

🔄 **In Progress:**
- File browser implementation
- Editor implementation (text + WYSIWYG)
- Terminal implementation

## Build Instructions

1. **Prerequisites:**
   - Visual Studio 2022 with WPF workload
   - .NET 6.0 or later

2. **Build:**
   ```bash
   dotnet build
   ```

3. **Run:**
   ```bash
   dotnet run
   ```

## Next Steps

1. **File Browser Module** - Implement file tree navigation
2. **Editor Module** - Add text editor and WYSIWYG markdown editor
3. **Terminal Module** - Implement command execution
4. **Integration** - Connect all modules together
5. **Testing** - Test all functionality
6. **Polish** - UI improvements and bug fixes

## Dependencies

- **Microsoft.Web.WebView2** - For WYSIWYG editor
- **System.IO** - For file operations
- **System.Diagnostics.Process** - For terminal commands

## License

Same as original SwiftUI version - MIT License
