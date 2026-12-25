@echo off
setlocal
set PIDFILE=%~dp0.run\backend.pid
if exist "%PIDFILE%" (
  set /p PID=<"%PIDFILE%"
  taskkill /PID %PID% /F >nul 2>&1
  del "%PIDFILE%" >nul 2>&1
  echo Stopped PLEDORA backend PID %PID%
) else (
  taskkill /IM pledora_backend.exe /F >nul 2>&1
  echo Stopped any running PLEDORA backend processes
)
