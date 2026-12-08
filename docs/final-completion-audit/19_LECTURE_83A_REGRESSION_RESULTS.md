# HUMRAH — Lecture 83-A Regression Results

Date: 7 December 2026, Asia/Karachi. **LECTURE 83-A COMPLETE — READY FOR LECTURE 83-B** is a scoped verdict; it is not full application/device certification or a claim every old test command passed. No 83-B work was performed.

## Actual commands, exit codes and classifications

All mutations used http://127.0.0.1:5285 / fyp_Humrah_Test / the existing restricted Testing principal. Main API was not started. Existing dependencies only; no restore/upgrade/migration. Backend unit compilation finished before restarting Testing; provider tests then used --no-build to avoid DLL locking.

| Check | Actual command | Exit | Classification | Result |
| --- | --- | --- | --- | --- |
| Baseline build before clarification | dotnet build fyp_Humrah/fyp_Humrah.csproj --no-restore --verbosity minimal | 0 | PASS | Audited unmodified snapshot only; not counted as updated implementation verification |
| Updated backend build | dotnet build fyp_Humrah/fyp_Humrah.csproj --no-restore --verbosity minimal | 0 | PASS | 0 errors, 2 existing warnings; completed before API restart |
| Updated backend unit suite | & dotnet test tests/HumRah.Tests/HumRah.Tests.csproj --no-restore --filter 'FullyQualifiedName~SignupBusinessLogicTests&#124;FullyQualifiedName~AuthPrimitiveTests&#124;FullyQualifiedName~Batch1CompletionTests&#124;FullyQualifiedName~DelayedPublicRouteTests&#124;FullyQualifiedName~EndpointInventoryTests&#124;FullyQualifiedName~IndividualRiderFlexibilityTests&#124;FullyQualifiedName~PlannedStopRouteTests&#124;FullyQualifiedName~ShareMappingTests&#124;FullyQualifiedName~SetupTests&#124;FullyQualifiedName~Batch02PrivateStorageTests&#124;FullyQualifiedName~Batch03MappingTests&#124;FullyQualifiedName~Batch03TileTests&#124;FullyQualifiedName~Batch06VisualGuidanceTests&#124;FullyQualifiedName~Batch04CarpoolingTests&#124;FullyQualifiedName~MessageIdempotencyTests&#124;FullyQualifiedName~SavedPlaceTests' --logger 'trx;LogFileName=pure-regression.trx' --results-directory 'C:\Users\UC\.codex\visualizations\2026\12\05\01a246e4-5b1d-7cc2-9dcb-8725e5396e42\lecture-83a\test-results' *> 'C:\Users\UC\.codex\visualizations\2026\12\05\01a246e4-5b1d-7cc2-9dcb-8725e5396e42\lecture-83a\backend-pure-tests.log' | 0 | PASS | 106 passed, 0 failed, 0 skipped |
| Guarded startup | Existing Start-TestApi.ps1 -IsolationVerified -UseProvidedSigningKey -SkipBuild through inspected Gate0 preflight/start-and-verify scripts | 0 | PASS | 27 smoke assertions PASS; Development-only OpenAPI404 classified NOT TESTED |
| Core 83-A live workflow | powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:/fyp_Humrah/tests/Api/Lecture83A-CancelRepublish.ps1 -IsolationVerified | 0 | PASS | 57 PASS;26 full-database before/after comparisons, all34 tables unchanged |
| Legacy core acceptance | powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:/fyp_Humrah/tests/Api/Batch04-CoreCarpooling.ps1 -IsolationVerified | 1 | FAIL | 28 PASS, 2 FAIL from stale preference fixture codes; both updated no-edit cases PASS |
| Mode/booking acceptance | powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:/fyp_Humrah/tests/Api/Batch05-ModeAndBooking.ps1 -IsolationVerified | 0 | PASS | 77 PASS, 0 FAIL; includes last-seat race, multi-seat invitation, version/ceiling/history/cancellation |
| Trip cancellation acceptance | powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:/fyp_Humrah/tests/Api/TripPlanCancellation.ps1 -IsolationVerified | 0 | PASS | 29 PASS lines; includes accept-versus-cancel race and updated historical-edit rejection |
| Selected SQL/provider tests | & dotnet test tests/HumRah.Tests/HumRah.Tests.csproj --no-build --no-restore --filter 'FullyQualifiedName~OptionalDriverWaypointTests&#124;FullyQualifiedName~ResourceLockProviderTests&#124;FullyQualifiedName~WriteCoordinationProviderTests&#124;FullyQualifiedName~SignupRollbackTests&#124;FullyQualifiedName~SavedPlaceProviderTests' --logger 'trx;LogFileName=sql-regression.trx' --results-directory 'C:\Users\UC\.codex\visualizations\2026\12\05\01a246e4-5b1d-7cc2-9dcb-8725e5396e42\lecture-83a\test-results' *> (Join-Path $stage 'backend-sql-tests.log') | 0 | PASS | 29 passed, 0 failed, 0 skipped;24 waypoint +5 lock/provider/rollback |
| Flutter analyzer | C:/Users/UC/Downloads/Compressed/flutter/bin/flutter.bat analyze --no-pub | 1 | FAIL | 57 existing findings:0 errors, 3 warnings, 54 infos; FIN-06 untouched |
| Flutter full suite | C:/Users/UC/Downloads/Compressed/flutter/bin/flutter.bat test --no-pub --reporter expanded | 0 | PASS | 82 passed, 0 failed |
| Current allowed preference contract | allowed-preference-smoke.ps1; fresh isolated account, existing current allowed codes | 0 | PASS | Save204/read200;2 PASS;no profile implementation modified |
| Post-test preservation | db-snapshot.ps1 before/after; fixture-ledger.ps1; read-only-states.ps1; read-only-orphans.ps1; final-listener.ps1 | 0 | PASS | Main aggregates identical, selected lifecycle/FK checks0, known Testing API still running |

## Editing rejection and zero database mutations

Authenticated model-valid PUTs returned the exact specified403 messages. Class JWT authorization still rejects unauthenticated requests401. Existing automatic DTO/JSON binding rejects tested invalid bodies/base64 with400 before action execution. Missing limited PATCH returns404; unsupported base PATCH returns405. No global validation/authentication behaviour was weakened.

The serial suite took34-table SQL snapshots immediately before and after each of26 prohibited/invalid attempts. Each table uses all columns (including nulls), primary-key ordering, count and SHA256 of complete FOR JSON output. Thus RouteGeometryJson, RowVersion bytes, parent data, all stop/seat/preference/history rows and every monetary/consent field are included. SQL values/secrets are never exported; only counts/digests. Source review also confirms these actions invoke no editing service/DML. The notification worker was off and no other mutation suite ran concurrently with these comparisons. Nineteen valid policy cases returned403; the other seven were two401, three400, one404, one405. All26 comparisons were equal.

