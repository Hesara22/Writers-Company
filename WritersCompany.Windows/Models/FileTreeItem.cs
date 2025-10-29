using System;
using System.ComponentModel;
using System.Runtime.CompilerServices;

namespace WritersCompany.Windows.Models
{
    public class FileTreeItem : INotifyPropertyChanged
    {
        private string _name;
        private string _fullPath;
        private bool _isDirectory;
        private string _icon;
        private int _wordCount;
        private bool _showWordCount;
        private string _wordCountDisplay;
        private bool _isSelected;
        private DateTime _lastModified;

        public string Name
        {
            get => _name;
            set
            {
                if (_name != value)
                {
                    _name = value;
                    OnPropertyChanged();
                }
            }
        }

        public string FullPath
        {
            get => _fullPath;
            set
            {
                if (_fullPath != value)
                {
                    _fullPath = value;
                    OnPropertyChanged();
                }
            }
        }

        public bool IsDirectory
        {
            get => _isDirectory;
            set
            {
                if (_isDirectory != value)
                {
                    _isDirectory = value;
                    OnPropertyChanged();
                }
            }
        }

        public string Icon
        {
            get => _icon;
            set
            {
                if (_icon != value)
                {
                    _icon = value;
                    OnPropertyChanged();
                }
            }
        }

        public int WordCount
        {
            get => _wordCount;
            set
            {
                if (_wordCount != value)
                {
                    _wordCount = value;
                    OnPropertyChanged();
                }
            }
        }

        public bool ShowWordCount
        {
            get => _showWordCount;
            set
            {
                if (_showWordCount != value)
                {
                    _showWordCount = value;
                    OnPropertyChanged();
                }
            }
        }

        public string WordCountDisplay
        {
            get => _wordCountDisplay;
            set
            {
                if (_wordCountDisplay != value)
                {
                    _wordCountDisplay = value;
                    OnPropertyChanged();
                }
            }
        }

        public bool IsSelected
        {
            get => _isSelected;
            set
            {
                if (_isSelected != value)
                {
                    _isSelected = value;
                    OnPropertyChanged();
                }
            }
        }

        public DateTime LastModified
        {
            get => _lastModified;
            set
            {
                if (_lastModified != value)
                {
                    _lastModified = value;
                    OnPropertyChanged();
                }
            }
        }

        public System.Collections.ObjectModel.ObservableCollection<FileTreeItem> Children { get; set; }

        public FileTreeItem()
        {
            Children = new System.Collections.ObjectModel.ObservableCollection<FileTreeItem>();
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
