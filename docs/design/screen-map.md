# Screen map and interaction flows

[Walkthrough](walkthrough.html) · [Design system](../design-system.md) · [Tests](../test-matrix.md) · [Approval boundaries](../approvals.md)

Open the HTML file locally and choose **Screen guide**. The names in backticks are review anchors, not application routes. The [phone welcome](phone.png) and larger layouts use the same DFCCI visual direction. The 62 screens include the guide and a state sampler. Each linked branch is independent. A reviewer can revisit earlier examples without updating any sample totals. No production kiosk may offer this navigation.

## Screen inventory

| Surface and anchors | Entry, task and exit | Case coverage |
| --- | --- | --- |
| First use · `setup`, `admin`, `recovery`, `pair` | Choose standalone, confirm church, campus and zone, establish individual administrator and recovery custody. Alternatively redeem an approved managed grant. Never replace an independent register silently. | T01–T02, T32 |
| Staff entry · `staff`, `lock`, `home`, `settings` | Authenticate to leave kiosk or begin private lookup. Show assigned service, directory and role-filtered tools. Device settings group staff, recovery, consent policy, permissions and connectivity. Lock on exit. | T02–T03, T15–T16 |
| People · `people`, `lookup`, `namesakes`, `detail`, `edit` | Search by code/name, resolve namesakes privately, view or amend a scoped profile. Convert visitor to member on the same ID. Deactivation requires confirmation and preserves history. | T04–T07 |
| Registration · `member`, `register`, `profile`, `registered`, `qrissue` | Explain registration, obtain agreement, collect minimum fields, check for duplicate, save, then offer card or manual route. Card replacement invalidates prior token. Cancel leaves no partial entry. | T04–T07 |
| Worship · `schedule`, `service`, `closed` | Select or create a one-off or recurring schedule. Preview occurrence, local date, campus, time zone and check-in window. Open kiosk only on assigned active service. Close or cancel from authenticated workspace. | T08–T10 |
| Supervised kiosk · `welcome`, `scan`, `confirm`, `denied`, `assist`, `manual` | Public welcome is the start and end of every interaction. Camera explanation immediately precedes a deliberate scan. Denial leads directly to staffed lookup. Never expose the search to the public. | T06–T07, T11, T15–T17 |
| Outcomes · `saved`, `duplicate`, `failed` | Announce a neutral local result, clear identity and return to welcome. A lost acknowledgement requires a lookup of the existing record before retry. | T12–T13 |
| Private face · `optin`, `enroll`, `capture`, `enrolled`, `withdraw`, `revoked` | Available only with separate approval and grants. Check eligibility and notice, obtain active choice and start a private session. Withdrawal needs no camera. | T25–T27, T30–T31 |
| Optional attendance · `face-kiosk`, `face-identity`, `face-qr`, `permission`, `verify`, `face-saved`, `fallback` | Open the three-choice preview, select one identity using a code or QR, then explicitly start verification. Offer confirmation without face. Recheck permission at save. Uncertainty returns immediate alternatives. | T28–T31 |
| History · `history`, `correct`, `reversed`, `export`, `exported` | Show scoped attendance list and service/date filters. Review person, reason and effect before correction. Preview approved CSV fields and recipient. A denied export creates no file. | T14, T18–T21 |
| Recovery · `restore`, `backup`, `quarantine` | Administrator selects protected destination or stages restore. Verify source, version, church, key, current deletion record and counts. On failure preserve live data. Fresh enrollment after replacement. | T22–T24, T40 |
| Managed status · `pending`, `expired`, `conflict` | Show last refresh, local pending count, renewal and unresolved conflicts. Preserve disputed edits for adjudication. No implicit override. | T33–T38 |
| Web · `web`, `portal`, `webservices`, `webpeople`, `report`, `websettings` | Staff sign-in, overview, services, directory, attendance, reports, devices, settings and audit. Reuse scoped correction/export review patterns. Aggregate readers have no row or export access. Sign out clears views. | T03, T18–T21, T39 |
| Review only · `guide`, `states` | Jump to independent samples, including empty, loading, input error and connectivity failure. Omit from live releases. | T16–T17 |

## Layout wireframes

