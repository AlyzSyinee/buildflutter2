@echo off
setlocal
cd /d "%~dp0.."

set MODE=%1
if "%MODE%"=="" set MODE=release
if not "%MODE%"=="release" if not "%MODE%"=="debug" (
  echo Usage: scripts\build_android.bat [release^|debug]
  exit /b 2
)

where flutter >nul 2>nul
if errorlevel 1 (
  echo ERROR: Flutter SDK tidak ditemukan di PATH.
  exit /b 1
)
where java >nul 2>nul
if errorlevel 1 (
  echo ERROR: Java/JDK 17 tidak ditemukan di PATH.
  exit /b 1
)

flutter --version
flutter create --platforms=android --org com.uchiha .
if errorlevel 1 exit /b 1

findstr /C:"namespace = \"com.uchiha.night\"" android\app\build.gradle.kts >nul
if errorlevel 1 (
  echo ERROR: namespace bukan com.uchiha.night
  exit /b 1
)
findstr /C:"applicationId = \"com.uchiha.night\"" android\app\build.gradle.kts >nul
if errorlevel 1 (
  echo ERROR: applicationId bukan com.uchiha.night
  exit /b 1
)

flutter pub get
if errorlevel 1 exit /b 1

if "%MODE%"=="release" (
  flutter build apk --release
  if errorlevel 1 exit /b 1
  set APK=build\app\outputs\flutter-apk\app-release.apk
) else (
  flutter build apk --debug
  if errorlevel 1 exit /b 1
  set APK=build\app\outputs\flutter-apk\app-debug.apk
)

echo.
echo BUILD SELESAI. Periksa folder build\app\outputs\flutter-apk\
endlocal
