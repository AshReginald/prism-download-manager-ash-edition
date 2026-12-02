@echo off
setlocal DisableDelayedExpansion
title Prism Ash Edition setup
echo Preparing Prism setup. Please wait...
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $work=Join-Path ([IO.Path]::GetTempPath()) ('prism-setup-'+[guid]::NewGuid().ToString('N')); try { [IO.Directory]::CreateDirectory($work) | Out-Null; $script=Join-Path $work 'install.ps1'; [Net.ServicePointManager]::SecurityProtocol=[Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/AshReginald/prism-download-manager-ash-edition/15acc4c/install_prism_ash.ps1' -OutFile $script; if((Get-FileHash -LiteralPath $script -Algorithm SHA256).Hash -ne '7193ecca89bf9db27c7b9ccc7ad2f0ac3c630442f926afcd55b0f9f1c53eea50') { throw 'Installer verification failed. Download the installer again from GitHub.' }; & $script } catch { Write-Host ('Prism setup failed: '+$_.Exception.Message) -ForegroundColor Red; exit 1 } finally { if(Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue } }"
if errorlevel 1 (
  echo.
  echo Prism setup could not finish. Please send a photo of the error above.
  pause
  exit /b 1
)