| Scenario | HTTP | Status | Tables compared | Before database digest | After database digest | Unchanged / exact message |
| --- | --- | --- | --- | --- | --- | --- |
| Owner scheduled ride edit rejected with zero mutations | 403 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Owner scheduled plan edit rejected with zero mutations | 403 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Unrelated user ride edit rejected with zero mutations | 403 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Unrelated user plan edit rejected with zero mutations | 403 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Unauthenticated ride edit rejected | 401 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Unauthenticated trip edit rejected | 401 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Invalid driver DTO rejected before action | 400 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Invalid rider DTO rejected before action | 400 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Invalid RowVersion JSON rejected without mutation | 400 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Abandoned limited PATCH remains absent | 404 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Unexposed direct PATCH cannot bypass rule | 405 | PASS | 34 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | 2f1b2e72058ce47968fddfe392d47a57eb795569fb2dc30e675440f762c83c53 | true/true |
| Owner Instant ride edit rejected | 403 | PASS | 34 | eaa8a3d65e9dae7ad34d86f83ea0bcb297bc4e24850f37c79ce3295c9d41a263 | eaa8a3d65e9dae7ad34d86f83ea0bcb297bc4e24850f37c79ce3295c9d41a263 | true/true |
| Owner Instant plan edit rejected | 403 | PASS | 34 | 0582029ee212ba3c0fff34a4820aeeb7a4bafacde2a0158b76a660799f4d91a8 | 0582029ee212ba3c0fff34a4820aeeb7a4bafacde2a0158b76a660799f4d91a8 | true/true |
| Owner expired ride edit rejected | 403 | PASS | 34 | 7911323e1242aa3bbdd2d90ef411d9bfefe5f7c84736b22a27981d4dce74f04a | 7911323e1242aa3bbdd2d90ef411d9bfefe5f7c84736b22a27981d4dce74f04a | true/true |
| Owner expired plan edit rejected | 403 | PASS | 34 | 4c9addeecd6f63488b89635cf4e959c091833520463ea3e8487ed86651b95b74 | 4c9addeecd6f63488b89635cf4e959c091833520463ea3e8487ed86651b95b74 | true/true |
| Owner cancelled ride edit rejected | 403 | PASS | 34 | ee122b4d867c877f31ddd3e40289917704a8c921f8de7ccd816a67b13baf5722 | ee122b4d867c877f31ddd3e40289917704a8c921f8de7ccd816a67b13baf5722 | true/true |
| Owner cancelled plan edit rejected | 403 | PASS | 34 | 27067343786f7e26dda0a9ec650266c123b7346a33f1f707a374fa81277deb6a | 27067343786f7e26dda0a9ec650266c123b7346a33f1f707a374fa81277deb6a | true/true |
| Ride with pending request cannot be edited | 403 | PASS | 34 | 9ca5d9c2a4521220bca70381a5f64352a2b2582b89382e0617dc2c1d7e11544e | 9ca5d9c2a4521220bca70381a5f64352a2b2582b89382e0617dc2c1d7e11544e | true/true |
| Plan with pending request cannot be edited | 403 | PASS | 34 | 9ca5d9c2a4521220bca70381a5f64352a2b2582b89382e0617dc2c1d7e11544e | 9ca5d9c2a4521220bca70381a5f64352a2b2582b89382e0617dc2c1d7e11544e | true/true |
| Ride with confirmed booking cannot be edited | 403 | PASS | 34 | 23bb26aee33558a4ff30ec4d65f1e99ab1ff6cf16d2828fc60889852e3af4712 | 23bb26aee33558a4ff30ec4d65f1e99ab1ff6cf16d2828fc60889852e3af4712 | true/true |
| Matched plan with confirmed booking cannot be edited | 403 | PASS | 34 | 23bb26aee33558a4ff30ec4d65f1e99ab1ff6cf16d2828fc60889852e3af4712 | 23bb26aee33558a4ff30ec4d65f1e99ab1ff6cf16d2828fc60889852e3af4712 | true/true |
| In-progress ride edit rejected | 403 | PASS | 34 | 430e48c706f1fd60d745ac5a4db93898147cfbb4ede256f5736e650500f96fc7 | 430e48c706f1fd60d745ac5a4db93898147cfbb4ede256f5736e650500f96fc7 | true/true |
| Plan attached to in-progress booking edit rejected | 403 | PASS | 34 | 430e48c706f1fd60d745ac5a4db93898147cfbb4ede256f5736e650500f96fc7 | 430e48c706f1fd60d745ac5a4db93898147cfbb4ede256f5736e650500f96fc7 | true/true |
| Completed ride edit rejected | 403 | PASS | 34 | 63e58cf099a52c73731d225b6fb5f724f46810a88fa982cdbed70b7626439c90 | 63e58cf099a52c73731d225b6fb5f724f46810a88fa982cdbed70b7626439c90 | true/true |
| Plan attached to completed booking edit rejected | 403 | PASS | 34 | 63e58cf099a52c73731d225b6fb5f724f46810a88fa982cdbed70b7626439c90 | 63e58cf099a52c73731d225b6fb5f724f46810a88fa982cdbed70b7626439c90 | true/true |
| Group ride edit rejected | 403 | PASS | 34 | cf1ebd3bba15efbb636927db3f9f136f587ffd9030022490de9509eee9685f8b | cf1ebd3bba15efbb636927db3f9f136f587ffd9030022490de9509eee9685f8b | true/true |

Full individual table counts/SHA256 pairs are in [api-regression-results.json](<C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/lecture-83a/api-regression-results.json>). Summarized pairs: [zero-mutation-summary.json](<C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/lecture-83a/zero-mutation-summary.json>). Whole-database hash equality is persistent-data evidence; it is not a claim that every theoretical SQL engine activity was externally traced. The constant controller actions and unchanged authentication read path supply the no-DML code-path evidence.

## Cancel & Republish / Cancel & Create New Plan / existing functionality

Every following current-run assertion is classified explicitly. Published driver rides cover Scheduled, Instant, cancelled, time-expired, in-progress, completed, pending-request, confirmed-booking and GroupOnly cases. Rider plans cover Scheduled, Instant, cancelled, time-expired, pending-request and Matched cases attached to confirmed, in-progress and completed bookings. Plans do not acquire independent ride-style InProgress/Completed states; those cases are tested through the associated booking/journey. Expiry was arranged only on two fresh own fixtures, ride170 and plan291, using owner-filtered timestamp updates in Testing; all prohibited-edit snapshots were taken after setup.

