@echo off
setlocal
REM Too Early Alarm - one-click debug APK build (Windows)
REM Needs: Android Studio installed (JDK + SDK). Run from this folder.

if not defined JAVA_HOME if exist "%ProgramFiles%\Android\Android Studio\jbr" set "JAVA_HOME=%ProgramFiles%\Android\Android Studio\jbr"
if not exist local.properties if defined ANDROID_HOME (echo sdk.dir=%ANDROID_HOME:\=/%>local.properties)
if not exist local.properties if exist "%LOCALAPPDATA%\Android\Sdk" (echo sdk.dir=%LOCALAPPDATA:\=/%/Android/Sdk>local.properties)
if not exist local.properties (
  echo Android SDK not found. Install Android Studio or set ANDROID_HOME.
  pause & exit /b 1
)

call gradlew.bat assembleDebug
if errorlevel 1 (
  echo.
  echo BUILD FAILED - copy the error above and send it.
  pause & exit /b 1
)
echo.
echo DONE: app\build\outputs\apk\debug\app-debug.apk
explorer app\build\outputs\apk\debug
pause
