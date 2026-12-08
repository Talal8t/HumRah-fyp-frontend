# HumRah — Errors, contract gaps and required fixes

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

## Classification

No critical defect was demonstrated. A confirmed source/contract limitation is not automatically a reproduced user-visible bug. AUD-07 andAUD-14 are suspected runtime risks. Several other entries confirm a configuration/contract/timeout/platform fact while explicitly leaving its runtime consequence unverified. Recommended changes below were NOT applied. Do not fix a harmless warning or suspected race without checking its real path.

| ID | Module | Severity | Verification | Blocks |
| --- | --- | --- | --- | --- |
| AUD-01 | Startup/schema guards | High | CONFIRMED source configuration gap; no exploit reproduced | Live readiness for all lectures; does not prevent designing read-only Lecture82. |
| AUD-02 | Database parity | Medium | CONFIRMED read-only metadata difference | Lecture81 deployment parity review; no evidence of missing main column. |
| AUD-03 | Lecture80 route reconstruction | High | CONFIRMED contract gap; resulting failed edit NOT runtime reproduced | Lecture80 limited editor is BLOCKED until preservation strategy is agreed and tested. |
| AUD-04 | Lecture81 stale trip saves | Medium | CONFIRMED absence of client revision contract; lost-update outcome is a source-derived risk, not a live reproduced defect | Lecture81 stale-data requirement needs correction; existing serial/lock protections must remain. |
| AUD-05 | Lecture82 response composition | Medium | CONFIRMED DTO scope limitation, not an authorization defect | Lecture82 READY WITH MINOR CORRECTIONS for minimal scope; rich absent fields are not ready by assumption. |
| AUD-06 | Booking seat history | Medium | CONFIRMED current-seat projection limitation | Lecture82 wording/data-source choice; no schema change required for honest minimal UI. |
| AUD-07 | Legacy screen account isolation | Medium | SUSPECTED runtime privacy risk; no cross-account exposure demonstrated | Use expected-session checks in Lectures80–82; older profile risk remains unverified. |
| AUD-08 | Driver invitation timeout | Medium | CONFIRMED timeout selection; actual timeout failure NOT reproduced | P1 stability verification; relevant to editor/request races, not a reason to weaken backend checks. |
| AUD-09 | Offline Web map | High | CONFIRMED installed plugin source dependency; cold-cache runtime NOT executed | Lecture83 offline-Web sign-off; does not prove Android failure. |
| AUD-10 | Web document uploads | Medium | CONFIRMED native-file-path dependency; browser upload NOT executed | Lecture83 Web acceptance; native behaviour remains separately testable. |
| AUD-11 | Live integration environment | High | CONFIRMED current connectivity limitation | Runtime sign-off for Lectures80–83; read-only implementation planning can proceed. |
| AUD-12 | Private/debug logging | Medium | CONFIRMED raw response logging; actual disclosure NOT demonstrated | Lecture83 cleanup; new screens should not copy this pattern. |
| AUD-13 | Static analysis/build warnings | Low | CONFIRMED warnings, not confirmed runtime exceptions | Lecture83 quality task; no blocker to read-only82 design. |
| AUD-14 | Booking details read consistency | Low | SUSPECTED concurrent-read presentation risk; no inconsistency reproduced | Does not block minimal Lecture82; keep limitation explicit. |

## AUD-01 — Startup/schema guards

| Required issue field | Finding |
| --- | --- |
| Module | Startup/schema guards |
| Severity | High |
| Verification status | CONFIRMED source configuration gap; no exploit reproduced |
| Frontend path/line | No frontend change caused this; ApiConfig selects the existing API |
| Backend path/line | [Program.cs:62](<D:/fyp_Humrah/fyp_Humrah/Program.cs:62>),70,76,91,98 |
| Relevant database | AuthSession/AuthRefreshToken, RideMessage, Vehicle/DriverDocument, ShareRide and main schema |
| Current behaviour | Schema guard classes exist but their invocation lines are commented. TestEnvironmentGuard remains active. |
| Expected behaviour | Startup enforcement must accurately match the approved schema before a deployment/stability sign-off. |
| Root cause | Previously commented startup calls; source existence was being confused with active enforcement. |
| Reproduction/verification steps | Inspect the cited [Program.cs:1](<D:/fyp_Humrah/fyp_Humrah/Program.cs:1>) lines. Do not uncomment them merely to make the audit pass. |
| Data-flow impact | Schema-dependent optional features can start without those validations. |
| Other affected modules | Authentication, messaging, vehicles, sharing, deployment |
| Recommended correction | Review the actual main/test schema and guard expectations in a separate narrow task; restore intended enforcement without bypassing restrictions or applying unapproved DDL. |
| Required regression tests | Guarded Testing startup; wrong catalog/identity rejection; expected approved main metadata; feature-flag failure paths. |
| Lecture80/81/82 blocking | Live readiness for all lectures; does not prevent designing read-only Lecture82. |

