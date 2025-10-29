using System;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using WritersCompany.Windows.ViewModels;

namespace WritersCompany.Windows.Views
{
    public partial class EditorView : UserControl
    {
        private EditorViewModel _viewModel;

        public EditorView()
        {
            InitializeComponent();
            _viewModel = new EditorViewModel();
            DataContext = _viewModel;
        }

        private void EditorView_Loaded(object sender, RoutedEventArgs e)
        {
            // Set up WebView2 for WYSIWYG editor
            if (WysiwygWebView != null)
            {
                WysiwygWebView.CoreWebView2InitializationCompleted += WysiwygWebView_CoreWebView2InitializationCompleted;
            }
        }

        private void WysiwygWebView_CoreWebView2InitializationCompleted(object sender, Microsoft.Web.WebView2.Core.CoreWebView2InitializationCompletedEventArgs e)
        {
            if (e.IsSuccess)
            {
                // Set up JavaScript message handlers
                WysiwygWebView.CoreWebView2.AddWebResourceRequestedFilter("*", Microsoft.Web.WebView2.Core.CoreWebView2WebResourceContext.All);
                WysiwygWebView.CoreWebView2.WebMessageReceived += CoreWebView2_WebMessageReceived;
            }
        }

        private void CoreWebView2_WebMessageReceived(object sender, Microsoft.Web.WebView2.Core.CoreWebView2WebMessageReceivedEventArgs e)
        {
            // Handle messages from the WYSIWYG editor
            var message = e.TryGetWebMessageAsString();
            if (!string.IsNullOrEmpty(message))
            {
                _viewModel.HandleWebViewMessage(message);
            }
        }
    }
}
