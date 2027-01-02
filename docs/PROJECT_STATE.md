# OneFlock · Standalone attendance development

The requester authorized development and asked to include face enrollment and face check-in. Implemented an Android-first standalone attendance increment using the existing workspace, staff sessions, profiles, QR scanner and encrypted storage. Phase 06 operational enrollment is blocked. Phase 07 review is pending.

- Services lets administrators create one-time worship occurrences in the installation time zone and lets staff open and close check-in. Administrators can cancel an occurrence and view its recorded count. Today requires explicit service selection and separate confirmation for staffed search or supervised QR. The repository enforces scope, active status, the opening and closing times, QR validity, canonical uniqueness and atomic audit. The default window uses the scheduled start and end. See [ADR-0007](decisions/ADR-0007-local-attendance.md) for authority, compatibility and recovery assumptions.
- People shows face enrollment as unavailable and retains decline and withdrawal. Today shows face check-in as unavailable. The repository rejects the face method. Approved adult opt-in enrollment and intentional 1:1 verification through the same attendance flow remain in scope. Phase 05 evidence does not establish production model rights, liveness or accuracy. Named-device evidence, an accepted standalone gate, church decision D08 and individual opt-in remain required.
- Changed the attendance feature, access route and shared error formatting, People scanner and enrollment availability, Drift schema and generated bindings, the attendance repository test, approval record and this ADR. No Git directory was present.
- Ran `dart run build_runner build`, `dart format lib`, `dart format test/local_attendance_test.dart`, `flutter analyze`, `flutter test --reporter expanded` and the focused attendance test. Analysis passed and the full suite passed 14 tests. The attendance test covers stale QR, explicit repository confirmation, paired QR/manual writes, scoped service selection, opening and closing boundaries, late cross-midnight attendance on the original service date, face rejection, lock, audit count and audit-induced rollback. This is partial evidence for T06 and T09–T13. Existing encrypted upgrade tests from schema 1 and 2 passed in the full suite. Physical schema 3 upgrade and crash/restart of this attendance path remain unverified.
- Built with `flutter build apk --debug --target-platform android-arm64`. `apksigner verify` passed for the [debug APK](../apps/mobile/build/app/outputs/flutter-apk/app-debug.apk). SHA-256 is `adc2f444e83d3219ab364fb194258e77000adf983843258b256609c81109575c`. Physical install, live QR camera, accessibility and complete offline rehearsal were skipped for this increment.
- Remaining standalone work includes recurring services, clock anomaly handling, corrections, scoped history, kiosk, export and recovery. Next work covers recurrence, corrections and physical Android rehearsal with synthetic profiles, followed by human review. Model provenance and an approved liveness and accuracy protocol remain the next independent biometric dependencies.

## Private Android face attendance rehearsal

The requester asked to build the one-person workflow. The isolated Phase 05 app now accepts explicit adult consent, enrolls a temporary in-memory reference and computes a fresh 1:1 comparison using the existing camera and candidate models. After a finite comparison and an available liveness model output, the tester can choose a simulated accept or reject. Accept records one synthetic attendance in memory for Demo Attendee at Demo Worship Service. Rejection prevents that attempt from recording. Canceling or backgrounding clears the session and synthetic receipt. No production membership or attendance data is involved.

- Changed the isolated probe launcher, face session, synthetic receipt state and its JVM regression test. No application schema or contract change.
- Compiled and ran `PrivateAttendanceRehearsalTest` with `javac --release 17` and `java -cp`. It passed unavailable/non-finite comparison, rejection, successful simulated attendance, duplicate confirmation and reset checks.
- Ran `bash tools/phase05/android/build-probe.sh` with a temporary output directory, the existing ONNX virtual environment and previously reviewed local candidate weights. Build and `apksigner verify` passed. The APK requests CAMERA only. SHA-256 is `e82acd01b8fe9127bdfbb82ef3f59fdbfda4ea53a42b58c0b7b223f523da6b14`. On request, installed this exact APK on the connected Z2577 with `adb -d install -r`. `adb -d shell am start -W -n com.omnexa.oneflock.phase05android/.ProbeActivity` reported a successful cold launch, and `adb -d shell pidof com.omnexa.oneflock.phase05android` confirmed the process. Physical camera rehearsal remains pending.
- T25–T31 remain open for a physical rehearsal and independent biometric evidence. Simulated acceptance is a test action with no score threshold or liveness verdict. Model rights and D08 remain open. Next task is run the [private rehearsal](phase05-evaluation-checklist.md) on the Android phone under the previously scoped single-participant conditions.

## Integrated OneFlock private Android rehearsal

The requester asked to move the rehearsal into OneFlock. Added authenticated entry points under Today and People. Both open the same existing secure native camera screen inside an opt-in debug build with Android package `com.omnexa.oneflock.rehearsal`. The separate package requires synthetic first-use setup and has its own local storage. The screen receives no staff session, person or service ID and returns no attendance result. Normal app lifecycle locking still applies. Church face attendance remains disabled.

- Changed the Flutter entry buttons and method channel, the Android activity bridge and conditional Gradle build, the private manifest and build notes. No database or attendance contract change.
- Ran `dart format`, `flutter analyze` and `flutter test --reporter expanded`. Analysis passed and all 14 tests passed. Built both the private and standard arm64 debug APKs with `flutter build apk` using the options in the mobile README. `apksigner verify`, `aapt dump badging`, manifest inspection and ZIP inspection verified the separate private app ID, non-exported camera activity, and packaged native runtime and candidate models. Packaged model hashes matched the reviewed probe artifacts. The standard APK retained its app ID and excluded the rehearsal activity, candidate weights and runtime.
- [Integrated private rehearsal APK](../apps/mobile/build/private-rehearsal/oneflock-private-rehearsal.apk), SHA-256 `eb198e2d7ec8f30e3b8a79f3a159fe1279e460b9ad3f634f74852559a3fd8107`. On request, verified the APK checksum and installed on the connected Z2577 with `adb -d install -r`. `adb -d shell am start -W -n com.omnexa.oneflock.rehearsal/com.omnexa.oneflock.MainActivity` reported a successful cold launch, and `adb -d shell pidof com.omnexa.oneflock.rehearsal` confirmed the running process. Next task is the participant-operated physical camera rehearsal from the Today screen after synthetic setup. T25–T31 and D08 still require operational evidence and review.

## Release candidate follow-up

Reviewed the public notices and exact-checkpoint issue for YuNet, SFace and anti-spoof-mn3. SFace checkpoint provenance and downstream liveness checkpoint rights remain open. Documented an offline Android SDK candidate and a qualification run sheet for genuine, wrong-person, print, screen replay and fallback in the [evaluation checklist](phase05-evaluation-checklist.md). No app code or schema changed. Ran `adb devices -l`; no device was listed. Source inspection confirmed that the existing probe checks only liveness output finiteness, so it cannot supply genuine acceptance or spoof rejection results even if the phone reconnects. Physical qualification was skipped. The next dependency is approved access to a suitable evaluation SDK or rights clearance for the existing candidates, followed by a participant-operated run on the Z2577. T25–T31 and D08 remain open.

## Open-source candidate qualification

The requester selected the open-source path. Pinned AuraFace-v1 recognition and Faceplugin MobileNetV2 liveness evaluation candidates in the [evaluation checklist](phase05-evaluation-checklist.md). Used public publisher metadata and notices, `curl`, `shasum -a 256`, `file`, host ONNX Runtime blank input and `adb devices -l`. AuraFace matched the published digest and returned 512 finite features on a blank tensor. Faceplugin weights downloaded as HDF5 and were fingerprinted. No liveness inference or model conversion was run. No Android device was listed. No app or schema changes. Next is liveness conversion and reference parity, target Android checks and provenance review before T25–T31 or D08 can pass.

## Open-source liveness conversion

Added `tools/phase05/convert_liveness.py` to check pinned source and weight hashes, convert the candidate and verify host parity before writing an artifact. Installed the pinned TensorFlow, OpenCV and LiteRT versions in a temporary Python 3.12 environment using uv. Ran the converter with `sandbox-exec` denying network access. All 17 synthetic fixtures passed, with maximum absolute output difference 0.000029504299. The generated LiteRT model stays in temporary storage. No candidate weights were committed or added to an APK.

The Z2577 reconnected during the turn. Compiled `tools/phase05/tests/OpenModelSmoke.java` with `javac --release 17` and `d8 --min-api 33`, including ONNX Runtime Android 1.32.0 and LiteRT Android 1.4.2 with its separate API AAR. Used `adb -d push` and `adb -d shell app_process` to run both exact artifacts with synthetic blank input. AuraFace produced 512 finite features. Liveness produced 0.9347603 on Android and 0.9347602725 on the host. Removed the temporary device payload on exit. Camera capture, performance measurements and real liveness and identity decisions were outside the runtime smoke check. No live face attendance code or schema changed. Gate status remains T25–T31 and D08 open. Next task is camera integration and qualification using the [run sheet](phase05-evaluation-checklist.md).

## Open-source private camera integration

The private OneFlock build now uses YuNet, AuraFace and converted Faceplugin for deliberate camera comparisons. The operator can tag genuine, wrong-person, print and replay attempts. The secure screen shows actual exploratory similarity and spoof scores. It retains only an in-memory reference for repeat comparisons, clears it on leaving or cancellation, and expires it after ten minutes. The measurement screen has no attendance write. Android resizing and alignment parity with the model references, measured participant outcomes and operating thresholds remain open.

Changed the private build source sets and Android route, native camera evaluation, private button label and test instructions. No attendance schema or contract changed. Ran `flutter build apk --debug --target-platform android-arm64 --dart-define=ONEFLOCK_PRIVATE_REHEARSAL=true` with the verified open bundle, `apksigner verify`, manifest inspection and packaged-model hash checks. All three asset hashes matched and the camera activity is non-exported. `flutter analyze` passed and `flutter test --reporter expanded` passed 14 tests. Installed the [private evaluation APK](../apps/mobile/build/open-face-evaluation/oneflock-open-face-evaluation.apk) on the Z2577 with `adb -d install -r`. `adb -d shell am start -W -n com.omnexa.oneflock.rehearsal/com.omnexa.oneflock.MainActivity` confirmed a successful cold launch. APK SHA-256 is `a8b96d03c9c89e64248f2c84986fe0b127cfc9be6d0a23035aae553138af60a7`.

The participant reported running the camera evaluation. Scoped `adb logcat` showed no matching crash or camera errors. `adb shell dumpsys activity activities` confirmed the private measurement screen was foregrounded, and `adb shell dumpsys media.camera` showed five balanced front-camera connections and disconnections for the private app. The app keeps measurements on screen and does not log them. The device logs therefore establish camera activity and release, with case outcomes and accuracy still unverified. T25–T31 and D08 remain open.

## First camera evaluation findings

