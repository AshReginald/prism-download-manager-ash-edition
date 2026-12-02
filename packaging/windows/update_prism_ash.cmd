@echo off
setlocal DisableDelayedExpansion
title Prism Ash Edition update
set "PRISM_UPDATE_DIR=%~dp0."
echo Preparing Prism setup / update. Please wait...
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $work=Join-Path ([IO.Path]::GetTempPath()) ('prism-setup-'+[guid]::NewGuid().ToString('N')); try { [IO.Directory]::CreateDirectory($work) | Out-Null; $script=Join-Path $work 'install.ps1'; [Net.ServicePointManager]::SecurityProtocol=[Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/AshReginald/prism-download-manager-ash-edition/1e3cf51dc3439480455a4b79846ab9cf964ad9c6/install_prism_ash.ps1' -OutFile $script; if((Get-FileHash -LiteralPath $script -Algorithm SHA256).Hash -ne '60B8DF57A4C14DC199571FFFC8DACE750E7C7AEE09C6AE077834103921CDE0E7') { throw 'Installer verification failed. Download the installer again from GitHub.' }; & $script -Destination $env:PRISM_UPDATE_DIR -Update } catch { Write-Host ('Prism setup failed: '+$_.Exception.Message) -ForegroundColor Red; exit 1 } finally { if(Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue } }"
if errorlevel 1 (
  echo.
  echo Prism setup could not finish. Please send a photo of the error above.
  pause
  exit /b 1
)
