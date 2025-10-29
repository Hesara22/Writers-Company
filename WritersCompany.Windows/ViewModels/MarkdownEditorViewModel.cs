using System;
using System.ComponentModel;
using System.Runtime.CompilerServices;

namespace WritersCompany.Windows.ViewModels
{
    public class MarkdownEditorViewModel : INotifyPropertyChanged
    {
        private string _content;
        private string _editorUrl;
        private int _wordCount;

        public MarkdownEditorViewModel()
        {
            _content = "";
            _editorUrl = "about:blank";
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
                    UpdateWordCount();
                    
                    // Notify parent that content has changed
                    ContentChanged?.Invoke();
                }
            }
        }

        public event Action ContentChanged;

        public string FileName { get; set; } = "";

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

        public string EditorUrl
        {
            get => _editorUrl;
            set
            {
                if (_editorUrl != value)
                {
                    _editorUrl = value;
                    OnPropertyChanged();
                }
            }
        }

        public void ExecuteAction(string action)
        {
            // Execute markdown formatting action
            // This will be implemented when we create the WYSIWYG editor
            switch (action.ToLower())
            {
                case "bold":
                    // Execute bold formatting
                    break;
                case "italic":
                    // Execute italic formatting
                    break;
                case "strike":
                    // Execute strikethrough formatting
                    break;
                case "heading":
                    // Execute heading formatting
                    break;
                case "bulletlist":
                    // Execute bullet list formatting
                    break;
                case "orderedlist":
                    // Execute ordered list formatting
                    break;
                case "blockquote":
                    // Execute blockquote formatting
                    break;
                case "link":
                    // Execute link formatting
                    break;
                case "code":
                    // Execute code formatting
                    break;
                case "moreoptions":
                    // Execute more options (could show a context menu or additional formatting options)
                    break;
            }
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

        #region INotifyPropertyChanged Implementation

        public event PropertyChangedEventHandler PropertyChanged;

        protected virtual void OnPropertyChanged([CallerMemberName] string propertyName = null)
        {
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(propertyName));
        }

        #endregion
    }
}
