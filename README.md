# Prism Ash Edition

A Windows-focused edition of [Prism Download Manager](https://github.com/FortoGraphy/prism-download-manager) with HeroUI controls and a translucent jade theme. The light theme shows apricot branches and petals. The dark theme shows a lotus pond.

## Install on Windows x64

Windows 10 or 11 and an internet connection are required. Download [install_prism_ash.ps1](https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest/download/install_prism_ash.ps1) from the latest release. In PowerShell, open the folder containing the downloaded script and run:

```powershell
Unblock-File -LiteralPath .\install_prism_ash.ps1
.\install_prism_ash.ps1 -Destination 'D:\Apps\Prism Ash Edition'
```

Choose a new writable folder. Omit `-Destination` to install beside the script. Setup downloads and checks the portable ZIP and installs the Microsoft WebView2 Runtime if needed. It requires no Git, Node.js, Rust, or Visual Studio.

Open `start_prism_ash.cmd` in the installed folder. Settings, history, WebView2 profile, temporary files, and the default download folder live under `data`. WebView2 itself is a Windows runtime. Browser integration can register the native host for your Windows account. See [the portable guide](packaging/windows/PORTABLE-README.txt) for browser setup.

The [Releases page](https://github.com/AshReginald/prism-download-manager-ash-edition/releases) also provides the ZIP for manual extraction. If PowerShell blocks local scripts, run the reviewed installer in a separate Windows PowerShell process with `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\install_prism_ash.ps1`.

## Develop from source

Follow the prerequisites in [BUILD.md](BUILD.md). From the repository root:

```powershell
npm.cmd ci --prefix app
npm.cmd ci --prefix extension
npm.cmd run build --prefix extension
npm.cmd run tauri:dev --prefix app
```

Pushing a new `ash-v*` tag builds and publishes the Windows x64 portable release through GitHub Actions. Portable releases are updated manually from this repository.

## Credits and license

Prism was created by Jan Sechovec and the [upstream contributors](https://github.com/FortoGraphy/prism-download-manager/graphs/contributors). Ash Edition retains the upstream Git history and [MIT license](LICENSE). See [THIRD_PARTY.md](THIRD_PARTY.md) for third-party notices.