## AUD-02 — Database parity

| Required issue field | Finding |
| --- | --- |
| Module | Database parity |
| Severity | Medium |
| Verification status | CONFIRMED read-only metadata difference |
| Frontend path/line | [ridertripplan.dart:1](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:1>) (flexibility input); new editor not present |
| Backend path/line | Models/[RiderTripPlan.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RiderTripPlan.cs:1>); Data/[customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>); [RiderTripPlanService.cs:348](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:348>) |
| Relevant database | RiderTripPlan |
| Current behaviour | Application column definitions match, but Testing additionally has CK_RiderTripPlan_FlexibilityNonnegative. |
| Expected behaviour | Document intentional differences and do not extrapolate Testing constraint protection to main. |
| Root cause | Existing proposed/rehearsed flexibility constraint differs between catalogs. |
| Reproduction/verification steps | Compare current sys.check_constraints names; test-only constraint is returned. |
| Data-flow impact | Testing can reject direct invalid writes differently from main; service validation is a separate protection. |
| Other affected modules | Trip creation/editing, matching, schema guards |
| Recommended correction | Keep service validation. Review the intended constraint separately; do not execute proposed SQL in this audit. |
| Required regression tests | Negative/zero/maximum flexibility through APIs and direct constraint tests only in isolated Testing. |
| Lecture80/81/82 blocking | Lecture81 deployment parity review; no evidence of missing main column. |

## AUD-03 — Lecture80 route reconstruction

| Required issue field | Finding |
| --- | --- |
| Module | Lecture80 route reconstruction |
| Severity | High |
| Verification status | CONFIRMED contract gap; resulting failed edit NOT runtime reproduced |
| Frontend path/line | [driver_ride_service.dart:233](<D:/fyp/lib/services/driver_ride_service.dart:233>); [driverridedetails.dart:1](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:1>); no editor/service update method exists |
| Backend path/line | [DriverRideService.cs:224](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:224>),259,843; [DriverRideResponseDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/DriverRideResponseDto.cs:1>) |
| Relevant database | RideShare, Stopover, JourneyPreference, RideSeat |
| Current behaviour | PUT requires a full PublishRideRequestDto plus RowVersion, recalculates OSRM, and matches geometry. GET returns geometry but not original selectedRouteIndex/baselineRouteIndex; those indexes are not stored on RideShare. |
| Expected behaviour | A limited metadata editor must preserve the existing route/vehicle/preferences/group identity without guessing or silently rerouting. |
| Root cause | Full publication contract reused for update; route-choice metadata is not round-tripped. |
| Reproduction/verification steps | Publish a nonzero alternative with stops in isolated Testing, discard draft, retrieve GET and attempt to reconstruct PUT using only its response. Repeat after OSRM ordering/data changes. |
| Data-flow impact | A guessed baseline can fail409/corridor validation; a silently substituted route would alter commitments. |
| Other affected modules | Matching, requests, seats, costs, group occurrences |
| Recommended correction | Before Lecture80, define a narrowly compatible update path that preserves persisted route/vehicle/preferences/group fields for limited edits; do not require new schema or relax geometry checks. If full rerouting is retained, require explicit fresh preview and exact selection rather than pretending it is a limited editor. |
| Required regression tests | Nonzero alternative, stops, reordered alternatives, route drift, group schedule, concurrent request, RowVersion conflict; assert unchanged geometry/distance/vehicle/preferences/group. |
| Lecture80/81/82 blocking | Lecture80 limited editor is BLOCKED until preservation strategy is agreed and tested. |

## AUD-04 — Lecture81 stale trip saves

