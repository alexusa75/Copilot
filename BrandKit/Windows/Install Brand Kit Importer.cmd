@echo off
rem Starts the Brand Kit Importer setup: Install-BrandKitImporter.ps1, in setup-files. Double-click this file.
rem The setup lists what it will install and asks before it changes anything. It needs no administrator rights.
setlocal
title Brand Kit Importer setup
set "SETUP=%~dp0setup-files\Install-BrandKitImporter.ps1"
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%SETUP%" goto notextracted

rem A PowerShell 7 window passes on its own module folders, which Windows PowerShell cannot use.
set "PSModulePath="
rem Removes the "downloaded from the internet" mark from the setup script, and from nothing else, so it can run.
"%PS%" -NoLogo -NoProfile -Command "Unblock-File -LiteralPath $env:SETUP"
"%PS%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SETUP%" %*
set "CODE=%ERRORLEVEL%"
if "%CODE%"=="1" (
  echo.
  echo   If the message above says that scripts are disabled or not digitally signed, your organization does not
  echo   allow this setup. Install Brand Kit Importer by hand instead:
  echo   https://github.com/alexusa75/Copilot/tree/master/BrandKit#download-by-hand
)
echo.
echo   You can close this window.
pause
exit /b %CODE%

:notextracted
echo.
echo   This file was opened from inside the .zip file, so it cannot find the rest of the setup.
echo.
echo   1. Close this window.
echo   2. Right-click the .zip file you downloaded and select "Extract All", then "Extract".
echo   3. In the folder that opens, double-click "Install Brand Kit Importer".
echo.
pause
exit /b 1
