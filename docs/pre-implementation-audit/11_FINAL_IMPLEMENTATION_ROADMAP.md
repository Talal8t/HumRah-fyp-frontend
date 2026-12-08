# HumRah — Final implementation roadmap

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

## Dependency-based order

Start with isolated API readiness, then Lecture82, then resolve80 and81 contract safeguards before their forms. Lecture83 verification/quality can begin now and should support all stages. The user’s current lecture80–83 meaning supersedes the old generated62–82 roadmap; do not renumber completed groups/safety/sharing as missing. Emergency calling, device-session-management UI, admin and phone invites remain excluded.

| Stage | Objective | Exact existing/new targets | Dependencies/protections | Completion criteria | Priority/effort |
| --- | --- | --- | --- | --- | --- |
| Gate0 — Verified environment and preservation | Resolve current API availability through existing guarded Testing setup, retain isolated identity and source baseline | Program.cs; Infrastructure/TestEnvironmentGuard.cs; tests/Api/Start-TestApi.ps1/Verify-Setup.ps1; ApiConfig | Do not disable guards or write main; know actual origin/device connectivity | Testing listener/unauthorized401 and restriction evidence; current71+15 passes retained | P0; environment dependent;1–3h |
| Lecture82 — Minimal booking details first | Add owner-authorized read-only individual booking view and navigation | booking_service.dart; driverbookings.dart; ridermytrips.dart; new Screens/Common/booking_details_screen.dart | Existing GET/bookings DTO and session binding; no backend/schema change required for minimal scope | Driver/rider/outsider; null/current/final labels; released seats; refresh/session change; no duplicated journey/rating logic | P1;3–5h plus live tests |
| Lecture80A — Preserve-route update design | Resolve full-PUT reconstruction vs limited editor before Flutter form | UpdateRideRequestDto.cs; DriverRideController.cs; DriverRideService.cs and tests | History/RowVersion/resource/group checks immutable; no guessed routing indexes or new schema | Unchanged stored route/vehicle/preferences/group for limited edits; contract compatibility documented | P0 blocker;3–6h design/regression |
| Lecture80B — Implement limited ride editor manually | Existing eligible scheduled own ride; intended limited fields only | driver_ride_service.dart; driverridedetails.dart; new edit_published_ride_screen.dart | 80A accepted; freshGET/originalRowVersion; backend authoritative | Field/scenario matrix report05 incl nonzero baseline/stops/group/races and loss after commit | P1;4–7h plus integration |
| Lecture81A — Stale-trip contract | Choose expected-original snapshot/hash comparison under existing locks | Create/update trip DTO contract; RiderTripPlanController/Service and tests | No migration; keep active/unexpired and all-history block; full preference comparison | Two stale clients produce409 for outdated save; request/invite/accept races preserve original consent | P0 blocker;3–5h |
| Lecture81B — Trip edit UI manually | Prefill and save same plan with unchanged omitted fields retained | rider_trip_plan_service.dart; ridermytrips.dart; ridertripplan.dart/shared inputs; new edit_trip_plan_screen.dart | 81A accepted; no invented max-pay trip field | Matrix report06 incl0 flexibility, preference retention,UTC/window, refreshed matches and account switch | P1;4–7h plus integration |
| Lecture83A — Core/public/group acceptance | Trace live two-role complete journey with fares/seats, plus group regressions | Existing APIs/scripts and planning/request/booking/lifecycle screens | GuardedTesting, correct fixtures and reproducible OSRM; no main writes | Both matching directions, history gates, private/groupfirst release and schedule/day integrity, cancellation/no-show/zero-passenger/repeat complete | P0;1–2 focused days |
| Lecture83B — Safety/sharing/realtime/privacy | Prove new implementations, do not rebuild them | group/safety/sharing service tests and screens; viewer; realtime/session/GPS services | Isolated participants+outsider; local browser/device; fake proof distinguished | SOS sameUUID, issue loss, share expiry/revoke/own location only, honest UI, notification delivery, no stale account data | P1;4–8h |
| Lecture83C — Narrow quality/platform corrections | Only reproduced privacy/timeout/platform risks and proportional warning cleanup | AUD-07–14 files; installed Web asset configuration if approved | Keep existing architecture/packages; Web scope explicit | No raw private body logs; bounded invitationPOST; native/Web uploads/maps tested separately; warnings transparently resolved | P2;3–8h depending platforms |
| Final evidence handover | Record actual commands/scenarios, untouched business invariants and remaining limits | New acceptance notes/current docs only when requested | All required previous gates; no blanket green claims | Fresh test/build output, live/device evidence, source/DB preservation and exact limitations | P1;1–2h |

## Gate decisions

| Module | Verdict | Blockers | Required corrections |
| --- | --- | --- | --- |
| Existing implementation | NOT VERIFIED | Live APIs unavailable; native/Web/device E2E not executed; guards and platform caveats | Preserve71 Flutter and15 selected backend passes; resolve startup enforcement and verify isolated workflows |
| Lecture80 — Edit Published Ride | BLOCKED | AUD-03 route-preserving limited-update contract; full-route DTO cannot be reliably reconstructed from GET alone | Specify narrow safe update semantics, immutable fields and conflict/route tests; do not weaken history gates |
| Lecture81 — Edit Rider Trip Plan | BLOCKED | AUD-04 no stale-client revision comparison; live edit/request/acceptance races not verified | Expected-original snapshot/hash comparison under existing locks; retain all-history edit block |
| Lecture82 — Booking Details | READY WITH MINOR CORRECTIONS | No screen/service method; DTO scope and current-seat labels must be respected; live ownership testing pending | Implement minimal authenticated read-only view; reuse existing journey/rating navigation; no new schema required |
| Lecture83 — Final Improvements and Regression Testing | READY | Executing final sign-off remains dependent on isolated API/device availability | Begin verification/diagnostic work now; close confirmed risks and reproduce suspected ones before fixes |

Effort is an estimate for one developer already familiar with this code, not a completion percentage or promise. Environment failures, data fixtures, real GPS/browser verification and route contract choices can extend it. Do not spend implementation effort removing server restrictions so a form can submit.

## FYP coding requirements

Use simple C#/Dart, existing services/names, StatefulWidget/StatelessWidget, setState, async/await and Navigator/MaterialPageRoute. Preserve existing Figma-inspired UI and reuse small input/detail widgets where useful. Add meaningful Roman Urdu comments for important new business rules in a later authorized implementation task. No BLoC/Riverpod/Clean Architecture migration, generic retry framework or new backend module/table is necessary. Database First, security, locks, transactions, fare algorithm, accepted terms, route commitments and seats remain authoritative.

## Exact next implementation step

After restoring the existing isolated API safely, implement Lecture82’s minimal GET-only booking detail path, beginning with D:/fyp/lib/services/booking_service.dart and BookingController.GetBooking/BookingService.GetByIdAsync at D:/fyp_Humrah/fyp_Humrah. Add expected-session response validation and a simple Common/booking_details_screen.dart, then route existing booking rows to it. Do not block this read-only coding on inventing a rich aggregate DTO; show only actual fields. Live role/privacy verification is still required before acceptance.

Before a Lecture80 form, resolve AUD-03. Before a Lecture81 form, resolve AUD-04. The audit itself implemented none of these changes.
