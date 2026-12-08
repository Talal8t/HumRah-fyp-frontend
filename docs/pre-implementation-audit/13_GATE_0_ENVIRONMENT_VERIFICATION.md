# HUMRAH — Gate0 Testing Environment Restoration and Verification

Date:6 December2026 (Asia/Karachi). **GATE 0 PASSED.** Testing API remained running after the startup/verification process exited; independent check at 2026-12-06T17:09:58.0730671Z confirmed PID38288 on127.0.0.1:5285 with unauthorizedGET401. No upcoming feature was implemented.

## Owner scope decision — precedence over older audit wording

**AUD-01 is an intentionally accepted university FYP limitation, not an implementation blocker.** Detailed startup schema guards are outside this FYP scope. Existing commented main/messaging/vehicle/authentication/journey-sharing invocations remain exactly unchanged and their classes remain present. This owner decision supersedes the earlier blocker/recommendation wording in reports01/09/12; those historical reports were not overwritten. No guard restoration/redesign is required for Gate0 or Lecture82.

TestEnvironmentGuard remains ACTIVE, as do JWT/session authentication, authorization, input validation, SQL constraints, transaction and concurrency protection. AUD-02 is documented, not automatically changed. No enterprise architecture/refactoring or additional testing infrastructure was introduced.

## Final verification table

| Verification | Result | Evidence |
| --- | --- | --- |
| SQL Server LocalDB | PASS | sqllocaldb info exit0; restricted live SQL connection succeeded |
| Testing database available | PASS | DB_NAME=fyp_Humrah_Test; required4 tables present |
| Restricted login verified | PASS | ORIGINAL_LOGIN=humrah_test_user; all prohibited roles/permissions0 |
| Main database inaccessible to test login | PASS | HAS_DBACCESS(main)=0; other application database access count0 |
| JWT isolation | PASS | Fresh64-byte CSPRNG key; Testing issuer/audience; valid session accepted; malformed/key/issuer/audience/expiry negatives401 |
| Storage isolation | PASS | Physical tests/.local/PrivateUploads root and children; no reparse points; main root different |
| Both DbContexts isolated | PASS | TestEnvironmentGuard.RegisterSetupEvidence opens/verifies each context before current marker is written |
| OSRM availability | PASS | Direct local route HTTP200/Ok; authenticated backend route calculation200 |
| Testing API on port5285 | PASS | dotnet PID38288; exactly127.0.0.1:5285 |
| Listener evidence valid | PASS | Marker PID/start ticks/environment/catalog match current process/listener |
| Unauthorized request returns401 | PASS | Verify-Setup CSV plus independent final HTTP probe |
| Setup script passes | PASS | Both actual CSV assertions PASS, noERROR/FAIL |
| Safe HTTP smoke tests | PASS | Authenticated read/local routing/search; tile/style/glyph/sprite200; SignalR negotiate/WebSocket handshake |
| Application source preservation | PASS | 554 existing code/config/test/script hashes unchanged; repository HEAD/status unchanged from Gate0 baseline |

## 1. Initial environment status

Preflight observed onlyOSRM on127.0.0.1:5000 (PID28308). Main5275 andTesting5285 had no listeners. No unknown process was terminated. The API being stopped was not treated as an application defect. Current backend was rebuilt successfully before launch: exit0,2 existing warnings,0 errors,15.33s. Neither dependencies nor source were changed.

## 2. Existing startup procedure discovered

Reused D:/fyp_Humrah/tests/Api/Start-TestApi.ps1, Verify-Setup.ps1 and Common.ps1, plus Infrastructure/TestEnvironmentGuard.cs and Program.cs. Existing tests/.local/final-waypoint-run-tests.ps1 demonstrates the established DPAPI mechanism: ConvertTo-SecureString(connection.dpapi)→PSCredential.GetNetworkCredential in memory→SqlConnectionStringBuilder→catalog check. The same existing restricted credential was reused, with the established5s process connection timeout. No login/password reset, SQL principal creation or main connection substitution occurred.

