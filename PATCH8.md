# PATCH8 — Build files

## DECISIONS
- Gradle wrapper (`gradlew`, `gradlew.bat`, `gradle-wrapper.jar`) অফিসিয়াল gradle/gradle v8.9.0 ট্যাগ থেকে নেওয়া (বাইনারি jar এখানে দেখানো হয়নি)।
- `build.bat`: Android Studio-র JDK/SDK খুঁজে `assembleDebug` চালায়।
- GitHub Actions: পুশ করলেই debug APK আর্টিফ্যাক্ট হিসেবে পাওয়া যায়।

## ফাইল ও কোড

### build.bat
```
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
```

### .github/workflows/build-apk.yml
```
name: Build APK
on:
  push:
    branches: [main, master]
  workflow_dispatch:
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: 17
      - uses: android-actions/setup-android@v3
      - name: Build debug APK
        run: chmod +x gradlew && ./gradlew assembleDebug --stacktrace
      - uses: actions/upload-artifact@v4
        with:
          name: TooEarlyAlarm-debug-apk
          path: app/build/outputs/apk/debug/app-debug.apk
```

### .gitignore
```
.gradle/
build/
app/build/
local.properties
.idea/
*.iml
```

### gradlew, gradlew.bat, gradle/wrapper/gradle-wrapper.jar (নতুন, অফিসিয়াল)
### README.md (changed): §21 Build যোগ