| Scenario | Expected | Actual | Classification | Database proof |
| --- | --- | --- | --- | --- |
| Driver mode remains available | 204 | 204 | PASS | API/SQL assertion shown in reproducible script |
| Existing multipart demo verification | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Existing local routing | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Existing waypoint routing | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Publish ride with stored waypoint | true | true | PASS | API/SQL assertion shown in reproducible script |
| Owner scheduled ride edit rejected with zero mutations | 403 | 403 | PASS | 34 tables; unchanged=true |
| Owner scheduled plan edit rejected with zero mutations | 403 | 403 | PASS | 34 tables; unchanged=true |
| Unrelated user ride edit rejected with zero mutations | 403 | 403 | PASS | 34 tables; unchanged=true |
| Unrelated user plan edit rejected with zero mutations | 403 | 403 | PASS | 34 tables; unchanged=true |
| Unauthenticated ride edit rejected | 401 | 401 | PASS | 34 tables; unchanged=true |
| Unauthenticated trip edit rejected | 401 | 401 | PASS | 34 tables; unchanged=true |
| Invalid driver DTO rejected before action | 400 | 400 | PASS | 34 tables; unchanged=true |
| Invalid rider DTO rejected before action | 400 | 400 | PASS | 34 tables; unchanged=true |
| Invalid RowVersion JSON rejected without mutation | 400 | 400 | PASS | 34 tables; unchanged=true |
| Abandoned limited PATCH remains absent | 404 | 404 | PASS | 34 tables; unchanged=true |
| Unexposed direct PATCH cannot bypass rule | 405 | 405 | PASS | 34 tables; unchanged=true |
| Owner Instant ride edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Owner Instant plan edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Owner expired ride edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Owner expired plan edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Permitted ride cancellation unchanged | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Owner cancelled ride edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Cancel and republish has distinct ride ID and retained history | true | true | PASS | API/SQL assertion shown in reproducible script |
| Permitted trip cancellation unchanged | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Owner cancelled plan edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Cancel and create plan has distinct ID and retained history | true | true | PASS | API/SQL assertion shown in reproducible script |
| Cancelled ride excluded and republished ride matchable | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Cancelled plan excluded and new plan matchable | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Existing rider request remains available | 201 | 201 | PASS | API/SQL assertion shown in reproducible script |
| Ride with pending request cannot be edited | 403 | 403 | PASS | 34 tables; unchanged=true |
| Plan with pending request cannot be edited | 403 | 403 | PASS | 34 tables; unchanged=true |
| Existing request acceptance and booking creation | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Existing seat allocation | 1 | 1 | PASS | API/SQL assertion shown in reproducible script |
| Ride with confirmed booking cannot be edited | 403 | 403 | PASS | 34 tables; unchanged=true |
| Matched plan with confirmed booking cannot be edited | 403 | 403 | PASS | 34 tables; unchanged=true |
| Booking Details driver read | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Booking Details rider read | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Booking Details unrelated user rejected | 404 | 404 | PASS | API/SQL assertion shown in reproducible script |
| Driver matching remains available | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Existing driver invitation remains available | 201 | 201 | PASS | API/SQL assertion shown in reproducible script |
| Existing invitation acceptance | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Existing start journey | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| In-progress ride edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Plan attached to in-progress booking edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Existing journey arrive | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Existing journey pickup | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Existing journey drop-off | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Existing journey completion with optional waypoint | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Completed ride edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Plan attached to completed booking edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Accepted financial ceilings and final contribution preserved | true | true | PASS | API/SQL assertion shown in reproducible script |
| Existing group creation | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Existing group publication remains available | true | true | PASS | API/SQL assertion shown in reproducible script |
| Group ride edit rejected | 403 | 403 | PASS | 34 tables; unchanged=true |
| Cancelled ride history remains readable | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Cancelled trip history remains readable | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |
| Completed booking history remains readable | 200 | 200 | PASS | API/SQL assertion shown in reproducible script |

Cancellation produced retained old IDs/statuses and separate new IDs; cancelled rides/plans were excluded from matching and replacements remained matchable. Both real OSRM matching directions, rider request/driver invitation and both acceptance directions, seats, group publication, lifecycle and Booking Details/history reads passed. Existing acceptance scripts additionally exercised one-last-seat synchronized acceptance200/409, two-seat booking, duplicate prevention, stale version409, cancel/rebook history preservation, and accept/cancel contention.

## Exact synthetic fare/route evidence

| Booking | Ride | Status | Distance km | Journey cost | Estimated | Locked | Accepted maximum | Current | Final | Calculation |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 210 | 171 | Confirmed | 2.825 | 61.21 | 30.6 | 30.6 | 73.94 | 30.6 |  | Locked |
| 211 | 172 | Completed | 2.825 | 61.21 | 30.6 | 30.6 | 73.94 | 30.6 | 30.6 | Finalized |

Prohibited attempts after acceptance compare the entire RideCostCalculation/seat/request/ride tables, not just displayed amounts. Finalization remained within both locked and accepted ceilings. No financial, matching, seat, geometry or lifecycle implementation was changed.

## Updated legacy core script — all assertions

| Scenario | Expected | Actual | Classification | Assertion |
| --- | --- | --- | --- | --- |
| Location literal tokenizer | 200, 200 | 200, 200 | PASS | True |
| Preference setup | 204 | 400 | FAIL | True |
| Parallel preference SQL consistency | 204, 204 | 400, 400 | FAIL | False |
| Clear preferences | 204 | 204 | PASS | True |
| Local OSRM route | 200 | 200 | PASS | True |
| Anonymous publish | 401 | 401 | PASS | True |
| Unverified publish | 403 | 403 | PASS | True |
| Anonymous plan | 401 | 401 | PASS | True |
| Invalid requiredSeats | 400 | 400 | PASS | True |
| Invalid luggageBags | 400 | 400 | PASS | True |
| Invalid origin | 400 | 400 | PASS | True |
| Invalid dropOff | 400 | 400 | PASS | True |
| Invalid departureWindowEnd | 400 | 400 | PASS | True |
| Create scheduled plan | 201 | 201 | PASS | True |
| Scheduled plan SQL | 2, 1 | 2, 1 | PASS | True |
| Read own plan | 200 | 200 | PASS | True |
| Read foreign plan | 404 | 404 | PASS | True |
| Foreign persisted plan editing is disabled | 403 | 403 | PASS | True |
| Own persisted plan editing is disabled | 403 | 403 | PASS | True |
| Foreign matching access | 404 | 404 | PASS | True |
| Owner matching returns an empty list when no rides are published | 200, 0 | 200, 0 | PASS | True |
| Driver matching missing ride | 404 | 404 | PASS | True |
| Cancel foreign plan | 404 | 404 | PASS | True |
| Cancel own plan | 200 | 200 | PASS | True |
| Create instant plan | 201 | 201 | PASS | True |
| Anonymous acceptance | 401 | 401 | PASS | True |
| Booking list | 200 | 200 | PASS | True |
| Missing booking | 404 | 404 | PASS | True |
| Anonymous request list | 401 | 401 | PASS | True |
| Missing request | 404 | 404 | PASS | True |