The participant clarified that the case labeled “Wrong person” was another capture of the enrolled face. There is no wrong-person result, so identity separation remains untested. Assuming the print case used a photograph, it had a lower spoof score than the genuine captures. The screen replay produced a higher spoof score. No individual scores are retained. Real attendance remains gated.

Audited the publisher preprocessing order and changed the private Faceplugin input to normalize RGB in floating point before bilinear resizing. Added `FacepluginInput.java` and updated `OpenFaceSessionActivity.java`. Compiled the input transform and temporary fixture harness using `javac --release 17`. Compared six seeded synthetic images with OpenCV 4.12.0.88 using `numpy.testing.assert_allclose` with 0.000001 absolute tolerance. All passed with maximum error 0.0000001193. Built the arm64 private evaluation APK and verified its signature. [Updated APK](../apps/mobile/build/open-face-preprocessing/oneflock-open-face-evaluation.apk), SHA-256 `6bd823af09a8d48326f0c00b822a55822fac054d80e095dfbd16ea801de1b1d6`. It was not installed or rerun with participants. The fix establishes input parity on synthetic cases only. Next are AuraFace alignment parity and a repeat device run with the corrected preprocessing. T25–T31 and D08 remain open.

## Follow-up participant comparison

The participant provided a real wrong-person attempt and renewed print and replay attempts alongside an earlier genuine result. Genuine ranked above all three on identity and below them on spoof score. Replay was closest. The earlier low-spoof print result remains an unresolved failure case. The four observations do not establish release accuracy or a threshold and individual scores were not recorded here. Used `adb devices -l`, `adb shell pm path` and device `sha256sum` to verify that the installed APK matched the original open-model evaluation build. On request, installed the revised preprocessing APK on the Z2577 with `adb -d install -r`. The device APK SHA-256 matched the local artifact and `adb -d shell am start -W` reported a successful cold launch. The revised camera flow awaits repeated within-version comparisons. T25–T31 and D08 remain open.

## Revised preprocessing participant run

Recorded the participant-reported directional findings in the evaluation checklist without individual scores. Genuine led on identity similarity. Wrong-person identity similarity was low while liveness resembled genuine use. Print produced a strong spoof signal. Screen replay produced a weaker spoof signal and lower identity similarity than genuine. No app code, artifact or device state changed in this review. This single reported set provides smoke evidence. T25–T31 and D08 remain open pending repeated and held-out trials, approved operating limits and human review.

## Second revised-build participant run

Updated the evaluation checklist with the qualitative second reported four-case set. Genuine led on similarity, the wrong person had low similarity and a low spoof score, and print and replay had stronger spoof signals. Replay response varied between the two revised-build sets. No raw scores were retained. No code, build or on-device checks were performed for this report. Next step is a predeclared calibration and held-out protocol with additional participating adults and repeat presentation conditions. T25–T31 and D08 remain open.

## Standalone attendance corrections

The requester asked to proceed with the real attendance app after exploratory face runs. Continued standalone implementation using QR and staffed manual attendance and added administrator-only service history and reversible counts. Reversal requires a reason, keeps the original write, records the actor and time, and writes its audit entry atomically. A repeated check-in cannot restore a reversed record. Live face writes remain disabled. The current runs are calibration evidence and do not establish held-out decision limits or D08 approval.

Changed the attendance UI and repository, Drift schema and generated bindings, attendance and storage regression tests, and [ADR-0008](decisions/ADR-0008-attendance-reversals.md). Ran `dart run build_runner build`, Dart formatting, `flutter analyze` and `flutter test --reporter expanded`. Analysis passed and all 15 tests passed. Tests cover correction reason, role restrictions, idempotence, independent service counts, audit, and encrypted schema 4 upgrade with an existing attendance record. Physical UI and upgrade were not exercised.

Built the standard [Android debug APK](../apps/mobile/build/standalone-attendance/oneflock-attendance.apk) with `flutter build apk --debug --target-platform android-arm64` and verified its signing with `apksigner verify`. SHA-256 is `73f882f6e5c4c23a19b56acb9c99cbb17a8866cbded8ce75f18baba0383964f9`. The requester then authorized installation. ADB confirmed the Z2577 had an earlier APK. `adb -d install -r` updated the standard package and its on-device SHA-256 matched the new build. `adb -d shell am start -W -n com.omnexa.oneflock/.MainActivity` confirmed a successful cold launch. The interrupted emulator rehearsal did not produce any functional results. T14, T18, T20 and T21 have partial automated evidence. Time corrections and administrative backfill remain pending. Next standalone task is physical rehearsal of the standard build and remaining service/reporting work. T25–T31 and D08 remain open.

## Open service check-in window fix

The requester reported a service marked open that refused attendance as outside its window. Existing behavior required both open status and current time within the scheduled start and end. Updated Today and Services to show the active window in the service zone and explain whether check-in has not started or has ended. An administrator can explicitly start a new check-in window for 15, 30, 60 or 120 minutes without changing the scheduled worship time. This operation and its audit record are atomic. The schema 6 migration and authority assumptions are in [ADR-0009](decisions/ADR-0009-check-in-window.md).

Changed the attendance UI and repository, Drift schema and generated bindings, attendance and storage tests, and the ADR. Ran `adb devices -l` and `adb -d shell date` without reading the church data. Ran `dart run build_runner build`, Dart formatting, `flutter analyze` and `flutter test --reporter expanded`. Final analysis was clean and all 15 tests passed, including a new window after the scheduled end, exclusive closing, registrar denial, and encrypted upgrade preserving attendance. Built the [updated standard APK](../apps/mobile/build/check-in-window/oneflock-attendance.apk) with `flutter build apk --debug --target-platform android-arm64` and verified its signature. SHA-256 is `5c5a7de8cfe3e30778baa894d2259e7854c3f91c1d6bff96ec14b1463c545555`. The update was not installed or physically exercised. Next task is a device check-in rehearsal with the updated window. T10 has partial automated evidence and awaits device confirmation.

## DFCCI design alignment for Android attendance

The requester asked to follow the screens in `docs/design`. Updated the authenticated Today dashboard, service review, check-in choices, service window summary, workspace header, sign-in header and shared form styling using the design references. Reused the original door mark and sunrise scene from the offline walkthrough as packaged PNG assets. Today uses real installation and service data, grouped staff shortcuts and a separate welcome view. The QR path explains camera use before launching the scanner. Volunteer lookup and confirmation remain private. Wide layouts pair the staff panels and check-in actions; compact or enlarged layouts stack them. This increment uses the welcome design inside the authenticated staff workspace. Dedicated public kiosk, managed views and optional face capture from the main app are outside this increment. No schema or attendance authority change.

Ran formatting, `flutter analyze`, and `flutter test --reporter expanded` (17 passed), including new 390- and 1200-unit staff-to-welcome tests for QR explanation and volunteer lookup. Ran `flutter test integration_test/offline_foundation_test.dart -d emulator-5558 --reporter expanded --no-uninstall` on a disposable Android emulator with Wi-Fi and mobile data disabled. Both tests passed after the scheduling test was adjusted to wait for the enabled action. The flow covered setup, registration, staff lock, service scheduling, start-now check-in, the welcome screen, confirmed manual attendance and bundled QR decoding. Live camera scanning, physical layouts and assistive technology remain unverified.

Built and verified the [DFCCI Android debug APK](../apps/mobile/build/dfcci-design/oneflock-attendance.apk) with `flutter build apk --debug --target-platform android-arm64` and `apksigner verify`. SHA-256 is `815559a5a7bf22ef22734dcaef1e781370bd127afb6ed014bc06aa7825346bd1`. On request, installed the update on the physical Z2577 with `adb -d install -r`, verified the on-device APK checksum and confirmed a successful cold launch with `adb -d shell am start -W`. T06–T07, T10–T13 and T16–T17 have incremental evidence. Next task is physical UI review on the updated build.

## Dedicated standalone service kiosk

The requester asked for a kiosk rather than the staff-embedded welcome. Added **Start kiosk** to Today’s service review. Kiosk uses the DFCCI welcome design without staff navigation, requires deliberate QR confirmation, and returns neutral feedback. **Ask a volunteer** requests staff sign-in and opens private lookup for the same occurrence, then returns to the public kiosk while check-in remains open. **Staff sign-in** requires credentials to exit to staff tools. Backgrounding resets in-progress kiosk interaction. Details and timeout assumptions are in [ADR-0010](decisions/ADR-0010-standalone-kiosk.md). No schema change. Android device-level locking, physical QR scanning and operational D03 review remain pending.

Changed AccessGate and staff handoff, kiosk and attendance screens, shared design components, scoped QR repository access, repository and emulator tests, and the ADR. Ran Dart formatting, `flutter analyze`, and `flutter test --reporter expanded` with all 17 tests passing. The repository suite verifies revoked or reset kiosk use, stale cards, duplicate QR and staff history denial without a staff session. Ran `flutter test integration_test/offline_foundation_test.dart -d emulator-5558 --reporter expanded --no-uninstall` with Wi-Fi and mobile data disabled. Both tests passed, covering entry, hidden staff navigation, QR explanation and cancel, authenticated volunteer handoff, durable manual attendance, neutral return and synthetic QR decoding. T06–T07, T10–T13 and T15–T17 have partial evidence.

Built the [standalone kiosk debug APK](../apps/mobile/build/kiosk/oneflock-attendance.apk) with `flutter build apk --debug --target-platform android-arm64` and verified the signature with `apksigner verify`. SHA-256 is `ed3339f01408c6c5c998c7c468fbb9c65c3bab3897be28ba38b78d4c29dd3c40`. No installation on the phone was performed. Next task is a physical supervised QR and interruption rehearsal on the updated build.

## Kiosk member and visitor registration

The requester asked to add registration to the kiosk. Added **Register as a member or visitor**. It uses staff sign-in, the shared private registration form, the existing agreement and duplicate checks, and a neutral return to kiosk while the service remains open. If the window ends during registration, show the save result in staff mode. Registration creates a profile only. The kiosk never shows profile details. No schema or permission rule change.

Changed the kiosk, access handoff, AttendancePage, shared welcome component, People registration entry, widget and Android integration tests and [ADR-0010](decisions/ADR-0010-standalone-kiosk.md). Ran formatting, `flutter analyze`, `flutter test --reporter expanded` (17 passed), and reran the five workspace tests after adjusting the kiosk scroll layout (five passed). Ran `flutter test integration_test/offline_foundation_test.dart -d emulator-5558 --reporter expanded --no-uninstall` with Wi-Fi and mobile data disabled. Both final tests passed after fixing the initially unreachable staff sign-in locator. The integration test registers a synthetic member through the kiosk, verifies neutral return, and separately saves the member's manual check-in. This adds partial T04–T07 and T15–T17 evidence. Physical phone and D03 review remain pending.

Built and signature-verified the [kiosk registration APK](../apps/mobile/build/kiosk-registration/oneflock-attendance.apk) using the arm64 debug build. SHA-256 is `62c139eaf09e25340301aaf7f90677bc55f8f58baf93dce37fff9b5b9e63e36b`. No physical install was performed. Next task is on-phone review of registration and supervised check-in.

