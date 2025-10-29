using System.ComponentModel;
using System.Runtime.CompilerServices;
using System.Windows;

namespace WritersCompany.Windows.Dialogs
{
    public partial class InputDialog : Window, INotifyPropertyChanged
    {
        private string _title;
        private string _message;
        private string _input;
        private string _result;

        public InputDialog(string title, string message, string initialValue = "")
        {
            InitializeComponent();
            DataContext = this;
            
            Title = title;
            Message = message;
            Input = initialValue;
        }

        public string Title
        {
            get => _title;
            set
            {
                if (_title != value)
                {
                    _title = value;
                    OnPropertyChanged();
                }
            }
        }

        public string Message
        {
            get => _message;
            set
            {
                if (_message != value)
                {
                    _message = value;
                    OnPropertyChanged();
                }
            }
        }

        public string Input
        {
            get => _input;
            set
            {
                if (_input != value)
                {
                    _input = value;
                    OnPropertyChanged();
                }
            }
        }

        public string Result => _result;

        private void OK_Click(object sender, RoutedEventArgs e)
        {
            _result = Input;
            DialogResult = true;
            Close();
        }

        private void Cancel_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
            Close();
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
