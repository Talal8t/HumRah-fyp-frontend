# HumRah — Backend implementation audit

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

Current snapshot: backend HEAD 1feba5ff4f04ef1523dc163f1dc9260821a06e3a; frontend HEAD ca01da7edc8a496f243f0f784f5143a75644433d. Inventory: 150 Dart lib files (72 screen files, 38 service files), 273 production C# files, 27 controller files and 138 compiled HTTP method/route pairs. Every source file was inventoried and searched; deep traces and fresh tests are identified per module. This is not a claim that every screen was manually rendered or every endpoint was exercised.

## Active architecture

Program.cs registers existing Identity/authentication, custom SQL DbContext, matching, booking/seats, lifecycle/cost, tracking/navigation, groups, safety, sharing, notification and messaging services. Fresh successful startup plus live workflows exercised these registrations; unexercised branches remain unverified. JWT/session validation, owner/participant checks, SQL constraints, Serializable mutations and HumrahWriteCoordinator are retained. No new service/endpoints or schema were introduced.

TestEnvironmentGuard remains active and verified both registered database connections before the listener marker. Detailed schema guard invocations remain commented by explicit FYP choice; their classes are retained. Feature flags enabled in Testing were AuthCompletion, VehicleManagement, MessageIdempotency, JourneyShare, SavedPlaces and IndividualRiderFlexibility. Notifications worker remains disabled. OpenAPI is Development-only; its Testing404 is expected.

No duplicate exact method/route pair was found in the compiled inventory (0). Regex vehicle state operation combines deactivate/reactivate/remove/reverify into one compiled route pair. A regex constraint contributes several concrete operations, so route-pair count is not feature count.

Empty old GroupManagement/EmergencyContact/Preference/VehicleVerification service files are unregistered legacy scaffolding; active Services/Groups/GroupService, ProfileService and DriverVehicleService perform the required work. No active required operation throwing NotImplementedException was found.

## All active endpoint contracts

Request types and routes below come from current compiled reflection. Services/table lists identify participating service dependencies; not every table in a service is touched by every branch. Response status names are controller-family mappings, not proof every failure was executed. Business failures commonly return400/403/404/409; auth401; newly created resources200/201 as shown in actual actions; deletions/ACKs often204; disabled feature503. Exact status tests are in report12 and controller links. DTO fields and nullability are in the appended schema index.

