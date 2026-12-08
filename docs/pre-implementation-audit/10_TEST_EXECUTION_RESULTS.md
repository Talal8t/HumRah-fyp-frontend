# HumRah — Actual test execution results

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

## Commands and observed results

Absolute Flutter executable: C:/Users/UC/Downloads/Compressed/flutter/bin/flutter.bat. Backend commands used existing installed dotnet. Diagnostic shell was cmd.exe/PowerShell with no profiles. Builds/tests write normal generated caches/output; no source/dependency install was requested.

| Command/check | Directory/target | Exit/result | Actual output | Evidence boundary |
| --- | --- | --- | --- | --- |
| flutter analyze --no-pub | D:/fyp | 1 | 0 errors,3 warnings,47 infos;50 findings | Static analyzer only |
| flutter test --no-pub --reporter expanded | D:/fyp | 0 | 71 passed,0 failed;All tests passed | Existing Flutter tests, not liveSQL/GPS/WebSocket |
| dotnet build fyp_Humrah/fyp_Humrah.csproj --no-restore --verbosity minimal | D:/fyp_Humrah | 0 | 2 warnings,0 errors;32.75s | Compiles production backend |
| dotnet test tests/HumRah.Tests/HumRah.Tests.csproj --no-restore --filter FullyQualifiedName~PlannedStopRouteTests\|FullyQualifiedName~AuthPrimitiveTests\|FullyQualifiedName~DelayedPublicRouteTests --logger trx;LogFileName=non-database-regression.trx --results-directory <audit staging>/test-results | D:/fyp_Humrah | 0 | 15 passed,0 failed,0 skipped;326ms test duration | Inspected fake/in-memory tests; no business database connection |
| read-only-diagnostics.ps1 | Main + restricted Testing + loopback | 0 | Metadata/default/FK actions and selected duplicate/negative queries;HTTP probes | SELECT-only data access; no credentials printed |
| read-only-orphans.ps1 | Main + restricted Testing | 0 | 65 FK anti-join count checks each;all0 | Orphan snapshot, not concurrent transition proof |
| read-only-states.ps1 | Main + restricted Testing | 0 | Six selected lifecycle/relationship aggregates each;all0 | Only stated state invariants |
| read-only-legacy.ps1 | Main + restricted Testing | 0 | Null-request bookings and booked/no-request/unallocated rides:0 each | Checks current coverage of legacy edge case |
| SQLite readOnly:true queries | MBTiles / locations.db | Completed | 289911 tile rows;221532 locations;expected file sizes | No dataset generation or write |
| HTTP OpenAPI/API5275 and5285 | Loopback | No HTTP response | WebException connectivity failure | No authenticated API contract or SignalR success |
| HTTP OSRM route5000 | Loopback | 200 | 591-byte JSON response | OSRM service only, not wholeFlutter route flow |
| Authenticated SQL provider/HTTP/full backend integration suite | Restricted Testing | NOT RUN | No current API listener;guard startup/runtime setup not executed | Earlier TRX evidence is historical only |
| Physical-device/native journey and browser viewer | Android/browser | NOT RUN | No physical drive, browser session or sharing delivery test | No device or cross-tab success claimed |
| Dependency install/upgrade, migrations, main mutations | Any | NOT RUN | Prohibited by audit scope | No such actions executed |

## Flutter analyzer — complete output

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
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverdeparturepreferences.dart:557:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverdeparturepreferences.dart:770:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverhome.dart:1426:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverhome.dart:1454:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Driver\driverjourney.dart:2141:9 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Rider\riderhome.dart:1005:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Rider\riderhome.dart:1030:7 - curly_braces_in_flow_control_structures
   info - Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\Screens\Rider\riderjourney.dart:1628:9 - curly_braces_in_flow_control_structures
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

