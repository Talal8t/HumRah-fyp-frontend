# HumRah — Backend and database audit

Audit date: 6 December 2026 (Asia/Karachi). Source inspection and current diagnostics are distinguished from historical test records. Audit only: no implementation fixes.

## Scope

273 active production C# files under D:/fyp_Humrah/fyp_Humrah; test snapshots and build/bin/obj are excluded from production counts. 27 controllers, 68 DTO files, 31 model files, 127 service/interface files, five Data files, seven BusinessLogic files, four Infrastructure files, one Authentication file, one middleware, one hub and Program.cs. Target net10.0, EF Core SQL Server 10.0.14, JwtBearer 10.0.0, Microsoft.Data.Sqlite 11.0.0. Existing no-restore build passed with zero warnings/errors; compatibility is evidenced by that build, not inferred from uniform package major versions.

## Module status

| Module | Execution path | Persistence | Finding |
| --- | --- | --- | --- |
| Authentication/session/recovery | AuthController, AuthSessionsController → Signup/Login/JwtToken/AuthSession services | User, EmergencyContact, AuthSession, AuthRefreshToken, PasswordRecovery | Hashing, rotation/reuse handling, account locks, JWT sid checks; session manager UI absent |
| Profile/preferences | ProfileController → ProfileService and preference catalogs | User, EmergencyContact, Preference, UserPreference | Owner-scoped CRUD, email/phone/password/preference validation; core source wired |
| Documents/verification/vehicles | DriverVerification/DriverDocuments/DriverVehicles → registered verification/vehicle/private document services | User, Vehicle, DriverDocument | Private retrieval/owner checks, allowed MIME/file rules, RowVersion/status rules; browser path-upload gap |
| Driver rides/rider plans | DriverRide/RiderTripPlan → services and PlannedStopRouteService | RideShare, Stopover, JourneyPreference, RiderTripPlan | Instant/scheduled validation, departure windows, route commitments, seat requirements; edit UI missing |
| Matching/routing | RideMatching/Routing → RideMatchingService, RouteMatchingService, filters, OSRM | RideShare, RiderTripPlan, route geometry | Route/geographic/preference/eligibility calculations; no frontend-authoritative fare or matching |
| Booking/requests | RideRequest/Booking → RideRequestService, BookingService | RideRequest, RideBooking, RideSeat, RideCostCalculation | Resource locks, transactions and revalidation preserve last-seat/duplicate protection; historical suite failures require targeted confirmation |
| Lifecycle/cost sharing | RideLifecycle/DriverFinancialSummary → lifecycle/cost services | RideBooking, RideShare, Stopover, RideEvent, RideCostCalculation | Mandatory geographic passenger sequence with stable tie-breaker; optional waypoint retirement; unchanged agreed fare and seats |
| Tracking/navigation/ETA | RideTracking/RideNavigation/PickupEta → GPS/navigation/ETA services | RideLiveStatus, RideNavigationState, BookingPickupEstimate | Participant authorization, GPS freshness and route progress; optional driver waypoints do not add dwell; physical-device proof outstanding |
| Realtime/notifications | HumRahHub, RealtimeService, NotificationService, NotificationDeliveryWorker, RideReminderService | Notification, RideEvent | Authorized groups, RealtimeChanged hint then REST; post-commit service hints; reminders/ack paths source present |
| Messaging | RideMessaging → MessageService | RideMessage, Notification, RideBooking | Booking-scoped permissions, UUID ClientMessageId/idempotency, read receipts, conversation list; current UI untested |
| Ratings/activity | RideRatings/ProfileActivity → rating/activity services | Rating, RideBooking, RideShare | Participant/completed status, score/tags and duplicate validation; newest rating sheet wired |
| Saved places | SavedPlaces → ISavedPlacesService implementation | SavedLocation, SavedRoute | Owner scoping, coordinate/text/stopover limits and feature toggle; CRUD/reuse UI exists |
| Groups | GroupsController → Services/Groups (active), not empty Services/GroupManagement files | RideGroup, GroupMembers, GroupInvitation, GroupRoute, GroupRouteStop, GroupSchedule | 18 controller operations cover management/invitations/routes/schedules/publication; no Flutter service/screens |
| Safety/sharing | Safety/JourneySharing → safety/share services | IssueReport, ShareRide, RideEvent, EmergencyContact | Scoped reports/SOS, hash-bound/expiring/revocable sharing and viewer; no Flutter integration or emergency dispatch |
| Offline resources | Tiles/Locations/Routing + static wwwroot maps | MBTiles, SQLite FTS, OSRM files | Tiles anonymous, routing/search authorized; local files present, app APIs currently offline |

All rows are IMPLEMENTED in source with runtime verification incomplete unless a specific test record is cited in report 07. No active controller throws NotImplementedException or contains a TODO/FIXME stub. Eight empty files under Services/GroupManagement are legacy placeholders; the working Groups controller imports Services/Groups instead. Internal calculators/catalogs/cost services/reminder worker are invoked behind APIs, not missing public endpoints. No new endpoints are needed simply to expose those internal helpers.

## Validation, ownership, concurrency and exceptions

Controller DTO annotations and service checks cover basic fields, authenticated sub/user ownership, participants and state transitions. Protected document paths return through authorized services. Booking/lifecycle/vehicle/account flows contain transaction and concurrency coordination; application locks are resource-scoped, not removed by this audit. RowVersion bytes are used for client conflict checks; SQL rowversion lives on RideShare, RideNavigationState (StateVersion), RideCostCalculation and Vehicle. Matching/routing expensive work is separated from relevant write/lock windows where implemented. These are source findings: current concurrent HTTP proof is not available. GlobalExceptionHandler provides API exception handling; do not suppress authorization errors or treat timeouts as definite write failure.

