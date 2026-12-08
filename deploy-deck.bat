@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\deploy-deck.ps1"
if errorlevel 1 (echo Deck deployment failed.) else (echo Deck deployment completed.)
pause
