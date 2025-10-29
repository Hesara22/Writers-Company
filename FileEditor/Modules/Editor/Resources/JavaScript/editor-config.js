/**
 * Writers & Company - Editor Configuration
 * Configuration settings and initialization timing
 */

// Editor configuration constants
const EDITOR_CONFIG = {
    // Timing settings
    INIT_DELAY: 500,        // ms to wait before initializing editor
    UPDATE_DEBOUNCE: 100,   // ms to debounce content updates
    SCROLL_DELAY: 50,       // ms to wait before scrolling after content update
    
    // Editor settings
    DEFAULT_HEIGHT: '100%',
    TOOLBAR_ITEMS: [
        ['heading', 'bold', 'italic', 'strike'],
        ['hr', 'quote'],
        ['ul', 'ol', 'task'],
        ['table', 'link'],
        ['code', 'codeblock']
    ],
    
    // Layout settings
    HIDE_MODE_SWITCH: true,
    HIDE_TABS: true,
    WYSIWYG_ONLY: true
};

// jQuery layout configuration
const LAYOUT_CONFIG = {
    CONTAINER_STYLES: {
        'width': '100%',
        'height': '100vh',
        'overflow': 'hidden',
        'background-color': '#ffffff'
    },
    
    EDITOR_STYLES: {
        'width': '100%',
        'height': '100%',
        'border': 'none',
        'outline': 'none'
    },
    
    TOOLBAR_STYLES: {
        'position': 'sticky',
        'top': '0',
        'z-index': '50',
        'background': '#ffffff',
        'border-bottom': '1px solid #e0e0e0'
    }
};

// Error messages
const ERROR_MESSAGES = {
    LIBRARY_NOT_FOUND: 'Toast UI Editor library not found. Please check if the files are properly loaded.',
    EDITOR_INIT_FAILED: 'Failed to initialize editor. Please refresh the page.',
    CONTENT_UPDATE_FAILED: 'Failed to update editor content.',
    ACTION_FAILED: 'Failed to execute editor action.'
};

// Debugging configuration
const DEBUG_CONFIG = {
    ENABLED: true,
    LOG_CONTENT_UPDATES: true,
    LOG_ACTIONS: true,
    LOG_LAYOUT_CHANGES: true
};

/**
 * Initialize editor with delay for stability
 */
function delayedInit() {
    setTimeout(() => {
        if (typeof initializeEditor === 'function') {
            initializeEditor();
        } else {
            console.error('initializeEditor function not found');
        }
    }, EDITOR_CONFIG.INIT_DELAY);
}

/**
 * Log debug messages if debugging is enabled
 */
function debugLog(message, category = 'general') {
    if (DEBUG_CONFIG.ENABLED) {
        console.log(`[${category.toUpperCase()}] ${message}`);
    }
}

/**
 * Apply responsive layout settings
 */
function applyResponsiveLayout() {
    // Make layout responsive to window size changes
    $(window).on('resize.editor', function() {
        if (window.editor && typeof window.editor.setHeight === 'function') {
            const newHeight = $(window).height();
            window.editor.setHeight(newHeight + 'px');
            debugLog(`Resized editor to ${newHeight}px`, 'layout');
        }
    });
    
    // Apply container styles
    $('.editor-container').css(LAYOUT_CONFIG.CONTAINER_STYLES);
    $('#editor').css(LAYOUT_CONFIG.EDITOR_STYLES);
    
    debugLog('Responsive layout applied', 'layout');
}

/**
 * Clean up event listeners and resources
 */
function cleanup() {
    $(window).off('resize.editor');
    
    if (window.updateTimeoutId) {
        clearTimeout(window.updateTimeoutId);
        window.updateTimeoutId = null;
    }
    
    debugLog('Cleanup completed', 'general');
}

// Initialize when DOM is ready
$(document).ready(function() {
    debugLog('Editor configuration loaded', 'general');
    
    // Apply initial layout
    applyResponsiveLayout();
    
    // Start delayed initialization
    delayedInit();
    
    // Handle page unload
    $(window).on('beforeunload', cleanup);
});

// Export configuration for use in other modules
if (typeof module !== 'undefined' && module.exports) {
    module.exports = {
        EDITOR_CONFIG,
        LAYOUT_CONFIG,
        ERROR_MESSAGES,
        DEBUG_CONFIG
    };
}