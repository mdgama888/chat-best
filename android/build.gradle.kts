buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Подключаем сервисы Google для Firebase
        classpath("com.google.gms:google-services:4.4.2")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Исправленная настройка путей сборки для Kotlin DSL
val newBuildDir = File(rootProject.projectDir, "../build")
rootProject.layout.buildDirectory.set(newBuildDir)

subprojects {
    val projectBuildDir = File(newBuildDir, project.name)
    project.layout.buildDirectory.set(projectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
