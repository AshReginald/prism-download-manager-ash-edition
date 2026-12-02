@echo off
setlocal DisableDelayedExpansion
set "PSModulePath=%SystemRoot%\System32\WindowsPowerShell\v1.0\Modules;%ProgramFiles%\WindowsPowerShell\Modules"
title Prism Ash Edition update
set "PRISM_UPDATE_DIR=%~dp0."
echo Preparing Prism setup / update. Please wait...
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $work=Join-Path ([IO.Path]::GetTempPath()) ('prism-setup-'+[guid]::NewGuid().ToString('N')); try { [IO.Directory]::CreateDirectory($work) | Out-Null; $script=Join-Path $work 'install.ps1'; [Net.ServicePointManager]::SecurityProtocol=[Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/AshReginald/prism-download-manager-ash-edition/0b45737bc4b347b684f3d7f1e0229fa53c72b209/install_prism_ash.ps1' -OutFile $script; if((Get-FileHash -LiteralPath $script -Algorithm SHA256).Hash -ne '6B761DDB72829DBE20938B62C71305C73F00EF61084A4EB88AA98577FEDFFFA6') { throw 'Installer verification failed. Download the installer again from GitHub.' }; & $script -Destination $env:PRISM_UPDATE_DIR -Update } catch { Write-Host ('Prism setup failed: '+$_.Exception.Message) -ForegroundColor Red; exit 1 } finally { if(Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue } }"
if errorlevel 1 (
  echo.
  echo Prism setup could not finish. Please send a photo of the error above.
  pause
  exit /b 1
)
