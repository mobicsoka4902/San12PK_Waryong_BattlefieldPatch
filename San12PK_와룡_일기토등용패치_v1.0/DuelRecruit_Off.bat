@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0duel_recruit.ps1" -Mode Off %*
pause