There is no appsettings.Testing.json. Testing uses base appsettings plus process environment, as the existing launchers do. Start-TestApi explicitly selects Testing for both ASPNETCORE_ENVIRONMENT and DOTNET_ENVIRONMENT, no Development launch profile, validated testDefaultConnection and loopback5285. Its -SkipBuild path launches the freshly built Debug/net10.0/fyp_Humrah.dll. -IsolationVerified was supplied only after the actual preflight passed.

## 3–5. SQL availability, principal and catalog isolation

| Check | Actual value |
| --- | --- |
| DatabaseName | fyp_Humrah_Test |
| OriginalLogin | humrah_test_user |
| IsSysadmin | 0 |
| IsDbCreator | 0 |
| IsDbOwner | 0 |
| IsDdlAdmin | 0 |
| IsSecurityAdmin | 0 |
| HasControl | 0 |
| HasAlter | 0 |
| HasMainAccess | 0 |
| OtherApplicationDatabaseAccessCount | 0 |

The full permission query checked sysadmin,dbcreator,db_owner,db_ddladmin,db_securityadmin,CONTROL,ALTER,main access and other user-database access. All prohibited flags/counts were0; database/original login matched. All4 tables required by TestEnvironmentGuard exist:User,EmergencyContact,Notification,RideNavigationState. OnlySELECT statements were used. Isolation was never tested with destructive main writes. A separate local integrated connection read only main sys.check_constraints for AUD-02; it was not supplied to the API.

## 6. JWT isolation

A fresh64-byte CSPRNG key was generated in the verification parent process and passed to the existing launcher through its supported -UseProvidedSigningKey option. No key was printed or persisted in a file/command line. Accessible main appsettings/user-secret/inherited key values were compared in memory and were different; none was changed. Issuer and audience areHumRah.Testing, both process environmentsTesting. The parent cleared its key bytes/environment after verification; the running API naturally retains its ephemeral configuration in process memory. Restart creates another fresh key.

For mutation-free authenticated smoke tests, a short-lived JWT was created in memory for an EXISTING active isolated test AuthSession/User, using the same current Testing signing key and normal sub/sid/exp claims. No login/session-create/refresh/revoke request was made, no user/session identifier or token was printed, and normal backend signature/issuer/audience/user/session validation remained enabled. Valid test read returned200. Malformed JWT, wrong signing key, wrong issuer, wrong audience and expired JWT all returned401. This verifies authentication enforcement; it is not a test of the login/refresh mutation flows.

## 7. Storage isolation

Testing root:D:/fyp_Humrah/tests/.local/PrivateUploads, with DriverDocuments andProfilePhotos children. Main root:D:/fyp_Humrah/fyp_Humrah/PrivateUploads. Paths differ. The preflight checked the Testing root, its existing ancestors and both children for reparse points; no junction/symlink was found. PrivateFileStorageService selects TestEnvironmentGuard.GetUploadsRoot when environmentTesting. Runtime startup calls the same physical-path protection and creates only the isolated directory structure if needed. No document/photo was uploaded, replaced, deleted or exposed.

## 8. Both DbContext checks

Program.cs registers HumrahIdentityDbContext and customDbContext from the same validated DefaultConnection. Before publishing the current listener marker, TestEnvironmentGuard.RegisterSetupEvidence resolves BOTH contexts, checks configured server/catalog/login and rejects IntegratedSecurity, opens EACH connection and verifies DB_NAME=fyp_Humrah_Test, ORIGINAL_LOGIN=humrah_test_user and no main access. A successful current marker therefore follows these actual live checks, not merely static registration. The current freshly built source keeps ConfigureAsync and RegisterSetupEvidence active. No detailed schema guard was uncommented.

## 9. Local infrastructure

