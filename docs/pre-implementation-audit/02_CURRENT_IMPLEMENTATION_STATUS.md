# HumRah — Current implementation status

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

The project has advanced beyond the earlier source audit. Groups, route/schedule occurrences, group-aware publication/matching, SafetyCentre/SafetyService/SOS/report sheets and journey sharing now exist. The latest source timestamps are SafetyCentre and the anonymous viewer on6 December. There is no current frontend implementation of Lectures80–82 in the scanned149 lib Dart files: no edit ride/trip method/screen, and no individual booking GET method. Treat the existing backend PUT/GET APIs as the starting point, not as a completed UI.

## Repositories at baseline

| Repository | Branch | HEAD |
| --- | --- | --- |
| frontend | main | 0cadc5385076f16a9044f6d6a06fcf0808de7da9 |
| backend | main | 830b457e7c2613c5aab0bb2d9873eb9969ebc287 |

### Frontend dirty/untracked files (preserved baseline)

```text
 M lib/Screens/Common/notifications_screen.dart
 M lib/Screens/Common/ridechat.dart
 M lib/Screens/Driver/driverdeparturepreferences.dart
 M lib/Screens/Driver/driverhome.dart
 M lib/Screens/Driver/driverjourney.dart
 M lib/Screens/Driver/drivermatchingriders.dart
 M lib/Screens/Driver/driverriderequestdetails.dart
 M lib/Screens/Driver/driverridereview.dart
 M lib/Screens/Driver/driverroutestopover.dart
 M lib/Screens/Driver/drivervehicleseats.dart
 M lib/Screens/Rider/riderfindingride.dart
 M lib/Screens/Rider/riderhome.dart
 M lib/Screens/Rider/riderinvitationdetails.dart
 M lib/Screens/Rider/riderjourney.dart
 M lib/Screens/Rider/ridermatchingrides.dart
 M lib/Screens/Rider/ridermytrips.dart
 M lib/Screens/Rider/riderrequeststatus.dart
 M lib/Screens/Rider/ridertripplan.dart
 M lib/services/ride_message_service.dart
 M lib/services/ride_request_service.dart
 M lib/widgets/drawer.dart
 M lib/widgets/notification_badge.dart
 M test/widget_test.dart
?? docs/current-contracts/
?? docs/progress-audit/
?? lib/Screens/Common/conversations_screen.dart
?? lib/Screens/Common/group_details_screen.dart
?? lib/Screens/Common/group_occurrences_screen.dart
?? lib/Screens/Common/group_route_form.dart
?? lib/Screens/Common/group_routes_screen.dart
?? lib/Screens/Common/group_schedule_form.dart
?? lib/Screens/Common/group_schedules_screen.dart
?? lib/Screens/Common/regular_groups_screen.dart
?? lib/Screens/Common/safety_centre_screen.dart
?? lib/Screens/Common/saved_location_form.dart
?? lib/Screens/Common/saved_locations_screen.dart
?? lib/Screens/Common/saved_route_form.dart
?? lib/Screens/Common/saved_routes_screen.dart
?? lib/models/group_ride_plan.dart
?? lib/services/group_service.dart
?? lib/services/journey_sharing_service.dart
?? lib/services/rating_service.dart
?? lib/services/safety_service.dart
?? lib/services/saved_places_service.dart
?? lib/widgets/journey_sharing_sheet.dart
?? lib/widgets/rating_sheet.dart
?? lib/widgets/report_issue_sheet.dart
?? lib/widgets/ride_safety_sheet.dart
?? test/group_service_test.dart
?? test/journey_sharing_service_test.dart
?? test/safety_service_test.dart
```

### Backend dirty/untracked files (preserved baseline)

