@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sortie_mark.ps1" -Mode Off %*
pause
