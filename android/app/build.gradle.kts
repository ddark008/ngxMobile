import com.android.build.api.variant.FilterConfiguration
import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: android/key.properties (local, git-ignored) or environment
// variables (CI, from GitHub Secrets). Without either, release builds fall back
// to the debug key so `flutter build apk --release` still works locally – such
// builds are clearly not for distribution.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) load(FileInputStream(file))
}

fun signingValue(key: String, env: String): String? =
    keystoreProperties.getProperty(key) ?: System.getenv(env)

val releaseStoreFile = signingValue("storeFile", "ANDROID_KEYSTORE_PATH")
val hasReleaseSigning = releaseStoreFile != null && file(releaseStoreFile).exists()

// Version codes: the universal APK and the AAB use the pubspec build number × 10,
// the per-ABI APKs (`--split-per-abi`) add the offset below. Every APK of a release
// is therefore newer than every APK of the previous one, so users can switch
// between the universal and the matching per-ABI APK with the next update.
// Replaces Flutter's default of ABI × 1000 + build number, which would make the
// universal APK look older than any per-ABI APK.
val abiVersionCodeOffsets = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 3)

android {
    namespace = "io.github.ngxmobile"
    // androidx.core 1.19 (pulled in by plugins) requires compileSdk 37.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications uses java.time APIs.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "io.github.ngxmobile"
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode * 10
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = file(releaseStoreFile!!)
                storePassword = signingValue("storePassword", "ANDROID_KEYSTORE_PASSWORD")
                keyAlias = signingValue("keyAlias", "ANDROID_KEY_ALIAS")
                keyPassword = signingValue("keyPassword", "ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
            versionNameSuffix = "-debug"
        }
        release {
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                logger.warn("ngxMobile: no release keystore configured – signing with the debug key")
                signingConfigs.getByName("debug")
            }
        }
    }

    // Reproducible builds: no build timestamps or VCS info in the APK.
    packaging {
        resources.excludes += setOf("META-INF/*.version")
    }
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }
}

// Runs after the Flutter Gradle plugin, so these values win over its per-ABI codes.
androidComponents {
    onVariants { variant ->
        variant.outputs.forEach { output ->
            val abi = output.filters
                .firstOrNull { it.filterType == FilterConfiguration.FilterType.ABI }
                ?.identifier ?: return@forEach
            val offset = abiVersionCodeOffsets[abi]
                ?: throw GradleException("ngxMobile: no versionCode offset for ABI $abi")
            output.versionCode.set(flutter.versionCode * 10 + offset)
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

flutter {
    source = "../.."
}
