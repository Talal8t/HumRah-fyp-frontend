# HUMRAH — Updated Final Context after Lecture 83-A

Date: 7 December 2026, Asia/Karachi. **LECTURE 83-A COMPLETE — READY FOR LECTURE 83-B.** No 83-B implementation started. This checkpoint supersedes the old FIN-01/FIN-02 and AUD-03/AUD-04 pending wording in historical reports01–17; those reports were preserved. It does not certify all application/device scenarios.

## Latest implementation

Correct repository: D:/fyp_Humrah, existing main branch; no separate83-A branch/worktree. Flutter D:/fyp. Two controller compatibility actions now return synchronous HTTP 403 without invoking editing services:

- DriverRideController.UpdateRide, PUT /api/driver/rides/{rideId:int}: {"message":"Published rides cannot be edited. Cancel the ride and publish a new one."}
- RiderTripPlanController.UpdateTripPlan, PUT /api/rider/trip-plans/{tripPlanId:int}: {"message":"Existing trip plans cannot be edited. Cancel the trip plan and create a new one."}

Class JWT authorization and typed [FromBody] DTOs remain. Model-valid authenticated requests403; unauthenticated401; tested invalid DTO/base64 binding400 before the action. Validation was not globally suppressed. PATCH /api/driver/rides/{rideId}/details is still absent404; direct base PATCH unsupported405. No alternate current exposed edit caller exists.

Keep cancel/create/review, profiles, vehicles, preferences, contacts, groups, saved locations/routes editing unchanged. A cancelled ride/plan remains historical; a replacement has a distinct new ID and normal matching eligibility. Confirmed bookings still have no direct edit API. Allowed lifecycle/cancellation/booking operations retain their normal state/financial effects; the rule prohibits direct editing, not all legitimate journey state transitions.

## Source files changed

- D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs — UpdateRide only.
- D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs — UpdateTripPlan only.
- D:/fyp_Humrah/tests/Api/Batch04-CoreCarpooling.ps1 — owner/foreign edit403, unchanged luggage.
- D:/fyp_Humrah/tests/Api/Batch05-ModeAndBooking.ps1 — blocked/repeat edit403, unchanged origin/RowVersion; mismatched request RowVersion test no longer assumes successful edit.
- D:/fyp_Humrah/tests/Api/TripPlanCancellation.ps1 — historical edit403.
- New D:/fyp_Humrah/tests/Api/Lecture83A-CancelRepublish.ps1 — reusable guarded57-check API/SQL workflow.

IDriverRideService.UpdateRideAsync/DriverRideService.UpdateRideAsync and IRiderTripPlanService.UpdateTripPlanAsync/RiderTripPlanService.UpdateTripPlanAsync are retained unchanged, internally callable but disconnected from all current user-facing controller calls. Do not reconnect them. Shared UpdateRideRequestDto/PublishRideRequestDto/CreateTripPlanDto/CancelRideRequestDto and helpers are retained. CancelRideRequestDto shares the update DTO file and must not be deleted with it.

## Acceptance statuses

| Finding | Current status | Evidence |
| --- | --- | --- |
| FIN-01 | RESOLVED | Owner/nonowner/state/group/pending/confirmed ride attempts reject without any SQL table change |
| FIN-02 | RESOLVED | Owner/nonowner/Instant/Scheduled/cancelled/expired/pending/Matched plan attempts reject without SQL changes |
| AUD-03 | NOT APPLICABLE | Excluded driver editing cannot mutate persisted resources through current exposed APIs |
| AUD-04 | NOT APPLICABLE | Excluded plan editing cannot mutate persisted resources through current exposed APIs |
| AUD-01 | ACCEPTED FYP LIMITATION | Detailed schema guards stay commented;classes retained;TestEnvironmentGuard active |
| AUD-02 | DOCUMENTED DATABASE DIFFERENCE | Testing-only flexibility nonnegative check;main-only sysdiagrams tooling;no schema action |

## Actual fresh verification

- Updated backend build exit0, 0 errors/2 existing warnings. A separate pre-clarification baseline build also passed; it is not updated-code evidence.
- Relevant backend pure tests106PASS; SQL/provider29PASS (24 optional waypoint +5 coordination/provider/rollback). Total135selected backend cases;not the entire unfiltered suite.
- New83-A workflow57PASS/0 FAIL.26 attempts compare all 34 Testing tables before/after:19valid403policy cases, 2unauthenticated401, 3 invalid-binding400, one404limited PATCH, one405base PATCH. Every count and full-row SHA256 is unchanged, including geometry, RowVersion, children, seats, prefs, fare/consent/history.
- Cancel & Republish and Cancel & Create New Plan pass with retained old records, new IDs and matching exclusion/inclusion. Both OSRM directions, rider requests, driver invitations, acceptances, seats, group publication, journey lifecycle, Booking Details/history and fare ceilings pass.
- Updated mode/booking acceptance77PASS, including synchronized last-seat200/409, two-seat invitation booking, cancel/rebook history and stale version409.
- Updated trip cancellation29PASS, including accept-versus-cancel race, seat release, zero cancellation charge and preserved history.
- Legacy core script28PASS/2 FAIL. Its old rider preference fixture uses RIDER_QUIET_RIDE/RIDER_MAX_LUGGAGE, which exist in definitions but are outside unchanged current allowed codes. No preferences implementation/fixture policy was changed to force a pass. Separate current-contract smoke saved JOURNEY_SMOKING_ALLOWED/DRIVER_MUSIC_ALLOWED with204, read200, andSQL persistence (2 PASS). These are unrelated stale test assumptions; no pre-change runtime reproduction was performed.
- Flutter full suite82PASS. Analyzer exit1:57 existing findings, 0 errors/3 warnings/54 infos. No Flutter source changed;FIN-06 untouched.
- First new API harness attempt stopped before its first edit due reserved SQL RowCount alias; fixed only to[RowCount]. Failed attempt and its fixtures retained;final retry results are separate.
- Main database aggregate fingerprints unchanged;commands SELECT-only. Final65FK orphan checks and6lifecycle/window/relationship aggregates per database all0.

