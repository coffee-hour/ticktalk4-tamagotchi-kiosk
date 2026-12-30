@echo off
rem One-click Wi-Fi install. Asks for the watch IP; pressing Enter uses 192.168.4.231. Connects to IP:5555 and runs the full kiosk install.
cd /d "%~dp0"
set WATCH_IP=
set /p WATCH_IP=Enter watch IP address (press Enter for 192.168.4.231): 
if "%WATCH_IP%"=="" set WATCH_IP=192.168.4.231
echo Using watch at %WATCH_IP%:5555
powershell -ExecutionPolicy Bypass -File ".\ticktalk4\setup-ticktalk4.ps1" -Connect "%WATCH_IP%:5555"
set EXITCODE=%ERRORLEVEL%
echo.
if %EXITCODE% NEQ 0 echo Wi-Fi setup did not finish. Check that the watch and this PC are on the same Wi-Fi and Wireless debugging is on, then read the message above.
pause
exit /b %EXITCODE%
