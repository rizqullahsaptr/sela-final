@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Jalankan-Sela-UAS.ps1"
set "SELA_EXIT=%ERRORLEVEL%"
if not "%SELA_EXIT%"=="0" pause
exit /b %SELA_EXIT%
r