50 issues found. (ran in 9.8s)
```

There are no analyzer errors or current async-BuildContext lint findings in this run. The current infos are largely brace style plus retained prints. Do not carry forward the earlier24-finding result as current. Warning paths are exact in output; notably the current file is widgets/stopoversheet.dart, not a renamed guessed stopover_sheet.dart.

## Flutter full tests — actual output

```text
00:00 +0: loading D:/fyp/test/driver_waypoint_actions_test.dart
00:00 +0: D:/fyp/test/group_service_test.dart: Create group sends exact DTO and JWT
00:00 +1: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +2: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +3: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +4: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +5: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +6: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +7: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +8: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +9: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +10: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +11: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +12: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +13: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +14: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:00 +15: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +16: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +17: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +18: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +19: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +20: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +21: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +22: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +23: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +24: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +25: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +26: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +27: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +28: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +29: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +30: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +31: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:01 +32: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:02 +33: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:02 +34: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:02 +35: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:02 +36: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:03 +37: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:03 +38: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:04 +39: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:04 +40: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:04 +41: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:04 +42: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:04 +43: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:04 +44: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:04 +45: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:04 +46: D:/fyp/test/journey_refresh_gps_test.dart: Initial success, stale retention and recovery, driver=true
00:04 +47: D:/fyp/test/signalr_session_api_test.dart: Ordinary timeout stays 10s while routing can wait beyond 10s
00:04 +48: D:/fyp/test/signalr_session_api_test.dart: Ordinary timeout stays 10s while routing can wait beyond 10s
00:05 +49: D:/fyp/test/signalr_session_api_test.dart: Ordinary timeout stays 10s while routing can wait beyond 10s
00:05 +50: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:05 +51: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:05 +52: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:05 +53: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:05 +54: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:06 +55: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:06 +56: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:06 +57: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:06 +58: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:06 +59: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:07 +60: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:07 +61: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:07 +62: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:07 +63: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:07 +64: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:07 +65: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:07 +66: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:07 +67: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:07 +68: D:/fyp/test/widget_test.dart: HumRah opens on the splash screen and then shows login
00:07 +69: D:/fyp/test/widget_test.dart: Login switches between phone and email fields
00:08 +70: D:/fyp/test/widget_test.dart: Create One opens registration and back returns to login
00:09 +71: All tests passed!
```

The aggregate71 pass result supersedes the old47-pass/one-splash-failure record. Unit/service/widget tests mock responses or exercise local UI; they do not prove real SQL ownership/transactions, SignalR delivery, Web Locks across actual tabs or GPS routes. New tests exist for groups, safety and journey-sharing service validation/session/errors. The absent editors/detail screen cannot be covered by these UI tests.

### Test source inventory

| Existing test file | Declared test/testWidgets call sites | Interpretation |
| --- | --- | --- |
| [driver_waypoint_actions_test.dart:1](<D:/fyp/test/driver_waypoint_actions_test.dart:1>) | 8 | Declaration count only; loops/parameters can produce multiple executed cases |
| [group_service_test.dart:1](<D:/fyp/test/group_service_test.dart:1>) | 6 | Declaration count only; loops/parameters can produce multiple executed cases |
| [journey_refresh_gps_test.dart:1](<D:/fyp/test/journey_refresh_gps_test.dart:1>) | 9 | Declaration count only; loops/parameters can produce multiple executed cases |
| [journey_sharing_service_test.dart:1](<D:/fyp/test/journey_sharing_service_test.dart:1>) | 8 | Declaration count only; loops/parameters can produce multiple executed cases |
| [safety_service_test.dart:1](<D:/fyp/test/safety_service_test.dart:1>) | 9 | Declaration count only; loops/parameters can produce multiple executed cases |
| [session_database_unavailable_test.dart:1](<D:/fyp/test/session_database_unavailable_test.dart:1>) | 4 | Declaration count only; loops/parameters can produce multiple executed cases |
| [signalr_session_api_test.dart:1](<D:/fyp/test/signalr_session_api_test.dart:1>) | 13 | Declaration count only; loops/parameters can produce multiple executed cases |
| [widget_test.dart:1](<D:/fyp/test/widget_test.dart:1>) | 3 | Declaration count only; loops/parameters can produce multiple executed cases |

## Backend build — complete output

```text
D:\fyp_Humrah\fyp_Humrah\Models\fyp_HumrahContext.cs(77,10): warning CS1030: #warning: 'To protect potentially sensitive information in your connection string, you should move it out of source code. You can avoid scaffolding the connection string by using the Name= syntax to read it from configuration - see https://go.microsoft.com/fwlink/?linkid=2131148. For more guidance on storing connection strings, see https://go.microsoft.com/fwlink/?LinkId=723263.' [D:\fyp_Humrah\fyp_Humrah\fyp_Humrah.csproj]
D:\fyp_Humrah\fyp_Humrah\Services\Verification\DriverVerification\DriverVerificationService.cs(33,33): warning CS8629: Nullable value type may be null. [D:\fyp_Humrah\fyp_Humrah\fyp_Humrah.csproj]
  fyp_Humrah -> D:\fyp_Humrah\fyp_Humrah\bin\Debug\net10.0\fyp_Humrah.dll

Build succeeded.

D:\fyp_Humrah\fyp_Humrah\Models\fyp_HumrahContext.cs(77,10): warning CS1030: #warning: 'To protect potentially sensitive information in your connection string, you should move it out of source code. You can avoid scaffolding the connection string by using the Name= syntax to read it from configuration - see https://go.microsoft.com/fwlink/?linkid=2131148. For more guidance on storing connection strings, see https://go.microsoft.com/fwlink/?LinkId=723263.' [D:\fyp_Humrah\fyp_Humrah\fyp_Humrah.csproj]
D:\fyp_Humrah\fyp_Humrah\Services\Verification\DriverVerification\DriverVerificationService.cs(33,33): warning CS8629: Nullable value type may be null. [D:\fyp_Humrah\fyp_Humrah\fyp_Humrah.csproj]
    2 Warning(s)
    0 Error(s)

Time Elapsed 00:00:32.75
```

CS1030 is the scaffold connection-string warning; no connection value is repeated here. CS8629 is the ModelYear helper cast; earlier public validation checks null/range before that call, so no reachable exception was proven.

## Selected backend regressions — complete output

```text
  fyp_Humrah -> D:\fyp_Humrah\fyp_Humrah\bin\Debug\net10.0\fyp_Humrah.dll
  HumRah.Tests -> D:\fyp_Humrah\tests\HumRah.Tests\bin\Debug\net10.0\HumRah.Tests.dll
