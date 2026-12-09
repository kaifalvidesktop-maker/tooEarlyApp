# PATCH9 — GitHub Actions workflow (`.github/workflows/build.yml`)

## ব্যবহার
1. প্রজেক্ট GitHub রিপোতে পুশ করো (ফোল্ডার `.github/workflows/build.yml` ঠিক এই পথে থাকতে হবে)।
2. GitHub → **Actions** → **Build** → রান শেষ হলে নিচে **Artifacts → TooEarlyAlarm-debug-apk** ডাউনলোড করো।
3. হাতে চালাতে: Actions → Build → **Run workflow**।

## DECISIONS
- আগের `build-apk.yml` মুছে `build.yml` নাম।
- ইউনিট টেস্ট আগে চলে, পরে debug APK।
- Gradle ক্যাশ (`gradle/actions/setup-gradle`) দিয়ে দ্রুত বিল্ড।

## ফাইল
### .github/workflows/build.yml
```yaml
name: Build

on:
  push:
    branches: [main, master]
  pull_request:
  workflow_dispatch:

jobs:
  apk:
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: 17

      - uses: android-actions/setup-android@v3

      - uses: gradle/actions/setup-gradle@v4

      - name: Unit tests
        run: chmod +x gradlew && ./gradlew testDebugUnitTest --stacktrace

      - name: Build debug APK
        run: ./gradlew assembleDebug --stacktrace

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: TooEarlyAlarm-debug-apk
          path: app/build/outputs/apk/debug/app-debug.apk
          if-no-files-found: error
```

### README.md (changed)
- ফাইলের নাম build.yml
