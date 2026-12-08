# HumRah — Actual builds and test results

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

## Actual commands and results

Flutter executable: C:/Users/UC/Downloads/Compressed/flutter/bin/flutter.bat. Existing dotnet/Android dependencies only; no pub get, package upgrade, migration or signing change was performed. Normal compiler/Gradle/.dart_tool/bin/obj/test artifacts were generated.

| Check | Working directory/target | Command | Exit | Actual result |
| --- | --- | --- | --- | --- |
| Flutter analyzer | D:/fyp | flutter analyze --no-pub | 1 | 0 errors,3 warnings,54 infos;57 findings |
| Flutter tests | D:/fyp | flutter test --no-pub --reporter expanded | 0 | 82 passed,0 failed |
| Android debug | D:/fyp | flutter build apk --debug --no-pub | 0 | app-debug.apk;222735919 bytes |
| Android release feasibility | D:/fyp | flutter build apk --release --no-pub | 0 | app-release.apk;96326745 bytes; existing debug signing retained |
| Backend build | D:/fyp_Humrah | dotnet build fyp_Humrah/fyp_Humrah.csproj --no-restore --verbosity minimal | 0 | 2 warnings,0 errors |
| Backend unit initial attempt | D:/fyp_Humrah | dotnet test ... --no-restore --filter <16 inspected classes> | 1 | Build copy failed MSB3027/MSB3021 after API startup locked DLL; tests not executed in this attempt |
| Backend unit retry | D:/fyp_Humrah | dotnet test tests/HumRah.Tests/HumRah.Tests.csproj --no-restore -p:BuildProjectReferences=false --filter <16 inspected classes> --logger trx;LogFileName=pure-regression.trx | 0 | 106 passed,0 failed,0 skipped; reuses freshly built current production assembly |
| Backend SQL provider | D:/fyp_Humrah | dotnet test tests/HumRah.Tests/HumRah.Tests.csproj --no-build --no-restore --filter OptionalDriverWaypointTests&#124;ResourceLockProviderTests&#124;WriteCoordinationProviderTests&#124;SignupRollbackTests&#124;SavedPlaceProviderTests | 0 | 29 passed,0 failed,0 skipped;24 waypoint +5 other provider/lock/rollback tests |
| Guarded API smoke | Audit staging | preflight.ps1; start-and-verify.ps1 using existing Start-TestApi.ps1 -IsolationVerified -UseProvidedSigningKey -SkipBuild | 0 | 27 recorded PASS; one expected Testing OpenAPI404 marked NOT TESTED; setup CSV two PASS |
| Group initial live | Testing5285 | Batch08-Groups.ps1 -IsolationVerified -MultiplePassengers | 1 | 38 PASS/3 FAIL; verification409 then dependent publication fixture failures |
| Group serialized final | Testing5285 | group-final.ps1 (inspected existing suite plus exact receipt/ACK checks) | 0 | 79 PASS/0 FAIL; current API/SQL/actual OSRM + synthetic GPS |
| Custom live workflow first | Testing5285 | live-workflow.ps1 | Wrapper0 | Stopped at count-based signup fixture; no downstream PASS credited |
| Custom live workflow second | Testing5285 | live-workflow.ps1 | Wrapper0 | Stopped at wrong audit-only shareUrl parsing; prior checks preserved; read receipt sent no body415 |
| Custom live workflow final | Testing5285 | live-workflow-final.ps1 | Wrapper0 | 44 assertions:40 PASS/4 FAIL. Two real edit-scope violations; two audit-harness request/status mistakes subsequently corrected in group suite. Exit alone is not success. |
| Read-only diagnostics | Main + Testing | read-only-diagnostics / orphans / states / legacy; local metadata retry | 0 after retries | 35/34 tables, application parity except documented constraint/tooling;65 FK checks each0; all stated aggregates0 |
| Post-test ledger | Main + Testing | db-snapshot.ps1 before/after; fixture-ledger.ps1; edit-persistence.ps1 | 0 | Main coarse fingerprints unchanged; retained synthetic row IDs/deltas recorded; SOS retries persisted one event |

## Interpretation of nonpassing attempts

The initial unit command collided with the freshly started API DLL. The successful retry used BuildProjectReferences=false; it did not suppress tests or alter source, and the production backend had already built successfully.

The first custom signup attempt ran during provider fixture creation. The existing signup helper compares global User/EmergencyContact counts, so concurrent fixture inserts can invalidate its assertion; the serial retry succeeded. This is consistent with harness interference, not proof of a signup application failure. Initial group verification409 and dependent400 publication failures did not recur in the serialized79-pass run. SQL logs contained a transient deadlock; no locks or transactions were weakened.

