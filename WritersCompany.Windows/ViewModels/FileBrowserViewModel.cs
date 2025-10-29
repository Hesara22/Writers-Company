using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Threading.Tasks;
using WritersCompany.Windows.Models;

namespace WritersCompany.Windows.ViewModels
{
    public class FileBrowserViewModel : INotifyPropertyChanged
    {
        private string _currentDirectory;
        private string _selectedFile;
        private string _searchText;
        private ObservableCollection<FileTreeItem> _fileTreeItems;
        private bool _isLoading;

        public FileBrowserViewModel()
        {
            _currentDirectory = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
            _fileTreeItems = new ObservableCollection<FileTreeItem>();
            LoadFiles();
        }

        public string CurrentDirectory
        {
            get => _currentDirectory;
            set
            {
                if (_currentDirectory != value)
                {
                    _currentDirectory = value;
                    OnPropertyChanged();
                    OnPropertyChanged(nameof(CurrentDirectoryName));
                    DirectoryChanged?.Invoke(value);
                    LoadFiles();
                }
            }
        }

        public string CurrentDirectoryName => Path.GetFileName(_currentDirectory);

        public string SelectedFile
        {
            get => _selectedFile;
            set
            {
                if (_selectedFile != value)
                {
                    _selectedFile = value;
                    OnPropertyChanged();
                    FileSelected?.Invoke(value);
                }
            }
        }

        public string SearchText
        {
            get => _searchText;
            set
            {
                if (_searchText != value)
                {
                    _searchText = value;
                    OnPropertyChanged();
                    FilterFiles();
                }
            }
        }

        public ObservableCollection<FileTreeItem> FileTreeItems => _fileTreeItems;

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

        public event Action<string> FileSelected;
        public event Action<string> DirectoryChanged;

        public void NavigateToDirectory(string directoryPath)
        {
            CurrentDirectory = directoryPath;
        }

        public void NavigateUp()
        {
            if (CanNavigateUp())
            {
                var parentDirectory = Directory.GetParent(_currentDirectory);
                if (parentDirectory != null)
                {
                    NavigateToDirectory(parentDirectory.FullName);
                }
            }
        }

        public bool CanNavigateUp()
        {
            return !string.IsNullOrEmpty(_currentDirectory) && 
                   _currentDirectory != Path.GetPathRoot(_currentDirectory);
        }

        public async void LoadFiles()
        {
            IsLoading = true;
            
            try
            {
                await Task.Run(() =>
                {
                    var items = new List<FileTreeItem>();
                    
                    if (Directory.Exists(_currentDirectory))
                    {
                        var directoryInfo = new DirectoryInfo(_currentDirectory);
                        var files = directoryInfo.GetFiles()
                            .Where(f => IsTextFile(f.FullName))
                            .OrderBy(f => f.Name)
                            .ToList();
                        
                        var directories = directoryInfo.GetDirectories()
                            .OrderBy(d => d.Name)
                            .ToList();

                        // Add directories first (without loading children yet)
                        foreach (var dir in directories)
                        {
                            var dirItem = new FileTreeItem
                            {
                                Name = dir.Name,
                                FullPath = dir.FullName,
                                IsDirectory = true,
                                Icon = "📁"
                            };
                            
                            // Don't load children here - let TreeView handle expansion
                            items.Add(dirItem);
                        }

                        // Add files
                        foreach (var file in files)
                        {
                            var item = new FileTreeItem
                            {
                                Name = file.Name,
                                FullPath = file.FullName,
                                IsDirectory = false,
                                Icon = GetFileIcon(file.FullName)
                            };

                            // Calculate word count for text files
                            if (IsTextFile(file.FullName))
                            {
                                item.WordCount = CountWords(file.FullName);
                                item.ShowWordCount = true;
                                item.WordCountDisplay = $"({item.WordCount} words)";
                            }

                            items.Add(item);
                        }
                    }

                    // Update UI on main thread
                    App.Current.Dispatcher.Invoke(() =>
                    {
                        _fileTreeItems.Clear();
                        foreach (var item in items)
                        {
                            _fileTreeItems.Add(item);
                        }
                        IsLoading = false;
                    });
                });
            }
            catch (Exception ex)
            {
                App.Current.Dispatcher.Invoke(() =>
                {
                    IsLoading = false;
                    // Handle error
                });
            }
        }