| Method | Route | Action/source | Request parameters/DTO | Authentication/authorization | Business service chain | Persistence dependencies | Controller response mappings | Classification |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| DELETE | /api/auth/sessions/{sessionId:guid} | [AuthSessionsController.cs:20](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:20>); AuthSessionsController.Revoke | sessionId: Guid | JWT + current AuthSession; owner/participant/creator rules in service | [AuthSessionService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs>) | Set | Ok, Unauthorized, NoContent | Excluded session UI/internal security operation |
| DELETE | /api/groups/{groupId:int}/members/{memberUserId:int} | [GroupsController.cs:42](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:42>); GroupsController.Remove | groupId: Int32, memberUserId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| DELETE | /api/Profile/emergency-contacts/{contactId:int} | [ProfileController.cs:159](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:159>); ProfileController.DeleteEmergencyContact | contactId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| DELETE | /api/profile/saved-locations/{id:int} | [SavedPlacesController.cs:50](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:50>); SavedPlacesController.DeleteLocation | id: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | Set | StatusCode, Ok, NotFound, CreatedAtAction, Conflict, NoContent, BadRequest | Approved feature/internal support |
| DELETE | /api/profile/saved-routes/{id:int} | [SavedPlacesController.cs:79](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:79>); SavedPlacesController.DeleteRoute | id: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | Set | StatusCode, Ok, NotFound, CreatedAtAction, Conflict, NoContent, BadRequest | Approved feature/internal support |
| DELETE | /api/safety/shares/{shareId:int} | [JourneySharingController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:26>); JourneySharingController.Revoke | shareId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideSharingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs>) | RideShares, RideBookings, ShareRides, RideLiveStatuses | Unauthorized, Ok, NoContent | Approved feature/internal support |
| GET | /api/Auth/me | [AuthController.cs:108](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:108>); AuthController.GetCurrentUser | none | JWT + current AuthSession; owner/participant/creator rules in service | [SignupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupService.cs>), [LoginService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginService.cs>) | Users, SignupEmergencyContacts | Conflict, BadRequest, StatusCode, Ok, Unauthorized | Approved feature/internal support |
| GET | /api/auth/sessions | [AuthSessionsController.cs:13](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:13>); AuthSessionsController.List | none | JWT + current AuthSession; owner/participant/creator rules in service | [AuthSessionService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs>) | Set | Ok, Unauthorized, NoContent | Excluded session UI/internal security operation |
| GET | /api/bookings | [BookingController.cs:65](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:65>); BookingController.GetMyBookings | none | JWT + current AuthSession; owner/participant/creator rules in service | [BookingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs>), [SeatAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/SeatAllocationService.cs>), [CostFinalizationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/bookings/{bookingId:int} | [BookingController.cs:83](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:83>); BookingController.GetBooking | bookingId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [BookingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs>), [SeatAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/SeatAllocationService.cs>), [CostFinalizationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/driver-verification/status | [DriverVerificationController.cs:72](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs:72>); DriverVerificationController.GetStatus | none | JWT + current AuthSession; owner/participant/creator rules in service | [DriverVerificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs>) | Users, DriverDocuments, VehicleManagementEnabled, Vehicles | Unauthorized, Ok, BadRequest, Conflict, NotFound | Approved feature/internal support |
| GET | /api/driver/documents | [DriverDocumentsController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:28>); DriverDocumentsController.GetMyDocuments | none | JWT + current AuthSession; owner/participant/creator rules in service | [DriverDocumentService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/DriverDocumentService.cs>), [PrivateFileStorageService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/FileStorage/PrivateFileStorageService.cs>) | DriverDocuments, VehicleManagementEnabled | Unauthorized, Ok, BadRequest, NotFound | Approved feature/internal support |
| GET | /api/driver/documents/{documentId:int} | [DriverDocumentsController.cs:47](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:47>); DriverDocumentsController.GetDocumentById | documentId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [DriverDocumentService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/DriverDocumentService.cs>), [PrivateFileStorageService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/FileStorage/PrivateFileStorageService.cs>) | DriverDocuments, VehicleManagementEnabled | Unauthorized, Ok, BadRequest, NotFound | Approved feature/internal support |
| GET | /api/driver/documents/{documentId:int}/file | [DriverDocumentsController.cs:78](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:78>); DriverDocumentsController.GetDocumentFile | documentId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [DriverDocumentService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/DriverDocumentService.cs>), [PrivateFileStorageService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/FileStorage/PrivateFileStorageService.cs>) | DriverDocuments, VehicleManagementEnabled | Unauthorized, Ok, BadRequest, NotFound | Approved feature/internal support |
| GET | /api/driver/rides | [DriverRideController.cs:115](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:115>); DriverRideController.GetMyRides | none | JWT + current AuthSession; owner/participant/creator rules in service | [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>), [CostEstimationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs>) | RideShares, Set, RideSeats, Stopovers, JourneyPreferences, DriverDocuments, Preferences | Unauthorized, BadRequest, Ok, CreatedAtAction, NotFound, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/driver/rides/{rideId:int} | [DriverRideController.cs:132](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:132>); DriverRideController.GetRideById | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>), [CostEstimationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs>) | RideShares, Set, RideSeats, Stopovers, JourneyPreferences, DriverDocuments, Preferences | Unauthorized, BadRequest, Ok, CreatedAtAction, NotFound, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/driver/rides/{rideId:int}/finances | [DriverFinancialSummaryController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverFinancialSummaryController.cs:35>); DriverFinancialSummaryController.GetFinances | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [CostAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostAllocation/CostAllocationService.cs>), [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>) | Set | Unauthorized, BadRequest, NotFound, Ok, Conflict | Approved feature/internal support |
| GET | /api/driver/rides/estimate | [DriverRideController.cs:42](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:42>); DriverRideController.EstimateCost | distanceKm: Decimal | JWT + current AuthSession; owner/participant/creator rules in service | [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>), [CostEstimationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs>) | RideShares, Set, RideSeats, Stopovers, JourneyPreferences, DriverDocuments, Preferences | Unauthorized, BadRequest, Ok, CreatedAtAction, NotFound, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/driver/vehicles | [DriverVehiclesController.cs:29](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:29>); DriverVehiclesController.GetMyVehicles | none | JWT + current AuthSession; owner/participant/creator rules in service | [DriverVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs>) | VehicleManagementEnabled, Vehicles, RideShares | Unauthorized, Ok, BadRequest, NotFound, NoContent, Conflict, StatusCode | Approved feature/internal support |
| GET | /api/driver/vehicles/{vehicleId:int} | [DriverVehiclesController.cs:51](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:51>); DriverVehiclesController.GetVehicleById | vehicleId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [DriverVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs>) | VehicleManagementEnabled, Vehicles, RideShares | Unauthorized, Ok, BadRequest, NotFound, NoContent, Conflict, StatusCode | Approved feature/internal support |
| GET | /api/driver/vehicles/{vehicleId:int}/documents | [DriverVehiclesController.cs:200](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:200>); DriverVehiclesController.Documents | vehicleId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [DriverVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs>) | VehicleManagementEnabled, Vehicles, RideShares | Unauthorized, Ok, BadRequest, NotFound, NoContent, Conflict, StatusCode | Approved feature/internal support |
| GET | /api/groups | [GroupsController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:26>); GroupsController.Mine | none | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| GET | /api/groups/{groupId:int} | [GroupsController.cs:29](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:29>); GroupsController.Get | groupId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| GET | /api/groups/{groupId:int}/routes | [GroupsController.cs:72](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:72>); GroupsController.Routes | groupId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| GET | /api/groups/{groupId:int}/schedules | [GroupsController.cs:86](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:86>); GroupsController.Schedules | groupId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| GET | /api/groups/{groupId:int}/schedules/{scheduleId:int}/occurrences | [GroupsController.cs:95](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:95>); GroupsController.Occurrences | groupId: Int32, scheduleId: Int32, days: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| GET | /api/groups/invitations | [GroupsController.cs:55](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:55>); GroupsController.Invitations | none | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| GET | /api/locations/reverse | [LocationsController.cs:70](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs:70>); LocationsController.ReverseGeocode | latitude: Nullable`1, longitude: Nullable`1 | JWT + current AuthSession; owner/participant/creator rules in service | [LocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | BadRequest, Ok, StatusCode, NotFound | Approved feature/internal support |
| GET | /api/locations/search | [LocationsController.cs:29](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs:29>); LocationsController.Search | query: String | JWT + current AuthSession; owner/participant/creator rules in service | [LocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | BadRequest, Ok, StatusCode, NotFound | Approved feature/internal support |
| GET | /api/matching/driver/{rideId:int}/riders | [RideMatchingController.cs:59](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:59>); RideMatchingController.FindRiders | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideMatchingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/RideMatchingService.cs>), [MatchingFilterService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/MatchingFilters/MatchingFilterService.cs>), [RouteMatchingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RouteMatching/RouteMatchingService.cs>) | Set | Ok, Unauthorized, StatusCode | Approved feature/internal support |
| GET | /api/matching/rider/{tripPlanId:int}/rides | [RideMatchingController.cs:36](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:36>); RideMatchingController.FindRides | tripPlanId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideMatchingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/RideMatchingService.cs>), [MatchingFilterService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/MatchingFilters/MatchingFilterService.cs>), [RouteMatchingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RouteMatching/RouteMatchingService.cs>) | Set | Ok, Unauthorized, StatusCode | Approved feature/internal support |
| GET | /api/messages/conversations | [RideMessagingController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:26>); RideMessagingController.GetConversations | beforeBookingId: Nullable`1, take: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [MessagingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs>) | Set, MessageIdempotencyEnabled, RideMessages | Ok, NoContent, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/messages/rides/{rideId:int}/bookings/{bookingId:int} | [RideMessagingController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:37>); RideMessagingController.GetMessages | rideId: Int32, bookingId: Int32, beforeId: Nullable`1, afterId: Nullable`1, take: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [MessagingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs>) | Set, MessageIdempotencyEnabled, RideMessages | Ok, NoContent, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/notifications | [NotificationController.cs:23](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:23>); NotificationController.Get | beforeId: Nullable`1, take: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [NotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/notifications/{id:int} | [NotificationController.cs:40](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:40>); NotificationController.GetById | id: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [NotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/notifications/unread-count | [NotificationController.cs:31](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:31>); NotificationController.GetUnreadCount | none | JWT + current AuthSession; owner/participant/creator rules in service | [NotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/profile/driver/activity | [ProfileActivityController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileActivityController.cs:58>); ProfileActivityController.GetDriverActivity | none | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileActivityService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs>) | Users, RideBookings, RideShares, Ratings | Unauthorized, NotFound, Ok | Approved feature/internal support |
| GET | /api/Profile/driver/journey-preferences | [ProfileController.cs:582](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:582>); ProfileController.GetDriverJourneyPreferences | none | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| GET | /api/Profile/driver/preferences | [ProfileController.cs:539](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:539>); ProfileController.GetDriverPreferences | none | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| GET | /api/Profile/emergency-contacts | [ProfileController.cs:94](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:94>); ProfileController.GetEmergencyContacts | none | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| GET | /api/Profile/me | [ProfileController.cs:22](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:22>); ProfileController.GetMyProfile | none | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| GET | /api/Profile/mode | [ProfileController.cs:43](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:43>); ProfileController.GetMode | none | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| GET | /api/Profile/photo | [ProfileController.cs:475](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:475>); ProfileController.GetProfilePhoto | none | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| GET | /api/profile/rider/activity | [ProfileActivityController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileActivityController.cs:28>); ProfileActivityController.GetRiderActivity | none | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileActivityService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs>) | Users, RideBookings, RideShares, Ratings | Unauthorized, NotFound, Ok | Approved feature/internal support |
| GET | /api/Profile/rider/preferences | [ProfileController.cs:495](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:495>); ProfileController.GetRiderPreferences | none | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| GET | /api/profile/saved-locations | [SavedPlacesController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:27>); SavedPlacesController.Locations | none | JWT + current AuthSession; owner/participant/creator rules in service | [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | Set | StatusCode, Ok, NotFound, CreatedAtAction, Conflict, NoContent, BadRequest | Approved feature/internal support |
| GET | /api/profile/saved-locations/{id:int} | [SavedPlacesController.cs:29](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:29>); SavedPlacesController.Location | id: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | Set | StatusCode, Ok, NotFound, CreatedAtAction, Conflict, NoContent, BadRequest | Approved feature/internal support |
| GET | /api/profile/saved-routes | [SavedPlacesController.cs:54](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:54>); SavedPlacesController.Routes | none | JWT + current AuthSession; owner/participant/creator rules in service | [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | Set | StatusCode, Ok, NotFound, CreatedAtAction, Conflict, NoContent, BadRequest | Approved feature/internal support |
| GET | /api/profile/saved-routes/{id:int} | [SavedPlacesController.cs:57](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:57>); SavedPlacesController.RouteById | id: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | Set | StatusCode, Ok, NotFound, CreatedAtAction, Conflict, NoContent, BadRequest | Approved feature/internal support |
| GET | /api/ratings/bookings/{bookingId:int}/mine | [RideRatingsController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:28>); RideRatingsController.GetMyRatingStatus | bookingId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RatingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/RatingService.cs>) | RideBookings, RideShares, Users, Ratings | Unauthorized, BadRequest, NotFound, Ok, CreatedAtAction, Conflict, StatusCode | Approved feature/internal support |
| GET | /api/ride-requests | [RideRequestController.cs:68](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:68>); RideRequestController.GetMyRequests | direction: String | JWT + current AuthSession; owner/participant/creator rules in service | [RideRequestService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs>) | Set | CreatedAtAction, BadRequest, Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/ride-requests/{requestId:int} | [RideRequestController.cs:119](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:119>); RideRequestController.GetById | requestId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideRequestService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs>) | Set | CreatedAtAction, BadRequest, Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/ride-requests/{requestId:int}/preview | [RideRequestController.cs:140](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:140>); RideRequestController.Preview | requestId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideRequestService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs>) | Set | CreatedAtAction, BadRequest, Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/rider/trip-plans | [RiderTripPlanController.cs:64](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:64>); RiderTripPlanController.GetMyTripPlans | none | JWT + current AuthSession; owner/participant/creator rules in service | [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>) | Users, Set, IndividualRiderFlexibilityEnabled | CreatedAtAction, Ok, NotFound, Unauthorized, StatusCode | Approved feature/internal support |
| GET | /api/rider/trip-plans/{tripPlanId:int} | [RiderTripPlanController.cs:81](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:81>); RiderTripPlanController.GetTripPlanById | tripPlanId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>) | Users, Set, IndividualRiderFlexibilityEnabled | CreatedAtAction, Ok, NotFound, Unauthorized, StatusCode | Approved feature/internal support |
| GET | /api/rider/trip-plans/smoking-preference | [RiderTripPlanController.cs:202](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:202>); RiderTripPlanController.GetSmokingPreference | none | JWT + current AuthSession; owner/participant/creator rules in service | [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>) | Users, Set, IndividualRiderFlexibilityEnabled | CreatedAtAction, Ok, NotFound, Unauthorized, StatusCode | Approved feature/internal support |
| GET | /api/rides/{rideId:int}/lifecycle | [RideLifecycleController.cs:29](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:29>); RideLifecycleController.GetState | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideLifecycleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs>), [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>) | Set, Users | Unauthorized, Ok, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/rides/{rideId:int}/tracking | [RideTrackingController.cs:83](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:83>); RideTrackingController.GetTracking | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideTrackingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/rides/{rideId:int}/tracking/navigation | [RideNavigationController.cs:36](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideNavigationController.cs:36>); RideNavigationController.Get | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideNavigationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/rides/{rideId:int}/tracking/pickup-eta | [PickupEtaController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:39>); PickupEtaController.Get | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [PickupEtaService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| GET | /api/routing/limits | [RoutingController.cs:23](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs:23>); RoutingController.GetLimits | none | JWT + current AuthSession; owner/participant/creator rules in service | [PlannedStopRouteService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/PlannedStopRouteService.cs>), [OsrmRoutingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/OsrmRoutingService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Ok, BadRequest, StatusCode | Approved feature/internal support |
| GET | /api/safety/issues | [SafetyController.cs:16](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:16>); SafetyController.MyIssues | none | JWT + current AuthSession; owner/participant/creator rules in service | [EmergencyService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs>) | RideShares, RideBookings, EmergencyContacts, RideEvents, IssueReports | Ok, Unauthorized | Approved feature/internal support |
| GET | /api/safety/shares | [JourneySharingController.cs:19](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:19>); JourneySharingController.List | none | JWT + current AuthSession; owner/participant/creator rules in service | [RideSharingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs>) | RideShares, RideBookings, ShareRides, RideLiveStatuses | Unauthorized, Ok, NoContent | Approved feature/internal support |
| GET | /api/tiles/{zoom:int}/{x:int}/{y:int}.pbf | [TilesController.cs:20](<D:/fyp_Humrah/fyp_Humrah/Controllers/TilesController.cs:20>); TilesController.GetTile | zoom: Int32, x: Int32, y: Int32 | Anonymous with validation/rate limits where configured | [MapTileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/MapTileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | BadRequest, NotFound | Map infrastructure |
| GET | /journey-share | [JourneySharingController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:35>); JourneySharingController.Viewer | none | Anonymous with validation/rate limits where configured | [RideSharingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs>) | RideShares, RideBookings, ShareRides, RideLiveStatuses | Unauthorized, Ok, NoContent | Anonymous viewer HTML |
| PATCH | /api/bookings/{bookingId:int}/cancel | [BookingController.cs:104](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:104>); BookingController.CancelBooking | bookingId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [BookingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs>), [SeatAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/SeatAllocationService.cs>), [CostFinalizationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| PATCH | /api/driver/rides/{rideId:int}/cancel | [DriverRideController.cs:193](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:193>); DriverRideController.CancelRide | rideId: Int32, request: CancelRideRequestDto | JWT + current AuthSession; owner/participant/creator rules in service | [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>), [CostEstimationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs>) | RideShares, Set, RideSeats, Stopovers, JourneyPreferences, DriverDocuments, Preferences | Unauthorized, BadRequest, Ok, CreatedAtAction, NotFound, StatusCode, Conflict | Approved feature/internal support |
| PATCH | /api/messages/rides/{rideId:int}/bookings/{bookingId:int}/read | [RideMessagingController.cs:57](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:57>); RideMessagingController.MarkRead | rideId: Int32, bookingId: Int32, input: MarkMessagesReadDto | JWT + current AuthSession; owner/participant/creator rules in service | [MessagingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs>) | Set, MessageIdempotencyEnabled, RideMessages | Ok, NoContent, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| PATCH | /api/notifications/{id:int}/acknowledge | [NotificationController.cs:47](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:47>); NotificationController.Acknowledge | id: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [NotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| PATCH | /api/notifications/{id:int}/read | [NotificationController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:58>); NotificationController.MarkRead | id: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [NotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| PATCH | /api/notifications/read-all | [NotificationController.cs:68](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:68>); NotificationController.MarkAllRead | none | JWT + current AuthSession; owner/participant/creator rules in service | [NotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| PATCH | /api/Profile/emergency-contacts/{contactId:int}/primary | [ProfileController.cs:172](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:172>); ProfileController.SetPrimaryEmergencyContact | contactId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| PATCH | /api/ride-requests/{requestId:int}/cancel | [RideRequestController.cs:187](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:187>); RideRequestController.Cancel | requestId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideRequestService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs>) | Set | CreatedAtAction, BadRequest, Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| PATCH | /api/ride-requests/{requestId:int}/reject | [RideRequestController.cs:163](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:163>); RideRequestController.Reject | requestId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideRequestService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs>) | Set | CreatedAtAction, BadRequest, Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| PATCH | /api/rider/trip-plans/{tripPlanId:int}/cancel | [RiderTripPlanController.cs:141](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:141>); RiderTripPlanController.CancelTripPlan | tripPlanId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>) | Users, Set, IndividualRiderFlexibilityEnabled | CreatedAtAction, Ok, NotFound, Unauthorized, StatusCode | Approved feature/internal support |
| POST | /api/Auth/login | [AuthController.cs:122](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:122>); AuthController.Login | request: LoginRequestDto | Anonymous with validation/rate limits where configured | [SignupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupService.cs>), [LoginService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginService.cs>) | Users, SignupEmergencyContacts | Conflict, BadRequest, StatusCode, Ok, Unauthorized | Approved feature/internal support |
| POST | /api/auth/logout | [AuthSessionsController.cs:14](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:14>); AuthSessionsController.Logout | none | JWT + current AuthSession; owner/participant/creator rules in service | [AuthSessionService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs>) | Set | Ok, Unauthorized, NoContent | Approved feature/internal support |
| POST | /api/auth/logout-all | [AuthSessionsController.cs:19](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:19>); AuthSessionsController.LogoutAll | none | JWT + current AuthSession; owner/participant/creator rules in service | [AuthSessionService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs>) | Set | Ok, Unauthorized, NoContent | Excluded session UI/internal security operation |
| POST | /api/auth/recovery-code | [AuthSessionsController.cs:22](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:22>); AuthSessionsController.Generate | input: RecoverySetupRequest | JWT + current AuthSession; owner/participant/creator rules in service | [AuthSessionService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs>) | Set | Ok, Unauthorized, NoContent | Approved feature/internal support |
| POST | /api/auth/recovery/reset | [AuthSessionsController.cs:24](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:24>); AuthSessionsController.Reset | input: RecoveryResetRequest | Anonymous with validation/rate limits where configured | [AuthSessionService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs>) | Set | Ok, Unauthorized, NoContent | Approved feature/internal support |
| POST | /api/auth/refresh | [AuthSessionsController.cs:12](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:12>); AuthSessionsController.Refresh | input: RefreshRequest | Anonymous with validation/rate limits where configured | [AuthSessionService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs>) | Set | Ok, Unauthorized, NoContent | Approved feature/internal support |
| POST | /api/Auth/signup | [AuthController.cs:40](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:40>); AuthController.Signup | request: SignupRequestDto | Anonymous with validation/rate limits where configured | [SignupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupService.cs>), [LoginService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginService.cs>) | Users, SignupEmergencyContacts | Conflict, BadRequest, StatusCode, Ok, Unauthorized | Approved feature/internal support |
| POST | /api/bookings/requests/{requestId:int}/accept | [BookingController.cs:40](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:40>); BookingController.AcceptRequest | requestId: Int32, input: AcceptBookingDto | JWT + current AuthSession; owner/participant/creator rules in service | [BookingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs>), [SeatAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/SeatAllocationService.cs>), [CostFinalizationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/driver-verification/submit | [DriverVerificationController.cs:29](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs:29>); DriverVerificationController.Submit | request: DriverVerificationRequestDto | JWT + current AuthSession; owner/participant/creator rules in service | [DriverVerificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs>) | Users, DriverDocuments, VehicleManagementEnabled, Vehicles | Unauthorized, Ok, BadRequest, Conflict, NotFound | Approved feature/internal support |
| POST | /api/driver/rides | [DriverRideController.cs:87](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:87>); DriverRideController.PublishRide | request: PublishRideRequestDto | JWT + current AuthSession; owner/participant/creator rules in service | [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>), [CostEstimationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs>) | RideShares, Set, RideSeats, Stopovers, JourneyPreferences, DriverDocuments, Preferences | Unauthorized, BadRequest, Ok, CreatedAtAction, NotFound, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/driver/vehicles | [DriverVehiclesController.cs:146](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:146>); DriverVehiclesController.Register | input: RegisterVehicleDto | JWT + current AuthSession; owner/participant/creator rules in service | [DriverVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs>) | VehicleManagementEnabled, Vehicles, RideShares | Unauthorized, Ok, BadRequest, NotFound, NoContent, Conflict, StatusCode | Approved feature/internal support |
| POST | /api/driver/vehicles/{vehicleId:int}/{operation:regex(^(deactivate&#124;reactivate&#124;remove&#124;reverify)$)} | [DriverVehiclesController.cs:172](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:172>); DriverVehiclesController.ChangeState | vehicleId: Int32, operation: String, input: VehicleStateDto | JWT + current AuthSession; owner/participant/creator rules in service | [DriverVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs>) | VehicleManagementEnabled, Vehicles, RideShares | Unauthorized, Ok, BadRequest, NotFound, NoContent, Conflict, StatusCode | Approved feature/internal support |
| POST | /api/driver/vehicles/{vehicleId:int}/documents | [DriverVehiclesController.cs:224](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:224>); DriverVehiclesController.UploadDocument | vehicleId: Int32, input: VehicleDocumentUploadDto | JWT + current AuthSession; owner/participant/creator rules in service | [DriverVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs>) | VehicleManagementEnabled, Vehicles, RideShares | Unauthorized, Ok, BadRequest, NotFound, NoContent, Conflict, StatusCode | Approved feature/internal support |
| POST | /api/groups | [GroupsController.cs:22](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:22>); GroupsController.Create | input: CreateGroupDto | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| POST | /api/groups/{groupId:int}/deactivate | [GroupsController.cs:47](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:47>); GroupsController.Deactivate | groupId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| POST | /api/groups/{groupId:int}/invitations | [GroupsController.cs:51](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:51>); GroupsController.Invite | groupId: Int32, input: GroupInviteDto | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| POST | /api/groups/{groupId:int}/leave | [GroupsController.cs:38](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:38>); GroupsController.Leave | groupId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| POST | /api/groups/{groupId:int}/routes | [GroupsController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:67>); GroupsController.CreateRoute | groupId: Int32, input: CreateGroupRouteDto | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| POST | /api/groups/{groupId:int}/routes/{routeId:int}/deactivate | [GroupsController.cs:76](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:76>); GroupsController.DeactivateRoute | groupId: Int32, routeId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| POST | /api/groups/{groupId:int}/schedules | [GroupsController.cs:81](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:81>); GroupsController.CreateSchedule | groupId: Int32, input: CreateGroupScheduleDto | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| POST | /api/groups/{groupId:int}/schedules/{scheduleId:int}/deactivate | [GroupsController.cs:90](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:90>); GroupsController.DeactivateSchedule | groupId: Int32, scheduleId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| POST | /api/groups/invitations/{invitationId:int}/accept | [GroupsController.cs:59](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:59>); GroupsController.Accept | invitationId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| POST | /api/groups/invitations/{invitationId:int}/reject | [GroupsController.cs:63](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:63>); GroupsController.Reject | invitationId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| POST | /api/messages/rides/{rideId:int}/bookings/{bookingId:int} | [RideMessagingController.cs:48](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:48>); RideMessagingController.Send | rideId: Int32, bookingId: Int32, input: SendRideMessageDto | JWT + current AuthSession; owner/participant/creator rules in service | [MessagingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs>) | Set, MessageIdempotencyEnabled, RideMessages | Ok, NoContent, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/Profile/email | [ProfileController.cs:306](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:306>); ProfileController.AddEmail | request: UpdateEmailDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| POST | /api/Profile/emergency-contacts | [ProfileController.cs:108](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:108>); ProfileController.AddEmergencyContact | request: AddEmergencyContactDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| POST | /api/Profile/phone | [ProfileController.cs:344](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:344>); ProfileController.AddPhone | request: UpdatePhoneNumberDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| POST | /api/profile/saved-locations | [SavedPlacesController.cs:36](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:36>); SavedPlacesController.CreateLocation | input: SavedLocationInput | JWT + current AuthSession; owner/participant/creator rules in service | [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | Set | StatusCode, Ok, NotFound, CreatedAtAction, Conflict, NoContent, BadRequest | Approved feature/internal support |
| POST | /api/profile/saved-routes | [SavedPlacesController.cs:64](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:64>); SavedPlacesController.CreateRoute | input: SavedRouteInput | JWT + current AuthSession; owner/participant/creator rules in service | [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | Set | StatusCode, Ok, NotFound, CreatedAtAction, Conflict, NoContent, BadRequest | Approved feature/internal support |
| POST | /api/ratings/bookings/{bookingId:int} | [RideRatingsController.cs:62](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:62>); RideRatingsController.SubmitRating | bookingId: Int32, request: SubmitRideRatingDto | JWT + current AuthSession; owner/participant/creator rules in service | [RatingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/RatingService.cs>) | RideBookings, RideShares, Users, Ratings | Unauthorized, BadRequest, NotFound, Ok, CreatedAtAction, Conflict, StatusCode | Approved feature/internal support |
| POST | /api/ride-requests | [RideRequestController.cs:38](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:38>); RideRequestController.Create | request: CreateRideRequestDto | JWT + current AuthSession; owner/participant/creator rules in service | [RideRequestService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs>) | Set | CreatedAtAction, BadRequest, Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/rider/trip-plans | [RiderTripPlanController.cs:36](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:36>); RiderTripPlanController.CreateTripPlan | request: CreateTripPlanDto | JWT + current AuthSession; owner/participant/creator rules in service | [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>) | Users, Set, IndividualRiderFlexibilityEnabled | CreatedAtAction, Ok, NotFound, Unauthorized, StatusCode | Approved feature/internal support |
| POST | /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/arrive | [RideLifecycleController.cs:44](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:44>); RideLifecycleController.Arrive | rideId: Int32, bookingId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideLifecycleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs>), [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>) | Set, Users | Unauthorized, Ok, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/drop-off | [RideLifecycleController.cs:54](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:54>); RideLifecycleController.Dropoff | rideId: Int32, bookingId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideLifecycleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs>), [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>) | Set, Users | Unauthorized, Ok, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/no-show | [RideLifecycleController.cs:59](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:59>); RideLifecycleController.NoShow | rideId: Int32, bookingId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideLifecycleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs>), [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>) | Set, Users | Unauthorized, Ok, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/pickup | [RideLifecycleController.cs:49](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:49>); RideLifecycleController.Pickup | rideId: Int32, bookingId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideLifecycleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs>), [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>) | Set, Users | Unauthorized, Ok, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/rides/{rideId:int}/lifecycle/complete | [RideLifecycleController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:39>); RideLifecycleController.Complete | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideLifecycleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs>), [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>) | Set, Users | Unauthorized, Ok, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/rides/{rideId:int}/lifecycle/start | [RideLifecycleController.cs:34](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:34>); RideLifecycleController.Start | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideLifecycleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs>), [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>) | Set, Users | Unauthorized, Ok, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/rides/{rideId:int}/tracking/driver-stops/{stopId:int}/complete | [PickupEtaController.cs:51](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:51>); PickupEtaController.CompleteDriverStop | rideId: Int32, stopId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [PickupEtaService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Compatibility only; active Flutter does not call |
| POST | /api/rides/{rideId:int}/tracking/location | [RideTrackingController.cs:60](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:60>); RideTrackingController.UpdateLocation | rideId: Int32, request: LocationUpdateDto | JWT + current AuthSession; owner/participant/creator rules in service | [RideTrackingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/rides/{rideId:int}/tracking/navigation/process | [RideNavigationController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideNavigationController.cs:26>); RideNavigationController.Process | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [RideNavigationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/rides/{rideId:int}/tracking/pickup-eta/refresh | [PickupEtaController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:27>); PickupEtaController.Refresh | rideId: Int32 | JWT + current AuthSession; owner/participant/creator rules in service | [PickupEtaService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |
| POST | /api/routing/routes | [RoutingController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs:39>); RoutingController.GetRoutes | request: RouteRequestDto | JWT + current AuthSession; owner/participant/creator rules in service | [PlannedStopRouteService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/PlannedStopRouteService.cs>), [OsrmRoutingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/OsrmRoutingService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Ok, BadRequest, StatusCode | Approved feature/internal support |
| POST | /api/safety/rides/{rideId:int}/issues | [SafetyController.cs:14](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:14>); SafetyController.Report | rideId: Int32, input: IssueRequestDto | JWT + current AuthSession; owner/participant/creator rules in service | [EmergencyService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs>) | RideShares, RideBookings, EmergencyContacts, RideEvents, IssueReports | Ok, Unauthorized | Approved feature/internal support |
| POST | /api/safety/rides/{rideId:int}/shares | [JourneySharingController.cs:12](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:12>); JourneySharingController.Create | rideId: Int32, input: CreateJourneyShareDto | JWT + current AuthSession; owner/participant/creator rules in service | [RideSharingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs>) | RideShares, RideBookings, ShareRides, RideLiveStatuses | Unauthorized, Ok, NoContent | Approved feature/internal support |
| POST | /api/safety/rides/{rideId:int}/sos | [SafetyController.cs:12](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:12>); SafetyController.Sos | rideId: Int32, input: SosRequestDto | JWT + current AuthSession; owner/participant/creator rules in service | [EmergencyService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs>) | RideShares, RideBookings, EmergencyContacts, RideEvents, IssueReports | Ok, Unauthorized | Approved feature/internal support |
| POST | /api/safety/shared-journeys/read | [JourneySharingController.cs:32](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:32>); JourneySharingController.Read | input: ReadJourneyShareDto | Anonymous with validation/rate limits where configured | [RideSharingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs>) | RideShares, RideBookings, ShareRides, RideLiveStatuses | Unauthorized, Ok, NoContent | Approved feature/internal support |
| PUT | /api/driver/rides/{rideId:int} | [DriverRideController.cs:161](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:161>); DriverRideController.UpdateRide | rideId: Int32, request: UpdateRideRequestDto | JWT + current AuthSession; owner/participant/creator rules in service | [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>), [CostEstimationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs>) | RideShares, Set, RideSeats, Stopovers, JourneyPreferences, DriverDocuments, Preferences | Unauthorized, BadRequest, Ok, CreatedAtAction, NotFound, StatusCode, Conflict | P1 excluded-edit path still active |
| PUT | /api/driver/vehicles/{vehicleId:int} | [DriverVehiclesController.cs:85](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:85>); DriverVehiclesController.UpdateVehicle | vehicleId: Int32, request: UpdateVehicleDto | JWT + current AuthSession; owner/participant/creator rules in service | [DriverVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs>) | VehicleManagementEnabled, Vehicles, RideShares | Unauthorized, Ok, BadRequest, NotFound, NoContent, Conflict, StatusCode | Approved feature/internal support |
| PUT | /api/groups/{groupId:int} | [GroupsController.cs:34](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:34>); GroupsController.Update | groupId: Int32, input: CreateGroupDto | JWT + current AuthSession; owner/participant/creator rules in service | [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | Set | Ok, NoContent, Unauthorized, StatusCode, BadRequest, Conflict | Approved feature/internal support |
| PUT | /api/Profile/driver/preferences | [ProfileController.cs:553](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:553>); ProfileController.SaveDriverPreferences | request: SaveDriverPreferencesDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| PUT | /api/Profile/email | [ProfileController.cs:209](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:209>); ProfileController.UpdateEmail | request: UpdateEmailDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| PUT | /api/Profile/emergency-contacts/{contactId:int} | [ProfileController.cs:145](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:145>); ProfileController.UpdateEmergencyContact | contactId: Int32, request: AddEmergencyContactDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| PUT | /api/Profile/mode | [ProfileController.cs:52](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:52>); ProfileController.UpdateMode | request: UpdateModeDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| PUT | /api/Profile/password | [ProfileController.cs:385](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:385>); ProfileController.ChangePassword | request: ChangePasswordDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| PUT | /api/Profile/personal | [ProfileController.cs:68](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:68>); ProfileController.UpdatePersonalInfo | request: UpdatePersonalInfoDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| PUT | /api/Profile/phone | [ProfileController.cs:260](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:260>); ProfileController.UpdatePhoneNumber | request: UpdatePhoneNumberDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| PUT | /api/Profile/photo | [ProfileController.cs:434](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:434>); ProfileController.UploadProfilePhoto | image: IFormFile | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| PUT | /api/Profile/rider/preferences | [ProfileController.cs:509](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:509>); ProfileController.SaveRiderPreferences | request: SaveRiderPreferencesDto | JWT + current AuthSession; owner/participant/creator rules in service | [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | local SQLite/static/OSRM/delegated; inspect linked method | Unauthorized, NotFound, Ok, NoContent, BadRequest, Conflict, Created, StatusCode | Approved feature/internal support |
| PUT | /api/profile/saved-locations/{id:int} | [SavedPlacesController.cs:38](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:38>); SavedPlacesController.UpdateLocation | id: Int32, input: SavedLocationInput | JWT + current AuthSession; owner/participant/creator rules in service | [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | Set | StatusCode, Ok, NotFound, CreatedAtAction, Conflict, NoContent, BadRequest | Approved feature/internal support |
| PUT | /api/profile/saved-routes/{id:int} | [SavedPlacesController.cs:66](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:66>); SavedPlacesController.UpdateRoute | id: Int32, input: SavedRouteInput | JWT + current AuthSession; owner/participant/creator rules in service | [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | Set | StatusCode, Ok, NotFound, CreatedAtAction, Conflict, NoContent, BadRequest | Approved feature/internal support |
| PUT | /api/rider/trip-plans/{tripPlanId:int} | [RiderTripPlanController.cs:110](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:110>); RiderTripPlanController.UpdateTripPlan | tripPlanId: Int32, request: CreateTripPlanDto | JWT + current AuthSession; owner/participant/creator rules in service | [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>) | Users, Set, IndividualRiderFlexibilityEnabled | CreatedAtAction, Ok, NotFound, Unauthorized, StatusCode | P1 excluded-edit path still active |
| PUT | /api/rides/{rideId:int}/tracking/sharing | [RideTrackingController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:37>); RideTrackingController.SetSharing | rideId: Int32, request: LocationSharingDto | JWT + current AuthSession; owner/participant/creator rules in service | [RideTrackingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs>) | Set | Ok, Unauthorized, StatusCode, Conflict | Approved feature/internal support |

## All production classes, interfaces, models, validators and helpers

| Source | Class/interface | Methods | Direct persistence dependencies | Transactions | Concurrency |
| --- | --- | --- | --- | --- | --- |
| [SignalRUserIdProvider.cs](<D:/fyp_Humrah/fyp_Humrah/Authentication/SignalRUserIdProvider.cs>) | SignalRUserIdProvider | GetUserId | none directly / delegated | no direct transaction | locks delegated/not required |
| [SignupBusinessLogic.cs](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Authentication/SignupBusinessLogic.cs>) | SignupBusinessLogic | Validate, Fail, NormalizePhone | none directly / delegated | no direct transaction | locks delegated/not required |
| [DistanceCalculator.cs](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Geospatial/DistanceCalculator.cs>) | DistanceCalculator | IsValidCoordinate, ToRadians, CalculateMeters | none directly / delegated | no direct transaction | locks delegated/not required |
| [NavigationProgressCalculator.cs](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Matching/NavigationProgressCalculator.cs>) | NavigationProjection, NavigationProgressCalculator | Rad, Valid, Length, GetLength, Project | none directly / delegated | no direct transaction | locks delegated/not required |
| [PointToRouteCalculator.cs](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Matching/PointToRouteCalculator.cs>) | PointToRouteCalculator | ToRadians, FindOrderedMatch, ProjectOnSegment | none directly / delegated | no direct transaction | locks delegated/not required |
| [PreferenceCompatibilityCalculator.cs](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Matching/PreferenceCompatibilityCalculator.cs>) | PreferenceCompatibilityCalculator | AreCompatible, IsGroupCompatible, ResolveBooleanAgreement | none directly / delegated | no direct transaction | locks delegated/not required |
| [RoutePath.cs](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Matching/RoutePath.cs>) | RoutePath | RoutePath, Create, PointAt, Slice, IsPointNear, CoveragePercent | none directly / delegated | no direct transaction | locks delegated/not required |
| [VisualGuidanceCalculator.cs](<D:/fyp_Humrah/fyp_Humrah/BusinessLogic/Matching/VisualGuidanceCalculator.cs>) | VisualGuidanceCalculator, StepPosition, RouteLayout | IsValid, HasPassedPendingStop, CountPassedDriverWaypoints, Calculate, ToStepProgress, RemainingFraction, BuildLayout, Length, ValidatePoint, Meters, StopInstruction, Instruction, Icon | none directly / delegated | no direct transaction | locks delegated/not required |
| [AuthController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs>) | AuthController | Signup, GetCurrentUser, Login | none directly / delegated | no direct transaction | locks delegated/not required |
| [AuthSessionsController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs>) | AuthSessionsController | AuthSessionsController, Refresh, List, Logout, LogoutAll, Revoke, Generate, Reset | none directly / delegated | no direct transaction | locks delegated/not required |
| [BookingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs>) | BookingController | AcceptRequest, GetMyBookings, GetBooking, CancelBooking, ExecuteAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverDocumentsController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs>) | DriverDocumentsController | GetMyDocuments, GetDocumentById, GetDocumentFile | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverFinancialSummaryController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverFinancialSummaryController.cs>) | DriverFinancialSummaryController | GetFinances | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverRideController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs>) | DriverRideController | EstimateCost, PublishRide, GetMyRides, GetRideById, UpdateRide, CancelRide, ExecuteAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverVehiclesController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs>) | DriverVehiclesController | GetMyVehicles, GetVehicleById, UpdateVehicle, Register, ChangeState, Documents, UploadDocument, Managed | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverVerificationController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs>) | DriverVerificationController | Submit, GetStatus | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupsController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs>) | GroupsController | Create, Mine, Get, Update, Leave, Remove, Deactivate, Invite, Invitations, Accept, Reject, CreateRoute, Routes, DeactivateRoute, CreateSchedule, Schedules, DeactivateSchedule, Occurrences, Execute | none directly / delegated | no direct transaction | locks delegated/not required |
| [JourneySharingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs>) | JourneySharingController | JourneySharingController, Create, List, Revoke, Read, Viewer | none directly / delegated | no direct transaction | locks delegated/not required |
| [LocationsController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs>) | LocationsController | Search, ReverseGeocode | none directly / delegated | no direct transaction | locks delegated/not required |
| [NotificationController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs>) | NotificationController | Get, GetUnreadCount, GetById, Acknowledge, MarkRead, MarkAllRead, ExecuteAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [PickupEtaController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs>) | PickupEtaController | Refresh, Get, CompleteDriverStop, ExecuteAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [ProfileActivityController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileActivityController.cs>) | ProfileActivityController | GetRiderActivity, GetDriverActivity | none directly / delegated | no direct transaction | locks delegated/not required |
| [ProfileController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs>) | ProfileController | GetMyProfile, GetMode, UpdateMode, UpdatePersonalInfo, GetEmergencyContacts, AddEmergencyContact, UpdateEmergencyContact, DeleteEmergencyContact, SetPrimaryEmergencyContact, ContactResponse, UpdateEmail, UpdatePhoneNumber, AddEmail, AddPhone, ChangePassword, UploadProfilePhoto, GetProfilePhoto, GetRiderPreferences, SaveRiderPreferences, GetDriverPreferences, SaveDriverPreferences, GetDriverJourneyPreferences | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideLifecycleController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs>) | RideLifecycleController | GetState, Start, Complete, Arrive, Pickup, Dropoff, NoShow, ExecuteAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideMatchingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs>) | RideMatchingController | FindRides, FindRiders, ExecuteAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideMessagingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs>) | RideMessagingController | GetConversations, GetMessages, Send, MarkRead, ExecuteAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideNavigationController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideNavigationController.cs>) | RideNavigationController | Process, Get, ExecuteAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideRatingsController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs>) | RideRatingsController | GetMyRatingStatus, SubmitRating | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideRequestController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs>) | RideRequestController | Create, GetMyRequests, GetById, Preview, Reject, Cancel, ExecuteAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [RiderTripPlanController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs>) | RiderTripPlanController | CreateTripPlan, GetMyTripPlans, GetTripPlanById, UpdateTripPlan, CancelTripPlan, ExecuteAsync, GetSmokingPreference | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideTrackingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs>) | RideTrackingController | SetSharing, UpdateLocation, GetTracking, ExecuteAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [RoutingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs>) | RoutingController | GetLimits, GetRoutes | none directly / delegated | no direct transaction | locks delegated/not required |
| [SafetyController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs>) | SafetyController | SafetyController, Identity, Sos, Report, MyIssues | none directly / delegated | no direct transaction | locks delegated/not required |
| [SavedPlacesController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs>) | SavedPlacesController | SavedPlacesController, Limit, Disabled, RouteView, Locations, Location, CreateLocation, UpdateLocation, SaveLocation, DeleteLocation, Routes, RouteById, CreateRoute, UpdateRoute, SaveRoute, DeleteRoute | none directly / delegated | no direct transaction | locks delegated/not required |
| [TilesController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/TilesController.cs>) | TilesController | GetTile | none directly / delegated | no direct transaction | locks delegated/not required |
| [customDbContext.cs](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.cs>) | customDbContext | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [customDbContext.SavedPlaces.cs](<D:/fyp_Humrah/fyp_Humrah/Data/customDbContext.SavedPlaces.cs>) | customDbContext | ConfigureSavedPlaces | none directly / delegated | no direct transaction | locks delegated/not required |
| [HumrahIdentityDbContext.cs](<D:/fyp_Humrah/fyp_Humrah/Data/HumrahIdentityDbContext.cs>) | HumrahIdentityDbContext | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [SignupEmergencyContact.cs](<D:/fyp_Humrah/fyp_Humrah/Data/IdentityEntities/SignupEmergencyContact.cs>) | SignupEmergencyContact | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [MessageModelCacheKeyFactory.cs](<D:/fyp_Humrah/fyp_Humrah/Data/MessageModelCacheKeyFactory.cs>) | MessageModelCacheKeyFactory | Create | GetType, MessageIdempotencyEnabled, VehicleManagementEnabled, JourneySharingEnabled, IndividualRiderFlexibilityEnabled | no direct transaction | locks delegated/not required |
| [EmergencyContactRequestDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/EmergencyContactRequestDto.cs>) | EmergencyContactRequestDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [LoginRequestDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/LoginRequestDto.cs>) | LoginRequestDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [SignupRequestDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/SignupRequestDto.cs>) | SignupRequestDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [AcceptBookingDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Booking/AcceptBookingDto.cs>) | AcceptBookingDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [BookingResponseDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Booking/BookingResponseDto.cs>) | BookingResponseDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [CostAllocationDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostAllocationDto.cs>) | PassengerCostInputDto, CostSegmentDto, PassengerCostDto, CostAllocationResultDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [CostSharingOptions.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostSharingOptions.cs>) | CostSharingOptions | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverFinancialSummaryDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/DriverFinancialSummaryDto.cs>) | DriverFinancialSummaryDto, DriverPassengerContributionDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [FareQuoteDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/FareQuoteDto.cs>) | FareQuoteDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [JourneyCostEstimateDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/JourneyCostEstimateDto.cs>) | JourneyCostEstimateDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverDocumentDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverDocuments/DriverDocumentDto.cs>) | DriverDocumentDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverRideResponseDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/DriverRideResponseDto.cs>) | DriverRideResponseDto, RideStopoverResponseDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [PublishRideRequestDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/PublishRideRequestDto.cs>) | PublishRideRequestDto, DriverStopoverDto, RidePreferenceInputDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverVerificationRequestDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverVerification/DriverVerificationRequestDto.cs>) | DriverVerificationRequestDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverVerificationStatusDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverVerification/DriverVerificationStatusDto.cs>) | DriverVerificationStatusDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupDtos.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs>) | CreateGroupDto, GroupDto, GroupMemberDto, GroupInviteDto, GroupInvitationDto, GroupStopDto, CreateGroupRouteDto, GroupRouteDto, CreateGroupScheduleDto, GroupScheduleDto, GroupOccurrenceDto, GroupOccurrenceRideDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [LocationDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Locations/LocationDto.cs>) | LocationDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [MatchingOptions.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/MatchingOptions.cs>) | MatchingOptions | GetEffectiveRiderFlexibilityMeters | none directly / delegated | no direct transaction | locks delegated/not required |
| [MatchScoreCalculator.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/MatchScoreCalculator.cs>) | MatchScoreCalculator | Calculate | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideMatchDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/RideMatchDto.cs>) | RideMatchDto, RideMatchingResponseDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RouteProjectionDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/RouteProjectionDto.cs>) | RouteProjectionDto, OrderedRouteMatchDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [MessageIdempotencyOptions.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/MessageIdempotencyOptions.cs>) | MessageIdempotencyOptions | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideMessageDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/RideMessageDto.cs>) | SendRideMessageDto, MarkMessagesReadDto, RideMessageDto, RideMessagePageDto, ConversationDto, ConversationPageDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [NotificationDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Notifications/NotificationDto.cs>) | NotificationDto, NotificationPageDto, CreateNotificationDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [NotificationOptions.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Notifications/NotificationOptions.cs>) | NotificationOptions | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [AddEmergencyContactDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/AddEmergencyContactDto.cs>) | AddEmergencyContactDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [AddEmergencyContactResult.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/AddEmergencyContactResult.cs>) | empty legacy file | AddEmergencyContactResult | none directly / delegated | no direct transaction | locks delegated/not required |
| [ChangePasswordDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/ChangePasswordDto.cs>) | ChangePasswordDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverEligibilityDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/DriverEligibilityDto.cs>) | DriverEligibilityDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverPreferenceDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/DriverPreferenceDto.cs>) | DriverPreferenceDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [EmergencyContactDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/EmergencyContactDto.cs>) | EmergencyContactDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [MyProfileDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/MyProfileDto.cs>) | MyProfileDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [PakistaniEmergencyPhoneAttribute.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/PakistaniEmergencyPhoneAttribute.cs>) | PakistaniEmergencyPhoneAttribute | IsValid | none directly / delegated | no direct transaction | locks delegated/not required |
| [ProfileCompletionDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/ProfileCompletionDto.cs>) | ProfileCompletionDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RiderPreferenceDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/RiderPreferenceDto.cs>) | RiderPreferenceDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [SaveDriverPreferencesDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/SaveDriverPreferencesDto.cs>) | SaveDriverPreferencesDto, DriverPreferenceValueDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [SaveRiderPreferencesDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/SaveRiderPreferencesDto.cs>) | SaveRiderPreferencesDto, RiderPreferenceValueDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [UpdateEmailDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdateEmailDto.cs>) | UpdateEmailDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [UpdateModeDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdateModeDto.cs>) | UpdateModeDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [UpdatePersonalInfoDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdatePersonalInfoDto.cs>) | UpdatePersonalInfoDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [UpdatePhoneNumberDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdatePhoneNumberDto.cs>) | UpdatePhoneNumberDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [ActivityOverviewDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/ProfileActivity/ActivityOverviewDto.cs>) | ActivityOverviewDto, RideHistoryItemDto, ReceivedRatingDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RatingStatusDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Ratings/RatingStatusDto.cs>) | RatingStatusDto, MySubmittedRatingDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [SubmitRideRatingDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Ratings/SubmitRideRatingDto.cs>) | SubmitRideRatingDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RealtimeChangedDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RealTime/RealtimeChangedDto.cs>) | RealtimeChangedDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [JourneyTimingOptions.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/JourneyTimingOptions.cs>) | JourneyTimingOptions | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideLifecycleDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/RideLifecycleDto.cs>) | RideLifecycleDto, PassengerLifecycleDto, LifecycleVehicleDto, RideEventDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [CreateRideRequestDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideRequest/CreateRideRequestDto.cs>) | CreateRideRequestDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideRequestResponseDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideRequest/RideRequestResponseDto.cs>) | RideRequestResponseDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [CreateTripPlanDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/CreateTripPlanDto.cs>) | CreateTripPlanDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [TripPlanResponseDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/TripPlanResponseDto.cs>) | TripPlanResponseDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [LocationSharingDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/LocationSharingDto.cs>) | LocationSharingDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [LocationUpdateDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/LocationUpdateDto.cs>) | LocationUpdateDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [NavigationDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/NavigationDto.cs>) | NavigationDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [NavigationOptions.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/NavigationOptions.cs>) | NavigationOptions | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [PickupEtaDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/PickupEtaDto.cs>) | PassengerPickupEtaDto, PickupEtaDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [PickupEtaOptions.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/PickupEtaOptions.cs>) | PickupEtaOptions | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideTrackingDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/RideTrackingDto.cs>) | ParticipantLocationDto, RideTrackingDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [TrackingOptions.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/TrackingOptions.cs>) | TrackingOptions | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [VisualGuidanceDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/VisualGuidanceDto.cs>) | VisualGuidanceDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [CoordinateDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/CoordinateDto.cs>) | CoordinateDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RouteRequestDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteRequestDto.cs>) | RouteRequestDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RouteResponseDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteResponseDto.cs>) | RouteResponseDto, RouteOptionDto, RouteGeometryDto, RouteLegDto, RouteWaypointDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RouteStepDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteStepDto.cs>) | RouteStepDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [SafetyDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Safety/SafetyDto.cs>) | SosRequestDto, IssueRequestDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [UpdateVehicleDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/UpdateVehicleDto.cs>) | UpdateVehicleDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [VehicleDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleDto.cs>) | VehicleDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [VehicleManagementDto.cs](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleManagementDto.cs>) | VehicleManagementOptions, RegisterVehicleDto, VehicleStateDto, VehicleDocumentUploadDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [HumRahHub.cs](<D:/fyp_Humrah/fyp_Humrah/Hubs/HumRahHub.cs>) | HumRahHub | OwnUserId, OwnGroup, OnConnectedAsync, OnDisconnectedAsync, Ping, RequestSync, SyncMyDevices | none directly / delegated | no direct transaction | locks delegated/not required |
| [AccountWriteLock.cs](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/AccountWriteLock.cs>) | AccountWriteLock | AcquireAsync | Users | no direct transaction | locks delegated/not required |
| [HumrahWriteCoordinator.cs](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/HumrahWriteCoordinator.cs>) | HumrahWriteCoordinator | AcquireResourcesAsync, AcquireRideAsync, AcquireGroupAsync, LockAsync | none directly / delegated | no direct transaction | Coordinator used |
| [MainDatabaseSchemaGuard.cs](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/MainDatabaseSchemaGuard.cs>) | MainDatabaseSchemaGuard | VerifyAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [TestEnvironmentGuard.cs](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/TestEnvironmentGuard.cs>) | TestEnvironmentGuard | ConfigureAsync, RegisterSetupEvidence, GetUploadsRoot | OpenAsync, CreateCommand | no direct transaction | locks delegated/not required |
| [GlobalExceptionHandler.cs](<D:/fyp_Humrah/fyp_Humrah/Middleware/GlobalExceptionHandler.cs>) | GlobalExceptionHandler | IsDatabaseUnavailable, TryHandleAsync | RequestAborted, TraceIdentifier, Response, Request | no direct transaction | locks delegated/not required |
| [BookingPickupEstimate.cs](<D:/fyp_Humrah/fyp_Humrah/Models/BookingPickupEstimate.cs>) | BookingPickupEstimate | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverDocument.cs](<D:/fyp_Humrah/fyp_Humrah/Models/DriverDocument.cs>) | DriverDocument | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [EmergencyContact.cs](<D:/fyp_Humrah/fyp_Humrah/Models/EmergencyContact.cs>) | EmergencyContact | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [fyp_HumrahContext.cs](<D:/fyp_Humrah/fyp_Humrah/Models/fyp_HumrahContext.cs>) | fyp_HumrahContext | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupInvitation.cs](<D:/fyp_Humrah/fyp_Humrah/Models/GroupInvitation.cs>) | GroupInvitation | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupMember.cs](<D:/fyp_Humrah/fyp_Humrah/Models/GroupMember.cs>) | GroupMember | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupRoute.cs](<D:/fyp_Humrah/fyp_Humrah/Models/GroupRoute.cs>) | GroupRoute | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupRouteStop.cs](<D:/fyp_Humrah/fyp_Humrah/Models/GroupRouteStop.cs>) | GroupRouteStop | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupSchedule.cs](<D:/fyp_Humrah/fyp_Humrah/Models/GroupSchedule.cs>) | GroupSchedule | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [HumrahIdentityUser.cs](<D:/fyp_Humrah/fyp_Humrah/Models/Identity/HumrahIdentityUser.cs>) | HumrahIdentityUser | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IssueReport.cs](<D:/fyp_Humrah/fyp_Humrah/Models/IssueReport.cs>) | IssueReport | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [JourneyPreference.cs](<D:/fyp_Humrah/fyp_Humrah/Models/JourneyPreference.cs>) | JourneyPreference | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [Notification.cs](<D:/fyp_Humrah/fyp_Humrah/Models/Notification.cs>) | Notification | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [Preference.cs](<D:/fyp_Humrah/fyp_Humrah/Models/Preference.cs>) | Preference | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [Rating.cs](<D:/fyp_Humrah/fyp_Humrah/Models/Rating.cs>) | Rating | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideBooking.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RideBooking.cs>) | RideBooking | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideCostCalculation.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RideCostCalculation.cs>) | RideCostCalculation | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideEvent.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RideEvent.cs>) | RideEvent | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideGroup.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RideGroup.cs>) | RideGroup | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideLiveStatus.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RideLiveStatus.cs>) | RideLiveStatus | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideMessage.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RideMessage.cs>) | RideMessage | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideNavigationState.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RideNavigationState.cs>) | RideNavigationState | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideRequest.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RideRequest.cs>) | RideRequest | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RiderTripPlan.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RiderTripPlan.cs>) | RiderTripPlan | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideSeat.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RideSeat.cs>) | RideSeat | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideShare.cs](<D:/fyp_Humrah/fyp_Humrah/Models/RideShare.cs>) | RideShare | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [ShareRide.cs](<D:/fyp_Humrah/fyp_Humrah/Models/ShareRide.cs>) | ShareRide | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [Stopover.cs](<D:/fyp_Humrah/fyp_Humrah/Models/Stopover.cs>) | Stopover | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [User.cs](<D:/fyp_Humrah/fyp_Humrah/Models/User.cs>) | User | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [UserPreference.cs](<D:/fyp_Humrah/fyp_Humrah/Models/UserPreference.cs>) | UserPreference | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [Vehicle.cs](<D:/fyp_Humrah/fyp_Humrah/Models/Vehicle.cs>) | Vehicle | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [Program.cs](<D:/fyp_Humrah/fyp_Humrah/Program.cs>) | wrapping | data/interface/empty | Connection, Request, Exception, Principal, Fail, HttpContext, Users, Error, AuthenticateFailure, Result, Token | no direct transaction | locks delegated/not required |
| [IJwtTokenService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs>) | IJwtTokenService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [JwtTokenService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/JwtTokenService.cs>) | JwtTokenService | GenerateToken, GenerateToken, GenerateToken, Generate | none directly / delegated | no direct transaction | locks delegated/not required |
| [ILoginService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/ILoginService.cs>) | ILoginService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [LoginResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginResult.cs>) | empty legacy file | LoginResult | none directly / delegated | no direct transaction | locks delegated/not required |
| [LoginService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginService.cs>) | LoginService | LoginAsync | Users | no direct transaction | locks delegated/not required |
| [AuthSchemaGuard.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSchemaGuard.cs>) | AuthSchemaGuard | VerifyAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [AuthSessionModels.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs>) | AuthCompletionOptions, AuthSession, AuthRefreshToken, PasswordRecovery, RefreshRequest, RecoverySetupRequest, RecoveryResetRequest | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [AuthSessionService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs>) | AuthSessionService | RequireEnabled, FreshUserAsync, Response, IssueAsync, IsActiveAsync, RefreshAsync, RevokeRowsAsync, RevokeAsync, ListAsync, ChangePasswordAsync, GenerateRecoveryAsync, ResetAsync | Set | Transaction code present | Coordinator used |
| [SessionConnections.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/SessionConnections.cs>) | SessionConnections | Add, Remove, Revoke | none directly / delegated | no direct transaction | locks delegated/not required |
| [SessionHubFilter.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/SessionHubFilter.cs>) | SessionHubFilter | SessionHubFilter, ValidateAsync, InvokeMethodAsync, OnConnectedAsync, OnDisconnectedAsync | User, Abort, Context | no direct transaction | locks delegated/not required |
| [TokenSecrets.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/TokenSecrets.cs>) | TokenSecrets | Create, Hash | none directly / delegated | no direct transaction | locks delegated/not required |
| [ISignupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/ISignupService.cs>) | ISignupService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [OptionalEmailUserValidator.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/OptionalEmailUserValidator.cs>) | OptionalEmailUserValidator | ValidateAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [SignupResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupResult.cs>) | empty legacy file | SignupResult | none directly / delegated | no direct transaction | locks delegated/not required |
| [SignupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupService.cs>) | SignupService | SignupAsync | Users, SignupEmergencyContacts | Transaction code present | locks delegated/not required |
| [BookingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs>) | BookingService, mein | AcceptRequestAsync, GetMyBookingsAsync, GetByIdAsync, CancelAsync, LockRideAsync, ValidateDriverAsync, ValidateActiveJourney, ValidateRoutePositions, AddPassengerStops, RecalculateCostsAsync, TouchRide, ReadAgreement, ReadAgreementForDisplay, SameAgreement, AsUtc | Set | Transaction code present | Coordinator used |
| [IBookingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs>) | IBookingService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IRideRequestService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs>) | IRideRequestService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideRequestService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs>) | RideRequestService, mein | CreateAsync, GetMyRequestsAsync, GetByIdAsync, PreviewAsync, RejectAsync, CancelAsync, ChangePendingStatusAsync, SameAgreement, ReadAgreement, ReadAgreementForDisplay, GetRecipientId, GetEffectiveStatus, MapResponse, ReadCoordinate, ReadUtcTime | Set | Transaction code present | Coordinator used |
| [ISeatAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/ISeatAllocationService.cs>) | ISeatAllocationService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [SeatAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/SeatAllocationService.cs>) | SeatAllocationService | GetAvailableSeatsAsync, AllocateAsync, ReleaseAsync, EnsureTransaction | Set | no direct transaction | locks delegated/not required |
| [EmergencyService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs>) | EmergencyService | AuthorizeAsync, SosResponseAsync, SosAsync, ReportAsync, GetReportsAsync | RideShares, RideBookings, EmergencyContacts, RideEvents, IssueReports | Transaction code present | Coordinator used |
| [IEmergencyService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/IEmergencyService.cs>) | IEmergencyService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IMessagingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs>) | IRideMessagingService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [MessageIdempotencyPolicy.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessageIdempotencyPolicy.cs>) | MessageIdempotencyPolicy | Validate, ValidateRetry, SqlErrorNumber, IsIdentifierConflict | none directly / delegated | no direct transaction | locks delegated/not required |
| [MessageSchemaGuard.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessageSchemaGuard.cs>) | MessageSchemaGuard | VerifyAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [MessagingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs>) | RideMessagingService | GetConversationsAsync, GetMessagesAsync, SendAsync, FindRetryAsync, SendOnceAsync, MarkReadAsync, ChatQuery, LockRideAsync, GetBookingAsync, HasHistoryAccess, CanSend, ValidatePage, Map, AsUtc | Set, MessageIdempotencyEnabled, RideMessages | Transaction code present | Coordinator used |
| [INotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs>) | INotificationService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [NotificationDeliveryWorker.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationDeliveryWorker.cs>) | NotificationDeliveryWorker, DeliveryAttempt | ReserveAsync, DeliverAsync, ExpireAttemptsAsync | Set | Transaction code present | locks delegated/not required |
| [NotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs>) | NotificationService | EnqueueAsync, GetAsync, GetByIdAsync, GetUnreadCountAsync, AcknowledgeAsync, MarkReadAsync, UpdateAsync, MarkAllReadAsync, ConfirmReceipt, Map, Utc | Set | Transaction code present | locks delegated/not required |
| [RideNotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/RideNotificationService.cs>) | RideNotificationService | RequestAsync, BookingConfirmedAsync, BookingCancelledAsync, RideCancelledAsync, LifecycleAsync, FareFinalizedAsync, PickupEstimateAsync, AddAsync | Set | no direct transaction | locks delegated/not required |
| [RideReminderService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/RideReminderService.cs>) | RideReminderService | GenerateAsync, GenerateForRideAsync, AddReminderAsync | Set | Transaction code present | Coordinator used |
| [IRatingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/IRatingService.cs>) | IRideRatingService | SubmitRatingResult | none directly / delegated | no direct transaction | locks delegated/not required |
| [RatingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/RatingService.cs>) | RideRatingService | GetMyRatingStatusAsync, SubmitRatingAsync | RideBookings, RideShares, Users, Ratings | no direct transaction | locks delegated/not required |
| [IRealtimeService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RealTime/IRealtimeService.cs>) | IRealtimeService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RealtimeService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RealTime/RealtimeService.cs>) | RealtimeService | RequestChangedAsync, BookingChangedAsync, LifecycleChangedAsync, TrackingChangedAsync, PickupEtaChangedAsync, NavigationChangedAsync, UserChangedAsync, AddId, PublishAsync | Set | no direct transaction | locks delegated/not required |
| [IRideSharingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs>) | IRideSharingService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [JourneyShare.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/JourneyShare.cs>) | JourneyShareOptions, CreateJourneyShareDto, ReadJourneyShareDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [JourneyShareSchemaGuard.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/JourneyShareSchemaGuard.cs>) | JourneyShareSchemaGuard | VerifyAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideSharingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs>) | RideSharingService | RideSharingService, Enabled, CreateAsync, RevokeAsync, ListAsync, ReadAsync | RideShares, RideBookings, ShareRides, RideLiveStatuses | Transaction code present | Coordinator used |
| [IPickupEtaService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs>) | IPickupEtaService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IRideNavigationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideNavigationService.cs>) | IRideNavigationService | GetAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [IRideTrackingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideTrackingService.cs>) | IRideTrackingService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [PickupEtaService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs>) | PickupEtaService, mein, EtaSnapshot, EtaPrediction | RefreshAsync, CaptureAsync, if, CalculatePredictions, SavePredictionsAsync, GetAsync, if, CompleteDriverStopAsync, ReadDriverLocationAsync, HasFreshGps, ReadCoordinate, LockRideAsync, EnsureDriver, EnsureInProgress, AsUtc | Set | Transaction code present | Coordinator used |
| [RemainingRideStops.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RemainingRideStops.cs>) | RemainingRideStops | LoadAsync, InvalidateEstimatesAsync, ClearNavigationProgressAsync, RemoveNavigationAsync, ReorderAsync, InvalidStops | Set | no direct transaction | locks delegated/not required |
| [RideNavigationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs>) | RideNavigationService, RouteSnapshot | ProcessAsync, CaptureAsync, ProcessFixAsync, InstallRouteAsync, MarkFailureAsync, GetAsync, ValidateRoute, ReadRoute, GetRouteProgress, SetProgress, MatchesSnapshot, SameRideVersion, ReadDriverAsync, HasFreshGps, ReadCoordinate, ReadLockedRideAsync, LockRideAsync, if, DetachInputs, InvalidRoute, AsUtc | Set | Transaction code present | Coordinator used |
| [RideTrackingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs>) | RideTrackingService | SetSharingAsync, UpdateLocationAsync, GetTrackingAsync, ValidateParticipantAsync, CanTrackRider, FindStatusAsync, ValidateLocation, UpdateTravelStatus, ClearLocation, MapLocation, LockRideAsync, AsUtc | Set | Transaction code present | Coordinator used |
| [CostAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostAllocation/CostAllocationService.cs>) | CostAllocationService | Allocate, Money, FloorMoney | none directly / delegated | no direct transaction | locks delegated/not required |
| [ICostAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostAllocation/ICostAllocationService.cs>) | ICostAllocationService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [CostEstimationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs>) | CostEstimationService | EstimateJourneyCost, EstimateJourneyCostDetails, QuoteAsync | Set | no direct transaction | locks delegated/not required |
| [ICostEstimationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/ICostEstimationService.cs>) | ICostEstimationService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [CostFinalizationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs>) | CostFinalizationService | CreateEstimateAsync, LockAsync, RecalculateCurrentAsync, FinalizeAsync, ApplyAmount, GetCalculationAsync, ValidatePassengerAsync, ValidateQuote, ValidateLockedCalculation, EnsureTransaction, Money | Set | no direct transaction | locks delegated/not required |
| [ICostFinalizationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/ICostFinalizationService.cs>) | ICostFinalizationService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [JourneyFareUpdater.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/JourneyFareUpdater.cs>) | JourneyFareUpdater | UpdateAsync | Set | no direct transaction | locks delegated/not required |
| [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>) | RideFareSettlementService | SettleAsync | Set | no direct transaction | locks delegated/not required |
| [DriverFinancialSummary.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/DriverFinancialSummary.cs>) | DriverFinancialSummaryService | GetAsync | Set, Users | Transaction code present | locks delegated/not required |
| [DriverDocumentService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/DriverDocumentService.cs>) | DriverDocumentService | GetMyDocumentsAsync, GetDocumentByIdAsync | DriverDocuments, VehicleManagementEnabled | no direct transaction | locks delegated/not required |
| [IDriverDocumentService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/IDriverDocumentService.cs>) | IDriverDocumentService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IPrivateFileStorageService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/FileStorage/IPrivateFileStorageService.cs>) | IPrivateFileStorageService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [PrivateFileStorageService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/FileStorage/PrivateFileStorageService.cs>) | PrivateFileStorageService | PrivateFileStorageService, SaveImageToFolderAsync, SaveImageAsync, DeleteAsync, SaveProfilePhotoAsync, DeleteProfilePhotoAsync, DeleteFileAsync, IsValidStoredFileName | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/Group/GroupService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IGroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/Group/IGroupService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupInvitationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupInvitation/GroupInvitationService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IGroupInvitationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupInvitation/IGroupInvitationService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupRouteService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupRoute/GroupRouteService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IGroupRouteService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupRoute/IGroupRouteService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupScheduleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupSchedule/GroupScheduleService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IGroupScheduleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/GroupSchedule/IGroupScheduleService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>) | GroupRideAccessService | MatchSnapshot, PrepareMatchAsync, RecheckMatchAsync, PreparePublicRoutesAsync, RecheckPublicMatchAsync, VisibleRides, RequireVisibleAsync, IsVisibleAsync, VisibleRiderPlans, LockGroupForRideAsync, LockGroupRowAsync, ValidatePublishAsync | Set | no direct transaction | locks delegated/not required |
| [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>) | GroupService | CreateAsync, GetMineAsync, GetAsync, UpdateAsync, LeaveAsync, RemoveAsync, EndMembershipAsync, DeactivateAsync, LockGroupAsync, RequireMemberAsync, RequireOwnerAsync, ActiveUsersAsync, MapGroupAsync, ValidateName, HintAsync, HintManyAsync, InviteAsync, GetInvitationsAsync, RespondAsync, MapInvitationAsync, MapInvitation, CreateRouteAsync, GetRoutesAsync, MapRouteAsync, Point, ValidPoint, CreateScheduleAsync, GetSchedulesAsync, MapSchedule, DeactivateRouteAsync, DeactivateScheduleAsync, NotifyAsync, NotifyScheduleAsync, GetOccurrencesAsync | Set | Transaction code present | Coordinator used |
| [IGroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs>) | IGroupService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [ILocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/ILocationService.cs>) | ILocationService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [LocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs>) | LocationService | Search, ReverseGeocode, ReadLocation | none directly / delegated | no direct transaction | locks delegated/not required |
| [IMapTileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/IMapTileService.cs>) | IMapTileService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [MapTileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/MapTileService.cs>) | MapTileService | IsValidTile, GetTile | none directly / delegated | no direct transaction | locks delegated/not required |
| [IMatchingFilterService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/MatchingFilters/IMatchingFilterService.cs>) | IMatchingFilterService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [MatchingFilterService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/MatchingFilters/MatchingFilterService.cs>) | MatchingFilterService | GetCandidateRidesAsync, GetCompatibleAgreementAsync, IsCompatibleAsync, Reject | Set | no direct transaction | locks delegated/not required |
| [IRideMatchingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/IRideMatchingService.cs>) | IRideMatchingService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideMatchingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/RideMatchingService.cs>) | RideMatchingService | FindRidesForRiderAsync, FindRidersForDriverAsync, SortMatches | Set | no direct transaction | locks delegated/not required |
| [IRouteMatchingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RouteMatching/IRouteMatchingService.cs>) | IRouteMatchingService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RouteMatchingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RouteMatching/RouteMatchingService.cs>) | RouteMatchingService, PlannedPoint | EvaluateAsync, EvaluateWithRoutesAsync, BuildExistingPointsAsync, AddRouteAnchors, BuildMatchResult, ReadCoordinate, ToGeometryPosition, AsUtc, LogRejection | Set | no direct transaction | locks delegated/not required |
| [IProfileActivityService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/IProfileActivityService.cs>) | IProfileActivityService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [ProfileActivityService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs>) | ProfileActivityService | GetRiderActivityAsync, GetDriverActivityAsync | Users, RideBookings, RideShares, Ratings | no direct transaction | locks delegated/not required |
| [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>) | DriverRideService | PublishRideAsync, GetMyRidesAsync, GetRideByIdAsync, UpdateRideAsync, CancelRideAsync, ApplyGroupTemplateAsync, SameTemplatePoint, ValidateGroupOfferAsync, ValidateRequest, ValidateDriverAsync, ValidateVehicleAsync, ValidatePreferencesAsync, GetSelectedRouteAsync, SameGeometry, SetRideDetails, AddRideChildren, ValidateRowVersion, ValidateEditableRide, EnsureNoRideRequestsAsync, GetRideQuery, MapResponse, ReadCoordinate, PrepareDepartureTime | RideShares, Set, RideSeats, Stopovers, JourneyPreferences, DriverDocuments, Preferences | Transaction code present | Coordinator used |
| [IDriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs>) | IDriverRideService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideOperationException.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/RideOperationException.cs>) | RideOperationException | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [UpdateRideRequestDto.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/UpdateRideRequestDto.cs>) | UpdateRideRequestDto, CancelRideRequestDto | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IRideLifecycleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs>) | IRideLifecycleService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RideLifecycleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs>) | RideLifecycleService, mein | StartAsync, ArriveAsync, PickupAsync, DropoffAsync, NoShowAsync, CompleteAsync, CancelAsync, GetAsync, ChangeRideAsync, StartRideAsync, ChangePassengerAsync, CancelTripPlanBookingAsync, ApplyPassengerActionAsync, ArriveAsync, PickupAsync, EndTrackingAsync, if, DropoffAsync, NoShowAsync, CancelPassengerAsync, CanCancelBooking, RemovePassengerAsync, CompleteRideAsync, CancelRideAsync, GetNextPassengerStopAsync, EnsureNextPassengerStopAsync, GetStateAsync, AddEvent, GetEventTimeAsync, GetArrivalTimeAsync, LockRideAsync, EnsureInProgress, TouchRide, AsUtc | Set, Users | Transaction code present | Coordinator used |
| [IRiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs>) | IRiderTripPlanService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>) | RiderTripPlanService | CreateTripPlanAsync, GetMyTripPlansAsync, GetTripPlanByIdAsync, UpdateTripPlanAsync, CancelTripPlanAsync, OpenRequests, ValidateRequest, ValidatePreferencesAsync, GetSmokingPreferenceIdAsync, SetTripPlanDetails, AddPreferences, ValidateActivePlan, EnsureNoRideRequestsAsync, GetTripPlanQuery, GetEffectiveStatus, MapResponse, ReadCoordinate, ReadUtcTime, PrepareTripTiming | Users, Set, IndividualRiderFlexibilityEnabled | Transaction code present | Coordinator used |
| [IRoutingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/IRoutingService.cs>) | IRoutingService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [OsrmRoutingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/OsrmRoutingService.cs>) | OsrmRoutingService | GetRoutesAsync, ValidateCoordinate, ReadCoordinate, ReadNumber | none directly / delegated | no direct transaction | locks delegated/not required |
| [OsrmStepReader.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/OsrmStepReader.cs>) | OsrmStepReader | Read, Text, ReadPoint | none directly / delegated | no direct transaction | locks delegated/not required |
| [PlannedStopRouteService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/PlannedStopRouteService.cs>) | PlannedStopRouteService | PlannedStopRouteService, GetRoutesAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [RoutingException.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/RoutingException.cs>) | RoutingException | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>) | SavedPoint, SavedLocationInput, SavedRouteInput, SavedLocation, SavedRoute, ISavedPlacesService, SavedPlacesService | SavedPlacesService, Locations, Routes, ValidateStops, SaveLocation, SaveRoute, DeleteLocation, DeleteRoute | Set | Transaction code present | Coordinator used |
| [EmergencyContactService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/EmergencyContact/EmergencyContactService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IEmergencyContactService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/EmergencyContact/IEmergencyContactService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IPreferenceService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Preferences/IPreferenceService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [PreferenceService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Preferences/PreferenceService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [ContactChangeResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ContactChangeResult.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverPreferenceCatalog.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/DriverPreferenceCatalog.cs>) | DriverPreferenceCatalog | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverPreferenceResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/DriverPreferenceResult.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [EmailChangeResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/EmailChangeResult.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs>) | IProfileService | GetMyProfileAsync, UpdatePersonalInfoAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [JourneyPreferenceCatalog.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/JourneyPreferenceCatalog.cs>) | JourneyPreferenceCatalog | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [ModeChangeResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ModeChangeResult.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [PasswordChangeResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/PasswordChangeResult.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [PhoneUpdateResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/PhoneUpdateResult.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [ProfilePhotoFile.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfilePhotoFile.cs>) | empty legacy file | ProfilePhotoFile | none directly / delegated | no direct transaction | locks delegated/not required |
| [ProfilePhotoUploadResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfilePhotoUploadResult.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>) | ProfileService | GetMyProfileAsync, GetModeAsync, ChangeModeAsync, UpdatePersonalInfoAsync, GetEmergencyContactsAsync, AddEmergencyContactAsync, UpdateEmergencyContactAsync, DeleteEmergencyContactAsync, SetPrimaryEmergencyContactAsync, LockProfileOwnerAsync, UpdateEmailAsync, UpdatePhoneNumberAsync, AddEmailAsync, AddPhoneNumberAsync, ChangePasswordAsync, UploadProfilePhotoAsync, GetProfilePhotoAsync, GetRiderPreferencesAsync, SaveRiderPreferencesAsync, GetDriverPreferencesAsync, SaveDriverPreferencesAsync, GetDriverJourneyPreferencesAsync | none directly / delegated | Transaction code present | Coordinator used |
| [RiderPreferenceCatalog.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/RiderPreferenceCatalog.cs>) | RiderPreferenceCatalog | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [RiderPreferenceResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/RiderPreferenceResult.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs>) | DriverVehicleService | GetMyVehiclesAsync, GetVehicleByIdAsync, UpdateVehicleAsync | VehicleManagementEnabled, Vehicles, RideShares | Transaction code present | Coordinator used |
| [DriverVehicleService.Management.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs>) | DriverVehicleService | RequireEnabled, OwnAccountAsync, OwnedAsync, NotInUseAsync, MapVehicle, GetManagedVehiclesAsync, RegisterAsync, ChangeStateAsync, EditManagedVehicleAsync, HasVehicleDocumentsAsync, RecalculateDriverAsync, GetVehicleDocumentsAsync, UploadDocumentAsync | VehicleManagementEnabled, Vehicles, RideShares, DriverDocuments, Users | Transaction code present | Coordinator used |
| [IDriverVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs>) | IDriverVehicleService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [VehicleEligibility.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/VehicleEligibility.cs>) | VehicleEligibility | Query, NormalizeRegistration, ValidTypeAndCapacity | VehicleManagementEnabled, Vehicles | no direct transaction | locks delegated/not required |
| [VehicleSchemaGuard.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/VehicleSchemaGuard.cs>) | VehicleSchemaGuard | VerifyAsync | none directly / delegated | no direct transaction | locks delegated/not required |
| [VehicleUpdateResult.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/VehicleUpdateResult.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [DriverVerificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs>) | DriverVerificationService | BuildVehicle, CanSubmitAsync, SaveAllImagesAsync, GetStatusAsync, SubmitDriverVerificationAsync | Users, DriverDocuments, VehicleManagementEnabled, Vehicles | Transaction code present | Coordinator used |
| [IDriverVerificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/IDriverVerificationService.cs>) | IDriverVerificationService | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/VehicleManagement/IVehicleService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [VehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/VehicleManagement/VehicleService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [IVehicleVerificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/VehicleVerification/IVehicleVerificationService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |
| [VehicleVerificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/VehicleVerification/VehicleVerificationService.cs>) | empty legacy file | data/interface/empty | none directly / delegated | no direct transaction | locks delegated/not required |

## DTO/data contracts

### D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/EmergencyContactRequestDto.cs

- public class EmergencyContactRequestDto
- [Required]
- [MaxLength(100)]
- public string ContactName { get; set; } = string.Empty;
- [Required]
- [MaxLength(30)]
- public string PhoneNumber { get; set; } = string.Empty;
- [Required]
- [MaxLength(50)]
- public string Relationship { get; set; } = string.Empty;

### D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/LoginRequestDto.cs

- public class LoginRequestDto
- [System.ComponentModel.DataAnnotations.MaxLength(100)] public string? DeviceLabel { get; set; }
- [Required]
- public string Identifier { get; set; } = string.Empty;
- [Required]
- public string Password { get; set; } = string.Empty;

### D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/SignupRequestDto.cs

- public class SignupRequestDto
- [MaxLength(256)]
- public string? EmailAddress { get; set; }
- public string? PhoneNumber{ get; set; }
- [Required]
- public string Password { get; set; } = string.Empty;
- [Required]
- public string ConfirmPassword { get; set; } = string.Empty;
- [Required]
- [MaxLength(100)]
- public string FullName { get; set; } = string.Empty;
- [Required]
- [MaxLength(20)]
- public string Gender { get; set; } = string.Empty;
- [Required]

### D:/fyp_Humrah/fyp_Humrah/DTOs/Booking/AcceptBookingDto.cs

- public class AcceptBookingDto
- [Required]
- public byte[] RideRowVersion { get; set; }
- [Required]
- public decimal? MaximumAcceptedAmount { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Booking/BookingResponseDto.cs

- public class BookingResponseDto
- public int BookingId { get; set; }
- public int RequestId { get; set; }
- public int RideShareId { get; set; }
- public int TripPlanId { get; set; }
- public int DriverUserId { get; set; }
- public int RiderUserId { get; set; }
- public string BookingStatus { get; set; } = "";
- public string PickupLocation { get; set; } = "";
- public string DropoffLocation { get; set; } = "";
- public DateTimeOffset? ConfirmedAt { get; set; }
- public DateTimeOffset? ScheduledPickupAt { get; set; }
- public DateTimeOffset? PickupTime { get; set; }
- public DateTimeOffset? DropoffTime { get; set; }
- public List<int> SeatNumbers { get; set; }
- public decimal? EstimatedAmount { get; set; }
- public decimal? MaximumAcceptedAmount { get; set; }
- public decimal? LockedAmount { get; set; }
- public decimal? CurrentAmount { get; set; }
- public decimal? FinalAmount { get; set; }
- public string? CalculationStatus { get; set; }
- public string Currency { get; set; } = "PKR";
- public bool CanCancel { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostAllocationDto.cs

- public class PassengerCostInputDto
- public int TripPlanId { get; set; }
- public decimal PickupRouteKm { get; set; }
- public decimal DropoffRouteKm { get; set; }
- public int Seats { get; set; }
- public decimal? MaximumPayableAmount { get; set; }
- public class CostSegmentDto
- public decimal StartKm { get; set; }
- public decimal EndKm { get; set; }
- public decimal DistanceKm { get; set; }
- public int TotalOccupants { get; set; }
- public int RiderSeats { get; set; }
- public decimal SegmentCost { get; set; }
- public decimal Contribution { get; set; }
- public class PassengerCostDto
- public int TripPlanId { get; set; }
- public decimal SharedDistanceKm { get; set; }
- public decimal SharedJourneyAmount { get; set; }
- public decimal EligibleDetourAmount { get; set; }
- public decimal PlatformFeeAmount { get; set; }
- public decimal CapAdjustmentAmount { get; set; }
- public decimal PayableAmount { get; set; }
- public List<CostSegmentDto> Segments { get; set; }
- public class CostAllocationResultDto
- public decimal BaseJourneyCost { get; set; }
- public decimal AdditionalJourneyCost { get; set; }
- public decimal EligibleDetourCost { get; set; }
- public decimal TotalJourneyCost { get; set; }
- public decimal DriverContribution { get; set; }
- public List<PassengerCostDto> Passengers { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostSharingOptions.cs

- public class CostSharingOptions
- public decimal FuelPricePerLiter { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/DriverFinancialSummaryDto.cs

- public class DriverFinancialSummaryDto
- public int RideShareId { get; set; }
- public string RideStatus { get; set; } = "";
- public string Currency { get; set; } = "PKR";
- public decimal? BaseJourneyCost { get; set; }
- public decimal? AdditionalJourneyCost { get; set; }
- public decimal? TotalJourneyCost { get; set; }
- public decimal? PassengerContributionTotal { get; set; }
- public decimal? BaseCostBalance { get; set; }
- public decimal? ContributionCoveragePercentage { get; set; }
- public decimal? DriverContribution { get; set; }
- public decimal? NetSavings { get; set; }
- public decimal? SavingsPercentage { get; set; }
- public bool ContributionsComplete { get; set; }
- public bool IsFinalized { get; set; }
- public string CalculationState { get; set; } = "";
- public DateTimeOffset AsOfUtc { get; set; }
- public byte[] RowVersion { get; set; } =
- public class DriverPassengerContributionDto
- public int BookingId { get; set; }
- public string? RiderName { get; set; }
- public string BookingStatus { get; set; } = "";
- public decimal? LockedAmount { get; set; }
- public decimal? CurrentAmount { get; set; }
- public decimal? FinalAmount { get; set; }
- public decimal? PayableAmount { get; set; }
- public string? CalculationStatus { get; set; }
- public bool IsIncluded { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/FareQuoteDto.cs

- public class FareQuoteDto
- public decimal JourneyCostSnapshot { get; set; }
- public decimal EstimatedAmount { get; set; }
- public decimal MaximumAmount { get; set; }
- public decimal SharedDistanceKm { get; set; }
- public decimal SharedJourneyAmount { get; set; }
- public decimal EligibleDetourAmount { get; set; }
- public decimal PlatformFeeAmount { get; set; }
- public string Currency { get; set; } = "PKR";
- public List<CostSegmentDto> Segments { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/JourneyCostEstimateDto.cs

- public class JourneyCostEstimateDto
- public decimal DistanceKm { get; set; }
- public decimal JourneyCost { get; set; }
- public string Currency { get; set; } = "PKR";
- public decimal FuelPricePerLiter { get; set; }
- public decimal FuelEfficiencyKmPerLiter { get; set; }
- public decimal EstimatedFuelLiters { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/DriverDocuments/DriverDocumentDto.cs

- public class DriverDocumentDto
- public int DocumentId { get; set; }
- public int? VehicleId { get; set; }
- public string? DocumentType { get; set; }
- public string? VerificationStatus { get; set; }
- public DateOnly? ExpiryDate { get; set; }
- public DateTime? UploadedAt { get; set; }
- public string FileUrl { get; set; } = string.Empty;

### D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/DriverRideResponseDto.cs

- public class DriverRideResponseDto
- public int RideShareId { get; set; }
- public int DriverUserId { get; set; }
- public int? VehicleId { get; set; }
- public string Origin { get; set; } = "";
- public string Destination { get; set; } = "";
- public string RideMode { get; set; } = "";
- public CoordinateDto? Pickup { get; set; }
- public CoordinateDto? DropOff { get; set; }
- public decimal? RouteDistanceKm { get; set; }
- public RouteGeometryDto? Geometry { get; set; }
- public DateTime? DepartureTime { get; set; }
- public int TotalSeats { get; set; }
- public int AvailableSeats { get; set; }
- public short LuggageCapacity { get; set; }
- public decimal DetourToleranceKm { get; set; }
- public decimal? JourneyCost { get; set; }
- public string RideStatus { get; set; } = "";
- public string Visibility { get; set; } = "";
- public int? GroupId { get; set; }
- public int? GroupScheduleId { get; set; }
- public List<RideStopoverResponseDto> Stopovers { get; set; }
- public byte[] RowVersion { get; set; }
- public List<RidePreferenceInputDto> Preferences { get; set; }
- public class RideStopoverResponseDto
- public int StopoverId { get; set; }
- public string LocationName { get; set; } = "";
- public double Latitude { get; set; }
- public double Longitude { get; set; }
- public int StopOrder { get; set; }
- public decimal RouteKm { get; set; }
- public DateTime? EstimatedArrivalTime { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/PublishRideRequestDto.cs

- public class PublishRideRequestDto
- public int? GroupId { get; set; }
- public int? GroupScheduleId { get; set; }
- public string Visibility { get; set; } = "Public";
- [Range(1, int.MaxValue)]
- public int VehicleId { get; set; }
- [Required]
- public string Origin { get; set; } = "";
- [Required]
- public string Destination { get; set; } = "";
- [Required]
- public CoordinateDto? Pickup { get; set; }
- [Required]
- public CoordinateDto? DropOff { get; set; }
- [Range(0, int.MaxValue)]
- public int SelectedRouteIndex { get; set; }
- public string RideMode { get; set; } = "Scheduled";
- [Required]
- public List<double[]>? SelectedRouteCoordinates { get; set; }
- public List<DriverStopoverDto> Stopovers { get; set; }= new List<DriverStopoverDto>();
- public DateTimeOffset? DepartureTime { get; set; }
- [Range(1, int.MaxValue)]
- public int AvailableSeats { get; set; }
- [Range(0, short.MaxValue)]
- public short LuggageCapacity { get; set; }
- [Range(0, 100)]
- public decimal? DetourToleranceKm { get; set; }
- public int BaselineRouteIndex { get; set; }
- public List<RidePreferenceInputDto> Preferences { get; set; }
- public class DriverStopoverDto
- [Required]
- public string LocationName { get; set; } = "";
- [Required]
- public CoordinateDto? Location { get; set; }
- public class RidePreferenceInputDto
- [Range(1, int.MaxValue)]
- public int PreferenceId { get; set; }
- public bool? BooleanValue { get; set; }
- public int? NumberValue { get; set; }
- public bool AllowCompromise { get; set; } = false;

### D:/fyp_Humrah/fyp_Humrah/DTOs/DriverVerification/DriverVerificationRequestDto.cs

- public class DriverVerificationRequestDto
- public string? VehicleType { get; set; }
- [Required]
- public string CnicNumber { get; set; } = string.Empty;
- [Required]
- public IFormFile CnicFront { get; set; } = null!;
- [Required]
- public IFormFile CnicBack { get; set; } = null!;
- [Required]
- public IFormFile IdentityPhoto { get; set; } = null!;
- [Required]
- public string LicenseNumber { get; set; } = string.Empty;
- [Required]
- public DateTime? LicenseExpiryDate { get; set; }
- [Required]
- public IFormFile DrivingLicenseImage { get; set; } = null!;
- [Required]
- public IFormFile VehicleRegistrationDocument { get; set; } = null!;
- [Required]
- public string Make { get; set; } = string.Empty;
- [Required]
- public string Model { get; set; } = string.Empty;
- [Required]
- public short? ModelYear { get; set; }
- [Required]
- public string Color { get; set; } = string.Empty;
- [Required]
- public string RegistrationNumber { get; set; } = string.Empty;
- [Required]
- public int? PassengerCapacity { get; set; }
- [Required]
- public string? RegistrationAuthority { get; set; }
- [Required]
- public IFormFile VehicleFrontPhoto { get; set; } = null!;
- [Required]
- public IFormFile VehicleRearPhoto { get; set; } = null!;
- [Required]
- public IFormFile VehicleSidePhoto { get; set; } = null!;

### D:/fyp_Humrah/fyp_Humrah/DTOs/DriverVerification/DriverVerificationStatusDto.cs

- public class DriverVerificationStatusDto
- public bool DriverVerified { get; set; }
- public bool CanSubmit { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs

- public class CreateGroupDto
- [Required, StringLength(100)]
- public string GroupName { get; set; } = "";
- public string? Description { get; set; }
- public class GroupDto
- public int GroupId { get; set; }
- public int CreatorUserId { get; set; }
- public string GroupName { get; set; } = "";
- public string? Description { get; set; }
- public bool IsActive { get; set; }
- public bool CanManage { get; set; }
- public List<int> MemberUserIds { get; set; } = new();
- public List<GroupMemberDto> Members { get; set; } = new();
- public class GroupMemberDto
- public int UserId { get; set; }
- public string? FullName { get; set; }
- public class GroupInviteDto
- [Range(1, int.MaxValue)]
- public int ReceiverUserId { get; set; }
- public class GroupInvitationDto
- public int InvitationId { get; set; }
- public int GroupId { get; set; }
- public int SenderUserId { get; set; }
- public int ReceiverUserId { get; set; }
- public string? GroupName { get; set; }
- public string? SenderName { get; set; }
- public string Status { get; set; } = "";
- public DateTime? ExpiresAt { get; set; }
- public class GroupStopDto
- [Required, StringLength(200)]
- public string LocationName { get; set; } = "";
- [Required]
- public CoordinateDto? Location { get; set; }
- public class CreateGroupRouteDto
- [Required, StringLength(100)]
- public string RouteName { get; set; } = "";
- [Required, StringLength(200)]
- public string Origin { get; set; } = "";
- [Required, StringLength(200)]
- public string Destination { get; set; } = "";
- [Required]
- public CoordinateDto? Pickup { get; set; }
- [Required]
- public CoordinateDto? DropOff { get; set; }
- public List<GroupStopDto> Stops { get; set; } = new();
- public class GroupRouteDto : CreateGroupRouteDto
- public int GroupRouteId { get; set; }
- public int GroupId { get; set; }
- public class CreateGroupScheduleDto
- [Range(1, int.MaxValue)]
- public int GroupRouteId { get; set; }
- [Range(1, 127)]
- public int DaysOfWeekMask { get; set; }
- public TimeOnly DepartureTime { get; set; }
- public TimeOnly WindowStartTime { get; set; }
- public TimeOnly WindowEndTime { get; set; }
- public DateOnly EffectiveFrom { get; set; }
- public DateOnly? EffectiveUntil { get; set; }
- public class GroupScheduleDto : CreateGroupScheduleDto
- public int GroupScheduleId { get; set; }
- public int GroupId { get; set; }
- public class GroupOccurrenceDto
- public DateOnly LocalDate { get; set; }
- public DateTime DepartureUtc { get; set; }
- public string Status { get; set; } = "";
- public List<GroupOccurrenceRideDto> Rides { get; set; } = new();
- public class GroupOccurrenceRideDto
- public int RideShareId { get; set; }
- public int? DriverUserId { get; set; }
- public DateTime DepartureUtc { get; set; }
- public string Status { get; set; } = "";

### D:/fyp_Humrah/fyp_Humrah/DTOs/Locations/LocationDto.cs

- public class LocationDto
- public long Id { get; set; }
- public string Name { get; set; } = "";
- public string Category { get; set; } = "";
- public double Latitude { get; set; }
- public double Longitude { get; set; }
- public double? DistanceMeters { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/MatchingOptions.cs

- public class MatchingOptions
- public decimal DefaultDriverDetourKm { get; set; } = 3;
- public decimal MaximumDriverDetourKm { get; set; } = 10;
- public bool IndividualRiderFlexibilityEnabled { get; set; }
- public double RiderLocationFlexibilityMeters { get; set; } = 500;
- public double MaximumRiderLocationFlexibilityMeters { get; set; } = 2000;
- public double StopoverCorridorKm { get; set; } = 3;
- public double MaximumStopoverCorridorKm { get; set; } = 5;
- public double MaximumPlannedExtraPercent { get; set; } = 25;
- public double MaximumPlannedExtraKm { get; set; } = 20;
- public double MaximumEndpointDistanceMeters { get; set; }
- public double OverlapCorridorMeters { get; set; }
- public double MinimumOverlapPercent { get; set; }
- public double MinimumDriverRetentionPercent { get; set; }
- public double MaximumSnapDistanceMeters { get; set; }
- public int MaximumCandidates { get; set; }
- public int MaximumResults { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/MatchScoreCalculator.cs



### D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/RideMatchDto.cs

- public class RideMatchDto
- public int RideShareId { get; set; }
- public int TripPlanId { get; set; }
- public int DriverUserId { get; set; }
- public int RiderUserId { get; set; }
- public string DriverOrigin { get; set; } = "";
- public string DriverDestination { get; set; } = "";
- public string RiderOrigin { get; set; } = "";
- public string RiderDestination { get; set; } = "";
- public FareQuoteDto? Fare { get; set; }
- public double DriverRouteDistanceKm { get; set; }
- public double RiderReferenceDistanceKm { get; set; }
- public double SharedDistanceKm { get; set; }
- public double RouteOverlapPercent { get; set; }
- public string RideMode { get; set; } = "";
- public string Visibility { get; set; } = "";
- public string TripMode { get; set; } = "";
- public double PickupRouteKm { get; set; }
- public double DropOffRouteKm { get; set; }
- public double ProposedRouteDistanceKm { get; set; }
- public double TotalDetourKm { get; set; }
- public double MatchScore { get; set; }
- public byte[] RideRowVersion { get; set; }
- public class RideMatchingResponseDto
- public int CandidatesConsidered { get; set; }
- public bool CandidateLimitReached { get; set; }
- public List<RideMatchDto> Matches { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/RouteProjectionDto.cs

- public class RouteProjectionDto
- public int SegmentIndex { get; set; }
- public double Fraction { get; set; }
- public CoordinateDto Location { get; set; }
- public double DistanceFromRouteMeters { get; set; }
- public double DistanceAlongRouteMeters { get; set; }
- public class OrderedRouteMatchDto
- public RouteProjectionDto Pickup { get; set; }
- public RouteProjectionDto DropOff { get; set; }
- public double GeometryLengthMeters { get; set; }
- public double SharedGeometryDistanceMeters { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/MessageIdempotencyOptions.cs

- public class MessageIdempotencyOptions
- public bool Enabled { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/RideMessageDto.cs

- public class SendRideMessageDto
- public Guid? ClientMessageId { get; set; }
- [Required]
- public string MessageText { get; set; } = "";
- public class MarkMessagesReadDto
- [Range(1, int.MaxValue)]
- public int ThroughMessageId { get; set; }
- public class RideMessageDto
- public int MessageId { get; set; }
- public Guid? ClientMessageId { get; set; }
- public int RideShareId { get; set; }
- public int BookingId { get; set; }
- public int SenderUserId { get; set; }
- public int RecipientUserId { get; set; }
- public string MessageText { get; set; } = "";
- public DateTimeOffset? SentAt { get; set; }
- public DateTimeOffset? ReadAt { get; set; }
- public bool IsMine { get; set; }
- public class RideMessagePageDto
- public int RideShareId { get; set; }
- public int BookingId { get; set; }
- public int OtherUserId { get; set; }
- public bool CanSend { get; set; }
- public List<RideMessageDto> Items { get; set; } = new();
- public bool HasMore { get; set; }
- public int? NextBeforeId { get; set; }
- public int? LastMessageId { get; set; }
- public class ConversationDto
- public int RideShareId { get; set; }
- public int BookingId { get; set; }
- public int OtherUserId { get; set; }
- public string RideStatus { get; set; } = "";
- public string BookingStatus { get; set; } = "";
- public bool CanSend { get; set; }
- public int UnreadCount { get; set; }
- public RideMessageDto? LastMessage { get; set; }
- public class ConversationPageDto
- public List<ConversationDto> Items { get; set; } = new();
- public int? NextBeforeBookingId { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Notifications/NotificationDto.cs

- public class NotificationDto
- public int NotificationId { get; set; }
- public string Title { get; set; } = "";
- public string Message { get; set; } = "";
- public string NotificationType { get; set; } = "";
- public int? RideShareId { get; set; }
- public int? BookingId { get; set; }
- public int? RideEventId { get; set; }
- public bool IsRead { get; set; }
- public string DeliveryStatus { get; set; } = "";
- public DateTimeOffset? AcknowledgedAt { get; set; }
- public DateTimeOffset? CreatedAt { get; set; }
- public class NotificationPageDto
- public List<NotificationDto> Items { get; set; } = new();
- public int? NextBeforeId { get; set; }
- public class CreateNotificationDto
- public int UserId { get; set; }
- public string Title { get; set; } = "";
- public string Message { get; set; } = "";
- public string NotificationType { get; set; } = "";
- public string DedupKey { get; set; } = "";
- public int? RideShareId { get; set; }
- public int? BookingId { get; set; }
- public int? RideEventId { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Notifications/NotificationOptions.cs

- public class NotificationOptions
- public int PollSeconds { get; set; } = 3;
- public int BatchSize { get; set; } = 20;
- public int SendTimeoutSeconds { get; set; } = 3;
- public int[] RetrySeconds { get; set; } = Array.Empty<int>();

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/AddEmergencyContactDto.cs

- public class AddEmergencyContactDto
- [Required]
- [MaxLength(100)]
- public string ContactName { get; set; } = string.Empty;
- [Required]
- [MaxLength(30)]
- public string PhoneNumber { get; set; } = string.Empty;
- [Required]
- [MaxLength(50)]
- public string Relationship { get; set; } = string.Empty;

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/AddEmergencyContactResult.cs



### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/ChangePasswordDto.cs

- public class ChangePasswordDto
- [Required]
- public string CurrentPassword { get; set; } = string.Empty;
- [Required]
- public string NewPassword { get; set; } = string.Empty;
- [Required]
- public string ConfirmPassword { get; set; } = string.Empty;

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/DriverEligibilityDto.cs

- public class DriverEligibilityDto
- public bool DriverVerified { get; set; }
- public bool HasVerifiedVehicle { get; set; }
- public bool CanPublishRide { get; set; }
- public string Status { get; set; } = "VerificationRequired";
- public List<string> MissingRequirements { get; set; } = new();

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/DriverPreferenceDto.cs

- public class DriverPreferenceDto
- public int PreferenceId { get; set; }
- public string? PreferenceCode { get; set; }
- public string? PreferenceName { get; set; }
- public string? ValueType { get; set; }
- public bool? BooleanValue { get; set; }
- public int? NumberValue { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/EmergencyContactDto.cs

- public class EmergencyContactDto
- public int ContactId { get; set; }
- [Required]
- public string? ContactName { get; set; } = string.Empty;
- [Required]
- public string? PhoneNumber { get; set; } = string.Empty;
- [Required]
- public string? Relationship { get; set; }
- public bool? IsPrimary { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/MyProfileDto.cs

- public class MyProfileDto
- public int UserId { get; set; }
- public string? FullName { get; set; }
- public string? Email { get; set; }
- public string? PhoneNumber { get; set; }
- public string? Gender { get; set; }
- public string? CurrentMode { get; set; }
- public bool DriverVerified { get; set; }
- public bool EmailVerified { get; set; }
- public bool PhoneVerified { get; set; }
- public int EmergencyContactCount { get; set; }
- public ProfileCompletionDto ProfileCompletion { get; set; } = new();
- public DateTime? CreatedAt { get; set; }
- public string? ProfileImageUrl { get; set; }
- public DriverEligibilityDto? DriverEligibility { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/PakistaniEmergencyPhoneAttribute.cs



### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/ProfileCompletionDto.cs

- public class ProfileCompletionDto
- public int Percentage { get; set; }
- public List<string> MissingFields { get; set; } = new();

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/RiderPreferenceDto.cs

- public class RiderPreferenceDto
- public int PreferenceId { get; set; }
- public string? PreferenceCode { get; set; }
- public string? PreferenceName { get; set; }
- public string? ValueType { get; set; }
- public bool? BooleanValue { get; set; }
- public int? NumberValue { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/SaveDriverPreferencesDto.cs

- public class SaveDriverPreferencesDto
- [Required]
- public class DriverPreferenceValueDto
- public int PreferenceId { get; set; }
- public bool? BooleanValue { get; set; }
- public int? NumberValue { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/SaveRiderPreferencesDto.cs

- public class SaveRiderPreferencesDto
- public class RiderPreferenceValueDto
- public int PreferenceId { get; set; }
- public bool? BooleanValue { get; set; }
- public int? NumberValue { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdateEmailDto.cs

- public class UpdateEmailDto
- [Required]
- [MaxLength(256)]
- public string NewEmail { get; set; } = string.Empty;
- [Required]
- public string CurrentPassword { get; set; } = string.Empty;

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdateModeDto.cs

- public class UpdateModeDto
- [Required]
- [MaxLength(10)]
- public string Mode { get; set; } = "";

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdatePersonalInfoDto.cs

- public class UpdatePersonalInfoDto
- [Required]
- [MaxLength(100)]
- public string FullName { get; set; } = string.Empty;
- [MaxLength(20)]
- public string? Gender { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdatePhoneNumberDto.cs

- public class UpdatePhoneNumberDto
- [Required]
- public string NewPhoneNumber { get; set; } = string.Empty;
- [Required]
- public string CurrentPassword { get; set; } = string.Empty;

### D:/fyp_Humrah/fyp_Humrah/DTOs/ProfileActivity/ActivityOverviewDto.cs

- public class ActivityOverviewDto
- public string Role { get; set; } = string.Empty;
- public int TotalRides { get; set; }
- public int CompletedRides { get; set; }
- public int RatingCount { get; set; }
- public double? AverageRating { get; set; }
- public List<RideHistoryItemDto> History { get; set; } = new();
- public List<ReceivedRatingDto> ReceivedRatings { get; set; } = new();
- public class RideHistoryItemDto
- public int RideShareId { get; set; }
- public int? BookingId { get; set; }
- public string? Origin { get; set; }
- public string? Destination { get; set; }
- public DateTime? DepartureTime { get; set; }
- public string? Status { get; set; }
- public class ReceivedRatingDto
- public int RatingId { get; set; }
- public int? BookingId { get; set; }
- public int? Score { get; set; }
- public string? ReviewText { get; set; }
- public DateTime? CreatedAt { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Ratings/RatingStatusDto.cs

- public class RatingStatusDto
- public int BookingId { get; set; }
- public string ReviewerRole { get; set; } = string.Empty;
- public int ReviewedUserId { get; set; }
- public string ReviewedUserName { get; set; } = string.Empty;
- public bool CanRate { get; set; }
- public bool AlreadyRated { get; set; }
- public string? UnavailableReason { get; set; }
- public List<string> FeedbackOptions { get; set; } = new();
- public MySubmittedRatingDto? MyRating { get; set; }
- public class MySubmittedRatingDto
- public int RatingId { get; set; }
- public int Score { get; set; }
- public string? ReviewText { get; set; }
- public List<string> FeedbackTags { get; set; } = new();
- public DateTime? CreatedAt { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Ratings/SubmitRideRatingDto.cs

- public class SubmitRideRatingDto
- [Range(1, 5)]
- public int Score { get; set; }
- [MaxLength(1000)]
- public string? ReviewText { get; set; }
- [MaxLength(3)]
- public List<string> FeedbackTags { get; set; } = new();

### D:/fyp_Humrah/fyp_Humrah/DTOs/RealTime/RealtimeChangedDto.cs

- public class RealtimeChangedDto
- public string Resource { get; set; } = "";
- public DateTimeOffset ServerTime { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/JourneyTimingOptions.cs

- public class JourneyTimingOptions
- public int InstantDepartureMinutes { get; set; } = 5;
- public int InstantPickupWindowMinutes { get; set; } = 20;
- public int EarlyStartMinutes { get; set; } = 5;
- public int NoShowWaitMinutes { get; set; } = 5;

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/RideLifecycleDto.cs

- public class RideLifecycleDto
- public int RideShareId { get; set; }
- public int DriverUserId { get; set; }
- public string? DriverName { get; set; }
- public string? DriverProfileImageUrl { get; set; }
- public LifecycleVehicleDto? Vehicle { get; set; }
- public string RideMode { get; set; } = "";
- public string RideStatus { get; set; } = "";
- public string Origin { get; set; } = "";
- public string Destination { get; set; } = "";
- public int? NextStopId { get; set; }
- public string? NextStopType { get; set; }
- public int? NextStopOrder { get; set; }
- public bool CanCompleteDriverStop { get; set; }
- public DateTimeOffset? DepartureTime { get; set; }
- public DateTimeOffset? StartedAt { get; set; }
- public DateTimeOffset? CompletedAt { get; set; }
- public DateTimeOffset? CancelledAt { get; set; }
- public byte[] RowVersion { get; set; }
- public bool CanStart { get; set; }
- public bool CanComplete { get; set; }
- public bool CanCancel { get; set; }
- public class PassengerLifecycleDto
- public int BookingId { get; set; }
- public int RiderUserId { get; set; }
- public string? RiderName { get; set; }
- public string? RiderProfileImageUrl { get; set; }
- public List<int> SeatNumbers { get; set; } = new();
- public string BookingStatus { get; set; } = "";
- public string PickupLocation { get; set; } = "";
- public string DropoffLocation { get; set; } = "";
- public DateTimeOffset? ScheduledPickupAt { get; set; }
- public DateTimeOffset? ArrivedAt { get; set; }
- public DateTimeOffset? PickupTime { get; set; }
- public DateTimeOffset? DropoffTime { get; set; }
- public int RequestedSeats { get; set; }
- public decimal? CurrentAmount { get; set; }
- public decimal? FinalAmount { get; set; }
- public bool CanArrive { get; set; }
- public bool CanPickup { get; set; }
- public bool CanDropoff { get; set; }
- public bool CanMarkNoShow { get; set; }
- public bool CanCancel { get; set; }
- public class LifecycleVehicleDto
- public int VehicleId { get; set; }
- public string? Make { get; set; }
- public string? Model { get; set; }
- public string? Color { get; set; }
- public string? RegistrationNumber { get; set; }
- public class RideEventDto
- public int EventId { get; set; }
- public int? BookingId { get; set; }
- public string EventType { get; set; } = "";
- public DateTimeOffset? OccurredAt { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideRequest/CreateRideRequestDto.cs

- public class CreateRideRequestDto
- [Range(1, int.MaxValue)]
- public int RideShareId { get; set; }
- [Range(1, int.MaxValue)]
- public int TripPlanId { get; set; }
- [Required]
- public byte[] RideRowVersion { get; set; }
- [Required]
- public decimal? MaximumAcceptedAmount { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideRequest/RideRequestResponseDto.cs

- public class RideRequestResponseDto
- public int RequestId { get; set; }
- public int RideShareId { get; set; }
- public int TripPlanId { get; set; }
- public int DriverUserId { get; set; }
- public int RiderUserId { get; set; }
- public int InitiatedByUserId { get; set; }
- public int RecipientUserId { get; set; }
- public string RequestType { get; set; } = "";
- public string Direction { get; set; } = "";
- public string PickupLocation { get; set; } = "";
- public string DropoffLocation { get; set; } = "";
- public CoordinateDto? Pickup { get; set; }
- public CoordinateDto? DropOff { get; set; }
- public decimal? PickupRouteKm { get; set; }
- public decimal? DropoffRouteKm { get; set; }
- public int RequestedSeats { get; set; }
- public int LuggageBags { get; set; }
- public string RequestStatus { get; set; } = "";
- public DateTimeOffset? RequestedAt { get; set; }
- public decimal? EstimatedAmount { get; set; }
- public decimal? MaximumAcceptedAmount { get; set; }
- public decimal? LockedAmount { get; set; }
- public decimal? CurrentAmount { get; set; }
- public decimal? FinalAmount { get; set; }
- public string? CalculationStatus { get; set; }
- public string Currency { get; set; } = "PKR";
- public bool CanAccept { get; set; }
- public bool CanReject { get; set; }
- public bool CanCancel { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/CreateTripPlanDto.cs

- public class CreateTripPlanDto
- [Required]
- public string Origin { get; set; } = "";
- [Required]
- public string Destination { get; set; } = "";
- [Required]
- public CoordinateDto? Pickup { get; set; }
- [Required]
- public CoordinateDto? DropOff { get; set; }
- public string TripMode { get; set; } = "Scheduled";
- public DateTimeOffset? ExpiresAt { get; set; }
- [Range(1, 10)]
- public int RequiredSeats { get; set; }
- public double? RiderLocationFlexibilityMeters { get; set; }
- [Range(0, short.MaxValue)]
- public short LuggageBags { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/TripPlanResponseDto.cs

- public class TripPlanResponseDto
- public int TripPlanId { get; set; }
- public int UserId { get; set; }
- public string Origin { get; set; } = "";
- public string Destination { get; set; } = "";
- public CoordinateDto? Pickup { get; set; }
- public CoordinateDto? DropOff { get; set; }
- public DateTimeOffset? ExpiresAt { get; set; }
- public int RequiredSeats { get; set; }
- public double? RiderLocationFlexibilityMeters { get; set; }
- public short LuggageBags { get; set; }
- public string PlanStatus { get; set; } = "";
- public string TripMode { get; set; } = "";
- public DateTimeOffset? CreatedAt { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/LocationSharingDto.cs

- public class LocationSharingDto
- public int? BookingId { get; set; }
- [Required]
- public bool? Enabled { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/LocationUpdateDto.cs

- public class LocationUpdateDto
- public int? BookingId { get; set; }
- [Required]
- [Range(-90, 90)]
- public decimal? Latitude { get; set; }
- [Required]
- [Range(-180, 180)]
- public decimal? Longitude { get; set; }
- [Required]
- [Range(0.1, 10000)]
- public decimal? AccuracyMeters { get; set; }
- [Range(0, 359)]
- public short? HeadingDegrees { get; set; }
- [Range(0, 250)]
- public decimal? SpeedKmh { get; set; }
- [Required]
- public DateTimeOffset? CapturedAt { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/NavigationDto.cs

- public class NavigationDto
- public int RideShareId { get; set; }
- public string RideMode { get; set; } = "";
- public string Status { get; set; } = "WaitingForRoute";
- public bool HasFreshDriverLocation { get; set; }
- public Guid? RouteId { get; set; }
- public bool IsRouteUsable { get; set; }
- public bool IsReroutingRequired { get; set; }
- public int ConsecutiveOffRoute { get; set; }
- public double? DistanceFromRouteMeters { get; set; }
- public double? ProgressMeters { get; set; }
- public double? RemainingDistanceMeters { get; set; }
- public DateTimeOffset? CalculatedAt { get; set; }
- public DateTimeOffset? ProcessedGpsAt { get; set; }
- public DateTimeOffset ServerTime { get; set; }
- public RouteOptionDto? Route { get; set; }
- public VisualGuidanceDto? Guidance { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/NavigationOptions.cs

- public class NavigationOptions
- public double OffRouteMeters { get; set; } = 50;
- public int RequiredOffRouteFixes { get; set; } = 3;
- public int MaximumFixGapSeconds { get; set; } = 15;
- public int RerouteCooldownSeconds { get; set; } = 15;
- public double MaximumSnapDistanceMeters { get; set; } = 150;
- public double BacktrackMeters { get; set; } = 80;
- public double MinimumLookAheadMeters { get; set; } = 150;
- public double MaximumProgressSpeedMps { get; set; } = 75;

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/PickupEtaDto.cs

- public class PassengerPickupEtaDto
- public int BookingId { get; set; }
- public string BookingStatus { get; set; } = "";
- public DateTimeOffset? ScheduledPickupAt { get; set; }
- public decimal? DriverDistanceToPickupKm { get; set; }
- public short? DriverEtaToPickupMinutes { get; set; }
- public DateTimeOffset? DriverEstimatedArrivalAt { get; set; }
- public DateTimeOffset? CalculatedAt { get; set; }
- public string? EstimateMethod { get; set; }
- public bool IsEstimateAvailable { get; set; }
- public class PickupEtaDto
- public int RideShareId { get; set; }
- public string RideMode { get; set; } = "";
- public string RideStatus { get; set; } = "";
- public DateTimeOffset ServerTime { get; set; }
- public bool HasFreshDriverLocation { get; set; }
- public int? NextStopId { get; set; }
- public string? NextStopType { get; set; }
- public int? NextBookingId { get; set; }
- public bool CanCompleteDriverStop { get; set; }
- public List<PassengerPickupEtaDto> Passengers { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/PickupEtaOptions.cs

- public class PickupEtaOptions
- public int RefreshSeconds { get; set; } = 20;
- public int StaleSeconds { get; set; } = 45;
- public int PickupDwellSeconds { get; set; } = 60;
- public int DropoffDwellSeconds { get; set; } = 30;
- public int DriverStopDwellSeconds { get; set; } = 60;
- public double MaximumSnapDistanceMeters { get; set; } = 150;

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/RideTrackingDto.cs

- public class ParticipantLocationDto
- public int UserId { get; set; }
- public int? BookingId { get; set; }
- public string ParticipantRole { get; set; } = "";
- public string TravelStatus { get; set; } = "";
- public bool LocationSharingEnabled { get; set; }
- public decimal? Latitude { get; set; }
- public decimal? Longitude { get; set; }
- public decimal? AccuracyMeters { get; set; }
- public short? HeadingDegrees { get; set; }
- public decimal? SpeedKmh { get; set; }
- public decimal? RouteProgressKm { get; set; }
- public DateTimeOffset? CapturedAt { get; set; }
- public DateTimeOffset? ReceivedAt { get; set; }
- public bool IsLocationStale { get; set; }
- public bool IsAccurateForNavigation { get; set; }
- public class RideTrackingDto
- public int RideShareId { get; set; }
- public string RideMode { get; set; } = "";
- public string RideStatus { get; set; } = "";
- public DateTimeOffset ServerTime { get; set; }
- public ParticipantLocationDto? Driver { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/TrackingOptions.cs

- public class TrackingOptions
- public int StaleLocationSeconds { get; set; } = 30;
- public int MaximumFutureSeconds { get; set; } = 5;
- public decimal MaximumAccuracyMeters { get; set; } = 100;
- public decimal NavigationAccuracyMeters { get; set; } = 25;
- public int RiderEarlyTrackingMinutes { get; set; } = 30;

### D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/VisualGuidanceDto.cs

- public class VisualGuidanceDto
- public string Status { get; set; } = "Unavailable";
- public string Instruction { get; set; } = "Navigation unavailable";
- public string IconKey { get; set; } = "unavailable";
- public string RoadName { get; set; } = "";
- public string ManeuverType { get; set; } = "";
- public string Modifier { get; set; } = "";
- public int? Exit { get; set; }
- public double? DistanceToManeuverMeters { get; set; }
- public double? RemainingDrivingDistanceMeters { get; set; }
- public double? RemainingDrivingSeconds { get; set; }
- public int? NextStopoverId { get; set; }
- public int? NextBookingId { get; set; }
- public string NextStopType { get; set; } = "";
- public int? LegIndex { get; set; }
- public int? StepIndex { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/CoordinateDto.cs

- public class CoordinateDto
- public double Latitude { get; set; } = double.NaN;
- public double Longitude { get; set; } = double.NaN;

### D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteRequestDto.cs

- public class RouteRequestDto
- public CoordinateDto? Pickup { get; set; }
- public CoordinateDto? Destination { get; set; }
- public List<CoordinateDto?>? Stopovers { get; set; }
- public int BaselineRouteIndex { get; set; }
- public bool IncludeAlternatives { get; set; } = true;
- public bool IncludeSteps { get; set; } = false;

### D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteResponseDto.cs

- public class RouteResponseDto
- public double StraightLineDistanceMeters { get; set; }
- public bool AlternativesRequested { get; set; }
- public List<RouteOptionDto> Routes { get; set; }
- public List<RouteWaypointDto> Waypoints { get; set; }
- public class RouteOptionDto
- public int RouteIndex { get; set; }
- public double DistanceMeters { get; set; }
- public double DurationSeconds { get; set; }
- public RouteGeometryDto Geometry { get; set; }
- public List<RouteLegDto> Legs { get; set; }
- public class RouteGeometryDto
- public string Type { get; set; } = "LineString";
- public List<double[]> Coordinates { get; set; }
- public class RouteLegDto
- public double DistanceMeters { get; set; }
- public double DurationSeconds { get; set; }
- public List<RouteStepDto> Steps { get; set; } = new();
- public class RouteWaypointDto
- public double Latitude { get; set; }
- public double Longitude { get; set; }
- public double SnapDistanceMeters { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteStepDto.cs

- public class RouteStepDto
- public double DistanceMeters { get; set; }
- public double DurationSeconds { get; set; }
- public string Name { get; set; } = "";
- public string RoadRef { get; set; } = "";
- public string ManeuverType { get; set; } = "";
- public string Modifier { get; set; } = "";
- public int? Exit { get; set; }
- public List<double> ManeuverLocation { get; set; } = new();
- public RouteGeometryDto Geometry { get; set; } = new();

### D:/fyp_Humrah/fyp_Humrah/DTOs/Safety/SafetyDto.cs

- public class SosRequestDto
- [Required] public Guid ClientEventId { get; set; }
- public int? BookingId { get; set; }
- [MaxLength(500)] public string? Note { get; set; }
- [Range(-90,90)] public double? Latitude { get; set; }
- [Range(-180,180)] public double? Longitude { get; set; }
- public class IssueRequestDto
- public int? BookingId { get; set; }
- [Required,MaxLength(150)] public string Title { get; set; }="";
- [Required,MaxLength(2000)] public string Description { get; set; }="";

### D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/UpdateVehicleDto.cs

- public class UpdateVehicleDto
- public byte[]? RowVersion { get; set; }
- [MaxLength(10)] public virtual string? VehicleType { get; set; }
- [Required]
- [MaxLength(50)]
- public string Make { get; set; } = string.Empty;
- [Required]
- [MaxLength(50)]
- public string Model { get; set; } = string.Empty;
- [Required]
- [Range(1980, 2100)]
- public short? ModelYear { get; set; }
- [Required]
- [MaxLength(30)]
- public string Color { get; set; } = string.Empty;
- [Required]
- [Range(1, 20)]
- public int? PassengerCapacity { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleDto.cs

- public class VehicleDto
- public int VehicleId { get; set; }
- public string? VehicleType { get; set; }
- public bool? IsActive { get; set; }
- public DateTime? DeletedAt { get; set; }
- public byte[]? RowVersion { get; set; }
- public string? Make { get; set; }
- public string? Model { get; set; }
- public short? ModelYear { get; set; }
- public string? Color { get; set; }
- public string? RegistrationNumber { get; set; }
- public string? RegistrationAuthority { get; set; }
- public int? PassengerCapacity { get; set; }
- public bool IsVerified { get; set; }

### D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleManagementDto.cs

- public class VehicleManagementOptions { public bool Enabled { get; set; } }
- public class RegisterVehicleDto : UpdateVehicleDto
- [Required,MaxLength(10)] public override string? VehicleType { get; set; }="";
- [Required,MaxLength(30)] public string RegistrationNumber { get; set; }="";
- [MaxLength(100)] public string? RegistrationAuthority { get; set; }
- public class VehicleStateDto { [Required] public byte[] RowVersion { get; set; }=[]; }
- public class VehicleDocumentUploadDto
- [Required] public IFormFile File { get; set; }=null!;
- [Required] public string DocumentType { get; set; }="";
- [MaxLength(100)] public string? DocumentNumber { get; set; }

### D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/JourneyShare.cs

- public class JourneyShareOptions { public bool Enabled { get; set; } }
- public class CreateJourneyShareDto
- public int? BookingId { get; set; }
- [Range(1,1440)] public int ExpiresMinutes { get; set; }=30;
- public bool IncludeOwnLocation { get; set; }
- public class ReadJourneyShareDto { [Required,MaxLength(128)] public string Token { get; set; }=""; }

### D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/UpdateRideRequestDto.cs

- public class UpdateRideRequestDto
- [Required]
- public byte[] RowVersion { get; set; }
- public class CancelRideRequestDto
- [Required]
- public byte[] RowVersion { get; set; }
## Response contracts per compiled endpoint

Types below are the declared participating service return types invoked by each action; Task wrappers denote async execution. object/anonymous JSON and empty Task responses are intentional contracts. A service-return type does not imply every method status returns that body. Actions wrapping a result (for example unreadCount) expose their wrapper in controller source; byte/HTML endpoints are separate.

| Method | Route | Action | Service/response contract |
| --- | --- | --- | --- |
| DELETE | /api/auth/sessions/{sessionId:guid} | AuthSessionsController.Revoke | Task |
| DELETE | /api/groups/{groupId:int}/members/{memberUserId:int} | GroupsController.Remove | Task |
| DELETE | /api/Profile/emergency-contacts/{contactId:int} | ProfileController.DeleteEmergencyContact | Task<ContactChangeResult> |
| DELETE | /api/profile/saved-locations/{id:int} | SavedPlacesController.DeleteLocation | Task<bool> |
| DELETE | /api/profile/saved-routes/{id:int} | SavedPlacesController.DeleteRoute | Task<bool> |
| DELETE | /api/safety/shares/{shareId:int} | JourneySharingController.Revoke | Task |
| GET | /api/Auth/me | AuthController.GetCurrentUser | Anonymous authenticated user JSON |
| GET | /api/auth/sessions | AuthSessionsController.List | Task<object> |
| GET | /api/bookings | BookingController.GetMyBookings | Task<List<BookingResponseDto>> |
| GET | /api/bookings/{bookingId:int} | BookingController.GetBooking | Task<BookingResponseDto> |
| GET | /api/driver-verification/status | DriverVerificationController.GetStatus | Task<DriverVerificationStatusDto?> |
| GET | /api/driver/documents | DriverDocumentsController.GetMyDocuments | Task<List<DriverDocumentDto>> |
| GET | /api/driver/documents/{documentId:int} | DriverDocumentsController.GetDocumentById | Task<DriverDocumentDto?> |
| GET | /api/driver/documents/{documentId:int}/file | DriverDocumentsController.GetDocumentFile | Anonymous JSON / empty result; see action and linked service |
| GET | /api/driver/rides | DriverRideController.GetMyRides | Task<List<DriverRideResponseDto>> |
| GET | /api/driver/rides/{rideId:int} | DriverRideController.GetRideById | Task<DriverRideResponseDto?> |
| GET | /api/driver/rides/{rideId:int}/finances | DriverFinancialSummaryController.GetFinances | Anonymous JSON / empty result; see action and linked service |
| GET | /api/driver/rides/estimate | DriverRideController.EstimateCost | JourneyCostEstimateDto |
| GET | /api/driver/vehicles | DriverVehiclesController.GetMyVehicles | Task<List<VehicleDto>> |
| GET | /api/driver/vehicles/{vehicleId:int} | DriverVehiclesController.GetVehicleById | Task<VehicleDto?> |
| GET | /api/driver/vehicles/{vehicleId:int}/documents | DriverVehiclesController.Documents | Anonymous JSON / empty result; see action and linked service |
| GET | /api/groups | GroupsController.Mine | Task<List<GroupDto>> |
| GET | /api/groups/{groupId:int} | GroupsController.Get | Task<GroupDto> |
| GET | /api/groups/{groupId:int}/routes | GroupsController.Routes | Task<List<GroupRouteDto>> |
| GET | /api/groups/{groupId:int}/schedules | GroupsController.Schedules | Task<List<GroupScheduleDto>> |
| GET | /api/groups/{groupId:int}/schedules/{scheduleId:int}/occurrences | GroupsController.Occurrences | Task<List<GroupOccurrenceDto>> |
| GET | /api/groups/invitations | GroupsController.Invitations | Task<List<GroupInvitationDto>> |
| GET | /api/locations/reverse | LocationsController.ReverseGeocode | LocationDto? |
| GET | /api/locations/search | LocationsController.Search | List<LocationDto> |
| GET | /api/matching/driver/{rideId:int}/riders | RideMatchingController.FindRiders | Task<RideMatchingResponseDto> |
| GET | /api/matching/rider/{tripPlanId:int}/rides | RideMatchingController.FindRides | Task<RideMatchingResponseDto> |
| GET | /api/messages/conversations | RideMessagingController.GetConversations | Task<ConversationPageDto> |
| GET | /api/messages/rides/{rideId:int}/bookings/{bookingId:int} | RideMessagingController.GetMessages | Task<RideMessagePageDto> |
| GET | /api/notifications | NotificationController.Get | Task<NotificationPageDto> |
| GET | /api/notifications/{id:int} | NotificationController.GetById | Task<NotificationDto> |
| GET | /api/notifications/unread-count | NotificationController.GetUnreadCount | Task<int> |
| GET | /api/profile/driver/activity | ProfileActivityController.GetDriverActivity | Task<ActivityOverviewDto?> |
| GET | /api/Profile/driver/journey-preferences | ProfileController.GetDriverJourneyPreferences | Task<List<DriverPreferenceDto>> |
| GET | /api/Profile/driver/preferences | ProfileController.GetDriverPreferences | Task<List<DriverPreferenceDto>> |
| GET | /api/Profile/emergency-contacts | ProfileController.GetEmergencyContacts | Task<List<EmergencyContactDto>> |
| GET | /api/Profile/me | ProfileController.GetMyProfile | Task<MyProfileDto?> |
| GET | /api/Profile/mode | ProfileController.GetMode | Task<string?> |
| GET | /api/Profile/photo | ProfileController.GetProfilePhoto | Task<ProfilePhotoFile?> |
| GET | /api/profile/rider/activity | ProfileActivityController.GetRiderActivity | Task<ActivityOverviewDto?> |
| GET | /api/Profile/rider/preferences | ProfileController.GetRiderPreferences | Task<List<RiderPreferenceDto>> |
| GET | /api/profile/saved-locations | SavedPlacesController.Locations | Task<List<SavedLocation>> |
| GET | /api/profile/saved-locations/{id:int} | SavedPlacesController.Location | Task<List<SavedLocation>> |
| GET | /api/profile/saved-routes | SavedPlacesController.Routes | Task<List<SavedRoute>> |
| GET | /api/profile/saved-routes/{id:int} | SavedPlacesController.RouteById | Task<List<SavedRoute>> |
| GET | /api/ratings/bookings/{bookingId:int}/mine | RideRatingsController.GetMyRatingStatus | Task<RatingStatusDto?> |
| GET | /api/ride-requests | RideRequestController.GetMyRequests | Task<List<RideRequestResponseDto>> |
| GET | /api/ride-requests/{requestId:int} | RideRequestController.GetById | Task<RideRequestResponseDto> |
| GET | /api/ride-requests/{requestId:int}/preview | RideRequestController.Preview | Task<RideMatchDto> |
| GET | /api/rider/trip-plans | RiderTripPlanController.GetMyTripPlans | Task<List<TripPlanResponseDto>> |
| GET | /api/rider/trip-plans/{tripPlanId:int} | RiderTripPlanController.GetTripPlanById | Task<TripPlanResponseDto?> |
| GET | /api/rider/trip-plans/smoking-preference | RiderTripPlanController.GetSmokingPreference | Task<int> |
| GET | /api/rides/{rideId:int}/lifecycle | RideLifecycleController.GetState | Task<RideLifecycleDto> |
| GET | /api/rides/{rideId:int}/tracking | RideTrackingController.GetTracking | Task<RideTrackingDto> |
| GET | /api/rides/{rideId:int}/tracking/navigation | RideNavigationController.Get | Task<NavigationDto> |
| GET | /api/rides/{rideId:int}/tracking/pickup-eta | PickupEtaController.Get | Task<PickupEtaDto> |
| GET | /api/routing/limits | RoutingController.GetLimits | Anonymous JSON / empty result; see action and linked service |
| GET | /api/safety/issues | SafetyController.MyIssues | Task<object> |
| GET | /api/safety/shares | JourneySharingController.List | Task<object> |
| GET | /api/tiles/{zoom:int}/{x:int}/{y:int}.pbf | TilesController.GetTile | bool, byte[]? |
| GET | /journey-share | JourneySharingController.Viewer | HTML ContentResult |
| PATCH | /api/bookings/{bookingId:int}/cancel | BookingController.CancelBooking | Task |
| PATCH | /api/driver/rides/{rideId:int}/cancel | DriverRideController.CancelRide | Task<bool> |
| PATCH | /api/messages/rides/{rideId:int}/bookings/{bookingId:int}/read | RideMessagingController.MarkRead | Task |
| PATCH | /api/notifications/{id:int}/acknowledge | NotificationController.Acknowledge | Task |
| PATCH | /api/notifications/{id:int}/read | NotificationController.MarkRead | Task |
| PATCH | /api/notifications/read-all | NotificationController.MarkAllRead | Task |
| PATCH | /api/Profile/emergency-contacts/{contactId:int}/primary | ProfileController.SetPrimaryEmergencyContact | Task<ContactChangeResult> |
| PATCH | /api/ride-requests/{requestId:int}/cancel | RideRequestController.Cancel | Task |
| PATCH | /api/ride-requests/{requestId:int}/reject | RideRequestController.Reject | Task |
| PATCH | /api/rider/trip-plans/{tripPlanId:int}/cancel | RiderTripPlanController.CancelTripPlan | Task<bool> |
| POST | /api/Auth/login | AuthController.Login | Task<LoginResult> |
| POST | /api/auth/logout | AuthSessionsController.Logout | Task |
| POST | /api/auth/logout-all | AuthSessionsController.LogoutAll | Task |
| POST | /api/auth/recovery-code | AuthSessionsController.Generate | Task<object> |
| POST | /api/auth/recovery/reset | AuthSessionsController.Reset | Task |
| POST | /api/auth/refresh | AuthSessionsController.Refresh | Task<object> |
| POST | /api/Auth/signup | AuthController.Signup | Task<SignupResult> |
| POST | /api/bookings/requests/{requestId:int}/accept | BookingController.AcceptRequest | Task<BookingResponseDto> |
| POST | /api/driver-verification/submit | DriverVerificationController.Submit | Task<int> |
| POST | /api/driver/rides | DriverRideController.PublishRide | Task<DriverRideResponseDto> |
| POST | /api/driver/vehicles | DriverVehiclesController.Register | Anonymous JSON / empty result; see action and linked service |
| POST | /api/driver/vehicles/{vehicleId:int}/{operation:regex(^(deactivate&#124;reactivate&#124;remove&#124;reverify)$)} | DriverVehiclesController.ChangeState | Anonymous JSON / empty result; see action and linked service |
| POST | /api/driver/vehicles/{vehicleId:int}/documents | DriverVehiclesController.UploadDocument | Anonymous JSON / empty result; see action and linked service |
| POST | /api/groups | GroupsController.Create | Task<GroupDto> |
| POST | /api/groups/{groupId:int}/deactivate | GroupsController.Deactivate | Task |
| POST | /api/groups/{groupId:int}/invitations | GroupsController.Invite | Task<GroupInvitationDto> |
| POST | /api/groups/{groupId:int}/leave | GroupsController.Leave | Task |
| POST | /api/groups/{groupId:int}/routes | GroupsController.CreateRoute | Task<GroupRouteDto> |
| POST | /api/groups/{groupId:int}/routes/{routeId:int}/deactivate | GroupsController.DeactivateRoute | Task |
| POST | /api/groups/{groupId:int}/schedules | GroupsController.CreateSchedule | Task<GroupScheduleDto> |
| POST | /api/groups/{groupId:int}/schedules/{scheduleId:int}/deactivate | GroupsController.DeactivateSchedule | Task |
| POST | /api/groups/invitations/{invitationId:int}/accept | GroupsController.Accept | Task<GroupInvitationDto> |
| POST | /api/groups/invitations/{invitationId:int}/reject | GroupsController.Reject | Task<GroupInvitationDto> |
| POST | /api/messages/rides/{rideId:int}/bookings/{bookingId:int} | RideMessagingController.Send | Task<RideMessageDto> |
| POST | /api/Profile/email | ProfileController.AddEmail | Task<EmailUpdateResult> |
| POST | /api/Profile/emergency-contacts | ProfileController.AddEmergencyContact | Task<AddEmergencyContactResult> |
| POST | /api/Profile/phone | ProfileController.AddPhone | Task<PhoneUpdateResult> |
| POST | /api/profile/saved-locations | SavedPlacesController.CreateLocation | Anonymous JSON / empty result; see action and linked service |
| POST | /api/profile/saved-routes | SavedPlacesController.CreateRoute | Anonymous JSON / empty result; see action and linked service |
| POST | /api/ratings/bookings/{bookingId:int} | RideRatingsController.SubmitRating | Task<SubmitRatingResult> |
| POST | /api/ride-requests | RideRequestController.Create | Task<RideRequestResponseDto> |
| POST | /api/rider/trip-plans | RiderTripPlanController.CreateTripPlan | Task<TripPlanResponseDto> |
| POST | /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/arrive | RideLifecycleController.Arrive | Task<RideLifecycleDto> |
| POST | /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/drop-off | RideLifecycleController.Dropoff | Task<RideLifecycleDto> |
| POST | /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/no-show | RideLifecycleController.NoShow | Task<RideLifecycleDto> |
| POST | /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/pickup | RideLifecycleController.Pickup | Task<RideLifecycleDto> |
| POST | /api/rides/{rideId:int}/lifecycle/complete | RideLifecycleController.Complete | Task<RideLifecycleDto> |
| POST | /api/rides/{rideId:int}/lifecycle/start | RideLifecycleController.Start | Task<RideLifecycleDto> |
| POST | /api/rides/{rideId:int}/tracking/driver-stops/{stopId:int}/complete | PickupEtaController.CompleteDriverStop | Task<PickupEtaDto> |
| POST | /api/rides/{rideId:int}/tracking/location | RideTrackingController.UpdateLocation | Task<ParticipantLocationDto> |
| POST | /api/rides/{rideId:int}/tracking/navigation/process | RideNavigationController.Process | Task<NavigationDto> |
| POST | /api/rides/{rideId:int}/tracking/pickup-eta/refresh | PickupEtaController.Refresh | Task<PickupEtaDto> |
| POST | /api/routing/routes | RoutingController.GetRoutes | Task<RouteResponseDto> |
| POST | /api/safety/rides/{rideId:int}/issues | SafetyController.Report | Task<object> |
| POST | /api/safety/rides/{rideId:int}/shares | JourneySharingController.Create | Task<object> |
| POST | /api/safety/rides/{rideId:int}/sos | SafetyController.Sos | Task<object> |
| POST | /api/safety/shared-journeys/read | JourneySharingController.Read | Task<object> |
| PUT | /api/driver/rides/{rideId:int} | DriverRideController.UpdateRide | Task<DriverRideResponseDto?> |
| PUT | /api/driver/vehicles/{vehicleId:int} | DriverVehiclesController.UpdateVehicle | Task<VehicleUpdateResult> |
| PUT | /api/groups/{groupId:int} | GroupsController.Update | Task<GroupDto> |
| PUT | /api/Profile/driver/preferences | ProfileController.SaveDriverPreferences | Task<DriverPreferenceResult> |
| PUT | /api/Profile/email | ProfileController.UpdateEmail | Task<EmailUpdateResult> |
| PUT | /api/Profile/emergency-contacts/{contactId:int} | ProfileController.UpdateEmergencyContact | Task<ContactChangeResult> |
| PUT | /api/Profile/mode | ProfileController.UpdateMode | Task<ModeChangeResult> |
| PUT | /api/Profile/password | ProfileController.ChangePassword | Task<PasswordChangeResult> |
| PUT | /api/Profile/personal | ProfileController.UpdatePersonalInfo | Task<bool> |
| PUT | /api/Profile/phone | ProfileController.UpdatePhoneNumber | Task<PhoneUpdateResult> |
| PUT | /api/Profile/photo | ProfileController.UploadProfilePhoto | Task<ProfilePhotoUploadResult> |
| PUT | /api/Profile/rider/preferences | ProfileController.SaveRiderPreferences | Task<RiderPreferenceResult> |
| PUT | /api/profile/saved-locations/{id:int} | SavedPlacesController.UpdateLocation | Task<SavedLocation?> |
| PUT | /api/profile/saved-routes/{id:int} | SavedPlacesController.UpdateRoute | Task<SavedRoute?> |
| PUT | /api/rider/trip-plans/{tripPlanId:int} | RiderTripPlanController.UpdateTripPlan | Task<TripPlanResponseDto?> |
| PUT | /api/rides/{rideId:int}/tracking/sharing | RideTrackingController.SetSharing | Task<ParticipantLocationDto> |
