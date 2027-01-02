import java.security.MessageDigest
import java.util.Properties
import org.gradle.api.artifacts.component.ModuleComponentIdentifier

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val labRelease = when (val value = providers.gradleProperty("lexiconLab").orNull) {
    null, "false" -> false
    "true" -> true
    else -> error("lexiconLab must be true or false, got '$value'.")
}
val compressNativeLibraries = when (val value = providers.gradleProperty("lexiconCompressNative").orNull) {
    null, "true" -> true
    "false" -> false
    else -> error("lexiconCompressNative must be true or false, got '$value'.")
}
val onnxVersion = "1.23.2"
val onnxSha256 = "82048d1f462218adae4ba76477089ab0ba76093d84f733540066db1a8ba6b827"

val keyFile = rootProject.file("key.properties")
val releaseKeys = Properties().apply {
    if (!labRelease && keyFile.isFile) keyFile.inputStream().use { load(it) }
}

android {
    namespace = "com.lexiconrealms.lexicon_realms"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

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
    implementation("com.microsoft.onnxruntime:onnxruntime-android:$onnxVersion") {
        version { strictly(onnxVersion) }
    }
    implementation("com.github.cafebazaar.Poolakey:poolakey:2.3.0")
    implementation("androidx.appcompat:appcompat:1.7.1")
}

androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        // The fallback retains aligned, directly mapped libraries in both APK and bundle delivery.
        variant.packaging.jniLibs.useLegacyPackaging.set(compressNativeLibraries)
        variant.packaging.jniLibs.useLegacyPackagingFromBundle.set(compressNativeLibraries)

        val onnxAar = variant.runtimeConfiguration.incoming.artifactView {
            componentFilter {
                it is ModuleComponentIdentifier &&
                    it.group == "com.microsoft.onnxruntime" && it.module == "onnxruntime-android"
            }
        }.files
        val verifyOnnx = tasks.register("verifyReleaseOnnxAar") {
            inputs.files(onnxAar)
            inputs.property("expectedSha256", onnxSha256)
            doLast {
                val artifact = onnxAar.singleFile
                check(artifact.extension == "aar") { "Expected the original ONNX Runtime AAR." }
                val digest = MessageDigest.getInstance("SHA-256")
                artifact.inputStream().buffered().use { input ->
                    val buffer = ByteArray(64 * 1024)
                    var bytesRead = input.read(buffer)
                    while (bytesRead != -1) {
                        digest.update(buffer, 0, bytesRead)
                        bytesRead = input.read(buffer)
                    }
                }
                val actual = digest.digest().joinToString("") { "%02x".format(it) }
                check(actual == onnxSha256) {
                    "ONNX Runtime AAR SHA-256 mismatch: expected $onnxSha256, got $actual."
                }
            }
        }
        variant.lifecycleTasks.registerPreBuild(verifyOnnx)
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