        public void LoadDirectoryChildren(FileTreeItem directoryItem)
        {
            try
            {
                if (!Directory.Exists(directoryItem.FullPath))
                    return;

                // Clear existing children first
                directoryItem.Children.Clear();

                var directoryInfo = new DirectoryInfo(directoryItem.FullPath);
                
                // Get subdirectories
                var subDirs = directoryInfo.GetDirectories()
                    .OrderBy(d => d.Name)
                    .ToList();
                
                // Get text files
                var files = directoryInfo.GetFiles()
                    .Where(f => IsTextFile(f.FullName))
                    .OrderBy(f => f.Name)
                    .ToList();

                // Add subdirectories
                foreach (var subDir in subDirs)
                {
                    var subDirItem = new FileTreeItem
                    {
                        Name = subDir.Name,
                        FullPath = subDir.FullName,
                        IsDirectory = true,
                        Icon = "📁"
                    };
                    
                    // Don't load children recursively - let TreeView handle expansion
                    directoryItem.Children.Add(subDirItem);
                }

                // Add files
                foreach (var file in files)
                {
                    var fileItem = new FileTreeItem
                    {
                        Name = file.Name,
                        FullPath = file.FullName,
                        IsDirectory = false,
                        Icon = GetFileIcon(file.FullName)
                    };

                    // Calculate word count for text files
                    if (IsTextFile(file.FullName))
                    {
                        fileItem.WordCount = CountWords(file.FullName);
                        fileItem.ShowWordCount = true;
                        fileItem.WordCountDisplay = $"({fileItem.WordCount} words)";
                    }

                    directoryItem.Children.Add(fileItem);
                }
            }
            catch (Exception ex)
            {
                // Handle error silently for now
                System.Diagnostics.Debug.WriteLine($"Error loading directory children for {directoryItem.FullPath}: {ex.Message}");
            }
        }

        private void FilterFiles()
        {
            if (string.IsNullOrEmpty(SearchText))
            {
                // Show all files
                LoadFiles();
            }
            else
            {
                // Filter files based on search text (including children)
                var filteredItems = FilterItemsRecursively(_fileTreeItems, SearchText.ToLower());
                
                _fileTreeItems.Clear();
                foreach (var item in filteredItems)
                {
                    _fileTreeItems.Add(item);
                }
            }
        }

        private List<FileTreeItem> FilterItemsRecursively(ObservableCollection<FileTreeItem> items, string searchText)
        {
            var filteredItems = new List<FileTreeItem>();
            
            foreach (var item in items)
            {
                var matchesSearch = item.Name.ToLower().Contains(searchText);
                
                if (matchesSearch)
                {
                    // If this item matches, include it and all its children
                    filteredItems.Add(item);
                }
                else if (item.IsDirectory && item.Children.Count > 0)
                {
                    // If this is a directory, check if any children match
                    var filteredChildren = FilterItemsRecursively(item.Children, searchText);
                    if (filteredChildren.Count > 0)
                    {
                        // Create a copy of this directory with filtered children
                        var filteredItem = new FileTreeItem
                        {
                            Name = item.Name,
                            FullPath = item.FullPath,
                            IsDirectory = item.IsDirectory,
                            Icon = item.Icon,
                            WordCount = item.WordCount,
                            ShowWordCount = item.ShowWordCount,
                            WordCountDisplay = item.WordCountDisplay
                        };
                        
                        foreach (var child in filteredChildren)
                        {
                            filteredItem.Children.Add(child);
                        }
                        
                        filteredItems.Add(filteredItem);
                    }
                }
            }
            
            return filteredItems;
        }