LocalDB and restricted Testing SQL connected. ExistingOSRM configurationhttp://127.0.0.1:5000/ was retained and its route returned200/Ok. MBTiles andlocations.db files exist. The real tile chosen from read-only MBTiles metadata was /api/tiles/6/42/27.pbf; HTTP returned3801 PBF bytes. Style, NotoSansRegular glyph, spriteJSON and spritePNG were available and served locally. No routing configuration or offline data was regenerated/downloaded.

The native local-data path needs no external map/search/routing server, but still requires network access to this API. This is server resource verification, not physical-device rendering or a new cold-cache Web map test.

## 10. Testing API startup result

Existing launcher started hidden as PID14616 and ran the expected dotnet DLL as PID38288. First application startup attempt succeeded; no application code correction, SQL connectivity failure, credential failure or guard bypass occurred. The startup log confirms environmentTesting, content rootD:/fyp_Humrah/fyp_Humrah and listenerhttp://127.0.0.1:5285. The logged address override is the expected TestEnvironmentGuard explicit Kestrel Listen(IPAddress.Loopback,5285) taking precedence over the matching ASNETCORE_URLS value; no conflicting Kestrel:Endpoints section/inherited override was present.

Process-only optional-feature flags reuse existing completed Testing features:AuthCompletion,VehicleManagement,MessageIdempotency,JourneyShare,SavedPlaces and individual rider flexibility. **Notifications:WorkerEnabled=false** for this read-only Gate0 run, preventing background delivery/reminder record changes. This is not a disabled security check. Notification worker/delivery acceptance is outside Gate0; enable it only in an appropriately authorized future test run. No applicationsettings file was edited.

## 11. Listener/process marker

| Marker property | Verified value |
| --- | --- |
| Pid | 38288 |
| StartedAtTicks | 639321736630129700 |
| Database | fyp_Humrah_Test |
| Environment | Testing |

Marker:D:/fyp_Humrah/tests/.local/listener.json. Its process start ticks matched Get-Process.StartTime.ToUniversalTime().Ticks, PID matched the soleIPv4loopback5285 listener, environment/catalog matched, and the executable command matched the verified current DLL. The earlier stale marker was not accepted as readiness evidence. Independent post-parent-exit verification confirmed API still running; main5275 remains stopped.

## 12. Verify-Setup results

Executed the REQUIRED existing script: tests/Api/Verify-Setup.ps1 -IsolationVerified. The generated CSV itself was read and checked, not only the shell result.

| Scenario | Expected | Actual | Result |
| --- | --- | --- | --- |
| Testing process and isolated catalog | Loopback only | 127.0.0.1:5285 (PID 38288) | PASS |
| Protected GET without JWT | 401 | 401 | PASS |

Actual report:D:/fyp_Humrah/tests/Reports/00-Setup-20261206-170756-974.csv. The script had noERROR/FAIL/empty assertion result. It verifies listener identity/loopback and unauthenticated401.

## 13. Safe HTTP and SignalR smoke tests

| Check | Result | Sanitized evidence |
| --- | --- | --- |
| Protected GET without JWT | PASS | {"Http":401} |
| Malformed JWT rejected | PASS | {"Http":401} |
| OpenAPI | NOT TESTED | {"Http":404,"Note":"Program exposes OpenAPI only in Development; Testing404 is expected."} |
| Local resource /maps/styles/humrah-light.json | PASS | {"ContentType":"application/json","Http":200,"Bytes":10652} |
| Local resource /maps/fonts/Noto%20Sans%20Regular/0-255.pbf | PASS | {"ContentType":"application/x-protobuf","Http":200,"Bytes":76580} |
| Local resource /maps/sprites/sprite.json | PASS | {"ContentType":"application/json","Http":200,"Bytes":1876} |
| Local resource /maps/sprites/sprite.png | PASS | {"ContentType":"image/png","Http":200,"Bytes":3660} |
| Local resource /api/tiles/6/42/27.pbf | PASS | {"ContentType":"application/vnd.mapbox-vector-tile","Http":200,"Bytes":3801} |
| Authenticated existing-session read | PASS | {"LoginOrSessionMutation":false,"Http":200,"ExistingTestSession":true} |
| Wrong signing key rejected | PASS | {"Http":401} |
| Wrong issuer rejected | PASS | {"Http":401} |
| Wrong audience rejected | PASS | {"Http":401} |
| Expired JWT rejected | PASS | {"Http":401} |
| Authenticated routing limits | PASS | {"ExpectedShape":true,"Http":200} |
| Authenticated local location search | PASS | {"PrivateDataPrinted":false,"ResultCount":20,"Http":200} |
| Local road routing calculation | PASS | {"Mutation":false,"Routes":1,"Http":200} |
| Existing authorized booking read | PASS | {"RowsNotPrinted":true,"Http":200,"Mutation":false} |
| SignalR unauthenticated negotiation rejected | PASS | {"Http":401} |
| SignalR authenticated negotiation | PASS | {"Http":200,"ConnectionTokenPrinted":false} |
| SignalR WebSocket JSON handshake | PASS | Authenticated WebSocket accepted; no business invocation or delivery test. |

