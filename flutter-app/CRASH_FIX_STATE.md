# Store Car crash-fix state (2026-12-28)

## User report
- After installing the APK on the phone and opening it, the app exits immediately.

## Repo / branches
- Repo: https://github.com/akarsale0-droid/AutoCar
- Branch: main
- Before crash work, HEAD/origin/main: 5eddcab "Use setup-android v4 and pass Supabase defines in CI build".
- Working tree was clean before the packaging edit described below.

## Current code facts verified
- Flutter app path: /home/ubuntu/automarket/flutter-app
- Package: com.automarket.app
- pubspec version: 1.0.0+1
- Split APK versionCodes from Flutter ABI offsets: arm64-v8a 2001, universal 1, x86_64 4001. This is expected, not by itself a bug.
- MainActivity is the stock FlutterActivity.
- GeneratedPluginRegistrant registers: app_links, audioplayers, flutter_plugin_android_lifecycle, image_picker, jni, jni_flutter, shared_preferences, sqflite, url_launcher.
- DEX check of the previous local APK found original plugin class names present (not R8-renamed away), including AudioplayersPlugin, AppLinksPlugin, SharedPreferencesPlugin, SqflitePlugin, ImagePickerPlugin, UrlLauncherPlugin, JniFlutterPlugin.
- main() already wraps initBackend() in try/catch and installs ErrorWidget/platformDispatcher handlers; Supabase init failure should fall back instead of instantly exiting.
- AppConfig reads SUPABASE_URL / SUPABASE_ANON_KEY via String.fromEnvironment; empty values mean demo mode.
- Supabase project URL: https://nobivjbyvpzukwcdsbub.supabase.co
- Do NOT print the publishable key. It was extracted from the previous APK only for rebuilds; length was 46 chars.

## APKs inspected
- Previous delivered local APK: dist-apk/storecar-v1.0.0-arm64-v8a.apk
  - SHA-256: 8d5c84b1673f008856a88128193a9f4fb6c0fed9c2a75a34d70f47ae2a6a6d60
  - arm64-v8a only; libapp.so ELF machine 183; dedup_instructions present; Supabase URL present; key present; APK v2 signature verified.
- Clean rebuild before packaging change: build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
  - SHA-256: ff9a9eb7ee2d644eb87814ecd989c92b6a0712af053fc170eb9b60bc961738e7
  - SnapshotBuildId context included: release no-code_comments no-dwarf_stack_traces_mode dedup_instructions no-tsan no-msan no-shared_data arm64 linux no-compressed-pointers
  - no-dedup_instructions count in libapp.so was 0.
- All local APKs share signer SHA-256: f47cdaf7a1d8106b3595200e31bd0f59b9f6704b2e9b963133bf4328767fc54a
- Keystore alias: upload. Owner: CN=Auto Market, OU=Mobile, O=Auto Market, L=Riyadh, ST=Riyadh, C=SA.
- Previous local APK badging: targetSdk 36, compileSdk 36, minSdk 24, label متجر السيارات.
- Previous local APK merged manifest had android:extractNativeLibs="false".

## Important known risk: dedup flag in CI
- Local project README (flutter-app/README.md) states the build host Flutter snapshot defaults to no-dedup_instructions and the release engine kills the app instantly with: Flag dedup_instructions is false in snapshot...
- Mandatory local build flag: --extra-gen-snapshot-options=--dedup_instructions
- The GitHub workflow .github/workflows/build-apk-release.yml historically did NOT pass dedup_instructions. It builds --obfuscate --split-per-abi --target-platform android-arm64,android-x64 and now passes Supabase dart-defines from secrets.
- This must be fixed in CI regardless of which APK the user installed.

## GitHub Actions state
- Workflow runs for Build Android Release APK all failed before artifact upload was possible; latest checked runs:
  - 52271044819 failure (build succeeded, artifact upload failed: quota)
  - 52268405016 failure (build succeeded, artifact upload failed: quota)
  - 52268295168 failure (bad action name android/setup-android)
  - 52267962058 failure (android-actions/setup-android@v3 tools package failure)
- Flutter Tests and Web Tests on latest code passed in runs 52268402661 and 52268402791.
- Artifact quota problem was account-wide, not AutoCar-specific. AutoCar had 0 artifacts.
- At user instruction, deleted 12 oldest artifacts from akarsale0-droid/restaurant-flutter-supabase only, freeing 1,309,012,824 bytes. Kept newest two artifacts: 16159051685 and 16165898117 (2026-12-08). Remaining in that repo: 2 artifacts, 234,561,731 bytes.
- Other repos observed before deletion: akare-flutter 30 artifacts / 901,837,314 bytes; store-tarmanini-android 6 artifacts / 468,762,371 bytes; tabeebak 0.
- GitHub said artifact usage is recalculated every 6-12 hours, so upload may still fail immediately after deletion.

## Packaging change just made (local, not yet built/committed when this note was written)
File: flutter-app/android/app/build.gradle.kts
- Added packaging { jniLibs.useLegacyPackaging = true } and kept abiFilters arm64-v8a + x86_64.
- Rationale: extract native libs on install instead of extractNativeLibs=false compressed loading, removing a device/installer compatibility failure mode that can kill Flutter at launch before Dart code runs.

## Next steps
1. Build arm64 release with dedup flag + Supabase defines; verify extractNativeLibs=true in packaged manifest/aapt, ELF machine 183, SnapshotBuildId contains dedup_instructions (not no-dedup_instructions), signature v2, assets drift.wav + SVGs present.
2. Run flutter analyze + flutter test.
3. Fix GitHub workflow to pass --extra-gen-snapshot-options=--dedup_instructions (and consider verifying SnapshotBuildId in CI). Commit/push all crash-fix changes.
4. Copy verified APK to dist-apk/storecar-v1.0.0-arm64-v8a.apk, update SHA256SUMS.txt, deliver with install instruction: uninstall old app first if signature/version conflicts occur, then install this exact file; report phone model/Android version if still exits.
5. If still exits on device, next evidence needed: Logcat/tombstone or a diagnostic build with R8 disabled; do not claim fixed without device evidence.
