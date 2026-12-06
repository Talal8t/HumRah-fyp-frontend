# HumRah — Standalone continuation context

Audit date: 6 December 2026 (Asia/Karachi). Source inspection and current diagnostics are distinguished from historical test records. Audit only: no implementation fixes.

## Purpose and scope

HumRah is a university final-year carpool application for driver publication and rider planning/matching, fare agreement, protected seat booking, geographic passenger journeys, GPS navigation, messaging and supporting account features. This handover reconstructs current source progress after the earlier chat was lost. The work producing it was AUDIT ONLY; do not assume permission to implement or modify a database.

## Current paths and stack

- Flutter: D:/fyp; active code D:/fyp/lib. Flutter3.47.5/Dart3.13.4; StatefulWidget/setState, Navigator/MaterialPageRoute, HTTP services, flutter_secure_storage11.2.0, maplibre_gl0.28.1, geolocator14.1.2, http1.6.0, signalr_core_new pinned1.0.3.
- ASP.NET Core: D:/fyp_Humrah/fyp_Humrah; net10.0, EF Core SQL Server10.0.14, JwtBearer, SignalR; Database First.
- Offline files: D:/HumRah.Infrastructure; Pakistan OSM/OSRM,331714560-byte pakistan.mbtiles,45338624-byte locations.db.
- SQL LocalDB: main fyp_Humrah, isolated fyp_Humrah_Test. Main has34 application tables plus sysdiagrams. Test has34 application tables; restricted test identity is not sysadmin/db_owner and has no main access.
- Default API base http://127.0.0.1:5275, overridable with HUMRAH_API_URL. Testing API intended5285; OSRM5000. Phone loopback requires a verified device reverse mapping or reachable host. Existing DPAPI test setup must be reused without exposing credentials.

## Recovered latest checkpoint

The latest source checkpoint is saved locations/routes CRUD and saved-route application to driver/rider planning. It follows newly wired notification acknowledgement/read states, a conversation inbox/read receipts, and post-journey ratings. These features are present in uncommitted/untracked source and lack current device/API acceptance evidence. The latest Flutter commit is 0cadc53 (6 December 2026, 08:39:56 +05:00); backend HEAD is 830b457 (30 November 2026). Both branches are main. The earlier SignalR dependency checkpoint has been surpassed.

Most recent new files: [saved_routes_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:1>), [saved_route_form.dart:1](<D:/fyp/lib/Screens/Common/saved_route_form.dart:1>), [saved_locations_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:1>), [saved_location_form.dart:1](<D:/fyp/lib/Screens/Common/saved_location_form.dart:1>), [saved_places_service.dart:1](<D:/fyp/lib/services/saved_places_service.dart:1>), [rating_sheet.dart:1](<D:/fyp/lib/widgets/rating_sheet.dart:1>), [rating_service.dart:1](<D:/fyp/lib/services/rating_service.dart:1>), [conversations_screen.dart:1](<D:/fyp/lib/Screens/Common/conversations_screen.dart:1>).

SavedRoutesScreen.openRiderRoute/buildUseRouteButton, DriverHome.openSavedRoutes, RiderHome.openSavedRoutes, driver route-stopover inputs and rider trip-plan inputs form the latest route-reuse path. NotificationScreen list/ack/read routing, ConversationScreen, RideChat read receipts and both journey rating actions also exist. Do not reimplement these as missing modules.

## Actual architecture

Screens/widgets → domain services → ProtectedApiService → ApiService → controller → existing service/business calculators → EF customDbContext/generated context or explicit SQL → DTO/anonymous projection → Flutter parser/setState. ProtectedApiService uses bearer tokens, checks session identity before/after responses, retries rejected GETs after one refresh and preflights writes; no blind write replay. Backend owns matching, fares, eligibility, seat availability and lifecycle flags. SharedRealtimeService owns shared authenticated RealtimeService; RealtimeChanged resources request REST refetch, not direct client-side authoritative state mutation. GPS/navigation maps use JourneyLiveMap → JourneyMapDataService → tracking/navigation services, with foreground freshness and stale-response checks.

## Current inventory and API coverage

138 controller route-template operations across 27 controllers (137 /api operations and one /journey-share HTML viewer). The vehicle operation regex expands to four concrete actions; the expanded total is 141. SignalR /hubs/humrah and static map assets are separate, not counted as REST operations. 106/138 operations have Flutter HTTP wrappers; 103/138 (74.64%) have a screen/widget call path. Three wrappers have no active caller and 32 operations have no Flutter HTTP caller. Source integration is not end-to-end verification.

