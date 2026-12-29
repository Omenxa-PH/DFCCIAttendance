plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val rehearsalBundle = providers.environmentVariable("ONEFLOCK_PRIVATE_REHEARSAL_BUNDLE").orNull
val rehearsalSources = rootProject.file("../../../tools/phase05/android")
val openSources = rootProject.file("../../../tools/phase05/open-android")
val openEvaluation = rehearsalBundle?.let { file(it).resolve("assets/auraface.onnx").isFile } == true

android {
    namespace = "com.omnexa.oneflock"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    if (rehearsalBundle != null) {
        val bundle = file(rehearsalBundle)
        val rehearsalAssets = bundle.resolve("assets")
        val requiredFiles = if (openEvaluation) {
            listOf("assets/auraface.onnx", "assets/liveness.tflite", "litert.aar", "litert-api.aar")
        } else {
            listOf("assets/anti-spoof-mn3.onnx", "assets/face_recognition_sface_2021dec.onnx")
        }
        require((requiredFiles + listOf("runtime.aar", "assets/face_detection_yunet_2023mar.onnx"))
            .all { bundle.resolve(it).isFile }) {
            "Use a complete verified private Phase 05 model bundle."
        }
        if (openEvaluation) androidResources.noCompress += listOf("onnx", "tflite")
        buildTypes.getByName("debug") {
            applicationIdSuffix = ".rehearsal"
            manifestPlaceholders["appLabel"] = "DFCCI Face Evaluation"
        }
        sourceSets.getByName("debug") {
            java.srcDir(rehearsalSources)
            assets.srcDir(rehearsalAssets)
            if (openEvaluation) {
                java.srcDir(openSources)
                manifest.srcFile(openSources.resolve("AndroidManifest.xml"))
            } else {
                manifest.srcFile(rehearsalSources.resolve("OneFlockRehearsalManifest.xml"))
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.omnexa.oneflock"
        manifestPlaceholders["appLabel"] = "DFCCI Attendance"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

if (rehearsalBundle != null) {
    dependencies {
        val bundle = file(rehearsalBundle)
        add("debugImplementation", files(bundle.resolve("runtime.aar")))
        if (openEvaluation) {
            add("debugImplementation", files(bundle.resolve("litert.aar"), bundle.resolve("litert-api.aar")))
        }
    }
}
