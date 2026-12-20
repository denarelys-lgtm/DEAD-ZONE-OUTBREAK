plugins {
    id("com.android.library")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.deadzone.outbreak.location"
    compileSdk = 36

    defaultConfig {
        minSdk = 29
        setProperty("archivesBaseName", "PruxLocation")
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlin {
        jvmToolchain(17)
    }
}

dependencies {
    implementation("org.godotengine:godot:4.8.0.stable")
}