OpenAPI404 is expected because Program.cs exposes it only in Development. It was probed but is not enabled in Testing; documentation availability isNOT TESTED, not a failed isolation requirement. Authenticated routingPOST is a calculation only and persists no ride/trip/booking. Booking read output was not printed. SignalR unauthenticated negotiate401, authenticated negotiate200 and actual WebSocket JSON handshake passed; no business invocation or full event delivery/subscriber regression was performed.

## 14. AUD-01 — intentionally accepted FYP limitation

The owner explicitly accepts commented detailed schema guard invocations as out of required scope. All5 invocation comments and existing classes remain unchanged. They were not enabled, removed, redesigned or treated as a blocker. No attempt to restore/invoke each optional guard was necessary or performed. Earlier audit concern is now ACCEPTED by project scope. TestEnvironmentGuard is retained and was successfully exercised.

## 15. AUD-02 — constraint difference

| Constraint | Testing count | Main count | Action |
| --- | --- | --- | --- |
| CK_RiderTripPlan_FlexibilityNonnegative | 1 | 0 | Documented only; noDDL |

Testing has this additional nonnegative flexibility constraint; main does not. Existing service validation remains in force. Do not infer that Testing constraint protection exists in main for direct SQL writes, but no automatic parity change is requested. This accepted documented difference did not block guarded Testing startup.

## 16. AUD-11 — resolution

**Resolved for Testing API availability:** the API was simply stopped at initial observation; the normal existing restricted startup procedure succeeded. There was no reproduced source/configuration/SQL/security-guard startup defect. Main API was deliberately not started, because Gate0 concerns isolated Testing. Environment readiness does not certify every business workflow.

## 17. Actual commands and exit codes

| Command/check | Exit | Outcome |
| --- | --- | --- |
| dotnet build fyp_Humrah/fyp_Humrah.csproj --no-restore --verbosity minimal | 0 | Build success;2 warnings/0errors |
| sqllocaldb info (inside preflight) | 0 | LocalDB inventory succeeded |
| powershell -NoProfile -File <Gate0 staging>/preflight.ps1 | 0 | All actual SQL/storage/resource preflight requirements PASS |
| powershell -NoProfile -File <Gate0 staging>/start-and-verify.ps1 | 0 | Existing launcher+setup assertions+read-only smoke PASS |
| Start-TestApi.ps1 -IsolationVerified -UseProvidedSigningKey -SkipBuild | Running | Persistent hidden launcher; API on5285 |
| Verify-Setup.ps1 -IsolationVerified (inside orchestrator) | No exception;assertionsPASS | CSV contains2PASS rows |
| Initial independent final-listener diagnostic | 1 | Diagnostic helper omitted System.Net.Http assembly load; API was unaffected |
| Corrected independent final-listener diagnostic | 0 | Added Add-Type to TEMP helper only; same API persisted, current marker and401 verified |
| Flutter suites/full backend mutation suites/migrations | NOT TESTED | Not needed/permitted for Gate0; not rerun |

