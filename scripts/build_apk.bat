@echo off
setlocal
set ROOT=%~dp0..
set SRC=%ROOT%\Source-Code
set APP=%SRC%\android\app
set JAVA=C:\tools\jdk\jdk-17.0.21.1+2
set ANDROID=C:\tools\android-sdk
if exist "%JAVA%" set JAVA_HOME=%JAVA%
if exist "%ANDROID%" set ANDROID_HOME=%ANDROID%
if exist "%ANDROID%" set ANDROID_SDK_ROOT=%ANDROID%
set PATH=%JAVA_HOME%\bin;%ANDROID%\platform-tools;%SRC%\..\..\src\flutter\bin;C:\src\flutter\bin;%PATH%

if not exist "%APP%\pledora-release.jks" (
  echo Generating release keystore ...
  "%JAVA_HOME%\bin\keytool.exe" -genkeypair -v -keystore "%APP%\pledora-release.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias pledora -storepass pledora2026 -keypass pledora2026 -dname "CN=PLEDORA, OU=Heritage, O=PLEDORA, L=India, S=India, C=IN"
)
if not exist "%SRC%\android\key.properties" (
  (
    echo storeFile=pledora-release.jks
    echo storePassword=pledora2026
    echo keyAlias=pledora
    echo keyPassword=pledora2026
  ) > "%SRC%\android\key.properties"
)

pushd "%SRC%"
call flutter clean
call flutter pub get
call flutter build apk --release --target-platform android-arm,android-arm64,android-x64
if errorlevel 1 (popd & exit /b 1)
call flutter build appbundle --release
if errorlevel 1 (popd & exit /b 1)
popd

copy /Y "%SRC%\build\app\outputs\flutter-apk\app-release.apk" "%ROOT%\apk\PLEDORA-1.0.0.apk" >nul
copy /Y "%SRC%\build\app\outputs\bundle\release\app-release.aab" "%ROOT%\apk\PLEDORA-1.0.0.aab" >nul
echo Built signed release APK: %ROOT%\apk\PLEDORA-1.0.0.apk
echo Built signed App Bundle: %ROOT%\apk\PLEDORA-1.0.0.aab