Test run for D:\fyp_Humrah\tests\HumRah.Tests\bin\Debug\net10.0\HumRah.Tests.dll (.NETCoreApp,Version=v10.0)
A total of 1 test files matched the specified pattern.
Results File: C:\Users\UC\.codex\visualizations\2026\12\05\01a246e4-5b1d-7cc2-9dcb-8725e5396e42\pre-implementation-audit\test-results\non-database-regression.trx

Passed!  - Failed:     0, Passed:    15, Skipped:     0, Total:    15, Duration: 326 ms - HumRah.Tests.dll (net10.0)
```

Only PlannedStopRouteTests, AuthPrimitiveTests and DelayedPublicRouteTests were selected after inspecting their fake/in-memory dependencies.15 actual cases ran,0 skipped. No SQL provider fixture or unguarded integration suite was selected. TRX retained in audit staging test-results/non-database-regression.trx.

## Local service/SQL evidence

| URL | HTTP status | Result |
| --- | --- | --- |
| http://127.0.0.1:5275/openapi/v1.json | No HTTP response | WebException |
| http://127.0.0.1:5285/openapi/v1.json | No HTTP response | WebException |
| http://127.0.0.1:5275/api/routing/limits | No HTTP response | WebException |
| http://127.0.0.1:5275/api/locations/search?query=Islamabad | No HTTP response | WebException |
| http://127.0.0.1:5275/api/tiles/0/0/0.pbf | No HTTP response | WebException |
| http://127.0.0.1:5000/route/v1/driving/73.0479,33.6844;73.0689,33.6995?overview=false | 200 | 591 bytes;application/json; charset=UTF-8 |

Current SQL identity/catalog restrictions were queried: Testing main access0/sysadmin0/db_owner0; main metadata used local integrated account with privileges but all statements wereSELECT. Counts and schema metadata are reproduced in report04. No private business rows, tokens, secrets or documents were returned. Docker/ADB helper discovery failures in diagnostics are environment limitations, not proof that OSRM is down or a physical device was tested.

## What was not verified

All authenticated live registration/profile/upload/publication/matching/request/acceptance/cancel/journey/fare/rating flows; edit80/81 and booking82 owner/outsider HTTP cases; two-device/stale-edit and last-seat SQL races; group membership/private visibility/release/occurrence publication; notification worker/realtime delivery; SOS exact retry/report loss; share expiry/revoke/owner-only location and actual self-contained viewer execution; physical GPS/backtracking/ETA; native cold-start offline map; browser cold-cache map engine and Web uploads/locks; old profile account-cache issue. No test plan elsewhere in these reports is represented as having passed.

## Generated/temporary files

Diagnostic logs, JSON metadata/aggregate outputs, PowerShell SELECT-only scripts and the selected TRX are under C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/pre-implementation-audit. Normal ignored Flutter .dart_tool/test cache and .NET production/test bin/obj outputs may be refreshed by checks. No Android/Web app build was requested or run in this task. Existing prior APK evidence is historical. Only the12 new Markdown reports are intended permanent project changes. Source hash/Git/no-commit preservation verification is appended at publication.

## Final preservation check before publication

SHA-256 recheck compared 1160 pre-existing source/config/test/script files: 0 changed. Git HEAD/status changed for frontend while content hashes remained unchanged; details follow. No commits/pushes/resets or source overwrites were performed. All database commands wereSELECT-only metadata/count queries; no business-row or schema mutation was executed and no integration API was started. No security/guard code was disabled.

Temporary/generated staging files: backend-tests.log, diagnostics.json, dotnet-build.log, flutter-analyze.log, flutter-test.log, integrity-legacy-bookings.json, integrity-orphans.json, integrity-states.json, read-only-diagnostics.ps1, read-only-legacy.ps1, read-only-orphans.ps1, read-only-states.ps1, test-results\non-database-regression.trx. Production/test .NET bin/obj and Flutter generated test caches may be refreshed by the actual checks.

## Concurrent repository metadata change

During the audit, frontend HEAD advanced from 0cadc5385076f16a9044f6d6a06fcf0808de7da9 to ca01da7edc8a496f243f0f784f5143a75644433d and the prior dirty/untracked files became committed/clean. The audit issued no commit/push/reset commands. SHA-256 comparison of1160 pre-existing audited source/config/test/script files found0 content changes, so the source findings/tests still match the checked content. Backend HEAD and dirty/untracked baseline stayed unchanged. The committer/process is not inferred. Latest frontend history:

```text
ca01da7 2026-12-06 21:04:46 +0500 feat: Add report issue and ride safety sheets for user concerns
0cadc53 2026-12-06 08:39:56 +0500 Add comprehensive tests for driver and rider journey functionalities
18fddf8 2026-12-01 22:08:13 +0500 feat: Add recovery code dialog and integrate secure storage
```
