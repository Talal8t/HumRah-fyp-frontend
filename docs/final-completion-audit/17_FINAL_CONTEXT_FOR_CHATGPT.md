# HumRah — Final context for ChatGPT and developer

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

## Goal and final owner decisions

HumRah university FYP; Android primary; existing Flutter StatefulWidget/setState/async architecture, ASP.NET Core/EF/SQL Server Database First, JWT/SignalR, local MapLibre/MBTiles/location SQLite/OSRM. No enterprise redesign, paid/cloud services, external ID authority, payment gateway, emergency calling/dispatch, session-management UI, phone/contact group invitations or detailed startup schema guards required. Published rides, persisted rider trip plans and confirmed bookings are not editable. Use permitted cancel and a separate new publication/plan. Draft review and saved-place/route editing remain allowed.

## Paths and local infrastructure

- Frontend D:/fyp. Backend D:/fyp_Humrah; app D:/fyp_Humrah/fyp_Humrah. Offline infrastructure D:/HumRah.Infrastructure.
- Main fyp_Humrah/API5275: not started; audit accessed SQL through SELECT-only diagnostics.
- Testing fyp_Humrah_Test/API http://127.0.0.1:5285. Restricted login humrah_test_user; main/DDL/admin access0. Existing DPAPI connection remains at D:/fyp_Humrah/tests/.local/connection.dpapi; never print it.
- OSRM http://127.0.0.1:5000 returned200; MBTiles/styles/fonts/sprites/search endpoints passed. Phone/local backend connectivity remains required even without Internet.

## Current API checkpoint

Testing API PID 35944; start UTC 2026-12-06T18:02:48.7361163Z; marker D:/fyp_Humrah/tests/.local/listener.json. Current marker/process-start/loopback ownership matches and unauthenticated /api/Auth/me returns401. Main5275 has no listener. Leave this known API running. Never kill unknown processes. If a future build is locked, verify the current marker/PID/start and only then restart the known Testing API using existing tests/Api/Start-TestApi.ps1 and active TestEnvironmentGuard.

Existing guarded startup: fresh isolated preflight; load DPAPI connection in process; generate independent64-byte key in memory; issuer/audience HumRah.Testing; ASPNETCORE_ENVIRONMENT and DOTNET_ENVIRONMENT Testing; loopback5285; invoke Start-TestApi.ps1 -IsolationVerified -UseProvidedSigningKey -SkipBuild after build. Never reuse main signing secrets. Current key was not saved to a file. Current Testing feature flags enabled: AuthCompletion, VehicleManagement, MessageIdempotency, JourneyShare, SavedPlaces, Matching.IndividualRiderFlexibilityEnabled. Notifications.WorkerEnabled=false intentionally; durable notification CRUD is tested, worker delivery is not.

Detailed schema guard calls/classes remain exactly as found (commented calls accepted); TestEnvironmentGuard is active and verified both EF contexts. Database metadata differs only by Testing CK_RiderTripPlan_FlexibilityNonnegative plus main-only sysdiagrams design tooling. No migration/schema change is authorized.

## Do next only after audit review

1. FIN-01: DriverRideController.UpdateRide / IDriverRideService.UpdateRideAsync / DriverRideService.UpdateRideAsync still expose full PUT /api/driver/rides/{rideId}. Eligible no-history owner changed fresh ride165 luggage1→2, HTTP200 and SQL persistence confirmed. Disable/remove this update path; do not add an editor or route-preserving redesign. Keep PublishRideRequestDto, CancelRideRequestDto, cancellation helpers, shared validators, locks and transactions. CancelRideRequestDto lives beside UpdateRideRequestDto: do not delete the whole file blindly.
2. FIN-02: RiderTripPlanController.UpdateTripPlan / IRiderTripPlanService.UpdateTripPlanAsync / RiderTripPlanService.UpdateTripPlanAsync still expose PUT /api/rider/trip-plans/{tripPlanId}. Fresh active plan282 luggage0→1 persisted with200. Disable/remove that path; keep CreateTripPlanDto, creation, cancellation and shared helpers. No stale-client revision/schema project is needed for an excluded editor.
3. P2 narrow finishing work: sensitive logs (ride_lifecycle_service.dart getRideState JSON; emergency_contacts_screen.dart names/phones; document/profile response bodies), personal editor safety snackbar placeholder, reproduce driver invitation slow-route timeout before adjusting its existing bounded timeout, then proportional warning cleanup.