134 active lib Dart files:63 screen files (Common28,Driver26,Rider9),26 widgets,35 services/helpers,7 models,3 entry/config/theme files.64 public screen widget classes exist because driver_document_photo_screen.dart contains two.59/63 screen files are main-import reachable on Windows; reachability is not runtime success. Four inactive/diagnostic screens: gpstestscreen, driverincomingrequests, drivermatchingriders, vehicle_photos_screen. Older driver_navigation_widget/live_participant_map widgets are not the active map. The personal-information editor is reachable through a case-mismatched package import on Windows; this is a portability concern, not missing integration.

Backend:273 active C# files,27 controllers,68 DTO files,31 model files,127 services/interfaces,5 Data,7 BusinessLogic,4 Infrastructure,1 authentication helper,1 middleware,1 hub,Program.cs. Empty Services/GroupManagement files are legacy; active group logic is in Services/Groups.

## Module status

| Module/controller | Operations | Screen/widget path | Wrapper only | No Flutter wrapper |
| --- | --- | --- | --- | --- |
| AuthController | 3 | 3 | 0 | 0 |
| AuthSessionsController | 7 | 4 | 0 | 3 |
| BookingController | 4 | 3 | 0 | 1 |
| DriverDocumentsController | 3 | 3 | 0 | 0 |
| DriverFinancialSummaryController | 1 | 1 | 0 | 0 |
| DriverRideController | 6 | 5 | 0 | 1 |
| DriverVehiclesController | 7 | 7 | 0 | 0 |
| DriverVerificationController | 2 | 2 | 0 | 0 |
| GroupsController | 18 | 0 | 0 | 18 |
| JourneySharingController | 5 | 0 | 0 | 5 |
| LocationsController | 2 | 2 | 0 | 0 |
| NotificationController | 6 | 6 | 0 | 0 |
| PickupEtaController | 3 | 2 | 1 | 0 |
| ProfileActivityController | 2 | 2 | 0 | 0 |
| ProfileController | 21 | 21 | 0 | 0 |
| RideLifecycleController | 7 | 7 | 0 | 0 |
| RideMatchingController | 2 | 2 | 0 | 0 |
| RideMessagingController | 4 | 4 | 0 | 0 |
| RideNavigationController | 2 | 2 | 0 | 0 |
| RideRatingsController | 2 | 2 | 0 | 0 |
| RideRequestController | 6 | 6 | 0 | 0 |
| RiderTripPlanController | 6 | 4 | 1 | 1 |
| RideTrackingController | 3 | 3 | 0 | 0 |
| RoutingController | 2 | 2 | 0 | 0 |
| SafetyController | 3 | 0 | 0 | 3 |
| SavedPlacesController | 10 | 9 | 1 | 0 |
| TilesController | 1 | 1 | 0 | 0 |

Auth, profile, vehicles/documents, route planning, matching, requests, bookings, journey, GPS/navigation/ETA, fare settlement/history have source paths and varying regression evidence. Notifications6/6, messages4/4, ratings2/2 and saved places9/10 have screen/widget callers; those newest features are NOT runtime acceptance verified. Groups18 and safety/sharing8 have no Flutter integration. Session list/revoke/logout-all3, owner ride/trip editing2 and booking detail1 also lack direct UI calls.

## Database schema summary

AuthRefreshToken, AuthSession, BookingPickupEstimate, DriverDocument, EmergencyContact, GroupInvitation, GroupMembers, GroupRoute, GroupRouteStop, GroupSchedule, IssueReport, JourneyPreference, Notification, PasswordRecovery, Preference, Rating, RideBooking, RideCostCalculation, RideEvent, RideGroup, RideLiveStatus, RideMessage, RideNavigationState, RideRequest, RiderTripPlan, RideSeat, RideShare, SavedLocation, SavedRoute, ShareRide, Stopover, User, UserPreference, Vehicle.

355 application columns in each catalog; main19/test20 check constraints. Test-only CK_RiderTripPlan_FlexibilityNonnegative is absent in main. Restricted test metadata hides some definitions; a hidden definition is not missing schema. Main indexes76 including diagram indexes; test74. Four rowversion columns: RideShare.RowVersion, RideNavigationState.StateVersion, RideCostCalculation.RowVersion, Vehicle.RowVersion. Full columns/nullability/PK/FK/index/check metadata is in report03. Generated model/context plus customDbContext optional feature mappings and raw SQL are intentional Database First components. No migrations or SQL upgrades were run.

