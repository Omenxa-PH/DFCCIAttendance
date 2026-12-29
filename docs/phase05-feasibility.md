# Phase 05 · On-device verification feasibility

The requester approved Phase 05 engineering work. The physical-device gate remains open. ADB now sees a physical ARM64 Android 16 device over USB. D07 remains pending.

## First device: Android

The requester switched back to Android for Phase 05. ADB reported a wired Z2577 handset on Android 16 (API 36) with arm64-v8a support. Keep iOS qualification separate. The handset is available for the isolated Android runtime and camera feasibility tests. Record offline performance, lifecycle cleanup and camera availability on the actual device before making qualification claims.

## Candidate model card

| Component | Candidate and evidence | Disposition |
| --- | --- | --- |
| Detector | OpenCV Zoo YuNet 2023mar, five landmarks. LFS SHA-256 `8f2383e4dd3cfbb4553ea8718107fc0423210dc964f9f4280604804ed2552fa4`, 232,589 bytes. | Review the [detector license and model notes](https://github.com/opencv/opencv_zoo/tree/48b10fa505aeb51fbd127fc60a5c660040e823b7/models/face_detection_yunet). |
| Verification | OpenCV Zoo SFace 2021dec FP32, MobileFaceNet-based with a proposed 128-dimensional output. LFS SHA-256 `0ba9fbfa01b5270c96627c4ef784da859931e02f04419c829e83484087c34e79`, 38,696,353 bytes. | The [model directory](https://github.com/opencv/opencv_zoo/tree/48b10fa505aeb51fbd127fc60a5c660040e823b7/models/face_recognition_sface) declares Apache-2.0. [Upstream provenance questions](https://github.com/opencv/opencv_zoo/issues/318) warrant review before adopting the checkpoint. |
| Runtime | ONNX Runtime CPU is the provisional choice for both native adapters. Host probe used 1.32.0. | Verify Android artifact, ABI, operators and dependency notices separately. iOS requires an independent device build and verification. See [runtime mobile guidance](https://onnxruntime.ai/docs/get-started/with-mobile.html) and [license](https://github.com/microsoft/onnxruntime/blob/main/LICENSE). |

The checksums are published LFS object identifiers from revision `48b10fa505aeb51fbd127fc60a5c660040e823b7`. The exact model binaries were subsequently downloaded for the isolated blank-tensor test. Both SHA-256 values matched. The pinned YuNet directory provides an MIT license and the SFace directory provides Apache 2.0. SFace training-data provenance and final release clearance still require review. The weights were bundled only in a temporary engineering APK with their license files.

Host ONNX Runtime blank-input inference returned finite outputs. The YuNet graph reports a float NCHW input of 1 × 3 × 640 × 640 and 12 output tensors. SFace reports 1 × 3 × 112 × 112 and one 128-value output. No vector was retained or reported.

## Proposed preprocessing and rejection

Correct orientation before detection and map landmarks to the unmirrored source image. Reproduce the OpenCV YuNet reference preprocessing, including BGR input and padding to a divisor of 32. Require exactly one suitable face. Use the OpenCV five-point similarity alignment to a 112 × 112 crop. For SFace, use RGB float NCHW with source range 0–255 as the reference input, with no extra pixel scaling. Compare L2-normalized vectors by cosine only against the selected subject. Validate graph shape, expected dimension, finite output and reference parity on the eventual licensed artifact. Reject mismatched model digest, preprocessing version, dimension and numeric failures. Model or preprocessing changes require re-enrollment unless compatibility is established. See [OpenCV reference preprocessing](https://github.com/opencv/opencv/blob/4.x/modules/objdetect/src/face_recognize.cpp).

Quality gates cover framing, lighting, blur and multiple faces. A blink or landmark movement alone cannot establish liveness. Treat presentation-attack protection as a separate feasibility gate. Unsupported liveness, borderline scores and acquisition failures lead to QR or staffed manual check-in. See the [engine contract](../contracts/biometric-engine.md).

## Executed probe and remaining device evidence

The [isolated runtime probe](../tools/phase05/runtime_probe.py) generates an arithmetic ONNX graph in memory. It contains no face model or biometric input. Installed ONNX 1.24.0 and ONNX Runtime 1.32.0 in a temporary host environment. Ran on macOS arm64 with `sandbox-exec` denying network access. Verified 100 timed CPU runs after 10 warmups and rejection of an incompatible shape. Initialization was 1.332 ms, median 0.0088 ms, p95 0.0092 ms, and whole-process peak RSS 85,590,016 bytes. These measurements apply to the arithmetic probe.

## Physical Android synthetic probe

The [isolated Android source](../tools/phase05/android/ProbeActivity.java) and [build script](../tools/phase05/android/build-probe.sh) use ONNX Runtime Android 1.32.0 CPU and Camera2. The Android archive matched the publisher checksum and had SHA-256 `8e8dbb412ed4939675a157702f0c1e3621b436a645af7f7244536ac20bfad628`. Android build tools 36.0.0 compiled and verified the debug APK. The manifest requests only CAMERA and the device run used no network permission. The handset's global connectivity settings were left as configured.

Used ADB to install and launch on the wired Z2577 (Android 16, API 36, ARM64). The app reported 100 warm inference runs after 10 warmups, with correct output each time. One run measured 27.32 ms session initialization, 0.083 ms median and 0.116 ms p95. This is an arithmetic tensor graph, with no trained weights. A camera-open memory snapshot reported 48,930 KiB PSS and 176,993 KiB RSS across the Android process. It was a point-in-time observation.

Verified permission denied, granted permission in the isolated app, opened Camera2, went to Home, returned and observed the camera-closed callback. Reopened the camera successfully and returned to Home. Android's camera service recorded the expected disconnects. No capture session or frame reader was created. The APK and synthetic inputs provide runtime and camera resource evidence only. Camera cancellation races, rotation, sustained temperature, physical frame acquisition, model accuracy and liveness remain unverified.

## Physical Android candidate-model smoke test

A temporary no-internet-permission Android APK bundled the exact YuNet and SFace files and their license texts. Each graph ran on a blank float tensor on the Z2577 through ONNX Runtime Android 1.32.0 CPU with one intra-op and one inter-op thread. The test verified finite outputs, YuNet's 12 output tensors, and SFace's single 128-value vector. Five warmups preceded each set of 30 timed runs.

| Model | Initialization | Median | p95 |
| --- | --- | --- | --- |
| YuNet | 60.5 ms | 286.7 ms | 288.5 ms |
| SFace | 216.1 ms | 369.9 ms | 373.5 ms |

An in-progress whole-process memory snapshot reported 222,756 KiB PSS and 347,320 KiB RSS. It was not a peak measurement. Android was locked during the run, so measure again during an awake, supervised session before comparing with a performance target. Initialization excludes asset read time. Inference timings exclude capture, preprocessing, liveness and output validation. The test recorded aggregate metrics only. It did not establish performance on faces, accuracy, or liveness. See the [review checklist](phase05-evaluation-checklist.md).

## Liveness candidate runtime test

Fetched the Open Model Zoo anti-spoof-mn3 ONNX from its declared source, matched the published SHA-384, and retained the MIT notice in the isolated engineering APK. Verified finite 1 × 2 output on the Mac using a blank 1 × 3 × 128 × 128 tensor. Repeated on the physical Z2577 with the no-internet-permission Android APK. All 30 timed invocations after five warmups passed. Initialization was approximately 149 ms, median 29.6 ms and p95 38.3 ms. This measures graph execution only. No camera frames, participant samples or liveness decisions were used. See [candidate provenance and evaluation checklist](phase05-evaluation-checklist.md).

Before a Phase 05 pass, clear artifact rights and run a manifest-verified offline build on the first physical Android phone. Measure cold and warm initialization, capture-to-decision percentiles, peak memory and sustained thermal behavior. Exercise cancellation, rotation, backgrounding, timeout and denial, and confirm that the camera can reopen after cleanup. Use synthetic cases until D07. With D07, freeze sampling, lighting and attack cases, quality and liveness rules, sample-size requirements, uncertainty limits and thresholds before held-out evaluation. Track genuine and impostor errors, acquisition failures, fallback and spoof outcomes separately. Follow the [pilot evaluation plan](pilot-plan.md). D08 remains the separate live-use decision.
