# OneFlock Android · Offline staff and registration

Use Flutter 3.50.4 with Dart 3.14.4, JDK 21 or the Android Studio JBR, Android SDK Platforms 35 and 36 and NDK 28.2.13676358. The app opens an encrypted standalone workspace with DFCCI typography and navigation for narrow and wide layouts. On first launch, set up the church, campus and administrator. Save the one-time-shown recovery key before confirming setup. Staff can unlock, manage registrar access, search or register profiles, and issue or replace a QR. Service scheduling and attendance recording follow in later phases.

From this directory:

```sh
flutter doctor -v
flutter pub get --enforce-lockfile
dart run build_runner build
flutter analyze
flutter test
python3 tool/check_crash_recovery.py
flutter build apk --debug --target-platform android-arm64
```

The app bundles TrueType versions of Bricolage Grotesque and Instrument Serif under the SIL Open Font License 1.1. Their notices are in the asset directory.

The debug build path is `build/app/outputs/flutter-apk/app-debug.apk`. The ARM64 target is used for Apple Silicon Android emulators and compatible phones. For other architectures select a matching Flutter Android target and verify the artifact separately.

To exercise storage on a disposable emulator, enable airplane mode and run `flutter test integration_test/offline_foundation_test.dart -d emulator-5554`, using the ID from `flutter devices` if different. Use a fresh disposable installation with airplane mode on and Wi-Fi off. That test creates synthetic profiles, verifies the lock and exercises the bundled QR decoder using a generated image. A storage error keeps the existing database available for inspection and offers a retry.

## Updating a Phase 03 debug installation

Install the Phase 04 APK as an update using the same signing identity. Schema 3 migrates the encrypted file in place. Keep the installation intact to preserve its local key. Use the new app for recovery of an upgraded store. Test with synthetic records while the church’s operating decisions remain pending.

## Private Android face attendance rehearsal

Build the isolated probe first with the previously reviewed local candidate models. Point `ONEFLOCK_PRIVATE_REHEARSAL_BUNDLE` at the verified probe output directory, then build from this directory.

```sh
ONEFLOCK_PRIVATE_REHEARSAL_BUNDLE=/path/to/verified/probe-output \
  flutter build apk --debug --target-platform android-arm64 \
  --dart-define=ONEFLOCK_PRIVATE_REHEARSAL=true
```

The private package can coexist with the standard OneFlock app. Set up a synthetic church and sign in. On **Today**, tap **Open private face attendance rehearsal**. The same action appears in a People profile. The native camera screen uses a temporary reference and a synthetic demo service. It asks the tester to simulate an accept or reject after a real local comparison. Returning to the staff workspace may require signing in again. The demo receipt remains in memory and never becomes a church attendance record.

For open-source camera qualification, use the same build command with a verified open-model bundle as `ONEFLOCK_PRIVATE_REHEARSAL_BUNDLE`. The bundle root contains `runtime.aar`, `litert.aar` and `litert-api.aar`. Its `assets` directory contains `auraface.onnx`, `liveness.tflite`, `face_detection_yunet_2023mar.onnx` and the applicable notices. See the [evaluation checklist](../../docs/phase05-evaluation-checklist.md) for the pinned artifacts and case protocol.

On **Today**, select **Open private face evaluation**, enroll a temporary reference, choose the comparison case and tap **Measure comparison**. The open-model build displays the raw similarity and spoof score inside the secure session. The reference expires after ten minutes and clears when the operator cancels or leaves.
