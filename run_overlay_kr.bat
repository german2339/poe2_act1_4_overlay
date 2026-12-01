@echo off
set "SCRIPT_DIR=%~dp0"
if not exist "%~dp0overlay_helper.ps1" (
  powershell.exe -NoProfile -WindowStyle Hidden -Command "Add-Type -AssemblyName System.Windows.Forms; $m=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('WklQIO2MjOydvOydmCDslZXstpXsnYQg66i87KCAIOuqqOuRkCDtkbwg65KkIOyLpO2Wie2VtCDso7zshLjsmpQu')); $t=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('UG9FMiDslaHtirggMX40IOyYpOuyhOugiOydtCAodjguOCk=')); [System.Windows.Forms.MessageBox]::Show($m,$t,'OK','Warning')"
  exit /b 1
)
start "" conhost.exe --headless powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& ([System.IO.Path]::Combine($env:SCRIPT_DIR, 'overlay_helper.ps1')) -Lang kr" >nul 2>&1
if errorlevel 1 (
  start "" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command "& ([System.IO.Path]::Combine($env:SCRIPT_DIR, 'overlay_helper.ps1')) -Lang kr"
)
exit /b 0