The two failures are Preference setup and Parallel preference SQL consistency: the old fixture sends RIDER_QUIET_RIDE and RIDER_MAX_LUGGAGE. Those definitions still exist but are excluded from the unchanged RiderPreferenceCatalog → JourneyPreferenceCatalog.AllowedCodes. Current allowed codes include JOURNEY_SMOKING_ALLOWED and DRIVER_MUSIC_ALLOWED. A separate fresh allowed-code save/read passed204/200 with SQL persistence. This supports a stale test-fixture explanation, not a confirmed profile regression introduced by83-A. The catalog/profile source hashes match baseline; neither implementation nor unrelated fixture expectations were changed to hide failures. Future regression maintenance should align those two old assertions with the approved current contract. A pre-change runtime run of these assertions was not executed, so they are not claimed as reproduced pre-change failures.

## Mode/booking script — all assertions

| Scenario | Expected | Actual | Classification | Proof |
| --- | --- | --- | --- | --- |
| Anonymous GET mode | 401 | 401 | PASS | True |
| Anonymous PUT mode | 401 | 401 | PASS | True |
| Unsupported mode | 400 | 400 | PASS | True |
| Unverified account can select Driver | 204 | 204 | PASS | True |
| Driver to Rider without commitments | 204 | 204 | PASS | True |
| Rider to Driver without commitments | 204 | 204 | PASS | True |
| Idempotence | 204 | 204 | PASS | True |
| Mode and same identity after fresh login | 200 | 200 | PASS | True |
| Multipart approval | 200 | 200 | PASS | True |
| Scheduled publish | 201 | 201 | PASS | True |
| Switch with scheduled commitment | 204 | 204 | PASS | True |
| Scheduled ride retains owner and state | 200 | 200 | PASS | True |
| New publishing still requires Driver mode | 403 | 403 | PASS | True |
| Scheduled rider trip | 201 | 201 | PASS | True |
| OSRM rider match agreement and geometry score | True | True | PASS | True |
| Driver finds rider | 200 | 200 | PASS | True |
| Passenger withdraws own pending request | 200 | 200 | PASS | True |
| Pending request ready for ride-start expiry | 201 | 201 | PASS | True |
| Rider submits request without reserving seat | 201 | 201 | PASS | True |
| Rider switches with pending request | 204 | 204 | PASS | True |
| Owner can read pending request across modes | 200 | 200 | PASS | True |
| Driver accepts existing request from Rider mode and allocates one seat | 200 | 200 | PASS | True |
| Rider switches with confirmed future booking | 204 | 204 | PASS | True |
| Rider retains booking and locked fare | 200 | 200 | PASS | True |
| Owner returns to Driver with confirmed booking | 204 | 204 | PASS | True |
| Concurrent lifecycle start and mode change serialize | True | True | PASS | True |
| Starting expires unaccepted requests | Expired | Expired | PASS | True |
| Active driver cannot change mode | 409 | 409 | PASS | True |
| Active driver same mode is idempotent | 204 | 204 | PASS | True |
| Confirmed passenger in started ride cannot switch | 409 | 409 | PASS | True |
| Passenger arrive for mode fixture | 200 | 200 | PASS | True |
| Passenger pickup for mode fixture | 200 | 200 | PASS | True |
| Onboard passenger cannot change mode | 409 | 409 | PASS | True |
| Passenger drop-off for mode fixture | 200 | 200 | PASS | True |
| Completed passenger can switch while ride remains active | 204 | 204 | PASS | True |
| Complete journey for mode fixture | 200 | 200 | PASS | True |
| Driver can change mode after completion | 204 | 204 | PASS | True |
| Driver verification preserved | 204 | 204 | PASS | True |
| Publish instant ride | 201 | 201 | PASS | True |
| Switch with unstarted instant ride | 204 | 204 | PASS | True |
| Owner can cancel unstarted instant ride from Rider mode | 200 | 200 | PASS | True |
| Switch after cancellation | 204 | 204 | PASS | True |
| Publish final-seat fixture | 201 | 201 | PASS | True |
| Owner selects Rider before prohibited edit attempt | 204 | 204 | PASS | True |
| Published ride editing from Rider mode is disabled | 403 | 403 | PASS | True |
| Repeated published ride edit remains disabled | 403 | 403 | PASS | True |
| Return to Driver for new publishing | 204 | 204 | PASS | True |
| Request with stale matching RowVersion is rejected | 409 | 409 | PASS | True |
| Competing pending request created | 201 | 201 | PASS | True |
| Duplicate pending request rejected | 409 | 409 | PASS | True |
| Request with stale matching RowVersion is rejected | 409 | 409 | PASS | True |
| Competing pending request created | 201 | 201 | PASS | True |
| Duplicate pending request rejected | 409 | 409 | PASS | True |
| Two pending requests leave seat unassigned | 0 | 0 | PASS | True |
| Synchronized acceptance commits one booking and seat | 200, 409 | 200, 409 | PASS | True |
| Repeat acceptance returns existing booking | 200 | 200 | PASS | True |
| Other rider cannot access existing booking | 404 | 404 | PASS | True |
| Winning booking retains matching stops and locked fare | True | True | PASS | True |
| Rider cancellation share created | 200 | 200 | PASS | True |
| Cancel confirmed booking before departure | 200 | 200 | PASS | True |
| Driver rejects losing pending request | 200 | 200 | PASS | True |
| Cancellation releases its seat | 0 | 0 | PASS | True |
| Concurrent resubmission after cancellation creates one pending | 201, 409 | 201, 409 | PASS | True |
| Rebooking reassigns released seat and preserves history | 200 | 200 | PASS | True |
| Old share cannot migrate after rebooking | 410 | 410 | PASS | True |
| Cancel final-seat test ride | 200 | 200 | PASS | True |
| Publish two-seat invitation fixture | 201 | 201 | PASS | True |
| Same road route cannot override strict smoking conflict | False | False | PASS | True |
| Create two-seat rider plan | 201 | 201 | PASS | True |
| Find two-seat invitation match | True | True | PASS | True |
| Driver sends invitation | 201 | 201 | PASS | True |
| Rider can switch with pending invitation | 204 | 204 | PASS | True |
| Rider accesses invitation after switching | 200 | 200 | PASS | True |
| Invitation sender cannot accept it | 403 | 403 | PASS | True |
| Rider accepts invitation with two seats | 200 | 200 | PASS | True |
| Two distinct seat numbers persisted | 2 | 2 | PASS | True |
| Booking confirmation persisted | True | True | PASS | True |

## Trip-plan cancellation script — all recorded checks

