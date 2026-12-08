# HumRah IIS Phase 1 — backend publish readiness

Date: 8 December 2026, Asia/Karachi. Inspection only; no build, publish, dependency upgrade or test rerun.

## Current checkpoint

Backend D:\fyp_Humrah, HEAD 1feba5ff4f04ef1523dc163f1dc9260821a06e3a, with uncommitted completed work. A future publish must use this working tree rather than a clean HEAD checkout.

Confirmed current source:
- DriverRideController.UpdateRide: PUT /api/driver/rides/{rideId} returns 403 without calling the edit service.
- RiderTripPlanController.UpdateTripPlan: PUT /api/rider/trip-plans/{tripPlanId} returns 403 without calling the edit service.
- Both DbContext registrations use the recently requested 60-second SQL command timeout.
- Flutter ApiService default timeout is 70 seconds; operation-specific overrides remain separate.
- Authentication, authorization, rate limiting, transactions, coordinated locks and TestEnvironmentGuard remain present. No changes to these were made.

The historical Lecture 83-A report 20 records 135 selected backend, 57 targeted, 77 mode/booking, 29 cancellation and 82 Flutter tests passing, with two legacy preference-fixture failures and 57 analyzer findings. These were NOT rerun for this inspection. Source presence does not prove a future deployed binary contains every feature; publish and deployed verification are still required. No Lecture 83-B work was started.

## Existing publishing configuration

- Source web.config uses AspNetCoreModuleV2, dotnet .\fyp_Humrah.dll, inprocess hosting, stdout logging disabled.
- FolderProfile.pubxml: Release/net10.0/framework-dependent; destination D:\HumRahPublished; DeleteExistingFiles=false.
- Existing DLL in that folder was modified 22 November 2026, 15:11:37.447Z, before the current changes.
- Existing published base JSON has only older logging/connection/JWT/AllowedHosts sections. Its Production override contains a shared LocalDB connection and JWT key, not all current settings.
- D:\HumRahPublished\wwwroot is absent.
- Proposed fresh publish directory: D:\HumRahDeployments\releases\phase2-20261208 (absent at inspection). Do not overwrite the old folder.

## Confirmed Production feature activation blocker

Program.cs calculates approvedMain as:

~~~csharp
builder.Environment.IsDevelopment()
    && builder.Configuration.GetValue<bool>("MainDatabaseUpgrade:Approved")
~~~

For enabled MessageIdempotency, VehicleManagement, AuthCompletion and JourneyShare, startup rejects environments other than Testing or approvedMain.

| Setting | Source Development value | Production implication |
|---|---|---|
| MainDatabaseUpgrade:Approved | true | Setting true in Production still fails the IsDevelopment condition |
| MessageIdempotency:Enabled | true | Omitting loses current behaviour; enabling causes startup rejection |
| VehicleManagement:Enabled | true | Omitting loses managed-vehicle behaviour; enabling rejects startup |
| AuthCompletion:Enabled | true | Omitting loses session completion/refresh behaviour; enabling rejects startup |
| JourneyShare:Enabled | true | Omitting disables sharing; enabling rejects startup |
| SavedPlaces:Enabled | true | Preserve explicitly after reviewing existing activation logic |

These flags are absent from the current base JSON and old published Production settings. Copying the old Production settings does not preserve feature parity.

Recommended final runtime: Production, pending an explicitly reviewed activation decision preserving approved features and security. An owner-approved Development-mode local FYP demonstration is a separate alternative; do not silently choose it, drop feature flags or use Testing for IIS.

This is NOT a recommendation to restore commented schema guards. Their accepted FYP limitation remains unchanged. No guard/gate/environment changes were performed. Until this decision is resolved, the current full-feature Production deployment is BLOCKED.

## Configuration inventory

| Configuration | Finding / requirement |
|---|---|
| ASPNETCORE_ENVIRONMENT / DOTNET_ENVIRONMENT | Keep consistent; choose runtime deliberately. launchSettings.json is not an IIS deployment configuration |
| ConnectionStrings:DefaultConnection | Source uses owner LocalDB; old Production uses shared HumRahShared. Select only approved main deployment target, never the Testing principal |
| Jwt:Key | Required at startup; absent from checked-in source JSON, present in old published Production override; value never printed |
| Jwt:Issuer / Audience / ExpiryMinutes | Present in source base; preserve intended values |
| OSRM:BaseUrl / TimeoutSeconds | http://127.0.0.1:5000/ / 20; backend-internal access only |
| MapTiles:DatabasePath | D:\HumRah.Infrastructure\data\tiles\pakistan.mbtiles |
| MapTiles:MinZoom / MaxZoom | 0 / 14 |
| LocationSearch:DatabasePath | D:\HumRah.Infrastructure\data\locations\locations.db |
| Notifications | PollSeconds 3; BatchSize 20; SendTimeoutSeconds 3; RetrySeconds [5,15,30,60,60] |
| Notifications:WorkerEnabled | Base setting absent; hosted-worker registration defaults true |
| Tracking / Navigation / PickupEta / JourneyTiming | Current sections exist; preserve complete sections, not old published JSON |
| Matching / CostSharing | Preserve current settings/defaults; no deployment retuning |
| AllowLocalHttp | Existing exception is Testing or configured Development LOOPBACK only; it does not authorize LAN cleartext |
| AllowedHosts | Review against final address; distinct from IIS bindings/firewall |