The prior interrupted Lecture80-A snapshot had limited PATCH additions, but this audit began with a clean backend where UpdateRideDetailsDto/UpdateRideDetailsAsync/controller/interface were absent. PATCH /api/driver/rides/{rideId}/details returned404. Do not restore or retest an abandoned implementation. AUD-03/04 remain pending scope alignment until full PUTs are disabled. No accepted-booking edit bypass was shown; existing history gates still work.

## Booking Details (Lecture82) current implementation

Existing baseline frontend work was preserved: lib/services/booking_service.dart (getBookingById + _verifyBookingSession); lib/Screens/Common/booking_details_screen.dart (BookingDetailsScreen, loadBooking/readText/readId/readTime/readMoney/readSeats/preferenceRows/buildDetails); DriverBookingsScreen.openBookingDetails in driverbookings.dart; RiderMyTripsScreen.openBookingDetails in ridermytrips.dart; test/booking_details_service_test.dart. Both list buttons pass bookingId+expectedSessionId and preserve cancel/journey actions. Parents revalidate/reload on return. Screen clears background data and ignores stale generations;11 service tests pass. Actual Android page navigation is untested.

GET /api/bookings/{bookingId} → BookingController.GetBooking → BookingService.GetByIdAsync. Driver/rider only; outsider404; anonymous401. Response: bookingId/requestId/rideShareId/tripPlanId/driverUserId/riderUserId, bookingStatus, pickupLocation/dropoffLocation, confirmedAt/scheduledPickupAt/pickupTime/dropoffTime nullable UTC, current seatNumbers, preferenceAgreement dictionary, estimatedAmount/maximumAcceptedAmount/lockedAmount/currentAmount/finalAmount nullable, calculationStatus, currency, canCancel. Missing rideStatus/cancellation metadata/action flags/rating eligibility are not invented. Released allocation is explicitly current seats, not original history. Separate AsNoTracking read consistency remains unverified AUD-14, not a demonstrated corruption.

## Existing business contracts to preserve

