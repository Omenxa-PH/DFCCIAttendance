# Phase 02 review record

**28 December 2026 · DFCCI prototype review only · Human acceptance pending**

Open [the walkthrough](walkthrough.html) in a modern browser. Use **Screen guide** to choose an example. Use sample values only. The static document uses ordinary links between independent screens. It cannot save, authenticate, collect consent or perform camera operations. [Screen map](screen-map.md) · [Design system](../design-system.md)

## DFCCI revision

The preview uses the [DFCCI visual direction](../design-system.md). The first responsive run found the gold frame extended beyond its own element and the paired controls compressed their labels at 768 pixels with 200% text. The frame now reserves space, and the choices stack when their text needs more room. At very narrow widths the product subtitle and decorative elements yield to the action labels. The rerun produced the results below.

## Face check-in design revision

The linked file opens on a simulated three-method kiosk. **QR and manual only** returns to the original pilot view. The footer shortcuts are review controls only. The face example uses a synthetic code or simulated QR selection. No camera, template or attendance operations run. The checks below were rerun against both variants.

## Observed checks

A temporary Playwright Core 1.66.1 harness opened the local file in headless Chrome 159.0.8154.113. It did not launch an application service. Tests used browser viewports measured in CSS pixels. No physical devices or congregation participants were involved.

| Check | Observed outcome |
| --- | --- |
| Navigation integrity | All 62 screen anchors reachable from welcome via the guide. All 255 internal navigation links resolved. The inventory lists each screen once. |
| Responsive geometry | Tested each screen at 320 × 640, 390 × 844, 768 × 1024, 1180 × 820 and 1440 × 900. Repeated 320 × 640 and 768 × 1024 with root font set to 200%. Across 434 combinations no detected page or inspected text-container horizontal overflow and no visible link below 48 × 48 CSS pixels. |
| Accessibility scan | axe-core 4.14.1 scanned all 62 screens at 1180 × 820 using WCAG 2.0/2.1 A and AA and 2.2 AA rule tags. Zero automated violations reported. Incomplete and manual criteria remain unverified. |
| Keyboard spot check | On initial load Tab reached Face check-in and Enter opened identity selection. Tab from the two-choice welcome reached Scan QR code. Enter followed the link and the next Tab reached the sample confirmation action. Full keyboard and assistive technology review remains open. |
| Visual inspection | Reviewed sample phone confirmation, private enrollment, portrait and landscape kiosk, staff workspace and managed report. Reviewed the [phone welcome](phone.png) and inspected the narrow screen at 200% font size after correcting the layout. Checked color ratios separately using relative luminance. |
| Isolation | All three embedded font files loaded. Chrome recorded zero HTTP or HTTPS requests during the walkthrough. Font license notices contain attribution URLs only. The document contains no scripts, forms, inputs, video or iframes. |

### Reproduce the nine linked journeys

Starting anchors are available in the guide. The checks followed 63 link transitions in total at 390 × 844 and verified that each destination was visible. These are navigation checks only.

1. Offline setup → administrator → recovery → workspace → service → kiosk → QR → confirm → saved → welcome.
2. Welcome → volunteer → unlock → lookup → manual confirmation → saved → welcome.
3. Welcome → QR → camera unavailable → volunteer → unlock → lookup → register visitor → review → saved visitor → manual confirmation → saved → welcome.
4. Private consent discussion → explicit opt-in example → enrollment → saved enrollment → removal request → local removal → workspace.
5. Selected member → deliberate verification → unsuccessful result → volunteer → welcome.
6. Web sign-in → overview → attendance report → disputed entry → report → overview → sign out.

7. Three-choice kiosk → select profile → sample code → start face check-in → simulated success → three-choice kiosk.
8. Three-choice kiosk → select profile → sample QR selection → confirm → unsuccessful verification → QR fallback → confirm → saved → welcome.
9. Three-choice kiosk → select profile → volunteer → unlock → lookup → manual confirmation → saved → welcome.

## Human and device review still required

| Reviewer | Walkthrough and acceptance evidence |
| --- | --- |
| Church service lead and volunteers | Confirm familiar names, language, service selection and reach from seated and standing positions. Demonstrate both routes without coaching, including no camera, no phone and no registration. Record misunderstandings and blocked steps. |
| Accessibility reviewer | Test TalkBack on the chosen Android hardware, VoiceOver separately for Apple, and keyboard plus screen reader on the supported browser. Check reading order, announcements, error recovery, focus restoration, contrast modes, motion, time extensions, 200% system text, browser zoom, rotation, long names and localized labels. |
| Privacy and security reviewers | Verify private handoff, no roster on kiosk, guarded exit, safe back navigation and camera cleanup. Review consent copy, refusal and withdrawal with approved hypothetical cases only. No real enrollment under this approval. |
| Product owner and technical lead | Review the scope and navigation, identify changes needed before Phase 03, and record acceptance or requested revisions. Keep product test results separate from screen review. |

Record task, reviewer role, device and software version, access settings, observed behavior, severity, remediation owner, retest and disposition. Keep identifying notes outside the repository. A browser layout check cannot demonstrate WCAG conformance, native behavior, encryption, persistence or readiness for worship use.
