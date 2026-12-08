# HumRah — Executive summary

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

The project has advanced beyond the earlier source audit. Groups, route/schedule occurrences, group-aware publication/matching, SafetyCentre/SafetyService/SOS/report sheets and journey sharing now exist. The latest source timestamps are SafetyCentre and the anonymous viewer on6 December. There is no current frontend implementation of Lectures80–82 in the scanned149 lib Dart files: no edit ride/trip method/screen, and no individual booking GET method. Treat the existing backend PUT/GET APIs as the starting point, not as a completed UI.

## Current verification

Executed now: Flutter analyze exit1 with0 errors,3 warnings and47 infos (50 findings); Flutter full tests exit0,71 passed/0 failed; backend no-restore build exit0,2 warnings/0 errors; selected non-database backend regressions exit0,15 passed/0 failed/0 skipped. Read-only main and restricted Testing metadata/aggregates succeeded. API5275/5285 probes had no HTTP response; OSRM5000 returned200. No authenticated live API, SignalR, browser or physical-device workflow was executed.

The earlier splash failure is no longer present in the current full Flutter run. This audit did not fix it; test/widget_test.dart was already modified at the audit baseline. Prior reports calling groups/safety/sharing missing or the splash test still failing are stale. Historical111-pass backend acceptance and37-pass waypoint records are historical, not rerun results.

## Readiness decision

| Module | Verdict | Blockers | Required corrections |
| --- | --- | --- | --- |
| Existing implementation | NOT VERIFIED | Live APIs unavailable; native/Web/device E2E not executed; guards and platform caveats | Preserve71 Flutter and15 selected backend passes; resolve startup enforcement and verify isolated workflows |
| Lecture80 — Edit Published Ride | BLOCKED | AUD-03 route-preserving limited-update contract; full-route DTO cannot be reliably reconstructed from GET alone | Specify narrow safe update semantics, immutable fields and conflict/route tests; do not weaken history gates |
| Lecture81 — Edit Rider Trip Plan | BLOCKED | AUD-04 no stale-client revision comparison; live edit/request/acceptance races not verified | Expected-original snapshot/hash comparison under existing locks; retain all-history edit block |
| Lecture82 — Booking Details | READY WITH MINOR CORRECTIONS | No screen/service method; DTO scope and current-seat labels must be respected; live ownership testing pending | Implement minimal authenticated read-only view; reuse existing journey/rating navigation; no new schema required |
| Lecture83 — Final Improvements and Regression Testing | READY | Executing final sign-off remains dependent on isolated API/device availability | Begin verification/diagnostic work now; close confirmed risks and reproduce suspected ones before fixes |

Lecture80 detailed design verdict: SAFE WITH REQUIRED CORRECTIONS; current limited-editor implementation readiness is BLOCKED until AUD-03 is resolved. Lecture81 detailed verdict: SAFE WITH REQUIRED CORRECTIONS; stale-update requirements block a final frontend-only implementation. Lecture82 is SAFE TO IMPLEMENT as a minimal read-only composition with the listed minor corrections. These describe design readiness, not live correctness.

## Main findings

