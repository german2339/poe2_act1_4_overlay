@echo off
if not exist "%~dp0overlay_helper.ps1" (
  echo [PoE2 Overlay v8.9.3] Please extract all files from the ZIP archive before running.
  pause
  exit /b 1
)
start "" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0overlay_helper.ps1" -Lang en
exit /b 0
