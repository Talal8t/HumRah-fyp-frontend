# HumRah — Current progress

Audit date: 6 December 2026 (Asia/Karachi). Source inspection and current diagnostics are distinguished from historical test records. Audit only: no implementation fixes.

## Recovered checkpoint

The latest source checkpoint is saved locations/routes CRUD and saved-route application to driver/rider planning. It follows newly wired notification acknowledgement/read states, a conversation inbox/read receipts, and post-journey ratings. These features are present in uncommitted/untracked source and lack current device/API acceptance evidence. The latest Flutter commit is 0cadc53 (6 December 2026, 08:39:56 +05:00); backend HEAD is 830b457 (30 November 2026). Both branches are main. The earlier SignalR dependency checkpoint has been surpassed.

## Measurable coverage

138 controller route-template operations across 27 controllers (137 /api operations and one /journey-share HTML viewer). The vehicle operation regex expands to four concrete actions; the expanded total is 141. SignalR /hubs/humrah and static map assets are separate, not counted as REST operations. 106/138 operations have Flutter HTTP wrappers; 103/138 (74.64%) have a screen/widget call path. Three wrappers have no active caller and 32 operations have no Flutter HTTP caller. Source integration is not end-to-end verification.

| Metric | Observed value | Meaning |
| --- | --- | --- |
| Application lib Dart files | 134 | Excludes generated .widget_preview and build code |
| Repository Dart files | 166 | Includes preview, tests and tools outside lib; excludes build/.dart_tool |
| Screen files | 63 | 28 Common + 26 Driver + 9 Rider; 64 public screen widget classes |
| Import-reachable screen files | 59 | 59/63 = 93.65%; Windows case-insensitive import resolution, not button/runtime coverage |
| Reusable widget files | 26 | Includes two legacy unreferenced map widgets |
| Model files | 7 | Source inventory |
| Service files | 35 | Includes conditional session lock helpers |
| Active backend C# files | 273 | 27 controllers, 68 DTO files, 127 service/interface files, 31 model files; other infrastructure 20 |
| Backend route operations | 138 | Implemented declaration count; runtime success not inferred |
| Screen/widget API source wiring | 103 | 103/138 = 74.64%; implemented, runtime incomplete |
| Service-only API wrappers | 3 | 3/138 = 2.17%; intentional or legacy wrappers |
| No Flutter HTTP caller | 32 | 32/138 = 23.19% |
| Current authenticated E2E flows verified | 0 | 0/10 requested major workflows; API not running |
| Application tables | 34 | Main 35 including sysdiagrams; test 34 |
| Current Flutter tests | 47/48 passed = 97.92% | Test-case success rate, not project completion |

No overall project completion percentage is assigned: endpoint/screen counts cannot measure business completeness. Backend implementation: 138/138 controller declarations traced to source actions, not 100% verified functionality.

## Status by module

| Module/controller | Operations | Screen/widget wired | Wrapper only | No Flutter caller |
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

## Verified and implemented functionality

Dependency resolution and C# compilation pass. Current Flutter regression tests exercise waypoint action UI, refresh/GPS behaviour, SignalR/session/API coordination and unavailable-session/login UI. Historical isolated SQL waypoint regression: 37/37 on 5 December. Authentication, profile, documents/vehicles, planning/routing, matching, requests, booking, journey, navigation and settlement all have source execution paths. Their complete app-to-database workflows remain NOT TESTED in this audit.

## Partial, backend-only, UI-only and missing work

Groups: 18 backend operations, no Flutter integration. Safety/SOS/issues/sharing: eight backend operations, no Flutter action path; account security and emergency-contact CRUD already exist. Session management/logout-all: three backend operations lack UI. Ride editing and trip-plan editing have backend PUT operations without frontend forms. Registration/password draft steps and history displays intentionally receive parent data; absence of a direct HTTP request does not make them broken. Generic home/group/help and safety shortcuts still show future-feature messages. Emergency-contact calling and an actual emergency-service integration are not implemented. Saved places, notifications, messaging and ratings are IMPLEMENTED, not missing.

## Current blockers and risk