| Issue | Severity | Evidence status | Finding |
| --- | --- | --- | --- |
| AUD-01 | High | CONFIRMED source configuration gap; no exploit reproduced | Schema guard classes exist but their invocation lines are commented. TestEnvironmentGuard remains active. |
| AUD-02 | Medium | CONFIRMED read-only metadata difference | Application column definitions match, but Testing additionally has CK_RiderTripPlan_FlexibilityNonnegative. |
| AUD-03 | High | CONFIRMED contract gap; resulting failed edit NOT runtime reproduced | PUT requires a full PublishRideRequestDto plus RowVersion, recalculates OSRM, and matches geometry. GET returns geometry but not original selectedRouteIndex/baselineRouteIndex; those indexes are not stored on RideShare. |
| AUD-04 | Medium | CONFIRMED absence of client revision contract; lost-update outcome is a source-derived risk, not a live reproduced defect | User/TripPlan locks and Serializable transactions protect edits against requests/acceptance, but PUT has no RowVersion, expected revision or expected original field snapshot. |
| AUD-05 | Medium | CONFIRMED DTO scope limitation, not an authorization defect | Individual booking DTO includes IDs/status/locations/times/current seats/agreed-current-final amounts and canCancel, but lacks rideStatus, cancellation reason/time, lifecycle action flags and rating eligibility. |
| AUD-06 | Medium | CONFIRMED current-seat projection limitation | SeatNumbers selects seats whose current BookingId equals the booking. Cancellation/no-show seat release can remove that association. |
| AUD-07 | Medium | SUSPECTED runtime privacy risk; no cross-account exposure demonstrated | ProfileScreen caches its result and checks mounted; it does not pin screen lifetime to the opening session or observe foreground account changes like newer group/safety screens. |
| AUD-08 | Medium | CONFIRMED timeout selection; actual timeout failure NOT reproduced | sendInvitation POST uses ordinary10s while matching can require route work; getSentInvitations uses routing45s. |
| AUD-09 | High | CONFIRMED installed plugin source dependency; cold-cache runtime NOT executed | Map assets are local, but MapLibre Web JS/CSS default to unpkg URLs. |
| AUD-10 | Medium | CONFIRMED native-file-path dependency; browser upload NOT executed | postMultipart uses MultipartFile.fromPath, which expects a native filesystem path. |
| AUD-11 | High | CONFIRMED current connectivity limitation | Main/Testing HTTP probes could not establish responses. OSRM5000 returned200. No authenticated API/SignalR or physical-device journey was executed. |
| AUD-12 | Medium | CONFIRMED raw response logging; actual disclosure NOT demonstrated | Some services print full response bodies/metadata instead of only status and trace context. |
| AUD-13 | Low | CONFIRMED warnings, not confirmed runtime exceptions | Flutter50 findings:3 warnings/47 infos, no errors. Backend2 warnings/0 errors. ModelYear is validated before BuildVehicle, so CS8629 is not proof of a reachable null exception. |
| AUD-14 | Low | SUSPECTED concurrent-read presentation risk; no inconsistency reproduced | GetByIdAsync performs separate AsNoTracking reads without one explicit read transaction. |

No confirmed critical data-corruption or third-party booking-access defect was demonstrated. Source protections for request-history edit blocking, RowVersion, transactional resource locking, accepted fare terms, geographic passenger ordering, participant safety and owner-only shared location remain present. Source and automated coverage do not replace the unexecuted race/device tests.

## Preservation and scope

No application source/configuration or business data was intentionally changed. Only new Markdown reports are intended permanent additions; generated caches/bin/obj and diagnostic logs/TRX are disclosed in report10. No migration, guard bypass, commit/push/reset or dependency install/upgrade was performed. Emergency calling, device-session-management UI, phone invitations and admin panel are intentionally excluded; they are not missing-work recommendations. Detailed source fingerprint and Git verification are recorded at completion in report10.

## Safest sequence

Verify guarded Testing startup and permissions → implement/read-only Lecture82 → resolve/test Lecture80 route preservation → resolve/test Lecture81 stale updates → full isolated two-role flows, group/public regression and offline/device tests → proportionate Lecture83 cleanup. Do not rewrite existing groups/safety/sharing or reproduce previous numbering assumptions.

## Final repository observation

During the audit, frontend HEAD advanced from 0cadc5385076f16a9044f6d6a06fcf0808de7da9 to ca01da7edc8a496f243f0f784f5143a75644433d and the prior dirty/untracked files became committed/clean. The audit issued no commit/push/reset commands. SHA-256 comparison of1160 pre-existing audited source/config/test/script files found0 content changes, so the source findings/tests still match the checked content. Backend HEAD and dirty/untracked baseline stayed unchanged. The committer/process is not inferred. Latest frontend history:

```text
ca01da7 2026-12-06 21:04:46 +0500 feat: Add report issue and ride safety sheets for user concerns
0cadc53 2026-12-06 08:39:56 +0500 Add comprehensive tests for driver and rider journey functionalities
18fddf8 2026-12-01 22:08:13 +0500 feat: Add recovery code dialog and integrate secure storage
```