| Required issue field | Finding |
| --- | --- |
| Module | Lecture81 stale trip saves |
| Severity | Medium |
| Verification status | CONFIRMED absence of client revision contract; lost-update outcome is a source-derived risk, not a live reproduced defect |
| Frontend path/line | [rider_trip_plan_service.dart:1](<D:/fyp/lib/services/rider_trip_plan_service.dart:1>); no trip editor exists |
| Backend path/line | [RiderTripPlanService.cs:170](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:170>)-237; [CreateTripPlanDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/CreateTripPlanDto.cs:1>); Models/[RiderTripPlan.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RiderTripPlan.cs:1>) |
| Relevant database | RiderTripPlan, JourneyPreference |
| Current behaviour | User/TripPlan locks and Serializable transactions protect edits against requests/acceptance, but PUT has no RowVersion, expected revision or expected original field snapshot. |
| Expected behaviour | Two devices editing the same original plan must not silently overwrite a newer save if stale-save protection is required. |
| Root cause | Serialization orders transactions but does not express which client version was edited. |
| Reproduction/verification steps | Load the same active no-request plan on two isolated clients; save different changes from A then stale B. Record whether both succeed. |
| Data-flow impact | Last-writer-wins can overwrite newer plan/preferences; this is distinct from booking corruption, which request-history rules protect. |
| Other affected modules | Matching, invitations, consent, trip UI |
| Recommended correction | For Lecture81 define a simple expected-original snapshot/hash comparison under existing locks, without a migration. Return409 on changed data; do not claim a frontend-only refetch closes the race. |
| Required regression tests | Two-device stale update, edit-versus-request/invitation/acceptance, hidden/resumed form, invalid and expired plan. |
| Lecture80/81/82 blocking | Lecture81 stale-data requirement needs correction; existing serial/lock protections must remain. |

## AUD-05 — Lecture82 response composition

| Required issue field | Finding |
| --- | --- |
| Module | Lecture82 response composition |
| Severity | Medium |
| Verification status | CONFIRMED DTO scope limitation, not an authorization defect |
| Frontend path/line | [booking_service.dart:58](<D:/fyp/lib/services/booking_service.dart:58>); [driverbookings.dart:1](<D:/fyp/lib/Screens/Driver/driverbookings.dart:1>); [ridermytrips.dart:1](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1>); journey screens |
| Backend path/line | [BookingService.cs:597](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:597>)-735; [BookingResponseDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Booking/BookingResponseDto.cs:1>) |
| Relevant database | RideBooking, RideRequest, RideCostCalculation |
| Current behaviour | Individual booking DTO includes IDs/status/locations/times/current seats/agreed-current-final amounts and canCancel, but lacks rideStatus, cancellation reason/time, lifecycle action flags and rating eligibility. |
| Expected behaviour | A new detail screen must display only provided information and use existing authorized supplementary APIs for richer sections. |
| Root cause | Existing DTO is a booking/fare projection, not an aggregate of every related module. |
| Reproduction/verification steps | Inspect BookingResponseDto and its mapping; do not assume absent JSON fields. |
| Data-flow impact | Invented fields/casts or inferred permissions could show wrong state/actions. |
| Other affected modules | History, journey, request details, ratings |
| Recommended correction | Keep a minimal read-only screen; add BookingService.getById and optionally compose lifecycle/rating status by returned IDs. Render unavailable nullable data honestly; do not duplicate server rules. |
| Required regression tests | Driver/rider/outsider, canceled/complete/active states, nullable fare/times, supplementary API denied/unavailable, refresh after navigation. |
| Lecture80/81/82 blocking | Lecture82 READY WITH MINOR CORRECTIONS for minimal scope; rich absent fields are not ready by assumption. |

## AUD-06 — Booking seat history

| Required issue field | Finding |
| --- | --- |
| Module | Booking seat history |
| Severity | Medium |
| Verification status | CONFIRMED current-seat projection limitation |
| Frontend path/line | Future booking details; existing [driverbookings.dart:1](<D:/fyp/lib/Screens/Driver/driverbookings.dart:1>) |
| Backend path/line | [BookingService.cs:656](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:656>)-667 |
| Relevant database | RideSeat, RideBooking |
| Current behaviour | SeatNumbers selects seats whose current BookingId equals the booking. Cancellation/no-show seat release can remove that association. |
| Expected behaviour | Do not label an empty current seat list as proof that a historical booking never had seats, or invent original allocated seat numbers. |
| Root cause | Current allocation projection is not an immutable seat-history snapshot. |
| Reproduction/verification steps | Read a booking before and after an isolated cancellation releasing seats; inspect seatNumbers. |
| Data-flow impact | Historical presentation can mislead if the UI describes current allocations as original allocations. |
| Other affected modules | Booking details/history, cancellation |
| Recommended correction | Label current allocated seats and show released/unavailable where appropriate. Recover original history only from existing trustworthy evidence, not a guessed request preference. |
| Required regression tests | Cancel/no-show/released seats, completed bookings and reallocation. |
| Lecture80/81/82 blocking | Lecture82 wording/data-source choice; no schema change required for honest minimal UI. |

