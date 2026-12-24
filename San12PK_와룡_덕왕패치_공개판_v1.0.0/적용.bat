@echo off
if not exist "%~dp0selector.ps1" goto nofile
if not exist "%~dp0patch.ps1" goto nofile
if not exist "%~dp0run.ps1" goto nofile
start "" powershell -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0selector.ps1"
exit /b 0
:nofile
echo Files are missing. Unzip the whole folder first, then run this file again.
pause
