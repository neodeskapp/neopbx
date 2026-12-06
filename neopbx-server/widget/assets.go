package widget

import "embed"

// Assets are the widget's files the server hands to websites: the script
// (assets/widget.js), the call script it loads when a visitor calls
// (assets/call.js) and its own texts per language (assets/lang). They are
// plain JavaScript without a build step and without dependencies;
// docs/live-chat.md describes them.
//
//go:embed assets
var Assets embed.FS