## AUD-07 — Legacy screen account isolation

| Required issue field | Finding |
| --- | --- |
| Module | Legacy screen account isolation |
| Severity | Medium |
| Verification status | SUSPECTED runtime privacy risk; no cross-account exposure demonstrated |
| Frontend path/line | [profilescreen.dart:93](<D:/fyp/lib/Screens/Common/profilescreen.dart:93>)-145; older profile/account display screens |
| Backend path/line | ProfileController/ProfileService ownership; ProtectedApiService session binding |
| Relevant database | User, EmergencyContact, UserPreference |
| Current behaviour | ProfileScreen caches its result and checks mounted; it does not pin screen lifetime to the opening session or observe foreground account changes like newer group/safety screens. |
| Expected behaviour | Cross-tab/logout/account changes should clear old private cached content and prevent a stale form acting in another account. |
| Root cause | Request-level session binding does not itself invalidate a previously rendered screen or anchor a new request to the screen-opening account. |
| Reproduction/verification steps | Open profile in two browser tabs, change account/session in one, resume the other; also try an old edit form. No test was performed here. |
| Data-flow impact | Potential stale private display or unintended current-account form submission. |
| Other affected modules | Profile/account, all new editors/detail screens |
| Recommended correction | Test first; apply existing expectedSessionId/generation/foreground-clear pattern where reproduced. Do not introduce a new state framework. |
| Required regression tests | Account A→B, logout, resume, outstanding request and old form submission. |
| Lecture80/81/82 blocking | Use expected-session checks in Lectures80–82; older profile risk remains unverified. |

## AUD-08 — Driver invitation timeout

| Required issue field | Finding |
| --- | --- |
| Module | Driver invitation timeout |
| Severity | Medium |
| Verification status | CONFIRMED timeout selection; actual timeout failure NOT reproduced |
| Frontend path/line | [driver_invitation_service.dart:11](<D:/fyp/lib/services/driver_invitation_service.dart:11>)-21,59-63 |
| Backend path/line | [RideRequestService.cs:97](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:97>)-108 |
| Relevant database | RideRequest, RideCostCalculation |
| Current behaviour | sendInvitation POST uses ordinary10s while matching can require route work; getSentInvitations uses routing45s. |
| Expected behaviour | Slow mutation budgets should reflect backend work while keeping ambiguous-write reconciliation. |
| Root cause | Slow override applied to list call, not invitation POST. |
| Reproduction/verification steps | Delay isolated routing beyond10s without failing it, send invitation, then query outgoing requests before retry. |
| Data-flow impact | Client can report an unconfirmed invitation that may have committed. |
| Other affected modules | Matching, requests, fare consent |
| Recommended correction | After reproduction align the POST's bounded timeout with actual route work and retain authoritative reconciliation; never blindly resend. |
| Required regression tests | Slow valid OSRM, response lost after commit, one invitation/notification, unchanged agreement. |
| Lecture80/81/82 blocking | P1 stability verification; relevant to editor/request races, not a reason to weaken backend checks. |

## AUD-09 — Offline Web map

| Required issue field | Finding |
| --- | --- |
| Module | Offline Web map |
| Severity | High |
| Verification status | CONFIRMED installed plugin source dependency; cold-cache runtime NOT executed |
| Frontend path/line | [map_style_service.dart:1](<D:/fyp/lib/services/map_style_service.dart:1>); [offline_map.dart:1](<D:/fyp/lib/widgets/offline_map.dart:1>); installed maplibre_gl_web js_loader.dart |
| Backend path/line | Local static maps and TilesController |
| Relevant database | Local MBTiles, not SQL Server |
| Current behaviour | Map assets are local, but MapLibre Web JS/CSS default to unpkg URLs. |
| Expected behaviour | Cold-cache browser operation without Internet requires locally available engine assets too. |
| Root cause | Default Web plugin engine loader remains external. |
| Reproduction/verification steps | Empty browser cache and disable Internet while local API is reachable; observe engine asset requests. |
| Data-flow impact | Browser map can fail before local tiles load; native Android is a separate path. |
| Other affected modules | All Web map/planning/journey flows |
| Recommended correction | If Web offline is in scope, explicitly package compatible engine assets and verify cold-cache behaviour in a separate implementation task. |
| Required regression tests | Cold/warm cache, Internet off with backend reachable, glyph/sprite/tiles rendering. |
| Lecture80/81/82 blocking | Lecture83 offline-Web sign-off; does not prove Android failure. |