The independent helper error was investigated and corrected in its temporary staging script; no application-source correction or application retry occurred. Raw output included benign VoidTaskResult text from .NET async methods; it was not an API failure. Runtime logs were checked for JWT-like values and connection password patterns: none found; stderr was empty. Reports contain no secret values or private response rows.

## 18. Remaining scope and limitations

No remaining required Gate0 blocker. OpenAPI is not exposed in Testing. Main API stays stopped. Physical-device/browser UI, notification worker/event delivery, login/refresh mutation, matching/acceptance/fare/journey regression and all full mutation suites areNOT TESTED here. The running notification worker remains off deliberately. Lectures80 and81 retain AUD-03/AUD-04 blockers; this task did not implement them. Lecture82 can proceed with its previously defined minimal read-only scope. No new feature or enterprise guard work was started.

## 19. Source/Git/data preservation

| Repository | Start HEAD | End HEAD | Working tree |
| --- | --- | --- | --- |
| frontend | ca01da7edc8a496f243f0f784f5143a75644433d | ca01da7edc8a496f243f0f784f5143a75644433d | Unchanged from Gate0 baseline |
| backend | 1feba5ff4f04ef1523dc163f1dc9260821a06e3a | 1feba5ff4f04ef1523dc163f1dc9260821a06e3a | Unchanged from Gate0 baseline |

SHA-256 comparison of554 pre-existing application/config/test/script files found0 content changes. All commented guards/classes, business logic, Flutter, fares, seats, matching, transactions, locks and authorization were preserved. No commit/push/reset/discard/dependency install/migration occurred. No main or test business rows were modified by the executed queries/HTTP calls. No auth session was created/refreshed/revoked; worker was off.

Normal buildbin/obj outputs, currenttests/.local/listener.json and the existing Verify-Setup timestamped CSV are generated operational artifacts. Temporary preflight/start/verification helpers, sanitized JSON/logs and build output are retained under C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/gate-0. The only intended new permanent documentation is this13threport; earlier12reports remain intact.

## 20. Exact verified repeatable startup and ongoing use

The API is currently RUNNING. Do not rerun a launcher against its occupied port or kill an unknown process. To verify this current instance without restarting:

~~~powershell
& D:/fyp_Humrah/tests/Api/Verify-Setup.ps1 -IsolationVerified
~~~

Only assert isolation after reviewing this still-current process/marker and existing guard evidence. For a later fresh start when5285 is free, the exact sanitized helper sequence used here is retained locally:

~~~powershell
$gateWork = "C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/gate-0"
& "$gateWork/preflight.ps1"
if ($LASTEXITCODE -ne 0) { throw "Gate0 preflight failed" }
& "$gateWork/start-and-verify.ps1"
if ($LASTEXITCODE -ne 0) { throw "Gate0 verification failed" }
~~~

Run from a PowerShell session permitted to launch the existing test infrastructure. The preflight securely decrypts the CURRENTUSER DPAPI credential and validates all isolation properties; the second script rechecks readiness/port, makes a fresh in-memory key, supplies the documented existing feature flags and starts the existing Start-TestApi.ps1 with its supported switches. It then reads the generatedsetupCSV, performs the same mutation-free smokes and leaves the API running. No credential needs copying into commands or chat. Build the current DLL first with the above no-restore command if application source has changed; -SkipBuild was safe here because the current source was freshly built.

The actual application launcher remains D:/fyp_Humrah/tests/Api/Start-TestApi.ps1, not a replacement service/SQL infrastructure. If temporary verification helpers are later removed, inspect that launcher and the existing DPAPI-loading pattern documented above, perform the same permission/storage checks, set process-only Testing connection/JWT/flags and invoke its supported -IsolationVerified switch. Never substitute main credentials or rely on an old marker. Ephemeral signing keys from this run will not validate tokens after a later restart.

**Current listener:**127.0.0.1:5285, API PID38288, started2026-12-06T17:07:43.0129700Z. Separate-process final probe confirmed401 and persistent availability.
