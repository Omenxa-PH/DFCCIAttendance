# OneFlock interface design

**Phase 02 · DFCCI visual direction · 28 December 2026 · Review draft**  
[Open the offline walkthrough](design/walkthrough.html) · [Screen map and flows](design/screen-map.md) · [Review evidence](design/review.md) · [Requirements](requirements.md)

The opening screen answers three questions in order. Which service is this? How can I check in? Can I attend without registering? The local register works with a volunteer even if the camera, network or attendee’s phone is unavailable.

![Design preview showing Face check-in, Scan QR code and Manual check-in](design/face-kiosk.png)

**Design preview versus live availability.** The walkthrough opens on the three-choice example so reviewers can find the optional route immediately. Select **QR and manual only** in its review footer to see the [standalone pilot layout](design/kiosk.png). Neither switch nor sample workflow grants permission. A live register defaults to the two non-biometric choices.

Select **Face check-in** → sample code or QR → review service → **Start face check-in**. Selecting the tile never starts capture. The optional method uses a single previously enrolled adult profile. Keep both alternatives available without an extra consent step. Use three equal cards on wide screens and stack them when space is limited. See the [portrait layout](design/face-portrait.png), [phone layout](design/face-phone.png) and [confirmation](design/face-start.png).

Use **Screen guide** at the bottom to jump between examples. This is a linked design document with synthetic data. It has no scripts, editable forms, credential collection, camera, saving, remote assets or server. Review links let anyone see sample staff screens. Those links and the design footer must never appear on an operational kiosk. Timeouts, secure exit, role checks and live announcements are behavior specifications for later verification.

## Research and decisions