The final custom run’s read receipt mistakenly used upToMessageId, producing400; the actual DTO is throughMessageId. It also expected200 for read-all instead of the contract204. The serialized group run verified both corrected contracts with204. They are harness errors, not current Flutter bugs. Sharing returns relativeUrl; an earlier harness expected shareUrl and stopped. The corrected run completed the journey, anonymous share invalidation and both ratings. Original failing evidence is retained; no report silently turns raw failed assertions into passing rows.

Metadata restriction/timeout and PowerShell builder-key errors occurred only in audit tooling. Successful metadata comparison used existing local diagnostic connection; mutation credentials remained the restricted Testing principal.

## Actual automated suites

Backend pure tests106 + selected SQL tests29 =135 passing backend cases. This is not the entire unfiltered backend suite. Flutter full current suite82 passes. The24 selected waypoint cases include interleaving, same-location stable tie-breaks, reverse accepted geography, cancellation/no-show, zero passengers/repeated completion, GPS reliability/pass-through, route-reset/reroute and no optional dwell. Provider tests use deterministic router/GPS/realtime collaborators; live group HTTP uses real OSRM with synthetic location fixes. Neither is a physical-drive test.

| SQL class | Executed passing cases |
| --- | --- |
| OptionalDriverWaypointTests | 24 |
| SavedPlaceProviderTests | 1 |
| ResourceLockProviderTests | 2 |
| WriteCoordinationProviderTests | 1 |
| SignupRollbackTests | 1 |

## Raw final custom workflow assertions

| Scenario | Expected | Actual | Raw result |
| --- | --- | --- | --- |
| Actual OSRM/rider request/driver acceptance and locked fare base script | completed | completed | PASS |
| Outsider cannot read individual booking | 404 | 404 | PASS |
| Unauthenticated booking denied | 401 | 401 | PASS |
| FINAL SCOPE: persisted trip-plan update must be disabled | 403/404/405/410 | 200 | FAIL |
| Ordinary ride publication | 201 | 201 | PASS |
| FINAL SCOPE: published ride update must be disabled | 403/404/405/410 | 200 | FAIL |
| Removed limited PATCH is unreachable | 404 | 404 | PASS |
| Invitation rider trip created | 201 | 201 | PASS |
| Driver-side matching uses actual OSRM | 200 | 200 | PASS |
| Driver sends invitation | 201 | 201 | PASS |
| Rider reads fresh invitation preview | 200 | 200 | PASS |
| Rider accepts driver invitation | 200 | 200 | PASS |
| Seat allocated atomically in SQL | 1 | 1 | PASS |
| Driver reads booking details | 200 | 200 | PASS |
| Rider reads booking details | 200 | 200 | PASS |
| Start near-departure invitation journey | 200 | 200 | PASS |
| Send message and safely retry identical UUID | 200,200 | 200,200 | PASS |
| Message retry persists one row | 1 | 1 | PASS |
| Unrelated user cannot read conversation | 404 | 404 | PASS |
| Driver reads messages | 200 | 200 | PASS |
| Driver marks messages read | 204 | 400 | FAIL |
| SOS safe retry returns truthful no-dispatch response | 200,200 | 200,200 | PASS |
| Issue recorded | 200 | 200 | PASS |
| Issue history readable by owner | 200 | 200 | PASS |
| Unrelated participant cannot send SOS | 404 | 404 | PASS |
| Create limited journey share | 200 | 200 | PASS |
| Anonymous valid shared journey read | 200 | 200 | PASS |
| Share history never returns raw token | 200 | 200 | PASS |
| Unrelated user cannot revoke share | 404 | 404 | PASS |
| Invitation journey arrive | 200 | 200 | PASS |
| Invitation journey pickup | 200 | 200 | PASS |
| Invitation journey drop-off | 200 | 200 | PASS |
| Complete invitation journey | 200 | 200 | PASS |
| Repeated completion remains safe | 200 | 200 | PASS |
| Share invalidated after completion | 410 | 410 | PASS |
| Final fare persisted under both accepted ceilings | true | true | PASS |
| Rider rates completed booking | 201 | 201 | PASS |
| Driver rates completed booking | 201 | 201 | PASS |
| Duplicate rating rejected | 409 | 409 | PASS |
| Submitted rating retrieved | 200 | 200 | PASS |
| Driver history actual backend | 200 | 200 | PASS |
| Notification list actual backend | 200 | 200 | PASS |
| Unread count actual backend | 200 | 200 | PASS |
| Mark all notifications read | 200 | 204 | FAIL |