- Normal driver publish POST /api/driver/rides uses trusted selected route/stopovers, vehicle/capacity, departure, preferences, optional group/schedule visibility. Accepted fares/route geometry/distance/seat commitments must not be rewritten.
- Rider create POST /api/rider/trip-plans supports Instant/Scheduled, departure window, requiredSeats/luggageBags/preferences and explicit riderLocationFlexibilityMeters0. Cancel remains PATCH /api/rider/trip-plans/{id}/cancel.
- Both matching GET directions: /api/matching/rider/{planId}/rides and /api/matching/driver/{rideId}/riders. Fresh validation/geometry/order/group/seat/luggage/agreement applies again at requests and acceptance.
- POST /api/ride-requests uses rideShareId/tripPlanId/rideRowVersion/acceptedPreferenceAgreement; rider sends maximumAcceptedAmount, driver invitation leaves it for rider consent. POST /api/bookings/requests/{requestId}/accept uses fresh rideRowVersion/agreement and rider maximum for an invitation. Accepted ceilings stay server-owned.
- Lifecycle /api/rides/{id}/lifecycle: start, complete, bookings/{bookingId}/arrive,pickup,drop-off,no-show. Geographic RouteKm + StopoverId mandatory passenger sequence interleaves pickups/drop-offs; optional driver waypoints never block completion or actions. Reliable existing progress retires passed points without inventing visits; optional dwell0; manual driver-stop compatibility endpoint remains unused by active journey.
- Message PATCH .../read body is {throughMessageId:positiveInt}, success204. Notification PATCH /api/notifications/read-all success204. Stable clientMessageId prevents duplicate identical sends.
- Share create returns relativeUrl with token only in fragment, plus shareRideId/expiresAt/notice. Stored SHA256 hash; owner/location/state/expiry checks; anonymous POST /api/safety/shared-journeys/read. Completed journey returns410. No raw token/history logging.
- SOS uses stable clientEventId, stores local event, returns emergencyServicesContacted=false. Retry for audited ride165 stored one SOS. No dispatch/calls/SMS.
- Financial fuel defaults260/12; occupancy segmentation includes driver+seats; downward rider rounding and min(locked,maximum) ceiling. Actual unverified detour charge is0. No algorithm change needed; tested examples and independent live reconciliation pass.
- SignalR subscription mapping is report10. One shared connection, resource filters, Sync fallback, current session/generation/foreground checks; REST remains authoritative. ApiService default10s/routing45s/matching90s. DriverInvitationService.sendInvitation still has default10s; delayed consequence unverified. Web Locks serialize same-origin refresh/logout; unavailable-lock browsers fail safe and local logout clears matching credentials. This does not block Android by itself.

## Actual fresh verification — do not relabel old results

Flutter82/82 pass; analyzer57 findings=0errors/3warnings/54infos. Backend build0errors/2warnings. Selected pure tests106 pass; SQL suite29 pass (24 OptionalDriverWaypointTests +2 resource lock +1 write coordination +1 signup rollback +1 provider settings). Fresh API smoke27PASS and expected OpenAPI404. Final serialized group79PASS/0FAIL with real OSRM/two passengers/synthetic GPS; independent final cost formula matched both persisted amounts. Custom live run40PASS/4 rawFAIL: two real final-scope edit violations; two audit-only read receipt/read-all contract mistakes subsequently corrected by successful group checks. Earlier lock/fixture/share parsing attempts are disclosed in report12, not erased.

Both Android APK builds pass. Debug222735919bytes; release96326745bytes. Current APKs use default main5275 URL and existing demo/debug release signing; no installed device or physical GPS. Do not claim release/demo acceptance from compilation. Artifact hashes in report16.

No actual notification-worker delivery, exhaustive last-seat HTTP race, full saved CRUD/reuse mobile flow, GroupFirst timing, all authentication/session races, browser unsupported-lock/CDN/uploads, physical maps/camera/GPS/background or all-screen Figma fidelity has been accepted. These are verification work, not permission to add excluded features. Figma metadata was accessible; complete rendered design comparison not performed.

## Feature status and verdict

311 approved counted units:176 confirmed COMPLETE,2 IMPLEMENTED BUT DEFECTIVE,133 NOT VERIFIED;0 confirmed partial/absent;13 excluded decisions outside denominator. Conservative completion lower bound56.59%, not an estimate that43.41% of code is absent and not code coverage. Two confirmedP1,zero confirmedP0,four P2 finishing/verification items. Overall IMPLEMENTATION INCOMPLETE against final no-edit policy; core modules present/live-tested. Area verdicts and exact acceptance limits are report01.

## Preservation evidence

Initial backend HEAD 1feba5ff4f04ef1523dc163f1dc9260821a06e3a; initial frontend HEAD ca01da7edc8a496f243f0f784f5143a75644433d. Both unchanged at prepublication. Initial backend status clean; initial frontend status below. All556 fingerprinted source/config/test/script files match; aggregate SHA256 of sorted absolute paths and hashes: 16c129e21f7eb5607f0ec55f9b99eb4db5958a7ab09445df6bd949e42849779d. No application method was modified. Build/test artifacts are disclosed, including regenerated tracked backend docs/HUMRAH-API-ENDPOINTS.md.

