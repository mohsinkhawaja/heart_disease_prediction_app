plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.heartdisease.prediction"
    compileSdk = 36 // This uses the Flutter configuration
    ndkVersion = "27.0.12077973" // You can hardcode the NDK version here for consistency (if necessary)

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.heartdisease.prediction"
        
        // Make sure minSdkVersion is correctly set
        minSdk = flutter.minSdkVersion // You can either leave it as 23 or use flutter.minSdkVersion if defined
        targetSdk = 35 // Uses Flutter target SDK version
        versionCode = 1
        versionName = "1.0.0"
        multiDexEnabled = true 
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug") // Replace with your actual release signing config
        }
    }
}

flutter {
    source = "../.." // This points to the Flutter project source
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") // Correct version of desugar_jdk_libs
    implementation(platform("com.google.firebase:firebase-bom:34.2.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-crashlytics") // ADD THIS
    implementation("androidx.multidex:multidex:2.0.1") // ADD THIS
}
