using System;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using WritersCompany.Windows.ViewModels;

namespace WritersCompany.Windows
{
    public partial class MainWindow : Window
    {
        private MainWindowViewModel _viewModel;

        public MainWindow()
        {
            InitializeComponent();
            _viewModel = new MainWindowViewModel();
            DataContext = _viewModel;
            
            // Set up command bindings
            foreach (var commandBinding in _viewModel.CommandBindings)
            {
                CommandBindings.Add(commandBinding);
            }
            
            // Set initial directory to user's home directory
            _viewModel.CurrentDirectory = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
        }

        private void ToggleSidebar_Click(object sender, RoutedEventArgs e)
        {
            _viewModel.ToggleSidebar();
        }

        private void MainWindow_KeyDown(object sender, System.Windows.Input.KeyEventArgs e)
        {
            // Handle keyboard shortcuts
            if (e.Key == System.Windows.Input.Key.F5)
            {
                // Refresh file browser
                _viewModel.FileBrowserViewModel.LoadFiles();
            }
            else if (e.Key == System.Windows.Input.Key.Escape)
            {
                // Clear file selection
                _viewModel.SelectedFile = null;
            }
        }
    }
}