Initial frontend status:

```text
 M lib/Screens/Driver/driverbookings.dart
 M lib/Screens/Rider/ridermytrips.dart
 M lib/services/booking_service.dart
?? docs/pre-implementation-audit/
?? lib/Screens/Common/booking_details_screen.dart
?? test/booking_details_service_test.dart
```

Prepublication final backend status:

```text
 M docs/HUMRAH-API-ENDPOINTS.md
```

Prepublication final frontend status:

```text
 M lib/Screens/Driver/driverbookings.dart
 M lib/Screens/Rider/ridermytrips.dart
 M lib/services/booking_service.dart
?? docs/pre-implementation-audit/
?? lib/Screens/Common/booking_details_screen.dart
?? test/booking_details_service_test.dart
```

The expected publication adds docs/final-completion-audit reports/evidence only. No commit/push/reset/discard. Main SQL commands SELECT-only; before/after aggregate fingerprints match. No SQL schema/migration change. Testing retained88 new users,30rides,54plans,51requests/bookings/cost rows,53net seats,141events,276notifications and other recorded synthetic dependants. Auth session/refresh rows +18 each. No pre-existing Testing reset/cleanup; successful synthetic uploads remain isolated. Full new integer IDs and table deltas are in linked ledger evidence. Test fixtures may themselves remove/retire their own temporary passenger/seat/waypoint rows through existing application rules; no cleanup of old data was performed.

## Reports and reusable evidence

Read report01 for verdict/answers,02 for all311 units,03 for every screen/helper,04/05 for138 active endpoint pairs/contracts,06 for actual schema/ledger,07 for20 end-to-end module chains,08 for independent fare/matching,09/10 for lifecycle/groups/safety/realtime,11 for exact no-edit correction,12 for actual command/results/failed attempts,13 for cross-module regressions,14 for priorities/AUD-01..14,15 for minimal next work,16 for APK readiness. Current source and owner scope take precedence over older pre-implementation/progress reports.

Audit staging: C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/final-audit. Original commands, sanitized JSON, TRX/logs, baseline fingerprints and failed attempts remain there. Requested reports are at D:/fyp/docs/final-completion-audit. No application changes should start until the owner reviews this audit.

## Final post-publication preservation checkpoint

| Repository | Initial HEAD | Final HEAD |
| --- | --- | --- |
| Backend | 1feba5ff4f04ef1523dc163f1dc9260821a06e3a | 1feba5ff4f04ef1523dc163f1dc9260821a06e3a |
| Frontend | ca01da7edc8a496f243f0f784f5143a75644433d | ca01da7edc8a496f243f0f784f5143a75644433d |

Final backend Git status:

```text
 M docs/HUMRAH-API-ENDPOINTS.md
```

Final frontend Git status:

```text
 M lib/Screens/Driver/driverbookings.dart
 M lib/Screens/Rider/ridermytrips.dart
 M lib/services/booking_service.dart
?? docs/final-completion-audit/
?? docs/pre-implementation-audit/
?? lib/Screens/Common/booking_details_screen.dart
?? test/booking_details_service_test.dart
```

All556 fingerprinted application/config/test/script files remain identical. No application methods changed; no commit/push/reset/discard or SQL schema change. The generated backend endpoint documentation is a disclosed EndpointInventoryTests artifact. Seventeen requested reports plus sanitized evidence were published; all source links and report copy equality were checked. Final Testing listener35944 remains guarded on127.0.0.1:5285; unauthenticated401; main5275 not listening.

Published evidence: [final-preservation.json](<D:/fyp/docs/final-completion-audit/evidence/final-preservation.json>), [fixture-row-ids.json](<D:/fyp/docs/final-completion-audit/evidence/fixture-row-ids.json>), [test-record-ledger.json](<D:/fyp/docs/final-completion-audit/evidence/test-record-ledger.json>).