## Raw final group assertions

```csv
"Scenario","Status","Expected","Actual","Proof"
"Anonymous group list","PASS","401","401","True"
"Blank group name","PASS","400","400","True"
"Overlong group name","PASS","400","400","True"
"Create private group at field limits","PASS","200","200","True"
"Creator membership persisted","PASS","1","1","True"
"Nonmember denied group details","PASS","404","404","True"
"Creator group list contains group","PASS","200","200","True"
"Creator updates group","PASS","200","200","True"
"Self invite denied","PASS","400","400","True"
"Missing invite recipient","PASS","404","404","True"
"Concurrent duplicate invite leaves one pending","PASS","200,409","200,409","True"
"Outsider cannot accept invitation","PASS","404","404","True"
"Accept group invitation","PASS","200","200","True"
"Repeat accepted invitation","PASS","200","200","True"
"Member list contains group","PASS","200","200","True"
"Existing member cannot be reinvited","PASS","409","409","True"
"Member cannot manage group","PASS","403","403","True"
"Recipient group notification persisted","PASS","True","True","True"
"Reject invitation","PASS","200","200","True"
"Invite second passenger","PASS","200","200","True"
"Second passenger joins group","PASS","200","200","True"
"Invalid group route latitude","PASS","400","400","True"
"Noncreator cannot create template","PASS","403","403","True"
"Local OSRM group route creation","PASS","200","200","True"
"Members list routes","PASS","200","200","True"
"Outsiders cannot list routes","PASS","404","404","True"
"Invalid days mask","PASS","400","400","True"
"Member cannot create schedule","PASS","403","403","True"
"Recurring schedule persisted","PASS","200","200","True"
"PKT occurrence projects departure to UTC","PASS","200","200","True"
"Opt into Driver mode","PASS","204","204","True"
"Verified creator through HTTP multipart","PASS","200","200","True"
"Unverified member cannot publish group ride","PASS","403","403","True"
"Publish restricted scheduled occurrence","PASS","201","201","True"
"Group and schedule linkage persisted","PASS","True","True","True"
"Member matches group ride","PASS","200","200","True"
"Nonmember cannot see restricted candidate","PASS","200","200","True"
"Nonmember direct group request denied","PASS","404","404","True"
"Membership does not reserve seats","PASS","0","0","True"
"Member creates ride request","PASS","201","201","True"
"Driver accepts and locks group booking","PASS","200","200","True"
"Other passenger matches same ride","PASS","True","True","True"
"Second passenger request","PASS","201","201","True"
"Second passenger booking confirmed","PASS","200","200","True"
"Remove member after booking","PASS","204","204","True"
"Former member retains booking access","PASS","200","200","True"
"Concurrent private messages persist their notices","PASS","200,200","200,200","True"
"Unrelated group fixture cannot read booking messages","PASS","404","404","True"
"Start group ride","PASS","200","200","True"
"Multi-passenger driver sharing","PASS","200","200","True"
"Multi-passenger accurate driver fix","PASS","200","200","True"
"Passenger opts into own booking tracking","PASS","200","200","True"
"Persist passenger GPS for booked seat","PASS","200","200","True"
"Rider payload exposes only own booking location","PASS","200","200","True"
"Cross-booking message read denied","PASS","404","404","True"
"Passenger opts into own booking tracking","PASS","200","200","True"
"Persist passenger GPS for booked seat","PASS","200","200","True"
"Rider payload exposes only own booking location","PASS","200","200","True"
"Cross-booking message read denied","PASS","404","404","True"
"Two pickup ETA rows persist near shared pickup","PASS","200","200","True"
"Ordered multi-passenger arrive","PASS","200","200","True"
"Ordered multi-passenger pickup","PASS","200","200","True"
"Ordered multi-passenger arrive","PASS","200","200","True"
"Ordered multi-passenger pickup","PASS","200","200","True"
"Ordered multi-passenger drop-off","PASS","200","200","True"
"Completed passenger switches while overall journey active","PASS","204","204","True"
"Ordered multi-passenger drop-off","PASS","200","200","True"
"Completed passenger switches while overall journey active","PASS","204","204","True"
"Complete two-passenger group journey","PASS","200","200","True"
"Independent segment formula matches both persisted payments","PASS","True","True","True"
"Template stops preserve SQL and API order","PASS","200","200","True"
"Creator cannot leave via member endpoint","PASS","409","409","True"
"Deactivate schedule","PASS","204","204","True"
"Inactive schedule cannot project occurrences","PASS","404","404","True"
"Deactivate route template","PASS","204","204","True"
"Deactivate group","PASS","204","204","True"
"Repeated deactivation hides inactive group","PASS","404","404","True"
"Contract-correct message read receipt","PASS","204","204","True"
"Contract-correct mark all notifications read","PASS","204","204","True"

```