Site/process-scoped environment keys can include ConnectionStrings__DefaultConnection, Jwt__Key, OSRM__BaseUrl, MapTiles__DatabasePath, LocationSearch__DatabasePath and Notifications__WorkerEnabled. Do not create machine-wide overrides that contaminate Testing. Protect secret configuration; never print keys/passwords in commands or commit them. Deliberately preserve issuer/audience/signing key if existing sessions must survive. Unexpected key changes invalidate old tokens.

## Offline infrastructure and private storage

- MBTiles exists: 331,714,560 bytes, SQLite header valid. sqlite3 -readonly returned OpenMapTiles/pbf, zoom 0–14, bounds 60.82168,23.3763,77.22427,37.10667 and sample_tile_exists=1.
- Location DB exists: 45,338,624 bytes, valid SQLite header. Read-only listing returned Locations, LocationSearch and FTS support tables. Full integrity checks were not run.
- Both services explicitly use SqliteOpenMode.ReadOnly.
- Source wwwroot has 2,569 files: 2,560 fonts, four sprite files, one style and other assets.
- Style uses relative /maps/fonts, /maps/sprites and /api/tiles references. These assets must appear in the fresh published output.
- Safe OSRM GET /route/v1/driving/73.0479,33.6844;73.0690,33.6995?overview=false&steps=false returned Ok, one route, distance 9,926.7m, duration 499.9s. An initial restricted Node probe timed out; the execution-tool HTTP probe succeeded. This verifies one route response, not routing quality generally.
- OSRM listener is loopback 5000 through com.docker.backend. No new service/process was started.
- PrivateFileStorageService uses ContentRootPath\PrivateUploads, outside wwwroot. Source and old publish each contain DriverDocuments/ProfilePhotos folders. No private filenames/content were inspected.
- Identify the authoritative current upload root before deployment: source and old publish roots are distinct. Preserve uploads before switching roots.
- Inspected ACLs contain inherited Administrators/SYSTEM full control, Authenticated Users modify and Users read/execute. No exact pool-specific grant was seen. Broad inherited rights do not establish effective worker access or least privilege.

Proposed minimum access: pool read/execute on the new release/static files; read plus directory traversal on the two SQLite files; modify only on PrivateUploads and any deliberately enabled diagnostic log directory. No direct pool access to MDF/LDF. No IIS virtual directories for private storage, databases or OSRM. ACL changes must be reviewed rather than automatically altering shared parent inheritance.

## Other hosting requirements

- SignalR /hubs/humrah requires authorization and closes connections on authentication expiry.
- Current notification delivery is an in-process worker; idle/recycle can suspend it. Review pool availability and reconnect behaviour.
- Native Android requires no CORS. Separately hosted Flutter Web would need exact-origin Production CORS because middleware currently runs only in Development.
- The localhost machine certificate does not match a LAN IP.
- Schema guards remain commented/classes retained. TestEnvironmentGuard is unchanged.

## Git status before report creation

~~~text
 M docs/HUMRAH-API-ENDPOINTS.md
 M fyp_Humrah/Controllers/DriverRideController.cs
 M fyp_Humrah/Controllers/RiderTripPlanController.cs
 M fyp_Humrah/Program.cs
 M tests/Api/Batch04-CoreCarpooling.ps1
 M tests/Api/Batch05-ModeAndBooking.ps1
 M tests/Api/TripPlanCancellation.ps1
?? tests/Api/Lecture83A-CancelRepublish.ps1
?? tests/Reports/Lecture83A-20261207-060428.json
?? tests/Reports/Lecture83A-20261207-060545.json
~~~

All were pre-existing. No commit, push, reset or source change occurred in this phase.

Reference: [Microsoft configuration and secrets guidance](https://learn.microsoft.com/en-us/aspnet/core/security/app-secrets?view=aspnetcore-10.0).
