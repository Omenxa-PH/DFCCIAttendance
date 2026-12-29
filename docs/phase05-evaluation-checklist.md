# Phase 05 · Evaluation review checklist

The requester reaffirmed approval to proceed with the Phase 05 checks. No participant has been enrolled. Record the named church and privacy reviewers, private evaluation authorization and individual consent separately before using identifiable material.

| Review item | Evidence to attach | Status |
| --- | --- | --- |
| YuNet detector | Exact 2023mar ONNX file, pinned repository revision, matching SHA-256 and MIT notice | Model bytes and published notice verified. Confirm provenance and intended pilot use with the reviewer. |
| SFace verifier | Exact 2021dec FP32 ONNX file, pinned revision, matching SHA-256, Apache-2.0 notice, checkpoint training-data and upstream authorization evidence | Model bytes and published notice verified. Training-data and upstream authorization review open. |
| ONNX Runtime | Exact Android AAR, hashes and runtime notices | Version 1.32.0 used on the physical Android probe. |
| Liveness | Open Model Zoo anti-spoof-mn3 ONNX candidate. Original model notice is MIT. Training dataset is CelebA-Spoof. | Published hash matched. Dataset terms restrict use. Obtain review of downstream checkpoint use before distribution or pilot adoption. Blank-input evidence only. |
| D07 | Record reviewers, agreed scope, separate consent, withdrawal and deletion procedure, access and retention, and predeclared acceptance limits | Evidence pending. |
| D08 | Review measured accuracy, liveness, fallback, withdrawal, retention and QR/manual pilot results | Live release decision pending. |

## Physical-device protocol

1. Use the Z2577 with the isolated app and network access disabled for that app. Freeze the device and OS, model hashes, preprocessing version, threshold versions and camera settings. Run hardware cleanup tests without participants first.
2. After D07, use consenting adults and separate participants used for calibration from the held-out evaluation. Predeclare sample sizes and decision limits, record genuine and wrong-identity attempts separately, and report denominators and uncertainty. Keep participant material in approved temporary custody outside the repository.
3. Exercise approved liveness tests with genuine use, printed images and screen replay in the intended lighting. Track spoof accepts separately by attack type. Also track genuine rejects, inability to acquire and fallback. Treat an inconclusive result as no face check-in.
4. Repeat with permission denied, cancellation, camera interruption, backgrounding and withdrawal. Confirm camera cleanup and a working QR/manual route. Review outcomes before any live decision.

