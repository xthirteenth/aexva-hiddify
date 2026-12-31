# AEXVA cross-platform test releases

GitHub Actions → AEXVA cross-platform test builds → Artifacts.
The four platform builds use the pinned hiddify-core submodule and the AEXVA Mieru
patch. AEXVA_PATCHED_CORE=true is set only for builds using these prepared cores.
Each CI run shares one build number; the marketing version remains in pubspec.yaml.

- Android: universal release APK, test signing (debug fallback without a release key).
  Test APKs from different runners may require uninstalling the previous build.
- iOS: unsigned IPA with embedded extensions; requires compatible signing and
  provisioning for the app and VPN extension. No Apple developer credentials in CI.
- macOS: ad-hoc signed DMG, existing privileged tunnel service, not notarized.
  The internal Hiddify.app name is retained for native service compatibility.
- Windows x64: ZIP with complete executable and runtime dependencies. Extract all
  files before running Hiddify.exe. Not a signed installer.

Local macOS (Xcode with iOS platform, Flutter and Go matching CI, CocoaPods):

    make aexva-ios-prepare
    flutter build ios --release --no-codesign --dart-define=AEXVA_PATCHED_CORE=true
    bash scripts/package-aexva-ios.sh

    make aexva-macos-prepare
    XCODE_XCCONFIG_FILE="$PWD/macos/Runner/Configs/Unsigned.xcconfig" flutter build macos --release --dart-define=AEXVA_PATCHED_CORE=true
    bash scripts/package-aexva-macos.sh

For Android on Linux/macOS, install JDK 21, SDK 36 and NDK 28.2.13676358,
then run make aexva-android-prepare and flutter build apk --release
--dart-define=AEXVA_PATCHED_CORE=true (one command).
Windows core is cross-built on Linux with MinGW; copy its bin outputs to
hiddify-core/bin on the Windows build machine, run make common-prepare,
then flutter build windows --release --dart-define=AEXVA_PATCHED_CORE=true.

Test import, connect and disconnect for VLESS, Mieru and NaiveProxy on each
platform before distributing a production release.
