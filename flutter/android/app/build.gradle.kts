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
        // The scheme an Ibercivis account sign-in comes back at, read by AppAuth's
        // redirect activity. It is the application id above, and the same string
        // as AppConfig.ibercivisAccountRedirectUri and the iOS Info.plist entry.
        manifestPlaceholders.putAll(
            mapOf(
                "appAuthRedirectScheme" to "es.ibercivis.geonity"
            )
        )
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
        }
        release {
            val releaseConfig = signingConfigs.findByName("release")
            signingConfig = releaseConfig ?: signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}
