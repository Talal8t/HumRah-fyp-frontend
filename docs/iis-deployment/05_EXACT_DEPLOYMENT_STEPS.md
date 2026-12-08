# HumRah IIS Phase 1 — exact deployment plan and handoff

Date: 8 December 2026, Asia/Karachi.

## Verdict

PHASE 1 INSPECTION AND PLANNING REPORTS PREPARED — DEPLOYMENT NOT EXECUTED.

IIS readiness is partial. Administrator-only IIS values and actual worker database access remain unverified. Current Production feature gates are a confirmed source-level blocker to full-feature activation. Do not publish/start IIS or build an APK from this report until these decisions have been reviewed.

## Confirmed prerequisites

- IIS services running; .NET 10.0.15 compatible runtime/Hosting Bundle installed; module DLL present.
- Existing source web.config supports in-process IIS hosting.
- Current working tree contains Lecture 83-A no-edit controllers and the 60-second SQL timeout; source work was preserved.
- LocalDB MSSQLLocalDB is running and already shared as HumRahShared.
- IIS APPPOOL\HumRahAPI login and main-database read/write role mappings already exist; no sysadmin membership was returned.
- Source map assets and two SQLite databases exist; read-only SQLite metadata checks succeeded.
- Local OSRM route GET succeeded.
- Active Wi-Fi is 192.168.18.81/24, gateway 192.168.18.1, DHCP, Public profile.
- 8443 had no listener or wildcard IPv4 TLS binding at inspection; it is a candidate, not a reserved/verified endpoint.

## Missing prerequisites and decisions

1. Run the administrator inspection in report 01. Actual site/pool/bindings/runtime/identity/profile/idle/recycle/features remain blocked by the current medium-integrity token.
2. Decide runtime activation without losing features. Production currently rejects four enabled completion flags; copying Development JSON or setting Approved=true in Production does not fix it.
3. Verify actual pool SELECT connectivity to the shared LocalDB; membership alone is not proof.
4. Stabilize the DHCP address or choose a resolvable hostname.
5. Select a matching Android-trusted TLS certificate. CN=localhost is unsuitable for the proposed LAN IP.
6. Determine the authoritative upload root and preserve its contents.
7. Verify effective pool filesystem access, module registration and WebSocket/Application Initialization features.
8. Inspect broad/Any/range firewall rules before declaring LAN-only exposure.
9. Approve a fresh publish, final address and later test environment; none are applied in Phase 1.

## Recommended targets, conditional on review

| Item | Proposed choice |
|---|---|
| Scope | Local Wi-Fi only, no router WAN forwarding |
| API origin | https://192.168.18.81:8443, only after address reservation/SAN/trust/phone reachability verification |
| Alternative stable hostname | Talals-Laptop only if actual Android DNS resolution works and certificate SAN matches; otherwise select owner-controlled LAN DNS |
| Root website | Reuse the confirmed HumRah site only if appropriate; otherwise proposed new site HumRahLAN after confirming name availability |
| Pool | Existing candidate HumRahAPI, only after actual identity/settings are inspected |
| Hosting | 64-bit, in-process, dedicated root site, one worker process, No Managed Code, Integrated pipeline |
| Publish folder | D:\HumRahDeployments\releases\phase2-20261208 (new, absent during inspection) |
| Database for minimum-change FYP demo | Existing shared LocalDB, conditional on pool identity/startup tests |
| Database for dependable reboot/owner-logoff operation | SQL Server Express service, only through a separately approved transfer plan |
| OSRM | Existing loopback 127.0.0.1:5000 |
| Runtime | Production preferred; activation decision unresolved. Do not silently use Testing/Development as a workaround |
| Initial smoke worker | Notifications__WorkerEnabled=false for explicitly read-only startup verification; enable normal worker only in the approved later operational phase |

The database recommendation is intentionally conditional: retaining the already-prepared shared LocalDB is the smallest FYP change. If it cannot pass startup/owner-independence checks without excessive privileges or fragile workarounds, a service-based Express instance is the simpler reliable ongoing choice. Do not transfer any database during this phase.

## Sequential steps after report review

### 1. Finish administrator inspection

Use report 01's exact read-only Windows PowerShell commands. Return the selected site's name, bindings, physical path, pool name/identity, module and optional feature states, preload/idle/recycle settings. Do not dump passwords or IIS environment secret values.

If no actual HumRah site is confirmed, do not alter an unrelated port80 site. Existing SQL principal/folder names are clues, not proof.

### 2. Resolve the runtime gate decision

Review Program.cs lines 61–98 with the existing approved-main database checkpoint. A minimal Production activation change, if chosen, requires explicit review and separate implementation authorization; retain all existing features, authentication, authorization, locks and schema protections.

Do not restore commented schema guards. AUD-01 remains the intentionally accepted FYP limitation. Keep TestEnvironmentGuard active and leave the Testing environment separate. Enabling flags by setting the IIS environment to Testing is prohibited.

An explicitly reviewed Development-mode local demonstration may be selected by the owner instead, but its current behaviour must be documented and it must still use trusted LAN HTTPS. Phase 1 makes neither choice automatically.

