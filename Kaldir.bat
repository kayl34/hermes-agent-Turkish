@echo off
chcp 65001 >nul
title Hermes Turkce Dil Paketi - Kaldirma
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0uninstall.ps1"
echo.
pause