Important evidence: [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [RideRequestService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:1>), [RideLifecycleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:1>), [RemainingRideStops.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RemainingRideStops.cs:1>), [RideNavigationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs:1>), [PickupEtaService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:1>), [AccountWriteLock.cs:1](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/AccountWriteLock.cs:1>), [GlobalExceptionHandler.cs:1](<D:/fyp_Humrah/fyp_Humrah/Middleware/GlobalExceptionHandler.cs:1>), [HumRahHub.cs:1](<D:/fyp_Humrah/fyp_Humrah/Hubs/HumRahHub.cs:1>).

## Startup and security findings

[Program.cs:58](<D:/fyp_Humrah/fyp_Humrah/Program.cs:58>) keeps the isolated Testing guard active. The main/message/vehicle/auth/share schema guard invocations are ALREADY commented at lines 62, 70, 76, 91 and 98. Do not describe their existence as active enforcement. Restore/reconcile guards only in an explicitly authorized future task; no guard, authentication, rate limiting or authorization code was changed here. JWT authentication and authorization middleware remain present (Program.cs:689,693), controllers are mapped at 695 and /hubs/humrah at 699. Anonymous routes are limited to signup/login/refresh/recovery reset, tiles, and secret-based share read/viewer. Feature flags and the restricted Testing configuration must be supplied by the existing setup. Development flags enable saved places/message idempotency/vehicles/auth/share in current configuration. Credentials/signing values are intentionally omitted. CORS is development-origin configured; deployment origin/HTTPS validation remains outstanding.

## Database First and actual schema

Read-only sys metadata verifies 34 application tables in main and test. Main additionally contains dbo.sysdiagrams (35 physical tables total). Application columns: 355 in each; equal counts are not a claim that every definition is identical. Main has 19 check constraints; test has 20. Test-only CK_RiderTripPlan_FlexibilityNonnegative is an actual name difference. Some test constraint definitions are hidden under the restricted principal; null definitions are NOT proof of missing constraints. No disabled check/FK constraint was returned. Main index inventory totals 76 including sysdiagrams; test totals 74. See complete main metadata below for primary/unique/filtered indexes and relationships.

Database First is preserved: generated fyp_HumrahContext/model mappings coexist with customDbContext partial/configuration and optional feature mappings; session/recovery components also use explicit SQL. A table lacking a generated EF model is not automatically unused. Model/request contract fields are catalogued in report 04; every current database column, nullability, key and constraint is below. Main data contents were not sampled. No migration, DDL, upgrade script, INSERT/UPDATE/DELETE or application request that changes business rows was executed. Test identity is not sysadmin or db_owner and HAS_DBACCESS(fyp_Humrah)=0. Main metadata was read using the local integrated account; do not reuse that privileged account for acceptance mutations.

| Table | Columns | Primary key columns | Foreign-key links | Service/mapping references | Usage status |
| --- | --- | --- | --- | --- | --- |
| AuthRefreshToken | 8 | RefreshTokenId | RotatedFromTokenId → AuthRefreshToken.RefreshTokenId; SessionId → AuthRefreshToken.SessionId; SessionId → AuthSession.SessionId | [HumrahIdentityDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/HumrahIdentityDbContext.cs:1>), [AuthSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSchemaGuard.cs:1>), [AuthSessionModels.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:1>), [AuthSessionService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| AuthSession | 8 | SessionId | UserId → User.UserId | [HumrahIdentityDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/HumrahIdentityDbContext.cs:1>), [AuthSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSchemaGuard.cs:1>), [AuthSessionModels.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:1>), [AuthSessionService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| BookingPickupEstimate | 10 | BookingId | BookingId → RideBooking.BookingId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [PickupEtaService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:1>), [RemainingRideStops.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RemainingRideStops.cs:1>), [RideNavigationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| DriverDocument | 9 | DocumentId | UserId → User.UserId; VehicleId → Vehicle.VehicleId; UserId → Vehicle.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [RideLifecycleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:1>), [DriverVehicleService.Management.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs:1>), [VehicleSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/VehicleSchemaGuard.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| EmergencyContact | 7 | ContactId | UserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [HumrahIdentityDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/HumrahIdentityDbContext.cs:1>), [ProfileService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| GroupInvitation | 7 | InvitationId | GroupId → RideGroup.GroupId; ReceiverUserId → User.UserId; SenderUserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [GroupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:1>) | Backend group support; UI absent |
| GroupMembers | 5 | GroupMemberId | GroupId → RideGroup.GroupId; UserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>) | Backend group support; UI absent |
| GroupRoute | 10 | GroupRouteId | GroupId → RideGroup.GroupId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [GroupRideAccessService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs:1>), [GroupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:1>), [DriverRideService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:1>) | Backend group support; UI absent |
| GroupRouteStop | 6 | GroupRouteStopId | GroupRouteId → GroupRoute.GroupRouteId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [GroupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:1>) | Backend group support; UI absent |
| GroupSchedule | 10 | GroupScheduleId | GroupRouteId → GroupRoute.GroupRouteId; GroupId → GroupRoute.GroupId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [GroupRideAccessService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs:1>), [GroupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:1>), [DriverRideService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:1>) | Backend group support; UI absent |
| IssueReport | 10 | ReportId | BookingId → RideBooking.BookingId; RideShareId → RideBooking.RideShareId; ReportedByUserId → User.UserId; RideEventId → RideEvent.EventId; RideShareId → RideEvent.RideShareId; RideShareId → RideShare.RideShareId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [EmergencyService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:1>) | Backend safety support; UI absent |
| JourneyPreference | 7 | JourneyPreferenceId | PreferenceId → Preference.PreferenceId; RiderTripPlanId → RiderTripPlan.TripPlanId; RideShareId → RideShare.RideShareId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [MatchingFilterService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/MatchingFilters/MatchingFilterService.cs:1>), [DriverRideService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:1>), [RiderTripPlanService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| Notification | 16 | NotificationId | BookingId → RideBooking.BookingId; RideShareId → RideBooking.RideShareId; RideEventId → RideEvent.EventId; RideShareId → RideEvent.RideShareId; RideShareId → RideShare.RideShareId; UserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [MessagingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:1>), [NotificationDeliveryWorker.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationDeliveryWorker.cs:1>), [NotificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:1>), [RideReminderService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/RideReminderService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| PasswordRecovery | 6 | RecoveryId | UserId → User.UserId | [HumrahIdentityDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/HumrahIdentityDbContext.cs:1>), [AuthSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSchemaGuard.cs:1>), [AuthSessionModels.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:1>), [AuthSessionService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| Preference | 5 | PreferenceId | CreatedByUserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [MatchingFilterService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/MatchingFilters/MatchingFilterService.cs:1>), [RiderTripPlanService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:1>), [ProfileService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| Rating | 8 | RatingId | BookingId → RideBooking.BookingId; ReviewedUserId → User.UserId; ReviewerUserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [RatingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/RatingService.cs:1>), [ProfileActivityService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| RideBooking | 9 | BookingId | RequestId → RideRequest.RequestId; RideShareId → RideRequest.RideShareId; RiderUserId → RideRequest.RiderUserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [SeatAllocationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/SeatAllocationService.cs:1>), [MessagingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:1>), [RideNotificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/RideNotificationService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| RideCostCalculation | 17 | CostCalculationId | RequestId → RideRequest.RequestId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [RideRequestService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:1>), [CostFinalizationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs:1>), [ICostFinalizationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/ICostFinalizationService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| RideEvent | 7 | EventId | BookingId → RideBooking.BookingId; RideShareId → RideBooking.RideShareId; RideShareId → RideShare.RideShareId; UserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [EmergencyService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:1>), [RideNotificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/RideNotificationService.cs:1>), [PickupEtaService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:1>), [RemainingRideStops.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RemainingRideStops.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| RideGroup | 6 | GroupId | CreatedByUserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [GroupRideAccessService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs:1>), [GroupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:1>), [DriverRideService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:1>) | Backend group support; UI absent |
| RideLiveStatus | 19 | LiveStatusId | BookingId → RideBooking.BookingId; RideShareId → RideBooking.RideShareId; UserId → RideBooking.RiderUserId; RideShareId → RideShare.RideShareId; UserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [PickupEtaService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:1>), [RemainingRideStops.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RemainingRideStops.cs:1>), [RideNavigationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs:1>), [RideTrackingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| RideMessage | 9 | MessageId | BookingId → RideBooking.BookingId; RideShareId → RideBooking.RideShareId; RecipientUserId → User.UserId; SenderUserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [MessageIdempotencyPolicy.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessageIdempotencyPolicy.cs:1>), [MessageSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessageSchemaGuard.cs:1>), [MessagingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| RideNavigationState | 15 | RideShareId | RideShareId → RideShare.RideShareId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [RemainingRideStops.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RemainingRideStops.cs:1>), [RideNavigationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| RideRequest | 18 | RequestId | InitiatedByUserId → User.UserId; RiderUserId → User.UserId; RideShareId → RideShare.RideShareId; TripPlanId → RiderTripPlan.TripPlanId; RiderUserId → RiderTripPlan.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [IRideRequestService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:1>), [RideRequestService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:1>), [RideNotificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/RideNotificationService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| RiderTripPlan | 17 | TripPlanId | UserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [RideRequestService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:1>), [CostEstimationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs:1>), [ICostEstimationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/ICostEstimationService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| RideSeat | 4 | RideSeatId | BookingId → RideBooking.BookingId; RideShareId → RideBooking.RideShareId; RideShareId → RideShare.RideShareId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [SeatAllocationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/SeatAllocationService.cs:1>), [CostEstimationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs:1>), [JourneyFareUpdater.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/JourneyFareUpdater.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| RideShare | 22 | RideShareId | DriverUserId → User.UserId; GroupId → RideGroup.GroupId; GroupScheduleId → GroupSchedule.GroupScheduleId; GroupId → GroupSchedule.GroupId; VehicleId → Vehicle.VehicleId; DriverUserId → Vehicle.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [RideRequestService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:1>), [EmergencyService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:1>), [MessagingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| SavedLocation | 8 | SavedLocationId | UserId → User.UserId | [customDbContext.SavedPlaces.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.SavedPlaces.cs:1>), [SavedPlacesService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| SavedRoute | 12 | SavedRouteId | UserId → User.UserId | [customDbContext.SavedPlaces.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.SavedPlaces.cs:1>), [SavedPlacesService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| ShareRide | 9 | ShareRideId | BookingId → RideBooking.BookingId; RideShareId → RideBooking.RideShareId; RideShareId → RideShare.RideShareId; SharedByUserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [JourneyShareSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/JourneyShareSchemaGuard.cs:1>), [RideSharingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:1>) | Backend safety support; UI absent |
| Stopover | 10 | StopoverId | BookingId → RideBooking.BookingId; RideShareId → RideBooking.RideShareId; RideShareId → RideShare.RideShareId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [PickupEtaService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:1>), [RemainingRideStops.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RemainingRideStops.cs:1>), [RouteMatchingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RouteMatching/RouteMatchingService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| User | 20 | UserId |  | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [customDbContext.SavedPlaces.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.SavedPlaces.cs:1>), [HumrahIdentityDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/HumrahIdentityDbContext.cs:1>), [AuthSessionService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:1>), [SessionHubFilter.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/SessionHubFilter.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| UserPreference | 5 | UserId,PreferenceId | PreferenceId → Preference.PreferenceId; UserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [ProfileService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:1>) | Actively referenced source; row-level use NOT TESTED |
| Vehicle | 16 | VehicleId | UserId → User.UserId | [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>), [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [MatchingFilterService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/MatchingFilters/MatchingFilterService.cs:1>), [DriverRideService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:1>), [RideLifecycleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:1>) | Actively referenced source; row-level use NOT TESTED |

### Check constraints (main, read-only metadata)

| Table | Constraint | Definition | Disabled |
| --- | --- | --- | --- |
| AuthRefreshToken | CK_AuthRefreshToken_Expiry | ([ExpiresAt]>[CreatedAt]) | false |
| AuthRefreshToken | CK_AuthRefreshToken_NotSelf | ([RotatedFromTokenId] IS NULL OR [RotatedFromTokenId]<>[RefreshTokenId]) | false |
| AuthSession | CK_AuthSession_Expiry | ([ExpiresAt]>[CreatedAt]) | false |
| DriverDocument | CK_DriverDocument_DocumentType | ([DocumentType]='VEHICLE_SIDE' OR [DocumentType]='VEHICLE_REAR' OR [DocumentType]='VEHICLE_FRONT' OR [DocumentType]='VEHICLE_REGISTRATION' OR [DocumentType]='LICENSE' OR [DocumentType]='IDENTITY_PHOTO' OR [DocumentType]='CNIC_BACK' OR [DocumentType]='CNIC_FRONT') | false |
| DriverDocument | CK_DriverDocument_VehicleType | ([VehicleId] IS NULL OR [UserId] IS NOT NULL AND [DocumentType] IS NOT NULL AND ([DocumentType]='VEHICLE_SIDE' OR [DocumentType]='VEHICLE_REAR' OR [DocumentType]='VEHICLE_FRONT' OR [DocumentType]='VEHICLE_REGISTRATION')) | false |
| DriverDocument | CK_DriverDocument_VerificationStatus | ([VerificationStatus]='Rejected' OR [VerificationStatus]='Approved' OR [VerificationStatus]='Pending') | false |
| Rating | CK_Rating_ValidSubmission | ([BookingId] IS NOT NULL AND [ReviewerUserId] IS NOT NULL AND [ReviewedUserId] IS NOT NULL AND ([Score]>=(1) AND [Score]<=(5)) AND [ReviewerUserId]<>[ReviewedUserId]) | false |
| RiderTripPlan | CK_RiderTripPlan_TripMode | ([TripMode]='Scheduled' OR [TripMode]='Instant') | false |
| RideShare | CK_RideShare_RideMode | ([RideMode]='Scheduled' OR [RideMode]='Instant') | false |
| SavedLocation | CK_SavedLocation_Coordinates | ([Latitude]>=(-90) AND [Latitude]<=(90) AND ([Longitude]>=(-180) AND [Longitude]<=(180))) | false |
| SavedRoute | CK_SavedRoute_Coordinates | ([OriginLatitude]>=(-90) AND [OriginLatitude]<=(90) AND ([DestinationLatitude]>=(-90) AND [DestinationLatitude]<=(90)) AND ([OriginLongitude]>=(-180) AND [OriginLongitude]<=(180)) AND ([DestinationLongitude]>=(-180) AND [DestinationLongitude]<=(180))) | false |
| SavedRoute | CK_SavedRoute_Stopovers | (isjson([StopoversJson],ARRAY)=(1) AND datalength([StopoversJson])<=(16384)) | false |
| ShareRide | CK_ShareRide_BoundBooking | ([BookingId] IS NULL OR [RideShareId] IS NOT NULL AND [SharedByUserId] IS NOT NULL AND [ShareTokenHash] IS NOT NULL AND [CreatedAt] IS NOT NULL AND [ExpiresAt] IS NOT NULL AND [ExpiresAt]>[CreatedAt]) | false |
| User | CK_User_EmailOrPhone | (nullif(ltrim(rtrim([Email])),N'') IS NOT NULL OR nullif(ltrim(rtrim([PhoneNumber])),N'') IS NOT NULL) | false |
| Vehicle | CK_Vehicle_ActiveDates | ([IsActive]=(1) AND [DeletedAt] IS NULL AND [DeactivatedAt] IS NULL OR [IsActive]=(0) AND [DeactivatedAt] IS NOT NULL AND ([DeletedAt] IS NULL OR [DeletedAt]>=[DeactivatedAt])) | false |
| Vehicle | CK_Vehicle_ModelYear | ([ModelYear]>=(1980) AND [ModelYear]<=(2100)) | false |
| Vehicle | CK_Vehicle_PassengerCapacity | ([PassengerCapacity]>(0)) | false |
| Vehicle | CK_Vehicle_Removal | ([DeletedAt] IS NULL OR [IsActive]=(0)) | false |
| Vehicle | CK_Vehicle_Type | ([VehicleType]='Motorcycle' OR [VehicleType]='Car') | false |

### Indexes and primary/unique keys

| Table | Index | Columns | Primary key | Unique | Filter |
| --- | --- | --- | --- | --- | --- |
| AuthRefreshToken | IX_AuthRefreshToken_Session | SessionId | false | false | — |
| AuthRefreshToken | PK_AuthRefreshToken | RefreshTokenId | true | true | — |
| AuthRefreshToken | UQ_AuthRefreshToken_Hash | TokenHash | false | true | — |
| AuthRefreshToken | UQ_AuthRefreshToken_Id_Session | RefreshTokenId,SessionId | false | true | — |
| AuthRefreshToken | UX_AuthRefreshToken_Rotation | RotatedFromTokenId | false | true | ([RotatedFromTokenId] IS NOT NULL) |
| AuthSession | IX_AuthSession_User | UserId,ExpiresAt | false | false | — |
| AuthSession | PK_AuthSession | SessionId | true | true | — |
| BookingPickupEstimate | PK_BookingPickupEstimate | BookingId | true | true | — |
| DriverDocument | IX_DriverDocument_UserId_Status | UserId,VerificationStatus | false | false | — |
| DriverDocument | IX_DriverDocument_VehicleOwner | VehicleId,UserId | false | false | ([VehicleId] IS NOT NULL) |
| DriverDocument | PK_DriverDocument | DocumentId | true | true | — |
| DriverDocument | UX_DriverDocument_Vehicle_Type_Pending | UserId,DocumentType,VehicleId | false | true | ([UserId] IS NOT NULL AND [DocumentType] IS NOT NULL AND [VerificationStatus]='Pending') |
| EmergencyContact | PK_EmergencyContact | ContactId | true | true | — |
| GroupInvitation | PK_GroupInvitation | InvitationId | true | true | — |
| GroupInvitation | UX_GroupInvitation_Pending | GroupId,ReceiverUserId | false | true | ([GroupId] IS NOT NULL AND [ReceiverUserId] IS NOT NULL AND [InvitationStatus]='Pending') |
| GroupMembers | PK_GroupMembers | GroupMemberId | true | true | — |
| GroupMembers | UX_GroupMembers_Group_User | GroupId,UserId | false | true | ([GroupId] IS NOT NULL AND [UserId] IS NOT NULL) |
| GroupRoute | PK_GroupRoute | GroupRouteId | true | true | — |
| GroupRoute | UQ_GroupRoute_GroupRouteId_GroupId | GroupRouteId,GroupId | false | true | — |
| GroupRouteStop | PK_GroupRouteStop | GroupRouteStopId | true | true | — |
| GroupRouteStop | UX_GroupRouteStop_Route_Order | GroupRouteId,StopOrder | false | true | ([GroupRouteId] IS NOT NULL AND [StopOrder] IS NOT NULL) |
| GroupSchedule | PK_GroupSchedule | GroupScheduleId | true | true | — |
| GroupSchedule | UQ_GroupSchedule_GroupScheduleId_GroupId | GroupScheduleId,GroupId | false | true | — |
| IssueReport | PK_IssueReport | ReportId | true | true | — |
| JourneyPreference | PK_JourneyPreference | JourneyPreferenceId | true | true | — |
| Notification | IX_Notification_DeliveryDue | UserId,AttemptCount,AcknowledgedAt,DeliveryStatus,NextAttemptAt,NotificationId | false | false | — |
| Notification | IX_Notification_User_Inbox | IsRead,UserId,NotificationId | false | false | — |
| Notification | PK_Notification | NotificationId | true | true | — |
| Notification | UX_Notification_User_Dedup | UserId,DedupKey | false | true | ([DedupKey] IS NOT NULL) |
| PasswordRecovery | PK_PasswordRecovery | RecoveryId | true | true | — |
| PasswordRecovery | UQ_PasswordRecovery_Hash | CodeHash | false | true | — |
| PasswordRecovery | UX_PasswordRecovery_ActiveUser | UserId | false | true | ([ConsumedAt] IS NULL AND [RevokedAt] IS NULL) |
| Preference | PK_Preference | PreferenceId | true | true | — |
| Preference | UX_Preference_Code | PreferenceCode | false | true | ([PreferenceCode] IS NOT NULL) |
| Rating | PK_Rating | RatingId | true | true | — |
| Rating | UX_Rating_Booking_Reviewer | BookingId,ReviewerUserId | false | true | — |
| RideBooking | PK_RideBooking | BookingId | true | true | — |
| RideBooking | UQ_RideBooking_BookingId_RideShareId | BookingId,RideShareId | false | true | — |
| RideBooking | UQ_RideBooking_BookingId_RideShareId_RiderUserId | BookingId,RideShareId,RiderUserId | false | true | — |
| RideBooking | UX_RideBooking_Request | RequestId | false | true | ([RequestId] IS NOT NULL) |
| RideCostCalculation | PK_RideCostCalculation | CostCalculationId | true | true | — |
| RideEvent | PK_RideEvent | EventId | true | true | — |
| RideEvent | UQ_RideEvent_EventId_RideShareId | EventId,RideShareId | false | true | — |
| RideGroup | PK_RideGroup | GroupId | true | true | — |
| RideLiveStatus | PK_RideLiveStatus | LiveStatusId | true | true | — |
| RideMessage | IX_RideMessage_Booking_Message | RideShareId,SenderUserId,RecipientUserId,ReadAt,BookingId,MessageId | false | false | — |
| RideMessage | IX_RideMessage_Recipient_Booking_Unread | RideShareId,SenderUserId,ReadAt,RecipientUserId,BookingId,MessageId | false | false | ([ReadAt] IS NULL) |
| RideMessage | PK_RideMessage | MessageId | true | true | — |
| RideMessage | UX_RideMessage_Sender_ClientId | SenderUserId,ClientMessageId | false | true | ([SenderUserId] IS NOT NULL AND [ClientMessageId] IS NOT NULL) |
| RideNavigationState | PK__RideNavi__65B352F42209017F | RideShareId | true | true | — |
| RideRequest | PK_RideRequest | RequestId | true | true | — |
| RideRequest | UQ_RideRequest_RequestId_RideShareId_RiderUserId | RequestId,RideShareId,RiderUserId | false | true | — |
| RideRequest | UX_RideRequest_Active_Ride_Rider | RideShareId,RiderUserId | false | true | ([RideShareId] IS NOT NULL AND [RiderUserId] IS NOT NULL AND ([RequestStatus] IN ('Pending', 'Accepted'))) |
| RiderTripPlan | PK_RiderTripPlan | TripPlanId | true | true | — |
| RiderTripPlan | UQ_RiderTripPlan_TripPlanId_UserId | TripPlanId,UserId | false | true | — |
| RideSeat | PK_RideSeat | RideSeatId | true | true | — |
| RideSeat | UX_RideSeat_Ride_SeatNumber | RideShareId,SeatNumber | false | true | ([RideShareId] IS NOT NULL AND [SeatNumber] IS NOT NULL) |
| RideShare | PK_RideShare | RideShareId | true | true | — |
| SavedLocation | IX_SavedLocation_User | UserId,SavedLocationId | false | false | — |
| SavedLocation | PK_SavedLocation | SavedLocationId | true | true | — |
| SavedRoute | IX_SavedRoute_User | UserId,SavedRouteId | false | false | — |
| SavedRoute | PK_SavedRoute | SavedRouteId | true | true | — |
| ShareRide | IX_ShareRide_Owner | SharedByUserId,RideShareId,ExpiresAt | false | false | — |
| ShareRide | PK_ShareRide | ShareRideId | true | true | — |
| ShareRide | UX_ShareRide_TokenHash | ShareTokenHash | false | true | ([ShareTokenHash] IS NOT NULL) |
| Stopover | PK_Stopover | StopoverId | true | true | — |
| User | PK_User | UserId | true | true | — |
| User | UX_User_NormalizedEmail | NormalizedEmail | false | true | ([NormalizedEmail] IS NOT NULL) |
| User | UX_User_PhoneNumber | PhoneNumber | false | true | ([PhoneNumber] IS NOT NULL) |
| UserPreference | PK_UserPreference | UserId,PreferenceId | true | true | — |
| Vehicle | IX_Vehicle_UserId | UserId | false | false | — |
| Vehicle | PK_Vehicle | VehicleId | true | true | — |
| Vehicle | UQ_Vehicle_VehicleId_UserId | VehicleId,UserId | false | true | — |
| Vehicle | UX_Vehicle_Authority_Registration | RegistrationAuthority,NormalizedRegistrationNumber | false | true | ([RegistrationAuthority] IS NOT NULL AND [RegistrationNumber] IS NOT NULL) |

### Foreign key columns

| Table | Constraint | Column | Reference | Disabled |
| --- | --- | --- | --- | --- |
| AuthRefreshToken | FK_AuthRefreshToken_PreviousSameSession | RotatedFromTokenId | AuthRefreshToken.RefreshTokenId | false |
| AuthRefreshToken | FK_AuthRefreshToken_PreviousSameSession | SessionId | AuthRefreshToken.SessionId | false |
| AuthRefreshToken | FK_AuthRefreshToken_Session | SessionId | AuthSession.SessionId | false |
| AuthSession | FK_AuthSession_User | UserId | User.UserId | false |
| BookingPickupEstimate | FK_BookingPickupEstimate_BookingId_RideBooking | BookingId | RideBooking.BookingId | false |
| DriverDocument | FK_DriverDocument_UserId_User | UserId | User.UserId | false |
| DriverDocument | FK_DriverDocument_VehicleOwner | VehicleId | Vehicle.VehicleId | false |
| DriverDocument | FK_DriverDocument_VehicleOwner | UserId | Vehicle.UserId | false |
| EmergencyContact | FK_EmergencyContact_UserId_User | UserId | User.UserId | false |
| GroupInvitation | FK_GroupInvitation_GroupId_RideGroup | GroupId | RideGroup.GroupId | false |
| GroupInvitation | FK_GroupInvitation_ReceiverUserId_User | ReceiverUserId | User.UserId | false |
| GroupInvitation | FK_GroupInvitation_SenderUserId_User | SenderUserId | User.UserId | false |
| GroupMembers | FK_GroupMembers_GroupId_RideGroup | GroupId | RideGroup.GroupId | false |
| GroupMembers | FK_GroupMembers_UserId_User | UserId | User.UserId | false |
| GroupRoute | FK_GroupRoute_GroupId_RideGroup | GroupId | RideGroup.GroupId | false |
| GroupRouteStop | FK_GroupRouteStop_GroupRouteId_GroupRoute | GroupRouteId | GroupRoute.GroupRouteId | false |
| GroupSchedule | FK_GroupSchedule_GroupRouteId_GroupId_GroupRoute | GroupRouteId | GroupRoute.GroupRouteId | false |
| GroupSchedule | FK_GroupSchedule_GroupRouteId_GroupId_GroupRoute | GroupId | GroupRoute.GroupId | false |
| IssueReport | FK_IssueReport_BookingId_RideShareId_RideBooking | BookingId | RideBooking.BookingId | false |
| IssueReport | FK_IssueReport_BookingId_RideShareId_RideBooking | RideShareId | RideBooking.RideShareId | false |
| IssueReport | FK_IssueReport_ReportedByUserId_User | ReportedByUserId | User.UserId | false |
| IssueReport | FK_IssueReport_RideEventId_RideShareId_RideEvent | RideEventId | RideEvent.EventId | false |
| IssueReport | FK_IssueReport_RideEventId_RideShareId_RideEvent | RideShareId | RideEvent.RideShareId | false |
| IssueReport | FK_IssueReport_RideShareId_RideShare | RideShareId | RideShare.RideShareId | false |
| JourneyPreference | FK_JourneyPreference_PreferenceId_Preference | PreferenceId | Preference.PreferenceId | false |
| JourneyPreference | FK_JourneyPreference_RiderTripPlanId_RiderTripPlan | RiderTripPlanId | RiderTripPlan.TripPlanId | false |
| JourneyPreference | FK_JourneyPreference_RideShareId_RideShare | RideShareId | RideShare.RideShareId | false |
| Notification | FK_Notification_BookingId_RideShareId_RideBooking | BookingId | RideBooking.BookingId | false |
| Notification | FK_Notification_BookingId_RideShareId_RideBooking | RideShareId | RideBooking.RideShareId | false |
| Notification | FK_Notification_RideEventId_RideShareId_RideEvent | RideEventId | RideEvent.EventId | false |
| Notification | FK_Notification_RideEventId_RideShareId_RideEvent | RideShareId | RideEvent.RideShareId | false |
| Notification | FK_Notification_RideShareId_RideShare | RideShareId | RideShare.RideShareId | false |
| Notification | FK_Notification_UserId_User | UserId | User.UserId | false |
| PasswordRecovery | FK_PasswordRecovery_User | UserId | User.UserId | false |
| Preference | FK_Preference_CreatedByUserId_User | CreatedByUserId | User.UserId | false |
| Rating | FK_Rating_BookingId_RideBooking | BookingId | RideBooking.BookingId | false |
| Rating | FK_Rating_ReviewedUserId_User | ReviewedUserId | User.UserId | false |
| Rating | FK_Rating_ReviewerUserId_User | ReviewerUserId | User.UserId | false |
| RideBooking | FK_RideBooking_RequestId_RideShareId_RiderUserId_RideRequest | RequestId | RideRequest.RequestId | false |
| RideBooking | FK_RideBooking_RequestId_RideShareId_RiderUserId_RideRequest | RideShareId | RideRequest.RideShareId | false |
| RideBooking | FK_RideBooking_RequestId_RideShareId_RiderUserId_RideRequest | RiderUserId | RideRequest.RiderUserId | false |
| RideCostCalculation | FK_RideCostCalculation_RequestId_RideRequest | RequestId | RideRequest.RequestId | false |
| RideEvent | FK_RideEvent_BookingId_RideShareId_RideBooking | BookingId | RideBooking.BookingId | false |
| RideEvent | FK_RideEvent_BookingId_RideShareId_RideBooking | RideShareId | RideBooking.RideShareId | false |
| RideEvent | FK_RideEvent_RideShareId_RideShare | RideShareId | RideShare.RideShareId | false |
| RideEvent | FK_RideEvent_UserId_User | UserId | User.UserId | false |
| RideGroup | FK_RideGroup_CreatedByUserId_User | CreatedByUserId | User.UserId | false |
| RideLiveStatus | FK_RideLiveStatus_BookingId_RideShareId_UserId_RideBooking | BookingId | RideBooking.BookingId | false |
| RideLiveStatus | FK_RideLiveStatus_BookingId_RideShareId_UserId_RideBooking | RideShareId | RideBooking.RideShareId | false |
| RideLiveStatus | FK_RideLiveStatus_BookingId_RideShareId_UserId_RideBooking | UserId | RideBooking.RiderUserId | false |
| RideLiveStatus | FK_RideLiveStatus_RideShareId_RideShare | RideShareId | RideShare.RideShareId | false |
| RideLiveStatus | FK_RideLiveStatus_UserId_User | UserId | User.UserId | false |
| RideMessage | FK_RideMessage_BookingId_RideShareId_RideBooking | BookingId | RideBooking.BookingId | false |
| RideMessage | FK_RideMessage_BookingId_RideShareId_RideBooking | RideShareId | RideBooking.RideShareId | false |
| RideMessage | FK_RideMessage_RecipientUserId_User | RecipientUserId | User.UserId | false |
| RideMessage | FK_RideMessage_SenderUserId_User | SenderUserId | User.UserId | false |
| RideNavigationState | FK_RideNavigationState_RideShare | RideShareId | RideShare.RideShareId | false |
| RideRequest | FK_RideRequest_InitiatedByUserId_User | InitiatedByUserId | User.UserId | false |
| RideRequest | FK_RideRequest_RiderUserId_User | RiderUserId | User.UserId | false |
| RideRequest | FK_RideRequest_RideShareId_RideShare | RideShareId | RideShare.RideShareId | false |
| RideRequest | FK_RideRequest_TripPlanId_RiderUserId_RiderTripPlan | TripPlanId | RiderTripPlan.TripPlanId | false |
| RideRequest | FK_RideRequest_TripPlanId_RiderUserId_RiderTripPlan | RiderUserId | RiderTripPlan.UserId | false |
| RiderTripPlan | FK_RiderTripPlan_UserId_User | UserId | User.UserId | false |
| RideSeat | FK_RideSeat_BookingId_RideShareId_RideBooking | BookingId | RideBooking.BookingId | false |
| RideSeat | FK_RideSeat_BookingId_RideShareId_RideBooking | RideShareId | RideBooking.RideShareId | false |
| RideSeat | FK_RideSeat_RideShareId_RideShare | RideShareId | RideShare.RideShareId | false |
| RideShare | FK_RideShare_DriverUserId_User | DriverUserId | User.UserId | false |
| RideShare | FK_RideShare_GroupId_RideGroup | GroupId | RideGroup.GroupId | false |
| RideShare | FK_RideShare_GroupScheduleId_GroupId_GroupSchedule | GroupScheduleId | GroupSchedule.GroupScheduleId | false |
| RideShare | FK_RideShare_GroupScheduleId_GroupId_GroupSchedule | GroupId | GroupSchedule.GroupId | false |
| RideShare | FK_RideShare_VehicleId_DriverUserId_Vehicle | VehicleId | Vehicle.VehicleId | false |
| RideShare | FK_RideShare_VehicleId_DriverUserId_Vehicle | DriverUserId | Vehicle.UserId | false |
| SavedLocation | FK_SavedLocation_User | UserId | User.UserId | false |
| SavedRoute | FK_SavedRoute_User | UserId | User.UserId | false |
| ShareRide | FK_ShareRide_BookingRide | BookingId | RideBooking.BookingId | false |
| ShareRide | FK_ShareRide_BookingRide | RideShareId | RideBooking.RideShareId | false |
| ShareRide | FK_ShareRide_RideShareId_RideShare | RideShareId | RideShare.RideShareId | false |
| ShareRide | FK_ShareRide_SharedByUserId_User | SharedByUserId | User.UserId | false |
| Stopover | FK_Stopover_BookingId_RideShareId_RideBooking | BookingId | RideBooking.BookingId | false |
| Stopover | FK_Stopover_BookingId_RideShareId_RideBooking | RideShareId | RideBooking.RideShareId | false |
| Stopover | FK_Stopover_RideShareId_RideShare | RideShareId | RideShare.RideShareId | false |
| UserPreference | FK_UserPreference_PreferenceId_Preference | PreferenceId | Preference.PreferenceId | false |
| UserPreference | FK_UserPreference_UserId_User | UserId | User.UserId | false |
| Vehicle | FK_Vehicle_UserId_User | UserId | User.UserId | false |

### Complete application column inventory

| Table | Column | SQL type | Max bytes | Precision/scale | Nullable | Identity |
| --- | --- | --- | --- | --- | --- | --- |
| AuthRefreshToken | RefreshTokenId | bigint | 8 | 19/0 | false | true |
| AuthRefreshToken | SessionId | uniqueidentifier | 16 | 0/0 | false | false |
| AuthRefreshToken | TokenHash | binary | 32 | 0/0 | false | false |
| AuthRefreshToken | CreatedAt | datetime2 | 8 | 27/7 | false | false |
| AuthRefreshToken | ExpiresAt | datetime2 | 8 | 27/7 | false | false |
| AuthRefreshToken | ConsumedAt | datetime2 | 8 | 27/7 | true | false |
| AuthRefreshToken | RevokedAt | datetime2 | 8 | 27/7 | true | false |
| AuthRefreshToken | RotatedFromTokenId | bigint | 8 | 19/0 | true | false |
| AuthSession | SessionId | uniqueidentifier | 16 | 0/0 | false | false |
| AuthSession | UserId | int | 4 | 10/0 | false | false |
| AuthSession | CreatedAt | datetime2 | 8 | 27/7 | false | false |
| AuthSession | ExpiresAt | datetime2 | 8 | 27/7 | false | false |
| AuthSession | DeviceLabel | nvarchar | 200 | 0/0 | true | false |
| AuthSession | LastUsedAt | datetime2 | 8 | 27/7 | true | false |
| AuthSession | RevokedAt | datetime2 | 8 | 27/7 | true | false |
| AuthSession | RevocationReason | varchar | 32 | 0/0 | true | false |
| BookingPickupEstimate | BookingId | int | 4 | 10/0 | false | false |
| BookingPickupEstimate | DriverDistanceToPickupKm | decimal | 9 | 10/3 | true | false |
| BookingPickupEstimate | DriverEtaToPickupMinutes | smallint | 2 | 5/0 | true | false |
| BookingPickupEstimate | DriverEstimatedArrivalAt | datetime2 | 8 | 27/7 | true | false |
| BookingPickupEstimate | RiderDistanceToPickupKm | decimal | 9 | 10/3 | true | false |
| BookingPickupEstimate | RiderEtaToPickupMinutes | smallint | 2 | 5/0 | true | false |
| BookingPickupEstimate | EstimateMethod | varchar | 20 | 0/0 | true | false |
| BookingPickupEstimate | DriverLocationCapturedAt | datetime2 | 8 | 27/7 | true | false |
| BookingPickupEstimate | RiderLocationCapturedAt | datetime2 | 8 | 27/7 | true | false |
| BookingPickupEstimate | CalculatedAt | datetime2 | 8 | 27/7 | true | false |
| DriverDocument | DocumentId | int | 4 | 10/0 | false | true |
| DriverDocument | UserId | int | 4 | 10/0 | true | false |
| DriverDocument | DocumentType | varchar | 30 | 0/0 | true | false |
| DriverDocument | DocumentNumber | nvarchar | 200 | 0/0 | true | false |
| DriverDocument | DocumentPath | nvarchar | 1000 | 0/0 | true | false |
| DriverDocument | ExpiryDate | date | 3 | 10/0 | true | false |
| DriverDocument | VerificationStatus | varchar | 20 | 0/0 | true | false |
| DriverDocument | UploadedAt | datetime2 | 8 | 27/7 | true | false |
| DriverDocument | VehicleId | int | 4 | 10/0 | true | false |
| EmergencyContact | ContactId | int | 4 | 10/0 | false | true |
| EmergencyContact | UserId | int | 4 | 10/0 | true | false |
| EmergencyContact | ContactName | nvarchar | 200 | 0/0 | true | false |
| EmergencyContact | PhoneNumber | nvarchar | 60 | 0/0 | true | false |
| EmergencyContact | Relationship | nvarchar | 100 | 0/0 | true | false |
| EmergencyContact | IsPrimary | bit | 1 | 1/0 | true | false |
| EmergencyContact | IsActive | bit | 1 | 1/0 | true | false |
| GroupInvitation | InvitationId | int | 4 | 10/0 | false | true |
| GroupInvitation | GroupId | int | 4 | 10/0 | true | false |
| GroupInvitation | SenderUserId | int | 4 | 10/0 | true | false |
| GroupInvitation | ReceiverUserId | int | 4 | 10/0 | true | false |
| GroupInvitation | InvitationStatus | varchar | 20 | 0/0 | true | false |
| GroupInvitation | SentAt | datetime2 | 8 | 27/7 | true | false |
| GroupInvitation | ExpiresAt | datetime2 | 8 | 27/7 | true | false |
| GroupMembers | GroupMemberId | int | 4 | 10/0 | false | true |
| GroupMembers | GroupId | int | 4 | 10/0 | true | false |
| GroupMembers | UserId | int | 4 | 10/0 | true | false |
| GroupMembers | MembershipStatus | varchar | 20 | 0/0 | true | false |
| GroupMembers | JoinedAt | datetime2 | 8 | 27/7 | true | false |
| GroupRoute | GroupRouteId | int | 4 | 10/0 | false | true |
| GroupRoute | GroupId | int | 4 | 10/0 | true | false |
| GroupRoute | RouteName | nvarchar | 200 | 0/0 | true | false |
| GroupRoute | Origin | nvarchar | 400 | 0/0 | true | false |
| GroupRoute | Destination | nvarchar | 400 | 0/0 | true | false |
| GroupRoute | OriginLatitude | decimal | 5 | 9/6 | true | false |
| GroupRoute | OriginLongitude | decimal | 5 | 9/6 | true | false |
| GroupRoute | DestinationLatitude | decimal | 5 | 9/6 | true | false |
| GroupRoute | DestinationLongitude | decimal | 5 | 9/6 | true | false |
| GroupRoute | IsActive | bit | 1 | 1/0 | true | false |
| GroupRouteStop | GroupRouteStopId | int | 4 | 10/0 | false | true |
| GroupRouteStop | GroupRouteId | int | 4 | 10/0 | true | false |
| GroupRouteStop | StopOrder | int | 4 | 10/0 | true | false |
| GroupRouteStop | LocationName | nvarchar | 400 | 0/0 | true | false |
| GroupRouteStop | Latitude | decimal | 5 | 9/6 | true | false |
| GroupRouteStop | Longitude | decimal | 5 | 9/6 | true | false |
| GroupSchedule | GroupScheduleId | int | 4 | 10/0 | false | true |
| GroupSchedule | GroupRouteId | int | 4 | 10/0 | true | false |
| GroupSchedule | GroupId | int | 4 | 10/0 | true | false |
| GroupSchedule | DaysOfWeekMask | tinyint | 1 | 3/0 | true | false |
| GroupSchedule | DepartureTime | time | 5 | 16/7 | true | false |
| GroupSchedule | WindowStartTime | time | 5 | 16/7 | true | false |
| GroupSchedule | WindowEndTime | time | 5 | 16/7 | true | false |
| GroupSchedule | EffectiveFrom | date | 3 | 10/0 | true | false |
| GroupSchedule | EffectiveUntil | date | 3 | 10/0 | true | false |
| GroupSchedule | IsActive | bit | 1 | 1/0 | true | false |
| IssueReport | ReportId | int | 4 | 10/0 | false | true |
| IssueReport | ReportedByUserId | int | 4 | 10/0 | true | false |
| IssueReport | RideShareId | int | 4 | 10/0 | true | false |
| IssueReport | BookingId | int | 4 | 10/0 | true | false |
| IssueReport | RideEventId | int | 4 | 10/0 | true | false |
| IssueReport | Title | nvarchar | 300 | 0/0 | true | false |
| IssueReport | Description | nvarchar | 4000 | 0/0 | true | false |
| IssueReport | ReportStatus | varchar | 20 | 0/0 | true | false |
| IssueReport | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| IssueReport | ResolvedAt | datetime2 | 8 | 27/7 | true | false |
| JourneyPreference | JourneyPreferenceId | int | 4 | 10/0 | false | true |
| JourneyPreference | PreferenceId | int | 4 | 10/0 | true | false |
| JourneyPreference | RiderTripPlanId | int | 4 | 10/0 | true | false |
| JourneyPreference | RideShareId | int | 4 | 10/0 | true | false |
| JourneyPreference | BooleanValue | bit | 1 | 1/0 | true | false |
| JourneyPreference | NumberValue | int | 4 | 10/0 | true | false |
| JourneyPreference | AllowCompromise | bit | 1 | 1/0 | false | false |
| Notification | NotificationId | int | 4 | 10/0 | false | true |
| Notification | UserId | int | 4 | 10/0 | true | false |
| Notification | Title | nvarchar | 300 | 0/0 | true | false |
| Notification | Message | nvarchar | 2000 | 0/0 | true | false |
| Notification | NotificationType | varchar | 50 | 0/0 | true | false |
| Notification | RideShareId | int | 4 | 10/0 | true | false |
| Notification | BookingId | int | 4 | 10/0 | true | false |
| Notification | RideEventId | int | 4 | 10/0 | true | false |
| Notification | DedupKey | nvarchar | 320 | 0/0 | true | false |
| Notification | IsRead | bit | 1 | 1/0 | true | false |
| Notification | DeliveryStatus | varchar | 20 | 0/0 | true | false |
| Notification | AttemptCount | int | 4 | 10/0 | true | false |
| Notification | LastAttemptAt | datetime2 | 8 | 27/7 | true | false |
| Notification | NextAttemptAt | datetime2 | 8 | 27/7 | true | false |
| Notification | AcknowledgedAt | datetime2 | 8 | 27/7 | true | false |
| Notification | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| PasswordRecovery | RecoveryId | bigint | 8 | 19/0 | false | true |
| PasswordRecovery | UserId | int | 4 | 10/0 | false | false |
| PasswordRecovery | CodeHash | binary | 32 | 0/0 | false | false |
| PasswordRecovery | CreatedAt | datetime2 | 8 | 27/7 | false | false |
| PasswordRecovery | ConsumedAt | datetime2 | 8 | 27/7 | true | false |
| PasswordRecovery | RevokedAt | datetime2 | 8 | 27/7 | true | false |
| Preference | PreferenceId | int | 4 | 10/0 | false | true |
| Preference | PreferenceCode | varchar | 60 | 0/0 | true | false |
| Preference | PreferenceName | nvarchar | 200 | 0/0 | true | false |
| Preference | ValueType | varchar | 10 | 0/0 | true | false |
| Preference | CreatedByUserId | int | 4 | 10/0 | true | false |
| Rating | RatingId | int | 4 | 10/0 | false | true |
| Rating | BookingId | int | 4 | 10/0 | true | false |
| Rating | ReviewerUserId | int | 4 | 10/0 | true | false |
| Rating | ReviewedUserId | int | 4 | 10/0 | true | false |
| Rating | Score | int | 4 | 10/0 | true | false |
| Rating | ReviewText | nvarchar | 2000 | 0/0 | true | false |
| Rating | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| Rating | FeedbackTagsJson | nvarchar | 800 | 0/0 | true | false |
| RideBooking | BookingId | int | 4 | 10/0 | false | true |
| RideBooking | RequestId | int | 4 | 10/0 | true | false |
| RideBooking | RideShareId | int | 4 | 10/0 | true | false |
| RideBooking | RiderUserId | int | 4 | 10/0 | true | false |
| RideBooking | BookingStatus | varchar | 20 | 0/0 | true | false |
| RideBooking | ConfirmedAt | datetime2 | 8 | 27/7 | true | false |
| RideBooking | ScheduledPickupAt | datetime2 | 8 | 27/7 | true | false |
| RideBooking | PickupTime | datetime2 | 8 | 27/7 | true | false |
| RideBooking | DropoffTime | datetime2 | 8 | 27/7 | true | false |
| RideCostCalculation | CostCalculationId | int | 4 | 10/0 | false | true |
| RideCostCalculation | RequestId | int | 4 | 10/0 | true | false |
| RideCostCalculation | CalculationStatus | varchar | 20 | 0/0 | true | false |
| RideCostCalculation | JourneyCostSnapshot | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | EstimatedAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | LockedAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | MaximumAcceptedAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | CurrentAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | FinalAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | SharedDistanceKm | decimal | 9 | 10/3 | true | false |
| RideCostCalculation | EligibleDetourAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | PlatformFeeAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | CapAdjustmentAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | SegmentBreakdownJson | nvarchar | -1 | 0/0 | true | false |
| RideCostCalculation | LastCalculatedAt | datetime2 | 8 | 27/7 | true | false |
| RideCostCalculation | FinalizedAt | datetime2 | 8 | 27/7 | true | false |
| RideCostCalculation | RowVersion | timestamp | 8 | 0/0 | false | false |
| RideEvent | EventId | int | 4 | 10/0 | false | true |
| RideEvent | RideShareId | int | 4 | 10/0 | true | false |
| RideEvent | BookingId | int | 4 | 10/0 | true | false |
| RideEvent | UserId | int | 4 | 10/0 | true | false |
| RideEvent | EventType | varchar | 50 | 0/0 | true | false |
| RideEvent | EventDataJson | nvarchar | -1 | 0/0 | true | false |
| RideEvent | OccurredAt | datetime2 | 8 | 27/7 | true | false |
| RideGroup | GroupId | int | 4 | 10/0 | false | true |
| RideGroup | CreatedByUserId | int | 4 | 10/0 | true | false |
| RideGroup | GroupName | nvarchar | 200 | 0/0 | true | false |
| RideGroup | Description | nvarchar | 1000 | 0/0 | true | false |
| RideGroup | IsActive | bit | 1 | 1/0 | true | false |
| RideGroup | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | LiveStatusId | int | 4 | 10/0 | false | true |
| RideLiveStatus | RideShareId | int | 4 | 10/0 | true | false |
| RideLiveStatus | UserId | int | 4 | 10/0 | true | false |
| RideLiveStatus | BookingId | int | 4 | 10/0 | true | false |
| RideLiveStatus | ParticipantRole | varchar | 10 | 0/0 | true | false |
| RideLiveStatus | TravelStatus | varchar | 30 | 0/0 | true | false |
| RideLiveStatus | Latitude | decimal | 5 | 9/6 | true | false |
| RideLiveStatus | Longitude | decimal | 5 | 9/6 | true | false |
| RideLiveStatus | LocationAccuracyMeters | decimal | 5 | 8/2 | true | false |
| RideLiveStatus | HeadingDegrees | smallint | 2 | 5/0 | true | false |
| RideLiveStatus | SpeedKmh | decimal | 5 | 6/2 | true | false |
| RideLiveStatus | RouteProgressKm | decimal | 9 | 10/3 | true | false |
| RideLiveStatus | ExpectedReadyAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | LocationSharingEnabled | bit | 1 | 1/0 | true | false |
| RideLiveStatus | LocationCapturedAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | LocationReceivedAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | StatusChangedAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | LastUpdatedAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | TrackingEndedAt | datetime2 | 8 | 27/7 | true | false |
| RideMessage | MessageId | int | 4 | 10/0 | false | true |
| RideMessage | BookingId | int | 4 | 10/0 | true | false |
| RideMessage | RideShareId | int | 4 | 10/0 | true | false |
| RideMessage | SenderUserId | int | 4 | 10/0 | true | false |
| RideMessage | RecipientUserId | int | 4 | 10/0 | true | false |
| RideMessage | MessageText | nvarchar | 4000 | 0/0 | true | false |
| RideMessage | SentAt | datetime2 | 8 | 27/7 | true | false |
| RideMessage | ReadAt | datetime2 | 8 | 27/7 | true | false |
| RideMessage | ClientMessageId | uniqueidentifier | 16 | 0/0 | true | false |
| RideNavigationState | RideShareId | int | 4 | 10/0 | false | false |
| RideNavigationState | RouteId | uniqueidentifier | 16 | 0/0 | true | false |
| RideNavigationState | RideVersion | binary | 8 | 0/0 | true | false |
| RideNavigationState | RouteJson | nvarchar | -1 | 0/0 | true | false |
| RideNavigationState | Status | varchar | 32 | 0/0 | false | false |
| RideNavigationState | GeometryProgressMeters | float | 8 | 53/0 | false | false |
| RideNavigationState | GeometryLengthMeters | float | 8 | 53/0 | false | false |
| RideNavigationState | DistanceFromRouteMeters | float | 8 | 53/0 | true | false |
| RideNavigationState | ConsecutiveOffRoute | int | 4 | 10/0 | false | false |
| RideNavigationState | LastProcessedCapturedAt | datetime2 | 8 | 27/7 | true | false |
| RideNavigationState | LastOnRouteCapturedAt | datetime2 | 8 | 27/7 | true | false |
| RideNavigationState | LastOffRouteCapturedAt | datetime2 | 8 | 27/7 | true | false |
| RideNavigationState | LastAttemptAt | datetime2 | 8 | 27/7 | true | false |
| RideNavigationState | CalculatedAt | datetime2 | 8 | 27/7 | true | false |
| RideNavigationState | StateVersion | timestamp | 8 | 0/0 | false | false |
| RideRequest | RequestId | int | 4 | 10/0 | false | true |
| RideRequest | RideShareId | int | 4 | 10/0 | true | false |
| RideRequest | RiderUserId | int | 4 | 10/0 | true | false |
| RideRequest | InitiatedByUserId | int | 4 | 10/0 | true | false |
| RideRequest | TripPlanId | int | 4 | 10/0 | true | false |
| RideRequest | PickupLocation | nvarchar | 400 | 0/0 | true | false |
| RideRequest | DropoffLocation | nvarchar | 400 | 0/0 | true | false |
| RideRequest | PickupLatitude | decimal | 5 | 9/6 | true | false |
| RideRequest | PickupLongitude | decimal | 5 | 9/6 | true | false |
| RideRequest | DropoffLatitude | decimal | 5 | 9/6 | true | false |
| RideRequest | DropoffLongitude | decimal | 5 | 9/6 | true | false |
| RideRequest | PickupRouteKm | decimal | 9 | 10/3 | true | false |
| RideRequest | DropoffRouteKm | decimal | 9 | 10/3 | true | false |
| RideRequest | RequestedSeats | int | 4 | 10/0 | true | false |
| RideRequest | LuggageBags | smallint | 2 | 5/0 | true | false |
| RideRequest | PreferenceAgreementJson | nvarchar | -1 | 0/0 | true | false |
| RideRequest | RequestStatus | varchar | 20 | 0/0 | true | false |
| RideRequest | RequestedAt | datetime2 | 8 | 27/7 | true | false |
| RiderTripPlan | TripPlanId | int | 4 | 10/0 | false | true |
| RiderTripPlan | UserId | int | 4 | 10/0 | true | false |
| RiderTripPlan | Origin | nvarchar | 400 | 0/0 | true | false |
| RiderTripPlan | Destination | nvarchar | 400 | 0/0 | true | false |
| RiderTripPlan | OriginLatitude | decimal | 5 | 9/6 | true | false |
| RiderTripPlan | OriginLongitude | decimal | 5 | 9/6 | true | false |
| RiderTripPlan | DestinationLatitude | decimal | 5 | 9/6 | true | false |
| RiderTripPlan | DestinationLongitude | decimal | 5 | 9/6 | true | false |
| RiderTripPlan | DepartureWindowStart | datetime2 | 8 | 27/7 | true | false |
| RiderTripPlan | DepartureWindowEnd | datetime2 | 8 | 27/7 | true | false |
| RiderTripPlan | ExpiresAt | datetime2 | 8 | 27/7 | true | false |
| RiderTripPlan | RequiredSeats | int | 4 | 10/0 | true | false |
| RiderTripPlan | LuggageBags | smallint | 2 | 5/0 | true | false |
| RiderTripPlan | PlanStatus | varchar | 20 | 0/0 | true | false |
| RiderTripPlan | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| RiderTripPlan | TripMode | varchar | 10 | 0/0 | false | false |
| RiderTripPlan | RiderLocationFlexibilityMeters | float | 8 | 53/0 | true | false |
| RideSeat | RideSeatId | int | 4 | 10/0 | false | true |
| RideSeat | RideShareId | int | 4 | 10/0 | true | false |
| RideSeat | SeatNumber | int | 4 | 10/0 | true | false |
| RideSeat | BookingId | int | 4 | 10/0 | true | false |
| RideShare | RideShareId | int | 4 | 10/0 | false | true |
| RideShare | DriverUserId | int | 4 | 10/0 | true | false |
| RideShare | VehicleId | int | 4 | 10/0 | true | false |
| RideShare | GroupId | int | 4 | 10/0 | true | false |
| RideShare | GroupScheduleId | int | 4 | 10/0 | true | false |
| RideShare | Visibility | varchar | 20 | 0/0 | true | false |
| RideShare | Origin | nvarchar | 400 | 0/0 | true | false |
| RideShare | Destination | nvarchar | 400 | 0/0 | true | false |
| RideShare | OriginLatitude | decimal | 5 | 9/6 | true | false |
| RideShare | OriginLongitude | decimal | 5 | 9/6 | true | false |
| RideShare | DestinationLatitude | decimal | 5 | 9/6 | true | false |
| RideShare | DestinationLongitude | decimal | 5 | 9/6 | true | false |
| RideShare | RouteDistanceKm | decimal | 9 | 10/3 | true | false |
| RideShare | RouteGeometryJson | nvarchar | -1 | 0/0 | true | false |
| RideShare | DepartureTime | datetime2 | 8 | 27/7 | true | false |
| RideShare | JourneyCost | decimal | 9 | 12/2 | true | false |
| RideShare | RideStatus | varchar | 20 | 0/0 | true | false |
| RideShare | RowVersion | timestamp | 8 | 0/0 | false | false |
| RideShare | LuggageCapacity | smallint | 2 | 5/0 | true | false |
| RideShare | DetourToleranceKm | decimal | 5 | 6/2 | true | false |
| RideShare | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| RideShare | RideMode | varchar | 10 | 0/0 | false | false |
| SavedLocation | SavedLocationId | int | 4 | 10/0 | false | true |
| SavedLocation | UserId | int | 4 | 10/0 | false | false |
| SavedLocation | Label | nvarchar | 200 | 0/0 | false | false |
| SavedLocation | Address | nvarchar | 600 | 0/0 | false | false |
| SavedLocation | Latitude | decimal | 5 | 9/6 | false | false |
| SavedLocation | Longitude | decimal | 5 | 9/6 | false | false |
| SavedLocation | CreatedAt | datetime2 | 8 | 27/7 | false | false |
| SavedLocation | UpdatedAt | datetime2 | 8 | 27/7 | true | false |
| SavedRoute | SavedRouteId | int | 4 | 10/0 | false | true |
| SavedRoute | UserId | int | 4 | 10/0 | false | false |
| SavedRoute | RouteName | nvarchar | 200 | 0/0 | false | false |
| SavedRoute | Origin | nvarchar | 400 | 0/0 | false | false |
| SavedRoute | Destination | nvarchar | 400 | 0/0 | false | false |
| SavedRoute | OriginLatitude | decimal | 5 | 9/6 | false | false |
| SavedRoute | OriginLongitude | decimal | 5 | 9/6 | false | false |
| SavedRoute | DestinationLatitude | decimal | 5 | 9/6 | false | false |
| SavedRoute | DestinationLongitude | decimal | 5 | 9/6 | false | false |
| SavedRoute | StopoversJson | nvarchar | -1 | 0/0 | false | false |
| SavedRoute | CreatedAt | datetime2 | 8 | 27/7 | false | false |
| SavedRoute | UpdatedAt | datetime2 | 8 | 27/7 | true | false |
| ShareRide | ShareRideId | int | 4 | 10/0 | false | true |
| ShareRide | RideShareId | int | 4 | 10/0 | true | false |
| ShareRide | SharedByUserId | int | 4 | 10/0 | true | false |
| ShareRide | ShareTokenHash | binary | 32 | 0/0 | true | false |
| ShareRide | ExpiresAt | datetime2 | 8 | 27/7 | true | false |
| ShareRide | RevokedAt | datetime2 | 8 | 27/7 | true | false |
| ShareRide | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| ShareRide | BookingId | int | 4 | 10/0 | true | false |
| ShareRide | IncludeOwnLocation | bit | 1 | 1/0 | false | false |
| Stopover | StopoverId | int | 4 | 10/0 | false | true |
| Stopover | RideShareId | int | 4 | 10/0 | true | false |
| Stopover | BookingId | int | 4 | 10/0 | true | false |
| Stopover | LocationName | nvarchar | 400 | 0/0 | true | false |
| Stopover | Latitude | decimal | 5 | 9/6 | true | false |
| Stopover | Longitude | decimal | 5 | 9/6 | true | false |
| Stopover | StopOrder | int | 4 | 10/0 | true | false |
| Stopover | RouteKm | decimal | 9 | 10/3 | true | false |
| Stopover | StopType | varchar | 20 | 0/0 | true | false |
| Stopover | EstimatedArrivalTime | datetime2 | 8 | 27/7 | true | false |
| User | UserId | int | 4 | 10/0 | false | true |
| User | FullName | nvarchar | 200 | 0/0 | true | false |
| User | UserName | nvarchar | 512 | 0/0 | true | false |
| User | Email | nvarchar | 512 | 0/0 | true | false |
| User | PasswordHash | nvarchar | 1024 | 0/0 | true | false |
| User | PhoneNumber | nvarchar | 60 | 0/0 | true | false |
| User | ProfileImageUrl | nvarchar | 1000 | 0/0 | true | false |
| User | CurrentMode | varchar | 10 | 0/0 | true | false |
| User | DriverVerified | bit | 1 | 1/0 | true | false |
| User | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| User | NormalizedEmail | nvarchar | 512 | 0/0 | true | false |
| User | NormalizedUserName | nvarchar | 512 | 0/0 | true | false |
| User | EmailConfirmed | bit | 1 | 1/0 | false | false |
| User | PhoneNumberConfirmed | bit | 1 | 1/0 | false | false |
| User | SecurityStamp | nvarchar | -1 | 0/0 | true | false |
| User | ConcurrencyStamp | nvarchar | -1 | 0/0 | true | false |
| User | LockoutEnabled | bit | 1 | 1/0 | false | false |
| User | LockoutEnd | datetimeoffset | 10 | 34/7 | true | false |
| User | AccessFailedCount | int | 4 | 10/0 | false | false |
| User | Gender | nvarchar | 40 | 0/0 | true | false |
| UserPreference | UserId | int | 4 | 10/0 | false | false |
| UserPreference | PreferenceId | int | 4 | 10/0 | false | false |
| UserPreference | BooleanValue | bit | 1 | 1/0 | true | false |
| UserPreference | NumberValue | int | 4 | 10/0 | true | false |
| UserPreference | AllowCompromise | bit | 1 | 1/0 | false | false |
| Vehicle | VehicleId | int | 4 | 10/0 | false | true |
| Vehicle | UserId | int | 4 | 10/0 | true | false |
| Vehicle | Make | nvarchar | 100 | 0/0 | true | false |
| Vehicle | Model | nvarchar | 100 | 0/0 | true | false |
| Vehicle | ModelYear | smallint | 2 | 5/0 | true | false |
| Vehicle | Color | nvarchar | 60 | 0/0 | true | false |
| Vehicle | RegistrationNumber | nvarchar | 60 | 0/0 | true | false |
| Vehicle | PassengerCapacity | int | 4 | 10/0 | true | false |
| Vehicle | IsVerified | bit | 1 | 1/0 | true | false |
| Vehicle | RegistrationAuthority | nvarchar | 80 | 0/0 | true | false |
| Vehicle | NormalizedRegistrationNumber | nvarchar | 60 | 0/0 | true | false |
| Vehicle | VehicleType | varchar | 10 | 0/0 | true | false |
| Vehicle | IsActive | bit | 1 | 1/0 | false | false |
| Vehicle | DeactivatedAt | datetime2 | 8 | 27/7 | true | false |
| Vehicle | DeletedAt | datetime2 | 8 | 27/7 | true | false |
| Vehicle | RowVersion | timestamp | 8 | 0/0 | false | false |

## Production file inventory

| File | Area | Declarations | Source evidence | Status |
| --- | --- | --- | --- | --- |
| [SignalRUserIdProvider.cs:1](<D:/fyp_Humrah/fyp_Humrah/Authentication/SignalRUserIdProvider.cs:1>) | Authentication | SignalRUserIdProvider | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [SignupBusinessLogic.cs:1](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Authentication/SignupBusinessLogic.cs:1>) | BusinessLogic | SignupBusinessLogic | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [DistanceCalculator.cs:1](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Geospatial/DistanceCalculator.cs:1>) | BusinessLogic | DistanceCalculator | validation | IMPLEMENTED; runtime coverage varies |
| [NavigationProgressCalculator.cs:1](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Matching/NavigationProgressCalculator.cs:1>) | BusinessLogic | NavigationProjection, NavigationProgressCalculator | validation | IMPLEMENTED; runtime coverage varies |
| [PointToRouteCalculator.cs:1](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Matching/PointToRouteCalculator.cs:1>) | BusinessLogic | PointToRouteCalculator | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [PreferenceCompatibilityCalculator.cs:1](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Matching/PreferenceCompatibilityCalculator.cs:1>) | BusinessLogic | PreferenceCompatibilityCalculator | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RoutePath.cs:1](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Matching/RoutePath.cs:1>) | BusinessLogic | RoutePath | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [VisualGuidanceCalculator.cs:1](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Matching/VisualGuidanceCalculator.cs:1>) | BusinessLogic | VisualGuidanceCalculator, StepPosition, RouteLayout, nahi | validation | IMPLEMENTED; runtime coverage varies |
| [AuthController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:1>) | Controllers | AuthController | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [AuthSessionsController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:1>) | Controllers | AuthSessionsController | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [BookingController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:1>) | Controllers | BookingController | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [DriverDocumentsController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:1>) | Controllers | DriverDocumentsController | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [DriverFinancialSummaryController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverFinancialSummaryController.cs:1>) | Controllers | DriverFinancialSummaryController | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [DriverRideController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:1>) | Controllers | DriverRideController | concurrency; identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [DriverVehiclesController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:1>) | Controllers | DriverVehiclesController, create | concurrency; identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [DriverVerificationController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs:1>) | Controllers | DriverVerificationController | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [GroupsController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:1>) | Controllers | GroupsController | concurrency; identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [JourneySharingController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:1>) | Controllers | JourneySharingController | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [LocationsController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs:1>) | Controllers | LocationsController | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [NotificationController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:1>) | Controllers | NotificationController | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [PickupEtaController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:1>) | Controllers | PickupEtaController | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [ProfileActivityController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileActivityController.cs:1>) | Controllers | ProfileActivityController | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [ProfileController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:1>) | Controllers | ProfileController | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [RideLifecycleController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:1>) | Controllers | RideLifecycleController | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideMatchingController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:1>) | Controllers | RideMatchingController | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideMessagingController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:1>) | Controllers | RideMessagingController | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideNavigationController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideNavigationController.cs:1>) | Controllers | RideNavigationController | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideRatingsController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:1>) | Controllers | RideRatingsController | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [RideRequestController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:1>) | Controllers | RideRequestController | concurrency; identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [RiderTripPlanController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:1>) | Controllers | RiderTripPlanController | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideTrackingController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:1>) | Controllers | RideTrackingController | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RoutingController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs:1>) | Controllers | RoutingController | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [SafetyController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:1>) | Controllers | SafetyController | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [SavedPlacesController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:1>) | Controllers | SavedPlacesController | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [TilesController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/TilesController.cs:1>) | Controllers | TilesController | validation | IMPLEMENTED; runtime coverage varies |
| [customDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs:1>) | Data | customDbContext | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [customDbContext.SavedPlaces.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.SavedPlaces.cs:1>) | Data | customDbContext | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [HumrahIdentityDbContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/HumrahIdentityDbContext.cs:1>) | Data | HumrahIdentityDbContext | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [SignupEmergencyContact.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/IdentityEntities/SignupEmergencyContact.cs:1>) | Data | SignupEmergencyContact | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [MessageModelCacheKeyFactory.cs:1](<D:/fyp_Humrah/fyp_Humrah/Data/MessageModelCacheKeyFactory.cs:1>) | Data | MessageModelCacheKeyFactory | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [EmergencyContactRequestDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/EmergencyContactRequestDto.cs:1>) | DTOs | EmergencyContactRequestDto | validation | IMPLEMENTED; runtime coverage varies |
| [LoginRequestDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/LoginRequestDto.cs:1>) | DTOs | LoginRequestDto | validation | IMPLEMENTED; runtime coverage varies |
| [SignupRequestDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/SignupRequestDto.cs:1>) | DTOs | SignupRequestDto | validation | IMPLEMENTED; runtime coverage varies |
| [AcceptBookingDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Booking/AcceptBookingDto.cs:1>) | DTOs | AcceptBookingDto | concurrency; validation | IMPLEMENTED; runtime coverage varies |
| [BookingResponseDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Booking/BookingResponseDto.cs:1>) | DTOs | BookingResponseDto | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [CostAllocationDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostAllocationDto.cs:1>) | DTOs | PassengerCostInputDto, CostSegmentDto, PassengerCostDto, CostAllocationResultDto | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [CostSharingOptions.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostSharingOptions.cs:1>) | DTOs | CostSharingOptions | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [DriverFinancialSummaryDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/DriverFinancialSummaryDto.cs:1>) | DTOs | DriverFinancialSummaryDto, DriverPassengerContributionDto | concurrency | IMPLEMENTED; runtime coverage varies |
| [FareQuoteDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/FareQuoteDto.cs:1>) | DTOs | FareQuoteDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [JourneyCostEstimateDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/JourneyCostEstimateDto.cs:1>) | DTOs | JourneyCostEstimateDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [DriverDocumentDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverDocuments/DriverDocumentDto.cs:1>) | DTOs | DriverDocumentDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [DriverRideResponseDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/DriverRideResponseDto.cs:1>) | DTOs | DriverRideResponseDto, RideStopoverResponseDto | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [PublishRideRequestDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/PublishRideRequestDto.cs:1>) | DTOs | PublishRideRequestDto, DriverStopoverDto, RidePreferenceInputDto | validation | IMPLEMENTED; runtime coverage varies |
| [DriverVerificationRequestDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverVerification/DriverVerificationRequestDto.cs:1>) | DTOs | DriverVerificationRequestDto | validation | IMPLEMENTED; runtime coverage varies |
| [DriverVerificationStatusDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverVerification/DriverVerificationStatusDto.cs:1>) | DTOs | DriverVerificationStatusDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [GroupDtos.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:1>) | DTOs | CreateGroupDto, GroupDto, GroupInviteDto, GroupInvitationDto, GroupStopDto, CreateGroupRouteDto, GroupRouteDto, CreateGroupScheduleDto, GroupScheduleDto, GroupOccurrenceDto, GroupOccurrenceRideDto | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [LocationDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Locations/LocationDto.cs:1>) | DTOs | LocationDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [MatchingOptions.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/MatchingOptions.cs:1>) | DTOs | MatchingOptions | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [MatchScoreCalculator.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/MatchScoreCalculator.cs:1>) | DTOs | MatchScoreCalculator | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RideMatchDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/RideMatchDto.cs:1>) | DTOs | RideMatchDto, RideMatchingResponseDto | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RouteProjectionDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/RouteProjectionDto.cs:1>) | DTOs | RouteProjectionDto, OrderedRouteMatchDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [MessageIdempotencyOptions.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/MessageIdempotencyOptions.cs:1>) | DTOs | MessageIdempotencyOptions | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RideMessageDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/RideMessageDto.cs:1>) | DTOs | SendRideMessageDto, MarkMessagesReadDto, RideMessageDto, RideMessagePageDto, ConversationDto, ConversationPageDto | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [NotificationDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Notifications/NotificationDto.cs:1>) | DTOs | NotificationDto, NotificationPageDto, CreateNotificationDto | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [NotificationOptions.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Notifications/NotificationOptions.cs:1>) | DTOs | NotificationOptions | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [AddEmergencyContactDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/AddEmergencyContactDto.cs:1>) | DTOs | AddEmergencyContactDto | validation | IMPLEMENTED; runtime coverage varies |
| [AddEmergencyContactResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/AddEmergencyContactResult.cs:1>) | DTOs | AddEmergencyContactResult | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [ChangePasswordDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/ChangePasswordDto.cs:1>) | DTOs | ChangePasswordDto | validation | IMPLEMENTED; runtime coverage varies |
| [DriverEligibilityDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/DriverEligibilityDto.cs:1>) | DTOs | DriverEligibilityDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [DriverPreferenceDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/DriverPreferenceDto.cs:1>) | DTOs | DriverPreferenceDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [EmergencyContactDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/EmergencyContactDto.cs:1>) | DTOs | EmergencyContactDto | validation | IMPLEMENTED; runtime coverage varies |
| [MyProfileDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/MyProfileDto.cs:1>) | DTOs | MyProfileDto | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [PakistaniEmergencyPhoneAttribute.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/PakistaniEmergencyPhoneAttribute.cs:1>) | DTOs | PakistaniEmergencyPhoneAttribute | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [ProfileCompletionDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/ProfileCompletionDto.cs:1>) | DTOs | ProfileCompletionDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RiderPreferenceDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/RiderPreferenceDto.cs:1>) | DTOs | RiderPreferenceDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [SaveDriverPreferencesDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/SaveDriverPreferencesDto.cs:1>) | DTOs | SaveDriverPreferencesDto, DriverPreferenceValueDto | validation | IMPLEMENTED; runtime coverage varies |
| [SaveRiderPreferencesDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/SaveRiderPreferencesDto.cs:1>) | DTOs | SaveRiderPreferencesDto, RiderPreferenceValueDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [UpdateEmailDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdateEmailDto.cs:1>) | DTOs | UpdateEmailDto | validation | IMPLEMENTED; runtime coverage varies |
| [UpdateModeDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdateModeDto.cs:1>) | DTOs | UpdateModeDto | validation | IMPLEMENTED; runtime coverage varies |
| [UpdatePersonalInfoDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdatePersonalInfoDto.cs:1>) | DTOs | UpdatePersonalInfoDto | validation | IMPLEMENTED; runtime coverage varies |
| [UpdatePhoneNumberDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdatePhoneNumberDto.cs:1>) | DTOs | UpdatePhoneNumberDto | validation | IMPLEMENTED; runtime coverage varies |
| [ActivityOverviewDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/ProfileActivity/ActivityOverviewDto.cs:1>) | DTOs | ActivityOverviewDto, RideHistoryItemDto, ReceivedRatingDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RatingStatusDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Ratings/RatingStatusDto.cs:1>) | DTOs | RatingStatusDto, MySubmittedRatingDto | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [SubmitRideRatingDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Ratings/SubmitRideRatingDto.cs:1>) | DTOs | SubmitRideRatingDto | validation | IMPLEMENTED; runtime coverage varies |
| [RealtimeChangedDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RealTime/RealtimeChangedDto.cs:1>) | DTOs | RealtimeChangedDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [JourneyTimingOptions.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/JourneyTimingOptions.cs:1>) | DTOs | JourneyTimingOptions | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RideLifecycleDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/RideLifecycleDto.cs:1>) | DTOs | RideLifecycleDto, PassengerLifecycleDto, LifecycleVehicleDto, RideEventDto | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [CreateRideRequestDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideRequest/CreateRideRequestDto.cs:1>) | DTOs | CreateRideRequestDto | concurrency; validation | IMPLEMENTED; runtime coverage varies |
| [RideRequestResponseDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideRequest/RideRequestResponseDto.cs:1>) | DTOs | RideRequestResponseDto | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [CreateTripPlanDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/CreateTripPlanDto.cs:1>) | DTOs | CreateTripPlanDto | validation | IMPLEMENTED; runtime coverage varies |
| [TripPlanResponseDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/TripPlanResponseDto.cs:1>) | DTOs | TripPlanResponseDto | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [LocationSharingDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/LocationSharingDto.cs:1>) | DTOs | LocationSharingDto | validation | IMPLEMENTED; runtime coverage varies |
| [LocationUpdateDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/LocationUpdateDto.cs:1>) | DTOs | LocationUpdateDto | validation | IMPLEMENTED; runtime coverage varies |
| [NavigationDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/NavigationDto.cs:1>) | DTOs | NavigationDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [NavigationOptions.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/NavigationOptions.cs:1>) | DTOs | NavigationOptions | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [PickupEtaDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/PickupEtaDto.cs:1>) | DTOs | PassengerPickupEtaDto, PickupEtaDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [PickupEtaOptions.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/PickupEtaOptions.cs:1>) | DTOs | PickupEtaOptions | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RideTrackingDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/RideTrackingDto.cs:1>) | DTOs | ParticipantLocationDto, RideTrackingDto | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [TrackingOptions.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/TrackingOptions.cs:1>) | DTOs | TrackingOptions | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [VisualGuidanceDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/VisualGuidanceDto.cs:1>) | DTOs | VisualGuidanceDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [CoordinateDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/CoordinateDto.cs:1>) | DTOs | CoordinateDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RouteRequestDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteRequestDto.cs:1>) | DTOs | RouteRequestDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RouteResponseDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteResponseDto.cs:1>) | DTOs | RouteResponseDto, RouteOptionDto, RouteGeometryDto, RouteLegDto, RouteWaypointDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RouteStepDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteStepDto.cs:1>) | DTOs | RouteStepDto | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [SafetyDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Safety/SafetyDto.cs:1>) | DTOs | SosRequestDto, IssueRequestDto | validation | IMPLEMENTED; runtime coverage varies |
| [UpdateVehicleDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/UpdateVehicleDto.cs:1>) | DTOs | UpdateVehicleDto | concurrency; validation | IMPLEMENTED; runtime coverage varies |
| [VehicleDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleDto.cs:1>) | DTOs | VehicleDto | concurrency | IMPLEMENTED; runtime coverage varies |
| [VehicleManagementDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleManagementDto.cs:1>) | DTOs | VehicleManagementOptions, RegisterVehicleDto, VehicleStateDto, VehicleDocumentUploadDto | concurrency; validation | IMPLEMENTED; runtime coverage varies |
| [HumRahHub.cs:1](<D:/fyp_Humrah/fyp_Humrah/Hubs/HumRahHub.cs:1>) | Hubs | HumRahHub | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [AccountWriteLock.cs:1](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/AccountWriteLock.cs:1>) | Infrastructure | AccountWriteLock | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [HumrahWriteCoordinator.cs:1](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/HumrahWriteCoordinator.cs:1>) | Infrastructure | HumrahWriteCoordinator | concurrency; validation | IMPLEMENTED; runtime coverage varies |
| [MainDatabaseSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/MainDatabaseSchemaGuard.cs:1>) | Infrastructure | MainDatabaseSchemaGuard | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [TestEnvironmentGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/TestEnvironmentGuard.cs:1>) | Infrastructure | TestEnvironmentGuard | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [GlobalExceptionHandler.cs:1](<D:/fyp_Humrah/fyp_Humrah/Middleware/GlobalExceptionHandler.cs:1>) | Middleware | GlobalExceptionHandler | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [BookingPickupEstimate.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/BookingPickupEstimate.cs:1>) | Models | BookingPickupEstimate | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [DriverDocument.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/DriverDocument.cs:1>) | Models | DriverDocument | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [EmergencyContact.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/EmergencyContact.cs:1>) | Models | EmergencyContact | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [fyp_HumrahContext.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/fyp_HumrahContext.cs:1>) | Models | fyp_HumrahContext | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [GroupInvitation.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/GroupInvitation.cs:1>) | Models | GroupInvitation | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [GroupMember.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/GroupMember.cs:1>) | Models | GroupMember | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [GroupRoute.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/GroupRoute.cs:1>) | Models | GroupRoute | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [GroupRouteStop.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/GroupRouteStop.cs:1>) | Models | GroupRouteStop | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [GroupSchedule.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/GroupSchedule.cs:1>) | Models | GroupSchedule | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [HumrahIdentityUser.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/Identity/HumrahIdentityUser.cs:1>) | Models | HumrahIdentityUser | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [IssueReport.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/IssueReport.cs:1>) | Models | IssueReport | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [JourneyPreference.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/JourneyPreference.cs:1>) | Models | JourneyPreference | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [Notification.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/Notification.cs:1>) | Models | Notification | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [Preference.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/Preference.cs:1>) | Models | Preference | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [Rating.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/Rating.cs:1>) | Models | Rating | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideBooking.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RideBooking.cs:1>) | Models | RideBooking | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideCostCalculation.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RideCostCalculation.cs:1>) | Models | RideCostCalculation | concurrency | IMPLEMENTED; runtime coverage varies |
| [RideEvent.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RideEvent.cs:1>) | Models | RideEvent | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideGroup.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RideGroup.cs:1>) | Models | RideGroup | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideLiveStatus.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RideLiveStatus.cs:1>) | Models | RideLiveStatus | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideMessage.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RideMessage.cs:1>) | Models | RideMessage | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideNavigationState.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RideNavigationState.cs:1>) | Models | RideNavigationState | concurrency | IMPLEMENTED; runtime coverage varies |
| [RideRequest.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RideRequest.cs:1>) | Models | RideRequest | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RiderTripPlan.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RiderTripPlan.cs:1>) | Models | RiderTripPlan | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideSeat.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RideSeat.cs:1>) | Models | RideSeat | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RideShare.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/RideShare.cs:1>) | Models | RideShare | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [ShareRide.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/ShareRide.cs:1>) | Models | ShareRide | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [Stopover.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/Stopover.cs:1>) | Models | Stopover | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [User.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/User.cs:1>) | Models | User | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [UserPreference.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/UserPreference.cs:1>) | Models | UserPreference | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [Vehicle.cs:1](<D:/fyp_Humrah/fyp_Humrah/Models/Vehicle.cs:1>) | Models | Vehicle | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [Program.cs:1](<D:/fyp_Humrah/fyp_Humrah/Program.cs:1>) | Program.cs | wrapping | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IJwtTokenService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:1>) | Services | IJwtTokenService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [JwtTokenService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/JwtTokenService.cs:1>) | Services | JwtTokenService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [ILoginService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/ILoginService.cs:1>) | Services | ILoginService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [LoginResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginResult.cs:1>) | Services | LoginResult | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [LoginService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginService.cs:1>) | Services | LoginService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [AuthSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSchemaGuard.cs:1>) | Services | AuthSchemaGuard | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [AuthSessionModels.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:1>) | Services | AuthCompletionOptions, AuthSession, AuthRefreshToken, PasswordRecovery, RefreshRequest, RecoverySetupRequest, RecoveryResetRequest | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [AuthSessionService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:1>) | Services | AuthSessionService | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [SessionConnections.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/SessionConnections.cs:1>) | Services | SessionConnections | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [SessionHubFilter.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/SessionHubFilter.cs:1>) | Services | SessionHubFilter | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [TokenSecrets.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/TokenSecrets.cs:1>) | Services | TokenSecrets | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [ISignupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/ISignupService.cs:1>) | Services | ISignupService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [OptionalEmailUserValidator.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/OptionalEmailUserValidator.cs:1>) | Services | OptionalEmailUserValidator | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [SignupResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupResult.cs:1>) | Services | SignupResult | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [SignupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupService.cs:1>) | Services | SignupService | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>) | Services | BookingService, mein, same | transaction/coordination; concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IBookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:1>) | Services | IBookingService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [IRideRequestService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:1>) | Services | IRideRequestService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RideRequestService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:1>) | Services | RideRequestService, mein | transaction/coordination; concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [ISeatAllocationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/ISeatAllocationService.cs:1>) | Services | ISeatAllocationService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [SeatAllocationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/SeatAllocationService.cs:1>) | Services | SeatAllocationService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [EmergencyService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:1>) | Services | EmergencyService | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IEmergencyService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/IEmergencyService.cs:1>) | Services | IEmergencyService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [IMessagingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs:1>) | Services | IRideMessagingService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [MessageIdempotencyPolicy.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessageIdempotencyPolicy.cs:1>) | Services | MessageIdempotencyPolicy | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [MessageSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessageSchemaGuard.cs:1>) | Services | MessageSchemaGuard | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [MessagingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:1>) | Services | RideMessagingService | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [INotificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:1>) | Services | INotificationService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [NotificationDeliveryWorker.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationDeliveryWorker.cs:1>) | Services | NotificationDeliveryWorker, DeliveryAttempt | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [NotificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:1>) | Services | NotificationService | transaction/coordination; identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [RideNotificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/RideNotificationService.cs:1>) | Services | RideNotificationService | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [RideReminderService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/RideReminderService.cs:1>) | Services | RideReminderService | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IRatingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/IRatingService.cs:1>) | Services | SubmitRatingResult, IRideRatingService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RatingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/RatingService.cs:1>) | Services | RideRatingService, create | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IRealtimeService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RealTime/IRealtimeService.cs:1>) | Services | IRealtimeService | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RealtimeService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RealTime/RealtimeService.cs:1>) | Services | RealtimeService | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [IRideSharingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:1>) | Services | IRideSharingService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [JourneyShare.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/JourneyShare.cs:1>) | Services | JourneyShareOptions, CreateJourneyShareDto, ReadJourneyShareDto | validation | IMPLEMENTED; runtime coverage varies |
| [JourneyShareSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/JourneyShareSchemaGuard.cs:1>) | Services | JourneyShareSchemaGuard | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RideSharingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:1>) | Services | RideSharingService | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IPickupEtaService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:1>) | Services | IPickupEtaService | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IRideNavigationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideNavigationService.cs:1>) | Services | IRideNavigationService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [IRideTrackingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideTrackingService.cs:1>) | Services | IRideTrackingService | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [PickupEtaService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:1>) | Services | PickupEtaService, mein, EtaSnapshot, EtaPrediction, karna | transaction/coordination; concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RemainingRideStops.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RemainingRideStops.cs:1>) | Services | RemainingRideStops | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RideNavigationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs:1>) | Services | RideNavigationService, RouteSnapshot | transaction/coordination; concurrency; identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [RideTrackingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:1>) | Services | RideTrackingService, retrieve | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [CostAllocationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostAllocation/CostAllocationService.cs:1>) | Services | CostAllocationService | validation | IMPLEMENTED; runtime coverage varies |
| [ICostAllocationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostAllocation/ICostAllocationService.cs:1>) | Services | ICostAllocationService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [CostEstimationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs:1>) | Services | CostEstimationService | identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [ICostEstimationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/ICostEstimationService.cs:1>) | Services | ICostEstimationService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [CostFinalizationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs:1>) | Services | CostFinalizationService | validation | IMPLEMENTED; runtime coverage varies |
| [ICostFinalizationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/ICostFinalizationService.cs:1>) | Services | ICostFinalizationService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [JourneyFareUpdater.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/JourneyFareUpdater.cs:1>) | Services | JourneyFareUpdater | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideFareSettlementService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs:1>) | Services | RideFareSettlementService | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [DriverFinancialSummary.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/DriverFinancialSummary.cs:1>) | Services | DriverFinancialSummaryService | transaction/coordination; concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [DriverDocumentService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/DriverDocumentService.cs:1>) | Services | DriverDocumentService | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IDriverDocumentService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/IDriverDocumentService.cs:1>) | Services | IDriverDocumentService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [IPrivateFileStorageService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/FileStorage/IPrivateFileStorageService.cs:1>) | Services | IPrivateFileStorageService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [PrivateFileStorageService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/FileStorage/PrivateFileStorageService.cs:1>) | Services | PrivateFileStorageService | validation | IMPLEMENTED; runtime coverage varies |
| [GroupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/Group/GroupService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [IGroupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/Group/IGroupService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [GroupInvitationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupInvitation/GroupInvitationService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [IGroupInvitationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupInvitation/IGroupInvitationService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [GroupRouteService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupRoute/GroupRouteService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [IGroupRouteService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupRoute/IGroupRouteService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [GroupScheduleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupSchedule/GroupScheduleService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [IGroupScheduleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupSchedule/IGroupScheduleService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [GroupRideAccessService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs:1>) | Services | GroupRideAccessService, MatchSnapshot | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [GroupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:1>) | Services | GroupService | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IGroupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:1>) | Services | IGroupService | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [ILocationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/ILocationService.cs:1>) | Services | ILocationService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [LocationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs:1>) | Services | LocationService | validation | IMPLEMENTED; runtime coverage varies |
| [IMapTileService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/IMapTileService.cs:1>) | Services | IMapTileService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [MapTileService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/MapTileService.cs:1>) | Services | MapTileService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [IMatchingFilterService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/MatchingFilters/IMatchingFilterService.cs:1>) | Services | IMatchingFilterService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [MatchingFilterService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/MatchingFilters/MatchingFilterService.cs:1>) | Services | MatchingFilterService | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IRideMatchingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/IRideMatchingService.cs:1>) | Services | IRideMatchingService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RideMatchingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/RideMatchingService.cs:1>) | Services | RideMatchingService | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IRouteMatchingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RouteMatching/IRouteMatchingService.cs:1>) | Services | IRouteMatchingService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RouteMatchingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RouteMatching/RouteMatchingService.cs:1>) | Services | RouteMatchingService, PlannedPoint | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IProfileActivityService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/IProfileActivityService.cs:1>) | Services | IProfileActivityService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [ProfileActivityService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs:1>) | Services | ProfileActivityService | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [DriverRideService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:1>) | Services | DriverRideService, banana, banana | transaction/coordination; concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IDriverRideService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:1>) | Services | IDriverRideService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RideOperationException.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/RideOperationException.cs:1>) | Services | RideOperationException | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [UpdateRideRequestDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/UpdateRideRequestDto.cs:1>) | Services | UpdateRideRequestDto, CancelRideRequestDto | concurrency; validation | IMPLEMENTED; runtime coverage varies |
| [IRideLifecycleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:1>) | Services | IRideLifecycleService, karna | identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [RideLifecycleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:1>) | Services | RideLifecycleService, mein, karna, karna, change, karna, karna | transaction/coordination; concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IRiderTripPlanService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:1>) | Services | IRiderTripPlanService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RiderTripPlanService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:1>) | Services | RiderTripPlanService | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IRoutingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/IRoutingService.cs:1>) | Services | IRoutingService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [OsrmRoutingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/OsrmRoutingService.cs:1>) | Services | OsrmRoutingService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [OsrmStepReader.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/OsrmStepReader.cs:1>) | Services | OsrmStepReader | validation | IMPLEMENTED; runtime coverage varies |
| [PlannedStopRouteService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/PlannedStopRouteService.cs:1>) | Services | PlannedStopRouteService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RoutingException.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/RoutingException.cs:1>) | Services | RoutingException | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [SavedPlacesService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:1>) | Services | SavedPoint, SavedLocationInput, SavedRouteInput, SavedLocation, SavedRoute, ISavedPlacesService, SavedPlacesService | transaction/coordination; concurrency; identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [EmergencyContactService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/EmergencyContact/EmergencyContactService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [IEmergencyContactService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/EmergencyContact/IEmergencyContactService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [IPreferenceService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Preferences/IPreferenceService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [PreferenceService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Preferences/PreferenceService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [ContactChangeResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ContactChangeResult.cs:1>) | Services | No declaration | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [DriverPreferenceCatalog.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/DriverPreferenceCatalog.cs:1>) | Services | DriverPreferenceCatalog | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [DriverPreferenceResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/DriverPreferenceResult.cs:1>) | Services | No declaration | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [EmailChangeResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/EmailChangeResult.cs:1>) | Services | No declaration | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [IProfileService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:1>) | Services | IProfileService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [JourneyPreferenceCatalog.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/JourneyPreferenceCatalog.cs:1>) | Services | JourneyPreferenceCatalog | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [ModeChangeResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ModeChangeResult.cs:1>) | Services | No declaration | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [PasswordChangeResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/PasswordChangeResult.cs:1>) | Services | No declaration | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [PhoneUpdateResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/PhoneUpdateResult.cs:1>) | Services | No declaration | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [ProfilePhotoFile.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfilePhotoFile.cs:1>) | Services | ProfilePhotoFile | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [ProfilePhotoUploadResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfilePhotoUploadResult.cs:1>) | Services | No declaration | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [ProfileService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:1>) | Services | ProfileService | transaction/coordination; concurrency; identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [RiderPreferenceCatalog.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/RiderPreferenceCatalog.cs:1>) | Services | RiderPreferenceCatalog | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [RiderPreferenceResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/RiderPreferenceResult.cs:1>) | Services | No declaration | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [DriverVehicleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs:1>) | Services | DriverVehicleService | transaction/coordination; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [DriverVehicleService.Management.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs:1>) | Services | DriverVehicleService, database | transaction/coordination; concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [IDriverVehicleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:1>) | Services | IDriverVehicleService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [VehicleEligibility.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/VehicleEligibility.cs:1>) | Services | VehicleEligibility | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [VehicleSchemaGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/VehicleSchemaGuard.cs:1>) | Services | VehicleSchemaGuard | concurrency; identity/ownership references | IMPLEMENTED; runtime coverage varies |
| [VehicleUpdateResult.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/VehicleUpdateResult.cs:1>) | Services | No declaration | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [DriverVerificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs:1>) | Services | DriverVerificationService | transaction/coordination; identity/ownership references; validation | IMPLEMENTED; runtime coverage varies |
| [IDriverVerificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/IDriverVerificationService.cs:1>) | Services | IDriverVerificationService | Supporting implementation/type | IMPLEMENTED; runtime coverage varies |
| [IVehicleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/VehicleManagement/IVehicleService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [VehicleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/VehicleManagement/VehicleService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [IVehicleVerificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/VehicleVerification/IVehicleVerificationService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |
| [VehicleVerificationService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/VehicleVerification/VehicleVerificationService.cs:1>) | Services | No declaration | Empty legacy file; not the active Groups implementation | Legacy empty placeholder |

## Tests and operational limits

Historical SQL provider suites include both passes and failures; report 07 lists all recovered TRX counters. The 37-pass waypoint result does not prove every backend module or current Flutter UI. API 5275/5285 were unreachable, so Swagger enumeration and live security/SignalR/HTTP contracts could not be checked. Routes in report 04 are extracted from current controller attributes instead. Main schema-guard drift and the test-only flexibility check require review; no schema correction was applied.
