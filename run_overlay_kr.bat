@echo off
chcp 65001 >nul
if not exist "%~dp0overlay_helper.ps1" (
  echo [PoE2 오버레이 v8.9.3] ZIP 파일의 압축을 모두 푼 뒤 실행해 주세요.
  pause
  exit /b 1
)
start "" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0overlay_helper.ps1" -Lang kr
exit /b 0
