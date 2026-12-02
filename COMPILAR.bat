@echo off
chcp 65001 >nul
title Compilar Arcade de bolsillo
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0COMPILAR.ps1"
if errorlevel 1 (
  echo.
  echo La compilacion se detuvo. Revisa el mensaje de arriba o el archivo compilar_log.txt
  pause
)
