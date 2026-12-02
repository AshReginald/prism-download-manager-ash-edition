@echo off
setlocal
set "PRISM_DATA_DIR=%~dp0data"
set "WEBVIEW2_USER_DATA_FOLDER=%~dp0data\webview"
set "TEMP=%~dp0data\temp"
set "TMP=%TEMP%"
if not exist "%TEMP%" mkdir "%TEMP%" || exit /b 1
start "" "%~dp0prism.exe" %*
