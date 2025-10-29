using System;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using Microsoft.Win32;
using WritersCompany.Windows.ViewModels;
using WritersCompany.Windows.Models;
using WritersCompany.Windows.Helpers;
using WritersCompany.Windows.Dialogs;

namespace WritersCompany.Windows.Views
{
    public partial class FileBrowserView : UserControl
    {
        private FileBrowserViewModel _viewModel;

        public FileBrowserView()
        {
            InitializeComponent();
            _viewModel = new FileBrowserViewModel();
            DataContext = _viewModel;
        }

        private void ChangeFolder_Click(object sender, RoutedEventArgs e)
        {
            
            var dialog = new InputDialog("Change Folder", "Enter folder path:", _viewModel.CurrentDirectory);
            if (dialog.ShowDialog() == true)
            {
                var newPath = dialog.Result;
                if (Directory.Exists(newPath))
                {
                    _viewModel.NavigateToDirectory(newPath);
                }
                else
                {
                    MessageBox.Show($"Directory does not exist: {newPath}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
                }
            }
        }

        private void TreeView_SelectedItemChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            if (e.NewValue is FileTreeItem item)
            {
                // Update SelectedItem in ViewModel for highlighting
                _viewModel.SelectedItem = item;
                
                if (item.IsDirectory)
                {
                    // For directories, load children if not already loaded and expand
                    if (item.Children.Count == 0)
                    {
                        _viewModel.LoadDirectoryChildren(item);
                    }
                    
                    var treeView = sender as TreeView;
                    var treeViewItem = treeView?.ItemContainerGenerator.ContainerFromItem(item) as TreeViewItem;
                    if (treeViewItem != null)
                    {
                        treeViewItem.IsExpanded = !treeViewItem.IsExpanded;
                    }
                }
                else
                {
                    // For files, select them and trigger file selection event
                    _viewModel.SelectedFile = item.FullPath;
                }
            }
        }

        private void ToggleCollapse_Click(object sender, RoutedEventArgs e)
        {
            _viewModel.IsCollapsed = !_viewModel.IsCollapsed;
        }


        private void TreeView_ContextMenuOpening(object sender, ContextMenuEventArgs e)
        {
            var treeView = sender as TreeView;
            var treeViewItem = treeView?.ItemContainerGenerator.ContainerFromItem(treeView.SelectedItem) as TreeViewItem;
            
            if (treeViewItem?.DataContext is FileTreeItem item)
            {
                var contextMenu = new ContextMenu();
                
                if (item.IsDirectory)
                {
                    contextMenu.Items.Add(new MenuItem { Header = "New Folder", Command = new RelayCommand(() => CreateNewFolder()) });
                    contextMenu.Items.Add(new MenuItem { Header = "New File", Command = new RelayCommand(() => CreateNewFile()) });
                    contextMenu.Items.Add(new Separator());
                }
                
                contextMenu.Items.Add(new MenuItem { Header = "Rename", Command = new RelayCommand(() => RenameItem(item)) });
                contextMenu.Items.Add(new MenuItem { Header = "Delete", Command = new RelayCommand(() => DeleteItem(item)) });
                
                treeViewItem.ContextMenu = contextMenu;
            }
        }

        private void CreateNewFolder()
        {
            var dialog = new InputDialog("New Folder", "Enter folder name:", "");
            if (dialog.ShowDialog() == true)
            {
                try
                {
                    _viewModel.CreateNewFolder(dialog.Result);
                }
                catch (Exception ex)
                {
                    MessageBox.Show($"Error creating folder: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
                }
            }
        }

        private void CreateNewFile()
        {
            var dialog = new InputDialog("New File", "Enter file name:", "");
            if (dialog.ShowDialog() == true)
            {
                try
                {
                    _viewModel.CreateNewFile(dialog.Result);
                }
                catch (Exception ex)
                {
                    MessageBox.Show($"Error creating file: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
                }
            }
        }

        private void RenameItem(FileTreeItem item)
        {
            var currentName = item.IsDirectory ? item.Name : Path.GetFileNameWithoutExtension(item.Name);
            var dialog = new InputDialog("Rename", "Enter new name:", currentName);
            if (dialog.ShowDialog() == true)
            {
                try
                {
                    _viewModel.RenameItem(item.FullPath, dialog.Result);
                }
                catch (Exception ex)
                {
                    MessageBox.Show($"Error renaming item: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
                }
            }
        }

        private void DeleteItem(FileTreeItem item)
        {
            var result = MessageBox.Show($"Are you sure you want to delete '{item.Name}'?", "Delete", 
                MessageBoxButton.YesNo, MessageBoxImage.Question);
            
            if (result == MessageBoxResult.Yes)
            {
                try
                {
                    if (item.IsDirectory)
                    {
                        _viewModel.DeleteFolder(item.FullPath);
                    }
                    else
                    {
                        _viewModel.DeleteFile(item.FullPath);
                    }
                }
                catch (Exception ex)
                {
                    MessageBox.Show($"Error deleting item: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
                }
            }
        }
    }
}
