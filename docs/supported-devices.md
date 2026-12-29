# Supported-device proposal

**No hardware or operating-system version is qualified yet.** These are candidates for testing, not purchasing specifications. Confirm available models and accessibility needs with the church under D01. Record the exact hardware, OS build and app version before making any support claim.

| Candidate | Intended role and release | Qualification required |
| --- | --- | --- |
| Android tablet, physical | First choice for one supervised S register. Staff and restricted kiosk on the same device. | Full S suite, desk and mounted positions, both orientations, readable from seated height, camera permission loss, kiosk exit controls, power and thermal behavior through an entire service. |
| Budget and midrange Android phones, physical | Staff setup, registration, assisted manual and QR. Test as alternate S devices separately. | Full applicable S suite on each proposed model, small screen, large text, interruption by calls, rotation, low battery and storage pressure. No second live register until M. |
| Replacement Android device | Recovery rehearsal with church custodian | Restore a compatible backup without original device keys, validate scope and deletion state, reauthorize staff and resume manual operation. Prevent two active authorities. |
| Paired Android tablet and phone, optional third device | M only | T32–T40 across outages, LAN and/or hosted topology as selected, independent device revocation, retry and repair. |
| Browser on church administration workstation | M online administration only | Confirm supported browser/OS versions, keyboard-only access, screen reader, zoom, large tables, expired session, offline error and safe CSV handling. |
| iPhone and iPad | Later independent platform gates | Confirm signing and distribution, storage, camera behavior, accessibility and recovery on each actual form factor. Repeat applicable S, B and M gates separately. |

## Qualification checklist

- Inventory exact make, model, OS/security update status, memory, free storage, available camera positions, screen size, assistive tools and charger. Verify secure key storage and encrypted persistence on the actual device. Determine minimum versions and hardware from compatibility evidence in later phases.
- Run [pilot workloads](pilot-plan.md) at normal and stressed conditions. Record latency, memory, storage growth, battery use, thermal behavior, restart and camera release. Verify locked-device protection, permission denial, signed update and recovery. Emulators support development only.
- For B, separately qualify model/runtime rights, offline availability, bright/dim/backlit conditions, different mounting heights, camera orientations, liveness and uncertainty. No biometric support follows automatically from QR capability. An unusable camera must leave staffed manual access.
- Classify each tested combination as **untested, failed, QR/manual qualified, or QR/manual plus approved B**. Record managed qualification separately. Keep test references, limitations, reviewer and recheck triggers. Requalify affected behavior after hardware, OS, application or model changes.
