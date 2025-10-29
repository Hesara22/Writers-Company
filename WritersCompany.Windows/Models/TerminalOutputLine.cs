using System;
using System.ComponentModel;
using System.Runtime.CompilerServices;
using System.Windows.Media;

namespace WritersCompany.Windows.Models
{
    public class TerminalOutputLine : INotifyPropertyChanged
    {
        private string _content;
        private bool _isCommand;
        private bool _isError;
        private DateTime _timestamp;
        private Brush _textColor;

        public TerminalOutputLine(string content, bool isCommand = false, bool isError = false)
        {
            _content = content;
            _isCommand = isCommand;
            _isError = isError;
            _timestamp = DateTime.Now;
            UpdateTextColor();
        }

        public string Content
        {
            get => _content;
            set
            {
                if (_content != value)
                {
                    _content = value;
                    OnPropertyChanged();
                }
            }
        }

        public bool IsCommand
        {
            get => _isCommand;
            set
            {
                if (_isCommand != value)
                {
                    _isCommand = value;
                    OnPropertyChanged();
                    UpdateTextColor();
                }
            }
        }

        public bool IsError
        {
            get => _isError;
            set
            {
                if (_isError != value)
                {
                    _isError = value;
                    OnPropertyChanged();
                    UpdateTextColor();
                }
            }
        }

        public DateTime Timestamp
        {
            get => _timestamp;
            set
            {
                if (_timestamp != value)
                {
                    _timestamp = value;
                    OnPropertyChanged();
                }
            }
        }

        public Brush TextColor
        {
            get => _textColor;
            set
            {
                if (_textColor != value)
                {
                    _textColor = value;
                    OnPropertyChanged();
                }
            }
        }

        private void UpdateTextColor()
        {
            if (_isError)
            {
                TextColor = Brushes.Red;
            }
            else if (_isCommand)
            {
                TextColor = Brushes.Green;
            }
            else
            {
                TextColor = Brushes.White;
            }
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
