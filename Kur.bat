@echo off
chcp 65001 >nul
title Hermes Turkce Dil Paketi - Kurulum
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Interactive
echo.
pause
