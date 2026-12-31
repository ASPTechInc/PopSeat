// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

import com.android.build.api.variant.FilterConfiguration
import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Building with `--dart-define=FDROID_BUILD=true` leaves out the updater: its
// native code, its permissions and, through isFdroidBuild in Dart, its Dart code.
val isFdroidBuild =
    providers.gradleProperty("dart-defines").orNull
        .orEmpty()
        .split(",")
        .filter { it.isNotEmpty() }
        .map { String(Base64.getDecoder().decode(it)) }
        .contains("FDROID_BUILD=true")

android {
    namespace = "com.asptechinc.popseat"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.asptechinc.popseat"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // From pubspec.yaml. Split APKs change it: see abiVersionCodes below.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    sourceSets {
        getByName("main").java.srcDir(
            if (isFdroidBuild) "src/fdroid/kotlin" else "src/github/kotlin",
        )
        if (!isFdroidBuild) {
            // Replaces the debug and profile manifests, which only add INTERNET
            for (type in listOf("debug", "profile", "release")) {
                maybeCreate(type).manifest.srcFile("src/github/AndroidManifest.xml")
            }
        }
    }

    // Omit Google's encrypted dependency metadata blob, which F-Droid rejects
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    // Present only when keystore.properties exists, so F-Droid and
    // contributors get an unsigned release build
    val signingFile = file("keystore.properties")
    if (signingFile.exists()) {
        val props = Properties().apply { signingFile.inputStream().use { load(it) } }
        signingConfigs.create("release") {
            storeFile = file(props.getProperty("storeFile"))
            storePassword = props.getProperty("storePassword")
            keyAlias = props.getProperty("keyAlias")
            keyPassword = props.getProperty("keyPassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
        }
    }
}

// `flutter build apk --split-per-abi` makes one APK per processor type. Each needs
// a different version code and F-Droid needs those of a new version to be higher than
// all those of the version before: 1.0.0+1 becomes 11, 12 and 13. Keep this in step
// with VercodeOperation in metadata/com.asptechinc.popseat.yml.
val abiVersionCodes = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 3)

androidComponents {
    onVariants { variant ->
        variant.outputs.forEach { output ->
            val abi =
                output.filters
                    .find { it.filterType == FilterConfiguration.FilterType.ABI }
                    ?.identifier
            abiVersionCodes[abi]?.let { output.versionCode.set(flutter.versionCode * 10 + it) }
        }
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
