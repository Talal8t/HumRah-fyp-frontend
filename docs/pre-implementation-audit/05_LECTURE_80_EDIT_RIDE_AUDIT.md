# Lecture80 — Edit Published Ride audit

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

## Verdict

Design: SAFE WITH REQUIRED CORRECTIONS. Current limited-editor readiness: BLOCKED. No frontend editor, updateRide service wrapper or edit navigation was found; there is nothing integrated to retain/rewrite. The backend update exists, but is a full publication-style rewrite, not a limited metadata patch. Resolve AUD-03 before adding a UI that claims to preserve route commitments.

## Exact existing contract and execution

PUT /api/driver/rides/{rideId:int}, JWT owner. Controller UpdateRide accepts UpdateRideRequestDto (inherits PublishRideRequestDto with byte[] RowVersion) and calls Task<DriverRideResponseDto?> UpdateRideAsync(int userId,int rideId,PublishRideRequestDto request,byte[] rowVersion). The actual UpdateRideRequestDto file is under Services/RideManagement/DriverRide despite its DTO namespace; preserve existing naming/architecture rather than creating a conflicting duplicate.

Source: [DriverRideController.cs:160](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:160>), [UpdateRideRequestDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/UpdateRideRequestDto.cs:5>), [DriverRideService.cs:225](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:225>).

Flow: prepare time/validate full request → validate version shape → owner/group reference → eligibility → preserve original group/visibility and apply template → reroute with OSRM before locks → Serializable transaction → User/Group/Ride keys → recheck eligibility/group/template/parent state/version/history → vehicle/preferences → remove seats/stops/preferences → set full ride details and mark DepartureTime modified to force version bump → save deletions → rebuild children → save → commit → MapResponse. Two SaveChanges remain inside one transaction. No edit should remove that atomic boundary.

## Scenario matrix

| Scenario | Actual backend rule | Required frontend behaviour |
| --- | --- | --- |
| Scheduled/no requests | Allowed if owner, valid eight-byte RowVersion, eligible driver/vehicle/prefs and requested future timing | OSRM and group/template checks still run |
| Pending request or invitation | 409: ANY ride request exists | Do not filter only pending |
| Rejected request | 409: historical row still exists | Keep history; no delete-to-edit workaround |
| Cancelled/expired request | 409: historical row still exists | No recalculation/invalidation path is offered |
| Confirmed booking | 409 via request history and allocated seat check | Accepted consent/fare/route not rewritten |
| Historical/released booking | Normal request history blocks; no separate Any(RideBooking) in helper | Read-only nullable-link coverage checks returned0 exceptions; retain history. Explicit defensive booking guard can be considered if legacy/import paths ever exist |
| Allocated seat | 409 if any seat BookingId is set | Never remove/reallocate accepted seats to permit edit |
| InProgress | 409 Only scheduled rides can be modified | No ongoing-navigation route change |
| Completed | 409 | No historical financial rewrite |
| Cancelled | 409 | No revival through edit |
| Instant ride with Scheduled status | Backend can accept; PrepareDepartureTime recomputes server Instant departure | Limited UI should exclude Instant unless this reset is explicitly intended |
| GroupOnly / GroupFirst | Group identity/visibility restored from original; membership/template revalidated | Never turn private offer Public through missing/default fields |
| Group schedule occurrence | Requires same group/schedule, matching template points/labels, scheduled mode, eligible date/window and no same-driver/day duplicate | Preserve occurrence identity; scheduled time cannot be moved arbitrarily |
| Concurrent request wins keys first | History check409 on edit | Source reasoning, not live race result |
| Edit wins keys first | Ride RowVersion changes; stale request checks fail/re-evaluate after shared lock | No acceptance of stale route/terms |
| Stale edit from second device | RowVersion409 | Refresh and show conflict; do not overwrite |

Scheduled here means RideStatus==Scheduled, not necessarily RideMode==Scheduled. The helper does not separately reject a past original departure if the requested new departure is valid; do not assert an expired-offer rule not present. Main/test aggregate scans found0 bookings with null RequestId and0 booked rides having no request history/no allocated seat. Nonetheless EnsureNoRideRequestsAsync specifically checks requests+allocated seats, not every historical booking row directly. Normal service-created history protects those bookings.

## Field-level update and regression impact

| Field | Backend supports | Validation | Affected records/modules | Limited-editor rule |
| --- | --- | --- | --- | --- |
| DepartureTime | Full PUT supported | Future request timing, licence expiry, group schedule constraints, UTC conversion | RideShare.DepartureTime, RowVersion; matching/request windows; existing requests block | Potential limited editable field for scheduled eligible offers |
| AvailableSeats | Supported as new offered total | Positive, eligible vehicle capacity; no allocated seat/request history | Remove/recreate RideSeat graph; version bump | Use correct total offered count, not subtracting/releasing bookings |
| LuggageCapacity | Supported | Nonnegative short-range and business validation | RideShare and matching luggage eligibility | Potential limited editable field |
| DetourToleranceKm | Supported | Server maximum/default, decimal rounding | RideShare; matching/quote eligibility | Potential limited editable field |
| VehicleId | Supported by full DTO | Owner/active/verified/capacity/doc rules | RideShare.VehicleId; publication eligibility | Limited editor must preserve original |
| Origin/Pickup/Destination/DropOff | Supported by full DTO | Coordinates/name/route geometry trusted validation | RideShare coordinates/labels/distance; child graph | Limited editor must preserve; no guessed reconstruction |
| Stopovers | Supported by full DTO | Order, maximum5, original baseline corridor and extra-distance bounds | Stopover graph rebuilt; navigation/matching inputs | Limited editor must preserve original ordered points |
| SelectedRouteIndex/SelectedRouteCoordinates/BaselineRouteIndex | Required route-selection input | Current OSRM match by index+geometry then geometry fallback | RouteDistanceKm/RouteGeometryJson/JourneyCost | Indexes absent in read DTO; blocks reliable limited full-PUT round trip |
| Preferences | Supported by full DTO | Catalogue types/allowed compromise/IDs | JourneyPreference rows removed/recreated | Preserve untouched preferences; default empty list is destructive |
| RideMode | Full DTO supports Instant/Scheduled | PrepareDepartureTime changes Instant timing; group schedule requires Scheduled | RideShare.RideMode/DepartureTime | Limited editor should preserve/exclude mode change |
| Visibility | Not editable to a different identity | Backend rejects incompatible explicit values and restores original | Existing group audience/CreatedAt priority retained | Preserve original; Public default is not permission to release |
| GroupId/GroupScheduleId | Identity not editable | Active membership/template/schedule revalidation | Existing association and occurrence preserved | Never change or clear them to evade rules |
| RowVersion | Mandatory | Exactly8 bytes; equal current version under protected transaction | Concurrency token changes even metadata-only update | Send original GET token;409→refetch |
| JourneyCost/distance/geometry | Derived, not arbitrary client truth | Route verified and estimate recalculated by existing backend options | RideShare; no existing request/booking allowed | No client fare algorithm; route preservation needed for limited design |

## Route reconstruction blocker

DriverRideResponseDto provides pickup/dropOff, geometry, ordered stopovers, vehicle, preferences, group/schedule/visibility, counts and RowVersion. It does NOT provide original SelectedRouteIndex or BaselineRouteIndex. RideShare has geometry but no columns holding those indexes. A former draft may know them; a retrieved ride after restart does not reliably do so.

GetSelectedRouteAsync searches index+SameGeometry first then any matching geometry; this protects against a simple alternative reorder. SameGeometry requires equal vertex count and coordinate differences≤0.000001. PlannedStopRouteService still needs the correct original baseline to validate stopover corridor. Geometry drift/new graph/simplification can correctly produce409; do not bypass it or silently select route0. Endpoint/stopover coordinates are stored to6 decimals; remapping those plus recomputed OSRM can also fail the strict match. That is a compatibility risk to reproduce, not evidence that the trust check should be weakened.

A metadata-only editor sending a fabricated full DTO can accidentally reset preferences, switch vehicle or recalculate route/cost. Existing group and history protections must stay even if UI fields are disabled. Accepted booking fares cannot be safely edited indirectly: current normal history gates prevent a success once a request exists.

## Safest beginner-friendly plan (no code changed)

1. Decide a truly limited scope: future scheduled departure, offered seats, luggage and detour only. Preserve vehicle, route, ordered points, preferences, mode and group/schedule/visibility server-side. Exclude Instant and group-schedule departure editing unless explicitly supported by current schedule validation.
2. Resolve a compatible existing-update contract/service path that accepts the intended limited fields and preserves unchanged stored route data without rerouting. Do not invent baseline indexes, weaken trust/history/owner checks or require a schema migration. Existing full PUT semantics must not silently break unknown callers; document the chosen compatibility treatment first.
3. Retain mandatory RowVersion, Serializable transaction, coordinated User/Group/Ride locks, current eligibility and ANY request-history rejection. Consider a defensive direct historical-booking existence check if supporting legacy/imported rows; current data has0 exceptional rows.
4. Add a simple edit form and a clearly named service method, reached from DriverRideDetails only when the server permits; a local eligibility guess is advisory. Refresh GET on opening, return updated state after success, discard on account/generation changes, and refresh parent MyRides/details/matches.
5. Lost response means refetch by original ride ID and compare to intended values; never publish a replacement ride as an edit retry.409 must show conflict and reload.

Existing frontend files: [driver_ride_service.dart:1](<D:/fyp/lib/services/driver_ride_service.dart:1>), [driverridedetails.dart:1](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:1>), [drivermyrides.dart:1](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:1>), [protected_api_service.dart:1](<D:/fyp/lib/services/protected_api_service.dart:1>). Candidate new file: D:/fyp/lib/Screens/Driver/edit_published_ride_screen.dart. Backend changes, if selected, belong in the existing UpdateRide DTO/controller/service and their tests; no new module/table/service is justified.

## Required isolated regression cases

Every scenario and field above; especially request-first/edit-first races, two edits with same version, accepted/rejected/cancelled historical requests, seat capacity, private visibility, schedule/day duplicate check, original alternate with stops and changed OSRM data, exact unchanged geometry/distance/vehicle/preferences/group, UTC↔Pakistan display, loss after commit, validation rollback and final fare preservation. None of these live editing scenarios was executed in this audit. Build success and71 UI tests do not supply that proof.