Important current risk: Program.cs already comments main/message/vehicle/auth/share schema-guard invocations at62,70,76,91,98. TestEnvironmentGuard remains active at58 and verifies isolated setup. Do not assert that commented guards enforce startup. Do not disable additional protections or apply proposed SQL automatically. Any schema repair must be a separate authorized task.

## Current tests/builds/errors

Current audit: flutter analyze --no-pub: exit 1, 24 findings (0 errors, 3 warnings, 21 infos). flutter test --no-pub --reporter expanded: exit 1, 47 passed / 1 failed; the existing splash-to-login widget test fails. dotnet build fyp_Humrah/fyp_Humrah.csproj --no-restore --verbosity minimal: exit 0, 0 warnings / 0 errors. No current authenticated application end-to-end flow was executed.

Android debug APK build --no-pub PASSED (assembleDebug163.7s). flutter devices and pub deps PASSED; desktop Windows/Chrome/Edge only, no Android device. ADB devices empty; reverse --list exits1 because no device exists. Main API5275/Testing5285 unreachable, OSRM route5000 HTTP200. Read-only SQL/SQLite diagnostics succeeded:221532 local locations and289911 tiles. Docker CLI is unavailable; do not infer OSRM failure or a verified container name from that. Current Web build and live browser flow were not checked.

Historical backend artifacts: demo-acceptance.trx111/111 at30 November10:16; earlier final-acceptance109/111/resource-locks-final104/111; final-waypoint-regression37/37 on5 December22:45 and T02 regression29/29. These overlap and must not be summed. Historical notes can lag artifacts: do not repeat the stale statement that no later full suite ever passed. They do not certify current uncommitted source.

Current analyzer warnings: unused _completeVerification in profilescreen, notification_badge import in drawer, _selectionVersion in stopover_sheet;21 infos include async BuildContext and debug print findings. Existing splash test fails at test/widget_test.dart:19, root cause not established. Latest notification/inbox/rating/saved-place features have no dedicated current E2E tests.

## Important behaviour to preserve

- Driver stopovers shape route planning/publication/matching. They are not mandatory physical stops. The driver acts for passenger arrival/pickup/dropoff/eligible no-show and final completion; no active Complete Driver Stop button. Keep the compatibility endpoint unused if needed.
- Mandatory passenger actions follow RouteKm and stable StopoverId tie-breaker, allowing interleaved drop-offs before later pickups. Existing GPS route-progress and passenger-event retirement remove bypassed optional stops without falsely claiming a physical visit. RemainingRideStops and ETA exclude retired stops and artificial waypoint dwell. Do not rewrite the route algorithm.
- Accepted fares, original route-distance commitments and seats must remain unchanged by waypoint/session/UI work. Preserve transactions, resource locks, ownership, JWT/session validation, idempotency and RowVersion conflict checks.
- Ordinary HTTP10s; routing45s; matching90s; map style15s; OSRM backend20s. DriverInvitationService.sendInvitation still uses10s while getSentInvitations uses45s. Verify the slow POST path before narrowly correcting. Never retry an ambiguous mutation blindly.
- SessionService distinguishes read-only temporary failure, explicit pre-rotation409/503, and ambiguous refresh completion. Generic refresh503/loss can consume a credential and clears that same session; a different newer account is protected. Do not blanket-preserve all failed refresh tokens.
- Web session lock uses navigator.locks.request under a same-origin storage-key lock; it awaits work and rereads secure storage after lock acquisition. No token in lock names. Unsupported Web Locks returns unavailable for refresh, avoiding unsafe cross-tab rotation; logout still clears locally. Native keeps existing in-process single-flight. Actual browser multi-tab behaviour remains unverified.

## Final realtime subscriptions

