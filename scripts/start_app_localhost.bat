@echo off
setlocal
set ROOT=%~dp0..
set PIDFILE=%~dp0.run\flutter.pid
if not exist "%~dp0.run" mkdir "%~dp0.run"
call "%~dp0start_backend.bat"
echo Starting PLEDORA Flutter app against localhost backend ...
pushd "%ROOT%\Source-Code"
start "PLEDORA Flutter" /B flutter run -d chrome --web-port=8081 > "%ROOT%\scripts\.run\flutter.log" 2>&1
popd
for /f "tokens=2 delims=," %%P in ('tasklist /FI "IMAGENAME eq flutter.exe" /FO CSV /NH') do set PID=%%~P
> "%PIDFILE%" echo %PID%
echo Local app started: http://127.0.0.1:8081
