# PATCH11 — আসল বিড়াল GIF + মজার গান + অটো মডেল ডাউনলোড + স্ট্যান্ডার্ড zip

## নতুন ফাইল (বাইনারি)
- `app/src/main/assets/cat.gif` — হেডফোন পরা নাচের বিড়াল (কোড দিয়ে আঁকা, মৌলিক)
- `app/src/main/res/raw/alarm_music.mp3` — ১২.৮ সেকেন্ডের মজার লুপ সুর (সিন্থেসাইজড, মৌলিক; বেস, ড্রাম, "boing" সহ)
- `app/src/main/assets/ASSETS.txt` — আপডেট

## DECISIONS
- ভাইরাল মিমের আসল বিড়াল/গান কপিরাইটের কারণে দিইনি; নিজের ফাইল একই নামে বদলালেই হবে।
- `efficientdet_lite0.tflite` Gradle টাস্কে অটো-ডাউনলোড হয় (ব্যর্থ হলে বিল্ড থামে না; স্ক্যান মিশন বন্ধ থাকে)।

## কোড পরিবর্তন: app/build.gradle.kts (শেষে যোগ)
```kotlin
// Scan mission model: downloaded automatically on first build (Google MediaPipe, EfficientDet-Lite0).
// If the download fails the build still succeeds; the scan mission is simply disabled at runtime.
val modelFile = file("src/main/assets/efficientdet_lite0.tflite")
val downloadModel by tasks.registering {
    onlyIf { !modelFile.exists() }
    doLast {
        modelFile.parentFile.mkdirs()
        runCatching {
            uri("https://storage.googleapis.com/mediapipe-models/object_detector/efficientdet_lite0/float32/1/efficientdet_lite0.tflite")
                .toURL().openStream().use { i -> modelFile.outputStream().use { o -> i.copyTo(o) } }
        }.onFailure {
            modelFile.delete()
            logger.warn("Model download failed (${it.message}) - scan mission will be disabled.")
        }
    }
}
tasks.matching { it.name == "preBuild" }.configureEach { dependsOn(downloadModel) }
```

### README.md (changed): §22 যোগ
