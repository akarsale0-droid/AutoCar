import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: credentials live in android/key.properties (git-ignored,
// never commit it or the .jks keystore). See https://flutter.dev/to/reference-keystore
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = "com.automarket.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.automarket.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Extract native libraries on install instead of loading them
        // compressed directly from the APK. The compressed (extractNativeLibs
        // =false) path can fail to load libflutter/libapp on some devices and
        // installers, which kills the app instantly at launch with no Dart
        // trace. Extraction is the universally compatible legacy packaging.
        ndk {
            abiFilters += listOf("arm64-v8a", "x86_64")
        }
        packaging {
            jniLibs.useLegacyPackaging = true
        }
    }

    signingConfigs {
        create("release") {
            // Only wired up when android/key.properties exists (local release
            // builds). CI without secrets falls back to an unsigned release
            // artifact instead of failing configuration.
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String?
                keyPassword = keystoreProperties["keyPassword"] as String?
                storePassword = keystoreProperties["storePassword"] as String?
                // storeFile may be relative to the android/ dir or app/ dir;
                // resolve it against the app project dir first, then android/.
                val storePath = keystoreProperties["storeFile"] as String?
                storeFile = storePath?.let { raw ->
                    val f = file(raw)
                    if (f.exists()) f else rootProject.file(raw)
                }
            }
        }
    }

    buildTypes {
        release {
            if (keystorePropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            }
            // COMPATIBILITY BUILD: R8 shrinking disabled while the
            // instant-exit launch crash is isolated on a real device.
            // R8 full-mode stripping is a prime suspect for killing the
            // app before Dart code starts; re-enable only after the
            // unminified build is verified working on-device.
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    // Per-ABI APKs (smaller downloads) plus one universal APK.
    splits {
        abi {
            isEnable = true
            reset()
            include("arm64-v8a", "x86_64")
            isUniversalApk = true
        }
    }
}

flutter {
    source = "../.."
}