| Scenario | Classification |
| --- | --- |
| Unauthorized user cannot cancel | PASS |
| Unauthorized operation leaves plan active | PASS |
| Cancellation without requests | PASS |
| Repeated cancellation | PASS |
| Cancelled state persisted | PASS |
| Reject fixture request | PASS |
| Editing is disabled even with historical requests | PASS |
| Cancel trip with rejected request | PASS |
| Rejection preserved | PASS |
| Cancel trip with outgoing request | PASS |
| Outgoing request withdrawn | PASS |
| Repeated cancellation with request history | PASS |
| Request cancelled notification persisted once | PASS |
| Cancelled plan cannot be accepted | PASS |
| Cancel trip with incoming invitation | PASS |
| Incoming invitation declined | PASS |
| Request rejected notification persisted once | PASS |
| Booking fixture confirmed | PASS |
| Cancel trip with confirmed booking | PASS |
| Accepted request cancelled | PASS |
| Booking history retained as cancelled | PASS |
| Fare cancelled | PASS |
| Fare charge zero | PASS |
| Seat released | PASS |
| Passenger stops removed | PASS |
| Race acceptance HTTP 200, cancellation HTTP 200 | PASS |
| Race ends with cancelled trip | PASS |
| Race ends with cancelled request | PASS |
| Race leaves no active booking | PASS |

## Backend unit/provider cases

