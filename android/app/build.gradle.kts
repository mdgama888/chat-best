plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    // Эта строка связывает проект с файлом google-services.json
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.aqua"
    
    // 👇 ОБНОВЛЕНО: Ставим 36, чтобы плагины (sqflite, shared_preferences) не ругались
    compileSdk = 36 
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.aqua"
        
        // 👇 Рекомендую 24 для стабильной работы Firebase и звонков
        minSdk = 24 
        
        // 👇 Целевая версия тоже 36
        targetSdk = 36 
        
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // Важно для больших проектов с Firebase
        multiDexEnabled = true
    }

    buildTypes {
        release {
            // Используем debug ключи для тестов, чтобы flutter run работал
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Импорт платформы Firebase (BOM)
    implementation(platform("com.google.firebase:firebase-bom:33.1.2"))
    implementation("com.google.firebase:firebase-analytics")
    
    // Поддержка MultiDex для старых Android
    implementation("androidx.multidex:multidex:2.0.1")
}