### 3. Confirm database and storage identity

For shared LocalDB, preserve the existing connection target:

~~~text
Server=(localdb)\.\HumRahShared;Database=fyp_Humrah;Trusted_Connection=True;TrustServerCertificate=True
~~~

This contains no password. SQL's TrustServerCertificate setting is unrelated to Android HTTPS validation and is not permission to bypass phone TLS verification.

Verify the real pool account is IIS APPPOOL\HumRahAPI before relying on its existing SQL mappings. Prove SELECT access under that worker identity through an approved local diagnostic process; do not add a public debug endpoint or grant sysadmin.

A shared LocalDB owner must start the instance after a stop; the current owner is UC. Test cold startup/owner logoff before claiming unattended operation. Do not grant direct MDF/LDF access to the application pool.

If Express is selected, stop this sequence for a separate backup/transfer/verification/rollback plan. No attach/detach/restore instructions are executed by this phase.

### 4. Stabilize the final LAN address and certificate

Request a router DHCP reservation for current 192.168.18.81 or choose a verified LAN DNS name. Confirm phone and laptop are peers on that network and client isolation does not block them.

For the proposed IP origin, the certificate needs IP SAN 192.168.18.81, server authentication usage, private key and a complete trusted chain. A local CA solution requires reviewed app trust and physical-device validation for both Dart and native MapLibre; a user-installed CA alone is not proof of app trust. Do not use a trust-all handler, browser certificate bypass or disabled validation.

No actual final backend address is selected until these checks pass.

### 5. Preserve rollback material before publishing

In an approved deployment window:
- Record the actual existing site bindings, physical path and pool settings.
- Back up the relevant IIS configuration and protected site-specific configuration securely; do not put exported secrets in Git or reports.
- Preserve D:\HumRahPublished unchanged.
- Identify and preserve the authoritative PrivateUploads root; do not assume the old published copy is current.
- Record source HEAD plus working-tree changes so the dirty Lecture 83-A changes are included.
- Do not take over an existing live process or stop all dotnet processes.

No database backup, copy, shutdown or transfer was performed in Phase 1.

### 6. Build/publish to the NEW directory

Future command only; NOT executed:

~~~powershell
dotnet publish D:\fyp_Humrah\fyp_Humrah\fyp_Humrah.csproj -c Release -o D:\HumRahDeployments\releases\phase2-20261208
~~~

The existing publish profile points at D:\HumRahPublished; do not invoke it unmodified. If a build reports a locked DLL, identify the actual owner/listener/start time before stopping anything. A new Release output avoids intentionally overwriting the running Debug DLL.

Verify the new output contains web.config, the current DLL/dependencies, all current base configuration and wwwroot\maps. Include the relative viewer/static resources as published by the project. Record the build exit code and errors.

### 7. Supply protected site-scoped configuration

Prepare the approved environment and complete current settings, not the outdated published JSON. Supply Jwt__Key without printing it; preserve intended issuer/audience/key continuity. Configure the approved connection, map/location paths, internal OSRM address and reviewed feature flags.

Do not use machine-wide overrides, copy Testing credentials, commit secrets, or enable a worker during an explicitly read-only smoke.

Use the existing code's ContentRootPath\PrivateUploads path. Copy/preserve only authoritative existing uploads in a controlled switch window. Do not expose this folder under wwwroot.

### 8. Apply minimum pool permissions

After confirming the pool:
- Read/execute on the new release and wwwroot.
- Read/traverse on D:\HumRah.Infrastructure\data\tiles\pakistan.mbtiles and data\locations\locations.db.
- Modify on the new release's PrivateUploads only, and a diagnostic log folder if deliberately enabled.
- No write on map databases or application binaries is required by these services.
- No direct access to MDF/LDF; no Administrators/sysadmin membership.

Existing inherited Authenticated Users modify rights are broad. Review inheritance on the new release rather than automatically changing shared D: parent folders. Verify effective access, not just an ACL listing.

### 9. Configure the confirmed IIS site/pool

Use the actual administrator findings to reuse or create the dedicated site. Proposed pool: HumRahAPI; proposed fresh site name if needed: HumRahLAN. Confirm both before applying anything.

Use a root site because RealtimeService and sharing validation expect a root origin. Configure the reviewed environment, 64-bit in-process pool, one worker, No Managed Code, Integrated pipeline, HTTPS binding to the chosen LAN address/8443/certificate.

Enable WebSocket Protocol if missing. For the notification worker, review Application Initialization/preload, AlwaysRunning and idle timeout 0 for the demonstration. Review rather than indiscriminately disabling recycling. Preserve JWT authorization, rate limiting and the existing session checks. Do not introduce Windows authentication challenges for native JWT clients.

Do not globally restart IIS or alter unrelated sites when a pool/site-specific operation suffices.

### 10. Configure narrow LAN firewall access

No rule was created. If the proposed address/subnet remains correct, a future administrator command is:

