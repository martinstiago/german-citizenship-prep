# Native apps (Hotwire Native)

Thin Android and iOS shells around the Rails app, built with [Hotwire Native](https://native.hotwired.dev). They show
the same server-rendered pages in a WebView with native navigation (back gesture, tab bar, pull to refresh). There is
no question data or logic in the apps: the web app stays the single source of truth.

| Folder | Platform | Library |
| --- | --- | --- |
| `android/` | Android 9+ (minSdk 28), Kotlin | `dev.hotwire:core` and `navigation-fragments` 1.4.1 |
| `ios/` | iOS (Swift package) | `hotwire-native-ios` 1.3.1 |

Behaviour is driven by the **path configuration** the Rails app serves at `/configurations/android_v1.json` and
`/configurations/ios_v1.json` (source: `public/configurations/`). The Android build bundles a copy of it at build time,
so there is one file to edit. Rails detects the apps through their user agent (`hotwire_native_app?`) and leaves out the
web header and footer, since the apps have their own bar and tabs.

The application id `org.example.einbuergerungstest` is a placeholder. Change it (and the Kotlin `namespace`) before
publishing to a store.

## Which server the app talks to

The address is a build setting, never stored in the repository.

- **Debug builds** default to `http://10.0.2.2:3000`, which is the Android emulator's name for the host running
  `bin/dev`. Plain HTTP is allowed in debug builds only (`app/src/debug`).
- **Any other server**: pass `-Photwire.baseUrl=https://your.host` or set `hotwire.baseUrl=...` in your own
  `~/.gradle/gradle.properties`.
- **Release builds** need an `https://` address and refuse to build without one.

## Android

Needs JDK 17 to 21 (Gradle 9 and the Android Gradle Plugin do not support newer JDKs yet) and the Android SDK
(platform 35, build-tools 35.0.0, platform-tools; the emulator and a system image to run it).

```sh
export JAVA_HOME=/path/to/jdk-21 ANDROID_HOME=$HOME/Android/Sdk
cd native/android
echo "sdk.dir=$ANDROID_HOME" > local.properties   # git-ignored
./gradlew assembleDebug        # app/build/outputs/apk/debug/app-debug.apk
./gradlew lintDebug test
```

Run it against your dev server:

```sh
bin/dev                                   # in the repository root
$ANDROID_HOME/emulator/emulator -avd <name> &
$ANDROID_HOME/platform-tools/adb install -r app/build/outputs/apk/debug/app-debug.apk
$ANDROID_HOME/platform-tools/adb shell am start -n org.example.einbuergerungstest/.MainActivity
```

Create emulators for a phone, a tablet and a foldable (`pixel_8`, `pixel_tablet`, `pixel_fold`) to see the responsive
layouts (see below for what a foldable does and does not show).

A signed release build needs your own keystore, which must never be committed (`*.jks` and `*.keystore` are ignored).

### What has been checked on the emulators

Phone (Pixel 8): tabs, catalogue, opening a question, checking an answer, stepping with Weiter/Zurück. Tablet
(Pixel Tablet): the same, plus dark mode following the system and rotation to portrait (the page is kept). Foldable
(Pixel Fold): launch and the wide unfolded layout. Each question replaces the previous screen, so the bar shows the
right title and Back returns to the list.

The two-pane layout for a window spanned across a hinge (`dual-screen:` in the web CSS) cannot be seen in the Android
app: the Android WebView reports no viewport segments, even in the half-opened posture, so the apps show the regular
wide layout on foldables. It is covered by the Chrome-based system tests (`test/system/responsive_test.rb`) and applies
in Chrome-family browsers on dual-screen devices.

