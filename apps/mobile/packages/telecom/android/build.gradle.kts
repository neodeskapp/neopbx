group = "org.neopbx.telecom"
version = "1.0-SNAPSHOT"

buildscript {
    val kotlinVersion = "2.4.20"
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:9.3.1")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

plugins {
    id("com.android.library")
}

// Compile Firebase Messaging only when the host app supplies google-services.json
// or explicitly opts in via -PneopbxEnableFcm=true. Without it, FCM is compiled out
// and the plugin reports pushCompiledIn = false.
val enableFcm: Boolean = run {
    val explicit = (project.findProperty("neopbxEnableFcm") as? String)?.toBoolean() ?: false
    val appFile = rootProject.file("app/google-services.json").exists()
    val rootFile = rootProject.file("google-services.json").exists()
    explicit || appFile || rootFile
}

android {
    namespace = "org.neopbx.telecom"

    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets {
        getByName("main") {
            if (enableFcm) {
                java.srcDirs("src/main/kotlin", "src/fcm/kotlin")
                manifest.srcFile("src/fcm/AndroidManifest.xml")
            } else {
                java.srcDirs("src/main/kotlin", "src/nopush/kotlin")
            }
        }
        getByName("test") {
            java.srcDirs("src/test/kotlin")
        }
    }

    defaultConfig {
        minSdk = 28
    }

    testOptions {
        unitTests {
            isIncludeAndroidResources = true
            all {
                it.useJUnitPlatform()

                it.outputs.upToDateWhen { false }

                it.testLogging {
                    events("passed", "skipped", "failed", "standardOut", "standardError")
                    showStandardStreams = true
                }
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.15.0")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")

    if (enableFcm) {
        implementation("com.google.firebase:firebase-messaging:24.1.2")
    }

    testImplementation("org.jetbrains.kotlin:kotlin-test")
    testImplementation("org.junit.jupiter:junit-jupiter:5.12.2")
    testImplementation("org.jetbrains.kotlinx:kotlinx-coroutines-test:1.10.2")
}
