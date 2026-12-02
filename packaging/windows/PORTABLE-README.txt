Prism Ash Edition - Windows x64 portable
=======================================

1. Open start_prism_ash.cmd. Settings, history, managed tools, the WebView2
   profile, and the default downloads folder are kept under data.
2. Browser integration: Prism registers the native host for your Windows
   account on start. The browser extension is packaged in extension.
   - Chrome / Edge / Brave: enable Developer mode and load extension/chromium.
   - Firefox: use about:debugging and load extension/firefox/manifest.json.
3. Settings > Browser integration shows the connection status.

Requires Microsoft Edge WebView2 Runtime. The install_prism_ash.ps1 script
installs it if needed. Windows and the browser still manage system settings.
Update manually from the GitHub Releases page for Prism Ash Edition.
