import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val labRelease = providers.gradleProperty("lexiconLab").orNull == "true"
val compressNativeLibraries = providers.gradleProperty("lexiconCompressNative").orNull == "true"

val keyFile = rootProject.file("key.properties")
val releaseKeys = Properties().apply {
    if (!labRelease && keyFile.isFile) keyFile.inputStream().use { load(it) }
}

android {
    namespace = "com.lexiconrealms.lexicon_realms"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion
    if (compressNativeLibraries) {
        packaging.jniLibs.useLegacyPackaging = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.lexiconrealms.lexicon_realms"
        manifestPlaceholders["lexiconAppLabel"] = "Lexicon Realms"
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

    signingConfigs {
        if (!labRelease && keyFile.isFile) {
            create("release") {
                storeFile = file(requireNotNull(releaseKeys.getProperty("storeFile")))
                storePassword = requireNotNull(releaseKeys.getProperty("storePassword"))
                keyAlias = requireNotNull(releaseKeys.getProperty("keyAlias"))
                keyPassword = requireNotNull(releaseKeys.getProperty("keyPassword"))
            }
        }
    }

    buildTypes {
        debug {
            // A separate package name lets the debug build install next to the release build.
            applicationIdSuffix = ".debug"
        }
        release {
            if (labRelease) {
                applicationIdSuffix = ".lab"
                manifestPlaceholders["lexiconAppLabel"] = "Lexicon Realms LAB"
            }
            // CI builds unsigned bundles. Only the owner's upload key can sign.
            signingConfig = signingConfigs.findByName("release")
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

dependencies {
    // Shared ONNX CPU runtime. Voice packs only contain data.
    implementation("com.microsoft.onnxruntime:onnxruntime-android:1.23.2")
    implementation("com.github.cafebazaar.Poolakey:poolakey:2.3.0")
    implementation("androidx.appcompat:appcompat:1.7.1")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