| Subscriber | Resources | Operation |
| --- | --- | --- |
| [conversations_screen.dart:108](<D:/fyp/lib/Screens/Common/conversations_screen.dart:108>) | 'Messages', 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [notifications_screen.dart:71](<D:/fyp/lib/Screens/Common/notifications_screen.dart:71>) | 'Notifications' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [ridechat.dart:251](<D:/fyp/lib/Screens/Common/ridechat.dart:251>) | 'Messages', 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [driverjourney.dart:617](<D:/fyp/lib/Screens/Driver/driverjourney.dart:617>) | 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [driverliveresponses.dart:186](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:186>) | 'RideRequests', 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [driverridereview.dart:424](<D:/fyp/lib/Screens/Driver/driverridereview.dart:424>) | 'RideRequests', 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [riderfindingride.dart:224](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:224>) | 'RideRequests', 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [riderinvitationdetails.dart:134](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:134>) | 'RideRequests', 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [riderjourney.dart:492](<D:/fyp/lib/Screens/Rider/riderjourney.dart:492>) | 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [ridermytrips.dart:141](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:141>) | 'RideRequests', 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [riderrequeststatus.dart:163](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:163>) | 'RideRequests', 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [journey_live_map.dart:155](<D:/fyp/lib/widgets/journey_live_map.dart:155>) | 'Tracking', 'Navigation', 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [notification_badge.dart:54](<D:/fyp/lib/widgets/notification_badge.dart:54>) | 'Notifications' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |
| [pickup_eta_widget.dart:167](<D:/fyp/lib/widgets/pickup_eta_widget.dart:167>) | 'PickupEta', 'Lifecycle' | Filtered hint → guarded/coalesced REST refresh; dispose/unsubscribe path in source |

## Outstanding API integrations

| HTTP | Route | Current status |
| --- | --- | --- |
| GET | /api/auth/sessions | No Flutter HTTP wrapper |
| POST | /api/auth/logout-all | No Flutter HTTP wrapper |
| DELETE | /api/auth/sessions/{sessionId:guid} | No Flutter HTTP wrapper |
| GET | /api/bookings/{bookingId:int} | No Flutter HTTP wrapper |
| PUT | /api/driver/rides/{rideId:int} | No Flutter HTTP wrapper |
| POST | /api/groups | No Flutter HTTP wrapper |
| GET | /api/groups | No Flutter HTTP wrapper |
| GET | /api/groups/{groupId:int} | No Flutter HTTP wrapper |
| PUT | /api/groups/{groupId:int} | No Flutter HTTP wrapper |
| POST | /api/groups/{groupId:int}/leave | No Flutter HTTP wrapper |
| DELETE | /api/groups/{groupId:int}/members/{memberUserId:int} | No Flutter HTTP wrapper |
| POST | /api/groups/{groupId:int}/deactivate | No Flutter HTTP wrapper |
| POST | /api/groups/{groupId:int}/invitations | No Flutter HTTP wrapper |
| GET | /api/groups/invitations | No Flutter HTTP wrapper |
| POST | /api/groups/invitations/{invitationId:int}/accept | No Flutter HTTP wrapper |
| POST | /api/groups/invitations/{invitationId:int}/reject | No Flutter HTTP wrapper |
| POST | /api/groups/{groupId:int}/routes | No Flutter HTTP wrapper |
| GET | /api/groups/{groupId:int}/routes | No Flutter HTTP wrapper |
| POST | /api/groups/{groupId:int}/routes/{routeId:int}/deactivate | No Flutter HTTP wrapper |
| POST | /api/groups/{groupId:int}/schedules | No Flutter HTTP wrapper |
| GET | /api/groups/{groupId:int}/schedules | No Flutter HTTP wrapper |
| POST | /api/groups/{groupId:int}/schedules/{scheduleId:int}/deactivate | No Flutter HTTP wrapper |
| GET | /api/groups/{groupId:int}/schedules/{scheduleId:int}/occurrences | No Flutter HTTP wrapper |
| POST | /api/safety/rides/{rideId:int}/shares | No Flutter HTTP wrapper |
| GET | /api/safety/shares | No Flutter HTTP wrapper |
| DELETE | /api/safety/shares/{shareId:int} | No Flutter HTTP wrapper |
| POST | /api/safety/shared-journeys/read | No Flutter HTTP wrapper |
| GET | /journey-share | No Flutter HTTP wrapper |
| POST | /api/rides/{rideId:int}/tracking/driver-stops/{stopId:int}/complete | Wrapper exists; no screen caller |
| PUT | /api/rider/trip-plans/{tripPlanId:int} | No Flutter HTTP wrapper |
| GET | /api/rider/trip-plans/smoking-preference | Wrapper exists; no screen caller |
| POST | /api/safety/rides/{rideId:int}/sos | No Flutter HTTP wrapper |
| POST | /api/safety/rides/{rideId:int}/issues | No Flutter HTTP wrapper |
| GET | /api/safety/issues | No Flutter HTTP wrapper |
| GET | /api/profile/saved-locations/{id:int} | Wrapper exists; no screen caller |

