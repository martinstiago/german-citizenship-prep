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
    namespace = "dev.tiago_araujo.einbuergerungstest"
    compileSdk = 35
    buildToolsVersion = "35.0.0"

    defaultConfig {
        // Permanent once published: never change it.
        applicationId = "dev.tiago_araujo.einbuergerungstest"
        minSdk = 28
        targetSdk = 35
        // Bump both for every release: versionCode must grow, the git tag is v<versionName>.
        versionCode = 2
        versionName = "1.0.1"
    }

    // Signing keys never live in the repository. Without them (F-Droid, CI) the release APK is simply unsigned.
    // Set RELEASE_KEYSTORE, RELEASE_KEYSTORE_PASSWORD, RELEASE_KEY_ALIAS (and optionally RELEASE_KEY_PASSWORD) in the
    // environment, or the same names as properties in ~/.gradle/gradle.properties.
    fun signingValue(name: String): String? = providers.environmentVariable(name).orNull ?: providers.gradleProperty(name).orNull
    val releaseKeystore = signingValue("RELEASE_KEYSTORE")
    if (releaseKeystore != null) {
        signingConfigs.create("release") {
            storeFile = file(releaseKeystore)
            storePassword = signingValue("RELEASE_KEYSTORE_PASSWORD")
            keyAlias = signingValue("RELEASE_KEY_ALIAS")
            keyPassword = signingValue("RELEASE_KEY_PASSWORD") ?: signingValue("RELEASE_KEYSTORE_PASSWORD")
        }
    }

    // F-Droid and reproducible builds: no Google dependency-metadata blob inside the APK.
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    buildTypes {
        debug {
            isDebuggable = true
            buildConfigField("String", "BASE_URL", "\"${configuredBaseUrl ?: "http://10.0.2.2:3000"}\"")
        }
        release {
            isMinifyEnabled = false
            buildConfigField("String", "BASE_URL", "\"${configuredBaseUrl.orEmpty()}\"")
            signingConfigs.findByName("release")?.let { signingConfig = it }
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
