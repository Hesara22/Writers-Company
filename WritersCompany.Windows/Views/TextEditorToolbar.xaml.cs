using System.Windows;
using System.Windows.Controls;

namespace WritersCompany.Windows.Views
{
    public partial class TextEditorToolbar : UserControl
    {
        public TextEditorToolbar()
        {
            InitializeComponent();
        }

        private void ToggleLineNumbers_Click(object sender, RoutedEventArgs e)
        {
            if (DataContext is ViewModels.TextEditorViewModel viewModel)
            {
                viewModel.ToggleLineNumbers();
            }
        }

        private void DecreaseFontSize_Click(object sender, RoutedEventArgs e)
        {
            if (DataContext is ViewModels.TextEditorViewModel viewModel)
            {
                viewModel.DecreaseFontSize();
            }
        }

        private void IncreaseFontSize_Click(object sender, RoutedEventArgs e)
        {
            if (DataContext is ViewModels.TextEditorViewModel viewModel)
            {
                viewModel.IncreaseFontSize();
            }
        }

        private void ToggleWordWrap_Click(object sender, RoutedEventArgs e)
        {
            // TODO: Implement word wrap functionality
            MessageBox.Show("Word wrap functionality will be implemented soon!", "Coming Soon", 
                MessageBoxButton.OK, MessageBoxImage.Information);
        }

        private void FindReplace_Click(object sender, RoutedEventArgs e)
        {
            // TODO: Implement find & replace functionality
            MessageBox.Show("Find & Replace functionality will be implemented soon!", "Coming Soon", 
                MessageBoxButton.OK, MessageBoxImage.Information);
        }
    }
}