The three wrapper-only calls are optional manual driver-stop completion (intentionally unused), the legacy smoking-preference getter and the saved-location detail getter. Do not force a screen caller merely to improve a coverage number.

## Frontend-only placeholders and missing work

Generic home/group/help and safety shortcuts still show “will be connected later.” SafetySecurityScreen covers account/password/recovery/contact management, not SOS/issues/journey sharing. Group screens/services, session manager/logout-all UI, owner edit forms, safety/share actions and device contact calling are missing. No real emergency dispatch or external identity verification exists; driver verification response explicitly says demo approval. Web driver/vehicle multipart uses file paths and needs platform-specific acceptance. Map tile/style/font/sprite paths are local, but the MapLibre Web engine defaults to unpkg JS/CSS; cold-cache offline Web is not fully local.

## Exact next lesson and files

First establish the existing isolated Testing API on port 5285 through its documented guarded setup, use HUMRAH_API_URL for that target, and run a saved-place/saved-route CRUD and Use Route acceptance checklist with isolated users. Inspect SavedRoutesScreen.openRiderRoute, buildUseRouteButton, DriverHome.openSavedRoutes, RiderHome.openSavedRoutes, SavedRouteForm.saveRoute and SavedPlacesService.routeBody. Preserve the implemented screens; fix only failures reproduced by that check. An Android device must be connected and its existing reverse mapping verified before a phone smoke test. Do not start the main API for data-writing tests.

Start NEW continuation Lecture62 (guarded environment/device gate), then Lecture63 (saved route CRUD/reuse acceptance). Historical notes end at differing numbers (frontend19/backend61);62–82 is the newly proposed roadmap, not recovered proof of prior lesson completion. P0 journey/session/GPS verification comes before additional modules. P1 accepts newest communications/ratings, then session/edit UI, groups, safety/sharing. P2 addresses Web/offline packaging, lints and release evidence. Detailed21 tasks and21 lectures are in reports05/06; estimated80–140 focused hours including missing supporting UI and verification, not a measured completion percentage.

## User coding preferences and restrictions

Beginner-friendly C#/Dart; meaningful Roman Urdu comments for important business logic; explain important lines; reuse existing UI/components/services; simple StatefulWidget/StatelessWidget,setState,async/await,Navigator/MaterialPageRoute. Preserve Figma-inspired UI. Avoid unnecessary advanced architecture/BLoC/Riverpod. Backend authoritative; no dummy success. Database First; no migrations, automatic schema upgrades, private document/token logging or weakening of authorization/transactions/locks. No commit/push without an instruction. During this audit no implementation was authorized.

## Audit deliverables and preservation

All eight reports are under D:/fyp/docs/progress-audit. Report02 has every screen/file and194 requested feature rows; report03 all273 active C# files and DB metadata; report04 all138 operations plus request/response catalog and delegated anonymous projections; report07 all diagnostic/TRX evidence and runtime limitations. Source fingerprint comparison checked931 pre-existing audited files with0 changes. No business database records or schema were modified; only requested documentation and generated diagnostic/build output were written. Existing uncommitted changes remain.

### Flutter working tree at audit start

```text
 M lib/Screens/Common/notifications_screen.dart
 M lib/Screens/Common/ridechat.dart
 M lib/Screens/Driver/driverhome.dart
 M lib/Screens/Driver/driverjourney.dart
 M lib/Screens/Driver/driverroutestopover.dart
 M lib/Screens/Rider/riderhome.dart
 M lib/Screens/Rider/riderjourney.dart
 M lib/Screens/Rider/ridertripplan.dart
 M lib/services/ride_message_service.dart
 M lib/widgets/drawer.dart
 M lib/widgets/notification_badge.dart
?? lib/Screens/Common/conversations_screen.dart
?? lib/Screens/Common/saved_location_form.dart
?? lib/Screens/Common/saved_locations_screen.dart
?? lib/Screens/Common/saved_route_form.dart
?? lib/Screens/Common/saved_routes_screen.dart
?? lib/services/rating_service.dart
?? lib/services/saved_places_service.dart
?? lib/widgets/rating_sheet.dart
```

