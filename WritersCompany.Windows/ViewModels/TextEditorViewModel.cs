using System;
using System.ComponentModel;
using System.Runtime.CompilerServices;

namespace WritersCompany.Windows.ViewModels
{
    public class TextEditorViewModel : INotifyPropertyChanged
    {
        private string _content;
        private bool _showLineNumbers;
        private double _fontSize;
        private string _lineNumbers;
        private int _wordCount;

        public TextEditorViewModel()
        {
            _showLineNumbers = true;
            _fontSize = 14;
            _content = "";
            UpdateLineNumbers();
        }

        public string Content
        {
            get => _content;
            set
            {
                if (_content != value)
                {
                    System.Diagnostics.Debug.WriteLine($"TextEditorViewModel.Content changed from '{_content?.Substring(0, Math.Min(20, _content?.Length ?? 0))}...' to '{value?.Substring(0, Math.Min(20, value?.Length ?? 0))}...'");
                    _content = value;
                    OnPropertyChanged();
                    UpdateLineNumbers();
                    UpdateWordCount();
                    
                    // Notify parent that content has changed
                    ContentChanged?.Invoke();
                }
            }
        }

        public event Action ContentChanged;

        public string FileName { get; set; } = "";

        public bool ShowLineNumbers
        {
            get => _showLineNumbers;
            set
            {
                if (_showLineNumbers != value)
                {
                    _showLineNumbers = value;
                    OnPropertyChanged();
                }
            }
        }

        public double FontSize
        {
            get => _fontSize;
            set
            {
                if (_fontSize != value)
                {
                    _fontSize = value;
                    OnPropertyChanged();
                }
            }
        }

        public string LineNumbers
        {
            get => _lineNumbers;
            set
            {
                if (_lineNumbers != value)
                {
                    _lineNumbers = value;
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

        private void UpdateLineNumbers()
        {
            if (string.IsNullOrEmpty(_content))
            {
                LineNumbers = "1";
                return;
            }

            var lines = _content.Split('\n');
            var lineNumbers = new System.Text.StringBuilder();
            
            for (int i = 1; i <= lines.Length; i++)
            {
                lineNumbers.AppendLine(i.ToString());
            }

            LineNumbers = lineNumbers.ToString().TrimEnd();
        }

        private void UpdateWordCount()
        {
            if (string.IsNullOrEmpty(_content))
            {
                WordCount = 0;
                return;
            }

            // Simple word count - split by whitespace and count non-empty strings
            var words = _content.Split(new char[] { ' ', '\t', '\n', '\r' }, 
                StringSplitOptions.RemoveEmptyEntries);
            WordCount = words.Length;
        }

        public void ToggleLineNumbers()
        {
            ShowLineNumbers = !ShowLineNumbers;
        }

        public void IncreaseFontSize()
        {
            if (FontSize < 24)
            {
                FontSize += 1;
            }
        }

        public void DecreaseFontSize()
        {
            if (FontSize > 10)
            {
                FontSize -= 1;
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
