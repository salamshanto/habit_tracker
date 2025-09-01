plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")

    // ✅ Apply Google Services plugin
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.habit_tracker"
    compileSdk = flutter.compileSdkVersion

    // ✅ Force the correct NDK version
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.habit_tracker"

        // Firebase requires at least 23
        minSdk = 23

        // Updated for Google Play compliance
        targetSdk = 34

        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // ✅ Your API key here
        buildConfigField("String", "API_KEY", "\"AIzaSyBiYcbLH85OhaGDtx5z5M_W-jvPM-XDMKY\"")
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:33.1.2"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-firestore")
    implementation("com.google.firebase:firebase-storage")
}
