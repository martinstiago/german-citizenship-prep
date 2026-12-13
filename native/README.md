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

The Android application id is `dev.tiago_araujo.einbuergerungstest`. It is permanent: never change it once an
app is published. (The iOS bundle id is still the placeholder `org.example.einbuergerungstest`.)

## Which server the app talks to

The address is a build setting, never stored in the repository.

- **Debug builds** default to `http://10.0.2.2:3000`, which is the Android emulator's name for the host running
  `bin/dev`. Plain HTTP is allowed in debug builds only (`app/src/debug`).
- **Any other server**: pass `-Photwire.baseUrl=https://your.host` or set `hotwire.baseUrl=...` in your own
  `~/.gradle/gradle.properties`.
- **Release builds** need an `https://` address and refuse to build without one.
Android needs nothing committed: `./gradlew assembleRelease -Photwire.baseUrl=https://your.host` (plus your own signing
keystore). For iOS use `native/ios/bin/build-release https://your.host`, which patches `HotwireBaseURL` in a temporary
copy of the project and leaves `Info.plist` (default `http://localhost:3000`) untouched; the result lands in the
git-ignored `native/ios/dist/`. Serving the app over HTTPS is described in `AGENTS.md` (Deployment, `APP_HOST`).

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
$ANDROID_HOME/platform-tools/adb shell am start -n dev.tiago_araujo.einbuergerungstest/.MainActivity
```

Create emulators for a phone, a tablet and a foldable (`pixel_8`, `pixel_tablet`, `pixel_fold`) to see the responsive
layouts (see below for what a foldable does and does not show).

A signed release build needs your own keystore, which must never be committed (`*.jks` and `*.keystore` are ignored).

### Releasing the Android app

1. Bump `versionCode` (must grow) and `versionName` in `app/build.gradle.kts`, and add
   `fastlane/metadata/android/de-DE/changelogs/<versionCode>.txt`.
2. Put the signing data in `~/.gradle/gradle.properties` or the environment, never in the repository:
   `RELEASE_KEYSTORE` (path), `RELEASE_KEYSTORE_PASSWORD`, `RELEASE_KEY_ALIAS`, optionally `RELEASE_KEY_PASSWORD`.
   Without them the release APK is built unsigned (what F-Droid does). Back the keystore up offline: losing it means
   no more updates.
3. `./gradlew clean assembleRelease -Photwire.baseUrl=https://your.host`, then check it with
   `apksigner verify --print-certs` and `aapt dump badging`. Two clean builds give the same checksum (reproducible).
4. Commit, tag `v<versionName>`, push, and attach the APK and its SHA-256 to a GitHub release.
5. F-Droid builds from the tag using its metadata file in `fdroiddata` (`subdir: native/android`,
   `gradleprops: hotwire.baseUrl=https://your.host`). Store texts and screenshots live in `fastlane/metadata/android/`.

### What has been checked on the emulators

Phone (Pixel 8): tabs, catalogue, opening a question, checking an answer, stepping with Weiter/Zurück. Tablet
(Pixel Tablet): the same, plus dark mode following the system and rotation to portrait (the page is kept). Foldable
(Pixel Fold): launch and the wide unfolded layout. Each question replaces the previous screen, so the bar shows the
right title and Back returns to the list.

The two-pane layout for a window spanned across a hinge (`dual-screen:` in the web CSS) cannot be seen in the Android
app: the Android WebView reports no viewport segments, even in the half-opened posture, so the apps show the regular
wide layout on foldables. It is covered by the Chrome-based system tests (`test/system/responsive_test.rb`) and applies
in Chrome-family browsers on dual-screen devices.

## iOS

A SwiftUI app hosting Hotwire Native's `HotwireTabBarController` (tabs Üben, Fragenkatalog, Probetest). It is a Swift
package built with [xtool](https://github.com/xtool-org/xtool) (`xtool.yml`), so no Xcode project is needed. The server
address is `HotwireBaseURL` in `ios/Info.plist` (default `http://localhost:3000`, which the iOS Simulator reaches;
`NSAllowsLocalNetworking` permits plain HTTP to local hosts only). Use an `https://` address for anything else.
`ios/Resources/path-configuration.json` is a copy of `public/configurations/ios_v1.json`; a test fails if the copies
drift apart. (It must be a real file: a symlink makes the install fail.) The tab bar floats above the page on iOS, so
Rails adds bottom padding for it on iPhone and top padding on iPad (`native_main_class`); the app tells Rails it is on an iPad through the user agent prefix, because an iPad web view otherwise looks like a Mac.

### Building and running on Linux with simbox

[simbox](https://github.com/anshpay/simbox) runs Apple's own simulators on Linux. You supply `Xcode.xip` yourself
(Apple ID download; Apple's licence ties Xcode and macOS to Apple hardware, which is your responsibility). After
`simbox native setup-xcode`, `simbox native runtime fetch` and `simbox dev setup all` (see its README):

```sh
bin/dev                                           # repository root
simbox dev build native/ios                       # native/ios/xtool/Einbuergerungstest.app
simbox native boot iphone18                       # first boot takes a few minutes
simbox native install iphone18 native/ios/xtool/Einbuergerungstest.app
simbox native launch iphone18 org.example.einbuergerungstest   # the first launch can take a minute
simbox native screenshot iphone18 --out shot.png
```

On Fedora 45 `simbox dev setup` failed building xtool, because Swift Build runs `/usr/sbin/ld -version_details` (macOS
only). Building xtool by hand with `swift build -c release --build-system native -Xswiftc -use-ld=lld` worked around
it; that flag must not be used for the app itself.

### What has been checked

iPhone 18 Pro simulator (iOS 27.2): launch, the three tabs, catalogue, opening a question, checking an answer
("Richtig!"), Weiter twice (titles Frage 2 and Frage 3) and Back to the catalogue; dark mode (also switched while the
app is open) and landscape (iPhone landscape is enabled in `Info.plist`, xtool's default is portrait only). iPad Pro 11
simulator (`simbox native create ipad11 --preset ipad-pro-11`): home, catalogue with the topic sidebar, a question in
dark mode, and landscape. Dark mode is switched with `simbox turbo env <device> --appearance dark`.

Not checked: a physical device, split view/Stage Manager, and the app icon (there is none yet). iOS has no
dual-screen layout (that CSS is Chromium-only).
