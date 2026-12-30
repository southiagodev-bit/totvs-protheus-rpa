@echo off
cd /d "%~dp0"
start "" /b pwsh -WindowStyle Hidden -ExecutionPolicy Bypass -File "robo_totvs.ps1"
exit