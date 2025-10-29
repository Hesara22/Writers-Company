using System;
using System.ComponentModel;
using System.IO;
using System.Runtime.CompilerServices;
using System.Threading.Tasks;
using WritersCompany.Windows.Models;

namespace WritersCompany.Windows.ViewModels
{
    public class EditorViewModel : INotifyPropertyChanged
    {
        private string _selectedFile;
        private string _fileContent;
        private bool _hasUnsavedChanges;
        private bool _isLoading;
        private TextEditorViewModel _textEditorViewModel;
        private MarkdownEditorViewModel _markdownEditorViewModel;

        public EditorViewModel()
        {
            _textEditorViewModel = new TextEditorViewModel();
            _markdownEditorViewModel = new MarkdownEditorViewModel();
            
            // Connect content change events
            _textEditorViewModel.ContentChanged += OnContentChanged;
            _markdownEditorViewModel.ContentChanged += OnContentChanged;
        }

        public string SelectedFile
        {
            get => _selectedFile;
            set
            {
                if (_selectedFile != value)
                {
                    System.Diagnostics.Debug.WriteLine($"SelectedFile changed from '{_selectedFile}' to '{value}'");
                    _selectedFile = value;
                    OnPropertyChanged();
                    OnPropertyChanged(nameof(IsTextEditorVisible));
                    OnPropertyChanged(nameof(IsMarkdownEditorVisible));
                    OnPropertyChanged(nameof(IsWelcomeVisible));
                    LoadFileContent();
                }
            }
        }

        public string FileContent
        {
            get => _fileContent;
            set
            {
                if (_fileContent != value)
                {
                    _fileContent = value;
                    OnPropertyChanged();
                    UpdateEditorContent();
                }
            }
        }

        public bool HasUnsavedChanges
        {
            get => _hasUnsavedChanges;
            set
            {
                if (_hasUnsavedChanges != value)
                {
                    _hasUnsavedChanges = value;
                    OnPropertyChanged();
                }
            }
        }

        public bool IsLoading
        {
            get => _isLoading;
            set
            {
                if (_isLoading != value)
                {
                    _isLoading = value;
                    OnPropertyChanged();
                }
            }
        }

        public bool IsTextEditorVisible
        {
            get => !string.IsNullOrEmpty(SelectedFile) && !IsMarkdownFile(SelectedFile);
        }

        public bool IsMarkdownEditorVisible
        {
            get => !string.IsNullOrEmpty(SelectedFile) && IsMarkdownFile(SelectedFile);
        }

        public bool IsWelcomeVisible
        {
            get => string.IsNullOrEmpty(SelectedFile);
        }

        public TextEditorViewModel TextEditorViewModel => _textEditorViewModel;
        public MarkdownEditorViewModel MarkdownEditorViewModel => _markdownEditorViewModel;

        public string EditorUrl => _markdownEditorViewModel.EditorUrl;

        private bool IsMarkdownFile(string filePath)
        {
            if (string.IsNullOrEmpty(filePath))
                return false;

            var extension = Path.GetExtension(filePath).ToLower();
            return extension == ".md" || extension == ".markdown";
        }

        private async void LoadFileContent()
        {
            if (string.IsNullOrEmpty(SelectedFile))
            {
                FileContent = "";
                HasUnsavedChanges = false;
                UpdateEditorContent();
                return;
            }

            IsLoading = true;
            
            try
            {
                var content = await File.ReadAllTextAsync(SelectedFile);
                FileContent = content;
                HasUnsavedChanges = false;
                
                // Debug output
                System.Diagnostics.Debug.WriteLine($"Loaded file: {SelectedFile}");
                System.Diagnostics.Debug.WriteLine($"Content length: {content.Length}");
                System.Diagnostics.Debug.WriteLine($"IsTextEditorVisible: {IsTextEditorVisible}");
                System.Diagnostics.Debug.WriteLine($"IsMarkdownEditorVisible: {IsMarkdownEditorVisible}");
                System.Diagnostics.Debug.WriteLine($"IsWelcomeVisible: {IsWelcomeVisible}");
                
                // Explicitly update the editor content after loading
                UpdateEditorContent();
            }
            catch (Exception ex)
            {
                FileContent = $"Error loading file: {ex.Message}";
                HasUnsavedChanges = false;
                UpdateEditorContent();
            }
            finally
            {
                IsLoading = false;
            }
        }

        private void UpdateEditorContent()
        {
            System.Diagnostics.Debug.WriteLine($"UpdateEditorContent called - FileContent length: {FileContent?.Length ?? 0}");
            System.Diagnostics.Debug.WriteLine($"IsTextEditorVisible: {IsTextEditorVisible}");
            System.Diagnostics.Debug.WriteLine($"IsMarkdownEditorVisible: {IsMarkdownEditorVisible}");
            
            var fileName = string.IsNullOrEmpty(SelectedFile) ? "" : System.IO.Path.GetFileName(SelectedFile);
            
            if (IsTextEditorVisible)
            {
                _textEditorViewModel.Content = FileContent;
                _textEditorViewModel.FileName = fileName;
                System.Diagnostics.Debug.WriteLine($"Set TextEditorViewModel.Content to: {FileContent?.Substring(0, Math.Min(50, FileContent?.Length ?? 0))}...");
            }
            else if (IsMarkdownEditorVisible)
            {
                _markdownEditorViewModel.Content = FileContent;
                _markdownEditorViewModel.FileName = fileName;
                System.Diagnostics.Debug.WriteLine($"Set MarkdownEditorViewModel.Content to: {FileContent?.Substring(0, Math.Min(50, FileContent?.Length ?? 0))}...");
            }
        }

        public void OnContentChanged()
        {
            // This method is called when the user edits content
            HasUnsavedChanges = true;
        }

        public async Task SaveFile()
        {
            if (string.IsNullOrEmpty(SelectedFile) || !HasUnsavedChanges)
                return;

            try
            {
                await File.WriteAllTextAsync(SelectedFile, FileContent);
                HasUnsavedChanges = false;
                
                // Notify other modules that file was saved
                FileSaved?.Invoke(SelectedFile);
                
                // Show success message
                System.Windows.MessageBox.Show($"File saved successfully: {Path.GetFileName(SelectedFile)}", 
                    "Save Success", System.Windows.MessageBoxButton.OK, System.Windows.MessageBoxImage.Information);
            }
            catch (Exception ex)
            {
                // Handle save error
                System.Windows.MessageBox.Show($"Error saving file: {ex.Message}", "Save Error", 
                    System.Windows.MessageBoxButton.OK, System.Windows.MessageBoxImage.Error);
            }
        }

        public void HandleWebViewMessage(string message)
        {
            // Handle messages from the WYSIWYG editor
            if (message.StartsWith("contentChanged:"))
            {
                var content = message.Substring("contentChanged:".Length);
                FileContent = content;
            }
        }

        // Events for cross-module communication
        public event Action<string> FileSaved;
        public event Action<string> FileCreated;

        #region INotifyPropertyChanged Implementation

        public event PropertyChangedEventHandler PropertyChanged;

        protected virtual void OnPropertyChanged([CallerMemberName] string propertyName = null)
        {
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(propertyName));
        }

        #endregion
    }
}
