# Prism Ash Edition

Prism giúp bạn tải tệp từ Internet, tạm dừng khi cần và tìm lại tệp đã tải.

**[Tải bộ cài cho Windows 10 hoặc 11](https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest/download/Prism-Ash-Edition-windows-x64-setup.exe)** · **[Hướng dẫn cài và dùng bằng tiếng Việt](docs/huong-dan.md)**

A Windows-focused edition of [Prism Download Manager](https://github.com/FortoGraphy/prism-download-manager) with HeroUI controls and a translucent jade theme. The light theme shows apricot branches and petals. The dark theme shows a lotus pond.

## Install on Windows x64

1. On Windows 10 or 11 (x64), open the [latest release](https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest) and download `Prism-Ash-Edition-windows-x64-setup.exe` under **Assets**.
2. Double-click the installer and follow the prompts. It installs for your Windows account and includes Microsoft Edge WebView2 Runtime for offline setup.
3. Open **Prism Ash Edition** from the Start menu. To update, run the newer Ash Edition installer over the existing installation. To uninstall, find **Prism Ash Edition** in Windows **Settings → Apps**.

The installer does not require administrator rights, Git, PowerShell commands, Node.js, Rust, or Visual Studio. Windows SmartScreen may prompt because the installer is unsigned. The installed app keeps settings, history, and logs in `%APPDATA%\Prism Ash Edition`. The browser extension is optional and can be set up in **Settings → Browser integration**.

### Portable

The [release assets](https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest) also include `Prism-Ash-Edition-windows-x64-portable.zip`. Extract the entire ZIP to a writable folder and open `start_prism_ash.cmd`. Settings, history, the WebView2 profile, temporary files, and the default download folder live under `data`. If the machine lacks WebView2, install the [Evergreen Runtime from Microsoft](https://developer.microsoft.com/microsoft-edge/webview2/#download-section). See [the portable guide](packaging/windows/PORTABLE-README.txt) for browser setup.

The optional `install_prism_ash.ps1` release asset verifies the ZIP and installs WebView2 if needed. It requires an internet connection and a new destination folder. With no `-Destination`, it creates `Prism Ash Edition` beside the script.

```powershell
Unblock-File -LiteralPath .\install_prism_ash.ps1
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\install_prism_ash.ps1 -Destination 'D:\Apps\Prism Ash Edition'
```

If setup fails, include the full error text and your Windows version in a [GitHub issue](https://github.com/AshReginald/prism-download-manager-ash-edition/issues). If Prism fails to open, include the latest file from `%APPDATA%\Prism Ash Edition\logs` or `data\logs` for portable.

## Develop from source

Follow the prerequisites in [BUILD.md](BUILD.md). From the repository root:

```powershell
npm.cmd ci --prefix app
npm.cmd ci --prefix extension
npm.cmd run build --prefix extension
npm.cmd run tauri:dev:ash --prefix app
```

To build the installer locally, run `npm.cmd run tauri:build:ash --prefix app` after the dependency and extension steps above. The installer is under `target/release/bundle/nsis/`. Run `./scripts/make-portable.ps1` after the build to create the portable ZIP under `packaging/out/`.

Pushing a new `ash-v*` tag builds and publishes both Windows x64 packages through GitHub Actions.

## Credits and license

Prism was created by Jan Sechovec and the [upstream contributors](https://github.com/FortoGraphy/prism-download-manager/graphs/contributors). Ash Edition retains the upstream Git history and [MIT license](LICENSE). See [THIRD_PARTY.md](THIRD_PARTY.md) for third-party notices.