| Case | Suite | Test (parameter values omitted) | Classification |
| --- | --- | --- | --- |
| 1 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.RegistrationNormalizationMatchesSqlExpression [case parameters omitted] | PASS |
| 2 | pure-regression.trx | HumRah.Tests.Completion.AuthPrimitiveTests.InvalidOpaqueSecretsAreRejected [case parameters omitted] | PASS |
| 3 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.OsrmFailuresAreMappedWithoutSharedServiceChanges [case parameters omitted] | PASS |
| 4 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.VehicleCapacityPolicy [case parameters omitted] | PASS |
| 5 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_ReturnsExpectedError [case parameters omitted] | PASS |
| 6 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_AcceptsContactOptions [case parameters omitted] | PASS |
| 7 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.ConflictingRetryNeverDisclosesOriginalContent [case parameters omitted] | PASS |
| 8 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.VehicleMappingAndQueryAreSafeBeforeApproval [case parameters omitted] | PASS |
| 9 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.ConflictingRetryNeverDisclosesOriginalContent [case parameters omitted] | PASS |
| 10 | pure-regression.trx | HumRah.Tests.Completion.IndividualRiderFlexibilityTests.SelectedValueRespectsDefaultAndEndpointCap [case parameters omitted] | PASS |
| 11 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_ReturnsExpectedError [case parameters omitted] | PASS |
| 12 | pure-regression.trx | HumRah.Tests.Completion.IndividualRiderFlexibilityTests.SelectedValueRespectsDefaultAndEndpointCap [case parameters omitted] | PASS |
| 13 | pure-regression.trx | HumRah.Tests.Completion.DelayedPublicRouteTests.DelayedRouteIsReusedOnlyWhenOrderedInputsMatch [case parameters omitted] | PASS |
| 14 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.EfModelCacheSeparatesLegacyAndCutover [case parameters omitted] | PASS |
| 15 | pure-regression.trx | HumRah.Tests.Completion.AuthPrimitiveTests.InvalidOpaqueSecretsAreRejected [case parameters omitted] | PASS |
| 16 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.InvalidGeographicCoordinatesAreRejected [case parameters omitted] | PASS |
| 17 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.VehicleCapacityPolicy [case parameters omitted] | PASS |
| 18 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.EfModelCacheSeparatesLegacyAndCutover [case parameters omitted] | PASS |
| 19 | pure-regression.trx | HumRah.Tests.Completion.PlannedStopRouteTests.ConfiguredRiderFlexibilityAppliesToBothEndpoints | PASS |
| 20 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.GroupCannotOverrideStrictOrLockedSmoking | PASS |
| 21 | pure-regression.trx | HumRah.Tests.Completion.PlannedStopRouteTests.UnknownBaselineOptionIsRejected | PASS |
| 22 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.NormalizePhone_ReturnsCanonicalPhoneOrNull [case parameters omitted] | PASS |
| 23 | pure-regression.trx | HumRah.Tests.Completion.IndividualRiderFlexibilityTests.SelectedValueRespectsDefaultAndEndpointCap [case parameters omitted] | PASS |
| 24 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.TextLimitsRemainEnforced [case parameters omitted] | PASS |
| 25 | pure-regression.trx | HumRah.Tests.Completion.PlannedStopRouteTests.SelectedDirectAlternativeDefinesTheCorridor | PASS |
| 26 | pure-regression.trx | HumRah.Tests.Mapping.Batch03TileTests.TileMediaTypeAndEncodingMatchBytes [case parameters omitted] | PASS |
| 27 | pure-regression.trx | HumRah.Tests.Mapping.Batch06VisualGuidanceTests.OldOrDisconnectedGeometryCannotProduceGuidance | PASS |
| 28 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.ConflictingRetryNeverDisclosesOriginalContent [case parameters omitted] | PASS |
| 29 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.OsrmFailuresAreMappedWithoutSharedServiceChanges [case parameters omitted] | PASS |
| 30 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.FlexibleParticipantCanAcceptTheOtherValue [case parameters omitted] | PASS |
| 31 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.InvalidGeographicCoordinatesAreRejected [case parameters omitted] | PASS |
| 32 | pure-regression.trx | HumRah.Tests.Completion.PlannedStopRouteTests.CumulativeExtraDistanceUsesTheLowerLimit [case parameters omitted] | PASS |
| 33 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.OsrmFailuresAreMappedWithoutSharedServiceChanges [case parameters omitted] | PASS |
| 34 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.MissingUuidIsRequiredOnlyAfterCutover | PASS |
| 35 | pure-regression.trx | HumRah.Tests.Completion.IndividualRiderFlexibilityTests.ServerMaximumAlsoCapsStoredValuesAfterConfigChange | PASS |
| 36 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.VehicleCapacityPolicy [case parameters omitted] | PASS |
| 37 | pure-regression.trx | HumRah.Tests.Completion.AuthPrimitiveTests.InvalidOpaqueSecretsAreRejected [case parameters omitted] | PASS |
| 38 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.ProjectionChecksOrderAndDistance | PASS |
| 39 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.VehicleCapacityPolicy [case parameters omitted] | PASS |
| 40 | pure-regression.trx | HumRah.Tests.Mapping.Batch02PrivateStorageTests.DocumentReadRejectsPathsAndHandlesMissingFile | PASS |
| 41 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.EmptyDegenerateAndDuplicateGeometry | PASS |
| 42 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.CoordinationRequiresAnExplicitEfTransaction | PASS |
| 43 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.TextLimitsRemainEnforced [case parameters omitted] | PASS |
| 44 | pure-regression.trx | HumRah.Tests.Completion.AuthPrimitiveTests.SecretsHaveAtLeast256BitsAndHashesAreNotRawCredentials | PASS |
| 45 | pure-regression.trx | HumRah.Tests.Infrastructure.SetupTests.TestDatabaseName_IsSeparate | PASS |
| 46 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.OsrmFailuresAreMappedWithoutSharedServiceChanges [case parameters omitted] | PASS |
| 47 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.NormalizePhone_ReturnsCanonicalPhoneOrNull [case parameters omitted] | PASS |
| 48 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.SignupRejectsFourthEmergencyContact | PASS |
| 49 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_ReturnsExpectedError [case parameters omitted] | PASS |
| 50 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.MissingLocationDatabaseReturnsUnavailable | PASS |
| 51 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_ReturnsExpectedError [case parameters omitted] | PASS |
| 52 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.VehicleMappingAndQueryAreSafeBeforeApproval [case parameters omitted] | PASS |
| 53 | pure-regression.trx | HumRah.Tests.Completion.IndividualRiderFlexibilityTests.EfOnlyMapsTheColumnWhenExplicitlyEnabled [case parameters omitted] | PASS |
| 54 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.FlexibleParticipantCanAcceptTheOtherValue [case parameters omitted] | PASS |
| 55 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.FiveHundredCharactersAccepted | PASS |
| 56 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.EmptyUuidIsAlwaysRejected [case parameters omitted] | PASS |
| 57 | pure-regression.trx | HumRah.Tests.Completion.IndividualRiderFlexibilityTests.BothEndpointsMustRespectTheSelectedLimit | PASS |
| 58 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.AirConditioningUsesDriverCapabilityAndPreservesLockedAgreement | PASS |
| 59 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.MalformedUuidFailsJsonBinding | PASS |
| 60 | pure-regression.trx | HumRah.Tests.Completion.AuthPrimitiveTests.InvalidOpaqueSecretsAreRejected [case parameters omitted] | PASS |
| 61 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.VehicleCapacityPolicy [case parameters omitted] | PASS |
| 62 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_ReturnsExpectedError [case parameters omitted] | PASS |
| 63 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.EmptyUuidIsAlwaysRejected [case parameters omitted] | PASS |
| 64 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.InvalidGeographicCoordinatesAreRejected [case parameters omitted] | PASS |
| 65 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.EmptyPreferenceAgreementIsValid | PASS |
| 66 | pure-regression.trx | HumRah.Tests.Completion.ShareMappingTests.ReusesActualShareRideAndGatesOnlyTheNewColumns [case parameters omitted] | PASS |
| 67 | pure-regression.trx | HumRah.Tests.Completion.EndpointInventoryTests.ExportActualControllerRoutesAndRejectReservedConstrainedParameters | PASS |
| 68 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.NormalizePhone_ReturnsCanonicalPhoneOrNull [case parameters omitted] | PASS |
| 69 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_ReturnsExpectedError [case parameters omitted] | PASS |
| 70 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.UnrelatedDatabaseFailureIsNotAnIdempotentSuccess | PASS |
| 71 | pure-regression.trx | HumRah.Tests.SavedPlaces.SavedPlaceTests.SixthStopIsRejected | PASS |
| 72 | pure-regression.trx | HumRah.Tests.Completion.ShareMappingTests.ReusesActualShareRideAndGatesOnlyTheNewColumns [case parameters omitted] | PASS |
| 73 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.NormalizePhone_ReturnsCanonicalPhoneOrNull [case parameters omitted] | PASS |
| 74 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.FlexibleParticipantCanAcceptTheOtherValue [case parameters omitted] | PASS |
| 75 | pure-regression.trx | HumRah.Tests.Completion.PlannedStopRouteTests.CumulativeExtraDistanceUsesTheLowerLimit [case parameters omitted] | PASS |
| 76 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.VehicleCapacityPolicy [case parameters omitted] | PASS |
| 77 | pure-regression.trx | HumRah.Tests.Mapping.Batch03TileTests.TileMediaTypeAndEncodingMatchBytes [case parameters omitted] | PASS |
| 78 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.DriverAloneCoversCost | PASS |
| 79 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.InvalidGeographicCoordinatesAreRejected [case parameters omitted] | PASS |
| 80 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_ReturnsExpectedError [case parameters omitted] | PASS |
| 81 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.HalfJourneyCostsOneQuarter | PASS |
| 82 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.IdenticalRetryUsesOrdinalValidatedContent | PASS |
| 83 | pure-regression.trx | HumRah.Tests.Completion.PlannedStopRouteTests.NearbyStopsUseOneDirectBaseline | PASS |
| 84 | pure-regression.trx | HumRah.Tests.Completion.IndividualRiderFlexibilityTests.SelectedValueRespectsDefaultAndEndpointCap [case parameters omitted] | PASS |
| 85 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_ReturnsExpectedError [case parameters omitted] | PASS |
| 86 | pure-regression.trx | HumRah.Tests.Mapping.Batch03TileTests.XyzUsesTmsRowAndSupportsConcurrentReadOnlyLookups | PASS |
| 87 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_AcceptsContactOptions [case parameters omitted] | PASS |
| 88 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.Haversine_UsesMetersAndIsSymmetric | PASS |
| 89 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.ConflictingRetryNeverDisclosesOriginalContent [case parameters omitted] | PASS |
| 90 | pure-regression.trx | HumRah.Tests.Mapping.Batch06VisualGuidanceTests.UpcomingTurnAndArrivalUseRemainingStepDistances | PASS |
| 91 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.FlexibleParticipantCanAcceptTheOtherValue [case parameters omitted] | PASS |
| 92 | pure-regression.trx | HumRah.Tests.Matching.Batch04CarpoolingTests.OverlapConservesCostAndRespectsCap | PASS |
| 93 | pure-regression.trx | HumRah.Tests.SavedPlaces.SavedPlaceTests.EmptyStopoversAreAnArray | PASS |
| 94 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_AcceptsContactOptions [case parameters omitted] | PASS |
| 95 | pure-regression.trx | HumRah.Tests.Completion.DelayedPublicRouteTests.DelayedRouteIsReusedOnlyWhenOrderedInputsMatch [case parameters omitted] | PASS |
| 96 | pure-regression.trx | HumRah.Tests.SavedPlaces.SavedPlaceTests.InvalidCoordinateIsRejected | PASS |
| 97 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.NormalizePhone_ReturnsCanonicalPhoneOrNull [case parameters omitted] | PASS |
| 98 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.SignupRejectsEquivalentEmergencyPhones | PASS |
| 99 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.NormalizePhone_ReturnsCanonicalPhoneOrNull [case parameters omitted] | PASS |
| 100 | pure-regression.trx | HumRah.Tests.Completion.PlannedStopRouteTests.SecondStopCannotExtendFirstStopsCorridor | PASS |
| 101 | pure-regression.trx | HumRah.Tests.Messaging.MessageIdempotencyTests.ConflictingRetryNeverDisclosesOriginalContent [case parameters omitted] | PASS |
| 102 | pure-regression.trx | HumRah.Tests.Authentication.SignupBusinessLogicTests.Validate_ReturnsExpectedError [case parameters omitted] | PASS |
| 103 | pure-regression.trx | HumRah.Tests.Mapping.Batch03MappingTests.ProjectionAndSlicingPreserveRouteDirection | PASS |
| 104 | pure-regression.trx | HumRah.Tests.Completion.Batch1CompletionTests.RegistrationNormalizationMatchesSqlExpression [case parameters omitted] | PASS |
| 105 | pure-regression.trx | HumRah.Tests.Completion.IndividualRiderFlexibilityTests.EfOnlyMapsTheColumnWhenExplicitlyEnabled [case parameters omitted] | PASS |
| 106 | pure-regression.trx | HumRah.Tests.Completion.AuthPrimitiveTests.RevocationAbortsOnlyTheTargetSession | PASS |
| 107 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.OptionalWaypointNeverBlocksPassengerActionsOrCompletion [case parameters omitted] | PASS |
| 108 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.OptionalWaypointNeverBlocksPassengerActionsOrCompletion [case parameters omitted] | PASS |
| 109 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.OptionalRetirementPreservesFaresSeatsDistancesAndCompletionIdempotency | PASS |
| 110 | sql-regression.trx | HumRah.Tests.Completion.ResourceLockProviderTests.SeparateKeysProceedAndSameKeyWaitsUntilRollback | PASS |
| 111 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.IdenticalLocationsKeepTheExistingStableTieBreaker [case parameters omitted] | PASS |
| 112 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.UnreliableGpsDoesNotRetireWaypoints [case parameters omitted] | PASS |
| 113 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.ManualCompletionRemainsOptionalAndCannotCompleteARetiredStop | PASS |
| 114 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.UnreliableGpsDoesNotRetireWaypoints [case parameters omitted] | PASS |
| 115 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.ZeroPassengersAndRepeatedCompletionRetireOptionalStopsWithoutVisitClaims | PASS |
| 116 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.IdenticalLocationsKeepTheExistingStableTieBreaker [case parameters omitted] | PASS |
| 117 | sql-regression.trx | HumRah.Tests.Authentication.SignupRollbackTests.ContactSaveFailure_RollsBackAlreadyInsertedUser | PASS |
| 118 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.UnreliableGpsDoesNotRetireWaypoints [case parameters omitted] | PASS |
| 119 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.FourReverseInsertedBookingsFollowInterleavedGeographicOrder | PASS |
| 120 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.NoShowKeepsRetirementAfterPassengerStopsAreRemoved | PASS |
| 121 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.RealBookingAcceptanceInReverseOrderStillUsesGeographicPassengerSequence | PASS |
| 122 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.WaypointsAddNoDwellButPassengerBoardingTimeRemains | PASS |
| 123 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.UnreliableGpsDoesNotRetireWaypoints [case parameters omitted] | PASS |
| 124 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.OptionalWaypointNeverBlocksPassengerActionsOrCompletion [case parameters omitted] | PASS |
| 125 | sql-regression.trx | HumRah.Tests.SavedPlaces.SavedPlaceProviderTests.ActualEfProviderReportsRequiredSessionSettings | PASS |
| 126 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.RetiredWaypointCannotReturnDuringRerouteCooldown | PASS |
| 127 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.OptionalWaypointNeverBlocksPassengerActionsOrCompletion [case parameters omitted] | PASS |
| 128 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.IdenticalLocationsKeepTheExistingStableTieBreaker [case parameters omitted] | PASS |
| 129 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.ReliableGpsPassesWaypointsWithoutButtonsAndKeepsRetirementAfterNavigationReset | PASS |
| 130 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.OptionalStopsDoNotWeakenAuthorizationPassengerOrderOrNoShowWait | PASS |
| 131 | sql-regression.trx | HumRah.Tests.Completion.ResourceLockProviderTests.TimedOutResourceWaitAndExceptionDoNotLeakLocks | PASS |
| 132 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.NavigationAndEtaExcludeRetiredStopsAndInvalidateOldPredictions | PASS |
| 133 | sql-regression.trx | HumRah.Tests.Completion.WriteCoordinationProviderTests.SecondConnectionWaitsUntilTheFirstTransactionEnds | PASS |
| 134 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.CancellationDoesNotPretendToReachOrRetireAWaypoint | PASS |
| 135 | sql-regression.trx | HumRah.Tests.Completion.OptionalDriverWaypointTests.GpsNeverCompletesPassengerActionsOrRetiresWaypointsBeyondPendingPassenger | PASS |

