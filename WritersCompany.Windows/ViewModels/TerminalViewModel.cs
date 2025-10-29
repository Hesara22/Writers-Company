using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Threading.Tasks;
using WritersCompany.Windows.Models;
using WritersCompany.Windows.Helpers;

namespace WritersCompany.Windows.ViewModels
{
    public class TerminalViewModel : INotifyPropertyChanged
    {
        private string _currentDirectory;
        private string _currentCommand;
        private bool _isCollapsed;
        private bool _isExecuting;
        private ObservableCollection<TerminalOutputLine> _outputLines;

        public TerminalViewModel()
        {
            _currentDirectory = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
            _isCollapsed = false;
            _isExecuting = false;
            _outputLines = new ObservableCollection<TerminalOutputLine>();
            
            // Initialize commands
            ToggleCollapseCommand = new RelayCommand(ToggleCollapse);
            ExecuteCommandCommand = new RelayCommand(() => ExecuteCommand(CurrentCommand));
            
            AddWelcomeMessage();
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
                }
            }
        }

        public string CurrentDirectoryName => Path.GetFileName(_currentDirectory);

        public string CurrentCommand
        {
            get => _currentCommand;
            set
            {
                if (_currentCommand != value)
                {
                    _currentCommand = value;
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

        public RelayCommand ToggleCollapseCommand { get; }
        public RelayCommand ExecuteCommandCommand { get; }

        public bool IsExecuting
        {
            get => _isExecuting;
            set
            {
                if (_isExecuting != value)
                {
                    _isExecuting = value;
                    OnPropertyChanged();
                }
            }
        }

        public ObservableCollection<TerminalOutputLine> OutputLines => _outputLines;

        public event Action<string> DirectoryChanged;

        public void ToggleCollapse()
        {
            IsCollapsed = !IsCollapsed;
        }

        public async void ExecuteCommand(string command)
        {
            if (string.IsNullOrEmpty(command))
                return;

            // Add command to output
            AddLine(new TerminalOutputLine(command, isCommand: true));

            IsExecuting = true;

            try
            {
                await Task.Run(() => RunCommand(command));
            }
            finally
            {
                IsExecuting = false;
            }
        }

        private void RunCommand(string command)
        {
            try
            {
                // Handle built-in commands
                if (HandleBuiltInCommand(command))
                {
                    return;
                }

                // Execute external command
                var processInfo = new ProcessStartInfo
                {
                    FileName = "cmd.exe",
                    Arguments = $"/c {command}",
                    WorkingDirectory = _currentDirectory,
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true
                };

                using (var process = Process.Start(processInfo))
                {
                    if (process != null)
                    {
                        var output = process.StandardOutput.ReadToEnd();
                        var error = process.StandardError.ReadToEnd();

                        process.WaitForExit();

                        // Update UI on main thread
                        App.Current.Dispatcher.Invoke(() =>
                        {
                            if (!string.IsNullOrEmpty(output))
                            {
                                AddOutput(output);
                            }

                            if (!string.IsNullOrEmpty(error))
                            {
                                AddError(error);
                            }
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                App.Current.Dispatcher.Invoke(() =>
                {
                    AddError($"Failed to execute command: {ex.Message}");
                });
            }
        }

        private bool HandleBuiltInCommand(string command)
        {
            var parts = command.Split(' ', StringSplitOptions.RemoveEmptyEntries);
            if (parts.Length == 0)
                return false;

            var cmd = parts[0].ToLower();
            var args = parts.Length > 1 ? parts[1..] : new string[0];

            switch (cmd)
            {
                case "clear":
                    App.Current.Dispatcher.Invoke(() =>
                    {
                        _outputLines.Clear();
                        AddWelcomeMessage();
                    });
                    return true;

                case "pwd":
                    App.Current.Dispatcher.Invoke(() =>
                    {
                        AddOutput(_currentDirectory);
                    });
                    return true;

                case "ls":
                case "dir":
                    App.Current.Dispatcher.Invoke(() =>
                    {
                        try
                        {
                            var files = Directory.GetFileSystemEntries(_currentDirectory);
                            var fileNames = files.Select(f => Path.GetFileName(f)).ToArray();
                            AddOutput(string.Join("\n", fileNames));
                        }
                        catch (Exception ex)
                        {
                            AddError($"Error listing directory: {ex.Message}");
                        }
                    });
                    return true;

                case "cd":
                    App.Current.Dispatcher.Invoke(() =>
                    {
                        try
                        {
                            var newPath = args.Length > 0 ? args[0] : Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                            var fullPath = Path.GetFullPath(Path.Combine(_currentDirectory, newPath));
                            
                            if (Directory.Exists(fullPath))
                            {
                                CurrentDirectory = fullPath;
                                // Trigger directory change event for other modules
                                DirectoryChanged?.Invoke(fullPath);
                            }
                            else
                            {
                                AddError($"Directory not found: {newPath}");
                            }
                        }
                        catch (Exception ex)
                        {
                            AddError($"Error changing directory: {ex.Message}");
                        }
                    });
                    return true;

                case "help":
                    App.Current.Dispatcher.Invoke(() =>
                    {
                        var helpText = @"Available commands:
• ls/dir - List directory contents
• pwd - Print current directory
• cd <dir> - Change directory
• clear - Clear terminal
• cat <file> - Display file contents
• type <file> - Display file contents (Windows)
• mkdir <dir> - Create directory
• del <file> - Delete file
• help - Show this help";
                        AddOutput(helpText);
                    });
                    return true;

                default:
                    return false;
            }
        }

        private void AddWelcomeMessage()
        {
            AddLine(new TerminalOutputLine("Writers & Company Terminal"));
            AddLine(new TerminalOutputLine("Type commands to interact with your files"));
            AddLine(new TerminalOutputLine(""));
        }

        private void AddLine(TerminalOutputLine line)
        {
            App.Current.Dispatcher.Invoke(() =>
            {
                _outputLines.Add(line);
            });
        }

        private void AddOutput(string text)
        {
            var lines = text.Split('\n', StringSplitOptions.RemoveEmptyEntries);
            foreach (var line in lines)
            {
                AddLine(new TerminalOutputLine(line));
            }
        }

        private void AddError(string text)
        {
            AddLine(new TerminalOutputLine(text, isError: true));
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
