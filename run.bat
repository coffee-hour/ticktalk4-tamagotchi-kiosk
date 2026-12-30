@echo off
rem Double-click this file to set up an Android/Wear OS/TickTalk watch as a pet kiosk. Extra options are passed through, e.g. run.bat -Connect 192.168.1.50:5555
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File ".\ticktalk4\setup-ticktalk4.ps1" %*
set EXITCODE=%ERRORLEVEL%
echo.
if %EXITCODE% NEQ 0 echo Setup did not finish. Read the message above.
pause
exit /b %EXITCODE%