No fresh APK rebuild/install/physical GPS/browser/notification worker delivery was performed. Prior debug/release builds remain historical; unchanged Flutter artifacts still target default5275 unless overridden at build. Do not use compilation or synthetic/provider GPS as proof of device demonstration.

## Testing environment left running

API http://127.0.0.1:5285;PID16260;start UTC2026-12-07T05:56:47.6510689Z;marker D:/fyp_Humrah/tests/.local/listener.json. Marker/start-time/loopback ownership verified and unauthenticated request401. Main5275 not listening. No processes were terminated by this implementation task; old35944 was already stopped and its identity was not assumed.

Restricted fyp_Humrah_Test login humrah_test_user has no main/admin/DDL access. Existing DPAPI connection remains under tests/.local/connection.dpapi;never print it. Both registered DbContexts were verified by TestEnvironmentGuard. Fresh64-byte Testing signing key remained in memory/environment with HumRah.Testing issuer/audience;not saved/printed. Current notifications worker is disabled. No detailed schema guard restoration, main API start, SQL DDL/migration or dependency upgrade. If later backend builds need the DLL, verify current listener PID/start marker and only stop this known Testing API through the established process;never terminate an unknown process.

## Preserved business logic

Driver/Rider create POST, cancel PATCH, matching, seat allocation, accepted/max/locked fare ceilings, original route commitments, passenger geographic sequence and truthful optional waypoint retirement remain unchanged. No manual driver waypoint confirmation is introduced. The 24 provider waypoint cases still pass. Booking Details frontend implementation remains integrated and unchanged;its11service tests are part of82passing Flutter cases. Authentication, authorization, SQL constraints, transactions/resource locks, Database First andexisting source/dirty work remain intact.

## Testing data and artifacts

All regression mutation used isolated Testing with new synthetic fixtures. Test-created data was retained;no old database reset/cleanup. The current run added88users, 37 rides, 65 plans, 59 requests, 53 bookings and recorded dependants;19 new auth sessions/refresh rows each;32 synthetic PNG uploads (2176 bytes) under the Testing private root. Two expiry setups updated only fresh owned ride170 and plan291 timestamps. Existing tests/application routines legitimately roll back/release/cancel/remove some own fixture rows;net ledger counts are not total INSERT attempts.

New backend test artifacts include tests/Reports/Lecture83A-20261207-060428.json (blocked harness attempt) and Lecture83A-20261207-060545.json (57 PASS), plus normal existing ignored CSV/log/bin/obj artifacts. The endpoint inventory documentation was already modified at baseline by earlier audit tests and was preserved/regenerated, not treated as an unrelated application-source edit.

## Current Git state

| Repository | Initial HEAD | Final HEAD |
| --- | --- | --- |
| Backend | 1feba5ff4f04ef1523dc163f1dc9260821a06e3a | 1feba5ff4f04ef1523dc163f1dc9260821a06e3a |
| Frontend | ca01da7edc8a496f243f0f784f5143a75644433d | ca01da7edc8a496f243f0f784f5143a75644433d |

Backend:

```text
 M docs/HUMRAH-API-ENDPOINTS.md
 M fyp_Humrah/Controllers/DriverRideController.cs
 M fyp_Humrah/Controllers/RiderTripPlanController.cs
 M tests/Api/Batch04-CoreCarpooling.ps1
 M tests/Api/Batch05-ModeAndBooking.ps1
 M tests/Api/TripPlanCancellation.ps1
?? tests/Api/Lecture83A-CancelRepublish.ps1
?? tests/Reports/Lecture83A-20261207-060428.json
?? tests/Reports/Lecture83A-20261207-060545.json
```

Frontend:

```text
 M lib/Screens/Driver/driverbookings.dart
 M lib/Screens/Rider/ridermytrips.dart
 M lib/services/booking_service.dart
?? docs/final-completion-audit/
?? docs/pre-implementation-audit/
?? lib/Screens/Common/booking_details_screen.dart
?? test/booking_details_service_test.dart
```

All 556 baseline source/config/test/script fingerprints were checked:only the two authorized controller files and three legacy scripts differ;new regression script is additional. All Flutter source and other backend code/config/security/financial/matching/model files are unchanged. No commit, push, reset ordiscard. Required reports18/19/20 and sanitized evidence are the documentation additions;older reports01–17 remain historical.

## Remaining work and exact next step

After owner reviews83-A, proceed to83-B only when explicitly requested:FIN-03 remove/redact unnecessary private payload/contact logs;FIN-04 wire the secondary personal-editor safety shortcut to the intended existing destination without mixing SafetySecurity and SafetyCentre. FIN-05 still needs delayed-route invitation-timeout reproduction before a narrow timeout/reconciliation correction. FIN-06 warning/info cleanup remains proportional and must not change business logic. None of these fixes was applied here.

Separately reconcile the two stale preference test expectations with the current approved catalog before claiming a clean broad regression suite;do not alter the profile implementation to satisfy obsolete codes. Finish remaining final-audit live/device/browser/worker scenarios, then final Android target/connectivity/install/demo acceptance. Web-only limitations and detailed schema guards are not automatic Android FYP blockers. Do not restore80-A, build editors or introduce migrations/enterprise modules.

Exact code/before-after decisions:report18. Commands, allactual failures and full case/digest tables:report19. Reusable evidence and scripts remain under C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/lecture-83a and published evidence/lecture-83a. This continuation checkpoint is report20.
