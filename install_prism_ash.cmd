@echo off
setlocal DisableDelayedExpansion
title Prism Ash Edition setup
if not exist "%~dp0install_prism_ash.ps1" (
  echo Missing install_prism_ash.ps1. Put both downloaded files in the same folder.
  pause
  exit /b 1
)
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0install_prism_ash.ps1"
if errorlevel 1 (
  echo.
  echo Prism setup could not finish. Please send a photo of the error above.
  echo If Windows says scripts are disabled or blocked, setup has not started.
  pause
  exit /b 1
)
