@echo off
rem Double-click this file to set up the TickTalk 4 pet kiosk on Windows.
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File ".\ticktalk4\setup-ticktalk4.ps1"
set EXITCODE=%ERRORLEVEL%
echo.
if %EXITCODE% NEQ 0 echo Setup did not finish. Read the message above.
pause
exit /b %EXITCODE%
