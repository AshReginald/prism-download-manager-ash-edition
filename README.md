# Prism Ash Edition

Prism giúp bạn tải tệp từ Internet, tạm dừng khi cần và tìm lại tệp đã tải.

**[Tải script cài Prism cho Windows](https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest/download/install_prism_ash.cmd)** · **[Hướng dẫn cài và dùng bằng tiếng Việt](docs/huong-dan.md)**

A Windows-focused edition of [Prism Download Manager](https://github.com/FortoGraphy/prism-download-manager) with HeroUI controls and a translucent jade theme. The light theme shows apricot branches and petals. The dark theme shows a lotus pond.

## Install on Windows x64

1. Download [`install_prism_ash.cmd`](https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest/download/install_prism_ash.cmd) on Windows 10 or 11 (x64).
2. Double-click install_prism_ash.cmd. It downloads and verifies the setup script automatically. Errors stay visible until you press a key.
3. Choose where to put the **Prism Ash Edition** folder and click **OK**. Setup downloads and verifies Prism, installs WebView2 if needed, and opens Prism automatically.

To open Prism later, double-click **start_prism_ash.cmd** in the folder that setup created. Your settings, downloads, and logs are in its **data** folder. The browser extension is optional and can be set up in **Settings → Browser integration**.

If **Run with PowerShell** closes before the folder picker appears, Windows PowerShell may have blocked the script. See the ZIP steps below if your computer allows Prism to run. [PowerShell execution policies](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1)

**Windows 11 Smart App Control.** Version 1.2.15 is unsigned. Windows may finish installing it and then block Prism when it opens. If the message says **Smart App Control blocked an app**, use a release signed by a trusted publisher when one is available. Microsoft explains why this block has no per-app exception. [Smart App Control FAQ](https://support.microsoft.com/en-us/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions)

### Portable

1. Download [the portable ZIP](https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest/download/Prism-Ash-Edition-windows-x64-portable.zip).
2. Right-click the ZIP and choose **Extract All**. Keep the location Windows suggests or pick a folder you can write to, such as **Documents**.
3. Open the extracted folder and double-click **start_prism_ash.cmd**.

Prism stores its settings and downloads in the `data` folder next to the launcher. If Windows needs WebView2, install the [Evergreen Runtime from Microsoft](https://developer.microsoft.com/microsoft-edge/webview2/#download-section). See [the portable guide](packaging/windows/PORTABLE-README.txt) for browser setup.

If setup fails, include the full error text and your Windows version in a [GitHub issue](https://github.com/AshReginald/prism-download-manager-ash-edition/issues). If Prism fails to open and you find a log in **data/logs**, include it.

## Update an existing copy

Quit Prism from its tray icon, then double-click **update_prism_ash.cmd** inside your Prism folder. It downloads the latest release, verifies its checksum, replaces the application files, and opens Prism again. Your `data` directory and extra files stay in place. A failed file replacement restores the previous application files.

For older copies without that file, download the current **install_prism_ash.cmd** above and choose the existing **Prism Ash Edition** folder containing `prism.exe` and `portable.txt`. Confirm the update. You only need to do this once; later releases include the update launcher.

## Develop from source

Follow the prerequisites in [BUILD.md](BUILD.md). From the repository root:

```powershell
npm.cmd ci --prefix app
npm.cmd ci --prefix extension
npm.cmd run build --prefix extension
npm.cmd run tauri:dev:ash --prefix app
```

To create a portable ZIP locally, run `npm.cmd run tauri:build:ash --prefix app` after the dependency and extension steps above. Run `./scripts/make-portable.ps1` after the build. The ZIP is saved under `packaging/out/`.

Pushing a new `ash-v*` tag builds and publishes the Windows x64 portable ZIP and single-file setup launcher through GitHub Actions.

## Credits and license

Prism was created by Jan Sechovec and the [upstream contributors](https://github.com/FortoGraphy/prism-download-manager/graphs/contributors). Ash Edition retains the upstream Git history and [MIT license](LICENSE). See [THIRD_PARTY.md](THIRD_PARTY.md) for third-party notices.
