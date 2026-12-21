# Native apps (Hotwire Native)

Thin Android and iOS shells around the Rails app, built with [Hotwire Native](https://native.hotwired.dev). They show
the same server-rendered pages in a WebView with native navigation (back gesture, tab bar, pull to refresh). There is
no question data or logic in the apps: the web app stays the single source of truth.

| Folder | Platform | Library |
| --- | --- | --- |
| `android/` | Android 9+ (minSdk 28), Kotlin | `dev.hotwire:core` and `navigation-fragments` 1.4.1 |
| `ios/` | iOS (Swift package) | `hotwire-native-ios` 1.3.1 |

Behavior is driven by the **path configuration** the Rails app serves at `/configurations/android_v1.json` and
`/configurations/ios_v1.json` (source: `public/configurations/`). The Android build bundles a copy of it at build time,
so there is one file to edit. Rails detects the apps through their user agent (`hotwire_native_app?`) and leaves out the
web header and footer, since the apps have their own bar and tabs.

The Android application id is `dev.tiago_araujo.einbuergerungstest`. It is permanent: never change it once an
app is published. The iOS bundle id is the same and just as permanent (`native/ios/xtool.yml`).

## Languages

The pages come in the device's language (the apps send it with every request), English (US) otherwise. The tab titles
come from `config/locales/` (key `native`), written only there: the Android build reads them with a Gradle task, and
for iOS `bin/native-strings` generates `TabTitles.swift` and `Info.generated.plist` (both git-ignored). Run it before
building the iOS app; `build-release` and `build-ipa` do it themselves. The app's name stays "Einbürgerungstest" everywhere. The
language picker is in the web header, which the apps hide, so inside them the device setting decides.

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
(platform 35, build-tools 36.0.0, platform-tools; the emulator and a system image to run it).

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
4. Commit, tag `v<versionName>`, push, and create a **draft** GitHub release with the APK and its SHA-256. Releases are
   immutable: publish only when every file is attached (the IPA too, see below), nothing can be added afterwards.
5. F-Droid builds from the tag using its metadata file in `fdroiddata` (`subdir: native/android`,
   `gradleprops: hotwire.baseUrl=https://your.host`). Store texts and screenshots live in `fastlane/metadata/android/`.

### What has been checked on the emulators

Phone (Pixel 8): tabs, catalog, opening a question, checking an answer, stepping with Weiter/Zurück. Tablet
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
(Apple ID download; Apple's license ties Xcode and macOS to Apple hardware, which is your responsibility). After
`simbox native setup-xcode`, `simbox native runtime fetch` and `simbox dev setup all` (see its README):

```sh
bin/dev                                           # repository root
bin/native-strings                                # iOS tab titles from config/locales
simbox dev build native/ios                       # native/ios/xtool/Einbuergerungstest.app
simbox native boot iphone18                       # first boot takes a few minutes
simbox native install iphone18 native/ios/xtool/Einbuergerungstest.app
simbox native launch iphone18 dev.tiago_araujo.einbuergerungstest   # the first launch can take a minute
simbox native screenshot iphone18 --out shot.png
```

On Fedora 45 `simbox dev setup` failed building xtool, because Swift Build runs `/usr/sbin/ld -version_details` (macOS
only). Building xtool by hand with `swift build -c release --build-system native -Xswiftc -use-ld=lld` worked around
it; that flag must not be used for the app itself.

### Releasing the iOS app (free, AltStore / SideStore)

Apple's App Store and TestFlight need a paid developer account, so iOS users sideload through
[AltStore](https://altstore.io) or [SideStore](https://sidestore.io): they add the source
`native/ios/altstore/source.json` (raw GitHub URL, see the root README) and their app re-signs the app with their own free
Apple ID. So the IPA we publish is **unsigned** and the source lists the app's permissions (none).

1. Bump `CFBundleShortVersionString` (same as the Android `versionName`) and `CFBundleVersion` (same as `versionCode`) in `ios/Info.plist`. The bundle id in `ios/xtool.yml` is
   permanent.
2. `native/ios/bin/build-ipa https://your.host` (loads xtool and Swift through `simbox dev env`; the address is a build
   input, never committed). It builds a release IPA for a real device and checks it: bundle id, version, https address,
   arm64, unsigned, icons present. Result: `native/ios/dist/einbuergerungstest-<version>.ipa` and `.sha256`.
3. `native/ios/bin/update-source native/ios/dist/einbuergerungstest-<version>.ipa` adds the version (newest first) to
   `ios/altstore/source.json`. Commit, push, then tag `v<version>`: one release per version carries both the signed APK (F-Droid follows
   these tags) and the IPA with their `.sha256` files and `source.json`, attached to the draft before it is published. Both apps use the same version number.
4. Check without logging in that the source file and the IPA URL both answer 200.

Screenshots for the listing are in `ios/altstore/screenshots/` (simulator, against the live site). Icons are generated
from `public/icon.png` by `bin/make-icons`.

### What has been checked

iPhone 18 Pro simulator (iOS 27.2): launch, the three tabs, catalog, opening a question, checking an answer
("Richtig!"), Weiter twice (titles Frage 2 and Frage 3) and Back to the catalog; dark mode (also switched while the
app is open) and landscape (iPhone landscape is enabled in `Info.plist`, xtool's default is portrait only). iPad Pro 11
simulator (`simbox native create ipad11 --preset ipad-pro-11`): home, catalog with the topic sidebar, a question in
dark mode, and landscape. Dark mode is switched with `simbox turbo env <device> --appearance dark`.

With the translated interface: Android emulator (tab titles and pages in Japanese, French and Arabic, dark mode) and
iPhone 18 Pro simulator (English, Japanese and Arabic, with the Arabic tab bar mirrored; light and dark).

Known on the simulator: a page first opens with its top under the navigation bar. Not yet checked on a real iPhone.

Not checked: a physical device (so also installing through AltStore/SideStore and the 7-day refresh), and split
view/Stage Manager. The app icon (loose PNGs, `bin/make-icons`) was checked on the simulator home screen. iOS has no
dual-screen layout (that CSS is Chromium-only).
