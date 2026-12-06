@echo off
set "SCRIPT_DIR=%~dp0"
if not exist "%~dp0overlay_helper.ps1" (
  powershell.exe -NoProfile -WindowStyle Hidden -Command "Add-Type -AssemblyName System.Windows.Forms; $m=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('UGxlYXNlIGV4dHJhY3QgYWxsIGZpbGVzIGZyb20gdGhlIFpJUCBhcmNoaXZlIGJlZm9yZSBydW5uaW5nLg==')); $t=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('UG9FMiBBY3QgMS00IE92ZXJsYXkgKHY4Ljkp')); [System.Windows.Forms.MessageBox]::Show($m,$t,'OK','Warning')"
  exit /b 1
)
start "" conhost.exe --headless powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$p=[System.IO.Path]::Combine($env:SCRIPT_DIR,'overlay_helper.ps1');try{$b=[System.IO.File]::ReadAllBytes($p);if($b.Length -ge 3 -and -not($b[0] -eq 239 -and $b[1] -eq 187 -and $b[2] -eq 191)){$t=[Text.UTF8Encoding]::new($false,$true).GetString($b);[System.IO.File]::WriteAllText($p,$t,[Text.UTF8Encoding]::new($true))}}catch{};& $p -Lang en" >nul 2>&1
if not errorlevel 1 exit /b 0
start "" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command "$p=[System.IO.Path]::Combine($env:SCRIPT_DIR,'overlay_helper.ps1');try{$b=[System.IO.File]::ReadAllBytes($p);if($b.Length -ge 3 -and -not($b[0] -eq 239 -and $b[1] -eq 187 -and $b[2] -eq 191)){$t=[Text.UTF8Encoding]::new($false,$true).GetString($b);[System.IO.File]::WriteAllText($p,$t,[Text.UTF8Encoding]::new($true))}}catch{};& $p -Lang en"
exit /b 0
