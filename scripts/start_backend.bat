@echo off
setlocal
set ROOT=%~dp0..
set PIDFILE=%~dp0.run\backend.pid
if not exist "%~dp0.run" mkdir "%~dp0.run"
if exist "%PIDFILE%" (
  set /p OLD=<"%PIDFILE%"
  tasklist /FI "PID eq %OLD%" 2>nul | findstr /I "pledora_backend.exe" >nul
  if not errorlevel 1 (
    echo Backend already running with PID %OLD%
    goto :eof
  )
)
echo Starting PLEDORA backend on http://127.0.0.1:8080 ...
pushd "%ROOT%\backend"
start "PLEDORA Backend" /B pledora_backend.exe 8080 > "%ROOT%\scripts\.run\backend.log" 2>&1
popd
for /f "tokens=2 delims=," %%P in ('tasklist /FI "IMAGENAME eq pledora_backend.exe" /FO CSV /NH') do (
  set PID=%%~P
)
> "%PIDFILE%" echo %PID%
echo Started backend PID %PID%
