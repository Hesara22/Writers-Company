using System.ComponentModel;
using System.Runtime.CompilerServices;

namespace WritersCompany.Windows.Models
{
    public class RenameDialogManager : INotifyPropertyChanged
    {
        private bool _isShowing;
        private string _oldName;
        private string _newName;

        public bool IsShowing
        {
            get => _isShowing;
            set
            {
                if (_isShowing != value)
                {
                    _isShowing = value;
                    OnPropertyChanged();
                }
            }
        }

        public string OldName
        {
            get => _oldName;
            set
            {
                if (_oldName != value)
                {
                    _oldName = value;
                    OnPropertyChanged();
                }
            }
        }

        public string NewName
        {
            get => _newName;
            set
            {
                if (_newName != value)
                {
                    _newName = value;
                    OnPropertyChanged();
                }
            }
        }

        public void ShowRenameDialog(string currentName)
        {
            OldName = currentName;
            NewName = currentName;
            IsShowing = true;
        }

        public void HideRenameDialog()
        {
            IsShowing = false;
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
