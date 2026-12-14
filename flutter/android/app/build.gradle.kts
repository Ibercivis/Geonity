import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties()
// Opt-in standalone onboarding review. Normal debug/profile/release stay intact.
val onboardingReview = providers.gradleProperty("geonityOnboardingReview").orNull == "true"
if (onboardingReview && !providers.gradleProperty("target").orNull.orEmpty()
        .replace('\\', '/').endsWith("tool/onboarding_preview.dart")) {
    throw GradleException("Onboarding review requires tool/onboarding_preview.dart")
}
if (keyPropertiesFile.exists()) {
    keyProperties.load(FileInputStream(keyPropertiesFile))
}

android {
    namespace = "es.ibercivis.geonity"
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
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "es.ibercivis.geonity"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyPropertiesFile.exists() &&
            keyProperties["keyAlias"] != null &&
            keyProperties["keyPassword"] != null &&
            keyProperties["storeFile"] != null &&
            keyProperties["storePassword"] != null
        ) {
            create("release") {
                keyAlias = keyProperties["keyAlias"] as String
                keyPassword = keyProperties["keyPassword"] as String
                storeFile = file(keyProperties["storeFile"] as String)
                storePassword = keyProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = if (onboardingReview) ".welcome" else ".dev"
            versionNameSuffix = if (onboardingReview) "-welcome" else "-dev"
        }
        getByName("profile") {
            // Keep audit/profile runs away from production and field-work data.
            applicationIdSuffix = ".profile"
            versionNameSuffix = "-profile"
        }
        release {
            val releaseConfig = signingConfigs.findByName("release")
            signingConfig = releaseConfig ?: signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = false
        }
    }
}

if (onboardingReview) {
    android.sourceSets.getByName("debug").manifest.srcFile(
        rootProject.file("../tool/onboarding_review/AndroidManifest.xml"))
}

flutter {
    source = "../.."
}
