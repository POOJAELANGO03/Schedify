// Import the Delete class for the clean task definition if it were here,
// but usually the clean task is only in the top-level build.gradle.kts.

plugins {
    // Standard application and Flutter plugins
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
}

android {
    namespace = "com.example.pooja" 
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        
        // Add desugaring for modern Java features compatibility with older Android
        isCoreLibraryDesugaringEnabled = true 
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.pooja" 
        minSdk = 23
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Add the desugaring library for compileOptions
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") 
    
    // Add your main dependencies here
    implementation(kotlin("stdlib"))
    
    // Add any required Firebase dependencies (examples below)
    // implementation("com.google.firebase:firebase-bom:33.1.0") // Optional BOM
    // implementation("com.google.firebase:firebase-auth")
    // implementation("com.google.firebase:firebase-firestore") 
    // implementation("com.google.firebase:firebase-storage")

    testImplementation("junit:junit:4.13.2")
}