## Flutter analyzer and tests

Analyzer exit1 reports0 errors, 3 warnings, 54 infos. No Flutter file changed and FIN-06 was not implemented. Full suite exit0:82 passed. Raw output is retained as evidence; APK builds were not unnecessarily repeated for this backend-only change. Previous APK results remain historical, not a fresh83-A device/install test.

```text
Analyzing fyp...                                                

   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_details_screen.dart:584:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_occurrences_screen.dart:60:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_occurrences_screen.dart:115:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_occurrences_screen.dart:122:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_occurrences_screen.dart:192:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_occurrences_screen.dart:257:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_occurrences_screen.dart:285:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_occurrences_screen.dart:293:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_route_form.dart:646:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_routes_screen.dart:277:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_routes_screen.dart:281:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_schedule_form.dart:201:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_schedule_form.dart:217:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_schedules_screen.dart:55:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_schedules_screen.dart:71:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\group_schedules_screen.dart:106:9 - curly_braces_in_flow_control_structures
warning - The declaration '_completeVerification' isn't referenced. Try removing the declaration of '_completeVerification' - lib\Screens\Common\profilescreen.dart:166:16 - unused_element
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Common\regular_groups_screen.dart:422:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverbookings.dart:143:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverbookings.dart:153:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverbookings.dart:167:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverbookings.dart:249:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverbookings.dart:268:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverdeparturepreferences.dart:557:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverdeparturepreferences.dart:770:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverhome.dart:1426:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverhome.dart:1454:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverjourney.dart:2141:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Rider\riderhome.dart:1005:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Rider\riderhome.dart:1030:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Rider\riderjourney.dart:1628:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Rider\ridermytrips.dart:780:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Rider\ridermytrips.dart:791:9 - curly_braces_in_flow_control_structures
   info - Don't invoke 'print' in production code. Try using a logging framework - lib\services\driver_ride_service.dart:351:5 - avoid_print
   info - Don't invoke 'print' in production code. Try using a logging framework - lib\services\driver_ride_service.dart:352:5 - avoid_print
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\services\journey_sharing_service.dart:163:7 - curly_braces_in_flow_control_structures
warning - Unused import: 'package:fyp/widgets/notification_badge.dart'. Try removing the import directive - lib\widgets\drawer.dart:8:8 - unused_import
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\journey_sharing_sheet.dart:68:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\journey_sharing_sheet.dart:198:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\journey_sharing_sheet.dart:203:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\journey_sharing_sheet.dart:250:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\journey_sharing_sheet.dart:260:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\journey_sharing_sheet.dart:301:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\report_issue_sheet.dart:97:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\report_issue_sheet.dart:107:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\report_issue_sheet.dart:119:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\ride_safety_sheet.dart:83:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\ride_safety_sheet.dart:104:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\ride_safety_sheet.dart:119:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\ride_safety_sheet.dart:143:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\widgets\ride_safety_sheet.dart:158:7 - curly_braces_in_flow_control_structures
warning - The value of the field '_selectionVersion' isn't used. Try removing the field, or using it - lib\widgets\stopoversheet.dart:56:7 - unused_field
   info - Don't invoke 'print' in production code. Try using a logging framework - tool\lecture17_api_test.dart:13:5 - avoid_print
   info - Don't invoke 'print' in production code. Try using a logging framework - tool\lecture17_api_test.dart:18:5 - avoid_print
   info - Don't invoke 'print' in production code. Try using a logging framework - tool\lecture17_api_test.dart:23:5 - avoid_print
   info - Don't invoke 'print' in production code. Try using a logging framework - tool\lecture17_api_test.dart:28:5 - avoid_print
   info - Don't invoke 'print' in production code. Try using a logging framework - tool\lecture17_api_test.dart:37:5 - avoid_print

57 issues found. (ran in 143.5s)

```

