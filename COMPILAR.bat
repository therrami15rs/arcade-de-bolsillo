@echo off
chcp 65001 >nul
title Compilar Arcade de bolsillo
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0COMPILAR.ps1"
