@echo off
setlocal
cd /d "%SystemRoot%\System32"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup-GitHub.ps1"
set "result=%errorlevel%"
echo.
if not "%result%"=="0" echo Setup stopped. Read the error above before trying again.
pause
exit /b %result%
