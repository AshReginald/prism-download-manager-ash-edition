@echo off
setlocal DisableDelayedExpansion
if not exist "%~dp0prism.exe" (
  echo Prism executable is missing. Extract the whole portable ZIP and try again.
  pause
  exit /b 1
)
set "PRISM_DATA_DIR=%~dp0data"
set "WEBVIEW2_USER_DATA_FOLDER=%~dp0data\webview"
set "TEMP=%~dp0data\temp"
set "TMP=%TEMP%"
if not exist "%TEMP%\" mkdir "%TEMP%"
if not exist "%TEMP%\" (
  echo Prism could not create its data folder at "%TEMP%".
  echo Move the extracted folder to a location you can write to and try again.
  pause
  exit /b 1
)
start "" "%~dp0prism.exe" %*
if errorlevel 1 (
  echo Windows could not launch Prism from "%~dp0prism.exe".
  pause
  exit /b 1
)