## AUD-10 — Web document uploads

| Required issue field | Finding |
| --- | --- |
| Module | Web document uploads |
| Severity | Medium |
| Verification status | CONFIRMED native-file-path dependency; browser upload NOT executed |
| Frontend path/line | [api_service.dart:227](<D:/fyp/lib/services/api_service.dart:227>); verification/vehicle upload screens |
| Backend path/line | DriverVerification/DriverVehicles multipart controllers |
| Relevant database | DriverDocument, Vehicle, private file storage |
| Current behaviour | postMultipart uses MultipartFile.fromPath, which expects a native filesystem path. |
| Expected behaviour | Web picker uploads require an appropriate byte-based path without relaxing server file checks. |
| Root cause | Native upload helper reused across platforms. |
| Reproduction/verification steps | Attempt a driver/vehicle submission from a browser with its selected file. |
| Data-flow impact | Web verification/publication eligibility can be blocked despite successful compilation. |
| Other affected modules | Verification, vehicles, ride publication |
| Recommended correction | When Web is a supported target, reuse byte-upload patterns and existing file validation; do not upgrade dependencies automatically. |
| Required regression tests | Native/Web upload, wrong MIME/size/owner, failed upload rollback. |
| Lecture80/81/82 blocking | Lecture83 Web acceptance; native behaviour remains separately testable. |

## AUD-11 — Live integration environment

| Required issue field | Finding |
| --- | --- |
| Module | Live integration environment |
| Severity | High |
| Verification status | CONFIRMED current connectivity limitation |
| Frontend path/line | ApiConfig/ProtectedApiService; all authenticated flows |
| Backend path/line | Ports5275 and5285; TestEnvironmentGuard active in source |
| Relevant database | All application tables; SQL connections themselves succeeded |
| Current behaviour | Main/Testing HTTP probes could not establish responses. OSRM5000 returned200. No authenticated API/SignalR or physical-device journey was executed. |
| Expected behaviour | Runtime readiness needs guarded API availability and actual two-client/role tests. |
| Root cause | API processes unavailable at audit time; precise process/startup cause not established. |
| Reproduction/verification steps | Read-only /openapi/v1.json and API probes in diagnostic log. |
| Data-flow impact | Source/test success cannot certify live persistence, authorization or events. |
| Other affected modules | All modules and implementation acceptance |
| Recommended correction | Use existing isolated startup/secret-loading and guards; never substitute main writes or disable protections. Recheck device/network separately. |
| Required regression tests | Guarded5285 startup, unauthorized401, owner/outsider reads, mutation rollback, SignalR and device smoke. |
| Lecture80/81/82 blocking | Runtime sign-off for Lectures80–83; read-only implementation planning can proceed. |

## AUD-12 — Private/debug logging

| Required issue field | Finding |
| --- | --- |
| Module | Private/debug logging |
| Severity | Medium |
| Verification status | CONFIRMED raw response logging; actual disclosure NOT demonstrated |
| Frontend path/line | [driver_document_service.dart:89](<D:/fyp/lib/services/driver_document_service.dart:89>); [profile_service.dart:491](<D:/fyp/lib/services/profile_service.dart:491>); [driver_ride_service.dart:162](<D:/fyp/lib/services/driver_ride_service.dart:162>) |
| Backend path/line | Authorized document/profile/cost response producers |
| Relevant database | DriverDocument, UserPreference, RideCostCalculation |
| Current behaviour | Some services print full response bodies/metadata instead of only status and trace context. |
| Expected behaviour | Do not log private document metadata, credentials or unnecessary account payloads. |
| Root cause | Temporary debugging statements retained. |
| Reproduction/verification steps | Inspect cited debugPrint calls; do not reproduce by exposing real private records. |
| Data-flow impact | Sensitive metadata can reach development logs. |
| Other affected modules | Privacy, diagnostics, sharing of logs |
| Recommended correction | Redact/remove body logging in a later narrow cleanup; retain safe status/trace diagnostics. |
| Required regression tests | No raw token/private body in logs; errors remain diagnosable. |
| Lecture80/81/82 blocking | Lecture83 cleanup; new screens should not copy this pattern. |

## AUD-13 — Static analysis/build warnings