### Backend working tree at audit start

```text
 M fyp_Humrah/BusinessLogic/Matching/PointToRouteCalculator.cs
 M fyp_Humrah/BusinessLogic/Matching/PreferenceCompatibilityCalculator.cs
 M fyp_Humrah/BusinessLogic/Matching/VisualGuidanceCalculator.cs
 M fyp_Humrah/Controllers/DriverRideController.cs
 M fyp_Humrah/Controllers/ProfileController.cs
 M fyp_Humrah/Controllers/RideLifecycleController.cs
 M fyp_Humrah/Controllers/RiderTripPlanController.cs
 M fyp_Humrah/Controllers/RoutingController.cs
 M fyp_Humrah/DTOs/Booking/AcceptBookingDto.cs
 M fyp_Humrah/DTOs/DriverRide/PublishRideRequestDto.cs
 M fyp_Humrah/DTOs/Matching/MatchingOptions.cs
 M fyp_Humrah/DTOs/RideLifecycle/JourneyTimingOptions.cs
 M fyp_Humrah/DTOs/RideLifecycle/RideLifecycleDto.cs
 M fyp_Humrah/DTOs/RideRequest/CreateRideRequestDto.cs
 M fyp_Humrah/DTOs/RiderTripPlan/CreateTripPlanDto.cs
 M fyp_Humrah/DTOs/RiderTripPlan/TripPlanResponseDto.cs
 M fyp_Humrah/DTOs/Routing/RouteRequestDto.cs
 M fyp_Humrah/Data/MessageModelCacheKeyFactory.cs
 M fyp_Humrah/Data/customDbContext.cs
 M fyp_Humrah/Models/RiderTripPlan.cs
 M fyp_Humrah/Program.cs
 M fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs
 M fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs
 M fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs
 M fyp_Humrah/Services/Common/RideTracking/RemainingRideStops.cs
 M fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs
 M fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs
 M fyp_Humrah/Services/CostSharing/CostEstimation/ICostEstimationService.cs
 M fyp_Humrah/Services/Matching/MatchingFilters/MatchingFilterService.cs
 M fyp_Humrah/Services/Matching/RideMatching/RideMatchingService.cs
 M fyp_Humrah/Services/Matching/RouteMatching/RouteMatchingService.cs
 M fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs
 M fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs
 M fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs
 M fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs
 M fyp_Humrah/Services/Routing/OsrmRoutingService.cs
 M fyp_Humrah/Services/UserManagement/Profile/DriverPreferenceCatalog.cs
 M fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs
 M fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs
 M fyp_Humrah/Services/UserManagement/Profile/RiderPreferenceCatalog.cs
 M fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs
 M tests/HumRah.Tests/Mapping/Batch03MappingTests.cs
 M tests/HumRah.Tests/Matching/Batch04CarpoolingTests.cs
?? docs/flows/Lifecycle-Display-Contract.md
?? fyp_Humrah/Controllers/DriverFinancialSummaryController.cs
?? fyp_Humrah/DTOs/CostSharing/DriverFinancialSummaryDto.cs
?? fyp_Humrah/DTOs/CostSharing/JourneyCostEstimateDto.cs
?? fyp_Humrah/Services/CostSharing/DriverFinancialSummary.cs
?? fyp_Humrah/Services/Routing/PlannedStopRouteService.cs
?? fyp_Humrah/Services/UserManagement/Profile/JourneyPreferenceCatalog.cs
?? tests/Api/DriverRide-ValidationAcceptance.ps1
?? tests/Api/IndividualRiderFlexibilityAcceptance.ps1
?? tests/Api/IndividualRiderFlexibilityBooking.ps1
?? tests/Api/RideMatchingAcceptance.ps1
?? tests/Api/RoutePolicyAcceptance.ps1
?? tests/Api/TripPlanCancellation.ps1
?? tests/HumRah.Tests/Completion/IndividualRiderFlexibilityTests.cs
?? tests/HumRah.Tests/Completion/OptionalDriverWaypointTests.cs
?? tests/HumRah.Tests/Completion/PlannedStopRouteTests.cs
?? tests/Reports/Individual-Rider-Flexibility.md
?? tests/Reports/RoutePolicy-Verification.md
?? tests/Sql/15-ProposedIndividualRiderFlexibility.sql
```
