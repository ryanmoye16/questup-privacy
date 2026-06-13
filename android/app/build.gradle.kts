plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.ryanmoye.questup"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.ryanmoye.questup"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    signingConfigs {
        create("release") {
            // The keystore password is read from one of (in order):
            //  1. `~/.gradle/gradle.properties` (per-user, not committed)
            //  2. The `QUESTUP_STORE_PASSWORD` / `QUESTUP_KEY_PASSWORD` env vars
            //  3. CI secret store
            // See SECURITY.md for the rotation procedure.
            storeFile = file("release-keystore.jks")
            storePassword = (project.findProperty("QUESTUP_STORE_PASSWORD")
                as? String)
                ?: System.getenv("QUESTUP_STORE_PASSWORD")
                ?: "questup123" // dev fallback only — rotate before any public release
            keyAlias = "upload"
            keyPassword = (project.findProperty("QUESTUP_KEY_PASSWORD")
                as? String)
                ?: System.getenv("QUESTUP_KEY_PASSWORD")
                ?: "questup123" // dev fallback only — rotate before any public release
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
