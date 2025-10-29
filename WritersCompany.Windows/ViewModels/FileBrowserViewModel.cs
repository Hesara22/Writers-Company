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
        private bool _isCollapsed;
        private FileSystemWatcher _fileWatcher;
        private FileTreeItem _selectedItem;

        public FileBrowserViewModel()
        {
            _currentDirectory = Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments);
            _fileTreeItems = new ObservableCollection<FileTreeItem>();
            _isCollapsed = false;
            InitializeFileWatcher();
            LoadFiles();
        }

        private void InitializeFileWatcher()
        {
            if (_fileWatcher != null)
            {
                _fileWatcher.EnableRaisingEvents = false;
                _fileWatcher.Dispose();
            }

            if (!string.IsNullOrEmpty(_currentDirectory) && Directory.Exists(_currentDirectory))
            {
                _fileWatcher = new FileSystemWatcher(_currentDirectory);
                _fileWatcher.NotifyFilter = NotifyFilters.FileName | NotifyFilters.DirectoryName | 
                                           NotifyFilters.LastWrite | NotifyFilters.CreationTime;
                _fileWatcher.Filter = "*.*";
                _fileWatcher.IncludeSubdirectories = true;
                
                _fileWatcher.Created += OnFileSystemChanged;
                _fileWatcher.Deleted += OnFileSystemChanged;
                _fileWatcher.Renamed += OnFileSystemChanged;
                _fileWatcher.Changed += OnFileSystemChanged;
                
                _fileWatcher.EnableRaisingEvents = true;
            }
        }

        private void OnFileSystemChanged(object sender, FileSystemEventArgs e)
        {
            // Debounce the refresh to avoid too many updates
            Task.Delay(500).ContinueWith(_ => 
            {
                App.Current.Dispatcher.Invoke(() => LoadFiles());
            });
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
                    InitializeFileWatcher();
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

        public bool IsCollapsed
        {
            get => _isCollapsed;
            set
            {
                if (_isCollapsed != value)
                {
                    _isCollapsed = value;
                    OnPropertyChanged();
                }
            }
        }

        public FileTreeItem SelectedItem
        {
            get => _selectedItem;
            set
            {
                if (_selectedItem != value)
                {
                    // Deselect previous item
                    if (_selectedItem != null)
                    {
                        _selectedItem.IsSelected = false;
                    }
                    
                    _selectedItem = value;
                    
                    // Select new item
                    if (_selectedItem != null)
                    {
                        _selectedItem.IsSelected = true;
                    }
                    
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
                        
                        // Only get .txt and .md files
                        var files = directoryInfo.GetFiles()
                            .Where(f => IsTextOrMarkdownFile(f.FullName))
                            .OrderByDescending(f => f.LastWriteTime) // Sort by last modified, latest first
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
                                Icon = "📂", // Folder open icon
                                LastModified = dir.LastWriteTime
                            };
                            
                            items.Add(dirItem);
                        }

                        // Add files to UI first without word count
                        App.Current.Dispatcher.Invoke(() =>
                        {
                            _fileTreeItems.Clear();
                            foreach (var dirItem in items)
                            {
                                _fileTreeItems.Add(dirItem);
                            }
                        });

                        // Add files with placeholders first
                        var fileItems = new List<FileTreeItem>();
                        foreach (var file in files)
                        {
                            var item = new FileTreeItem
                            {
                                Name = file.Name,
                                FullPath = file.FullName,
                                IsDirectory = false,
                                Icon = GetFileIcon(file.FullName),
                                LastModified = file.LastWriteTime,
                                WordCountDisplay = "...", // Placeholder
                                ShowWordCount = true
                            };

                            fileItems.Add(item);
                        }

                        // Add file items to UI
                        App.Current.Dispatcher.Invoke(() =>
                        {
                            foreach (var item in fileItems)
                            {
                                _fileTreeItems.Add(item);
                            }
                            IsLoading = false;
                        });

                        // Calculate word counts on separate threads
                        foreach (var item in fileItems)
                        {
                            Task.Run(() =>
                            {
                                var wordCount = CountWords(item.FullPath);
                                App.Current.Dispatcher.Invoke(() =>
                                {
                                    item.WordCount = wordCount;
                                    item.WordCountDisplay = $"({wordCount} words)";
                                });
                            });
                        }
                    }
                    else
                    {
                        // Update UI on main thread
                        App.Current.Dispatcher.Invoke(() =>
                        {
                            _fileTreeItems.Clear();
                            IsLoading = false;
                        });
                    }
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
                
                // Get only .txt and .md files
                var files = directoryInfo.GetFiles()
                    .Where(f => IsTextOrMarkdownFile(f.FullName))
                    .OrderByDescending(f => f.LastWriteTime) // Latest first
                    .ToList();

                // Add subdirectories
                foreach (var subDir in subDirs)
                {
                    var subDirItem = new FileTreeItem
                    {
                        Name = subDir.Name,
                        FullPath = subDir.FullName,
                        IsDirectory = true,
                        Icon = "📂", // Folder open icon
                        LastModified = subDir.LastWriteTime
                    };
                    
                    directoryItem.Children.Add(subDirItem);
                }

                // Add files with placeholder
                foreach (var file in files)
                {
                    var fileItem = new FileTreeItem
                    {
                        Name = file.Name,
                        FullPath = file.FullName,
                        IsDirectory = false,
                        Icon = GetFileIcon(file.FullName),
                        LastModified = file.LastWriteTime,
                        WordCountDisplay = "...",
                        ShowWordCount = true
                    };

                    directoryItem.Children.Add(fileItem);

                    // Calculate word count on separate thread
                    Task.Run(() =>
                    {
                        var wordCount = CountWords(fileItem.FullPath);
                        App.Current.Dispatcher.Invoke(() =>
                        {
                            fileItem.WordCount = wordCount;
                            fileItem.WordCountDisplay = $"({wordCount} words)";
                        });
                    });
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

        private bool IsTextOrMarkdownFile(string filePath)
        {
            // Only allow .txt and .md files as per requirements
            var extension = Path.GetExtension(filePath).ToLower().TrimStart('.');
            return extension == "txt" || extension == "md" || extension == "markdown";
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
            
            return extension switch
            {
                ".md" or ".markdown" => "📝",
                ".txt" => "📄",
                _ => "📄"
            };
        }

        public void Dispose()
        {
            if (_fileWatcher != null)
            {
                _fileWatcher.EnableRaisingEvents = false;
                _fileWatcher.Dispose();
                _fileWatcher = null;
            }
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