| Required issue field | Finding |
| --- | --- |
| Module | Static analysis/build warnings |
| Severity | Low |
| Verification status | CONFIRMED warnings, not confirmed runtime exceptions |
| Frontend path/line | [profilescreen.dart:166](<D:/fyp/lib/Screens/Common/profilescreen.dart:166>); [drawer.dart:8](<D:/fyp/lib/widgets/drawer.dart:8>); [stopoversheet.dart:56](<D:/fyp/lib/widgets/stopoversheet.dart:56>); full analyzer log |
| Backend path/line | Models/[fyp_HumrahContext.cs:77](<D:/fyp_Humrah/fyp_Humrah/Models/fyp_HumrahContext.cs:77>); [DriverVerificationService.cs:33](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs:33>) |
| Relevant database | Vehicle; configuration/mapping |
| Current behaviour | Flutter50 findings:3 warnings/47 infos, no errors. Backend2 warnings/0 errors. ModelYear is validated before BuildVehicle, so CS8629 is not proof of a reachable null exception. |
| Expected behaviour | Keep warnings transparent and avoid speculative fixes or schema rescaffolding. |
| Root cause | Unused members/import, brace/print lints, scaffold #warning and nullable flow across helper boundary. |
| Reproduction/verification steps | Actual analyze/build commands in report10. |
| Data-flow impact | Maintainability/diagnostic noise; no compile blocker established. |
| Other affected modules | Quality/release |
| Recommended correction | Proportionate cleanup after behaviour acceptance. Keep connection values out of reports; do not weaken validation to silence warnings. |
| Required regression tests | Analyze/build and existing71 Flutter tests; driver ModelYear validation. |
| Lecture80/81/82 blocking | Lecture83 quality task; no blocker to read-only82 design. |

## AUD-14 — Booking details read consistency

| Required issue field | Finding |
| --- | --- |
| Module | Booking details read consistency |
| Severity | Low |
| Verification status | SUSPECTED concurrent-read presentation risk; no inconsistency reproduced |
| Frontend path/line | Future booking details screen |
| Backend path/line | [BookingService.cs:602](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:602>)-735 |
| Relevant database | RideBooking, RideShare, RideRequest, RideSeat, RideCostCalculation |
| Current behaviour | GetByIdAsync performs separate AsNoTracking reads without one explicit read transaction. |
| Expected behaviour | A detail view should handle a concurrent cancellation/settlement without claiming every field is an atomic snapshot. |
| Root cause | Simple multi-query projection under normal isolation. |
| Reproduction/verification steps | Read details repeatedly while an isolated participant cancels/completes; compare status, seats and fare. |
| Data-flow impact | Transient mixed presentation is possible; endpoint does not write or authorize lifecycle actions. |
| Other affected modules | Details/history refresh |
| Recommended correction | For minimal UI refresh after actions and trust server action validation. Add a consistent server projection only if an actual required inconsistency is demonstrated. |
| Required regression tests | Concurrent read/cancel/settle plus refresh/navigation return. |
| Lecture80/81/82 blocking | Does not block minimal Lecture82; keep limitation explicit. |

## Confirmed healthy comparisons (avoid unnecessary fixes)

- ProfileScreen uses SafetySecurityScreen and the incident centre is a different class; no duplicated public screen class or current import/constructor analyzer error was found.
- All71 Flutter tests pass; the old splash failure is superseded. This audit did not edit its already-modified test.
- GroupService correct routes/verbs and200/204 parsing match GroupsController. Monday1/Sunday64 and Pakistan TimeOnly/date conversion agree.
- Report submit status and history reportStatus are different valid contracts; SafetyCentre reads reportStatus correctly.
- Driver departure helpers already handle unzoned storedUTC; trip/booking helpers stamp UTC. Do not “fix” them by double timezone conversion.
- Booking canCancel and lifecycle CanCancelBooking agree on predepartureConfirmed/not-picked-up conditions.
- Publication uncertain result, SOS stableUUID retry, issue unconfirmed lock and share-history review already prevent blind repeated writes in those UI paths.
- Main/test application column definitions match; no missing rider flexibility column was found. The difference is a check constraint name.
- Read-only scans showed0 checked FK orphans, duplicate seat/booking keys, negative amounts, selected invalid lifecycle states, and legacy bookings missing request links. No row/schema repair is justified from these results.

## Work intentionally excluded

Do not add emergency calling, device-session-management UI, phone-number group invites or an admin panel. Preserve existing backend session operations and honest safety recordkeeping. Do not use this audit as permission to change fares, relax edits, migrate a schema, install packages or redesign UI.
