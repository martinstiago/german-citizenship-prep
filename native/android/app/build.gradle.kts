import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

// The web app the shell loads: -Photwire.baseUrl=... or hotwire.baseUrl in ~/.gradle/gradle.properties.
val configuredBaseUrl: String? = providers.gradleProperty("hotwire.baseUrl").orNull?.trimEnd('/')

// One source of truth for navigation rules: the file the Rails app serves at /configurations/android_v1.json.
val copyPathConfiguration = tasks.register<Copy>("copyPathConfiguration") {
    from(rootProject.file("../../public/configurations/android_v1.json"))
    rename { "path-configuration.json" }
    into(layout.buildDirectory.dir("generated/pathConfiguration/json"))
}

android {
    namespace = "org.example.einbuergerungstest"
    compileSdk = 35
    buildToolsVersion = "35.0.0"

    defaultConfig {
        // Placeholder id: change it (and namespace) before publishing to a store.
        applicationId = "org.example.einbuergerungstest"
        minSdk = 28
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        debug {
            isDebuggable = true
            buildConfigField("String", "BASE_URL", "\"${configuredBaseUrl ?: "http://10.0.2.2:3000"}\"")
        }
        release {
            isMinifyEnabled = false
            buildConfigField("String", "BASE_URL", "\"${configuredBaseUrl.orEmpty()}\"")
        }
    }

    buildFeatures {
        buildConfig = true
        viewBinding = false
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets {
        named("main") {
            assets.srcDir(layout.buildDirectory.dir("generated/pathConfiguration"))
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

tasks.named("preBuild") { dependsOn(copyPathConfiguration) }

// Release builds need a real HTTPS address; fail early instead of shipping an app that cannot connect.
tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    doFirst {
        if (configuredBaseUrl?.startsWith("https://") != true) {
            throw GradleException("Release builds need an HTTPS server: pass -Photwire.baseUrl=https://your.host")
        }
    }
}

dependencies {
    implementation("dev.hotwire:core:1.4.1")
    implementation("dev.hotwire:navigation-fragments:1.4.1")
    implementation("com.google.android.material:material:1.12.0")
    implementation("androidx.constraintlayout:constraintlayout:2.2.1")
}