        private bool IsTextFile(string filePath)
        {
            var textExtensions = new[]
            {
                "txt", "text", "log", "readme",
                "md", "markdown", "mdown", "mkd", "mdwn", "mkdn", "mdtxt", "mdtext",
                "swift", "js", "ts", "jsx", "tsx", "css", "scss", "sass", "less",
                "html", "htm", "xml", "xhtml", "vue", "php", "asp",
                "py", "pyw", "rb", "rbw", "rake", "gemspec",
                "java", "class", "kt", "kts", "scala", "groovy",
                "c", "cpp", "cc", "cxx", "h", "hpp", "hxx", "m", "mm",
                "cs", "vb", "fs", "fsx", "fsi", "rs", "go", "dart",
                "r", "sql", "lua", "perl", "pl", "sh", "bash", "zsh", "fish",
                "json", "yaml", "yml", "toml", "ini", "cfg", "conf", "config",
                "env", "properties", "props", "plist", "gitignore", "gitconfig",
                "editorconfig", "eslintrc", "prettierrc", "babelrc",
                "makefile", "dockerfile", "vagrantfile", "gemfile", "podfile",
                "csproj", "vbproj", "sln", "xcodeproj", "pbxproj",
                "htaccess", "nginx", "apache"
            };

            var extension = Path.GetExtension(filePath).ToLower().TrimStart('.');
            var fileName = Path.GetFileName(filePath).ToLower();

            return textExtensions.Contains(extension) ||
                   fileName == "makefile" ||
                   fileName == "dockerfile" ||
                   fileName == "vagrantfile" ||
                   fileName == "gemfile" ||
                   fileName == "podfile";
        }

        private int CountWords(string filePath)
        {
            try
            {
                var content = File.ReadAllText(filePath);
                var words = content.Split(new[] { ' ', '\t', '\n', '\r' }, StringSplitOptions.RemoveEmptyEntries);
                return words.Length;
            }
            catch
            {
                return 0;
            }
        }

        private string GetFileIcon(string filePath)
        {
            var extension = Path.GetExtension(filePath).ToLower();
            var fileName = Path.GetFileName(filePath).ToLower();

            if (fileName == "claude.md")
            {
                return "✏️"; // Special icon for claude.md
            }

            return extension switch
            {
                "md" or "markdown" => "📝",
                "txt" => "📄",
                "swift" => "🦉",
                "js" or "json" => "📜",
                "css" => "🎨",
                "html" or "htm" => "🌐",
                "py" => "🐍",
                "java" => "☕",
                "cs" => "🔷",
                "cpp" or "c" => "⚙️",
                "png" or "jpg" or "jpeg" or "gif" => "🖼️",
                _ => "📄"
            };
        }

        // File Operations
        public void CreateNewFolder(string name)
        {
            var newFolderPath = Path.Combine(_currentDirectory, name);
            if (Directory.Exists(newFolderPath))
            {
                throw new InvalidOperationException($"A folder named '{name}' already exists.");
            }

            Directory.CreateDirectory(newFolderPath);
            LoadFiles();
        }

        public void CreateNewFile(string name)
        {
            var newFilePath = Path.Combine(_currentDirectory, name);
            if (File.Exists(newFilePath))
            {
                throw new InvalidOperationException($"A file named '{name}' already exists.");
            }

            File.WriteAllText(newFilePath, "");
            LoadFiles();
        }

        public void DeleteFile(string filePath)
        {
            if (!File.Exists(filePath))
            {
                throw new FileNotFoundException($"The file '{Path.GetFileName(filePath)}' could not be found.");
            }

            File.Delete(filePath);
            LoadFiles();
        }

        public void DeleteFolder(string folderPath)
        {
            if (!Directory.Exists(folderPath))
            {
                throw new DirectoryNotFoundException($"The folder '{Path.GetFileName(folderPath)}' could not be found.");
            }

            Directory.Delete(folderPath, true);
            LoadFiles();
        }

        public void RenameItem(string oldPath, string newName)
        {
            var newPath = Path.Combine(Path.GetDirectoryName(oldPath), newName);
            
            if (File.Exists(newPath) || Directory.Exists(newPath))
            {
                throw new InvalidOperationException($"A file or folder named '{newName}' already exists.");
            }

            if (File.Exists(oldPath))
            {
                File.Move(oldPath, newPath);
            }
            else if (Directory.Exists(oldPath))
            {
                Directory.Move(oldPath, newPath);
            }

            LoadFiles();
        }

        #region INotifyPropertyChanged Implementation

        public event PropertyChangedEventHandler PropertyChanged;

        protected virtual void OnPropertyChanged([CallerMemberName] string propertyName = null)
        {
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(propertyName));
        }

        #endregion
    }
}
