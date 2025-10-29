using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.IO;
using System.Runtime.CompilerServices;
using System.Windows;
using System.Windows.Input;
using WritersCompany.Windows.Models;

namespace WritersCompany.Windows.ViewModels
{
    public class MainWindowViewModel : INotifyPropertyChanged
    {
        private string _selectedFile;
        private string _currentDirectory;
        private bool _isSidebarCollapsed;
        private string _windowTitle;
        private FileBrowserViewModel _fileBrowserViewModel;
        private EditorViewModel _editorViewModel;
        private TerminalViewModel _terminalViewModel;
        private RenameDialogManager _renameManager;


        private void SetupEventHandlers()
        {
            // FileBrowser → Editor: File selection
            _fileBrowserViewModel.FileSelected += OnFileSelected;
            _fileBrowserViewModel.DirectoryChanged += OnDirectoryChanged;
            
            // Terminal → FileBrowser: Directory changes
            _terminalViewModel.DirectoryChanged += OnTerminalDirectoryChanged;
            
            // Editor → FileBrowser: Save operations
            _editorViewModel.FileSaved += OnFileSaved;
            _editorViewModel.FileCreated += OnFileCreated;
            
        }

        #region Properties

        public string SelectedFile
        {
            get => _selectedFile;
            set
            {
                if (_selectedFile != value)
                {
                    _selectedFile = value;
                    OnPropertyChanged();
                    UpdateWindowTitle();
                }
            }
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
                    _fileBrowserViewModel.CurrentDirectory = value;
                    _terminalViewModel.CurrentDirectory = value;
                }
            }
        }

        public bool IsSidebarCollapsed
        {
            get => _isSidebarCollapsed;
            set
            {
                if (_isSidebarCollapsed != value)
                {
                    _isSidebarCollapsed = value;
                    OnPropertyChanged();
                    UpdateWindowTitle();
                }
            }
        }

        public string WindowTitle
        {
            get => _windowTitle;
            set
            {
                if (_windowTitle != value)
                {
                    _windowTitle = value;
                    OnPropertyChanged();
                }
            }
        }

        public FileBrowserViewModel FileBrowserViewModel => _fileBrowserViewModel;
        public EditorViewModel EditorViewModel => _editorViewModel;
        public TerminalViewModel TerminalViewModel => _terminalViewModel;
        public RenameDialogManager RenameManager => _renameManager;

        public List<CommandBinding> CommandBindings { get; }

        public MainWindowViewModel()
        {
            _currentDirectory = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
            _isSidebarCollapsed = false;
            _windowTitle = "Writers & Company";
            
            // Initialize command bindings
            CommandBindings = new List<CommandBinding>
            {
                new CommandBinding(ApplicationCommands.Save, OnGlobalSave)
            };
            
            // Initialize child view models
            _fileBrowserViewModel = new FileBrowserViewModel();
            _editorViewModel = new EditorViewModel();
            _terminalViewModel = new TerminalViewModel();
            _renameManager = new RenameDialogManager();

            // Set up cross-module event handlers
            SetupEventHandlers();
        }

        #endregion

        #region Commands

        public void ToggleSidebar()
        {
            IsSidebarCollapsed = !IsSidebarCollapsed;
        }

        #endregion

        #region Event Handlers

        private void OnFileSelected(string filePath)
        {
            try
            {
                SelectedFile = filePath;
                _editorViewModel.SelectedFile = filePath;
                UpdateWindowTitle();
            }
            catch (Exception ex)
            {
                System.Windows.MessageBox.Show($"Error selecting file: {ex.Message}", "File Selection Error", 
                    System.Windows.MessageBoxButton.OK, System.Windows.MessageBoxImage.Error);
            }
        }

        private void OnDirectoryChanged(string directoryPath)
        {
            CurrentDirectory = directoryPath;
            _terminalViewModel.CurrentDirectory = directoryPath;
        }

        private void OnTerminalDirectoryChanged(string directoryPath)
        {
            CurrentDirectory = directoryPath;
            _fileBrowserViewModel.CurrentDirectory = directoryPath;
        }

        private void OnFileSaved(string filePath)
        {
            // Refresh file browser to show updated file
            _fileBrowserViewModel.LoadFiles();
            
            // Update window title if this is the current file
            if (filePath == SelectedFile)
            {
                UpdateWindowTitle();
            }
        }

        private void OnFileCreated(string filePath)
        {
            // Refresh file browser to show new file
            _fileBrowserViewModel.LoadFiles();
            
            // Select the newly created file
            SelectedFile = filePath;
            _editorViewModel.SelectedFile = filePath;
        }

        private void OnGlobalSave(object sender, ExecutedRoutedEventArgs e)
        {
            // Handle global save command (Ctrl+S)
            _editorViewModel.SaveFile();
        }

        #endregion

        #region Private Methods

        private void UpdateWindowTitle()
        {
            if (!string.IsNullOrEmpty(SelectedFile))
            {
                var fileName = Path.GetFileName(SelectedFile);
                var hasUnsavedChanges = _editorViewModel.HasUnsavedChanges;
                var status = hasUnsavedChanges ? " (Unsaved)" : "";
                WindowTitle = $"{fileName}{status} - Writers & Company";
            }
            else
            {
                WindowTitle = "Writers & Company";
            }
        }

        #endregion

        #region INotifyPropertyChanged Implementation

        public event PropertyChangedEventHandler PropertyChanged;

        protected virtual void OnPropertyChanged([CallerMemberName] string propertyName = null)
        {
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(propertyName));
        }

        #endregion
    }
}