~~~powershell
New-NetFirewallRule -Name 'HumRahLAN-HTTPS-8443' -DisplayName 'HumRah LAN HTTPS 8443' -Direction Inbound -Action Allow -Protocol TCP -LocalPort 8443 -LocalAddress 192.168.18.81 -RemoteAddress 192.168.18.0/24 -InterfaceAlias 'Wi-Fi' -Profile Public
~~~

This targets the current Public profile deliberately; reassess if it changes. Review all broader effective rules as well. Do not open SQL ports, 5000, 5275 or 5285. Do not add router public forwarding. Do not automatically remove existing IIS80/443 rules used by other sites.

### 11. Verify backend HTTPS BEFORE building the APK

Future read-only checks after deployment (no TLS bypass):

~~~powershell
Test-NetConnection 192.168.18.81 -Port 8443
curl.exe -I https://192.168.18.81:8443/maps/styles/humrah-light.json
curl.exe -i https://192.168.18.81:8443/api/Auth/me
Get-NetTCPConnection -State Listen | Where-Object LocalPort -In 8443,5000,5275,5285 | Select-Object LocalAddress,LocalPort,OwningProcess
~~~

Expected: TLS hostname/chain verification succeeds; style is available (GET may be used if HEAD is unsupported); unauthenticated /api/Auth/me returns 401 rather than an IIS error, redirect loop or timeout. Check sprite/font/vector-tile resources by actual published paths; ensure private uploads cannot be fetched as static public files. Validate a route through the API and the internal OSRM separately.

Do not use curl -k/--insecure. A successful TCP probe alone is not TLS/API verification. Unauthenticated checks do not prove worker SQL access; that remains a separate identity test. Authentication, mutations and lifecycle regressions must use separately approved isolated data, not create main records merely for verification.

### 12. Verify Android trust, then build the final APK

First verify the final origin from the phone and validate both Dart/SignalR and MapLibre certificate behaviour. Apply only the reviewed scoped trust configuration if a local CA requires it.

Only after the origin is selected and verified:

~~~powershell
cd D:\fyp
flutter build apk --release --dart-define=HUMRAH_API_URL=https://192.168.18.81:8443
~~~

Do not execute this with a provisional address. The existing release profile uses debug signing; choose a controlled demo or proper release-signing plan and preserve install-upgrade compatibility. One APK supports both Driver and Rider modes. Native Android needs no CORS; exact-origin Production CORS is only for an approved cross-origin browser frontend.

### 13. Operational verification and acceptance

With approved isolated test data, verify login/session refresh, Driver/Rider mode selection, map/style/glyph/sprite/tile loading, location search, routing, SignalR connect/reconnect, uploads, protected document access, booking flow and journey sharing.

Confirm Lecture 83-A edit rejection still performs no database mutation, and existing booking/fare/seat/journey behaviours are preserved. Do not claim old regression results prove the new IIS deployment.

Test two phones, no USB, no adb reverse, lost/reconnected Wi-Fi, laptop sleep/restart, DHCP stability, certificate trust, OSRM restart, IIS recycle and notification-worker resume. Shared LocalDB cold startup must pass or trigger the separately approved Express plan.

Enable the normal notification worker only when the operational deployment/data impact is approved. Do not run multiple independent workers/sites against main by accident.

## Rollback

If initial smoke fails, stop only the newly deployed site/pool, disable only the newly introduced HumRah8443 rule if it exists, and restore only the recorded site binding/path/pool configuration. Retain the failed release for diagnosis. Never delete/overwrite D:\HumRahPublished or stop unrelated IIS sites/development/Testing processes.

Preserve uploads created after any cutover before reverting physical paths. Configuration/binary rollback does not undo database writes or JWT/session effects. Do not restore a database or discard newer records as an automatic rollback. No database transfer is part of this plan.

## Phase 1 test/status register

| Scenario | Result |
|---|---|
| IIS services, runtime and Hosting Bundle inventory | PASS |
| Administrator site/pool/module/feature inspection | BLOCKED — current Windows token lacks elevation |
| LocalDB owner/alias/catalog/file/login/role inspection | PASS — SELECT-only |
| Shared alias connection as UC | PASS |
| Actual IIS pool SQL connection | NOT TESTED |
| SQLite read-only metadata/sample tile | PASS |
| OSRM read-only route request | PASS — subsequent execution-tool request; initial restricted Node probe timed out |
| LAN IPv4/profile/DHCP and port inspection | PASS |
| Final certificate/Android trust | NOT TESTED — localhost certificate unsuitable |
| Release publish/latest binary verification | NOT TESTED |
| Current Production full-feature activation | BLOCKED — confirmed environment gates |
| Deployed web assets | FAIL readiness — old publish lacks wwwroot |
| Phone Wi-Fi/REST/SignalR/maps | NOT TESTED |
| IIS recycle/worker/LocalDB cold boot | NOT TESTED |
| Flutter/backend regression rerun | NOT TESTED — outside Phase 1; historical results labelled separately |

## Exact next action

Review these five reports, then run only the read-only administrator commands in report 01 and provide their sanitized output. Resolve the runtime/feature-gate decision and database approach before authorizing Phase 2 implementation. No deployment changes were made and no final HTTPS origin or APK has been approved.