| Screen | Header | Main content in reading order | Completion |
| --- | --- | --- | --- |
| [Staff tablet](staff.png) | Brand and connectivity | Day, campus, selected occurrence beside staff tasks | Review service or open authorized task |
| [Phone manual review](manual.png) | Staff-only context | Person and code, service, time, campus | Confirm, change person or cancel |
| [Three-choice preview](face-kiosk.png) | Offline and face preview label | Equal face, QR and manual choices. Enrolled adults select one profile first. | Confirm separately, cancel or choose a fallback. |
| [Portrait kiosk](portrait.png) | Brand and offline state | Service, welcome, date and location, choice of QR or volunteer, attendance is voluntary | Staff sign-in separated from participant choices |
| [Landscape kiosk](kiosk.png) | Same public scope | Welcome beside a gold-framed landscape above paired choices | Same order in both orientations |
| [Optional enrollment](optin.png) | Trained staff and private mode | Purpose, alternatives, notice, scope, expiry and withdrawal | Decline or explicitly opt in before camera |
| [Managed report](admin.png) | Authorized campus and local date | Navigation, freshness warning, table caption, service, time, effective total and disputes | Review dispute or check device status |

## Journey rules

1. **Offline opening.** Start clean → standalone setup → first administrator → recovery instructions → Today → review service → open kiosk. If no service exists, create a schedule first. For overlapping gatherings require selection. Closing during confirmation blocks the save and returns to the service-closed state.
2. **QR.** Welcome → choose QR → explain camera purpose → scan → confirm service → saving → saved or duplicate → clear and reset. If no permission, offer a volunteer before retry. An invalid card never opens a directory. QR processing has no face side effect.
3. **Manual or visitor.** Welcome → ask a volunteer → authenticated private lookup → disambiguate or register with permission → confirm person and gathering → commit → strip private details and return to public status. Declining registration ends without saving. Registration alone never creates attendance.
4. **Enrollment.** Staff member detail → private eligibility and notice discussion → decline or explicit opt-in → private camera start → quality checks → protected enrollment → exit. Reject a minor, unconfirmed age, missing consent or policy before capture. Stop on interruption or multiple faces. No attendance write.
5. **Verification.** In the three-choice design preview select Face check-in → sample member code or QR → review service. Eligible member selects identity first → deliberately choose face → temporary capture → one comparison → recheck consent and occurrence → commit or offer alternatives. Never launch from idle. A late result after withdrawal is discarded.
6. **Withdrawal.** Verify request privately → explain offline reach → remove without a scan → show local completion and managed propagation separately → follow up with custodian. Block use immediately even if cleanup needs repair. Preserve attendance under its own retention rule.
7. **Administration.** Scope report → inspect stale devices → review disputed changes privately → require authorized reason before resolution → reconcile effective rows → export only with grant. Keep a stale warning when coverage is unknown. Do not treat an unreachable tablet as zero pending.

## Recovery and edge states

| Trigger | Immediate visible behavior | Control and focus return |
| --- | --- | --- |
| Empty or loading | Distinguish no service, no records and no search match. Announce loading once, retain filters. | Focus the task heading, then the first valid action. Delay empty copy until load completes. |
| Invalid input or namesake | Keep safe fields and identify what must change. Never select a namesake automatically. | Focus summary then first error. Allow private review or cancellation. |
| Offline or pending | Show “Offline” and distinguish saved locally from synchronized. No blocking network prompt for local work. | Keep current task active. Managed staff can open queue details. |
| Camera denied, unavailable, poor light or multiple faces | End capture. Offer help immediately with neutral wording. Give framing instructions only for a voluntary retry. | Focus the available alternative. No compulsory retry or settings detour. |
| Timeout, rotation or background | Warn and allow extension when safe. Rotate without losing the selected service. Background stops capture and locks private views. | Reauthorize private tasks. Reset public interaction after interruption. |
| Saving, full storage or interrupted commit | Suppress repeat submit. On known rollback show no success. On ambiguous result inspect canonical key. | Staff resolve storage, recover an existing save or explicitly retry. |
| Conflict or sync error | Mark partial totals and retain local work. Explain disputed changes separately from temporary failure. | Retry only eligible errors. Staff compare both versions and may defer safely. |
| Permission expired or forbidden | Face-only expiry removes face access. Expired staff authority locks restricted work. Unauthorized web views disclose no records. | Offer QR/manual under valid staff authority, otherwise renewal and continuity procedure. |
| Corrupt, wrong-scope or stale backup | Stop before replacement. Keep prior register intact and isolate staged data. | Focus recovery instructions. Resume only after custodian verification. |

Roles, reset behavior, form validation, actual camera actions, synchronization and recovery are specified here. The sample screens do not enforce or execute them.
