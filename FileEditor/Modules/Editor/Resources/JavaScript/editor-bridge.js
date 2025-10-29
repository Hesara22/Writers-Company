/**
 * Writers & Company - Editor Bridge
 * Handles communication between Swift and JavaScript
 * Uses jQuery for DOM manipulation and layout
 */

$(document).ready(function() {
    console.log('Editor Bridge initializing...');
    
    // Global variables
    window.editor = null;
    window.editorReady = false;
    window.isUpdating = false;
    window.pendingContent = null;
    window.lastUpdateTime = 0;
    window.updateTimeoutId = null;
    
    // Initialize editor after DOM is ready
    initializeEditor();
});

/**
 * Initialize Toast UI Editor with minimal configuration
 */
function initializeEditor() {
    console.log('Setting up Toast UI Editor...');
    
    try {
        // Check if Toast UI Editor is available
        if (typeof toastui === 'undefined' || !toastui.Editor) {
            throw new Error('Toast UI Editor library not found');
        }
        
        const { Editor } = toastui;
        
        // Create editor with minimal, stable configuration
        window.editor = new Editor({
            el: document.querySelector('#editor'),
            height: '100%',
            initialEditType: 'wysiwyg',
            previewStyle: 'tab',
            initialValue: '',
            hideModeSwitch: true,
            events: {
                change: function() {
                    if (!window.isUpdating) {
                        notifyContentChange();
                    }
                }
            },
            usageStatistics: false,
            toolbarItems: [
                ['heading', 'bold', 'italic', 'strike'],
                ['hr', 'quote'],
                ['ul', 'ol', 'task'],
                ['table', 'link'],
                ['code', 'codeblock']
            ]
        });
        
        console.log('Toast UI Editor initialized successfully');
        window.editorReady = true;
        
        // Set up layout with jQuery
        setupLayout();
        
        // Process any pending content
        if (window.pendingContent !== null) {
            console.log('Processing pending content');
            window.updateEditorContent(window.pendingContent);
            window.pendingContent = null;
        }
        
    } catch (error) {
        console.error('Failed to initialize Toast UI Editor:', error);
        showErrorFallback(error.message);
    }
}

/**
 * Set up responsive layout using jQuery
 */
function setupLayout() {
    console.log('Setting up jQuery layout...');
    
    // Hide mode switching tabs
    $('.toastui-editor .te-mode-switch-section').hide();
    $('.toastui-editor .te-tab-section').hide();
    $('.toastui-editor [class*="tab"]').hide();
    $('.toastui-editor [class*="switch"]').hide();
    
    // Ensure only WYSIWYG mode is visible
    $('.toastui-editor .te-md-container').hide();
    $('.toastui-editor .te-preview').hide();
    $('.toastui-editor .te-ww-container').show();
    
    // Make editor fill container
    $('.editor-container').css({
        'width': '100%',
        'height': '100vh',
        'overflow': 'hidden'
    });
    
    $('#editor').css({
        'width': '100%',
        'height': '100%'
    });
    
    // Handle window resize
    $(window).on('resize', function() {
        if (window.editor && window.editor.getHeight) {
            const containerHeight = $('.editor-container').height();
            window.editor.setHeight(containerHeight + 'px');
        }
    });
    
    console.log('jQuery layout setup complete');
}

/**
 * Update editor content from Swift
 */
window.updateEditorContent = function(content) {
    console.log('updateEditorContent called with content length:', content ? content.length : 0);
    
    if (!window.editorReady || !window.editor) {
        console.log('Editor not ready, queuing content');
        window.pendingContent = content;
        return;
    }
    
    // Debounce rapid updates
    const now = Date.now();
    if (now - window.lastUpdateTime < 100) {
        console.log('Debouncing rapid update');
        clearTimeout(window.updateTimeoutId);
        window.updateTimeoutId = setTimeout(() => {
            window.updateEditorContent(content);
        }, 150);
        return;
    }
    window.lastUpdateTime = now;
    
    try {
        window.isUpdating = true;
        
        const currentContent = window.editor.getMarkdown();
        if (currentContent !== content) {
            console.log('Setting new content');
            window.editor.setMarkdown(content || '', false);
            
            // Scroll to top using jQuery
            setTimeout(() => {
                $('.toastui-editor .te-ww-container .te-editor').scrollTop(0);
                window.isUpdating = false;
                console.log('Content updated successfully');
            }, 50);
        } else {
            console.log('Content unchanged, skipping update');
            window.isUpdating = false;
        }
        
    } catch (error) {
        console.error('Error updating content:', error);
        window.isUpdating = false;
    }
};

/**
 * Execute toolbar actions
 */
window.executeAction = function(action) {
    console.log('Executing action:', action);
    
    if (!window.editorReady || !window.editor) {
        console.warn('Editor not ready for action:', action);
        return;
    }
    
    try {
        switch (action) {
            case 'bold':
                window.editor.exec('Bold');
                break;
            case 'italic':
                window.editor.exec('Italic');
                break;
            case 'strike':
                window.editor.exec('Strike');
                break;
            case 'heading':
                window.editor.exec('Heading', { level: 1 });
                break;
            case 'bulletList':
                window.editor.exec('UL');
                break;
            case 'orderedList':
                window.editor.exec('OL');
                break;
            case 'blockquote':
                window.editor.exec('Blockquote');
                break;
            case 'link':
                const url = prompt('Enter URL:');
                if (url) {
                    window.editor.exec('AddLink', { linkUrl: url, linkText: 'Link' });
                }
                break;
            case 'code':
                window.editor.exec('Code');
                break;
            default:
                console.warn('Unknown action:', action);
        }
    } catch (error) {
        console.error('Error executing action:', action, error);
    }
};

/**
 * Get current editor content
 */
window.getEditorContent = function() {
    if (!window.editorReady || !window.editor) {
        return '';
    }
    
    try {
        return window.editor.getMarkdown();
    } catch (error) {
        console.error('Error getting content:', error);
        return '';
    }
};

/**
 * Notify Swift of content changes
 */
function notifyContentChange() {
    if (window.isUpdating) {
        return;
    }
    
    try {
        const markdown = window.editor.getMarkdown();
        console.log('Content changed, length:', markdown.length);
        
        if (window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.contentChanged) {
            window.webkit.messageHandlers.contentChanged.postMessage(markdown);
        }
    } catch (error) {
        console.error('Error notifying content change:', error);
    }
}

/**
 * Show error fallback when editor fails to load
 */
function showErrorFallback(errorMessage) {
    const fallbackHTML = `
        <div style="padding: 40px; text-align: center; font-family: -apple-system, BlinkMacSystemFont, sans-serif;">
            <h2 style="color: #d73a49; margin-bottom: 16px;">Editor Failed to Load</h2>
            <p style="color: #586069; margin-bottom: 24px;">${errorMessage}</p>
            <p style="color: #586069; font-size: 14px;">Please check the console for details.</p>
        </div>
    `;
    
    $('#editor').html(fallbackHTML);
}