## Public kiosk startup and eight-character passphrases

The requester asked for an eight-character minimum and a kiosk visible without signing in. Shorter than eight is rejected for new or reset staff credentials. Existing credentials continue to work. After initial device setup OneFlock opens at the public welcome. A previously assigned in-window service resumes QR check-in without staff sign-in. An unassigned, expired or revoked kiosk opens standby. Staff still authenticate to assign a service, register a person, assist by name or enter tools. Schema 7 stores the one service assignment and grant revision, with no participant or capture data. Existing services and attendance are preserved by migration. D03 review of the shorter minimum and persistent kiosk remains pending.

Changed access and kiosk screens, attendance repository, Drift schema and generated bindings, tests and ADR-0006/ADR-0010. Ran Dart formatting, `dart run build_runner build`, `flutter analyze` and `flutter test --reporter expanded`. Analysis was clean and all 18 tests passed. Coverage includes rejecting seven-character staff credentials, accepting eight, restoring a scoped kiosk grant without a staff session, cold widget startup into the assigned kiosk, expiry and upgrade with encrypted attendance. The isolated Android integration command built and installed its test APK on emulator-5558 but stalled before test execution and was stopped. T02–T03, T06–T07, T10 and T15–T17 have host evidence. The next task is a physical startup and check-in rehearsal. Built and signature-verified the [public kiosk APK](../apps/mobile/build/public-kiosk/oneflock-attendance.apk). SHA-256 is `49447325fe65a2802aa1f91c476588f8d53e2284f456b72aa99740883573f065`. No physical phone installation was performed.

## Public registration and one-step kiosk opening

The requester removed the sign-in requirement for kiosk registration and asked to simplify check-in startup and make taps visibly responsive. Public registration now creates a minimal member or visitor profile on an open assigned kiosk. It requires agreement, suppresses directory and duplicate details, records an audit event and writes no attendance. Private lookup and profile edits still require staff sign-in. Opening check-in assigns and shows the kiosk in one action. Start-now defaults to 60 minutes, with an explicit duration chooser. An active service can return directly to the kiosk without replacing its window. Interactive controls use shared press and focus feedback, selection markers, and visible working or saving states. See [ADR-0010](decisions/ADR-0010-standalone-kiosk.md). No schema change. Live face capture remains gated.

Changed the kiosk, access handoff, attendance and profile repositories, staff and public screens, shared styles and tests. Ran Dart formatting, `flutter analyze`, and `flutter test --reporter expanded` with 18 tests passing. The focused workspace suite verified one-tap kiosk opening and public registration on 390- and 1200-unit layouts. Repository tests exercise two registrations without a staff session, duplicate privacy, agreement and no attendance side effect. Updated the Android integration flow but did not run it against this build. T04–T07, T10 and T15–T17 have incremental host evidence. D03 supervision and a physical check remain pending.

Built the [one-tap kiosk APK](../apps/mobile/build/one-tap-check-in/oneflock-attendance.apk) with `flutter build apk --debug --target-platform android-arm64` and `apksigner verify`. SHA-256 is `0fea08587f08cd40aa4e20ed2617921188c06a076d6783b15e34f9bc1c2e3f31`. No installation was performed. Next task is a physical review of kiosk opening, public registration, and QR check-in.

## OneFlock browser workspace

The requester authorized development of the online version. Added an independent Next.js workspace under `apps/web` using the approved mobile design assets and visual direction. This local vertical slice implements one administrator account, member and visitor registration, worship service scheduling and opening, deliberate manual attendance, effective totals and reversals. The build binds to loopback and uses its own SQLite review store. Unlike the proposed managed authority, the review store is single-installation and intended for synthetic records. No host deployment, Android pairing, offline synchronization, local data import, real records or biometrics were used. No mobile or managed protocol contract changed.

Ran `npm install`, `npm test` and `npm run build` under Node 26. The repository test passed, including persistence across reopen, authentication expiry, registration agreement, duplicate suppression, opening limits and reversal. A Chrome Playwright smoke test at a temporary loopback server exercised setup, profile registration, service opening, manual check-in, duplicate feedback, reversal, compact viewport and sign-out/in. An initial browser test revealed an ambiguous dropdown label. Added explicit accessible names and reran the full test successfully. The standalone review app is listening at `http://127.0.0.1:3040` with a fresh database. Commands and scope are in the [web README](../apps/web/README.md).

D09 and the managed contracts remain open. The next phase for a shared online release is the scoped managed backend and Android device pairing/sync in a review environment, followed by the import and hosting decisions.

## Browser kiosk

Added a public `/kiosk` route with the DFCCI welcome, QR confirmation, registration and staff sign-in for private lookup. Opening a service assigns it to the kiosk and opening kiosk from the workspace ends the browser's staff session. The review database stores one kiosk assignment and digests of replaceable web QR tokens. Public endpoints only expose the selected in-window service, confirmed QR attendance and profile creation. Registration writes no attendance.

Changed the public Next.js page, staff navigation and card issuance, styles, route handler, store, tests and README. Added QR generation and ZXing decoding. `npm test` passed two tests including assigned-service scope, expiry, stale cards and duplicate prevention. `npm run build` passed. Chrome testing with a synthetic webcam QR video verified public entry, auth handoff, card issuance, QR decode, confirmed attendance, repeated check-in, public registration and compact layout. A physical webcam was not used. Restarted the local review server and verified HTTP 200 at `http://127.0.0.1:3040/kiosk`. Hosting, Android QR interoperability and managed sync remain pending D09.

## Web kiosk lookup and register-and-check-in

The requester asked to remove staff sign-in from kiosk name search and display a QR card while automatically recording attendance on kiosk registration. **Find my name** now accepts an exact full name or person code, provides no directory or search results, and requires explicit confirmation for the displayed open service. Ambiguous names direct the visitor to use a code or ask for help. **Register and check in** requires explicit combined agreement and atomically stores a profile, its attendance and the digest of the new QR card. The receipt shows the downloadable card until the kiosk resets. Private staff directory registration still creates a profile independently. No app schema, existing service window or production deployment changed.

Updated the web kiosk, route handler, store, tests and README. Ran `npm test` (two tests passed) and `npm run build`. Chrome testing on temporary synthetic data verified no-login exact lookup and confirmation, registration with a QR receipt, replay deduplication, synthetic webcam scanning and authenticated staff exit. Restarted the local review server at port 3040 with the same account database and verified its public kiosk API. No real records were created in testing. Managed hosting and Android compatibility remain pending.

## DFCCI branding and name suggestions

The requester asked to remove the visible OneFlock wordmark and show name suggestions. Web and Android welcome and staff headers now show DFCCI alone, and the Android launcher label and browser title read DFCCI Attendance. The public web kiosk offers up to five masked name-prefix suggestions and still accepts an exact name or code. A short-lived service-bound selection reference is revalidated on confirmation. Staff-assisted Android search shows scoped name/code matches as the volunteer types and preserves explicit confirmation. Ambiguous or broad public queries use exact code entry. No schema, sync contract, service windows or data changed.

Updated the web kiosk, shared styles, route handler, store and tests, and the Android brand, staff search, app label and tests. `npm test` passed two tests, `npm run build` passed, and Chrome verified masked selection, confirmation, QR registration receipt and the compact kiosk flow with synthetic records. Restarted the local review server and confirmed its kiosk returns HTTP 200. Android formatting and analysis passed, the full suite passed 18 tests, and the updated focused workspace suite passed six tests including typing into staff search. Built and signature-verified the [DFCCI Android APK](../apps/mobile/build/dfcci-name-search/dfcci-attendance.apk), SHA-256 `6afdffc27c580cb2d0cbad8c81a000f95c1c4f6ac2f1f20a16f28ac2b0ceed91`, and verified its launcher label. No phone installation or device integration run was performed. T07 and T17 have incremental host evidence. Next task is phone review of the updated build.

## Private server deployment preparation

The requester identified an SSH server and suggested the administrator accounts. The saved SSH alias resolved to a different host, so subsequent checks targeted the supplied host and port directly. Verified its known host key and attempted noninteractive SSH with the default identities and the existing deployment identity. Both account names returned permission denied. No remote files, services or firewall settings changed.

Prepared the DFCCI private preview Dockerfile, build-context allowlist, loopback Compose configuration and server notes. Built and tested the Linux amd64 image with `docker build`, validated Compose, verified health and ran the synthetic Chrome kiosk workflow against a disposable container and volume. Removed the test container and volume. The [source bundle](../apps/web/.release/dfcci-attendance-preview.tar.gz) excludes the local database, build cache and credentials. SHA-256 is `81cea58d5220a1b58e706267fa6a0f751b19836b7e98596c6775d85e33ac9c78`. Deployment is blocked on accepted SSH access for one account. The private preview uses a fresh review volume and SSH forwarding. Public production hosting and real records remain subject to D09.

## Phase 05 feasibility archive

Phase 04 was accepted and the requester authorized Phase 05. The [feasibility record](phase05-feasibility.md) covers candidate provenance, preprocessing, runtime evidence and the device protocol. Added the isolated ONNX tensor probe in tools/phase05 and recorded the phase authorization. Application code and database schemas were unaffected.

Ran ADB device inventory, inspected upstream model notes, LFS metadata and OpenCV preprocessing, installed host probe packages in a temporary environment, and ran the probe with macOS network access denied. Compared outputs and verified invalid shape rejection. Device performance, model-specific inference, camera cleanup and liveness validation are pending. The requester asked to use an iPhone first. The feasibility plan now prioritizes iOS measurements and defers physical Android qualification. Xcode 26.6 is installed in Downloads. Its iOS SDK type-check passed. The physical iPhone running iOS 27.3.1 is now paired with Developer Mode enabled. CoreDevice reports developer services available under the installed toolchain. No valid code-signing identity was found, and app installation and testing remain pending. Model rights and D07 for real-person evaluation are outstanding. B01–B07 and T25–T31 remain gated. Live face verification remains disabled. Phase 06 awaits the Phase 05 gate.

**iPhone 12 update.** The iPhone 12 on iOS 18.7.8 is paired over USB and Developer Mode is enabled. A valid signing identity is available. The isolated signed probe is blocked by Xcode 26.6 reporting that the iOS 26.5 platform component is unavailable for both the physical and generic destinations. The SDK compiler check succeeded separately. On request, ran the Xcode component check and attempted the ARM64 iOS 26.5 platform download. Xcode selected an approximately 8.5 GB simulator asset and reported the download cancelled. The device support preparation command could not resolve the destination. No component installation was verified. The probe did not install.