## Flutter analyzer — exact current output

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

57 issues found. (ran in 8.8s)

```

## Build and unit summaries

### backend-build

```text
D:\fyp_Humrah\fyp_Humrah\Models\fyp_HumrahContext.cs(77,10): warning CS1030: #warning: 'To protect potentially sensitive information in your connection string, you should move it out of source code. You can avoid scaffolding the connection string by using the Name= syntax to read it from configuration - see https://go.microsoft.com/fwlink/?linkid=2131148. For more guidance on storing connection strings, see https://go.microsoft.com/fwlink/?LinkId=723263.' [D:\fyp_Humrah\fyp_Humrah\fyp_Humrah.csproj]
D:\fyp_Humrah\fyp_Humrah\Services\Verification\DriverVerification\DriverVerificationService.cs(33,33): warning CS8629: Nullable value type may be null. [D:\fyp_Humrah\fyp_Humrah\fyp_Humrah.csproj]
  fyp_Humrah -> D:\fyp_HumRah\fyp_Humrah\bin\Debug\net10.0\fyp_Humrah.dll

Build succeeded.

D:\fyp_Humrah\fyp_Humrah\Models\fyp_HumrahContext.cs(77,10): warning CS1030: #warning: 'To protect potentially sensitive information in your connection string, you should move it out of source code. You can avoid scaffolding the connection string by using the Name= syntax to read it from configuration - see https://go.microsoft.com/fwlink/?linkid=2131148. For more guidance on storing connection strings, see https://go.microsoft.com/fwlink/?LinkId=723263.' [D:\fyp_Humrah\fyp_Humrah\fyp_Humrah.csproj]
D:\fyp_Humrah\fyp_Humrah\Services\Verification\DriverVerification\DriverVerificationService.cs(33,33): warning CS8629: Nullable value type may be null. [D:\fyp_Humrah\fyp_Humrah\fyp_Humrah.csproj]
    2 Warning(s)
    0 Error(s)

Time Elapsed 00:00:16.75

```

### backend-pure-tests-retry

```text
  HumRah.Tests -> D:\fyp_Humrah\tests\HumRah.Tests\bin\Debug\net10.0\HumRah.Tests.dll
Test run for D:\fyp_Humrah\tests\HumRah.Tests\bin\Debug\net10.0\HumRah.Tests.dll (.NETCoreApp,Version=v10.0)
A total of 1 test files matched the specified pattern.
Results File: C:\Users\UC\.codex\visualizations\2026\12\05\01a246e4-5b1d-7cc2-9dcb-8725e5396e42\final-audit\test-results\pure-regression.trx

Passed!  - Failed:     0, Passed:   106, Skipped:     0, Total:   106, Duration: 7 s - HumRah.Tests.dll (net10.0)

```

### backend-sql-tests

```text
Test run for D:\fyp_Humrah\tests\HumRah.Tests\bin\Debug\net10.0\HumRah.Tests.dll (.NETCoreApp,Version=v10.0)
A total of 1 test files matched the specified pattern.
Results File: C:\Users\UC\.codex\visualizations\2026\12\05\01a246e4-5b1d-7cc2-9dcb-8725e5396e42\final-audit\test-results\sql-regression.trx

Passed!  - Failed:     0, Passed:    29, Skipped:     0, Total:    29, Duration: 2 m 50 s - HumRah.Tests.dll (net10.0)

```

### flutter-debug

```text
Running Gradle task 'assembleDebug'...                          
WARNING: A restricted method in java.lang.System has been called
WARNING: java.lang.System::load has been called by net.rubygrapefruit.platform.internal.NativeLibraryLoader in an unnamed module (file:/C:/Users/UC/.gradle/wrapper/dists/gradle-9.3.1-all/9ot9r568e8zfvvd4mn8rbu1j0/gradle-9.3.1/lib/native-platform-0.22-milestone-29.jar)
WARNING: Use --enable-native-access=ALL-UNNAMED to avoid a warning for callers in this module
WARNING: Restricted methods will be blocked in a future release unless native access is enabled

Running Gradle task 'assembleDebug'...                            128.9s
√ Built build\app\outputs\flutter-apk\app-debug.apk

