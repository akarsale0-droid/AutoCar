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

// ── Diagnostic native crash reporter (temporary) ─────────────────────────
// Builds libcrashreporter.so for arm64-v8a + x86_64 with the NDK clang++
// directly (no CMake/AGP externalNativeBuild version coupling) and merges
// it into the APK jniLibs. Remove after the launch crash is root-caused.
val crashReporterSrc = file("src/main/cpp/crashreporter.cpp")
val crashReporterOutDir = file("build/crashreporter/jniLibs")
val crashReporterAbis = listOf(
    "arm64-v8a" to "aarch64-linux-android24-clang++",
    "x86_64" to "x86_64-linux-android24-clang++"
)
val buildCrashReporter = tasks.register("buildCrashReporter") {
    val ndkDir = android.ndkDirectory
    val clangBase = file("$ndkDir/toolchains/llvm/prebuilt/linux-x86_64/bin")
    inputs.file(crashReporterSrc)
    outputs.dir(crashReporterOutDir)
    doLast {
        crashReporterAbis.forEach { (abi, clangName) ->
            val clang = File(clangBase, clangName)
            require(clang.exists()) { "NDK clang++ not found: ${clang.absolutePath}" }
            val outDir = File(crashReporterOutDir, abi).apply { mkdirs() }
            val outSo = File(outDir, "libcrashreporter.so")
            val cmd = listOf(
                clang.absolutePath,
                "-O2", "-fPIC", "-shared", "-static-libstdc++",
                "-o", outSo.absolutePath,
                crashReporterSrc.absolutePath,
                "-llog"
            )
            val proc = ProcessBuilder(cmd)
                .redirectErrorStream(true)
                .directory(projectDir)
                .start()
            val output = proc.inputStream.readBytes().toString(Charsets.UTF_8)
            val exit = proc.waitFor()
            if (output.isNotBlank()) logger.lifecycle("[crashreporter:$abi] $output")
            check(exit == 0) { "crashreporter build failed for $abi (exit=$exit)" }
            logger.lifecycle("[crashreporter:$abi] built ${outSo.absolutePath}")
        }
    }
}
// Merge approach: register the build output as a jniLibs source dir so
// AGP's own mergeReleaseJniLibFolders task copies libcrashreporter.so
// into the APK. The explicit dependsOn satisfies Gradle's strict
// implicit-dependency validation for the consumed output directory.
android.sourceSets.getByName("main").jniLibs.srcDir(crashReporterOutDir)
tasks.matching { it.name == "mergeReleaseJniLibFolders" }.configureEach {
    dependsOn(buildCrashReporter)
}