**Android-first resumed.** The requester switched Phase 05 back to Android. ADB reported a connected physical Z2577 on Android 16 (API 36), arm64-v8a. The device inventory passed. Physical synthetic inference and camera denial, background release and reopen passed. The build used a separate APK with CAMERA permission only. No frames or face models were used. Artifact rights review, actual model and liveness testing, and the feasibility gate remain open. See the updated feasibility plan.

**Candidate weights and device evidence.** The requester approved the Phase 05 checks. Fetched pinned YuNet and SFace artifacts and notices, verified both SHA-256 values, and ran blank-input inference on the Mac and physical Android phone. Used the isolated debug APK with CAMERA permission only. The Android run passed 30 timed invocations per model after five warmups. Read the aggregate result using ADB run-as. Phone was locked, so timings are exploratory. No participant material was used. Licensing provenance, liveness, D07 evidence and live gates remain open. See the feasibility report and [evaluation checklist](phase05-evaluation-checklist.md).

**Liveness graph feasibility.** The requester reaffirmed approval. Checked upstream model and dataset terms, verified anti-spoof-mn3's published checksum, and ran synthetic input on the host and Z2577. Read 30 successful timed Android runs using ADB. The temporary APK had CAMERA permission only and created no capture session. Training-data terms, physical presentation-attack and genuine-user evaluation, and live use remain open. See the evaluation checklist.

**Single-participant scope.** The requester volunteered for a test-only session. Added scope, data handling and evidence limits to the evaluation checklist. Adult eligibility and documented D07 scope remain to be confirmed before capture. No participant images or templates were collected.

**Private one-person probe installed.** The requester confirmed adult eligibility and D07 approval for the specific session. Added an isolated, user-started Camera2 flow with in-memory YuNet, SFace and liveness candidate execution, protected display, cancellation and cleanup. Built and verified a CAMERA-only APK with Android tools, and installed it on the Z2577 using ADB. The device was locked at launch and then disconnected from ADB. No reference or comparison capture was observed. The [test steps](phase05-evaluation-checklist.md) are ready for the participant. Avoid recording scores or participant data in the project. This remains exploratory, with liveness and rollout unverified.

**Probe launcher fixed.** The first private-test APK could start over ADB but had no Home-screen launcher entry. Added the MAIN and LAUNCHER intent filter, rebuilt, installed on the physical Z2577 and verified launch resolution and successful startup with ADB. The camera was not triggered. The participant still needs to choose the private test and start each capture.

**Single-participant comparison completed.** The participant reported that the private Android probe computed a comparison from the two intentional captures. This is a participant-reported functional result on the Z2577. No photo, individual score or template was added to the workspace. There was no calibrated match decision. Liveness outcomes, independent accuracy data and release approval remain unverified.

## Phase 04 handoff archive

# OneFlock · Phase 04 handoff

**28 December 2026 · Offline setup, staff and registration verified on emulator**

The requester accepted Phase 03 and authorized Phase 04. Church decisions D01–D10 remain pending.

- The mobile workspace now provisions one church, campus, device and administrator offline. Staff can unlock or recover the administrator with a locally held recovery key. Administrators can grant and revoke registrar access. Protected operations recheck role, scope and session. The app locks on inactivity or when it moves to the background.
- Staff can register members or visitors by agreement, search by name or code, review similar names, edit or deactivate profiles, issue opaque QR tokens and record face decline or withdrawal. QR and name lookup identify profiles for staff. Attendance recording is a later phase. Face enrollment and camera-based face identification are disabled.
- [ADR-0006](decisions/ADR-0006-local-staff-and-qr.md) records the local verifier, recovery defaults, QR token format and schema version 3. The migration preserves earlier audit and outbox rows. [Build and update steps](../apps/mobile/README.md)
- Changed the Flutter access and people features, entry screen, routed workspace, typed database schema, audit repository, dependency lockfile, Android scanner permission and tests. UI uses bounded dialogs for registration and QR display.
- The earlier Android runs revealed a state refresh error when setup returned a future inside `setState`, then a dialog layout assertion when the profile picker requested intrinsic dimensions. Both paths were corrected. The integration test was extended to exercise an issued QR and the native barcode decoder while offline.

## Phase 04 evidence

- `flutter pub get --enforce-lockfile` resolved the locked dependencies. `dart run build_runner build` regenerated Drift. `dart format --output=none --set-exit-if-changed lib test integration_test tool` found no changes and `flutter analyze` reported no issues.
- `flutter test --reporter expanded` passed 13 tests. This includes throttling across access-service restarts, administrator recovery and key rotation, registrar denial and revocation, consent choices, duplicate code and name review, visitor conversion, QR rotation, cross-church denial, and encrypted migration from versions 1 and 2. `python3 tool/check_crash_recovery.py` passed.
- `flutter test integration_test/offline_foundation_test.dart -d emulator-5556 --reporter expanded --no-uninstall` passed two tests on a disposable Android API 37 emulator. Android reported no active default network. The tests exercised first-use setup, staff sign-in, visitor registration without contact, encrypted file inspection, lock and re-entry, recording a face decline, issuing a QR, and native decoding of a generated synthetic QR image. Live camera capture and physical devices were outside the test coverage.
- `flutter build apk --debug --target-platform android-arm64`, `apksigner verify` and `aapt dump badging` confirmed the [Phase 04 APK](../apps/mobile/build/phase04/oneflock-phase04-arm64-debug.apk), version 0.2.0+2. SHA-256 is `63bd9fea58671bf9317624ac422fda9344f94765883717891902597376614a14`. Installed this exact build over the test build, force-stopped it and used `uiautomator dump` to verify staff sign-in after an offline cold restart.
- **Review gate.** Phase 04 evidence covers T01–T07, T16, T20–T21 and related face preference cases at their current implementation scope. Camera permission on a physical device, inactivity timing under sustained use, assistive technology and church operating decisions remain open. The next phase is Phase 05 feasibility for on-device recognition. Any evaluation using real people needs D07.

## Phase 03 handoff archive

# OneFlock · Phase 03 handoff

**28 December 2026 · Android foundation verified on emulator · Ready for gate review**

The requester explicitly authorized Phase 03. The DFCCI design is the interface baseline. Live church decisions D01–D10 remain pending.

## Phase 03 delivery and evidence

- Added the [mobile foundation](../apps/mobile/README.md) with DFCCI typography and colors, responsive phone and tablet navigation, Riverpod dependency providers and local routing. The camera and verification adapters are disabled. Registration, services and check-in behavior are later phases.
- Added [ADR-0005](decisions/ADR-0005-android-persistence.md), the typed Drift audit and outbox schema, local repository interfaces, encrypted SQLite opening, Android secure storage, migration from a synthetic encrypted v1 fixture and Android backup exclusions. Outbox writes have no network dispatcher in this build.
- Installed Flutter 3.50.4 with Dart 3.14.4 in a dedicated local SDK folder. Used existing Android Studio and emulator, installed Android SDK Platform 36 and NDK 28.2.13676358, and verified Gradle 9.5.0 after a checksum-verified distribution download. The macOS host is Apple Silicon. No Git repository or remote exists here.
- Ran `dart run build_runner build`, `dart format --output=none --set-exit-if-changed lib test integration_test tool`, `flutter pub get --enforce-lockfile`, `flutter analyze` and `flutter test`. Generated schema bindings, verified the lockfile and formatting, and passed analysis and seven tests. The tests cover encrypted reopening, key failures, retained bytes, transactional rollback, encrypted migration, disabled adapters and navigation at phone and tablet widths. A first navigation test used the wrong viewport override and passed after setting the test view itself.
- Ran `python3 tool/check_crash_recovery.py`. A subprocess was killed with a SQLite write transaction still open. Reopening with the same encrypted backend retained the committed entry and omitted the uncommitted entry. This is host process-death evidence related to T13 and T20.
- Added the [CI workflow](../.github/workflows/mobile-foundation.yml) for code generation, formatting, analysis, tests and the crash probe. The equivalent checks ran locally. A hosted run requires publishing this workspace under an authorized repository.
- Ran `flutter build apk --debug --target-platform android-arm64` and verified the signature with `apksigner verify`. The initial attempt stopped when the Mac ran out of space. The resumed build succeeded. The [verified ARM64 debug APK](../apps/mobile/build/phase03/oneflock-phase03-arm64-debug.apk) has SHA-256 `2d5bbc627336dfcc59f361e13b25773f9827a28dddb8f7f3eca692a305e0d54c`.
- Installed on a disposable Android API 37 emulator image and disabled Wi-Fi and mobile data with airplane mode enabled. Used `adb shell am start -W`, `uiautomator dump`, and `adb exec-out run-as` to verify first launch, a second cold launch after force-stop, an encrypted database header, and startup at 1280 × 960 density 160. Used the phone image with a display override for tablet coverage. No physical devices were used. Replaced the bundled web fonts with licensed TrueType files after Android fell back to system fonts. Rebuilt, reran the smoke checks and visually confirmed the serif heading and tablet navigation.
- Ran `flutter test integration_test/offline_foundation_test.dart -d emulator-5556 --reporter expanded` with the emulator offline. The test saved a synthetic record, confirmed it was absent from raw file bytes, closed storage and verified the record through a fresh Android storage open. Device navigation showed encrypted storage ready. The first run passed with a Drift warning about two live connections in the test. Changed the test to close before reopening. The final run passed without that warning, and `flutter analyze` reported no issues.
- **Gate review.** The APK is an internal debug build. T13 and T20 have foundation evidence. Full attendance transactions, backup recovery, physical hardware, accessibility and church operating approval still have their own gates. Phase 04 is offline onboarding, staff authorization and member or visitor registration. Phase 04 has not started.

## Phase 02 handoff archive

**28 December 2026 · DFCCI interface revision ready for review · Stop before Phase 03**

The requester approved the Phase 01 handoff and ADR-0002 through ADR-0004 as design direction. This authorized the design artifacts below. [D01–D10](approvals.md) remain pending. No application implementation, live collection or biometric rollout is authorized.

## Face check-in preview · 28 December 2026

The requester approved the three-choice kiosk design. [Open the updated prototype](design/walkthrough.html) and choose **Face check-in**. It demonstrates selecting one member by sample code or QR and explicitly starting the comparison. The [two-choice pilot screen](design/kiosk.png) remains the operational default. Review shortcuts have no effect on live settings. D07–D09 remain pending. No real recognition or camera access was added.

**Files.** Updated the walkthrough, design system, screen map, review record, approvals and this handoff. Added face-kiosk.png, face-phone.png, face-portrait.png and face-start.png in docs/design. Refreshed the original kiosk, phone and portrait previews. The applicable cases are B01–B07 / T25–T31 and S06–S07, S15–S17 / T06–T07, T15–T17.

**Checks.** Ran `npm install --prefix . --no-audit --no-fund --ignore-scripts playwright-core axe-core` in an external temporary folder and `node review.cjs` against the local file. Confirmed 62 reachable screens, 255 internal links, 434 layout combinations without flagged overflow or small links, no automated axe violations at the desktop size, nine sample journeys with 63 transitions, zero HTTP requests and successful keyboard entry to the identity step. Inline `python3 -` checked anchor coverage, relative links and requirement mappings. The [review record](design/review.md) describes the limits. These checks validate the static design only. Human review, hardware testing and all live gates remain open. No contract, deployment, product code or data changes. No rollback required.

