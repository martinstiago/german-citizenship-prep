// The Android Gradle plugin asks for versions of these with known vulnerabilities. These are minimums for the build
// tooling only (none of it ships in the APK). Drop a line once the plugin itself asks for a patched version.
buildscript {
    dependencies {
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:2.4.21")
        // Reads the tab titles from the Rails translations (see app/build.gradle.kts).
        classpath("org.yaml:snakeyaml:2.7")
        constraints {
            classpath("com.google.guava:guava:33.8.0-jre")
            classpath("org.apache.commons:commons-lang3:3.22.0")
            classpath("org.apache.httpcomponents:httpclient:4.5.14")
            classpath("org.bitbucket.b_c:jose4j:0.9.7")
            classpath("org.bouncycastle:bcpkix-jdk18on:1.87")
            classpath("org.bouncycastle:bcprov-jdk18on:1.87")
            classpath("org.jdom:jdom2:2.0.6.1")
        }
    }
}

plugins {
    id("com.android.application") version "9.5.3" apply false
}