- [ChurchTrac attendance guidance](https://www.churchtrac.com/support/attendance/entering-attendance-with-church-connect) illustrates event-scoped permissions, assisted entry and QR selection. Here, an authorized operator chooses a specific gathering first. Public QR scanning selects a person for confirmation. Private name lookup belongs to staff.
- [ChurchTrac’s directory workflow](https://www.churchtrac.com/support/people/using-the-people-screen) separates adding a name from later profile updates. OneFlock asks for the minimum registration details, checks existing profiles and offers optional methods after saving. No family enrollment or phone requirement.
- Use [WCAG 2.2](https://www.w3.org/TR/WCAG22/) Level AA as the web review target and a reference for native interaction. Adopt the [Android 48 dp recommendation](https://developer.android.com/guide/topics/ui/accessibility/apps) for controls. Follow [WAI form feedback guidance](https://www.w3.org/WAI/tutorials/forms/notifications/) and [dialog keyboard guidance](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/). None of these sources validates this design with the pilot congregation.
- Keep enrollment a private staff task. Enrolled adults still choose a method each time. Face is absent from the default live welcome, and remains unavailable until all relevant approvals. This preserves the [engine boundary](../contracts/biometric-engine.md).
- The open-door symbol, cross and landscape are original design proposals for the DFCCI preview. The symbol is not an approved church logo. Confirm local symbolism, preferred language and terms for members, visitors and volunteers under D01. English is a review assumption. Avoid relying on the illustration, religion-specific imagery or color to explain a control.

## DFCCI visual direction

The requester selected the [DFCCI homepage](https://dfcci-church.com/) as the visual reference. Its [published stylesheet](https://dfcci-church.com/assets/css/site.css?v=143) pairs warm paper with navy, blue italic emphasis, red section markers, gold framing and rounded controls. This direction supersedes the initial green accent in blueprint §5 for Phase 02. The source blueprint and release scope remain unchanged.

- Keep OneFlock visible beside the church name where space permits. The welcome uses an original sunrise view through an open doorway. Leave out the illustration when space is needed for text. No photographs of congregants, copied church logo, web carousel or live connections are included.
- Pair a service label with a welcome in the church’s voice. Show time and campus before the equally prominent check-in actions. Avoid unverified location names, schedules and claims about congregation size. All demonstration records remain synthetic.
- The offline HTML embeds unmodified Latin WOFF2 files for [Instrument Serif](https://fontsource.org/fonts/instrument-serif) regular and italic and [Bricolage Grotesque](https://fontsource.org/fonts/bricolage-grotesque) variable. Fontsource packages used for this review were @fontsource/instrument-serif 6.0.0 and @fontsource-variable/bricolage-grotesque 6.0.1. Both packages include the SIL Open Font License 1.1. Copyright and full notices are included in the prototype stylesheet. Use platform fallbacks for missing glyphs and review localized text before release.
- Reserve deep navy for primary actions, sky blue for icon backgrounds and selection, and gold for ornament. Keep a dark focus outline with white separation. The illustrated symbol and use of the church name require review before distribution.

## Visual tokens

| Use | Foreground / surface | Calculated contrast |
| --- | --- | --- |
| Main text | `#0E1A33` / warm paper `#F5F1E8` | 15.34 to 1 |
| Supporting copy | `#4F5A70` / paper | 6.15 to 1 |
| Primary action | White / midnight `#06142E` | 18.30 to 1 |
| Interactive edge | `#757D92` / white or paper | 4.11 or 3.65 to 1 |
| Keyboard focus | `#0B4892` / paper | 7.91 to 1 |
| Correction or error | `#A80D15` / `#FBE9E3` | 6.54 to 1 |
| Attention | `#704206` / `#FFF0D7` | 7.57 to 1 |

Keep normal text at least 4.5 to 1, large text and essential non-text boundaries at least 3 to 1. Navy links and italic text use `#0B4892`. The sky wash is `#D9EFFF`, the red marker `#D0101A` and the decorative gold `#E8961E`. The light divider `#DDD5C4` is decorative only. Sky and amber icon circles indicate different methods with equal action styling. Pair icons with visible verbs. Respect system high contrast. Recheck every theme and interaction state independently.

| Token | Specification |
| --- | --- |
| Type | Bricolage Grotesque for controls and body, Instrument Serif for short headings. Base 16/24, supporting 15/22, action 16/24 semibold, section 30–42, page title 42–67. Display welcome 40–90. Use relative sizing, system scaling and localized fallback. |
| Spacing | 4-unit base. Related content 8, controls 12–16, groups 20–24, page sections 32. Keep 18–24 side margins on compact screens. Limit paragraphs to 66 characters per line where possible. |
| Shape | 12 radius for fields, pill-shaped actions, 18 for groups and 26 for wide welcome artwork. White surfaces and borders on warm paper. Avoid floating layers on the kiosk. |
| Touch and focus | At least 48 × 48 logical units, primary actions at least 56 high, kiosk choices at least 80 high. Allow wrapping. Use a visible 3-unit focus ring with a 4-unit contrast gap. Never clip the ring. |
| Motion | No looping or automatic camera motion. Use immediate state changes in the prototype. In production allow short opacity changes up to 150 ms, none under reduced motion. Never depend on sound, vibration or animation. |

## Responsive behavior

Use available width and text scale, independent of device identity. The preview uses 46 rem and 58 rem transitions, about 736 and 928 CSS pixels at default browser sizing. The equivalent native thresholds must be reviewed on hardware.

| Surface | Narrow or enlarged text | Wider layout |
| --- | --- | --- |
| Staff | One task at a time. Compact navigation to Today, People, Services and More. A selected profile opens a separate detail view. | Tablet portrait shows service summary and actions when both fit. Landscape permits a navigation rail and list/detail pair. Preserve selected record and draft on rotation when still authorized. |
| Kiosk | One column. Welcome copy above illustration. Equal QR and volunteer actions. Scroll the whole view when text grows. | Full-screen canvas, service details followed by paired choices. Keep the same reading order. Leave staff sign-in visible without disclosing a roster. |
| Administration | Navigation wraps above content. Render each report row as a labeled group with column associations. Move filters to a dedicated sheet if needed. | Sidebar and constrained main column up to 1104 units combined. Captioned, sortable report tables with named filters, freshness and separate disputed counts. |
| Forms and dialogs | Labels above inputs. Let the keyboard push the focused field into view. Prefer a full page at high scale. Avoid fixed overlays. | Constrain a single task to about 704 units. Use two columns only for related comparisons. Put confirmation after the summary. |

## Interaction contract

- **Navigation.** Provide a single page heading, visible current scope and a predictable Back or Cancel. Entering a new task focuses the heading. On return restore the triggering control. Clear private navigation history on kiosk entry, lock and completed handoff. Back on an idle kiosk stays public. Staff exit requires reauthentication. A web skip link bypasses repeated navigation.
- **Inputs.** Persistent visible labels, purpose, required indicator in words, appropriate input type and accessible hint. No placeholder-only labels. Allow password managers and paste. Validate on submission, focus a linked summary, associate inline errors and keep safe entries. Never retain a passphrase or camera buffer after cancellation. Long names wrap fully in private review.
- **Selection.** Single selection uses a labeled radio group with arrow keys. Keep opt-in initially unchecked and voluntary. Show assigned service, campus and local time before opening a kiosk. A scan or search result requires confirmation. Declare selection in text and to assistive technology.
- **Buttons.** Provide normal, hover, focus, pressed, busy, disabled and failure states. Preserve labels on press. Explain disabled actions adjacent to the control. Hide ungranted sensitive actions. Prevent a second submission while saving. Never disable staff help solely because connectivity or a camera is unavailable.
- **Feedback.** Announce routine updates once through a polite status region or native equivalent. Use an alert for an actionable blocking failure. Do not announce hidden identity, codes, scores or consent to the queue. Stop speaking prior feedback when a session resets. A success announcement must follow durable commit.
- **Keyboard and assistive access.** Tab and Shift+Tab follow reading order, Enter activates a link, Enter or Space activates a button. Use native controls. Trap focus only in a true modal, start destructive dialogs on the safe action, Escape cancels and focus returns to the opener. Offer buttons for every gesture. No color-only state, drag-only control, required audio, forced orientation or camera-only path.
- **Privacy and time.** D03 must set staff lock and kiosk timeout policies. Warn before idle reset with an accessible extension and immediate Finish. Allow time to hear feedback. On interruption stop camera and invalidate pending proof. Mask private data immediately on backgrounding. On return to kiosk always start neutral. A reset cannot discard a committed record or claim an uncertain save failed.

## Content guide

Lead with what happened and the next safe action. Use “check in” as a verb and “check-in” as a noun. Say “service” and show the full local date and time. Avoid blame, face scores, identity certainty, absence labels and pressure to register. Public copy must remain safe when spoken aloud.

| Situation | Recommended copy | Primary next step |
| --- | --- | --- |
| No phone | “A volunteer can check you in by name.” | Ask a volunteer |
| Offline save | “Your check-in was saved on this device.” | Done |
| Duplicate | “You’re already checked in for this service.” | Done |
| Interrupted write | “We need to check the last save before trying again.” | Get staff help |
| Unsuccessful verification | “We couldn’t complete this check. You can still check in another way.” | Scan QR code or ask a volunteer |
| Managed delay | “Saved here. Waiting to sync.” | Review pending work in staff mode |
| Partial report | “One tablet is offline. These totals may change.” | View device status |
| Withdrawal | “Removed on this device. Other devices may still be offline.” | Confirm remaining devices privately |

The consent preview is illustrative. The church must supply the approved purpose, notice version, expiry, local processing description, withdrawal route, disconnected limits and contact before collecting an opt-in. A missing notice blocks capture.