## DFCCI design revision · 28 December 2026

The requester selected the [DFCCI website](https://dfcci-church.com/) as the visual reference for Phase 02. The revised prototype uses the current cream, navy, sky, gold and red palette and the site’s two type families. The original doorway illustration and header symbol are proposed artwork. Church branding, accessibility, language and volunteer acceptance still require human review. The change affects presentation only. No contract or release scope changed.

Updated docs/design-system.md, docs/design/walkthrough.html, docs/design/screen-map.md, docs/design/review.md, the six existing screen captures and this handoff. Added a [phone welcome preview](design/phone.png). Coverage remains S01–S24, B01–B07 and M01–M09 with T01–T40 as mapped. Prototype checks do not establish product acceptance.

- Inspected the live homepage and its linked stylesheet with `curl -fsSL` in temporary storage. Reviewed the original blueprint and governance boundaries. The source blueprint remains unchanged.
- Ran `npm install --no-audit --no-fund --ignore-scripts @fontsource/instrument-serif @fontsource-variable/bricolage-grotesque` in the temporary validation folder. Verified the shipped OFL 1.1 notices. Embedded the unmodified Latin fonts and license texts for offline use. No application package files were added.
- Repeated the browser harness below against the revised screens. After correcting the gold frame and enlarged-text layout, all 406 geometry checks passed, the scan reported zero automated violations, 42 navigation steps completed and Chrome recorded no remote requests. Three embedded fonts loaded. Inline Python checks recalculated the color contrast values, validated all 121 local Markdown links and 235 prototype links, and confirmed 58 screens and 47 unique requirement mappings.
- Human assistive-technology, hardware and church reviews remain open. No Phase 03 work or application code is authorized.

## Phase 02 review package

- [Open the responsive walkthrough](design/walkthrough.html) locally and choose **Screen guide**. Review the kiosk, offline staff journeys, optional enrollment and managed examples using synthetic values.
- [Design system and content guide](design-system.md) gives research sources, design choices, colors, typography, layouts, accessibility and reusable controls.
- [Screen map](design/screen-map.md) covers all 62 screens, navigation and recovery states. Screenshots show the [phone](design/manual.png), [portrait kiosk](design/portrait.png), [landscape kiosk](design/kiosk.png), [staff workspace](design/staff.png), [private enrollment](design/optin.png) and [web report](design/admin.png).
- [Review evidence](design/review.md) records results and outstanding reviews. The documentation includes an updated test matrix, AGENTS.md, approval register, ADR statuses, architecture status, milestone plan, backlog and this handoff.

## Original Phase 02 verification and gate · 27 December 2026

- Rechecked the tree with `pwd`, `ls -la` and `git status --short --branch`. The folder still lacks Git metadata. Original blueprint preserved.
- Ran `npm install --prefix . --no-audit --no-fund --ignore-scripts playwright-core axe-core` in a temporary directory outside the workspace. Ran `node review.cjs` there by absolute path against the local prototype. The final run found 58 reachable screens, 235 links, zero flagged geometry issues across 406 configurations and zero automated axe violations at the tested desktop size. Six sample journeys completed 42 navigation steps.
- Inline `python3 -` checks verified contrast pairs, screen inventory, static file isolation, internal documentation links, table widths and traceability. The initial screen counter included four decorative SVG references. Restricting it to navigation links confirmed 235 links to 58 destinations. Across 23 authored Markdown files, 117 local links resolve and 41 tables have consistent column counts. All 47 requirements retain unique planned cases.
- **Open gate.** Interface decisions, accessibility and volunteer flow review await human acceptance. No production behavior was tested. The HTML uses navigation-only examples, including review shortcuts absent from a real kiosk. No application code or product dependencies were added. No data migration or rollback was needed. The risk register remains open.
- **Next decision.** Review Phase 02 and explicitly authorize Phase 03 before any application code. Phase 03 would require checking the Flutter and Android tools, storage feasibility and licenses identified in the [tooling assessment](tooling.md). No later phase started.

## Phase 01 review package

| New artifact | Decision or review task |
| --- | --- |
| [Architecture](architecture.md) | Review standalone and managed boundaries, module interfaces, transactions, device states and all seven gate walkthroughs. |
| [Logical data model](data-model.md) | Check keys, tenant-scoped references, indexes, corrections, deletion and migration rules. |
| [Security and privacy](security-privacy.md) | Review access, threats, key lifecycle, lost-device response and quarantine. |
| [Initial OpenAPI](../contracts/openapi.yaml) | Six proposed managed paths. No running server. |
| [Sync protocol](../contracts/sync-protocol.md) | Inspect authority cutover, atomic receipts, replays, stale grants, conflicts and remaining API work. |
| [Biometric engine](../contracts/biometric-engine.md) | Check intentional 1:1, withdrawal races, local-only data and immediate alternatives. |
| [Tooling assessment](tooling.md) | Review available tools, upstream sources and unverified compatibility or license claims. |
| [ADR-0002](decisions/ADR-0002-authority.md) | Accepted direction for authority transfer and deterministic occurrence identity |
| [ADR-0003](decisions/ADR-0003-storage-recovery.md) | Accepted direction for encrypted persistence and independent recovery custody |
| [ADR-0004](decisions/ADR-0004-face-gates.md) | Accepted direction for device-local verification and bounded authority |

**Updated governance files.** AGENTS.md, this state file, approvals.md, ADR-0001, requirements.md, backlog.md and milestone-plan.md reflect D00 and phase boundaries. The test matrix adds Phase 01 evidence requirements. The original blueprint is unchanged.

## Phase 01 evidence and limitations

- Rechecked the tree and Git status. No Git repository. Ran `sw_vers`, `uname -m`, `command -v` probes, `xcode-select -p`, `xcodebuild -version`, `/usr/libexec/java_home -V`, `node --version`, `npm --version`, `docker --version`, `docker compose version` and `python3 --version`. Exact results and gaps are in the tooling assessment. No changes to host tooling.
- Used a temporary Python virtual environment outside the workspace for documentation validation. `python -m openapi_spec_validator contracts/openapi.yaml` returned OK with validator 0.9.0. An inline `python -` check using openapi-schema-validator 0.9.0 accepted five synthetic operation bodies and rejected eight invalid variants, including missing face consent generation and unexpected template or score fields. Reproduced the UUID reference using Python's standard library. This is schema evidence only.
- An inline `python3 -` check of 20 authored Markdown files found 86 valid relative links, 31 consistent tables and zero unresolved register IDs. The original 47 requirements retain 47 unique case mappings. `shasum -a 256 OneFlock-Development-Blueprint.md` matched the Phase 00 digest.
- **Design gate.** The architecture documents expected decisions for a live service, airplane mode, simultaneous check-in, crash before commit, stale consent, device loss and restore. The requester accepted the design direction for Phase 02. No application, device, accuracy, cross-platform, recovery, integration, migration or security tests ran. No installed application dependencies, database changes or production operations. No rollback required for data. Revise or supersede draft documents before adoption.
- **Open dependencies.** Confirm encrypted native storage, recovery custody, clock policy, device support, license evidence and remaining managed interfaces at their respective gates. Toolchain gaps affect later builds. No biometric model selected. All risk entries remain open.

## Phase 00 planning baseline

1. **First service.** Use one supervised Android tablet for a single church and campus. Make QR and staffed manual check-in independently usable offline. Keep a phone as a separately tested alternative until pairing is available.
2. **Recovery.** Include an encrypted local backup and verified replacement restore before the first service. Reserve automated server backups for managed operation. See [ADR-0001](decisions/ADR-0001-release-scope.md).
3. **Face verification.** Keep it disabled by default. A private evaluation requires D07. Live use requires D08, accepted QR/manual results, measured evidence and each adult member's separate opt-in. D09 must address disconnected withdrawal risk before managed use.
4. **Open policy.** Review the [approval register](approvals.md) for service windows, staff grants, export scope, retention, accessibility, devices and operating limits. D00 is approved for planning. D01–D10 remain pending. Phase authorization conveys no permission to collect data.

## Phase 00 inventory

The initial folder contained only [OneFlock Development Blueprint 1.0](../OneFlock-Development-Blueprint.md). It was not a Git working tree. Preserved the root file and added a [relative link](OneFlock-Development-Blueprint.md) at the blueprint's requested docs path. Keep both paths together when moving this folder. No repository initialization, staging, commit or deployment occurred.

| New document | Review purpose |
| --- | --- |
| [AGENTS.md](../AGENTS.md) | Repository instructions, phase gates and handoff procedure |
| [Requirements](requirements.md) | Role boundaries, 47 numbered obligations and acceptance scenarios |
| [Test matrix](test-matrix.md) | T01–T47, planned layers, fixtures and evidence |
| [Approvals](approvals.md) | D00–D10, accountable reviewers, blocked actions and decision record |
| [Accepted planning decision](decisions/ADR-0001-release-scope.md) | Release sequencing and local recovery rationale |
| [Pilot plan](pilot-plan.md) | Rehearsal, reference ledger, scorecard, biometric evaluation, stop and expansion rules |
| [Supported devices](supported-devices.md) | Physical qualification proposal and separate platform gates |
| [Risk register](risk-register.md) | R01–R13, proposed owners, response and closure evidence |
| [Milestone plan](milestone-plan.md) | Phase dependencies, deferrals and review gates |
| [Backlog](backlog.md) | W01–W14 ordered by priority and dependencies |

## Acceptance coverage

| Source | Requirements | Evidence status |
| --- | --- | --- |
| §1.1 setup, registration, worship, staff and kiosk | S01–S11, S15–S17 | T01–T11 and T15–T17 designed |
| §1.1 durable attendance, history, export and recovery | S12–S14, S18–S24 | T12–T14 and T18–T24 designed |
| §§1.1–1.2 adult opt-in, alternatives, withdrawal and exclusions | S06–S07, B01–B07, F03 | T06–T07, T25–T31 and T43 designed |
| §§1.1–1.2 optional multi-device and later scope | M01–M09, F01–F02 | T32–T42 designed |
| §1.3 proposed choices | D00–D10 and device proposal | Planning scope approved. Operational decisions pending |
| §§2.1–2.3 execution, evidence and governance | G01–G04 | T44–T47 designed, D00 accepted for planning |

## Phase 00 verification record

- Initial inspection used `pwd`, `ls -la`, `git status --short --branch`, `git rev-parse --show-toplevel` and `rg --files --hidden -g '!.git' -g '!node_modules' -g '!vendor'`. Both Git commands reported no Git repository. The sole source was read through line 519.
- `shasum -a 256 OneFlock-Development-Blueprint.md docs/OneFlock-Development-Blueprint.md` returned the original digest for both paths, `7513092546ecd637ee7a74946a0dcca74a828c91acd3baae343e994be9534ac1`.
- `python3 -` with an inline documentation check compared requirement rows, ordered test IDs, nonempty scenarios, register numbering, relative link targets, ID references and Markdown table widths. The first check misread severity labels as part of risk IDs. The checker was corrected and the missing state file added before final verification.
- **Final documentation check passed.** Across 11 authored files, 47 requirements map to 47 distinct cases (24 standalone, 7 biometric, 9 managed, 3 scope and 4 governance). All 45 relative links resolve, 20 tables have consistent column counts, and zero IDs are unresolved. The check also confirmed 11 decision entries, 13 risks and 14 backlog items.
- **No execution evidence for product behavior.** Build, automated, hardware, accuracy, accessibility, backup, security, migration and pilot tests have not run. No application code, dependencies, production data or schemas changed. No migration is applicable. Removing only the new documents and relative link would leave the original source intact.

## Third revised-build participant run

Recorded the qualitative third set in the evaluation checklist. The requester clarified that the revised-build runs involved different adults. Genuine similarity and print spoof response were lower in this participant run than in prior runs, while identity separation persisted and replay remained strongly flagged. Within-person repeatability remains unmeasured. No application change or device verification was performed. Individual scores were not stored. T25–T31 and D08 remain open.

## Local web administrator recovery

On request, reset the existing loopback OneFlock Web administrator using a transactional local SQLite update and the application's existing verifier format. Invalidated web sessions, verified authentication through the application store and signed out the verification session. Confirmed unchanged counts for profiles, services, attendance, reversals, QR cards and the kiosk assignment. Stored the new sign-in details in a user-only file outside the repository. No phone credentials, source code or deployment changed.

## Repair of an unassigned open web service

The requester reported an open service that was absent from the web kiosk. Read-only SQLite inspection and the public kiosk API confirmed one service in its open window with no kiosk assignment. Used the existing local web store assignment operation and verified that the public kiosk API returned the assigned service. No attendance, profile, service time or service status changed. No deployment was performed.

## VPS Compose configuration

Added the requested root `compose.yaml` for the DFCCI private preview. Validated it with `docker compose -f compose.yaml config --quiet` and inspected the resolved project name, loopback port and persistent data mount. No container was started and no VPS deployment was performed.

## Password-protected HTTPS preview

The requester reported that the DFCCI page loaded through Caddy while its API returned the localhost-review restriction. Added an opt-in HTTPS preview for a single configured origin, protected by browser Basic authentication and the existing staff session rules. Validates the forwarded HTTPS host and same-origin writes, issues Secure staff cookies for HTTPS, and preserves localhost access. Added Compose environment settings, Docker build input, ignored local environment files and instructions for the named VPS domain. No changes were made on the VPS and no data or schema changed. D09 and public production release remain pending.

Ran `npm test` with four passing tests, `npm run build`, Compose configuration checks and a successful Linux amd64 Docker build. Tested with a disposable HTTPS reverse proxy and synthetic credentials. Verified authentication challenges, wrong-host and wrong-origin denial, successful protected kiosk/API access, Secure cookies and localhost continuity. No public deployment or production data test was performed. Next task is to apply the configured review origin and password on the VPS and verify its Caddy endpoint.

## VPS preview environment forwarding fix

The requester reported the HTTPS preview host rejection. The domain returned HTTP 403. Inspection showed the current repository-root Compose file retained the user's port 3001 mapping but had lost its preview environment entries. Restored the three entries without changing ports, storage, or Caddy. Validated Docker Compose and checked that a synthetic origin and password are passed into the resolved service. The VPS was not changed. Next task is to deploy the updated file, verify the actual listening port matches Caddy, and confirm the HTTPS browser credential challenge.

## Talisay office integration review

The requester authorized development of a new workspace based on the existing Talisay app. Inspected its public application shell and version 4 backup contract. Added a staff-authenticated loopback review at `/talisay` for members, LEAD progress, attendance rosters, giving records, monthly summaries, celebrations, categories and backup preview/import/export. Giving is synthetic recordkeeping in this review, with no payment handling. The office payload has its own revision-checked SQLite table. It uses the existing web staff session. Kiosk profiles and attendance remain independent.

Changed `apps/web/app/talisay/page.jsx`, `apps/web/app/api/talisay/route.js`, `apps/web/lib/talisay.mjs`, `apps/web/lib/talisay.test.mjs`, `apps/web/lib/review-store.mjs`, `apps/web/lib/store.mjs`, `apps/web/app/api/attendance/route.js`, `apps/web/app/page.jsx` and `apps/web/app/globals.css`.

Ran `npm test` with six passing tests and `npm run build` successfully. A disposable Chromium session against `npm start -- --port 3041` verified staff session access, version 4 backup preview/import, member display, monthly totals, cross-origin write denial and kiosk availability. The storage test verified revision conflicts, atomic failure and unchanged kiosk records. These are review checks related to T23, T32, T40 and T42. They do not close those gates. Ran `git diff --check` successfully.

Assumptions and gaps. The version 4 export is the transfer format. The office and kiosk remain separate pending an approved member mapping and reconciliation policy. Source shared-device sync and exact workflow parity remain unverified. Review JSON and SQLite are usable only with synthetic or redacted material. No live backup was supplied or imported and no deployment was made. Church owner and privacy review must approve live data scope, finance access, custody, retention, protected backup and restore, and any member mapping before migration. Record count and link reconciliation with a church-controlled export are the next migration checks. D02 and D09 remain open.

## Talisay source dummy-data migration

The requester confirmed the source site's records are dummy data and authorized migration. Used the site's normal sign-in and Export Backup action in an isolated browser session with shared database writes blocked. Validated the version 4 download and used the revision-checked local office save in the existing web database. The store readback matched the full backup and confirmed 78 members, 1 attendance record, 0 giving records and 0 unresolved member links. Checked that the kiosk snapshot was identical before and after. Restarted the local web process with `npm start -- --port 3040` and used curl to verify HTTP 200 for the office page and kiosk API and HTTP 401 for the staff-protected office API without a session. Removed the temporary export. No source records, credentials, or backup contents were added to tracked files. These are supplemental T32 and T40 review checks using dummy data. No VPS deployment occurred and the live production gates remain open.

## Talisay local staff password reset

On request, reset the local `admin` account with the existing verifier format and revoked active staff sessions in the same transaction. Kept the new password in a user-only file outside the workspace. Verified sign-in and authorized Talisay office access on port 3040, confirmed the imported office revision, then ended the verification session. No application code or VPS changes.

## DFCCI Office as the primary local web workspace

Moved the staff attendance controls to `/staff`, made DFCCI Office the home page, retained the `/talisay` alias and kept the public kiosk at `/kiosk`. Updated the office API and store with an additive one-to-one link between office and kiosk identities. Staff confirm each link and can preserve existing cards by choosing an existing kiosk person. Office attendance and monthly summaries read the canonical service ledger. Historical imports stay archived. See [ADR-0011](decisions/ADR-0011-office-kiosk-link.md) for compatibility and recovery.

Ran `npm test` with seven passing tests, `npm run build` and `git diff --check`. The regression check covered an explicit member link, duplicate check-in handling, protection against removing the linked member through backup import and preservation of the legacy archive. Restarted the local preview on port 3040. No automatic identity matching or VPS deployment was performed. Review checks relate to T32 and T40 and do not close live release gates.

## Unified DFCCI Office staff controls

Made `/staff` a sign-in entry that returns authenticated staff to DFCCI Office. Moved service management, staffed check-in and corrections into the office using its existing attendance API. The Members directory includes imported members and existing kiosk registrations, hides the duplicate kiosk row once a member link is confirmed, and handles visitor registration and QR cards. New consenting members can be enrolled in both records atomically through one form. Existing member links and kiosk citations retain their IDs. Linked name edits propagate to the kiosk profile.

Updated the office and sign-in pages, shared service panels, office route, store and targeted regression test. Ran `npm test` with eight passing tests, `npm run build` and `git diff --check`. With disposable data in Chromium, verified one directory entry after member registration, scheduling and opening a service, public kiosk search check-in, office refresh and reversal, and redirection from the old staff entry. Restarted the local app on port 3040. Existing ambiguous identity matches still require staff confirmation. Tests supplement T32 and T40. The VPS was not deployed.

## VPS release candidate

The requester asked to deploy for use. Verified the existing HTTPS domain responds with an authentication challenge. The SSH server rejected noninteractive authentication for `administrator` on port 22. Added an explicit `DFCCI_OFFICE_HTTPS_PREVIEW=1` opt-in to the existing password-protected HTTPS origin. Browser authentication and the application staff session remain mandatory. Preserved the existing Compose storage and loopback port 3001.

Validated `docker compose config --quiet`, built the Linux amd64 Docker image with nine passing tests and a successful Next.js build, and ran a disposable container with synthetic requests emulating Caddy's forwarded headers. Verified the browser challenge, separate staff gate, Secure session cookie, office access and kiosk API. Ran `git diff --check`. D02 and D09 still require recorded review and operating evidence before public or live use. No VPS change, source-data transfer, image push or Git push was made.

## Bulk kiosk connection utility

Added `tools/connect-kiosk-members.mjs` for approved office rosters. By default it opens SQLite read-only and reports totals. Apply mode creates profiles and links in one transaction, skips inactive and already linked records, and leaves ambiguous names for individual review. Verified with disposable data using Node stdin, including dry-run immutability, duplicate-name and existing-profile handling, repeat execution, and unchanged attendance. Ran `git diff --check`. No local office or VPS records were linked by this work.

## LEAD workflow and directory filters

Revisited the linked DFCCI Talisay source and replaced the simplified LEAD form with a DFCCI-styled dashboard and tracker. The office uses the source curriculum's existing item IDs and stores enrollment, levels, item status, dates, and transition history in the existing version 4 member payload. Added enrollment, per-level and graduation filters, search, progress bars, conditional advance, earlier-level correction, saved drafts, and retained additional existing tracked items. The directory can combine age group, role, active status, gender and search filters. No data transfer, database schema change, or deployment occurred.

Changed the office page and stylesheet, and added the LEAD panel, LEAD model, directory filter model and regression tests. Ran `npm test` with 12 passing tests, `npm run build` and `git diff --check`. An initial mobile-width Chromium run found a directory variable used before initialization. Moved the declaration and reran successfully with synthetic records. Verified age filtering, LEAD enrollment and search, completion progress, promotion, persistence, completion dates, history and graduation filtering. These are local review results and do not close D02 or D09.

## Visible Members directory filters

Grouped the existing Members filters into one section. Age and church role are button filters with directory-wide counts. Status and gender remain selectable and combine with the other filters. Name and person-code search includes linked kiosk codes as well as standalone profiles. Added a clear-all action and kept filtered result totals and empty-state feedback.

Changed the office page and stylesheet. Ran `npm test` with 12 passing tests, `npm run build`, and `git diff --check`. A mobile-width Chromium run verified age and role counts, combining status, clear-all, empty results, and linked kiosk code search. No record or contract changes. Review checks do not advance live release gates.

## Members summary cards

Added Total, Active, Male, Female, and Graduated LEAD cards above the directory controls. Cards reflect office members across the full roster and remain stable while the directory is filtered. Changed the office page and stylesheet. Ran `npm test` with 12 passing tests, `npm run build`, and `git diff --check`. Verified the five requested values and stable totals during a search in mobile-width Chromium on the local dummy-data instance. No records, kiosk contracts, or deployment changed.

## Members directory simplification

Removed the Members search, filter controls, result count and clear action as requested. Retained the five office summary totals and the directory. Removed the unused directory filter helper, styling and filter-only test. Ran `npm test` with 11 passing tests, `npm run build`, and `git diff --check`. After restarting the local app, mobile-width Chromium verified the summary values, the full 80-person directory, absence of the controls and continued access to the LEAD filters. No records or deployment changed.

## LEAD tracker action alignment

Aligned the add-progress input and button on the same baseline with equal control heights, stacked them for very narrow screens, and gave Remove from LEAD a separate row. Changed only the tracker JSX and shared stylesheet. Ran `npm test` with 11 passing tests, `npm run build`, and `git diff --check`. Verified the rendered positions at 320, 390 and 1024 pixels in Chromium on the restarted local build. No records, contracts or release gates changed.

## DFCCI web branding assets

Used the requester-supplied logo for the staff, office and kiosk headers and the supplied church photo as the main image on sign-in and kiosk. Added the two original JPG assets and updated the three web pages and shared stylesheet. Ran `npm test` with 11 passing tests, `npm run build`, and `git diff --check`. Restarted the local build and verified image decoding and layout at phone and desktop widths in Chromium. No data, contracts or deployment changed.

## Web deployment workflow

Added `.github/workflows/web-deploy.yml` for web-related pushes to main using the MYVPS environment and the existing VPS checkout. The job validates Compose, waits for the container health check and prunes dangling images after a successful rebuild. The web README documents its environment secrets and checkout requirements. Verified YAML parsing and the remote script with Ruby Psych and `sh -n`. Ran `docker compose config --quiet` and `git diff --check`. No GitHub push, secret change or deployment ran. The first workflow run requires a configured MYVPS environment and a VPS checkout that can fast-forward. Live release gates remain open.

## Web staff username and passphrase recovery

Added authenticated recovery code generation and a sign-in recovery form for username lookup or passphrase reset. Codes are hashed, single-use, and replaced on reissue. Reset revokes active web staff sessions. See [ADR-0012](decisions/ADR-0012-staff-recovery.md) for compatibility and restore handling. Updated the web store, attendance API, staff and office pages, stylesheet, README and store tests.

Ran `npm test` with 12 passing tests, `npm run build`, and `git diff --check`. On a disposable Chromium session, verified signed-out code generation denial, authenticated generation, hidden code after close, reset, username prefill, reuse denial and successful new sign-in. Store tests also verified recovery code rotation, username-only recovery, session revocation and intact office data. These checks supplement S02 and T02. The local preview was restarted. No VPS deployment or live release gate change.

## Optional Gmail recovery link

Added Nodemailer with a pinned version, Gmail TLS transport, private Compose configuration, a generic email request response and a same-origin recovery link. Links are scoped to the operator-configured inbox, hashed, throttled, single-use, and expire after 30 minutes. Updated [ADR-0012](decisions/ADR-0012-staff-recovery.md) and the web README. No Gmail account, SMTP secret, or real recipient was supplied or used.

Ran `npm test` with 14 passing tests, `npm run build`, `docker compose config --quiet` and `git diff --check`. Verified message generation using a non-network mail transport. A browser test initially exposed same-tab fragment handling and stale recovery form mode. Fixed both and verified email request feedback, same-tab opening, fragment cleanup, passphrase reset, session revocation and sign-in with synthetic data. Restarted local preview without SMTP credentials. Live delivery and any VPS deployment remain unverified.

## VPS staff account reset utility

Added `tools/reset-staff-account.sh` for authorized operators to reset the existing web staff username and passphrase from the VPS checkout. Prompts without echoing the passphrase, sends credentials to the running app container over stdin, and atomically replaces the existing verifier and revokes sessions and enabled recovery methods. No changes to preview credentials or church records. Ran `bash -n`, tested the embedded reset with disposable current and pre-recovery SQLite schemas, and ran `git diff --check`. No local or VPS account was reset.

## DFCCI web favicon

Set the shared Next.js layout favicon to the supplied church logo already served by the web app. Ran `npm run build` and `git diff --check`. Restarted the local preview and verified the generated icon link on the office, staff sign-in and kiosk routes and the JPEG response. No records, contracts or VPS changes.

## Staff search and pagination

Added shared search and paging to the members and visitors directory, LEAD members and history, additional tracked items, services, attendance, imported archives, giving, celebrations and category lists. Long service, member, kiosk profile and offering-category pickers can also be searched and paged. Page sizes are five to ten rows depending on the list. The public kiosk lookup retains its existing limited suggestions. No data, schema or authority changes.

Ran `npm test` (14 passing on main), `npm run build` and `git diff --check`. The first browser pass exposed a selector-label regression. Added an explicit accessible name and reran successfully. Disposable Chromium at mobile width verified seven list areas, changing pages, searching across pages and using a filtered picker for staffed check-in. The running local and Wi-Fi instances were on the face branch. The main build briefly superseded their shared static bundle, so rebuilt both instances from an isolated checkout of the face branch with the list patch applied. Its 16 tests and build passed. Verified local assets, staff directory pagination, active face policy and enrollment controls, and HTTPS kiosk access. No branch switch, commit, VPS change or user record change.

## Disable face controls in the running Mac preview

The face-only source stash did not stop the previously running feature build. After the requester reported visible enrollment and evaluation controls, restarted the Mac preview without face model or enrollment configuration. Verified that both face endpoints report disabled or unavailable, and that staff directory pagination works without the face controls in Chromium. No stored templates, enrollment settings on disk, member records, attendance, stash entries, or VPS changes.

## Member, visitor and kiosk connection dialogs

Added a shared native dialog in `apps/web/app/form-dialog.jsx` and used it in the office and kiosk pages. Staff can add a member, register a visitor or connect a member to the kiosk from a dialog. Kiosk registration keeps its attendance confirmation and QR download in the same dialog. Save errors appear inside the open dialog. The changes are limited to the web UI and shared stylesheet.

On main, `npm test` passed 14 tests and `npm run build` passed. The existing Mac preview variant built successfully in an isolated checkout. A mobile-width Playwright Chromium run with a disposable synthetic database verified staff member and visitor registration, kiosk profile linking, Escape and Cancel, and signed-out kiosk registration with a downloadable QR card and one persisted attendance record. These checks supplement S04/T04 and S06/T06. Restarted the loopback Mac preview on port 3040, confirmed its kiosk responds and verified that face check-in remains disabled. No church data was used for testing. Wi-Fi and VPS builds, physical devices and assistive technology were outside this verification. Release gates remain open for human review.

Member **Edit** now reuses the office registration dialog and shows save errors inside it. The isolated preview build initially failed to resolve symlinked dependencies. Installing them locally with `npm ci --no-audit --no-fund` fixed the build. On main, `npm test` passed 14 tests and `npm run build` passed. Mobile-width Chromium verified prefilled values, Cancel, persistence after reload, and preserved kiosk linkage using synthetic records (S05/T05). Reran the earlier registration, linkage, QR and attendance checks successfully. Restarted the Mac loopback preview, confirmed HTTP 200 for the office and verified that face check-in remains disabled. Wi-Fi and VPS releases and human review remain pending.

## DFCCI Talisay display name

Replaced “DFCCI Office” with “DFCCI Talisay” in the office heading, masthead, navigation label, backup confirmation, office API messages and recovery email subject. Changed `app/talisay/page.jsx`, `app/api/talisay/route.js` and `lib/recovery-mail.mjs` under `apps/web`. Ran `npm test` (14 passing), `npm run build` on main and the isolated Mac preview, and `git diff --check`. Verified the new heading over HTTP after restarting the Mac preview. This is a copy change with no new requirement or test case. Live email delivery, Wi-Fi and VPS deployment were outside this check. Release gates remain open.

## Full church name beside the logo

Introduced a shared church name and logo component for the office, staff and kiosk headers. Used the full name in page metadata, backup and office messages, and the recovery email subject. The header wraps for narrow screens. Changed `app/church-brand.jsx`, `lib/church-name.mjs`, the three web pages, shared stylesheet and layout, office API and backup validation messages, and recovery mail. Ran `npm test` (14 passing), `npm run build` on both web builds, and `git diff --check`. After restarting the Mac preview, Chromium verified the full name and page title on the kiosk, signed-out office and staff pages at 320 and 1280 pixels without horizontal overflow. This branding update changes no contracts or requirement cases. Signed-in layout, physical devices, live email delivery, Wi-Fi and VPS were outside the browser check. Release gates remain open.

## Signed-out office layout

Updated `apps/web/app/talisay/page.jsx` to reuse the kiosk hero layout and church image on the signed-out office entry, with the full-name masthead and existing staff sign-in link. Ran `npm test` (14 passing), `npm run build` on main and the isolated Mac variant, and `git diff --check`. Restarted the Mac preview. Chromium verified image placement, no horizontal overflow, and sign-in navigation on both office URLs at widths of 320 and 1280 pixels. No contract or requirement case changed. Wi-Fi, VPS, physical device and human review remain pending.

## Complete web kiosk name search

Changed `apps/web/app/kiosk/page.jsx`, the attendance API, the SQLite store and its regression test. A typed search shows full matching names ten per page, including matches on name fragments anywhere in the name. Identical names require QR or volunteer assistance. The open assigned-service check and explicit attendance confirmation still apply. [ADR-0013](decisions/ADR-0013-web-kiosk-name-results.md) records the web API compatibility, rollback, and public name visibility for church review.

Ran `npm test` (14 passing), `npm run build` on main and the isolated preview, and `git diff --check`. In mobile-width Chromium with a disposable synthetic database, verified all 12 matches over two pages, Previous and Next, and confirmed attendance from page two with no staff session. The store regression covers identical names, last-page results, and selection. This is incremental S07/T07 evidence. Restarted the Mac preview and confirmed the kiosk responds with HTTP 200. Wi-Fi, VPS, physical devices and church release review remain pending.

## Attendance dashboard and monthly reports

Added a staff Attendance dashboard with Manila-month selection, service counts, confirmed check-ins, monthly unique attendees, and per-service trend bars. Service rows are searchable and link to the existing roster. CSV and browser Print or Save PDF cover the entire selected month with aggregate figures. Reversed records and the imported legacy archive are excluded. No roster details are exported by this dashboard. The existing staff session supplies the data, with no API or storage contract change. Changed the office navigation, dashboard component, shared stylesheet, report logic and focused regression test.

Ran `npm test` (15 passing), `npm run build` on main and the isolated preview, and `git diff --check`. A disposable mobile-width Chromium run reconciled two services, three check-ins and two unique attendees, including a reversal. Verified drill-through, actual CSV download, print activation and the complete report under print media. The first browser checks needed a more specific locator and distinct fixture names. Generated a synthetic PDF in Chromium and inspected the print rendering. These checks supplement S18/T18 and S19/T19. Restarted the Mac preview and verified the office response. Human review, actual paper printing, Wi-Fi and VPS deployment remain pending.

## Member profile photos

Added optional JPEG, PNG and WebP uploads to the staff Add member and Edit dialogs, with a preview, replacement and removal. The staff member list shows the saved thumbnail. Updated the office page, shared styles and version 4 workspace validation. [ADR-0014](decisions/ADR-0014-office-profile-photos.md) records the optional field, backup implications, limits and rollback. The staff photo does not enter kiosk, attendance or biometric flows.

Ran `npm test` (15 passing), `npm run build` on main and the isolated Mac preview, and `git diff --check`. Mobile-width Chromium with synthetic color fixtures verified Add, resize, reload persistence, corrupt-file rejection, replacement, removal, and signed-out workspace denial. These checks supplement S04/T04 and S05/T05. Restarted the Mac preview and confirmed the office responds. Backup round-trip with an uploaded photo, physical-device upload, Wi-Fi and VPS deployment, and release review remain pending.

## Profile photos on check-in receipts and reports

Added short-lived photo receipts after confirmed QR and name check-ins, plus photos on the staff service roster and searchable monthly detail report. The PDF print view includes the detail table. CSV remains aggregate. Changed the web store, attendance API, kiosk page, office page and report panels. [ADR-0015](decisions/ADR-0015-attendance-photo-receipts.md) records the additive API field, display scope, privacy risk and rollback. No schema change.

Ran `npm test` (15 passing), `npm run build` on main and the isolated preview, and `git diff --check`. Mobile-width Chromium using synthetic profiles verified the QR card-token path, name selection, allowed receipt fields, photo rendering, Done, and staff report photos on screen and in print media. These are incremental S06/T06, S07/T07 and S18/T18 checks. Restarted the Mac preview and checked kiosk availability. Physical camera scanning, Wi-Fi, VPS and church release review remain pending.

## Photo on the confirmation screen

Updated the kiosk page, attendance API and store so Confirm check-in fetches a read-only profile preview after name selection or QR card resolution. The thumbnail is optional. The API still validates the open service and revalidates the selection to save. Updated ADR-0015 to record the earlier disclosure and rollback. Ran `npm test` (15 passing), `npm run build` for both builds and `git diff --check`. Mobile-width Chromium with synthetic data verified photo rendering before any attendance write for both name and QR token paths, Cancel without a write, and a single write after explicit confirmation (S06/T06, S07/T07). Restarted the Mac preview and confirmed its HTTP response. Physical camera, Wi-Fi, VPS and human release review remain pending.

## Member age category pills

Added birthday-derived age filters with per-category counts in `apps/web/app/talisay/page.jsx`, shared web styles and `apps/web/lib/member-age.mjs`. Counts match the full directory, including kiosk-only visitors in Unknown Age. Filters start at the first page and the existing search can narrow the chosen category. Age uses the Manila calendar date and rejects invalid or future birthdays. This is a directory UI change with no API or storage changes.

Ran `npm test` (15 passing), `npm run build` on both builds, `git diff --check`, and a Node assertion check for category boundaries and invalid dates. Mobile-width Chromium with synthetic records verified each category and count, All Ages reset, active pill state and no horizontal overflow. This supplements S05/T05. Restarted the local Mac preview and verified the office response. Wi-Fi, VPS and human release review remain pending.

## Schedule one month of weekly services

Added the Weekly for one month option in Services and an authenticated atomic batch action in the attendance API and store. The batch uses Manila date and time, skips existing occurrences by name and start time, and creates Scheduled rows only. [ADR-0016](decisions/ADR-0016-weekly-service-batch.md) covers the calendar rule, compatibility and rollback. The service panel, API, store and regression test changed. No storage migration or production scheduling was performed.

Ran `npm test` (16 passing), `npm run build` on both builds and `git diff --check`. The regression test covers a shorter next month, midnight conversion, duplicate retries, invalid dates and unchanged kiosk assignment. Mobile-width Chromium with synthetic data scheduled five dates and verified an identical retry skipped all five. This supplements S08/T08. Restarted the Mac preview and verified the office response. Wi-Fi, VPS and human release review remain pending.

## Automatic kiosk check-in windows

Added opt-in automatic kiosk opening for one-off services and weekly batches, plus a toggle on upcoming services. The kiosk uses the existing polling cycle and remains limited to one service, with active staff assignment taking precedence. Changed the Services panel, attendance API, store and store regression test. [ADR-0017](decisions/ADR-0017-automatic-kiosk-windows.md) records storage compatibility, window precedence and rollback. No production service settings were changed.

Ran `npm test` (17 passing), `npm run build` on both builds and `git diff --check`. Controlled-clock coverage verified start, expiry, overlapping staff assignment, early closure and opt-out. Chromium with synthetic data verified that an already-open kiosk picked up a service automatically and returned to the closed screen when staff closed it. This supplements S08/T08 and S10/T10. Restarted and verified the Mac kiosk preview. Wi-Fi, VPS and human release review remain pending.

## Service register status alignment

Scoped the layout change to the service register in `apps/web/app/talisay/service-panels.jsx` and `apps/web/app/globals.css`. Each row uses a fixed status column, with actions on the right when space permits and below the details at narrow widths. No state, data or contract change.

Ran `npm test` (17 passing), `npm run build` on both builds and `git diff --check`. Chromium with synthetic Closed, Open and Scheduled rows verified identical badge positions, action placement and no horizontal overflow at 1280, 390 and 320 pixels. This supplements the responsive UI coverage in S17/T17. Restarted the Mac preview and confirmed the office response. Wi-Fi and VPS deployment, physical-device checks and release review remain pending.

## Delete a service

Added a staff confirmation dialog and authenticated service deletion. Active check-in windows must be closed first. Attendance history, including reversals, blocks deletion. Updated the Services panel, office error handling, shared styles, API, SQLite store and regression test. [ADR-0018](decisions/ADR-0018-service-deletion.md) records the retained ID marker, compatibility and rollback behavior.

Ran `npm test` (18 passing), `npm run build` on both builds and `git diff --check`. The regression verified active-window and attendance protection, retention of service IDs and rescheduling. A synthetic mobile-width Chromium test verified confirmation, Cancel, roster removal and signed-out denial. The first browser attempt could not resolve the prior temporary Playwright install. Reinstalled Playwright in a temporary directory and reran successfully. This supplements S08/T08 and S14/T14. Restarted the Mac preview and verified the office response. No existing service was deleted. Wi-Fi, VPS and human release review remain pending.

## Default automatic opening for new services

The staff Services form now checks automatic opening by default for a single service or weekly batch. Staff can uncheck it before saving. The form resets to the checked default on success. This changes only `apps/web/app/talisay/service-panels.jsx` and applies to newly created services. Ran `npm test` (18 passing), `npm run build` on both builds and `git diff --check`. Chromium with synthetic data verified the single and weekly defaults, form reset and opt-out, supplementing S08/T08 and S10/T10. Restarted the Mac preview and confirmed the office response. Wi-Fi, VPS and human release review remain pending.

## Service action alignment and delete availability

The Services panel now uses fixed View attendance and Delete service columns, with management actions below. Delete service is visible on every row and shows a reason when blocked by an active check-in window or attendance history. Server deletion rules and stored records are unchanged. Updated the Services panel and shared stylesheet.

Ran `npm test` (18 passing), `npm run build` on both builds and `git diff --check`. Chromium verified aligned action positions at 1280, 390 and 320 pixels, no horizontal overflow, and the enabled, open-window and attendance-history cases with synthetic records. This supplements S17/T17 and S08/T08. Restarted the Mac preview and verified the office response. Wi-Fi, VPS and human release review remain pending.

## Targeted test service cleanup utility

Added `tools/delete-test-services.mjs` for the two closed services identified by the requester. It requires an exact name and Manila start minute for each record. The default is a read-only preview. The explicit apply path creates a private SQLite backup, rechecks the targets and removes their check-ins, reversals and kiosk links in one transaction while preserving service IDs as deletion markers. The app schema and UI are unchanged. No local review or VPS records were changed.

Ran `node --check tools/delete-test-services.mjs`, `git diff --check`, and the preview and apply commands on a disposable synthetic database. Verified the backup retained the original records and that the script preserved an adjacent same-name service and member identity. This is supplemental S14/T14 and S24/T24 evidence, not a release gate. The requester owns the VPS run and review of the two preview matches.

## 120-minute service check-in windows

The Services panel, authenticated attendance API and SQLite store now share a 120-minute window for staff starts and automatic opening. The startup update extends upcoming legacy automatic windows and preserves already-started and elapsed windows. Updated the controlled-clock regression and ADR-0017. No schema change.

Ran `npm test` (18 passing), both `npm run build` checks and `git diff --check`. The clock tests verified the final included millisecond and exact expiry. A disposable SQLite check verified upgrade, idempotence and preservation of active and manual windows, supplementing S10/T10. Restarted the Mac preview and confirmed the kiosk API response. Wi-Fi, VPS, physical devices and release review remain pending.

## Saturday Devotion date correction utility

Added `tools/correct-saturday-devotion-date.mjs`. It previews the exact Jan 30, 2027, 4:30 AM Manila occurrence and rejects ambiguous, active or conflicting matches. The explicit apply command makes a private SQLite backup and changes only the scheduled start to Jan 2 at the same local time. The service ID, kiosk window and attendance timestamps stay intact. No application contract or live database was changed.

Ran `node --check tools/correct-saturday-devotion-date.mjs`, `git diff --check`, and preview and apply against a disposable SQLite store. An initial verification assertion compared values with different JavaScript prototypes. Normalized the row objects and verified that only the start date changed and the backup, attendance and reversals matched as expected. This supplements S08/T08 and S14/T14. The VPS run remains with the requester.

## Hide Close check-in for ended services

Changed `apps/web/app/talisay/service-panels.jsx` so the Close check-in action follows the displayed Open status. Closed and Window ended rows omit it. This is a UI change with no data or API changes. Ran `npm test` (18 passing), both web builds and `git diff --check`. Chromium with synthetic services and a controlled browser clock verified the Open, Closed and Window ended cases, supplementing S10/T10. Restarted the Mac preview and verified the office response. Wi-Fi and VPS deploys and release review remain pending.