## All failures, retries and unexecuted work

- BLOCKED: first new API harness attempt completed five setup checks then stopped before its first prohibited PUT: SQL alias RowCount was reserved. Corrected only the test query to [RowCount]; original attempt/fixtures are retained. Final retry57/57 PASS is recorded separately, not substituted into the failed attempt.
- FAIL: two stale legacy preference assertions, explained above; script exit1 retained.
- FAIL: Flutter analyzer command exit1 for unchanged warning/info findings; zero analyzer errors.
- NOT TESTED: physical-device UI/GPS/background/offline-map/camera/private document viewing and final installation. No Android device workflow is claimed.
- NOT TESTED: notification worker delivery/retry/expiry (worker intentionally disabled), exhaustive GroupFirst timing and all broad final-audit133 unverified units.
- NOT TESTED: unsupported Web Locks/cross-tab browser behaviour, Web map CDN cold-cache and Web uploads.
- NOT TESTED: new store signing or APK generation; prior artifacts remain unchanged.
- NOT TESTED / OUT OF SCOPE: FIN-03 through FIN-06 corrections and83-B implementation.

## Main preservation and Testing operational changes

Main SQL access was SELECT-only; before/after per-table counts and BINARY_CHECKSUM aggregates are identical. Those coarse fingerprints corroborate command inspection and are not cryptographic row equality. No main API start, main business DML, SQL DDL, migration, dependency upgrade, commit, push or reset. Both DbContexts were verified by active TestEnvironmentGuard; detailed schema guards remained intentionally commented.

| Testing table | Before | After | Net change |
| --- | --- | --- | --- |
| [dbo].[AuthRefreshToken] | 199 | 218 | 19 |
| [dbo].[AuthSession] | 182 | 201 | 19 |
| [dbo].[BookingPickupEstimate] | 8 | 11 | 3 |
| [dbo].[DriverDocument] | 573 | 630 | 57 |
| [dbo].[EmergencyContact] | 634 | 677 | 43 |
| [dbo].[GroupMembers] | 54 | 55 | 1 |
| [dbo].[JourneyPreference] | 189 | 221 | 32 |
| [dbo].[Notification] | 1421 | 1685 | 264 |
| [dbo].[RideBooking] | 209 | 262 | 53 |
| [dbo].[RideCostCalculation] | 236 | 294 | 58 |
| [dbo].[RideEvent] | 648 | 788 | 140 |
| [dbo].[RideGroup] | 27 | 28 | 1 |
| [dbo].[RideLiveStatus] | 39 | 48 | 9 |
| [dbo].[RideNavigationState] | 14 | 20 | 6 |
| [dbo].[RideRequest] | 237 | 296 | 59 |
| [dbo].[RiderTripPlan] | 287 | 352 | 65 |
| [dbo].[RideSeat] | 252 | 317 | 65 |
| [dbo].[RideShare] | 166 | 203 | 37 |
| [dbo].[ShareRide] | 23 | 24 | 1 |
| [dbo].[Stopover] | 513 | 654 | 141 |
| [dbo].[User] | 753 | 841 | 88 |
| [dbo].[UserPreference] | 3 | 5 | 2 |
| [dbo].[Vehicle] | 151 | 180 | 29 |

Authorized synthetic data remains:88 new users, 37 rides, 65 plans, 59 requests, 53 bookings and other recorded dependants. Some test-owned rows are rolled back/released/cancelled/removed by existing application/provider fixture rules; net changes are not a count of every attempted INSERT. Auth session and refresh rows each increased19. Thirty-two synthetic driver-document PNG uploads (2176 bytes total) remain in isolated storage. No pre-existing data cleanup/reset was performed. All new integer primary-key IDs are in [fixture-row-ids.json](<C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/lecture-83a/fixture-row-ids.json>); opaque session/refresh identifiers and secrets are omitted. The whole-DB no-edit snapshots demonstrate that forbidden requests changed none of these values or existing rows.

Post-test65 FK orphan queries per database and six lifecycle/relationship/window aggregates each returned0. No schema change was issued; accepted Testing-only CK_RiderTripPlan_FlexibilityNonnegative difference remains.

## Final Testing API

| Item | Observed |
| --- | --- |
| PID | 16260 |
| Started UTC | 2026-12-07T05:56:47.6510689Z |
| Marker/listener identity | true |
| Binding | 127.0.0.1:5285 |
| Catalog | fyp_Humrah_Test |
| Environment | Testing |
| Unauthenticated HTTP | 401 |
| Still running | true |
| Main API listening | false |

No process was terminated by this task. Existing API had already been stopped; the free port was verified before build/restart. No assumption was made that old PID35944 remained valid. The current known Testing API is left running.

## Acceptance

FIN-01 and FIN-02: **RESOLVED** for the exposed user API. AUD-03 and AUD-04: **NOT APPLICABLE** under the enforced no-editor scope. **LECTURE 83-A COMPLETE — READY FOR LECTURE 83-B**. This scoped acceptance does not erase the two unrelated stale test failures, analyzer findings or remaining final/device regression work.
