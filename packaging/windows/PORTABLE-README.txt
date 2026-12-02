Prism Ash Edition - Windows x64 portable
=======================================

1. Extract the entire ZIP to a folder you can write to, then open
   start_prism_ash.cmd. Settings, history, managed tools, the WebView2
   profile, and the default downloads folder are kept under data.
2. Browser integration: Prism registers the native host for your Windows
   account on start. The browser extension is packaged in extension.
   - Chrome / Edge / Brave: enable Developer mode and load extension/chromium.
   - Firefox: use about:debugging and load extension/firefox/manifest.json.
3. Settings > Browser integration shows the connection status.

Requires Microsoft Edge WebView2 Runtime. Download the Evergreen Runtime at
https://developer.microsoft.com/microsoft-edge/webview2/#download-section
if it is missing. The optional install_prism_ash.ps1 helper also installs it.

To update: quit Prism from its tray icon, then double-click
update_prism_ash.cmd in this folder. Your data folder is kept in place.
If Prism cannot open, look in data\logs. Get updates from
https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest
