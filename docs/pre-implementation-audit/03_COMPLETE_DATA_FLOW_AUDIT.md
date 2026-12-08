# HumRah — Complete data-flow audit

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

## Common protected request flow

Screen/button captures validated input and opening session → domain service → ProtectedApiService captures/checks session identity → ApiService serializes camelCase maps and sends bearer token → controller parses sub and DTO/model binding → existing business service checks actor, state, constraints and resources → transaction/resource lock/fresh reread on mutation → EF/explicit parameterized SQL → save/commit → DTO/anonymous/binary response → service status/shape parsing → same-session/generation/mounted check → state/refresh/navigation. A controller or API helper existing does not prove database persistence.

Protected GET can refresh once on401. Write preflight /api/Auth/me ensures the token/session but is not a client idempotency key or a write transaction. Backend rechecks remain authoritative. New group/safety/share services check expectedSessionId before and after success/failure; new sheets clear or discard hidden/session-invalid private data. Older ProfileScreen cache lifetime remains AUD-07.

## Module execution chains

## Authentication/account

AuthService, SessionService, ProtectedApiService → Auth/AuthSessions controllers → signup/session services → existing service/EF or explicit SQL → User, EmergencyContact, AuthSession, AuthRefreshToken, PasswordRecovery → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; TEST71 includes session/splash/login paths, not live account E2E. Rule: JWT/sub/sid, secure storage, rotation/replay, expected-session checks on new flows; guard calls caveat AUD-01.

## Profile/preferences/security

ProfileScreen/ProfileService → ProfileController/ProfileService; SafetySecurityScreen remains account-security UI → existing service/EF or explicit SQL → User, UserPreference, Preference, EmergencyContact → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; current profile cross-tab lifecycle NOT VERIFIED. Rule: ProfileScreen opens SafetySecurityScreen at730; cached older screen AUD-07; no device-session UI required.

## Driver/vehicle verification

DriverVerification/vehicle screens → multipart services → verification/vehicle/private file services → existing service/EF or explicit SQL → Vehicle, DriverDocument, User → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE/BUILD; native/device/live upload NOT VERIFIED. Rule: Owner/MIME/capacity/license/RowVersion checks; demo approval is not external identity checking; Web path upload AUD-10.

## Driver publication

Home → routes/stops → vehicle/seats → departure/preferences/review → DriverRideService.publishRide → DriverRideController.PublishRideAsync → existing service/EF or explicit SQL → RideShare, RideSeat, Stopover, JourneyPreference, Notification → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; planned-route fake TESTs passed; live publication NOT VERIFIED. Rule: Route trust checks, five stops, limits, eligibility recheck under transaction; publicationUncertain blocks blind retry.

## Rider planning

RiderHome → RiderTripPlan/RiderTripPlanService → RiderTripPlanController → CreateTripPlanAsync → existing service/EF or explicit SQL → RiderTripPlan, JourneyPreference → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; live round trip NOT VERIFIED. Rule: UTC windows, seats/luggage, flexibility feature gate; maximum payable is request/booking consent, not a field in trip DTO.

## Matching both directions

MatchingService/DriverMatchingService → RideMatchingController → RideMatchingService/RouteMatchingService/filters/group access/cost quote → existing service/EF or explicit SQL → RideShare, RiderTripPlan, RideSeat, preferences/group membership → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; delayed-route fake TESTs passed; live both directions NOT VERIFIED. Rule: Group visibility before candidate Take, no self/expired/cancelled/ineligible matches; OSRM and state rechecked before commitment.

## Requests/invitations

Request/status/invitation screens → RideRequestService → controller → create/preview/change-status services → existing service/EF or explicit SQL → RideRequest, RideCostCalculation, Notification → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; authenticated race acceptance NOT VERIFIED. Rule: Agreement + RideRowVersion; shared User/Group/Ride/TripPlan keys; stale routes must match inputs; invitation timeout AUD-08.

## Bookings/seats

Driver request details / Rider invitation → BookingService.acceptRequest → BookingController → BookingService.AcceptRequestAsync → existing service/EF or explicit SQL → RideBooking, RideSeat, RideRequest, Stopover, RideCostCalculation → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; LIVE aggregates zero violations; acceptance race NOT VERIFIED. Rule: Serializable transaction and fresh visibility/seat/terms checks; confirmations not changeable through edit history gates.

## Journey lifecycle

DriverJourney/RiderJourney → lifecycle service → RideLifecycleController/Service → fare updater/settlement → existing service/EF or explicit SQL → RideShare, RideBooking, RideEvent, Stopover, RideSeat, RideCostCalculation → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; current waypoint/GPS Flutter TESTs pass; historical37 provider tests not rerun. Rule: Geographic mandatory sequence + stable tie breaker; optional route-shaping stops never mandatory; no false physical visit.

## Tracking/navigation/ETA

JourneyLiveMap/JourneyMapDataService/GpsService/PickupEtaWidget → tracking/navigation/ETA APIs → existing progress services → existing service/EF or explicit SQL → RideLiveStatus, RideNavigationState, BookingPickupEstimate → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; GPS/refresh fake TESTs pass; DEVICE not performed. Rule: Foreground/freshness/session gates, coalesced REST and SignalR; existing algorithm retained.

## Financial settlement/summary

Backend quote/finalization/settlement → authorized financial summary and booking projections → UI displays → existing service/EF or explicit SQL → RideCostCalculation, RideBooking, RideShare → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE inspected; negative amount aggregate zero; arithmetic/provider complete E2E NOT VERIFIED. Rule: Configured fuel price/default efficiency, decimals, routed/shared distance, locked/max caps, fee0, explicit rounding; no algorithm edits.

## Groups/member invitations

RegularGroups/GroupDetails →18 GroupService methods → GroupsController/Services.Groups.GroupService → existing service/EF or explicit SQL → RideGroup, GroupMembers, GroupInvitation, Notification → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE wired; group service TESTs pass; live membership security NOT VERIFIED. Rule: Invite by user ID only; creator/member checks, active group and locks; excluded phone invitations not a missing feature.

## Group routes/schedules/occurrences

Route/schedule/occurrence screens → GroupService → GroupService/DriverRide publication → existing service/EF or explicit SQL → GroupRoute, GroupRouteStop, GroupSchedule, RideShare → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE wired; API-bound group data and local fixture TESTs; live cross-module NOT VERIFIED. Rule: Mon1..Sun64; Pakistan TimeOnly/date→UTC; GroupRidePlan propagates fixed template and occurrence; duplicate same-driver/day offer guard.

## Group visibility

DriverDeparturePreferences/Review → Publish DTO → GroupRideAccessService and matching filters → existing service/EF or explicit SQL → RideShare, RideGroup, GroupMembers → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE wired; both matching directions inspected; live release/membership races NOT VERIFIED. Rule: Public, GroupOnly, GroupFirst30-minute priority from CreatedAt; no client-authoritative visibility.

## Safety/SOS/issues

Journey safety sheets and SafetyCentre → SafetyService → SafetyController/EmergencyService → existing service/EF or explicit SQL → RideEvent, IssueReport, EmergencyContact, Notification → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE wired; safety service TESTs pass; live SOS duplicate/rollback NOT VERIFIED. Rule: SOS UUID/payload frozen for retries; issue submit uncertainty locks retries; truthful no automatic emergency call/SMS/admin investigation.

## Journey sharing

JourneySharingSheet/service → JourneySharingController/RideSharingService → same-origin anonymous HTML viewer → existing service/EF or explicit SQL → ShareRide, RideShare, RideBooking, RideLiveStatus → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE wired; sharing service TESTs pass; live browser/expiry/revoke NOT VERIFIED. Rule: Token hash stored, fragment secret, no-store/no-referrer/CSP, owner-only fresh location, no external viewer assets; loopback link reachability caveat.

## Notifications/messages

Badge/list/chat/inbox → notification/message services → APIs/workers and realtime hints → existing service/EF or explicit SQL → Notification, RideMessage, RideBooking → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE wired; event delivery/read receipt/provider E2E NOT VERIFIED. Rule: Durable notification/worker, own user scope, booking participant scope, ClientMessageId and read cursor; no false message success.

## Ratings/history

Journey rating sheet/activity/history → RatingService/ProfileActivity → rating/activity services → existing service/EF or explicit SQL → Rating, RideBooking, RideCostCalculation → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; live rating duplicate/status consistency NOT VERIFIED. Rule: CanRate and duplicate check server-side; final/current/locked fare labels must remain distinct.

## Saved places/routes

CRUD forms/list/use route → SavedPlacesService → SavedPlacesController/store → existing service/EF or explicit SQL → SavedLocation, SavedRoute → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE implemented; persistence/reuse E2E NOT VERIFIED. Rule: Owner, text/coordinate/stopover validation, existing route ordering; saved data never rewrites accepted ride.

## Offline infrastructure

OfflineMap/search/routes → API → local MBTiles/FTS5/OSRM/SQL → existing service/EF or explicit SQL → SQLite files + SQL business data → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: LIVE SQL and SQLite read checks/OSRM200; API offline; DEVICE not performed. Rule: No Internet data service needed for native path; Web engine CDN AUD-09; network to local API still required.

## Lecture80 published ride edit

Backend PUT exists; no frontend edit method/screen/navigation found → existing service/EF or explicit SQL → RideShare, RideSeat, Stopover, JourneyPreference → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE backend only; reconstruction/contract blocker AUD-03. Rule: All request history blocks; RowVersion and locks remain; use a genuinely limited preserving edit design.

## Lecture81 rider trip edit

Backend PUT exists; no frontend trip edit method/screen/navigation found → existing service/EF or explicit SQL → RiderTripPlan, JourneyPreference → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE backend only; stale update contract AUD-04. Rule: Active/unexpired and zero request history required; no client revision token.

## Lecture82 individual booking details

GET /api/bookings/{bookingId} exists; list/cancel service only in Flutter → existing service/EF or explicit SQL → RideBooking, RideRequest, RideSeat, RideCostCalculation → declared DTO/anonymous projection → service parsing → guarded setState/parent return → UI.

Verification: SOURCE backend only; minimal read-only implementation can proceed. Rule: Actor must be ride driver or booking rider; outsider404 before fare projection; compose missing fields honestly.

## New group request and response compatibility

GroupService uses /api/groups and correct verbs: create/list/get/update, POST leave/deactivate, DELETE member, invitations with receiverUserId, accept/reject, routes/stops, schedules, occurrences. Controller creates/updates return200 records; leave/remove/deactivate return204; frontend handles those codes. Route body uses pickup/dropOff and stops[{locationName,location}], not saved-route stopovers format. Schedule body uses daysOfWeekMask, TimeOnly HH:mm:ss and DateOnly yyyy-MM-dd; Monday bit1/Sunday64 matches backend calculation. GroupRidePlan propagates groupId/scheduleId/departureUtc through route, vehicle, preferences and publication; personal null path stays Public by default. Publication uses the existing driver ride POST, not a nonexistent group-publish endpoint. Server revalidates active group/membership/template and schedule under locks.

## Safety/report/sharing contracts

SafetyService.sendSos sends clientEventId,bookingId,note,latitude,longitude; empty UUID and half-coordinate pairs are rejected. Backend serializes the input in a SOS RideEvent, deduplicates by actor/UUID and compares exact payload, enqueues in-app notifications transactionally, then returns eventId/emergencyServicesContacted=false/contacts/notice. RideSafetySheet freezes UUID+coordinates for uncertain retries. ReportIssue sends title/description/bookingId, returns reportId/status; history returns reportStatus. SafetyCentre correctly reads reportStatus, so the differently named submit/history fields are not a mismatch. Reports remain recordkeeping only.

JourneySharingService sends bookingId/expiresMinutes/includeOwnLocation; backend returns shareRideId/expiresAt/relativeUrl with fragment token. Service accepts only expected relative /journey-share fragment URL and resolves to configured API origin. History contains no raw token; sheet clears raw link on background/session changes and warns on loopback hosts. Anonymous viewer is inline HTML/CSS/JS, uses same-origin POST read with token in JSON, no external font/map/script requests, no-store/no-referrer/CSP and textContent. It polls around10s while visible, times out reads, stops on400/404/410 and hides stale details on errors. This viewer is distinct from MapLibre Web’s external-engine limitation. Actual browser/local-network access remains NOT TESTED.

## Confirmed data transformations to preserve

- GeoJSON/OSRM longitude-first → Flutter LatLng latitude-first once; XYZ→TMS row conversion once.
- Backend route metres/seconds → display km/minutes; no display rounding substituted for accepted fare inputs.
- Ride/trip timestamp writes use UTC conversion. Driver ride DateTime reads may omit zone; existing driver departure helpers reconstruct UTC. Trip/booking/lifecycle responses use explicit UTC helpers. New editor must preserve these conventions rather than interpreting an unzoned SQL UTC value as Pakistan wall time.
- Group schedule time is Pakistan wall-clock TimeOnly, not a UTC timestamp; dates remain calendar dates. Occurrences convert+05:00 to UTC; weekday bit mapping agrees.
- Maximum payable is on request/booking fare consent, not CreateTripPlanDto. Locked/current/final values are distinct and nullable.
- JSON object keys for preference dictionaries become strings; a new booking model must not cast the JSON object directly to Map<int,bool>.

## Ambiguous committed writes

Publication uses publicationUncertain and instructs My Rides reconciliation; no automatic POST replay. Requests/invitations and booking acceptance must reconcile their authoritative status/booking before repeat; current rowVersion/terms guards stay. Issue report is not idempotent and its sheet locks unconfirmed resubmission. SOS is idempotent only with the same UUID/payload. Share creation has no idempotency key; its sheet requires history review after uncertainty and cannot retrieve an earlier raw secret. Saved-place/group create operations also require reads after uncertain completion; do not add generic retry loops to ProtectedApiService. The new editors must treat a lost PUT response as unknown and refetch, not silently navigate to success.

## Lecture80/81/82 contract breakpoints

80: GET ride cannot reliably reconstruct full original routing indexes for PUT. 81: client original revision is absent even though transaction/locks serialize edits. 82: GET DTO omits ride/cancellation/rating aggregates and reports current seat allocation only. These are detailed in reports05–07; do not repair them by inventing fields or relaxing history restrictions.

## Existing endpoint inventory

Current controller attribute count is138. This register is for locating execution paths, not live verification. The controller source, DTOs and delegated services are authoritative; earlier API contract route inventory was checked against unchanged current route declarations.

| # | HTTP | Route |
| --- | --- | --- |
| 1 | POST | `/api/Auth/signup` |
| 2 | GET | `/api/Auth/me` |
| 3 | POST | `/api/Auth/login` |
| 4 | POST | `/api/auth/refresh` |
| 5 | GET | `/api/auth/sessions` |
| 6 | POST | `/api/auth/logout` |
| 7 | POST | `/api/auth/logout-all` |
| 8 | DELETE | `/api/auth/sessions/{sessionId:guid}` |
| 9 | POST | `/api/auth/recovery-code` |
| 10 | POST | `/api/auth/recovery/reset` |
| 11 | POST | `/api/bookings/requests/{requestId:int}/accept` |
| 12 | GET | `/api/bookings` |
| 13 | GET | `/api/bookings/{bookingId:int}` |
| 14 | PATCH | `/api/bookings/{bookingId:int}/cancel` |
| 15 | GET | `/api/driver/documents` |
| 16 | GET | `/api/driver/documents/{documentId:int}` |
| 17 | GET | `/api/driver/documents/{documentId:int}/file` |
| 18 | GET | `/api/driver/rides/{rideId:int}/finances` |
| 19 | GET | `/api/driver/rides/estimate` |
| 20 | POST | `/api/driver/rides` |
| 21 | GET | `/api/driver/rides` |
| 22 | GET | `/api/driver/rides/{rideId:int}` |
| 23 | PUT | `/api/driver/rides/{rideId:int}` |
| 24 | PATCH | `/api/driver/rides/{rideId:int}/cancel` |
| 25 | GET | `/api/driver/vehicles` |
| 26 | GET | `/api/driver/vehicles/{vehicleId:int}` |
| 27 | PUT | `/api/driver/vehicles/{vehicleId:int}` |
| 28 | POST | `/api/driver/vehicles` |
| 29 | POST | `/api/driver/vehicles/{vehicleId:int}/{operation:regex(^(deactivate\|reactivate\|remove\|reverify)$)}` |
| 30 | GET | `/api/driver/vehicles/{vehicleId:int}/documents` |
| 31 | POST | `/api/driver/vehicles/{vehicleId:int}/documents` |
| 32 | POST | `/api/driver-verification/submit` |
| 33 | GET | `/api/driver-verification/status` |
| 34 | POST | `/api/groups` |
| 35 | GET | `/api/groups` |
| 36 | GET | `/api/groups/{groupId:int}` |
| 37 | PUT | `/api/groups/{groupId:int}` |
| 38 | POST | `/api/groups/{groupId:int}/leave` |
| 39 | DELETE | `/api/groups/{groupId:int}/members/{memberUserId:int}` |
| 40 | POST | `/api/groups/{groupId:int}/deactivate` |
| 41 | POST | `/api/groups/{groupId:int}/invitations` |
| 42 | GET | `/api/groups/invitations` |
| 43 | POST | `/api/groups/invitations/{invitationId:int}/accept` |
| 44 | POST | `/api/groups/invitations/{invitationId:int}/reject` |
| 45 | POST | `/api/groups/{groupId:int}/routes` |
| 46 | GET | `/api/groups/{groupId:int}/routes` |
| 47 | POST | `/api/groups/{groupId:int}/routes/{routeId:int}/deactivate` |
| 48 | POST | `/api/groups/{groupId:int}/schedules` |
| 49 | GET | `/api/groups/{groupId:int}/schedules` |
| 50 | POST | `/api/groups/{groupId:int}/schedules/{scheduleId:int}/deactivate` |
| 51 | GET | `/api/groups/{groupId:int}/schedules/{scheduleId:int}/occurrences` |
| 52 | POST | `/api/safety/rides/{rideId:int}/shares` |
| 53 | GET | `/api/safety/shares` |
| 54 | DELETE | `/api/safety/shares/{shareId:int}` |
| 55 | POST | `/api/safety/shared-journeys/read` |
| 56 | GET | `/journey-share` |
| 57 | GET | `/api/locations/search` |
| 58 | GET | `/api/locations/reverse` |
| 59 | GET | `/api/notifications` |
| 60 | GET | `/api/notifications/unread-count` |
| 61 | GET | `/api/notifications/{id:int}` |
| 62 | PATCH | `/api/notifications/{id:int}/acknowledge` |
| 63 | PATCH | `/api/notifications/{id:int}/read` |
| 64 | PATCH | `/api/notifications/read-all` |
| 65 | POST | `/api/rides/{rideId:int}/tracking/pickup-eta/refresh` |
| 66 | GET | `/api/rides/{rideId:int}/tracking/pickup-eta` |
| 67 | POST | `/api/rides/{rideId:int}/tracking/driver-stops/{stopId:int}/complete` |
| 68 | GET | `/api/profile/rider/activity` |
| 69 | GET | `/api/profile/driver/activity` |
| 70 | GET | `/api/Profile/me` |
| 71 | GET | `/api/Profile/mode` |
| 72 | PUT | `/api/Profile/mode` |
| 73 | PUT | `/api/Profile/personal` |
| 74 | GET | `/api/Profile/emergency-contacts` |
| 75 | POST | `/api/Profile/emergency-contacts` |
| 76 | PUT | `/api/Profile/emergency-contacts/{contactId:int}` |
| 77 | DELETE | `/api/Profile/emergency-contacts/{contactId:int}` |
| 78 | PATCH | `/api/Profile/emergency-contacts/{contactId:int}/primary` |
| 79 | PUT | `/api/Profile/email` |
| 80 | PUT | `/api/Profile/phone` |
| 81 | POST | `/api/Profile/email` |
| 82 | POST | `/api/Profile/phone` |
| 83 | PUT | `/api/Profile/password` |
| 84 | PUT | `/api/Profile/photo` |
| 85 | GET | `/api/Profile/photo` |
| 86 | GET | `/api/Profile/rider/preferences` |
| 87 | PUT | `/api/Profile/rider/preferences` |
| 88 | GET | `/api/Profile/driver/preferences` |
| 89 | PUT | `/api/Profile/driver/preferences` |
| 90 | GET | `/api/Profile/driver/journey-preferences` |
| 91 | GET | `/api/rides/{rideId:int}/lifecycle` |
| 92 | POST | `/api/rides/{rideId:int}/lifecycle/start` |
| 93 | POST | `/api/rides/{rideId:int}/lifecycle/complete` |
| 94 | POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/arrive` |
| 95 | POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/pickup` |
| 96 | POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/drop-off` |
| 97 | POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/no-show` |
| 98 | GET | `/api/matching/rider/{tripPlanId:int}/rides` |
| 99 | GET | `/api/matching/driver/{rideId:int}/riders` |
| 100 | GET | `/api/messages/conversations` |
| 101 | GET | `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}` |
| 102 | POST | `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}` |
| 103 | PATCH | `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}/read` |
| 104 | POST | `/api/rides/{rideId:int}/tracking/navigation/process` |
| 105 | GET | `/api/rides/{rideId:int}/tracking/navigation` |
| 106 | GET | `/api/ratings/bookings/{bookingId:int}/mine` |
| 107 | POST | `/api/ratings/bookings/{bookingId:int}` |
| 108 | POST | `/api/ride-requests` |
| 109 | GET | `/api/ride-requests` |
| 110 | GET | `/api/ride-requests/{requestId:int}` |
| 111 | GET | `/api/ride-requests/{requestId:int}/preview` |
| 112 | PATCH | `/api/ride-requests/{requestId:int}/reject` |
| 113 | PATCH | `/api/ride-requests/{requestId:int}/cancel` |
| 114 | POST | `/api/rider/trip-plans` |
| 115 | GET | `/api/rider/trip-plans` |
| 116 | GET | `/api/rider/trip-plans/{tripPlanId:int}` |
| 117 | PUT | `/api/rider/trip-plans/{tripPlanId:int}` |
| 118 | PATCH | `/api/rider/trip-plans/{tripPlanId:int}/cancel` |
| 119 | GET | `/api/rider/trip-plans/smoking-preference` |
| 120 | PUT | `/api/rides/{rideId:int}/tracking/sharing` |
| 121 | POST | `/api/rides/{rideId:int}/tracking/location` |
| 122 | GET | `/api/rides/{rideId:int}/tracking` |
| 123 | GET | `/api/routing/limits` |
| 124 | POST | `/api/routing/routes` |
| 125 | POST | `/api/safety/rides/{rideId:int}/sos` |
| 126 | POST | `/api/safety/rides/{rideId:int}/issues` |
| 127 | GET | `/api/safety/issues` |
| 128 | GET | `/api/profile/saved-locations` |
| 129 | GET | `/api/profile/saved-locations/{id:int}` |
| 130 | POST | `/api/profile/saved-locations` |
| 131 | PUT | `/api/profile/saved-locations/{id:int}` |
| 132 | DELETE | `/api/profile/saved-locations/{id:int}` |
| 133 | GET | `/api/profile/saved-routes` |
| 134 | GET | `/api/profile/saved-routes/{id:int}` |
| 135 | POST | `/api/profile/saved-routes` |
| 136 | PUT | `/api/profile/saved-routes/{id:int}` |
| 137 | DELETE | `/api/profile/saved-routes/{id:int}` |
| 138 | GET | `/api/tiles/{zoom:int}/{x:int}/{y:int}.pbf` |

## Verification boundary

Executed now: Flutter analyze exit1 with0 errors,3 warnings and47 infos (50 findings); Flutter full tests exit0,71 passed/0 failed; backend no-restore build exit0,2 warnings/0 errors; selected non-database backend regressions exit0,15 passed/0 failed/0 skipped. Read-only main and restricted Testing metadata/aggregates succeeded. API5275/5285 probes had no HTTP response; OSRM5000 returned200. No authenticated live API, SignalR, browser or physical-device workflow was executed.

No authenticated end-to-end persistence chain was executed because both API ports were unavailable. Database aggregates and unit/widget tests verify narrower properties and must not be labelled whole-workflow success.