Current audit: flutter analyze --no-pub: exit 1, 24 findings (0 errors, 3 warnings, 21 infos). flutter test --no-pub --reporter expanded: exit 1, 47 passed / 1 failed; the existing splash-to-login widget test fails. dotnet build fyp_Humrah/fyp_Humrah.csproj --no-restore --verbosity minimal: exit 0, 0 warnings / 0 errors. No current authenticated application end-to-end flow was executed.

Main API 5275 and Testing API 5285 were unreachable; OSRM 5000 returned 200. No Android device or emulator is attached; Flutter lists Windows, Chrome and Edge. No ADB reverse mapping can be verified without a device. Main schema-guard invocation lines in Program.cs are already commented; the audit did not change them. Test DB isolation is verified, but test has CK_RiderTripPlan_FlexibilityNonnegative absent from main; do not silently apply SQL. Web map cold startup still loads MapLibre JS/CSS from unpkg; browser uploads use file paths in one multipart path. Browser-specific runtime checks remain outstanding. The recovered 30 November demo-acceptance TRX is111/111; earlier overlapping runs include failures. Neither old successes nor old failures certify the current source as a fresh full-suite run.

## Exact next step

First establish the existing isolated Testing API on port 5285 through its documented guarded setup, use HUMRAH_API_URL for that target, and run a saved-place/saved-route CRUD and Use Route acceptance checklist with isolated users. Inspect SavedRoutesScreen.openRiderRoute, buildUseRouteButton, DriverHome.openSavedRoutes, RiderHome.openSavedRoutes, SavedRouteForm.saveRoute and SavedPlacesService.routeBody. Preserve the implemented screens; fix only failures reproduced by that check. An Android device must be connected and its existing reverse mapping verified before a phone smoke test. Do not start the main API for data-writing tests.

## Effort and sequence

P0: guarded environment and saved-route acceptance, then splash/core two-user journey verification and narrowly reproduced fixes (2–4 focused days). P1: session UI, owner edits, groups and safety (roughly 7–14 days). P2: web/offline packaging and polish (2–4 days). Estimates assume one developer familiar with the current code; they are not implementation promises. Detailed task acceptance criteria and a new numbered continuation roadmap are in files 05 and 06.

## Git evidence at audit start

### Flutter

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

### Backend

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

The dirty files above predate this audit and were preserved. See file 07 for source fingerprint verification and diagnostics.

## Domain coverage calculations

These disjoint controller groupings cover all138 operations. They measure current source callers, not feature correctness or project completion. SignalR is a separate hub:14 subscriber declaration sites,14 passing SignalR/session/API regression tests and0 current live authenticated hub verifications; there is no meaningful REST endpoint denominator for that hub. Screen availability59/63 import reachable and test success47/48 are separate measurements.

| Domain | Screen/widget caller operations | Total operations | Calculation | Interpretation |
| --- | --- | --- | --- | --- |
| Authentication/session | 7 | 10 | 7/10 ×100 = 70.00% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Profile/account | 23 | 23 | 23/23 ×100 = 100.00% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Driver/vehicle | 18 | 19 | 18/19 ×100 = 94.74% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Rider plans | 4 | 6 | 4/6 ×100 = 66.67% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Booking/requests | 9 | 10 | 9/10 ×100 = 90.00% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Offline map/routing/search | 5 | 5 | 5/5 ×100 = 100.00% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Journey lifecycle | 7 | 7 | 7/7 ×100 = 100.00% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Tracking/navigation/ETA | 7 | 8 | 7/8 ×100 = 87.50% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Notifications/messaging/ratings | 12 | 12 | 12/12 ×100 = 100.00% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Groups | 0 | 18 | 0/18 ×100 = 0.00% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Safety/sharing | 0 | 8 | 0/8 ×100 = 0.00% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Saved places | 9 | 10 | 9/10 ×100 = 90.00% | Source caller coverage only; current authenticated E2E NOT TESTED |
| Matching | 2 | 2 | 2/2 ×100 = 100.00% | Source caller coverage only; current authenticated E2E NOT TESTED |