```text
 M fyp_Humrah/BusinessLogic/Matching/PointToRouteCalculator.cs
 M fyp_Humrah/BusinessLogic/Matching/PreferenceCompatibilityCalculator.cs
 M fyp_Humrah/BusinessLogic/Matching/VisualGuidanceCalculator.cs
 M fyp_Humrah/Controllers/DriverRideController.cs
 M fyp_Humrah/Controllers/JourneySharingController.cs
 M fyp_Humrah/Controllers/ProfileController.cs
 M fyp_Humrah/Controllers/RideLifecycleController.cs
 M fyp_Humrah/Controllers/RiderTripPlanController.cs
 M fyp_Humrah/Controllers/RoutingController.cs
 M fyp_Humrah/DTOs/Booking/AcceptBookingDto.cs
 M fyp_Humrah/DTOs/DriverRide/PublishRideRequestDto.cs
 M fyp_Humrah/DTOs/Groups/GroupDtos.cs
 M fyp_Humrah/DTOs/Matching/MatchingOptions.cs
 M fyp_Humrah/DTOs/Matching/RideMatchDto.cs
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
 M fyp_Humrah/Services/Groups/GroupService.cs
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

### Recent Git history

```text
Flutter
0cadc53 2026-12-06 08:39:56 +0500 Add comprehensive tests for driver and rider journey functionalities
18fddf8 2026-12-01 22:08:13 +0500 feat: Add recovery code dialog and integrate secure storage
c8febc9 2026-11-18 19:14:23 +0500 Revert "Add profile management screens and functiionalities"
142ec4d 2026-11-17 19:37:48 +0500 Add profile management screens and functionalities
75bcb43 2026-11-17 19:19:56 +0500 Add driving preferences and vehicle management screens
a17bd46 2026-11-16 21:31:53 +0500 Add emergency contacts, personal information, and profile screens with reusable components
e72dfb3 2026-11-06 22:08:50 +0500 till stopovers(but no impementation_
d642371 2026-11-01 16:34:41 +0500 Initial commit: HumRah Flutter FYP(till driver verification)frontend only

Backend
830b457 2026-11-30 12:59:33 +0500 removed_global_lock and apply resource base
63f055c 2026-11-29 23:16:23 +0500 29/11/26 middleware update and timeout added for db requests
c87a6ca 2026-11-29 10:46:04 +0500 without dbguard
cf45b89 2026-11-28 20:28:11 +0500 backend complete
ed98e0d 2026-11-17 19:54:28 +0500 Initial commit: HumRah Backend
```

149 lib Dart files,71 screen files,273 active production C# files and27 controllers were inspected/indexed. Both repository heads are unchanged from the earlier audit; the newer work is predominantly dirty/untracked. No AGENTS.md was found inside the two scanned repositories. Current analyzer0 errors and71 passing Flutter tests rule out a current compile-time constructor/import mismatch in analyzed code; this does not prove every navigation callback executes correctly.

## Module status

| Module | Execution path | Database | Verification | Important rule/gap |
| --- | --- | --- | --- | --- |
| Authentication/account | AuthService, SessionService, ProtectedApiService → Auth/AuthSessions controllers → signup/session services | User, EmergencyContact, AuthSession, AuthRefreshToken, PasswordRecovery | SOURCE implemented; TEST71 includes session/splash/login paths, not live account E2E | JWT/sub/sid, secure storage, rotation/replay, expected-session checks on new flows; guard calls caveat AUD-01 |
| Profile/preferences/security | ProfileScreen/ProfileService → ProfileController/ProfileService; SafetySecurityScreen remains account-security UI | User, UserPreference, Preference, EmergencyContact | SOURCE implemented; current profile cross-tab lifecycle NOT VERIFIED | ProfileScreen opens SafetySecurityScreen at730; cached older screen AUD-07; no device-session UI required |
| Driver/vehicle verification | DriverVerification/vehicle screens → multipart services → verification/vehicle/private file services | Vehicle, DriverDocument, User | SOURCE/BUILD; native/device/live upload NOT VERIFIED | Owner/MIME/capacity/license/RowVersion checks; demo approval is not external identity checking; Web path upload AUD-10 |
| Driver publication | Home → routes/stops → vehicle/seats → departure/preferences/review → DriverRideService.publishRide → DriverRideController.PublishRideAsync | RideShare, RideSeat, Stopover, JourneyPreference, Notification | SOURCE implemented; planned-route fake TESTs passed; live publication NOT VERIFIED | Route trust checks, five stops, limits, eligibility recheck under transaction; publicationUncertain blocks blind retry |
| Rider planning | RiderHome → RiderTripPlan/RiderTripPlanService → RiderTripPlanController → CreateTripPlanAsync | RiderTripPlan, JourneyPreference | SOURCE implemented; live round trip NOT VERIFIED | UTC windows, seats/luggage, flexibility feature gate; maximum payable is request/booking consent, not a field in trip DTO |
| Matching both directions | MatchingService/DriverMatchingService → RideMatchingController → RideMatchingService/RouteMatchingService/filters/group access/cost quote | RideShare, RiderTripPlan, RideSeat, preferences/group membership | SOURCE implemented; delayed-route fake TESTs passed; live both directions NOT VERIFIED | Group visibility before candidate Take, no self/expired/cancelled/ineligible matches; OSRM and state rechecked before commitment |
| Requests/invitations | Request/status/invitation screens → RideRequestService → controller → create/preview/change-status services | RideRequest, RideCostCalculation, Notification | SOURCE implemented; authenticated race acceptance NOT VERIFIED | Agreement + RideRowVersion; shared User/Group/Ride/TripPlan keys; stale routes must match inputs; invitation timeout AUD-08 |
| Bookings/seats | Driver request details / Rider invitation → BookingService.acceptRequest → BookingController → BookingService.AcceptRequestAsync | RideBooking, RideSeat, RideRequest, Stopover, RideCostCalculation | SOURCE implemented; LIVE aggregates zero violations; acceptance race NOT VERIFIED | Serializable transaction and fresh visibility/seat/terms checks; confirmations not changeable through edit history gates |
| Journey lifecycle | DriverJourney/RiderJourney → lifecycle service → RideLifecycleController/Service → fare updater/settlement | RideShare, RideBooking, RideEvent, Stopover, RideSeat, RideCostCalculation | SOURCE implemented; current waypoint/GPS Flutter TESTs pass; historical37 provider tests not rerun | Geographic mandatory sequence + stable tie breaker; optional route-shaping stops never mandatory; no false physical visit |
| Tracking/navigation/ETA | JourneyLiveMap/JourneyMapDataService/GpsService/PickupEtaWidget → tracking/navigation/ETA APIs → existing progress services | RideLiveStatus, RideNavigationState, BookingPickupEstimate | SOURCE implemented; GPS/refresh fake TESTs pass; DEVICE not performed | Foreground/freshness/session gates, coalesced REST and SignalR; existing algorithm retained |
| Financial settlement/summary | Backend quote/finalization/settlement → authorized financial summary and booking projections → UI displays | RideCostCalculation, RideBooking, RideShare | SOURCE inspected; negative amount aggregate zero; arithmetic/provider complete E2E NOT VERIFIED | Configured fuel price/default efficiency, decimals, routed/shared distance, locked/max caps, fee0, explicit rounding; no algorithm edits |
| Groups/member invitations | RegularGroups/GroupDetails →18 GroupService methods → GroupsController/Services.Groups.GroupService | RideGroup, GroupMembers, GroupInvitation, Notification | SOURCE wired; group service TESTs pass; live membership security NOT VERIFIED | Invite by user ID only; creator/member checks, active group and locks; excluded phone invitations not a missing feature |
| Group routes/schedules/occurrences | Route/schedule/occurrence screens → GroupService → GroupService/DriverRide publication | GroupRoute, GroupRouteStop, GroupSchedule, RideShare | SOURCE wired; API-bound group data and local fixture TESTs; live cross-module NOT VERIFIED | Mon1..Sun64; Pakistan TimeOnly/date→UTC; GroupRidePlan propagates fixed template and occurrence; duplicate same-driver/day offer guard |
| Group visibility | DriverDeparturePreferences/Review → Publish DTO → GroupRideAccessService and matching filters | RideShare, RideGroup, GroupMembers | SOURCE wired; both matching directions inspected; live release/membership races NOT VERIFIED | Public, GroupOnly, GroupFirst30-minute priority from CreatedAt; no client-authoritative visibility |
| Safety/SOS/issues | Journey safety sheets and SafetyCentre → SafetyService → SafetyController/EmergencyService | RideEvent, IssueReport, EmergencyContact, Notification | SOURCE wired; safety service TESTs pass; live SOS duplicate/rollback NOT VERIFIED | SOS UUID/payload frozen for retries; issue submit uncertainty locks retries; truthful no automatic emergency call/SMS/admin investigation |
| Journey sharing | JourneySharingSheet/service → JourneySharingController/RideSharingService → same-origin anonymous HTML viewer | ShareRide, RideShare, RideBooking, RideLiveStatus | SOURCE wired; sharing service TESTs pass; live browser/expiry/revoke NOT VERIFIED | Token hash stored, fragment secret, no-store/no-referrer/CSP, owner-only fresh location, no external viewer assets; loopback link reachability caveat |
| Notifications/messages | Badge/list/chat/inbox → notification/message services → APIs/workers and realtime hints | Notification, RideMessage, RideBooking | SOURCE wired; event delivery/read receipt/provider E2E NOT VERIFIED | Durable notification/worker, own user scope, booking participant scope, ClientMessageId and read cursor; no false message success |
| Ratings/history | Journey rating sheet/activity/history → RatingService/ProfileActivity → rating/activity services | Rating, RideBooking, RideCostCalculation | SOURCE implemented; live rating duplicate/status consistency NOT VERIFIED | CanRate and duplicate check server-side; final/current/locked fare labels must remain distinct |
| Saved places/routes | CRUD forms/list/use route → SavedPlacesService → SavedPlacesController/store | SavedLocation, SavedRoute | SOURCE implemented; persistence/reuse E2E NOT VERIFIED | Owner, text/coordinate/stopover validation, existing route ordering; saved data never rewrites accepted ride |
| Offline infrastructure | OfflineMap/search/routes → API → local MBTiles/FTS5/OSRM/SQL | SQLite files + SQL business data | LIVE SQL and SQLite read checks/OSRM200; API offline; DEVICE not performed | No Internet data service needed for native path; Web engine CDN AUD-09; network to local API still required |
| Lecture80 published ride edit | Backend PUT exists; no frontend edit method/screen/navigation found | RideShare, RideSeat, Stopover, JourneyPreference | SOURCE backend only; reconstruction/contract blocker AUD-03 | All request history blocks; RowVersion and locks remain; use a genuinely limited preserving edit design |
| Lecture81 rider trip edit | Backend PUT exists; no frontend trip edit method/screen/navigation found | RiderTripPlan, JourneyPreference | SOURCE backend only; stale update contract AUD-04 | Active/unexpired and zero request history required; no client revision token |
| Lecture82 individual booking details | GET /api/bookings/{bookingId} exists; list/cancel service only in Flutter | RideBooking, RideRequest, RideSeat, RideCostCalculation | SOURCE backend only; minimal read-only implementation can proceed | Actor must be ride driver or booking rider; outsider404 before fare projection; compose missing fields honestly |

## Safety classes were not replaced by each other

[safety_security_screen.dart:18](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:18>): account security, passwords/recovery and emergency-contact/account settings. [safety_centre_screen.dart:11](<D:/fyp/lib/Screens/Common/safety_centre_screen.dart:11>): incident history/recordkeeping and journey-safety explanation. [profilescreen.dart:730](<D:/fyp/lib/Screens/Common/profilescreen.dart:730>) still creates SafetySecurityScreen. Journey safety shields use RideSafetySheet; home/drawer paths use SafetyCentre. Do not rename one class to the other to resolve navigation.

No duplicate public Dart class declarations were found using declaration-anchored scanning. Comments such as “class mein” were excluded. Eight empty legacy Services/GroupManagement files remain; active GroupsController uses Services/Groups. Four inactive/diagnostic screens have no main import path: gpstestscreen.dart, driverincomingrequests.dart, drivermatchingriders.dart and vehicle_photos_screen.dart. Older driver_navigation_widget/live_participant_map remain separate from the active JourneyLiveMap; do not mount both to create duplicate polling. Conditional session_refresh_lock_web.dart is not an unused native import.

## Screen inventory and lifecycle evidence

This is source token/index evidence, not a claim that every loading/error/disposal path has been runtime exercised. Forms/draft/history displays may intentionally receive parent data.

| File | Screen class | Navigation | Services | Loading | Errors | Disposal | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [account_verification_screen.dart:1](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:1>) | AccountVerificationScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [add_change_phone_screen.dart:1](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:1>) | AddChangePhoneScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [add_edit_emergency_contact_screen.dart:1](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:1>) | AddEditEmergencyContactScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [change_email_screen.dart:1](<D:/fyp/lib/Screens/Common/change_email_screen.dart:1>) | ChangeEmailScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [change_password_screen.dart:1](<D:/fyp/lib/Screens/Common/change_password_screen.dart:1>) | ChangePasswordScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [choosemode.dart:1](<D:/fyp/lib/Screens/Common/choosemode.dart:1>) | ChooseModeScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, mode_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [contact_information_screen.dart:1](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:1>) | ContactInformationScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [conversations_screen.dart:1](<D:/fyp/lib/Screens/Common/conversations_screen.dart:1>) | ConversationsScreen | Reachable import path | shared_realtime_service.dart, api_service.dart, session_service.dart, protected_api_service.dart, ride_message_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [edit_personal_information_screen.dart:1](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:1>) | EditPersonalInformationScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [emergency_contacts_screen.dart:1](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:1>) | EmergencyContactsScreen | Reachable import path | api_service.dart, profile_service.dart, protected_api_service.dart, session_service.dart | Loading token exists | Error path exists | Review actual owned resources | SOURCE only; no live screen walkthrough |
| [forgot_password_screen.dart:1](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:1>) | ForgotPasswordScreen | Reachable import path | api_service.dart, auth_service.dart, session_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [gpstestscreen.dart:1](<D:/fyp/lib/Screens/Common/gpstestscreen.dart:1>) | GpsTestScreen | No main import path | gps_service.dart | Parent/local flow | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [group_details_screen.dart:1](<D:/fyp/lib/Screens/Common/group_details_screen.dart:1>) | GroupDetailsScreen, _EditGroupSheet, _InviteMemberSheet | Reachable import path | api_service.dart, group_service.dart, protected_api_service.dart, session_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [group_occurrences_screen.dart:1](<D:/fyp/lib/Screens/Common/group_occurrences_screen.dart:1>) | GroupOccurrencesScreen | Reachable import path | api_service.dart, group_service.dart, protected_api_service.dart, session_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [group_routes_screen.dart:1](<D:/fyp/lib/Screens/Common/group_routes_screen.dart:1>) | GroupRoutesScreen | Reachable import path | api_service.dart, protected_api_service.dart, session_service.dart, group_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [group_route_form.dart:1](<D:/fyp/lib/Screens/Common/group_route_form.dart:1>) | GroupRouteForm | Reachable import path | group_service.dart, api_service.dart, session_service.dart, protected_api_service.dart, location_service.dart, saved_places_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [group_schedules_screen.dart:1](<D:/fyp/lib/Screens/Common/group_schedules_screen.dart:1>) | GroupSchedulesScreen | Reachable import path | api_service.dart, group_service.dart, protected_api_service.dart, session_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [group_schedule_form.dart:1](<D:/fyp/lib/Screens/Common/group_schedule_form.dart:1>) | GroupScheduleForm | Reachable import path | api_service.dart, group_service.dart, protected_api_service.dart, session_service.dart | Parent/local flow | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [loginscreen.dart:1](<D:/fyp/lib/Screens/Common/loginscreen.dart:1>) | Loginscreen | Reachable import path | api_service.dart, session_service.dart, auth_service.dart, mode_service.dart, protected_api_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [mode_loading_screen.dart:1](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:1>) | ModeLoadingScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, mode_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [notifications_screen.dart:1](<D:/fyp/lib/Screens/Common/notifications_screen.dart:1>) | NotificationsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, notification_service.dart, shared_realtime_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [personalinformationscreen.dart:1](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:1>) | PersonalInformationScreen | Reachable import path | Local/parent-data navigation/display | Parent/local flow | Error path exists | Review actual owned resources | SOURCE only; no live screen walkthrough |
| [profilescreen.dart:1](<D:/fyp/lib/Screens/Common/profilescreen.dart:1>) | ProfileScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [profilesetup.dart:1](<D:/fyp/lib/Screens/Common/profilesetup.dart:1>) | ProfileSetupScreen | Reachable import path | api_service.dart, auth_service.dart, session_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [registrationscreen.dart:1](<D:/fyp/lib/Screens/Common/registrationscreen.dart:1>) | RegistrationAccountScreen | Reachable import path | Local/parent-data navigation/display | Parent/local flow | Parent/local flow | Review actual owned resources | SOURCE only; no live screen walkthrough |
| [regular_groups_screen.dart:1](<D:/fyp/lib/Screens/Common/regular_groups_screen.dart:1>) | RegularGroupsScreen, _CreateGroupSheet | Reachable import path | api_service.dart, group_service.dart, protected_api_service.dart, session_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [ridechat.dart:1](<D:/fyp/lib/Screens/Common/ridechat.dart:1>) | RideChatScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, ride_message_service.dart, shared_realtime_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [safety_centre_screen.dart:1](<D:/fyp/lib/Screens/Common/safety_centre_screen.dart:1>) | SafetyCentreScreen | Reachable import path | api_service.dart, protected_api_service.dart, safety_service.dart, session_service.dart, journey_sharing_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [safety_security_screen.dart:1](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:1>) | SafetySecurityScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [saved_locations_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:1>) | SavedLocationsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, saved_places_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [saved_location_form.dart:1](<D:/fyp/lib/Screens/Common/saved_location_form.dart:1>) | SavedLocationForm | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, location_service.dart, saved_places_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [saved_routes_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:1>) | SavedRoutesScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, saved_places_service.dart, routing_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [saved_route_form.dart:1](<D:/fyp/lib/Screens/Common/saved_route_form.dart:1>) | SavedRouteForm | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, location_service.dart, saved_places_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [setpassword.dart:1](<D:/fyp/lib/Screens/Common/setpassword.dart:1>) | CreatePasswordScreen | Reachable import path | Local/parent-data navigation/display | Parent/local flow | Parent/local flow | Disposal method exists | SOURCE only; no live screen walkthrough |
| [signup.dart:1](<D:/fyp/lib/Screens/Common/signup.dart:1>) | SignUpScreen | Reachable import path | Local/parent-data navigation/display | Parent/local flow | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [splash.dart:1](<D:/fyp/lib/Screens/Common/splash.dart:1>) | Splash | Reachable import path | api_service.dart, session_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [add_edit_vehicle_screen.dart:1](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:1>) | AddEditVehicleScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_vehicle_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driverbookings.dart:1](<D:/fyp/lib/Screens/Driver/driverbookings.dart:1>) | DriverBookingsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, booking_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driverdeparturepreferences.dart:1](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:1>) | DriverDeparturePreferencesScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart, group_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driverhome.dart:1](<D:/fyp/lib/Screens/Driver/driverhome.dart:1>) | DriverHomeScreen | Reachable import path | mode_service.dart, routing_service.dart, location_service.dart, api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driverincomingrequests.dart:1](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:1>) | DriverIncomingRequestsScreen | No main import path | api_service.dart, session_service.dart, protected_api_service.dart, ride_request_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driverjourney.dart:1](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1>) | DriverJourneyScreen | Reachable import path | safety_service.dart, rating_service.dart, api_service.dart, driver_ride_service.dart, session_service.dart, protected_api_service.dart, ride_lifecycle_service.dart, shared_realtime_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driverliveresponses.dart:1](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:1>) | DriverLiveResponsesScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_ride_service.dart, ride_request_service.dart, driver_matching_service.dart, driver_invitation_service.dart, profile_service.dart, shared_realtime_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [drivermatchingriders.dart:1](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:1>) | DriverMatchingRidersScreen | No main import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_matching_service.dart, driver_invitation_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [drivermyrides.dart:1](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:1>) | DriverMyRidesScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_ride_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driverridedetails.dart:1](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:1>) | DriverRideDetailsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_ride_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driverriderequestdetails.dart:1](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:1>) | DriverRequestDetailsScreen | Reachable import path | booking_service.dart, api_service.dart, session_service.dart, protected_api_service.dart, ride_request_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driverridereview.dart:1](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1>) | DriverRideReviewScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_ride_service.dart, ride_request_service.dart, driver_matching_service.dart, ride_lifecycle_service.dart, shared_realtime_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driverroutestopover.dart:1](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:1>) | DriverRouteStopoversScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, routing_service.dart, location_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [drivervehicleseats.dart:1](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:1>) | DriverVehicleSeatsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_vehicle_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driververification.dart:1](<D:/fyp/lib/Screens/Driver/driververification.dart:1>) | DriverVerificationScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_verification_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driver_activity_ratings_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:1>) | DriverActivityRatingsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_activity_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driver_documents_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:1>) | DriverDocumentsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_document_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driver_document_photo_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:1>) | DriverDocumentPhotoScreen, SavedDriverDocumentScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_document_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driver_ride_history_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_ride_history_screen.dart:1>) | DriverRideHistoryScreen | Reachable import path | Local/parent-data navigation/display | Parent/local flow | Parent/local flow | Review actual owned resources | SOURCE only; no live screen walkthrough |
| [driver_verification_status_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:1>) | DriverVerificationStatusScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart, driver_verification_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [driving_preferences_screen.dart:1](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:1>) | DrivingPreferencesScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [edit_driving_preferences_screen.dart:1](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:1>) | EditDrivingPreferencesScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [my_vehicles_screen.dart:1](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:1>) | MyVehiclesScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_vehicle_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [vehicle_details_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:1>) | VehicleDetailsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_vehicle_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [vehicle_documents_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:1>) | VehicleDocumentsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, driver_document_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [vehicle_photos_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_photos_screen.dart:1>) | VehiclePhotosScreen | No main import path | Local/parent-data navigation/display | Parent/local flow | Error path exists | Review actual owned resources | SOURCE only; no live screen walkthrough |
| [riderfindingride.dart:1](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:1>) | RiderFindingRideScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, matching_service.dart, rider_activity_service.dart, routing_service.dart, shared_realtime_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [riderhome.dart:1](<D:/fyp/lib/Screens/Rider/riderhome.dart:1>) | RiderHomeScreen | Reachable import path | mode_service.dart, api_service.dart, session_service.dart, protected_api_service.dart, profile_service.dart, location_service.dart, routing_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [riderinvitationdetails.dart:1](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:1>) | RiderInvitationDetailsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, ride_request_service.dart, booking_service.dart, rider_trip_plan_service.dart, rider_activity_service.dart, shared_realtime_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [riderjourney.dart:1](<D:/fyp/lib/Screens/Rider/riderjourney.dart:1>) | RiderJourneyScreen | Reachable import path | safety_service.dart, rating_service.dart, api_service.dart, session_service.dart, protected_api_service.dart, ride_lifecycle_service.dart, shared_realtime_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [ridermatchingrides.dart:1](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:1>) | RiderMatchingRidesScreen | Reachable import path | rider_trip_plan_service.dart, api_service.dart, session_service.dart, protected_api_service.dart, matching_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [ridermytrips.dart:1](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1>) | RiderMyTripsScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, rider_activity_service.dart, shared_realtime_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [riderrequeststatus.dart:1](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:1>) | RiderRequestStatusScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, ride_request_service.dart, rider_activity_service.dart, shared_realtime_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [ridertripplan.dart:1](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:1>) | RiderTripPlanScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, rider_trip_plan_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |
| [rider_preferences_screen.dart:1](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:1>) | RiderPreferencesScreen | Reachable import path | api_service.dart, session_service.dart, protected_api_service.dart, rider_trip_plan_service.dart | Loading token exists | Error path exists | Disposal method exists | SOURCE only; no live screen walkthrough |

## API integration gaps relevant to the request

The138 route operations still exist. All18 group operations now have service methods and relevant group-screen callers; safety3 and share create/list/revoke3 are now wired. Viewer/read are used by the copied-link browser, not as authenticated Flutter REST calls. Backend-only frontend work relevant here: PUT driver rides, PUT rider trip plans and GET individual booking details. Compatibility-only driver-stop completion is intentionally not called. Legacy smoking-preference and saved-location-detail helpers need not acquire artificial callers. Session list/revoke/logout-all UI is explicitly excluded by this task. No nonexistent endpoint was established in the newly inspected group/safety/share calls; endpoint/payload contracts are traced in report03.

## Git state at audit completion

During the audit, frontend HEAD advanced from 0cadc5385076f16a9044f6d6a06fcf0808de7da9 to ca01da7edc8a496f243f0f784f5143a75644433d and the prior dirty/untracked files became committed/clean. The audit issued no commit/push/reset commands. SHA-256 comparison of1160 pre-existing audited source/config/test/script files found0 content changes, so the source findings/tests still match the checked content. Backend HEAD and dirty/untracked baseline stayed unchanged. The committer/process is not inferred. Latest frontend history:

```text
ca01da7 2026-12-06 21:04:46 +0500 feat: Add report issue and ride safety sheets for user concerns
0cadc53 2026-12-06 08:39:56 +0500 Add comprehensive tests for driver and rider journey functionalities
18fddf8 2026-12-01 22:08:13 +0500 feat: Add recovery code dialog and integrate secure storage
```