```

### flutter-release

```text
Running Gradle task 'assembleRelease'...                        
WARNING: A restricted method in java.lang.System has been called
WARNING: java.lang.System::load has been called by net.rubygrapefruit.platform.internal.NativeLibraryLoader in an unnamed module (file:/C:/Users/UC/.gradle/wrapper/dists/gradle-9.3.1-all/9ot9r568e8zfvvd4mn8rbu1j0/gradle-9.3.1/lib/native-platform-0.22-milestone-29.jar)
WARNING: Use --enable-native-access=ALL-UNNAMED to avoid a warning for callers in this module
WARNING: Restricted methods will be blocked in a future release unless native access is enabled

Font asset "MaterialIcons-Regular.otf" was tree-shaken, reducing it from 1645184 to 17060 bytes (99.0% reduction). Tree-shaking can be disabled by providing the --no-tree-shake-icons flag when building your app.
warning: [options] source value 8 is obsolete and will be removed in a future release
warning: [options] target value 8 is obsolete and will be removed in a future release
warning: [options] To suppress warnings about obsolete options, use -Xlint:-options.
Note: D:\PubCache\hosted\pub.dev\geolocator_android-5.2.1\android\src\main\java\com\baseflow\geolocator\location\LocationMapper.java uses or overrides a deprecated API.
Note: Recompile with -Xlint:deprecation for details.
3 warnings
Note: Some input files use or override a deprecated API.
Note: Recompile with -Xlint:deprecation for details.
Note: Some input files use unchecked or unsafe operations.
Note: Recompile with -Xlint:unchecked for details.
Running Gradle task 'assembleRelease'...                          328.6s
√ Built build\app\outputs\flutter-apk\app-release.apk (91.9MB)

```

## Evidence artifacts and operational changes

All exact commands/harnesses, exit files, TRX results, raw Flutter output, sanitized isolation/metadata/ledger evidence and prior failed attempt logs remain under [final-audit](<C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/final-audit>). Report files are the requested permanent documentation. EndpointInventoryTests additionally regenerated tracked D:/fyp_Humrah/docs/HUMRAH-API-ENDPOINTS.md as a disclosed test artifact; no application source changed. Synthetic retained database deltas/IDs and isolated uploads are disclosed in report06. Notification worker stays off. No physical Android device/emulator was attached (adb devices empty); Docker CLI was not on this shell PATH, while actual OSRM5000 returned200.

## Remaining unverified runtime scenarios

- NOT TESTED/NOT FULLY VERIFIED: All-screen Android navigation/rendering/Figma fidelity and validation UX.
- NOT TESTED/NOT FULLY VERIFIED: Cold offline Android MapLibre rendering, GPS permission denial, accurate real movement and road guidance.
- NOT TESTED/NOT FULLY VERIFIED: Network routing from a phone to the selected local API, USB reverse/LAN and loopback sharing warning.
- NOT TESTED/NOT FULLY VERIFIED: Camera/gallery/native private document round-trip and vehicle reverify/deactivate/remove boundaries.
- NOT TESTED/NOT FULLY VERIFIED: Login/refresh/recovery/logout races against live current clients and legacy profile cached-data privacy.
- NOT TESTED/NOT FULLY VERIFIED: Slow OSRM invitation timeout and post-commit uncertain response reconciliation.
- NOT TESTED/NOT FULLY VERIFIED: Last-seat concurrent HTTP booking acceptance, multi-seat booking and duplicate acceptance stress.
- NOT TESTED/NOT FULLY VERIFIED: GroupFirst timed public release, duplicate occurrence publication race, leave/accept-reject branch coverage.
- NOT TESTED/NOT FULLY VERIFIED: Real SignalR resource delivery, reconnect and token-expiry across two clients.
- NOT TESTED/NOT FULLY VERIFIED: Notification worker delivery, ACK expiry and retry under an enabled controlled worker.
- NOT TESTED/NOT FULLY VERIFIED: Browser sharing UI auto-refresh, clipboard, actual expiry/revocation and own-location disclosure on a phone.
- NOT TESTED/NOT FULLY VERIFIED: Full saved-location/route CRUD and reuse UI across both modes.
- NOT TESTED/NOT FULLY VERIFIED: All rating authorization/feedback boundary and cancelled-history display combinations.
- NOT TESTED/NOT FULLY VERIFIED: Repeated concurrent Booking Details reads during cancellation/release (AUD-14).
- NOT TESTED/NOT FULLY VERIFIED: Unsupported Web Locks browsers, cross-tab logout/refresh, cold Web map CDN and Web file uploads.