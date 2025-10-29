using System;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using WritersCompany.Windows.ViewModels;

namespace WritersCompany.Windows.Views
{
    public partial class TerminalView : UserControl
    {
        private TerminalViewModel _viewModel;

        public TerminalView()
        {
            InitializeComponent();
            _viewModel = new TerminalViewModel();
            DataContext = _viewModel;
        }


        private void CommandInput_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key == Key.Enter)
            {
                ExecuteCommand();
            }
        }

        private void ExecuteCommand()
        {
            if (!string.IsNullOrEmpty(_viewModel.CurrentCommand))
            {
                _viewModel.ExecuteCommand(_viewModel.CurrentCommand);
                _viewModel.CurrentCommand = "";
                ScrollToBottom();
            }
        }

        private void ScrollToBottom()
        {
            if (OutputScrollViewer != null)
            {
                OutputScrollViewer.ScrollToEnd();
            }
        }
    }
}
