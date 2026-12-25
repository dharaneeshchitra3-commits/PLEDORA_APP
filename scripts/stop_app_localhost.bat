@echo off
setlocal
set PIDFILE=%~dp0.run\flutter.pid
if exist "%PIDFILE%" (
  set /p PID=<"%PIDFILE%"
  taskkill /PID %PID% /T /F >nul 2>&1
  del "%PIDFILE%" >nul 2>&1
)
taskkill /IM flutter.exe /F >nul 2>&1
taskkill /IM dart.exe /F >nul 2>&1
call "%~dp0stop_backend.bat"
echo Stopped PLEDORA local app and backend
