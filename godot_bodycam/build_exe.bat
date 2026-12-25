@echo off
chcp 65001 >nul
REM ============================================================
REM  Сборка Bodycam5v5.exe одной командой.
REM  1) Впишите путь к вашему Godot 4.3+ (консольная или обычная версия)
REM  2) В Godot один раз: Editor -> Manage Export Templates -> Download and Install
REM ============================================================
set GODOT="C:\Godot\Godot_v4.3-stable_win64.exe"

if not exist build mkdir build
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0download_assets.ps1"
if errorlevel 1 (
  echo Не все ассеты скачались. Будут использованы встроенные модели и 2K fallback-текстуры.
)
%GODOT% --headless --path . --import
%GODOT% --headless --path . --export-release "Windows Desktop" build/Bodycam5v5.exe
if exist build\Bodycam5v5.exe (
  echo.
  echo Готово: build\Bodycam5v5.exe
) else (
  echo.
  echo Не получилось. Проверьте путь к Godot и установленные Export Templates.
)
pause
