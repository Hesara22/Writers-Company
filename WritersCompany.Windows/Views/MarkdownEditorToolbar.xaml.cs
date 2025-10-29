using System.Windows;
using System.Windows.Controls;

namespace WritersCompany.Windows.Views
{
    public partial class MarkdownEditorToolbar : UserControl
    {
        public MarkdownEditorToolbar()
        {
            InitializeComponent();
        }

        private void Bold_Click(object sender, RoutedEventArgs e)
        {
            ExecuteAction("bold");
        }

        private void Italic_Click(object sender, RoutedEventArgs e)
        {
            ExecuteAction("italic");
        }

        private void Strike_Click(object sender, RoutedEventArgs e)
        {
            ExecuteAction("strike");
        }

        private void Heading_Click(object sender, RoutedEventArgs e)
        {
            ExecuteAction("heading");
        }

        private void BulletList_Click(object sender, RoutedEventArgs e)
        {
            ExecuteAction("bulletList");
        }

        private void OrderedList_Click(object sender, RoutedEventArgs e)
        {
            ExecuteAction("orderedList");
        }

        private void Quote_Click(object sender, RoutedEventArgs e)
        {
            ExecuteAction("blockquote");
        }

        private void Link_Click(object sender, RoutedEventArgs e)
        {
            ExecuteAction("link");
        }

        private void Code_Click(object sender, RoutedEventArgs e)
        {
            ExecuteAction("code");
        }

        private void MoreOptions_Click(object sender, RoutedEventArgs e)
        {
            ExecuteAction("moreoptions");
        }

        private void ExecuteAction(string action)
        {
            if (DataContext is ViewModels.MarkdownEditorViewModel viewModel)
            {
                viewModel.ExecuteAction(action);
            }
        }
    }
}