Reference evidence includes the [SFace provenance discussion](https://github.com/opencv/opencv_zoo/issues/318), [NIST presentation-attack evaluation](https://pages.nist.gov/frvt/html/frvt_pad.html), [private pilot plan](pilot-plan.md) and [approval register](approvals.md).


## Liveness candidate evidence

Open Model Zoo reports that anti-spoof-mn3 was trained on CelebA-Spoof, whose authors publish non-commercial research terms and restrictions concerning derived data. The model documentation cites an MIT license for the original model. The applicability of the dataset terms to downstream use of the distributed checkpoint is unresolved. The engineering run does not establish production clearance. Preserve publisher and model notices and use no dataset images in this workspace. The reviewed ONNX SHA-256 is `c4c99af04603b62d7e44f6f4daeb33e0daeccc696008c0b1d62f6f5cebbb3262`. See [Open Model Zoo model metadata](https://github.com/openvinotoolkit/open_model_zoo/tree/master/models/public/anti-spoof-mn3) and the [CelebA-Spoof terms](https://github.com/ZhangYuanhan-AI/CelebA-Spoof).

Freeze preprocessing before calibration. The original ONNX takes RGB float NCHW, 1 × 3 × 128 × 128. Per-channel means are 151.2405, 119.5950 and 107.8395. Scales are 63.0105, 56.4570 and 55.0035. Review crop policy and output class order against reference fixtures before choosing an operating threshold. Treat model outputs as uncalibrated until evaluated. Blank tensors can establish compatibility and finite outputs only.

## Single-participant engineering check

The requester volunteered as the sole participant for testing. Before capture, verify adult eligibility and record the approved D07 scope and informed opt-in for the exact device, models and session. Keep this record in the church's private custody. Agree on the no-retention procedure and the way to stop before any camera frame is taken.

On the Z2577, use a supervised isolated session. Keep frames and the temporary template in memory. Capture only after a deliberate start, stop on cancellation or backgrounding, and discard temporary data on completion. Record aggregate outcomes only. Exercise intentional verification, an uncertain or unavailable outcome, cancellation and QR/manual fallback. If presentation-attack checks are included in the approved scope, use only the participant's own approved test material and dispose of it under the same procedure.

This session can demonstrate the workflow and reveal device-specific failures. Use it as exploratory evidence. One participant cannot establish false-accept rates, performance across participants, or release-level liveness effectiveness. Report the missing coverage before considering D08.


### Start the installed test

Open **OneFlock Phase 05 Probe** → **Open private one-person test**. Read the scope and tick the on-device consent checkbox if you want to proceed. Hold the device upright in even light with only yourself in view. Tap **Take reference frame**, wait for the temporary reference message, then tap **Take comparison frame**. You can end the test with **Clear and cancel test**. This version captures one front-camera frame per tap without a live preview. It displays an exploratory result on the phone. An available liveness model output confirms execution only, and the similarity score has no pass threshold.

The APK requests camera permission only. Camera frames and the temporary feature vector are not saved to files. Buffers owned by the app are cleared where accessible. Native runtime buffers are released. The private screen is protected from screenshots. The result resets on leaving or after the test is cleared. Report only whether the reference and comparison steps completed, or the text of any error. No photo, screenshot or score is needed in the project record.


**Observed outcome.** The sole participant reported that the two-frame comparison completed on the Z2577. This demonstrates successful execution of the comparison path in one self-test. No individual score or biometric sample is included here. Repeatable accuracy, spoof rejection and the live release decision remain open.

## Private attendance rehearsal build

Open **OneFlock Phase 05 Probe → Open private face attendance rehearsal**. If you choose to participate, confirm the adult consent prompt, tap **Enroll temporary reference**, then tap **Compare face for demo check-in**. After a comparison completes and the liveness model returns an output, tap **Simulate acceptance and record demo check-in**. Tap it again to check the duplicate message. Start a new session and choose **Simulate rejection** to exercise the fallback. Cancel or leave the screen to reset.

This records a single synthetic receipt in memory. The test buttons simulate the decision independently of the comparison score. Liveness output availability only confirms execution. Physical results for this build are pending.

## Deployment candidate review

- **YuNet 2023mar** has a published MIT notice for the pinned detector files. Keep it eligible for review. Detector success alone supplies neither identity nor liveness. [Pinned license](https://raw.githubusercontent.com/opencv/opencv_zoo/48b10fa505aeb51fbd127fc60a5c660040e823b7/models/face_detection_yunet/LICENSE)
- **SFace 2021dec FP32** has a published Apache-2.0 notice. The upstream discussion includes the exact file hash and revision OneFlock uses. No authoritative clarification of the exact checkpoint's training-data provenance was found in the reviewed material. Keep it out of the live release pending review. [Model card](https://huggingface.co/opencv/face_recognition_sface) · [Exact checkpoint discussion](https://github.com/opencv/opencv_zoo/issues/313)
- **anti-spoof-mn3** has an MIT notice for the original model, and its published training dataset has research-use terms. Applicability to the distributed checkpoint remains unresolved. The current adapter discards the numerical outputs after checking finiteness, which cannot produce acceptance or rejection measurements. Keep it out of the live release pending review. [Dataset terms](https://github.com/ZhangYuanhan-AI/CelebA-Spoof#license-and-citation)
- **Replacement to evaluate:** Innovatrics DOT Face plus SFE Toolkit has a documented Android flow for local capture and verification. Evaluate only after reviewing credential requirements, exact Android 16 ARM64 support, offline license initialization and continued use, permission for church attendance, and template export/deletion behavior. Published documentation is product evidence and does not qualify the SDK on Z2577. [Android integration and licensing guide](https://developers.innovatrics.com/docs/embedded-biometrics/guides/biometric-login-android/)

### Open-source path selected by the requester

- **1:1 verification candidate:** evaluate fal's AuraFace-v1 `glintr100.onnx` from revision `af6d057c9b0ec4071d4c49c80e3539258798b609` only. The published card declares Apache-2.0 and describes training on commercially and publicly available sources. Exact data provenance remains undocumented in the reviewed material. Exclude the unrelated detector and landmark weights from this distribution and retain the separately reviewed YuNet detector. Downloaded the exact 260,694,151-byte recognition graph to temporary storage. SHA-256 `a7933ea5330113b01c9b60351d8f4c33003f145d8470ac5f0e52ee2effe25c60` matched the publisher's LFS metadata. Host ONNX Runtime accepted a blank float32 tensor of shape 1 × 3 × 112 × 112 and produced a finite 1 × 512 embedding. No accuracy or Android performance was measured. Model use requires a new alignment/preprocessing parity check and fresh enrollment because existing SFace vectors have 128 dimensions. [Publisher model card](https://huggingface.co/fal/AuraFace-v1) · [Provenance discussion](https://huggingface.co/fal/AuraFace-v1/discussions/8)
- **Liveness candidate:** evaluate Faceplugin's MobileNetV2 `liveness.hdf5` at revision `d17efe7dd1bd94d4ddf35dd32ffb78fcca808d24`. The publisher explicitly includes trained weights in its MIT-0 grant. Downloaded the HDF5 file to temporary storage and computed SHA-256 `3959f4d4979a1943f99bbb24fa77d07d2844abea2388524ba0d4bee887e121ca`. The desktop reference resizes the full image to 224 × 224 RGB, scales to 0–1 and emits a spoof score. No independent training-data details or Android performance were established in this review. Recreate the published architecture, convert to a supported Android artifact, validate numerical parity, and evaluate the frame treatment and thresholds on the target device. The reference score threshold is not a OneFlock operating threshold. [Publisher repository and weights license](https://github.com/Faceplugin-ltd/Open-Source-Face-Liveness-Detection-SDK/tree/d17efe7dd1bd94d4ddf35dd32ffb78fcca808d24)

Neither candidate requires a vendor SDK evaluation account for the work done here. Review the exact artifacts and intended deployment before adoption. No model was added to either app build. ADB listed no connected Android device, so the physical run sheet below remains pending.

### Faceplugin conversion and host parity

The pinned publisher source and HDF5 weights were loaded with Python 3.12.16, TensorFlow 2.20.0, Keras 3.16.0, OpenCV 4.12.0.88 and LiteRT 2.1.2. Run [convert_liveness.py](../tools/phase05/convert_liveness.py) with the publisher source path, HDF5 weights path and a new output path. The script verifies both input hashes, converts the model and writes the artifact only after parity passes. Conversion and inference ran with network access denied.

All 17 synthetic full-frame RGB preprocessing and inference checks passed. Maximum absolute score difference was 0.000029504299. The float32 LiteRT model accepts 1 × 224 × 224 × 3 RGB and emits one spoof score. Artifact SHA-256 is `82a73c38d44c187836971ff2bb7125d528ee977968b45d8bfe3c8b31be5967b2`. This confirms host numerical parity. A subsequent no-camera runtime check on the Z2577 used ONNX Runtime Android 1.32.0 and LiteRT Android 1.4.2. AuraFace returned 512 finite features. The liveness blank-input score was 0.9347603 on Android and 0.9347602725 on the host. These synthetic results establish runtime compatibility only. Camera behavior and liveness effectiveness still require measurement.

### Named-device run sheet

Use an approved evaluator build that emits distinct liveness, identity and acquisition outcomes. Freeze the Android build, SDK and model versions, camera setup and operating thresholds before collecting held-out results. Do not use the rehearsal's simulated buttons as results.

| Case | Attempt | Evidence |
| --- | --- | --- |
| Genuine | Enrolled adult deliberately checks in in normal and difficult lighting | Attempt total, accepted, rejected, unable to acquire, completion time |
| Wrong person | A second participating adult attempts verification for the first person's selected profile, then repeat with roles swapped | Attempt total and incorrect identity accepts. Keep this count separate from liveness rejects. |
| Printed image | Use approved material of the participating adult in an isolated session | Attempt total, liveness rejects, acquisitions failed and erroneous accepts |
| Screen replay | Repeat with approved material shown on a second device | Same counts, separate from print |
| Recovery | Cancel, deny camera, background or fail the checks, then confirm a synthetic check-in via QR/manual | Camera closes, no biometric attendance, fallback records once. |

Keep identities, captures, checkout records and raw scores out of the repository. A second consenting adult permits wrong-person smoke checks. An independent larger held-out set is still required for release-rate claims. Predeclare denominators and decision limits with the reviewers.

### Open-source camera qualification build

From the private OneFlock app, sign in with synthetic setup and open **Today → Open private face evaluation**. With the participating adults' agreement, tap **Enroll temporary reference**. Select **Genuine**, **Wrong person**, **Printed photo** or **Screen replay**, then tap **Measure comparison**. The app displays cosine similarity and the Faceplugin spoof score while keeping the same temporary reference for the next explicitly triggered capture. A case label records the operator's selection and does not determine the score. End the session with **Clear and cancel test**. The reference and display are memory-only and expire or clear on backgrounding.

Treat these as exploratory measurements. Record approved aggregate engineering outcomes outside the repository. Android frame resizing and AuraFace alignment still require image-level parity evidence, and neither score has an approved decision threshold. No participant-operated genuine, wrong-person, print or replay result has been observed for this build.

### First participant-reported four-case comparison

The participant clarified that the attempt labeled “Wrong person” used the same face as enrollment. Treat it as another genuine capture. This session therefore contains no wrong-person result and supplies no evidence about identity separation. Assuming the printed-photo case presented a photo rather than a live face, its spoof score was lower than the genuine captures. The screen replay produced a substantially higher spoof score in this session. No raw participant scores or images are retained. The next identity check needs a second participating adult presenting their own face against the original temporary reference.

The previous Android implementation resized an 8-bit bitmap before normalization. The Faceplugin reference normalizes to float first and then resizes. Implemented float RGB bilinear resize with the same half-pixel and boundary conventions. Compared the Java input tensor against OpenCV on six synthetic image sizes, including portrait and landscape camera shapes. All channel differences were within 0.000001. This addresses the numeric preprocessing discrepancy. Its effect on genuine, wrong-person, print and screen attempts is unmeasured. AuraFace identity alignment and separation require a separate audit and held-out repeat trials.

### Follow-up participant-reported comparison

The participant supplied a new wrong-person, print and screen-replay attempt alongside the earlier genuine comparison. In this set, the genuine capture ranked higher on identity similarity and lower on spoof score than all three new attempts. Screen replay was closest to genuine on both measures. This is exploratory separation for the reported samples. It does not supply error-rate estimates or a release threshold. The earlier print attempt remains relevant because its spoof score ranked below the genuine result. No participant scores or images are retained in this record.

The SHA-256 of the private APK installed on the phone matched the original open-model camera evaluation build. It did not match the later preprocessing build. The current phone observation therefore does not confirm the effect of the resize change. Install the revised private APK when authorized and repeat the genuine, wrong-person, print and screen cases under the same version and controlled conditions before threshold selection.

### First participant-reported comparison after the preprocessing fix

The participant reported a fresh four-case run after installation of the revised build. Genuine had the highest identity similarity. The wrong-person attempt had low identity similarity and a low spoof score, consistent with a live person presenting the wrong identity. The print replay had a strong spoof signal. Screen replay had a lower identity score than genuine and a weaker spoof signal than print. These directional outcomes are encouraging for the reported samples. They do not establish an operating threshold, population error rates or performance under different lighting and display conditions. The next run should repeat each case on the same version over multiple sessions, vary paper and screens, and reserve independent consenting participants and samples for evaluation after threshold selection. Individual scores were not retained in the repository.

### Second participant-reported comparison after the preprocessing fix

A second reported four-case set again showed the genuine capture leading on similarity with a low spoof score. The wrong-person capture had low similarity despite a low spoof score. Print and replay both showed stronger spoof signals than genuine, and replay showed a stronger spoof signal than in the previous revised-build run. The variation makes replay conditions a priority for further testing. There are two reported revised-build sets. The requester subsequently clarified that the revised-build runs involved different adults. Case conditions were not independently verified. No raw participant scores are retained. Use a predeclared test protocol with separate calibration and held-out sessions across approved adults, lighting, print and replay setups before choosing operating limits or seeking D08 activation.

### Third participant-reported comparison after the preprocessing fix

The third reported set retained identity separation between the genuine attempt and all three alternatives. Genuine similarity was lower than in the preceding revised-build sets. Print still produced a stronger spoof signal than the live attempts, but its spoof score also declined. Screen replay again produced a score at the top of the output range. Taken together, the three sets show directional separation in these reported samples and meaningful score movement across attempts. The requester clarified that the revised-build runs involved different adults. The score differences are therefore between reported participant runs. Within-person repeatability and the effect of test conditions remain unmeasured. No individual scores were retained. Treat these exploratory sets as input to test design. Set aside fresh held-out trials under predeclared conditions for any release decision.
