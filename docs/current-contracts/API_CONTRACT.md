# HUMRAH — Current Backend API Contract

Prepared 6 December 2026 (Asia/Karachi). Controller attributes were rechecked against source. SQL metadata is the successful read-only snapshot from 6 December 2026 at 10:15:34 UTC (15:15:34 Asia/Karachi); this document does not claim a newer live SQL inspection. Runtime evidence is dated, not a claim that services are running now.

## Scope and authority

This is a source-based contract for the current ASP.NET Core HumRah backend at D:/fyp_Humrah/fyp_Humrah. Current controller attributes declare138 route-template HTTP operations across27 controllers:137 under /api and one HTML /journey-share viewer. The vehicle-operation regex dispatches deactivate/reactivate/remove/reverify through one declaration; expanding it produces141 concrete method/URL combinations. SignalR /hubs/humrah and static map resources are additional transports and are counted separately.

This replaces the supplied CampusConnect template. Complaint endpoints, Student/DepartmentAdmin/SuperAdmin roles, cookie-only refresh and generic paginated list envelopes from that template are not HumRah contracts. Embedded template instructions were not executed. Existing controllers, DTOs, services and actual HTTP projections determine the contract; this documentation does not introduce endpoints, wrappers or schema changes. Runtime/API service availability was not retested for this documentation task.

## Transport, authentication and serialization

- Development USB profile: http://127.0.0.1:5275; Testing target5285 uses the existing restricted guarded setup. HTTPS profile also declares7150. ApiConfig is overridable with HUMRAH_API_URL. Production transport must follow the project’s existing HTTPS configuration.
- JSON uses ASP.NET web camelCase defaults unless explicitly overridden. Catalog properties retain their exact C# names/types so nullability and nested classes are clear. Collections may be bare arrays; do not wrap every endpoint in an invented items/pageNumber/totalCount envelope.
- Protected endpoints accept Authorization: Bearer <accessToken>. JWT sub identifies the integer HumRah user; sid identifies an enabled session. Ownership, participant membership and current state checks remain server-side. Do not send another actor’s userId to bypass them.
- Anonymous declarations: signup, login, refresh, recovery reset, tiles and secret-bound share read/viewer. Anonymous does not bypass credential/share-secret validation, rate limits or state checks. Logout, logout-all and session-management endpoints are authenticated.
- Sessions return refresh credentials in JSON to the existing client secure-storage flow. Do not replace this with the unrelated template’s refresh cookie contract. Access/refresh tokens and private document bytes must not be logged.
- SQL byte-array RowVersion/StateVersion values use existing JSON/base64 transport. Preserve them and accepted preference/fare agreement fields on mutations; handle409 by refetching authoritative state.
- DateTime/DateTimeOffset types vary by DTO/table. Preserve their documented serialization and explicit offsets; do not invent one uniform datetime2/cookie/expiry contract.

## Session/authentication examples

### POST /api/Auth/signup

Request fields: emailAddress and/or phoneNumber, password, confirmPassword, fullName, gender, emergencyContacts. Exact nested fields and validation are in SignupRequestDto/EmergencyContactRequestDto below. Signup creates the account/contacts transactionally. With enabled session completion it returns the session shape; a committed account with unavailable session can return201 with accountCreated=true, requiresLogin=true, code=session_unavailable. The client must not create a duplicate account after that outcome. Legacy disabled-session paths may return accessToken/tokenType/userId without a refresh credential; inspect the existing controller flag path.

### POST /api/Auth/login and POST /api/auth/refresh

The login request uses the actual LoginRequestDto in the catalog; do not substitute an email-only CampusConnect payload. Refresh request is JSON:

```json
{"refreshToken":"<opaque credential from secure storage>"}
```

Enabled-session success shape (placeholders only):

```json
{"userId":123,"sessionId":"<guid>","accessToken":"<jwt>","refreshToken":"<opaque credential>","tokenType":"Bearer","sessionExpiresAt":"<UTC ISO timestamp>"}
```

Session service creates a30-day session and a7-day refresh credential; subsequent refresh expiry is bounded by session expiry. Refresh atomically consumes/rotates the credential and checks session status; known replay revokes the session. The response intentionally contains the refresh credential for the existing secure-storage client. GET /api/Auth/me is a small validity/userId response, not the full profile; GET profile endpoints retrieve profile details. Auth token responses set no-store in the relevant controller paths.

### Revocation and recovery

GET /api/auth/sessions lists only the actor’s sessions. POST /api/auth/logout revokes the current sid; POST /api/auth/logout-all revokes the actor’s sessions; DELETE /api/auth/sessions/{sessionId} requires ownership. POST /api/auth/recovery-code requires the current password and reveals a replacement recovery code once. POST /api/auth/recovery/reset uses RecoveryResetRequest, not an email/SMS OTP service. Do not invent external verification delivery.

## Status and error handling

Success codes depend on the action:200 JSON/resource,201 creation,204 no body; document/tile routes return binary content and /journey-share returns HTML. Common errors include400 validation,401 missing/rejected identity/session,403 forbidden,404 missing/inaccessible resource,409 stale version/duplicate/state conflict,429 rate limits, and service/timeout errors. Routing additionally maps422 no route,502 invalid upstream response,503 unavailable and504 timeout. The exact action/helper/global handler remains authoritative; the API does not promise every error is RFC7807. Many actions return a message object. A timeout/transport loss after a mutation is not proof that the transaction failed. Reconcile through authorized reads before retry.

Ordinary Flutter request timeout10s, route operations45s, matching90s, map-style fetch15s; backend OSRM20s. These are implementation budgets, not contractual promises of successful response time.

## Every current controller operation

| HTTP | Route | Controller.action | Authentication |
| --- | --- | --- | --- |
| POST | `/api/Auth/signup` | AuthController.Signup | Anonymous; refresh/recovery/share secret required where applicable. |
| GET | `/api/Auth/me` | AuthController.GetCurrentUser | JWT; ownership/participant checks in service. |
| POST | `/api/Auth/login` | AuthController.Login | Anonymous; refresh/recovery/share secret required where applicable. |
| POST | `/api/auth/refresh` | AuthSessionsController.Refresh | Anonymous; refresh/recovery/share secret required where applicable. |
| GET | `/api/auth/sessions` | AuthSessionsController.List | JWT; ownership/participant checks in service. |
| POST | `/api/auth/logout` | AuthSessionsController.Logout | JWT; ownership/participant checks in service. |
| POST | `/api/auth/logout-all` | AuthSessionsController.LogoutAll | JWT; ownership/participant checks in service. |
| DELETE | `/api/auth/sessions/{sessionId:guid}` | AuthSessionsController.Revoke | JWT; ownership/participant checks in service. |
| POST | `/api/auth/recovery-code` | AuthSessionsController.Generate | JWT; ownership/participant checks in service. |
| POST | `/api/auth/recovery/reset` | AuthSessionsController.Reset | Anonymous; refresh/recovery/share secret required where applicable. |
| POST | `/api/bookings/requests/{requestId:int}/accept` | BookingController.AcceptRequest | JWT; ownership/participant checks in service. |
| GET | `/api/bookings` | BookingController.GetMyBookings | JWT; ownership/participant checks in service. |
| GET | `/api/bookings/{bookingId:int}` | BookingController.GetBooking | JWT; ownership/participant checks in service. |
| PATCH | `/api/bookings/{bookingId:int}/cancel` | BookingController.CancelBooking | JWT; ownership/participant checks in service. |
| GET | `/api/driver/documents` | DriverDocumentsController.GetMyDocuments | JWT; ownership/participant checks in service. |
| GET | `/api/driver/documents/{documentId:int}` | DriverDocumentsController.GetDocumentById | JWT; ownership/participant checks in service. |
| GET | `/api/driver/documents/{documentId:int}/file` | DriverDocumentsController.GetDocumentFile | JWT; ownership/participant checks in service. |
| GET | `/api/driver/rides/{rideId:int}/finances` | DriverFinancialSummaryController.GetFinances | JWT; ownership/participant checks in service. |
| GET | `/api/driver/rides/estimate` | DriverRideController.EstimateCost | JWT; ownership/participant checks in service. |
| POST | `/api/driver/rides` | DriverRideController.PublishRide | JWT; ownership/participant checks in service. |
| GET | `/api/driver/rides` | DriverRideController.GetMyRides | JWT; ownership/participant checks in service. |
| GET | `/api/driver/rides/{rideId:int}` | DriverRideController.GetRideById | JWT; ownership/participant checks in service. |
| PUT | `/api/driver/rides/{rideId:int}` | DriverRideController.UpdateRide | JWT; ownership/participant checks in service. |
| PATCH | `/api/driver/rides/{rideId:int}/cancel` | DriverRideController.CancelRide | JWT; ownership/participant checks in service. |
| GET | `/api/driver/vehicles` | DriverVehiclesController.GetMyVehicles | JWT; ownership/participant checks in service. |
| GET | `/api/driver/vehicles/{vehicleId:int}` | DriverVehiclesController.GetVehicleById | JWT; ownership/participant checks in service. |
| PUT | `/api/driver/vehicles/{vehicleId:int}` | DriverVehiclesController.UpdateVehicle | JWT; ownership/participant checks in service. |
| POST | `/api/driver/vehicles` | DriverVehiclesController.Register | JWT; ownership/participant checks in service. |
| POST | `/api/driver/vehicles/{vehicleId:int}/{operation:regex(^(deactivate\|reactivate\|remove\|reverify)$)}` | DriverVehiclesController.ChangeState | JWT; ownership/participant checks in service. |
| GET | `/api/driver/vehicles/{vehicleId:int}/documents` | DriverVehiclesController.Documents | JWT; ownership/participant checks in service. |
| POST | `/api/driver/vehicles/{vehicleId:int}/documents` | DriverVehiclesController.UploadDocument | JWT; ownership/participant checks in service. |
| POST | `/api/driver-verification/submit` | DriverVerificationController.Submit | JWT; ownership/participant checks in service. |
| GET | `/api/driver-verification/status` | DriverVerificationController.GetStatus | JWT; ownership/participant checks in service. |
| POST | `/api/groups` | GroupsController.Create | JWT; ownership/participant checks in service. |
| GET | `/api/groups` | GroupsController.Mine | JWT; ownership/participant checks in service. |
| GET | `/api/groups/{groupId:int}` | GroupsController.Get | JWT; ownership/participant checks in service. |
| PUT | `/api/groups/{groupId:int}` | GroupsController.Update | JWT; ownership/participant checks in service. |
| POST | `/api/groups/{groupId:int}/leave` | GroupsController.Leave | JWT; ownership/participant checks in service. |
| DELETE | `/api/groups/{groupId:int}/members/{memberUserId:int}` | GroupsController.Remove | JWT; ownership/participant checks in service. |
| POST | `/api/groups/{groupId:int}/deactivate` | GroupsController.Deactivate | JWT; ownership/participant checks in service. |
| POST | `/api/groups/{groupId:int}/invitations` | GroupsController.Invite | JWT; ownership/participant checks in service. |
| GET | `/api/groups/invitations` | GroupsController.Invitations | JWT; ownership/participant checks in service. |
| POST | `/api/groups/invitations/{invitationId:int}/accept` | GroupsController.Accept | JWT; ownership/participant checks in service. |
| POST | `/api/groups/invitations/{invitationId:int}/reject` | GroupsController.Reject | JWT; ownership/participant checks in service. |
| POST | `/api/groups/{groupId:int}/routes` | GroupsController.CreateRoute | JWT; ownership/participant checks in service. |
| GET | `/api/groups/{groupId:int}/routes` | GroupsController.Routes | JWT; ownership/participant checks in service. |
| POST | `/api/groups/{groupId:int}/routes/{routeId:int}/deactivate` | GroupsController.DeactivateRoute | JWT; ownership/participant checks in service. |
| POST | `/api/groups/{groupId:int}/schedules` | GroupsController.CreateSchedule | JWT; ownership/participant checks in service. |
| GET | `/api/groups/{groupId:int}/schedules` | GroupsController.Schedules | JWT; ownership/participant checks in service. |
| POST | `/api/groups/{groupId:int}/schedules/{scheduleId:int}/deactivate` | GroupsController.DeactivateSchedule | JWT; ownership/participant checks in service. |
| GET | `/api/groups/{groupId:int}/schedules/{scheduleId:int}/occurrences` | GroupsController.Occurrences | JWT; ownership/participant checks in service. |
| POST | `/api/safety/rides/{rideId:int}/shares` | JourneySharingController.Create | JWT; ownership/participant checks in service. |
| GET | `/api/safety/shares` | JourneySharingController.List | JWT; ownership/participant checks in service. |
| DELETE | `/api/safety/shares/{shareId:int}` | JourneySharingController.Revoke | JWT; ownership/participant checks in service. |
| POST | `/api/safety/shared-journeys/read` | JourneySharingController.Read | Anonymous; refresh/recovery/share secret required where applicable. |
| GET | `/journey-share` | JourneySharingController.Viewer | Anonymous; refresh/recovery/share secret required where applicable. |
| GET | `/api/locations/search` | LocationsController.Search | JWT; ownership/participant checks in service. |
| GET | `/api/locations/reverse` | LocationsController.ReverseGeocode | JWT; ownership/participant checks in service. |
| GET | `/api/notifications` | NotificationController.Get | JWT; ownership/participant checks in service. |
| GET | `/api/notifications/unread-count` | NotificationController.GetUnreadCount | JWT; ownership/participant checks in service. |
| GET | `/api/notifications/{id:int}` | NotificationController.GetById | JWT; ownership/participant checks in service. |
| PATCH | `/api/notifications/{id:int}/acknowledge` | NotificationController.Acknowledge | JWT; ownership/participant checks in service. |
| PATCH | `/api/notifications/{id:int}/read` | NotificationController.MarkRead | JWT; ownership/participant checks in service. |
| PATCH | `/api/notifications/read-all` | NotificationController.MarkAllRead | JWT; ownership/participant checks in service. |
| POST | `/api/rides/{rideId:int}/tracking/pickup-eta/refresh` | PickupEtaController.Refresh | JWT; ownership/participant checks in service. |
| GET | `/api/rides/{rideId:int}/tracking/pickup-eta` | PickupEtaController.Get | JWT; ownership/participant checks in service. |
| POST | `/api/rides/{rideId:int}/tracking/driver-stops/{stopId:int}/complete` | PickupEtaController.CompleteDriverStop | JWT; ownership/participant checks in service. |
| GET | `/api/profile/rider/activity` | ProfileActivityController.GetRiderActivity | JWT; ownership/participant checks in service. |
| GET | `/api/profile/driver/activity` | ProfileActivityController.GetDriverActivity | JWT; ownership/participant checks in service. |
| GET | `/api/Profile/me` | ProfileController.GetMyProfile | JWT; ownership/participant checks in service. |
| GET | `/api/Profile/mode` | ProfileController.GetMode | JWT; ownership/participant checks in service. |
| PUT | `/api/Profile/mode` | ProfileController.UpdateMode | JWT; ownership/participant checks in service. |
| PUT | `/api/Profile/personal` | ProfileController.UpdatePersonalInfo | JWT; ownership/participant checks in service. |
| GET | `/api/Profile/emergency-contacts` | ProfileController.GetEmergencyContacts | JWT; ownership/participant checks in service. |
| POST | `/api/Profile/emergency-contacts` | ProfileController.AddEmergencyContact | JWT; ownership/participant checks in service. |
| PUT | `/api/Profile/emergency-contacts/{contactId:int}` | ProfileController.UpdateEmergencyContact | JWT; ownership/participant checks in service. |
| DELETE | `/api/Profile/emergency-contacts/{contactId:int}` | ProfileController.DeleteEmergencyContact | JWT; ownership/participant checks in service. |
| PATCH | `/api/Profile/emergency-contacts/{contactId:int}/primary` | ProfileController.SetPrimaryEmergencyContact | JWT; ownership/participant checks in service. |
| PUT | `/api/Profile/email` | ProfileController.UpdateEmail | JWT; ownership/participant checks in service. |
| PUT | `/api/Profile/phone` | ProfileController.UpdatePhoneNumber | JWT; ownership/participant checks in service. |
| POST | `/api/Profile/email` | ProfileController.AddEmail | JWT; ownership/participant checks in service. |
| POST | `/api/Profile/phone` | ProfileController.AddPhone | JWT; ownership/participant checks in service. |
| PUT | `/api/Profile/password` | ProfileController.ChangePassword | JWT; ownership/participant checks in service. |
| PUT | `/api/Profile/photo` | ProfileController.UploadProfilePhoto | JWT; ownership/participant checks in service. |
| GET | `/api/Profile/photo` | ProfileController.GetProfilePhoto | JWT; ownership/participant checks in service. |
| GET | `/api/Profile/rider/preferences` | ProfileController.GetRiderPreferences | JWT; ownership/participant checks in service. |
| PUT | `/api/Profile/rider/preferences` | ProfileController.SaveRiderPreferences | JWT; ownership/participant checks in service. |
| GET | `/api/Profile/driver/preferences` | ProfileController.GetDriverPreferences | JWT; ownership/participant checks in service. |
| PUT | `/api/Profile/driver/preferences` | ProfileController.SaveDriverPreferences | JWT; ownership/participant checks in service. |
| GET | `/api/Profile/driver/journey-preferences` | ProfileController.GetDriverJourneyPreferences | JWT; ownership/participant checks in service. |
| GET | `/api/rides/{rideId:int}/lifecycle` | RideLifecycleController.GetState | JWT; ownership/participant checks in service. |
| POST | `/api/rides/{rideId:int}/lifecycle/start` | RideLifecycleController.Start | JWT; ownership/participant checks in service. |
| POST | `/api/rides/{rideId:int}/lifecycle/complete` | RideLifecycleController.Complete | JWT; ownership/participant checks in service. |
| POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/arrive` | RideLifecycleController.Arrive | JWT; ownership/participant checks in service. |
| POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/pickup` | RideLifecycleController.Pickup | JWT; ownership/participant checks in service. |
| POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/drop-off` | RideLifecycleController.Dropoff | JWT; ownership/participant checks in service. |
| POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/no-show` | RideLifecycleController.NoShow | JWT; ownership/participant checks in service. |
| GET | `/api/matching/rider/{tripPlanId:int}/rides` | RideMatchingController.FindRides | JWT; ownership/participant checks in service. |
| GET | `/api/matching/driver/{rideId:int}/riders` | RideMatchingController.FindRiders | JWT; ownership/participant checks in service. |
| GET | `/api/messages/conversations` | RideMessagingController.GetConversations | JWT; ownership/participant checks in service. |
| GET | `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}` | RideMessagingController.GetMessages | JWT; ownership/participant checks in service. |
| POST | `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}` | RideMessagingController.Send | JWT; ownership/participant checks in service. |
| PATCH | `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}/read` | RideMessagingController.MarkRead | JWT; ownership/participant checks in service. |
| POST | `/api/rides/{rideId:int}/tracking/navigation/process` | RideNavigationController.Process | JWT; ownership/participant checks in service. |
| GET | `/api/rides/{rideId:int}/tracking/navigation` | RideNavigationController.Get | JWT; ownership/participant checks in service. |
| GET | `/api/ratings/bookings/{bookingId:int}/mine` | RideRatingsController.GetMyRatingStatus | JWT; ownership/participant checks in service. |
| POST | `/api/ratings/bookings/{bookingId:int}` | RideRatingsController.SubmitRating | JWT; ownership/participant checks in service. |
| POST | `/api/ride-requests` | RideRequestController.Create | JWT; ownership/participant checks in service. |
| GET | `/api/ride-requests` | RideRequestController.GetMyRequests | JWT; ownership/participant checks in service. |
| GET | `/api/ride-requests/{requestId:int}` | RideRequestController.GetById | JWT; ownership/participant checks in service. |
| GET | `/api/ride-requests/{requestId:int}/preview` | RideRequestController.Preview | JWT; ownership/participant checks in service. |
| PATCH | `/api/ride-requests/{requestId:int}/reject` | RideRequestController.Reject | JWT; ownership/participant checks in service. |
| PATCH | `/api/ride-requests/{requestId:int}/cancel` | RideRequestController.Cancel | JWT; ownership/participant checks in service. |
| POST | `/api/rider/trip-plans` | RiderTripPlanController.CreateTripPlan | JWT; ownership/participant checks in service. |
| GET | `/api/rider/trip-plans` | RiderTripPlanController.GetMyTripPlans | JWT; ownership/participant checks in service. |
| GET | `/api/rider/trip-plans/{tripPlanId:int}` | RiderTripPlanController.GetTripPlanById | JWT; ownership/participant checks in service. |
| PUT | `/api/rider/trip-plans/{tripPlanId:int}` | RiderTripPlanController.UpdateTripPlan | JWT; ownership/participant checks in service. |
| PATCH | `/api/rider/trip-plans/{tripPlanId:int}/cancel` | RiderTripPlanController.CancelTripPlan | JWT; ownership/participant checks in service. |
| GET | `/api/rider/trip-plans/smoking-preference` | RiderTripPlanController.GetSmokingPreference | JWT; ownership/participant checks in service. |
| PUT | `/api/rides/{rideId:int}/tracking/sharing` | RideTrackingController.SetSharing | JWT; ownership/participant checks in service. |
| POST | `/api/rides/{rideId:int}/tracking/location` | RideTrackingController.UpdateLocation | JWT; ownership/participant checks in service. |
| GET | `/api/rides/{rideId:int}/tracking` | RideTrackingController.GetTracking | JWT; ownership/participant checks in service. |
| GET | `/api/routing/limits` | RoutingController.GetLimits | JWT; ownership/participant checks in service. |
| POST | `/api/routing/routes` | RoutingController.GetRoutes | JWT; ownership/participant checks in service. |
| POST | `/api/safety/rides/{rideId:int}/sos` | SafetyController.Sos | JWT; ownership/participant checks in service. |
| POST | `/api/safety/rides/{rideId:int}/issues` | SafetyController.Report | JWT; ownership/participant checks in service. |
| GET | `/api/safety/issues` | SafetyController.MyIssues | JWT; ownership/participant checks in service. |
| GET | `/api/profile/saved-locations` | SavedPlacesController.Locations | JWT; ownership/participant checks in service. |
| GET | `/api/profile/saved-locations/{id:int}` | SavedPlacesController.Location | JWT; ownership/participant checks in service. |
| POST | `/api/profile/saved-locations` | SavedPlacesController.CreateLocation | JWT; ownership/participant checks in service. |
| PUT | `/api/profile/saved-locations/{id:int}` | SavedPlacesController.UpdateLocation | JWT; ownership/participant checks in service. |
| DELETE | `/api/profile/saved-locations/{id:int}` | SavedPlacesController.DeleteLocation | JWT; ownership/participant checks in service. |
| GET | `/api/profile/saved-routes` | SavedPlacesController.Routes | JWT; ownership/participant checks in service. |
| GET | `/api/profile/saved-routes/{id:int}` | SavedPlacesController.RouteById | JWT; ownership/participant checks in service. |
| POST | `/api/profile/saved-routes` | SavedPlacesController.CreateRoute | JWT; ownership/participant checks in service. |
| PUT | `/api/profile/saved-routes/{id:int}` | SavedPlacesController.UpdateRoute | JWT; ownership/participant checks in service. |
| DELETE | `/api/profile/saved-routes/{id:int}` | SavedPlacesController.DeleteRoute | JWT; ownership/participant checks in service. |
| GET | `/api/tiles/{zoom:int}/{x:int}/{y:int}.pbf` | TilesController.GetTile | Anonymous; refresh/recovery/share secret required where applicable. |

## Controller counts

| Controller file | Declared operations |
| --- | --- |
| AuthController.cs | 3 |
| AuthSessionsController.cs | 7 |
| BookingController.cs | 4 |
| DriverDocumentsController.cs | 3 |
| DriverFinancialSummaryController.cs | 1 |
| DriverRideController.cs | 6 |
| DriverVehiclesController.cs | 7 |
| DriverVerificationController.cs | 2 |
| GroupsController.cs | 18 |
| JourneySharingController.cs | 5 |
| LocationsController.cs | 2 |
| NotificationController.cs | 6 |
| PickupEtaController.cs | 3 |
| ProfileActivityController.cs | 2 |
| ProfileController.cs | 21 |
| RideLifecycleController.cs | 7 |
| RideMatchingController.cs | 2 |
| RideMessagingController.cs | 4 |
| RideNavigationController.cs | 2 |
| RideRatingsController.cs | 2 |
| RideRequestController.cs | 6 |
| RiderTripPlanController.cs | 6 |
| RideTrackingController.cs | 3 |
| RoutingController.cs | 2 |
| SafetyController.cs | 3 |
| SavedPlacesController.cs | 10 |
| TilesController.cs | 1 |

## Endpoint parameters, service references and result shapes

The sections below preserve declared parameter binding, request fields, relevant result/type fields and actual return expressions. An internal SignupResult or service enum is not automatically serialized to clients: follow the explicit return/projection. Delegated helper projections and nested DTO fields are expanded later. Binary/204/HTML endpoints intentionally have no JSON success DTO. No example contains real credentials or private records.

### 1. POST `/api/Auth/signup`


- Controller/action: [AuthController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:39>) AuthController.Signup.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `[FromBody] SignupRequestDto request`.
- Request field contract: `SignupRequestDto { EmailAddress: string?; PhoneNumber: string?; Password: string; ConfirmPassword: string; FullName: string; Gender: string; EmergencyContacts: List<EmergencyContactRequestDto> }`.
- Service execution: ISignupService.SignupAsync: Task<SignupResult> SignupAsync(SignupRequestDto request) [ISignupService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/ISignupService.cs:8>) / Task<SignupResult> SignupAsync( SignupRequestDto request) [SignupService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupService.cs:27>); _sessions.IssueAsync: Task<object> IssueAsync(int userId,string password,string? device=null) [AuthSessionService.cs:37](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:37>); IJwtTokenService.GenerateToken: string GenerateToken(int userId) [IJwtTokenService.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:4>) / string GenerateToken(int userId, Guid sessionId) [IJwtTokenService.cs:6](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:6>) / string GenerateToken(int userId, Guid sessionId, DateTime expiresAt) [IJwtTokenService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:7>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `SignupResult { IdentityResult: IdentityResult; UserId: int? }`
- Return/projection source: `StatusCode(500, new { Message = "Signup result is missing UserId." });`; `Ok(await _sessions.IssueAsync(userId,request.Password));`; `StatusCode(201,new{message="Account created. Sign in to start a session.",userId,accountCreated=true,requiresLogin=true,code="session_unavailable"});`; `Ok(new { Message = "Account created successfully", UserId = userId, AccessToken = token, TokenType = "Bearer" });`.


### 2. GET `/api/Auth/me`


- Controller/action: [AuthController.cs:107](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:107>) AuthController.GetCurrentUser.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: `User.FindFirst`.
- Declared return: `IActionResult`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { Message = "JWT is valid", UserId = userId });`.


### 3. POST `/api/Auth/login`


- Controller/action: [AuthController.cs:121](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:121>) AuthController.Login.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `[FromBody] LoginRequestDto request`.
- Request field contract: `LoginRequestDto { DeviceLabel: string?; Identifier: string; Password: string }`.
- Service execution: ILoginService.LoginAsync: Task<LoginResult> LoginAsync( LoginRequestDto request ) [ILoginService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/ILoginService.cs:7>) / Task<LoginResult> LoginAsync( LoginRequestDto request) [LoginService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginService.cs:27>); _sessions.IssueAsync: Task<object> IssueAsync(int userId,string password,string? device=null) [AuthSessionService.cs:37](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:37>); IJwtTokenService.GenerateToken: string GenerateToken(int userId) [IJwtTokenService.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:4>) / string GenerateToken(int userId, Guid sessionId) [IJwtTokenService.cs:6](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:6>) / string GenerateToken(int userId, Guid sessionId, DateTime expiresAt) [IJwtTokenService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:7>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `LoginResult { Result: SignInResult; UserId: int? }`
- Return/projection source: `StatusCode(500, new { Message = "Unable to complete login." });`; `Ok(await _sessions.IssueAsync(userId, request.Password, request.DeviceLabel));`; `Ok(new { Message = "Login successful", UserId = userId, AccessToken = token, TokenType = "Bearer" });`.


### 4. POST `/api/auth/refresh`


- Controller/action: [AuthSessionsController.cs:11](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:11>) AuthSessionsController.Refresh.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `RefreshRequest input`.
- Request field contract: `RefreshRequest { RefreshToken: string }`.
- Service execution: AuthSessionService.RefreshAsync: Task<object> RefreshAsync(string raw) [AuthSessionService.cs:57](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:57>) / Task<PickupEtaDto> RefreshAsync( int userId, int rideId, CancellationToken cancellationToken = default) [IPickupEtaService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:8>) / Task<PickupEtaDto> RefreshAsync( int userId, int rideId, CancellationToken cancellationToken = default) [PickupEtaService.cs:68](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:68>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(await sessions.RefreshAsync(input.RefreshToken));`.


### 5. GET `/api/auth/sessions`


- Controller/action: [AuthSessionsController.cs:13](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:13>) AuthSessionsController.List.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: AuthSessionService.ListAsync: Task<object> ListAsync(int userId) [AuthSessionService.cs:102](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:102>) / Task<object> ListAsync(int userId) [IRideSharingService.cs:6](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:6>) / Task<object> ListAsync(int userId) [RideSharingService.cs:39](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:39>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await sessions.ListAsync(UserId));`.


### 6. POST `/api/auth/logout`


- Controller/action: [AuthSessionsController.cs:14](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:14>) AuthSessionsController.Logout.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: AuthSessionService.RevokeAsync: Task RevokeAsync(int userId,Guid? sessionId) [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>) / Task RevokeAsync(int userId,int shareId) [IRideSharingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:5>) / Task RevokeAsync(int userId,int shareId) [RideSharingService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:29>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.


### 7. POST `/api/auth/logout-all`


- Controller/action: [AuthSessionsController.cs:19](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:19>) AuthSessionsController.LogoutAll.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: AuthSessionService.RevokeAsync: Task RevokeAsync(int userId,Guid? sessionId) [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>) / Task RevokeAsync(int userId,int shareId) [IRideSharingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:5>) / Task RevokeAsync(int userId,int shareId) [RideSharingService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:29>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.


### 8. DELETE `/api/auth/sessions/{sessionId:guid}`


- Controller/action: [AuthSessionsController.cs:20](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:20>) AuthSessionsController.Revoke.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `Guid sessionId`.
- Request field contract: `Guid sessionId`.
- Service execution: AuthSessionService.RevokeAsync: Task RevokeAsync(int userId,Guid? sessionId) [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>) / Task RevokeAsync(int userId,int shareId) [IRideSharingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:5>) / Task RevokeAsync(int userId,int shareId) [RideSharingService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:29>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.


### 9. POST `/api/auth/recovery-code`


- Controller/action: [AuthSessionsController.cs:21](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:21>) AuthSessionsController.Generate.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `RecoverySetupRequest input`.
- Request field contract: `RecoverySetupRequest { CurrentPassword: string }`.
- Service execution: AuthSessionService.GenerateRecoveryAsync: Task<object> GenerateRecoveryAsync(int userId,string currentPassword) [AuthSessionService.cs:118](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:118>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await sessions.GenerateRecoveryAsync(UserId,input.CurrentPassword));`.


### 10. POST `/api/auth/recovery/reset`


- Controller/action: [AuthSessionsController.cs:23](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:23>) AuthSessionsController.Reset.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `RecoveryResetRequest input`.
- Request field contract: `RecoveryResetRequest { RecoveryCode: string; NewPassword: string }`.
- Service execution: AuthSessionService.ResetAsync: Task ResetAsync(RecoveryResetRequest input) [AuthSessionService.cs:129](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:129>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.


### 11. POST `/api/bookings/requests/{requestId:int}/accept`


- Controller/action: [BookingController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:39>) BookingController.AcceptRequest.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int requestId,
            [FromBody] AcceptBookingDto input,
            CancellationToken cancellationToken`.
- Request field contract: `AcceptBookingDto { RideRowVersion: byte[]; AcceptedPreferenceAgreement: Dictionary<int, bool>; MaximumAcceptedAmount: decimal? }`.
- Service execution: IBookingService.AcceptRequestAsync: Task<BookingResponseDto> AcceptRequestAsync( int userId, int requestId, AcceptBookingDto input, CancellationToken cancellationToken = default) [BookingService.cs:90](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:90>) / Task<BookingResponseDto> AcceptRequestAsync( int userId, int requestId, AcceptBookingDto input, CancellationToken cancellationToken = default ) [IBookingService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:8>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `BookingResponseDto { BookingId: int; RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ConfirmedAt: DateTimeOffset?; ScheduledPickupAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; SeatNumbers: List<int>; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanCancel: bool }`
- Return/projection source: `Ok(booking);`.


### 12. GET `/api/bookings`


- Controller/action: [BookingController.cs:64](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:64>) BookingController.GetMyBookings.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IBookingService.GetMyBookingsAsync: Task<List<BookingResponseDto>> GetMyBookingsAsync(int userId) [BookingService.cs:561](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:561>) / Task<List<BookingResponseDto>> GetMyBookingsAsync( int userId ) [IBookingService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:16>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `BookingResponseDto { BookingId: int; RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ConfirmedAt: DateTimeOffset?; ScheduledPickupAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; SeatNumbers: List<int>; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanCancel: bool }`
- Return/projection source: `Ok(bookings);`.


### 13. GET `/api/bookings/{bookingId:int}`


- Controller/action: [BookingController.cs:82](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:82>) BookingController.GetBooking.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int bookingId`.
- Request field contract: `int bookingId`.
- Service execution: IBookingService.GetByIdAsync: await GetByIdAsync(userId, id) ) [BookingService.cs:584](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:584>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId) [BookingService.cs:597](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:597>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId ) [IBookingService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:21>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `BookingResponseDto { BookingId: int; RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ConfirmedAt: DateTimeOffset?; ScheduledPickupAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; SeatNumbers: List<int>; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanCancel: bool }`
- Return/projection source: `Ok(booking);`.


### 14. PATCH `/api/bookings/{bookingId:int}/cancel`


- Controller/action: [BookingController.cs:103](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:103>) BookingController.CancelBooking.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int bookingId`.
- Request field contract: `int bookingId`.
- Service execution: IBookingService.CancelAsync: Task CancelAsync(int userId, int bookingId) [BookingService.cs:743](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:743>) / Task CancelAsync( int userId, int bookingId ) [IBookingService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:27>) / Task CancelAsync( int userId, int requestId ) [IRideRequestService.cs:40](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:40>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { message = "Booking cancelled successfully." });`.


### 15. GET `/api/driver/documents`


- Controller/action: [DriverDocumentsController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:27>) DriverDocumentsController.GetMyDocuments.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IDriverDocumentService.GetMyDocumentsAsync: Task<List<DriverDocumentDto>> GetMyDocumentsAsync(int userId) [DriverDocumentService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/DriverDocumentService.cs:27>) / Task<List<DriverDocumentDto>> GetMyDocumentsAsync( int userId) [IDriverDocumentService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/IDriverDocumentService.cs:8>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `DriverDocumentDto { DocumentId: int; VehicleId: int?; DocumentType: string?; VerificationStatus: string?; ExpiryDate: DateOnly?; UploadedAt: DateTime?; FileUrl: string }`
- Return/projection source: `Ok(documents);`.


### 16. GET `/api/driver/documents/{documentId:int}`


- Controller/action: [DriverDocumentsController.cs:46](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:46>) DriverDocumentsController.GetDocumentById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int documentId`.
- Request field contract: `int documentId`.
- Service execution: IDriverDocumentService.GetDocumentByIdAsync: Task<DriverDocumentDto?> GetDocumentByIdAsync( int userId, int documentId) [DriverDocumentService.cs:64](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/DriverDocumentService.cs:64>) / Task<DriverDocumentDto?> GetDocumentByIdAsync( int userId, int documentId) [IDriverDocumentService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/IDriverDocumentService.cs:12>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `DriverDocumentDto { DocumentId: int; VehicleId: int?; DocumentType: string?; VerificationStatus: string?; ExpiryDate: DateOnly?; UploadedAt: DateTime?; FileUrl: string }`
- Return/projection source: `Ok(document);`.


### 17. GET `/api/driver/documents/{documentId:int}/file`


- Controller/action: [DriverDocumentsController.cs:77](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:77>) DriverDocumentsController.GetDocumentFile.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int documentId`.
- Request field contract: `int documentId`.
- Service execution: IDriverDocumentService.GetDocumentFileAsync: .
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `File( documentFile.Value.Content, documentFile.Value.ContentType);`.


### 18. GET `/api/driver/rides/{rideId:int}/finances`


- Controller/action: [DriverFinancialSummaryController.cs:34](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverFinancialSummaryController.cs:34>) DriverFinancialSummaryController.GetFinances.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: DriverFinancialSummaryService.GetAsync: Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [INotificationService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:10>) / Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>) / Task<PickupEtaDto> GetAsync(int userId, int rideId) [IPickupEtaService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:13>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }; PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(result);`.


### 19. GET `/api/driver/rides/estimate`


- Controller/action: [DriverRideController.cs:41](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:41>) DriverRideController.EstimateCost.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] decimal distanceKm`.
- Request field contract: `[FromQuery] decimal distanceKm`.
- Service execution: ICostEstimationService.EstimateJourneyCostDetails: JourneyCostEstimateDto EstimateJourneyCostDetails( decimal distanceKm) [CostEstimationService.cs:73](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs:73>) / JourneyCostEstimateDto EstimateJourneyCostDetails( decimal distanceKm ) [ICostEstimationService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/ICostEstimationService.cs:15>).
- Declared return: `IActionResult`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `JourneyCostEstimateDto { DistanceKm: decimal; JourneyCost: decimal; Currency: string; FuelPricePerLiter: decimal; FuelEfficiencyKmPerLiter: decimal; EstimatedFuelLiters: decimal }`
- Return/projection source: `Ok(estimate);`.


### 20. POST `/api/driver/rides`


- Controller/action: [DriverRideController.cs:86](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:86>) DriverRideController.PublishRide.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] PublishRideRequestDto request`.
- Request field contract: `PublishRideRequestDto { GroupId: int?; GroupScheduleId: int?; Visibility: string; VehicleId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; SelectedRouteIndex: int; RideMode: string; SelectedRouteCoordinates: List<double[]>?; Stopovers: List<DriverStopoverDto>; DepartureTime: DateTimeOffset?; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal?; BaselineRouteIndex: int; Preferences: List<RidePreferenceInputDto> }`.
- Service execution: IDriverRideService.PublishRideAsync: Task<DriverRideResponseDto> PublishRideAsync( int userId, PublishRideRequestDto request) [DriverRideService.cs:72](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:72>) / Task<DriverRideResponseDto> PublishRideAsync( int userId, PublishRideRequestDto request ) [IDriverRideService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:8>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `DriverRideResponseDto { RideShareId: int; DriverUserId: int; VehicleId: int?; Origin: string; Destination: string; RideMode: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; RouteDistanceKm: decimal?; Geometry: RouteGeometryDto?; DepartureTime: DateTime?; TotalSeats: int; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal; JourneyCost: decimal?; RideStatus: string; Visibility: string; GroupId: int?; GroupScheduleId: int?; Stopovers: List<RideStopoverResponseDto>; RowVersion: byte[]; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: See linked action for delegated return value.


### 21. GET `/api/driver/rides`


- Controller/action: [DriverRideController.cs:114](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:114>) DriverRideController.GetMyRides.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IDriverRideService.GetMyRidesAsync: Task<List<DriverRideResponseDto>> GetMyRidesAsync(int userId) [DriverRideService.cs:174](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:174>) / Task<List<DriverRideResponseDto>> GetMyRidesAsync( int userId ) [IDriverRideService.cs:14](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:14>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `DriverRideResponseDto { RideShareId: int; DriverUserId: int; VehicleId: int?; Origin: string; Destination: string; RideMode: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; RouteDistanceKm: decimal?; Geometry: RouteGeometryDto?; DepartureTime: DateTime?; TotalSeats: int; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal; JourneyCost: decimal?; RideStatus: string; Visibility: string; GroupId: int?; GroupScheduleId: int?; Stopovers: List<RideStopoverResponseDto>; RowVersion: byte[]; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(rides);`.


### 22. GET `/api/driver/rides/{rideId:int}`


- Controller/action: [DriverRideController.cs:131](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:131>) DriverRideController.GetRideById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IDriverRideService.GetRideByIdAsync: Task<DriverRideResponseDto?> GetRideByIdAsync(int userId, int rideId) [DriverRideService.cs:200](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:200>) / Task<DriverRideResponseDto?> GetRideByIdAsync( int userId, int rideId ) [IDriverRideService.cs:19](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:19>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `DriverRideResponseDto { RideShareId: int; DriverUserId: int; VehicleId: int?; Origin: string; Destination: string; RideMode: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; RouteDistanceKm: decimal?; Geometry: RouteGeometryDto?; DepartureTime: DateTime?; TotalSeats: int; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal; JourneyCost: decimal?; RideStatus: string; Visibility: string; GroupId: int?; GroupScheduleId: int?; Stopovers: List<RideStopoverResponseDto>; RowVersion: byte[]; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(ride);`.


### 23. PUT `/api/driver/rides/{rideId:int}`


- Controller/action: [DriverRideController.cs:160](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:160>) DriverRideController.UpdateRide.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,
            [FromBody] UpdateRideRequestDto request`.
- Request field contract: `UpdateRideRequestDto { RowVersion: byte[] }`.
- Service execution: IDriverRideService.UpdateRideAsync: Task<DriverRideResponseDto?> UpdateRideAsync( int userId, int rideId, PublishRideRequestDto request, byte[] rowVersion) [DriverRideService.cs:224](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:224>) / Task<DriverRideResponseDto?> UpdateRideAsync( int userId, int rideId, PublishRideRequestDto request, byte[] rowVersion ) [IDriverRideService.cs:25](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:25>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `DriverRideResponseDto { RideShareId: int; DriverUserId: int; VehicleId: int?; Origin: string; Destination: string; RideMode: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; RouteDistanceKm: decimal?; Geometry: RouteGeometryDto?; DepartureTime: DateTime?; TotalSeats: int; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal; JourneyCost: decimal?; RideStatus: string; Visibility: string; GroupId: int?; GroupScheduleId: int?; Stopovers: List<RideStopoverResponseDto>; RowVersion: byte[]; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(ride);`.


### 24. PATCH `/api/driver/rides/{rideId:int}/cancel`


- Controller/action: [DriverRideController.cs:192](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:192>) DriverRideController.CancelRide.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,
            [FromBody] CancelRideRequestDto request`.
- Request field contract: `CancelRideRequestDto { RowVersion: byte[] }`.
- Service execution: IDriverRideService.CancelRideAsync: Task<bool> CancelRideAsync( int userId, int rideId, byte[] rowVersion) [DriverRideService.cs:356](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:356>) / Task<bool> CancelRideAsync( int userId, int rideId, byte[] rowVersion ) [IDriverRideService.cs:33](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:33>) / await CancelRideAsync(ride, userId) [RideLifecycleService.cs:280](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:280>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { message = "Ride cancelled successfully." });`.


### 25. GET `/api/driver/vehicles`


- Controller/action: [DriverVehiclesController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:28>) DriverVehiclesController.GetMyVehicles.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IDriverVehicleService.GetMyVehiclesAsync: Task<List<VehicleDto>> GetMyVehiclesAsync( int userId) [DriverVehicleService.cs:24](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs:24>) / Task<List<VehicleDto>> GetMyVehiclesAsync(int userId) [IDriverVehicleService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:12>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `VehicleDto { VehicleId: int; VehicleType: string?; IsActive: bool?; DeletedAt: DateTime?; RowVersion: byte[]?; Make: string?; Model: string?; ModelYear: short?; Color: string?; RegistrationNumber: string?; RegistrationAuthority: string?; PassengerCapacity: int?; IsVerified: bool }`
- Return/projection source: `Ok(vehicles);`.


### 26. GET `/api/driver/vehicles/{vehicleId:int}`


- Controller/action: [DriverVehiclesController.cs:50](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:50>) DriverVehiclesController.GetVehicleById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int vehicleId`.
- Request field contract: `int vehicleId`.
- Service execution: IDriverVehicleService.GetVehicleByIdAsync: Task<VehicleDto?> GetVehicleByIdAsync( int userId, int vehicleId) [DriverVehicleService.cs:52](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs:52>) / Task<VehicleDto?> GetVehicleByIdAsync(int userId,int vehicleId) [IDriverVehicleService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:15>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `VehicleDto { VehicleId: int; VehicleType: string?; IsActive: bool?; DeletedAt: DateTime?; RowVersion: byte[]?; Make: string?; Model: string?; ModelYear: short?; Color: string?; RegistrationNumber: string?; RegistrationAuthority: string?; PassengerCapacity: int?; IsVerified: bool }`
- Return/projection source: `Ok(vehicle);`.


### 27. PUT `/api/driver/vehicles/{vehicleId:int}`


- Controller/action: [DriverVehiclesController.cs:84](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:84>) DriverVehiclesController.UpdateVehicle.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int vehicleId,
        [FromBody] UpdateVehicleDto request`.
- Request field contract: `UpdateVehicleDto { RowVersion: byte[]?; VehicleType: string?; Make: string; Model: string; ModelYear: short?; Color: string; PassengerCapacity: int? }`.
- Service execution: IDriverVehicleService.UpdateVehicleAsync: Task<VehicleUpdateResult> UpdateVehicleAsync( int userId, int vehicleId, UpdateVehicleDto request) [DriverVehicleService.cs:82](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs:82>) / Task<VehicleUpdateResult> UpdateVehicleAsync(int userId,int vehicleId,UpdateVehicleDto request) [IDriverVehicleService.cs:18](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:18>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), VehicleUpdateResult.NotFound => NotFound(new { Message = "Vehicle not found." }), VehicleUpdateResult.InUse => Conflict(new { Message = "Vehicle is linked to ride history and cannot be edited." }), VehicleUpdateResult.InvalidDetails => BadRequest(new { Message = "Invalid vehicle details." }), _ => StatusCode(500) };`.


### 28. POST `/api/driver/vehicles`


- Controller/action: [DriverVehiclesController.cs:145](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:145>) DriverVehiclesController.Register.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] RegisterVehicleDto input`.
- Request field contract: `RegisterVehicleDto { VehicleType: string?; RegistrationNumber: string; RegistrationAuthority: string? }`.
- Service execution: IDriverVehicleService.RegisterAsync: Task<VehicleDto> RegisterAsync( int userId, RegisterVehicleDto input) [DriverVehicleService.Management.cs:164](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs:164>) / Task<VehicleDto> RegisterAsync(int userId,RegisterVehicleDto input) [IDriverVehicleService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:7>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `VehicleDto { VehicleId: int; VehicleType: string?; IsActive: bool?; DeletedAt: DateTime?; RowVersion: byte[]?; Make: string?; Model: string?; ModelYear: short?; Color: string?; RegistrationNumber: string?; RegistrationAuthority: string?; PassengerCapacity: int?; IsVerified: bool }`
- Return/projection source: `Ok(result);`.


### 29. POST `/api/driver/vehicles/{vehicleId:int}/{operation:regex(^(deactivate|reactivate|remove|reverify)$)}`


- Controller/action: [DriverVehiclesController.cs:171](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:171>) DriverVehiclesController.ChangeState.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int vehicleId,
        string operation,
        [FromBody] VehicleStateDto input`.
- Request field contract: `VehicleStateDto { RowVersion: byte[] }`.
- Service execution: IDriverVehicleService.ChangeStateAsync: Task<VehicleDto> ChangeStateAsync( int userId, int vehicleId, string action, byte[] rowVersion) [DriverVehicleService.Management.cs:352](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs:352>) / Task<VehicleDto> ChangeStateAsync(int userId,int vehicleId,string action,byte[] rowVersion) [IDriverVehicleService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:9>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `VehicleDto { VehicleId: int; VehicleType: string?; IsActive: bool?; DeletedAt: DateTime?; RowVersion: byte[]?; Make: string?; Model: string?; ModelYear: short?; Color: string?; RegistrationNumber: string?; RegistrationAuthority: string?; PassengerCapacity: int?; IsVerified: bool }`
- Return/projection source: `Ok(result);`.


### 30. GET `/api/driver/vehicles/{vehicleId:int}/documents`


- Controller/action: [DriverVehiclesController.cs:199](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:199>) DriverVehiclesController.Documents.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int vehicleId`.
- Request field contract: `int vehicleId`.
- Service execution: IDriverVehicleService.GetVehicleDocumentsAsync: Task<List<DriverDocumentDto>> GetVehicleDocumentsAsync( int userId, int vehicleId) [DriverVehicleService.Management.cs:762](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs:762>) / Task<List<fyp_Humrah.DTOs.DriverDocuments.DriverDocumentDto>> GetVehicleDocumentsAsync(int userId,int vehicleId) [IDriverVehicleService.cs:11](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:11>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `DriverDocumentDto { DocumentId: int; VehicleId: int?; DocumentType: string?; VerificationStatus: string?; ExpiryDate: DateOnly?; UploadedAt: DateTime?; FileUrl: string }`
- Return/projection source: `Ok(documents);`.


### 31. POST `/api/driver/vehicles/{vehicleId:int}/documents`


- Controller/action: [DriverVehiclesController.cs:220](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:220>) DriverVehiclesController.UploadDocument.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int vehicleId,
        [FromForm] VehicleDocumentUploadDto input,
        CancellationToken ct`.
- Request field contract: `VehicleDocumentUploadDto { File: IFormFile; DocumentType: string; DocumentNumber: string? }`.
- Service execution: IDriverVehicleService.UploadDocumentAsync: Task<int> UploadDocumentAsync( int userId, int vehicleId, VehicleDocumentUploadDto input, CancellationToken ct = default) [DriverVehicleService.Management.cs:816](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs:816>) / Task<int> UploadDocumentAsync(int userId,int vehicleId,VehicleDocumentUploadDto input, CancellationToken ct=default) [IDriverVehicleService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:10>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { documentId = documentId });`.


### 32. POST `/api/driver-verification/submit`


- Controller/action: [DriverVerificationController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs:26>) DriverVerificationController.Submit.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromForm] DriverVerificationRequestDto request,
        CancellationToken cancellationToken`.
- Request field contract: `DriverVerificationRequestDto { VehicleType: string?; CnicNumber: string; CnicFront: IFormFile; CnicBack: IFormFile; IdentityPhoto: IFormFile; LicenseNumber: string; LicenseExpiryDate: DateTime?; DrivingLicenseImage: IFormFile; VehicleRegistrationDocument: IFormFile; Make: string; Model: string; ModelYear: short?; Color: string; RegistrationNumber: string; PassengerCapacity: int?; RegistrationAuthority: string?; VehicleFrontPhoto: IFormFile; VehicleRearPhoto: IFormFile; VehicleSidePhoto: IFormFile }`.
- Service execution: IDriverVerificationService.SubmitDriverVerificationAsync: Task<int> SubmitDriverVerificationAsync( int userId, DriverVerificationRequestDto request, CancellationToken cancellationToken = default) [DriverVerificationService.cs:143](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs:143>) / Task<int> SubmitDriverVerificationAsync( int userId, DriverVerificationRequestDto request, CancellationToken cancellationToken = default) [IDriverVerificationService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/IDriverVerificationService.cs:8>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { Message = "Driver verification completed (demo approval).", VehicleId = vehicleId, DriverVerified = true });`.


### 33. GET `/api/driver-verification/status`


- Controller/action: [DriverVerificationController.cs:71](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs:71>) DriverVerificationController.GetStatus.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `CancellationToken cancellationToken`.
- Request field contract: `CancellationToken cancellationToken`.
- Service execution: IDriverVerificationService.GetStatusAsync: Task<DriverVerificationStatusDto?> GetStatusAsync( int userId, CancellationToken cancellationToken = default) [DriverVerificationService.cs:118](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs:118>) / Task<DriverVerificationStatusDto?> GetStatusAsync( int userId, CancellationToken cancellationToken = default) [IDriverVerificationService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/IDriverVerificationService.cs:12>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `DriverVerificationStatusDto { DriverVerified: bool; CanSubmit: bool }`
- Return/projection source: `Ok(result);`.


### 34. POST `/api/groups`


- Controller/action: [GroupsController.cs:21](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:21>) GroupsController.Create.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `CreateGroupDto input`.
- Request field contract: `CreateGroupDto { GroupName: string; Description: string? }`.
- Service execution: IGroupService.CreateAsync: Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default ) [IRideRequestService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:9>) / Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default) [RideRequestService.cs:73](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:73>) / Task<object> CreateAsync(int userId,int rideId,CreateJourneyShareDto input) [IRideSharingService.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:4>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideRequestResponseDto { RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; InitiatedByUserId: int; RecipientUserId: int; RequestType: string; Direction: string; PickupLocation: string; DropoffLocation: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; PickupRouteKm: decimal?; DropoffRouteKm: decimal?; RequestedSeats: int; LuggageBags: int; RequestStatus: string; RequestedAt: DateTimeOffset?; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanAccept: bool; CanReject: bool; CanCancel: bool }`
- Return/projection source: `Ok(await _groups.CreateAsync(u, input)));`.


### 35. GET `/api/groups`


- Controller/action: [GroupsController.cs:25](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:25>) GroupsController.Mine.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IGroupService.GetMineAsync: Task<List<GroupDto>> GetMineAsync(int userId) [GroupService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:69>) / Task<List<GroupDto>> GetMineAsync(int userId) [IGroupService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:8>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupDto { GroupId: int; CreatorUserId: int; GroupName: string; Description: string?; IsActive: bool; CanManage: bool; MemberUserIds: List<int> }`
- Return/projection source: `Ok(await _groups.GetMineAsync(u)));`.


### 36. GET `/api/groups/{groupId:int}`


- Controller/action: [GroupsController.cs:29](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:29>) GroupsController.Get.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId`.
- Request field contract: `int groupId`.
- Service execution: IGroupService.GetAsync: Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [INotificationService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:10>) / Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>) / Task<PickupEtaDto> GetAsync(int userId, int rideId) [IPickupEtaService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:13>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }; PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(await _groups.GetAsync(u, groupId)));`.


### 37. PUT `/api/groups/{groupId:int}`


- Controller/action: [GroupsController.cs:33](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:33>) GroupsController.Update.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, CreateGroupDto input`.
- Request field contract: `CreateGroupDto { GroupName: string; Description: string? }`.
- Service execution: IGroupService.UpdateAsync: Task UpdateAsync( RideShare ride, bool finalize) [JourneyFareUpdater.cs:28](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/JourneyFareUpdater.cs:28>) / Task<GroupDto> UpdateAsync(int userId, int groupId, CreateGroupDto input) [GroupService.cs:99](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:99>) / Task<GroupDto> UpdateAsync(int userId, int groupId, CreateGroupDto input) [IGroupService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:10>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupDto { GroupId: int; CreatorUserId: int; GroupName: string; Description: string?; IsActive: bool; CanManage: bool; MemberUserIds: List<int> }`
- Return/projection source: `Ok(await _groups.UpdateAsync(u, groupId, input)));`.


### 38. POST `/api/groups/{groupId:int}/leave`


- Controller/action: [GroupsController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:37>) GroupsController.Leave.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId`.
- Request field contract: `int groupId`.
- Service execution: IGroupService.LeaveAsync: Task LeaveAsync(int userId, int groupId) [GroupService.cs:117](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:117>) / Task LeaveAsync(int userId, int groupId) [IGroupService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:12>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 39. DELETE `/api/groups/{groupId:int}/members/{memberUserId:int}`


- Controller/action: [GroupsController.cs:41](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:41>) GroupsController.Remove.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, int memberUserId`.
- Request field contract: `int groupId, int memberUserId`.
- Service execution: IGroupService.RemoveAsync: Task RemoveAsync(int userId, int groupId, int memberUserId) [GroupService.cs:122](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:122>) / Task RemoveAsync(int userId, int groupId, int memberUserId) [IGroupService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:13>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 40. POST `/api/groups/{groupId:int}/deactivate`


- Controller/action: [GroupsController.cs:46](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:46>) GroupsController.Deactivate.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId`.
- Request field contract: `int groupId`.
- Service execution: IGroupService.DeactivateAsync: Task DeactivateAsync(int userId, int groupId) [GroupService.cs:159](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:159>) / Task DeactivateAsync(int userId, int groupId) [IGroupService.cs:14](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:14>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 41. POST `/api/groups/{groupId:int}/invitations`


- Controller/action: [GroupsController.cs:50](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:50>) GroupsController.Invite.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, GroupInviteDto input`.
- Request field contract: `GroupInviteDto { ReceiverUserId: int }`.
- Service execution: IGroupService.InviteAsync: Task<GroupInvitationDto> InviteAsync(int userId, int groupId, GroupInviteDto input) [GroupService.cs:259](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:259>) / Task<GroupInvitationDto> InviteAsync(int userId, int groupId, GroupInviteDto input) [IGroupService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:15>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`
- Return/projection source: `Ok(await _groups.InviteAsync(u, groupId, input)));`.


### 42. GET `/api/groups/invitations`


- Controller/action: [GroupsController.cs:54](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:54>) GroupsController.Invitations.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IGroupService.GetInvitationsAsync: Task<List<GroupInvitationDto>> GetInvitationsAsync( int userId) [GroupService.cs:308](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:308>) / Task<List<GroupInvitationDto>> GetInvitationsAsync(int userId) [IGroupService.cs:17](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:17>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`
- Return/projection source: `Ok(await _groups.GetInvitationsAsync(u)));`.


### 43. POST `/api/groups/invitations/{invitationId:int}/accept`


- Controller/action: [GroupsController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:58>) GroupsController.Accept.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int invitationId`.
- Request field contract: `int invitationId`.
- Service execution: IGroupService.RespondAsync: Task<GroupInvitationDto> RespondAsync(int userId, int invitationId, bool accept) [GroupService.cs:318](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:318>) / Task<GroupInvitationDto> RespondAsync(int userId, int invitationId, bool accept) [IGroupService.cs:18](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:18>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`
- Return/projection source: `Ok(await _groups.RespondAsync(u, invitationId, true)));`.


### 44. POST `/api/groups/invitations/{invitationId:int}/reject`


- Controller/action: [GroupsController.cs:62](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:62>) GroupsController.Reject.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int invitationId`.
- Request field contract: `int invitationId`.
- Service execution: IGroupService.RespondAsync: Task<GroupInvitationDto> RespondAsync(int userId, int invitationId, bool accept) [GroupService.cs:318](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:318>) / Task<GroupInvitationDto> RespondAsync(int userId, int invitationId, bool accept) [IGroupService.cs:18](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:18>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`
- Return/projection source: `Ok(await _groups.RespondAsync(u, invitationId, false)));`.


### 45. POST `/api/groups/{groupId:int}/routes`


- Controller/action: [GroupsController.cs:66](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:66>) GroupsController.CreateRoute.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, CreateGroupRouteDto input,
        CancellationToken ct`.
- Request field contract: `CreateGroupRouteDto { RouteName: string; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; Stops: List<GroupStopDto> }`.
- Service execution: IGroupService.CreateRouteAsync: Task<GroupRouteDto> CreateRouteAsync(int userId, int groupId, CreateGroupRouteDto input, CancellationToken ct) [GroupService.cs:392](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:392>) / Task<GroupRouteDto> CreateRouteAsync(int userId, int groupId, CreateGroupRouteDto input, CancellationToken ct) [IGroupService.cs:20](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:20>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupRouteDto { GroupRouteId: int; GroupId: int }`
- Return/projection source: `Ok(await _groups.CreateRouteAsync(u, groupId, input, ct)));`.


### 46. GET `/api/groups/{groupId:int}/routes`


- Controller/action: [GroupsController.cs:71](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:71>) GroupsController.Routes.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId`.
- Request field contract: `int groupId`.
- Service execution: IGroupService.GetRoutesAsync: Task<List<GroupRouteDto>> GetRoutesAsync(int userId, int groupId) [GroupService.cs:462](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:462>) / Task<List<GroupRouteDto>> GetRoutesAsync(int userId, int groupId) [IGroupService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:22>) / Task<RouteResponseDto> GetRoutesAsync( RouteRequestDto request, CancellationToken cancellationToken = default ) [IRoutingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/IRoutingService.cs:5>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupRouteDto { GroupRouteId: int; GroupId: int }; RouteResponseDto { StraightLineDistanceMeters: double; AlternativesRequested: bool; Routes: List<RouteOptionDto>; Waypoints: List<RouteWaypointDto> }`
- Return/projection source: `Ok(await _groups.GetRoutesAsync(u, groupId)));`.


### 47. POST `/api/groups/{groupId:int}/routes/{routeId:int}/deactivate`


- Controller/action: [GroupsController.cs:75](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:75>) GroupsController.DeactivateRoute.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, int routeId`.
- Request field contract: `int groupId, int routeId`.
- Service execution: IGroupService.DeactivateRouteAsync: Task DeactivateRouteAsync(int userId, int groupId, int routeId) [GroupService.cs:595](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:595>) / Task DeactivateRouteAsync(int userId, int groupId, int routeId) [IGroupService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:27>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 48. POST `/api/groups/{groupId:int}/schedules`


- Controller/action: [GroupsController.cs:80](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:80>) GroupsController.CreateSchedule.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId,
        CreateGroupScheduleDto input`.
- Request field contract: `CreateGroupScheduleDto { GroupRouteId: int; DaysOfWeekMask: int; DepartureTime: TimeOnly; WindowStartTime: TimeOnly; WindowEndTime: TimeOnly; EffectiveFrom: DateOnly; EffectiveUntil: DateOnly? }`.
- Service execution: IGroupService.CreateScheduleAsync: Task<GroupScheduleDto> CreateScheduleAsync(int userId, int groupId, CreateGroupScheduleDto input) [GroupService.cs:517](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:517>) / Task<GroupScheduleDto> CreateScheduleAsync(int userId, int groupId, CreateGroupScheduleDto input) [IGroupService.cs:23](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:23>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupScheduleDto { GroupScheduleId: int; GroupId: int }`
- Return/projection source: `Ok(await _groups.CreateScheduleAsync(u, groupId, input)));`.


### 49. GET `/api/groups/{groupId:int}/schedules`


- Controller/action: [GroupsController.cs:85](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:85>) GroupsController.Schedules.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId`.
- Request field contract: `int groupId`.
- Service execution: IGroupService.GetSchedulesAsync: Task<List<GroupScheduleDto>> GetSchedulesAsync(int userId, int groupId) [GroupService.cs:561](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:561>) / Task<List<GroupScheduleDto>> GetSchedulesAsync(int userId, int groupId) [IGroupService.cs:25](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:25>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupScheduleDto { GroupScheduleId: int; GroupId: int }`
- Return/projection source: `Ok(await _groups.GetSchedulesAsync(u, groupId)));`.


### 50. POST `/api/groups/{groupId:int}/schedules/{scheduleId:int}/deactivate`


- Controller/action: [GroupsController.cs:89](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:89>) GroupsController.DeactivateSchedule.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, int scheduleId`.
- Request field contract: `int groupId, int scheduleId`.
- Service execution: IGroupService.DeactivateScheduleAsync: Task DeactivateScheduleAsync(int userId, int groupId, int scheduleId) [GroupService.cs:622](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:622>) / Task DeactivateScheduleAsync(int userId, int groupId, int scheduleId) [IGroupService.cs:28](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:28>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 51. GET `/api/groups/{groupId:int}/schedules/{scheduleId:int}/occurrences`


- Controller/action: [GroupsController.cs:94](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:94>) GroupsController.Occurrences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, int scheduleId, [FromQuery] int days = 14`.
- Request field contract: `int groupId, int scheduleId, [FromQuery] int days = 14`.
- Service execution: IGroupService.GetOccurrencesAsync: Task<List<GroupOccurrenceDto>> GetOccurrencesAsync( int userId, int groupId, int scheduleId, int days) [GroupService.cs:664](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:664>) / Task<List<GroupOccurrenceDto>> GetOccurrencesAsync( int userId, int groupId, int scheduleId, int days) [IGroupService.cs:30](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:30>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `GroupOccurrenceDto { LocalDate: DateOnly; DepartureUtc: DateTime; Status: string; Rides: List<GroupOccurrenceRideDto> }`
- Return/projection source: `Ok(await _groups.GetOccurrencesAsync(u, groupId, scheduleId, days)));`.


### 52. POST `/api/safety/rides/{rideId:int}/shares`


- Controller/action: [JourneySharingController.cs:10](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:10>) JourneySharingController.Create.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,CreateJourneyShareDto input`.
- Request field contract: `CreateJourneyShareDto { BookingId: int?; ExpiresMinutes: int; IncludeOwnLocation: bool }`.
- Service execution: IRideSharingService.CreateAsync: Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default ) [IRideRequestService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:9>) / Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default) [RideRequestService.cs:73](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:73>) / Task<object> CreateAsync(int userId,int rideId,CreateJourneyShareDto input) [IRideSharingService.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:4>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideRequestResponseDto { RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; InitiatedByUserId: int; RecipientUserId: int; RequestType: string; Direction: string; PickupLocation: string; DropoffLocation: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; PickupRouteKm: decimal?; DropoffRouteKm: decimal?; RequestedSeats: int; LuggageBags: int; RequestStatus: string; RequestedAt: DateTimeOffset?; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanAccept: bool; CanReject: bool; CanCancel: bool }`
- Return/projection source: `Ok(await sharing.CreateAsync(id,rideId,input));`.


### 53. GET `/api/safety/shares`


- Controller/action: [JourneySharingController.cs:17](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:17>) JourneySharingController.List.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IRideSharingService.ListAsync: Task<object> ListAsync(int userId) [AuthSessionService.cs:102](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:102>) / Task<object> ListAsync(int userId) [IRideSharingService.cs:6](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:6>) / Task<object> ListAsync(int userId) [RideSharingService.cs:39](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:39>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await sharing.ListAsync(id));`.


### 54. DELETE `/api/safety/shares/{shareId:int}`


- Controller/action: [JourneySharingController.cs:24](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:24>) JourneySharingController.Revoke.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int shareId`.
- Request field contract: `int shareId`.
- Service execution: IRideSharingService.RevokeAsync: Task RevokeAsync(int userId,Guid? sessionId) [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>) / Task RevokeAsync(int userId,int shareId) [IRideSharingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:5>) / Task RevokeAsync(int userId,int shareId) [RideSharingService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:29>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.


### 55. POST `/api/safety/shared-journeys/read`


- Controller/action: [JourneySharingController.cs:30](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:30>) JourneySharingController.Read.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `ReadJourneyShareDto input`.
- Request field contract: `ReadJourneyShareDto { Token: string }`.
- Service execution: IRideSharingService.ReadAsync: Task<object> ReadAsync(string token) [IRideSharingService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:7>) / Task<object> ReadAsync(string token) [RideSharingService.cs:44](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:44>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await sharing.ReadAsync(input.Token));`.


### 56. GET `/journey-share`


- Controller/action: [JourneySharingController.cs:33](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:33>) JourneySharingController.Viewer.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: `hash.slice`, `history.replaceState`, `JSON.stringify`, `r.json`, `document.getElementById`, `JSON.stringify`, `document.getElementById`.
- Declared return: `ContentResult`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Content(""" <!doctype html><html><head><meta name="viewport" content="width=device-width, initial-scale=1"><title>HumRah journey</title></head><body><h1>HumRah shared journey</h1><p>Local network access is required. This does not contact emergency services.</p><pre id="state">Loading…</pre><script> const token=new URLSearchParams(location.hash.slice(1)).get('token');`.


### 57. GET `/api/locations/search`


- Controller/action: [LocationsController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs:28>) LocationsController.Search.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] string? query`.
- Request field contract: `[FromQuery] string? query`.
- Service execution: ILocationService.Search: List<LocationDto> Search(string query) [ILocationService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/ILocationService.cs:8>) / List<LocationDto> Search(string query) [LocationService.cs:36](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs:36>); _logger.LogError: .
- Declared return: `IActionResult`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `LocationDto { Id: long; Name: string; Category: string; Latitude: double; Longitude: double; DistanceMeters: double? }`
- Return/projection source: `Ok(locations);`; `StatusCode(503, new { message = "Location search is unavailable." });`.


### 58. GET `/api/locations/reverse`


- Controller/action: [LocationsController.cs:69](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs:69>) LocationsController.ReverseGeocode.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] double? latitude,
            [FromQuery] double? longitude`.
- Request field contract: `[FromQuery] double? latitude,
            [FromQuery] double? longitude`.
- Service execution: ILocationService.ReverseGeocode: LocationDto? ReverseGeocode( CoordinateDto point ) [ILocationService.cs:11](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/ILocationService.cs:11>) / LocationDto? ReverseGeocode( CoordinateDto point) [LocationService.cs:121](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs:121>); _logger.LogError: .
- Declared return: `IActionResult`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `CoordinateDto { Latitude: double; Longitude: double }; LocationDto { Id: long; Name: string; Category: string; Latitude: double; Longitude: double; DistanceMeters: double? }`
- Return/projection source: `Ok(location);`; `StatusCode(503, new { message = "Reverse geocoding is unavailable." });`.


### 59. GET `/api/notifications`


- Controller/action: [NotificationController.cs:22](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:22>) NotificationController.Get.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] int? beforeId = null,
            [FromQuery] int take = 30`.
- Request field contract: `[FromQuery] int? beforeId = null,
            [FromQuery] int take = 30`.
- Service execution: INotificationService.GetAsync: Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [INotificationService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:10>) / Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>) / Task<PickupEtaDto> GetAsync(int userId, int rideId) [IPickupEtaService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:13>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }; PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok( await _notifications.GetAsync(userId, beforeId, take)));`.


### 60. GET `/api/notifications/unread-count`


- Controller/action: [NotificationController.cs:30](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:30>) NotificationController.GetUnreadCount.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: INotificationService.GetUnreadCountAsync: Task<int> GetUnreadCountAsync(int userId) [INotificationService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:13>) / Task<int> GetUnreadCountAsync(int userId) [NotificationService.cs:103](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:103>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { unreadCount = await _notifications.GetUnreadCountAsync(userId) }));`.


### 61. GET `/api/notifications/{id:int}`


- Controller/action: [NotificationController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:39>) NotificationController.GetById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: INotificationService.GetByIdAsync: await GetByIdAsync(userId, id) ) [BookingService.cs:584](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:584>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId) [BookingService.cs:597](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:597>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId ) [IBookingService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:21>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `BookingResponseDto { BookingId: int; RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ConfirmedAt: DateTimeOffset?; ScheduledPickupAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; SeatNumbers: List<int>; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanCancel: bool }`
- Return/projection source: `Ok( await _notifications.GetByIdAsync(userId, id)));`.


### 62. PATCH `/api/notifications/{id:int}/acknowledge`


- Controller/action: [NotificationController.cs:46](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:46>) NotificationController.Acknowledge.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: INotificationService.AcknowledgeAsync: Task AcknowledgeAsync(int userId, int id) [INotificationService.cs:14](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:14>) / Task AcknowledgeAsync(int userId, int id) [NotificationService.cs:109](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:109>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.


### 63. PATCH `/api/notifications/{id:int}/read`


- Controller/action: [NotificationController.cs:57](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:57>) NotificationController.MarkRead.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: INotificationService.MarkReadAsync: Task MarkReadAsync(int userId, int rideId, int bookingId, MarkMessagesReadDto input) [IMessagingService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs:22>) / Task MarkReadAsync(int userId, int rideId, int bookingId, MarkMessagesReadDto input) [MessagingService.cs:276](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:276>) / Task MarkReadAsync(int userId, int id) [INotificationService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:15>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.


### 64. PATCH `/api/notifications/read-all`


- Controller/action: [NotificationController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:67>) NotificationController.MarkAllRead.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: INotificationService.MarkAllReadAsync: Task MarkAllReadAsync(int userId) [INotificationService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:16>) / Task MarkAllReadAsync(int userId) [NotificationService.cs:147](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:147>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.


### 65. POST `/api/rides/{rideId:int}/tracking/pickup-eta/refresh`


- Controller/action: [PickupEtaController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:26>) PickupEtaController.Refresh.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, CancellationToken cancellationToken`.
- Request field contract: `int rideId, CancellationToken cancellationToken`.
- Service execution: IPickupEtaService.RefreshAsync: Task<object> RefreshAsync(string raw) [AuthSessionService.cs:57](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:57>) / Task<PickupEtaDto> RefreshAsync( int userId, int rideId, CancellationToken cancellationToken = default) [IPickupEtaService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:8>) / Task<PickupEtaDto> RefreshAsync( int userId, int rideId, CancellationToken cancellationToken = default) [PickupEtaService.cs:68](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:68>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(result);`.


### 66. GET `/api/rides/{rideId:int}/tracking/pickup-eta`


- Controller/action: [PickupEtaController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:39>) PickupEtaController.Get.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IPickupEtaService.GetAsync: Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [INotificationService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:10>) / Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>) / Task<PickupEtaDto> GetAsync(int userId, int rideId) [IPickupEtaService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:13>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }; PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(result);`.


### 67. POST `/api/rides/{rideId:int}/tracking/driver-stops/{stopId:int}/complete`


- Controller/action: [PickupEtaController.cs:50](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:50>) PickupEtaController.CompleteDriverStop.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int stopId`.
- Request field contract: `int rideId, int stopId`.
- Service execution: IPickupEtaService.CompleteDriverStopAsync: Task<PickupEtaDto> CompleteDriverStopAsync( int userId, int rideId, int stopId) [IPickupEtaService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:16>) / Task<PickupEtaDto> CompleteDriverStopAsync( int userId, int rideId, int stopId) [PickupEtaService.cs:513](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:513>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(result);`.


### 68. GET `/api/profile/rider/activity`


- Controller/action: [ProfileActivityController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileActivityController.cs:27>) ProfileActivityController.GetRiderActivity.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileActivityService.GetRiderActivityAsync: Task<ActivityOverviewDto?> GetRiderActivityAsync(int userId) [IProfileActivityService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/IProfileActivityService.cs:8>) / Task<ActivityOverviewDto?> GetRiderActivityAsync( int userId) [ProfileActivityService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs:21>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `ActivityOverviewDto { Role: string; TotalRides: int; CompletedRides: int; RatingCount: int; AverageRating: double?; History: List<RideHistoryItemDto>; ReceivedRatings: List<ReceivedRatingDto> }`
- Return/projection source: `Ok(activity);`.


### 69. GET `/api/profile/driver/activity`


- Controller/action: [ProfileActivityController.cs:57](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileActivityController.cs:57>) ProfileActivityController.GetDriverActivity.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileActivityService.GetDriverActivityAsync: Task<ActivityOverviewDto?> GetDriverActivityAsync(int userId) [IProfileActivityService.cs:11](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/IProfileActivityService.cs:11>) / Task<ActivityOverviewDto?> GetDriverActivityAsync( int userId) [ProfileActivityService.cs:83](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs:83>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `ActivityOverviewDto { Role: string; TotalRides: int; CompletedRides: int; RatingCount: int; AverageRating: double?; History: List<RideHistoryItemDto>; ReceivedRatings: List<ReceivedRatingDto> }`
- Return/projection source: `Ok(activity);`.


### 70. GET `/api/Profile/me`


- Controller/action: [ProfileController.cs:21](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:21>) ProfileController.GetMyProfile.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetMyProfileAsync: Task<MyProfileDto?> GetMyProfileAsync(int userId) [IProfileService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:7>) / Task<MyProfileDto?> GetMyProfileAsync(int userId) [ProfileService.cs:33](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:33>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `MyProfileDto { UserId: int; FullName: string?; Email: string?; PhoneNumber: string?; Gender: string?; CurrentMode: string?; DriverVerified: bool; EmailVerified: bool; PhoneVerified: bool; EmergencyContactCount: int; ProfileCompletion: ProfileCompletionDto; CreatedAt: DateTime?; ProfileImageUrl: string?; DriverEligibility: DriverEligibilityDto? }`
- Return/projection source: `Ok(profile);`.


### 71. GET `/api/Profile/mode`


- Controller/action: [ProfileController.cs:42](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:42>) ProfileController.GetMode.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetModeAsync: Task<string?> GetModeAsync(int userId) [IProfileService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:7>) / Task<string?> GetModeAsync(int userId) [ProfileService.cs:173](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:173>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { Mode = await _profileService.GetModeAsync(userId) });`.


### 72. PUT `/api/Profile/mode`


- Controller/action: [ProfileController.cs:51](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:51>) ProfileController.UpdateMode.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdateModeDto request`.
- Request field contract: `UpdateModeDto { Mode: string }`.
- Service execution: IProfileService.ChangeModeAsync: Task<ModeChangeResult> ChangeModeAsync(int userId, string mode) [IProfileService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:9>) / Task<ModeChangeResult> ChangeModeAsync(int userId, string mode) [ProfileService.cs:179](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:179>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), ModeChangeResult.InvalidMode => BadRequest(new { Message = "Mode must be Rider or Driver." }), ModeChangeResult.ActiveJourney => Conflict(new { Message = "Finish your active journey before changing mode." }), _ => NotFound() };`.


### 73. PUT `/api/Profile/personal`


- Controller/action: [ProfileController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:67>) ProfileController.UpdatePersonalInfo.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdatePersonalInfoDto request`.
- Request field contract: `UpdatePersonalInfoDto { FullName: string; Gender: string? }`.
- Service execution: IProfileService.UpdatePersonalInfoAsync: Task<bool> UpdatePersonalInfoAsync(int userId,UpdatePersonalInfoDto request) [IProfileService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:12>) / Task<bool> UpdatePersonalInfoAsync( int userId, UpdatePersonalInfoDto request) [ProfileService.cs:219](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:219>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.


### 74. GET `/api/Profile/emergency-contacts`


- Controller/action: [ProfileController.cs:93](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:93>) ProfileController.GetEmergencyContacts.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetEmergencyContactsAsync: Task<List<EmergencyContactDto>> GetEmergencyContactsAsync(int userId) [IProfileService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:12>) / Task<List<EmergencyContactDto>> GetEmergencyContactsAsync(int userId) [ProfileService.cs:240](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:240>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `EmergencyContactDto { ContactId: int; ContactName: string?; PhoneNumber: string?; Relationship: string?; IsPrimary: bool? }`
- Return/projection source: `Ok(contacts);`.


### 75. POST `/api/Profile/emergency-contacts`


- Controller/action: [ProfileController.cs:107](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:107>) ProfileController.AddEmergencyContact.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] AddEmergencyContactDto request`.
- Request field contract: `AddEmergencyContactDto { ContactName: string; PhoneNumber: string; Relationship: string }`.
- Service execution: IProfileService.AddEmergencyContactAsync: Task<AddEmergencyContactResult> AddEmergencyContactAsync(int userId,AddEmergencyContactDto request) [IProfileService.cs:14](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:14>) / Task<AddEmergencyContactResult> AddEmergencyContactAsync( int userId, AddEmergencyContactDto request) [ProfileService.cs:260](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:260>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `AddEmergencyContactResult { ContactId: int?; Error: string? }`
- Return/projection source: `Created( $"/api/profile/emergency-contacts/{result.ContactId}", new { result.ContactId });`.


### 76. PUT `/api/Profile/emergency-contacts/{contactId:int}`


- Controller/action: [ProfileController.cs:144](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:144>) ProfileController.UpdateEmergencyContact.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int contactId,
            [FromBody] AddEmergencyContactDto request`.
- Request field contract: `AddEmergencyContactDto { ContactName: string; PhoneNumber: string; Relationship: string }`.
- Service execution: IProfileService.UpdateEmergencyContactAsync: Task<ContactChangeResult> UpdateEmergencyContactAsync(int userId,int contactId,AddEmergencyContactDto request) [IProfileService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:16>) / Task<ContactChangeResult> UpdateEmergencyContactAsync(int userId, int contactId, AddEmergencyContactDto request) [ProfileService.cs:308](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:308>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 77. DELETE `/api/Profile/emergency-contacts/{contactId:int}`


- Controller/action: [ProfileController.cs:158](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:158>) ProfileController.DeleteEmergencyContact.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int contactId`.
- Request field contract: `int contactId`.
- Service execution: IProfileService.DeleteEmergencyContactAsync: Task<ContactChangeResult> DeleteEmergencyContactAsync(int userId,int contactId) [IProfileService.cs:18](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:18>) / Task<ContactChangeResult> DeleteEmergencyContactAsync(int userId, int contactId) [ProfileService.cs:349](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:349>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 78. PATCH `/api/Profile/emergency-contacts/{contactId:int}/primary`


- Controller/action: [ProfileController.cs:171](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:171>) ProfileController.SetPrimaryEmergencyContact.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int contactId`.
- Request field contract: `int contactId`.
- Service execution: IProfileService.SetPrimaryEmergencyContactAsync: Task<ContactChangeResult> SetPrimaryEmergencyContactAsync(int userId,int contactId) [IProfileService.cs:20](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:20>) / Task<ContactChangeResult> SetPrimaryEmergencyContactAsync(int userId, int contactId) [ProfileService.cs:403](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:403>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 79. PUT `/api/Profile/email`


- Controller/action: [ProfileController.cs:208](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:208>) ProfileController.UpdateEmail.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdateEmailDto request`.
- Request field contract: `UpdateEmailDto { NewEmail: string; CurrentPassword: string }`.
- Service execution: IProfileService.UpdateEmailAsync: Task<EmailUpdateResult> UpdateEmailAsync(int userId,UpdateEmailDto request) [IProfileService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:22>) / Task<EmailUpdateResult> UpdateEmailAsync( int userId, UpdateEmailDto request) [ProfileService.cs:443](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:443>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), EmailUpdateResult.UserNotFound => NotFound(), EmailUpdateResult.WrongPassword => BadRequest(new { Message = "Incorrect current password." }), EmailUpdateResult.SameEmail => BadRequest(new { Message = "New email is same as current email." }), EmailUpdateResult.EmailAlreadyUsed => Conflict(new { Message = "Email already registered." }), _ => StatusCode(500, new { Message = "Email update failed." }) };`.


### 80. PUT `/api/Profile/phone`


- Controller/action: [ProfileController.cs:259](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:259>) ProfileController.UpdatePhoneNumber.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdatePhoneNumberDto request`.
- Request field contract: `UpdatePhoneNumberDto { NewPhoneNumber: string; CurrentPassword: string }`.
- Service execution: IProfileService.UpdatePhoneNumberAsync: Task<PhoneUpdateResult> UpdatePhoneNumberAsync(int userId,UpdatePhoneNumberDto request) [IProfileService.cs:24](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:24>) / Task<PhoneUpdateResult> UpdatePhoneNumberAsync( int userId, UpdatePhoneNumberDto request) [ProfileService.cs:534](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:534>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), PhoneUpdateResult.UserNotFound => NotFound(), PhoneUpdateResult.WrongPassword => BadRequest(new { Message = "Incorrect current password." }), PhoneUpdateResult.SamePhone => BadRequest(new { Message = "Phone number is unchanged." }), PhoneUpdateResult.PhoneAlreadyUsed => Conflict(new { Message = "Phone number already registered." }), _ => StatusCode(500, new { Message = "Could not update phone number." }) };`.


### 81. POST `/api/Profile/email`


- Controller/action: [ProfileController.cs:305](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:305>) ProfileController.AddEmail.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdateEmailDto request`.
- Request field contract: `UpdateEmailDto { NewEmail: string; CurrentPassword: string }`.
- Service execution: IProfileService.AddEmailAsync: Task<EmailUpdateResult> AddEmailAsync(int userId, UpdateEmailDto request) [IProfileService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:27>) / Task<EmailUpdateResult> AddEmailAsync( int userId, UpdateEmailDto request) [ProfileService.cs:607](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:607>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), EmailUpdateResult.EmailAlreadyPresent => Conflict(new { Message = "Email already exists. Use Update Email." }), EmailUpdateResult.EmailAlreadyUsed => Conflict(new { Message = "Email is already registered." }), EmailUpdateResult.WrongPassword => BadRequest(new { Message = "Incorrect current password." }), EmailUpdateResult.UserNotFound => NotFound(), _ => StatusCode(500) };`.


### 82. POST `/api/Profile/phone`


- Controller/action: [ProfileController.cs:343](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:343>) ProfileController.AddPhone.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdatePhoneNumberDto request`.
- Request field contract: `UpdatePhoneNumberDto { NewPhoneNumber: string; CurrentPassword: string }`.
- Service execution: IProfileService.AddPhoneNumberAsync: Task<PhoneUpdateResult> AddPhoneNumberAsync(int userId, UpdatePhoneNumberDto request) [IProfileService.cs:28](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:28>) / Task<PhoneUpdateResult> AddPhoneNumberAsync( int userId, UpdatePhoneNumberDto request) [ProfileService.cs:690](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:690>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), PhoneUpdateResult.PhoneAlreadyPresent => Conflict(new { Message = "Phone already exists. Use Update Phone." }), PhoneUpdateResult.PhoneAlreadyUsed => Conflict(new { Message = "Phone number already registered." }), PhoneUpdateResult.WrongPassword => BadRequest(new { Message = "Incorrect current password." }), PhoneUpdateResult.UserNotFound => NotFound(), _ => StatusCode(500) };`.


### 83. PUT `/api/Profile/password`


- Controller/action: [ProfileController.cs:384](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:384>) ProfileController.ChangePassword.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] ChangePasswordDto request`.
- Request field contract: `ChangePasswordDto { CurrentPassword: string; NewPassword: string; ConfirmPassword: string }`.
- Service execution: IProfileService.ChangePasswordAsync: Task<IdentityResult> ChangePasswordAsync(int userId,string current,string replacement) [AuthSessionService.cs:109](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:109>) / Task<PasswordChangeResult> ChangePasswordAsync(int userId, ChangePasswordDto request) [IProfileService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:29>) / Task<PasswordChangeResult> ChangePasswordAsync(int userId, ChangePasswordDto request) [ProfileService.cs:762](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:762>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), PasswordChangeResult.UserNotFound => NotFound(new { Message = "User not found." }), PasswordChangeResult.WrongCurrentPassword => BadRequest(new { Message = "Current password is incorrect." }), PasswordChangeResult.WeakPassword => BadRequest(new { Message = "New password does not meet password requirements." }), _ => StatusCode(500, new { Message = "Password update failed." }) };`.


### 84. PUT `/api/Profile/photo`


- Controller/action: [ProfileController.cs:431](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:431>) ProfileController.UploadProfilePhoto.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromForm] IFormFile? image`.
- Request field contract: `[FromForm] IFormFile? image`.
- Service execution: IProfileService.UploadProfilePhotoAsync: Task<ProfilePhotoUploadResult> UploadProfilePhotoAsync(int userId,IFormFile? image) [IProfileService.cs:31](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:31>) / Task<ProfilePhotoUploadResult> UploadProfilePhotoAsync( int userId, IFormFile? image) [ProfileService.cs:804](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:804>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { Message = "Profile photo updated.", ProfileImageUrl = "/api/profile/photo" }), ProfilePhotoUploadResult.UserNotFound => NotFound(), ProfilePhotoUploadResult.FileTooLarge => BadRequest(new { Message = "Maximum photo size is 2 MB." }), ProfilePhotoUploadResult.InvalidFile => BadRequest(new { Message = "Only valid JPG/PNG images are allowed." }), _ => StatusCode(500) };`.


### 85. GET `/api/Profile/photo`


- Controller/action: [ProfileController.cs:474](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:474>) ProfileController.GetProfilePhoto.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetProfilePhotoAsync: Task<ProfilePhotoFile?> GetProfilePhotoAsync(int userId) [IProfileService.cs:34](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:34>) / Task<ProfilePhotoFile?> GetProfilePhotoAsync( int userId) [ProfileService.cs:876](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:876>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `ProfilePhotoFile { Content: byte[]; ContentType: string }`
- Return/projection source: `File(photo.Content, photo.ContentType);`.


### 86. GET `/api/Profile/rider/preferences`


- Controller/action: [ProfileController.cs:494](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:494>) ProfileController.GetRiderPreferences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetRiderPreferencesAsync: Task<List<RiderPreferenceDto>> GetRiderPreferencesAsync(int userId) [IProfileService.cs:36](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:36>) / Task<List<RiderPreferenceDto>> GetRiderPreferencesAsync(int userId) [ProfileService.cs:904](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:904>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RiderPreferenceDto { PreferenceId: int; PreferenceCode: string?; PreferenceName: string?; ValueType: string?; BooleanValue: bool?; NumberValue: int? }`
- Return/projection source: `Ok(result);`.


### 87. PUT `/api/Profile/rider/preferences`


- Controller/action: [ProfileController.cs:508](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:508>) ProfileController.SaveRiderPreferences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] SaveRiderPreferencesDto request`.
- Request field contract: `SaveRiderPreferencesDto { Preferences: List<RiderPreferenceValueDto> }`.
- Service execution: IProfileService.SaveRiderPreferencesAsync: Task<RiderPreferenceResult> SaveRiderPreferencesAsync(int userId,SaveRiderPreferencesDto request) [IProfileService.cs:38](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:38>) / Task<RiderPreferenceResult> SaveRiderPreferencesAsync( int userId, SaveRiderPreferencesDto request) [ProfileService.cs:960](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:960>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), RiderPreferenceResult.UserNotFound => NotFound(), RiderPreferenceResult.InvalidPreference => BadRequest(new { Message = "Invalid rider preferences." }), _ => StatusCode(500) };`.


### 88. GET `/api/Profile/driver/preferences`


- Controller/action: [ProfileController.cs:538](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:538>) ProfileController.GetDriverPreferences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetDriverPreferencesAsync: Task<List<DriverPreferenceDto>> GetDriverPreferencesAsync(int userId) [IProfileService.cs:40](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:40>) / Task<List<DriverPreferenceDto>> GetDriverPreferencesAsync(int userId) [ProfileService.cs:1103](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:1103>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `DriverPreferenceDto { PreferenceId: int; PreferenceCode: string?; PreferenceName: string?; ValueType: string?; BooleanValue: bool?; NumberValue: int? }`
- Return/projection source: `Ok(preferences);`.


### 89. PUT `/api/Profile/driver/preferences`


- Controller/action: [ProfileController.cs:552](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:552>) ProfileController.SaveDriverPreferences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] SaveDriverPreferencesDto request`.
- Request field contract: `SaveDriverPreferencesDto { Preferences: List<DriverPreferenceValueDto> }`.
- Service execution: IProfileService.SaveDriverPreferencesAsync: Task<DriverPreferenceResult> SaveDriverPreferencesAsync(int userId,SaveDriverPreferencesDto request) [IProfileService.cs:42](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:42>) / Task<DriverPreferenceResult> SaveDriverPreferencesAsync( int userId, SaveDriverPreferencesDto request) [ProfileService.cs:1150](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:1150>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), DriverPreferenceResult.UserNotFound => NotFound(), DriverPreferenceResult.InvalidPreference => BadRequest(new { Message = "Invalid driver preferences." }), _ => StatusCode(500) };`.


### 90. GET `/api/Profile/driver/journey-preferences`


- Controller/action: [ProfileController.cs:581](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:581>) ProfileController.GetDriverJourneyPreferences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetDriverJourneyPreferencesAsync: Task<List<DriverPreferenceDto>> GetDriverJourneyPreferencesAsync(int userId) [ProfileService.cs:1280](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:1280>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `DriverPreferenceDto { PreferenceId: int; PreferenceCode: string?; PreferenceName: string?; ValueType: string?; BooleanValue: bool?; NumberValue: int? }`
- Return/projection source: `Ok(preferences);`.


### 91. GET `/api/rides/{rideId:int}/lifecycle`


- Controller/action: [RideLifecycleController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:28>) RideLifecycleController.GetState.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IRideLifecycleService.GetStateAsync: Task<RideLifecycleDto> GetStateAsync( int userId, int rideId ) [IRideLifecycleService.cs:66](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:66>) / Task<RideLifecycleDto> GetStateAsync( int userId, int rideId) [RideLifecycleService.cs:1339](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:1339>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.


### 92. POST `/api/rides/{rideId:int}/lifecycle/start`


- Controller/action: [RideLifecycleController.cs:33](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:33>) RideLifecycleController.Start.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IRideLifecycleService.ChangeRideAsync: Task<RideLifecycleDto> ChangeRideAsync( int userId, int rideId, string action, byte[]? expectedVersion = null ) [IRideLifecycleService.cs:72](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:72>) / await ChangeRideAsync( userId, rideId, "start" ) [RideLifecycleService.cs:62](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:62>) / await ChangeRideAsync( userId, rideId, "complete" ) [RideLifecycleService.cs:135](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:135>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.


### 93. POST `/api/rides/{rideId:int}/lifecycle/complete`


- Controller/action: [RideLifecycleController.cs:38](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:38>) RideLifecycleController.Complete.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IRideLifecycleService.ChangeRideAsync: Task<RideLifecycleDto> ChangeRideAsync( int userId, int rideId, string action, byte[]? expectedVersion = null ) [IRideLifecycleService.cs:72](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:72>) / await ChangeRideAsync( userId, rideId, "start" ) [RideLifecycleService.cs:62](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:62>) / await ChangeRideAsync( userId, rideId, "complete" ) [RideLifecycleService.cs:135](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:135>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.


### 94. POST `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/arrive`


- Controller/action: [RideLifecycleController.cs:43](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:43>) RideLifecycleController.Arrive.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId`.
- Request field contract: `int rideId, int bookingId`.
- Service execution: IRideLifecycleService.ChangePassengerAsync: Task<RideLifecycleDto> ChangePassengerAsync( int userId, int rideId, int bookingId, string action ) [IRideLifecycleService.cs:80](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:80>) / await ChangePassengerAsync( userId, rideId, bookingId, "arrive" ) [RideLifecycleService.cs:76](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:76>) / await ChangePassengerAsync( userId, rideId, bookingId, "pickup" ) [RideLifecycleService.cs:91](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:91>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.


### 95. POST `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/pickup`


- Controller/action: [RideLifecycleController.cs:48](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:48>) RideLifecycleController.Pickup.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId`.
- Request field contract: `int rideId, int bookingId`.
- Service execution: IRideLifecycleService.ChangePassengerAsync: Task<RideLifecycleDto> ChangePassengerAsync( int userId, int rideId, int bookingId, string action ) [IRideLifecycleService.cs:80](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:80>) / await ChangePassengerAsync( userId, rideId, bookingId, "arrive" ) [RideLifecycleService.cs:76](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:76>) / await ChangePassengerAsync( userId, rideId, bookingId, "pickup" ) [RideLifecycleService.cs:91](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:91>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.


### 96. POST `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/drop-off`


- Controller/action: [RideLifecycleController.cs:53](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:53>) RideLifecycleController.Dropoff.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId`.
- Request field contract: `int rideId, int bookingId`.
- Service execution: IRideLifecycleService.ChangePassengerAsync: Task<RideLifecycleDto> ChangePassengerAsync( int userId, int rideId, int bookingId, string action ) [IRideLifecycleService.cs:80](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:80>) / await ChangePassengerAsync( userId, rideId, bookingId, "arrive" ) [RideLifecycleService.cs:76](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:76>) / await ChangePassengerAsync( userId, rideId, bookingId, "pickup" ) [RideLifecycleService.cs:91](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:91>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.


### 97. POST `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/no-show`


- Controller/action: [RideLifecycleController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:58>) RideLifecycleController.NoShow.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId`.
- Request field contract: `int rideId, int bookingId`.
- Service execution: IRideLifecycleService.ChangePassengerAsync: Task<RideLifecycleDto> ChangePassengerAsync( int userId, int rideId, int bookingId, string action ) [IRideLifecycleService.cs:80](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:80>) / await ChangePassengerAsync( userId, rideId, bookingId, "arrive" ) [RideLifecycleService.cs:76](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:76>) / await ChangePassengerAsync( userId, rideId, bookingId, "pickup" ) [RideLifecycleService.cs:91](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:91>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.


### 98. GET `/api/matching/rider/{tripPlanId:int}/rides`


- Controller/action: [RideMatchingController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:35>) RideMatchingController.FindRides.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int tripPlanId,
            CancellationToken cancellationToken`.
- Request field contract: `int tripPlanId,
            CancellationToken cancellationToken`.
- Service execution: IRideMatchingService.FindRidesForRiderAsync: Task<RideMatchingResponseDto> FindRidesForRiderAsync( int userId, int tripPlanId, CancellationToken cancellationToken = default ) [IRideMatchingService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/IRideMatchingService.cs:8>) / Task<RideMatchingResponseDto> FindRidesForRiderAsync( int userId, int tripPlanId, CancellationToken cancellationToken = default) [RideMatchingService.cs:47](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/RideMatchingService.cs:47>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideMatchingResponseDto { CandidatesConsidered: int; CandidateLimitReached: bool; Matches: List<RideMatchDto> }`
- Return/projection source: `Ok(result);`.


### 99. GET `/api/matching/driver/{rideId:int}/riders`


- Controller/action: [RideMatchingController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:58>) RideMatchingController.FindRiders.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,
            CancellationToken cancellationToken`.
- Request field contract: `int rideId,
            CancellationToken cancellationToken`.
- Service execution: IRideMatchingService.FindRidersForDriverAsync: Task<RideMatchingResponseDto> FindRidersForDriverAsync( int userId, int rideId, CancellationToken cancellationToken = default ) [IRideMatchingService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/IRideMatchingService.cs:16>) / Task<RideMatchingResponseDto> FindRidersForDriverAsync( int userId, int rideId, CancellationToken cancellationToken = default) [RideMatchingService.cs:185](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/RideMatchingService.cs:185>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideMatchingResponseDto { CandidatesConsidered: int; CandidateLimitReached: bool; Matches: List<RideMatchDto> }`
- Return/projection source: `Ok(result);`.


### 100. GET `/api/messages/conversations`


- Controller/action: [RideMessagingController.cs:25](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:25>) RideMessagingController.GetConversations.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] int? beforeBookingId = null,
            [FromQuery] int take = 20`.
- Request field contract: `[FromQuery] int? beforeBookingId = null,
            [FromQuery] int take = 20`.
- Service execution: IRideMessagingService.GetConversationsAsync: Task<ConversationPageDto> GetConversationsAsync(int userId, int? beforeBookingId = null, int take = 20) [IMessagingService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs:8>) / Task<ConversationPageDto> GetConversationsAsync( int userId, int? beforeBookingId = null, int take = 20) [MessagingService.cs:32](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:32>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `ConversationPageDto { Items: List<ConversationDto>; NextBeforeBookingId: int? }`
- Return/projection source: `Ok( await _messaging.GetConversationsAsync(userId, beforeBookingId, take)));`.


### 101. GET `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}`


- Controller/action: [RideMessagingController.cs:36](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:36>) RideMessagingController.GetMessages.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId,
            [FromQuery] int? beforeId = null,
            [FromQuery] int? afterId = null, [FromQuery] int take = 30`.
- Request field contract: `int rideId, int bookingId,
            [FromQuery] int? beforeId = null,
            [FromQuery] int? afterId = null, [FromQuery] int take = 30`.
- Service execution: IRideMessagingService.GetMessagesAsync: Task<RideMessagePageDto> GetMessagesAsync(int userId, int rideId, int bookingId, int? beforeId = null, int? afterId = null, int take = 30) [IMessagingService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs:12>) / Task<RideMessagePageDto> GetMessagesAsync(int userId, int rideId, int bookingId, int? beforeId = null, int? afterId = null, int take = 30) [MessagingService.cs:99](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:99>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideMessagePageDto { RideShareId: int; BookingId: int; OtherUserId: int; CanSend: bool; Items: List<RideMessageDto>; HasMore: bool; NextBeforeId: int?; LastMessageId: int? }`
- Return/projection source: `Ok( await _messaging.GetMessagesAsync(userId, rideId, bookingId, beforeId, afterId, take)));`.


### 102. POST `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}`


- Controller/action: [RideMessagingController.cs:47](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:47>) RideMessagingController.Send.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId,
            [FromBody] SendRideMessageDto input`.
- Request field contract: `SendRideMessageDto { ClientMessageId: Guid?; MessageText: string }`.
- Service execution: IRideMessagingService.SendAsync: Task<RideMessageDto> SendAsync(int userId, int rideId, int bookingId, SendRideMessageDto input) [IMessagingService.cs:18](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs:18>) / Task<RideMessageDto> SendAsync(int userId, int rideId, int bookingId, SendRideMessageDto input) [MessagingService.cs:149](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:149>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideMessageDto { MessageId: int; ClientMessageId: Guid?; RideShareId: int; BookingId: int; SenderUserId: int; RecipientUserId: int; MessageText: string; SentAt: DateTimeOffset?; ReadAt: DateTimeOffset?; IsMine: bool }`
- Return/projection source: `Ok( await _messaging.SendAsync(userId, rideId, bookingId, input)));`.


### 103. PATCH `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}/read`


- Controller/action: [RideMessagingController.cs:56](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:56>) RideMessagingController.MarkRead.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId,
            [FromBody] MarkMessagesReadDto input`.
- Request field contract: `MarkMessagesReadDto { ThroughMessageId: int }`.
- Service execution: IRideMessagingService.MarkReadAsync: Task MarkReadAsync(int userId, int rideId, int bookingId, MarkMessagesReadDto input) [IMessagingService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs:22>) / Task MarkReadAsync(int userId, int rideId, int bookingId, MarkMessagesReadDto input) [MessagingService.cs:276](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:276>) / Task MarkReadAsync(int userId, int id) [INotificationService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:15>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.


### 104. POST `/api/rides/{rideId:int}/tracking/navigation/process`


- Controller/action: [RideNavigationController.cs:25](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideNavigationController.cs:25>) RideNavigationController.Process.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, CancellationToken cancellationToken`.
- Request field contract: `int rideId, CancellationToken cancellationToken`.
- Service execution: IRideNavigationService.ProcessAsync: Task<NavigationDto> ProcessAsync( int userId, int rideId, CancellationToken cancellationToken = default) [IRideNavigationService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideNavigationService.cs:8>) / Task<NavigationDto> ProcessAsync( int userId, int rideId, CancellationToken cancellationToken = default) [RideNavigationService.cs:55](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs:55>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `NavigationDto { RideShareId: int; RideMode: string; Status: string; HasFreshDriverLocation: bool; RouteId: Guid?; IsRouteUsable: bool; IsReroutingRequired: bool; ConsecutiveOffRoute: int; DistanceFromRouteMeters: double?; ProgressMeters: double?; RemainingDistanceMeters: double?; CalculatedAt: DateTimeOffset?; ProcessedGpsAt: DateTimeOffset?; ServerTime: DateTimeOffset; Route: RouteOptionDto?; Guidance: VisualGuidanceDto? }`
- Return/projection source: `Ok( await _navigation.ProcessAsync( userId, rideId, cancellationToken)));`.


### 105. GET `/api/rides/{rideId:int}/tracking/navigation`


- Controller/action: [RideNavigationController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideNavigationController.cs:35>) RideNavigationController.Get.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IRideNavigationService.GetAsync: Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [INotificationService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:10>) / Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>) / Task<PickupEtaDto> GetAsync(int userId, int rideId) [IPickupEtaService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:13>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }; PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok( await _navigation.GetAsync(userId, rideId)));`.


### 106. GET `/api/ratings/bookings/{bookingId:int}/mine`


- Controller/action: [RideRatingsController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:27>) RideRatingsController.GetMyRatingStatus.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int bookingId`.
- Request field contract: `int bookingId`.
- Service execution: IRideRatingService.GetMyRatingStatusAsync: Task<RatingStatusDto?> GetMyRatingStatusAsync( int userId, int bookingId) [IRatingService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/IRatingService.cs:21>) / Task<RatingStatusDto?> GetMyRatingStatusAsync( int userId, int bookingId) [RatingService.cs:33](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/RatingService.cs:33>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RatingStatusDto { BookingId: int; ReviewerRole: string; ReviewedUserId: int; ReviewedUserName: string; CanRate: bool; AlreadyRated: bool; UnavailableReason: string?; FeedbackOptions: List<string>; MyRating: MySubmittedRatingDto? }`
- Return/projection source: `Ok(status);`.


### 107. POST `/api/ratings/bookings/{bookingId:int}`


- Controller/action: [RideRatingsController.cs:61](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:61>) RideRatingsController.SubmitRating.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int bookingId,
        [FromBody] SubmitRideRatingDto request`.
- Request field contract: `SubmitRideRatingDto { Score: int; ReviewText: string?; FeedbackTags: List<string> }`.
- Service execution: IRideRatingService.SubmitRatingAsync: Task<SubmitRatingResult> SubmitRatingAsync( int userId, int bookingId, SubmitRideRatingDto request) [IRatingService.cs:26](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/IRatingService.cs:26>) / Task<SubmitRatingResult> SubmitRatingAsync( int userId, int bookingId, SubmitRideRatingDto request) [RatingService.cs:179](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/RatingService.cs:179>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `SubmitRatingResult { Outcome: SubmitRatingOutcome; Data: RatingStatusDto? }`
- Return/projection source: `StatusCode(500) };`.


### 108. POST `/api/ride-requests`


- Controller/action: [RideRequestController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:37>) RideRequestController.Create.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] CreateRideRequestDto request,
            CancellationToken cancellationToken`.
- Request field contract: `CreateRideRequestDto { RideShareId: int; TripPlanId: int; RideRowVersion: byte[]; AcceptedPreferenceAgreement: Dictionary<int, bool>; MaximumAcceptedAmount: decimal? }`.
- Service execution: IRideRequestService.CreateAsync: Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default ) [IRideRequestService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:9>) / Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default) [RideRequestService.cs:73](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:73>) / Task<object> CreateAsync(int userId,int rideId,CreateJourneyShareDto input) [IRideSharingService.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:4>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideRequestResponseDto { RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; InitiatedByUserId: int; RecipientUserId: int; RequestType: string; Direction: string; PickupLocation: string; DropoffLocation: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; PickupRouteKm: decimal?; DropoffRouteKm: decimal?; RequestedSeats: int; LuggageBags: int; RequestStatus: string; RequestedAt: DateTimeOffset?; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanAccept: bool; CanReject: bool; CanCancel: bool }`
- Return/projection source: See linked action for delegated return value.


### 109. GET `/api/ride-requests`


- Controller/action: [RideRequestController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:67>) RideRequestController.GetMyRequests.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] string? direction`.
- Request field contract: `[FromQuery] string? direction`.
- Service execution: IRideRequestService.GetMyRequestsAsync: Task<List<RideRequestResponseDto>> GetMyRequestsAsync( int userId ) [IRideRequestService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:16>) / Task<List<RideRequestResponseDto>> GetMyRequestsAsync(int userId) [RideRequestService.cs:417](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:417>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideRequestResponseDto { RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; InitiatedByUserId: int; RecipientUserId: int; RequestType: string; Direction: string; PickupLocation: string; DropoffLocation: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; PickupRouteKm: decimal?; DropoffRouteKm: decimal?; RequestedSeats: int; LuggageBags: int; RequestStatus: string; RequestedAt: DateTimeOffset?; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanAccept: bool; CanReject: bool; CanCancel: bool }`
- Return/projection source: `Ok(requests);`.


### 110. GET `/api/ride-requests/{requestId:int}`


- Controller/action: [RideRequestController.cs:118](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:118>) RideRequestController.GetById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int requestId`.
- Request field contract: `int requestId`.
- Service execution: IRideRequestService.GetByIdAsync: await GetByIdAsync(userId, id) ) [BookingService.cs:584](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:584>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId) [BookingService.cs:597](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:597>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId ) [IBookingService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:21>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `BookingResponseDto { BookingId: int; RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ConfirmedAt: DateTimeOffset?; ScheduledPickupAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; SeatNumbers: List<int>; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanCancel: bool }`
- Return/projection source: `Ok(request);`.


### 111. GET `/api/ride-requests/{requestId:int}/preview`


- Controller/action: [RideRequestController.cs:139](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:139>) RideRequestController.Preview.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int requestId,
            CancellationToken cancellationToken`.
- Request field contract: `int requestId,
            CancellationToken cancellationToken`.
- Service execution: IRideRequestService.PreviewAsync: Task<RideMatchDto> PreviewAsync( int userId, int requestId, CancellationToken cancellationToken = default ) [IRideRequestService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:27>) / Task<RideMatchDto> PreviewAsync( int userId, int requestId, CancellationToken cancellationToken = default) [RideRequestService.cs:497](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:497>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideMatchDto { RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; DriverOrigin: string; DriverDestination: string; RiderOrigin: string; RiderDestination: string; Fare: FareQuoteDto?; DriverRouteDistanceKm: double; RiderReferenceDistanceKm: double; SharedDistanceKm: double; RouteOverlapPercent: double; DriverRouteRetentionPercent: double; PickupDistanceFromRouteMeters: double; DropOffDistanceFromRouteMeters: double; RideMode: string; TripMode: string; PickupRouteKm: double; DropOffRouteKm: double; ProposedRouteDistanceKm: double; TotalDetourKm: double; DriverDepartureTime: DateTimeOffset; EstimatedPickupAt: DateTimeOffset; EstimatedDropOffAt: DateTimeOffset; MatchScore: double; PreferenceAgreement: Dictionary<int, bool>; RideRowVersion: byte[] }`
- Return/projection source: `Ok(result);`.


### 112. PATCH `/api/ride-requests/{requestId:int}/reject`


- Controller/action: [RideRequestController.cs:162](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:162>) RideRequestController.Reject.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int requestId`.
- Request field contract: `int requestId`.
- Service execution: IRideRequestService.RejectAsync: Task RejectAsync( int userId, int requestId ) [IRideRequestService.cs:34](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:34>) / Task RejectAsync( int userId, int requestId) [RideRequestService.cs:597](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:597>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { message = "Ride request rejected successfully." });`.


### 113. PATCH `/api/ride-requests/{requestId:int}/cancel`


- Controller/action: [RideRequestController.cs:186](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:186>) RideRequestController.Cancel.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int requestId`.
- Request field contract: `int requestId`.
- Service execution: IRideRequestService.CancelAsync: Task CancelAsync(int userId, int bookingId) [BookingService.cs:743](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:743>) / Task CancelAsync( int userId, int bookingId ) [IBookingService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:27>) / Task CancelAsync( int userId, int requestId ) [IRideRequestService.cs:40](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:40>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { message = "Ride request cancelled successfully." });`.


### 114. POST `/api/rider/trip-plans`


- Controller/action: [RiderTripPlanController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:35>) RiderTripPlanController.CreateTripPlan.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] CreateTripPlanDto request`.
- Request field contract: `CreateTripPlanDto { Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; TripMode: string; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; Preferences: List<RidePreferenceInputDto> }`.
- Service execution: IRiderTripPlanService.CreateTripPlanAsync: Task<TripPlanResponseDto> CreateTripPlanAsync( int userId, CreateTripPlanDto request ) [IRiderTripPlanService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:8>) / Task<TripPlanResponseDto> CreateTripPlanAsync( int userId, CreateTripPlanDto request) [RiderTripPlanService.cs:48](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:48>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `TripPlanResponseDto { TripPlanId: int; UserId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; PlanStatus: string; TripMode: string; CreatedAt: DateTimeOffset?; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: See linked action for delegated return value.


### 115. GET `/api/rider/trip-plans`


- Controller/action: [RiderTripPlanController.cs:63](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:63>) RiderTripPlanController.GetMyTripPlans.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IRiderTripPlanService.GetMyTripPlansAsync: Task<List<TripPlanResponseDto>> GetMyTripPlansAsync( int userId ) [IRiderTripPlanService.cs:14](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:14>) / Task<List<TripPlanResponseDto>> GetMyTripPlansAsync(int userId) [RiderTripPlanService.cs:116](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:116>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `TripPlanResponseDto { TripPlanId: int; UserId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; PlanStatus: string; TripMode: string; CreatedAt: DateTimeOffset?; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(plans);`.


### 116. GET `/api/rider/trip-plans/{tripPlanId:int}`


- Controller/action: [RiderTripPlanController.cs:80](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:80>) RiderTripPlanController.GetTripPlanById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int tripPlanId`.
- Request field contract: `int tripPlanId`.
- Service execution: IRiderTripPlanService.GetTripPlanByIdAsync: Task<TripPlanResponseDto?> GetTripPlanByIdAsync( int userId, int tripPlanId ) [IRiderTripPlanService.cs:19](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:19>) / Task<TripPlanResponseDto?> GetTripPlanByIdAsync( int userId, int tripPlanId) [RiderTripPlanService.cs:144](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:144>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `TripPlanResponseDto { TripPlanId: int; UserId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; PlanStatus: string; TripMode: string; CreatedAt: DateTimeOffset?; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(plan);`.


### 117. PUT `/api/rider/trip-plans/{tripPlanId:int}`


- Controller/action: [RiderTripPlanController.cs:109](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:109>) RiderTripPlanController.UpdateTripPlan.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int tripPlanId,
            [FromBody] CreateTripPlanDto request`.
- Request field contract: `CreateTripPlanDto { Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; TripMode: string; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; Preferences: List<RidePreferenceInputDto> }`.
- Service execution: IRiderTripPlanService.UpdateTripPlanAsync: Task<TripPlanResponseDto?> UpdateTripPlanAsync( int userId, int tripPlanId, CreateTripPlanDto request ) [IRiderTripPlanService.cs:25](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:25>) / Task<TripPlanResponseDto?> UpdateTripPlanAsync( int userId, int tripPlanId, CreateTripPlanDto request) [RiderTripPlanService.cs:170](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:170>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `TripPlanResponseDto { TripPlanId: int; UserId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; PlanStatus: string; TripMode: string; CreatedAt: DateTimeOffset?; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(plan);`.


### 118. PATCH `/api/rider/trip-plans/{tripPlanId:int}/cancel`


- Controller/action: [RiderTripPlanController.cs:140](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:140>) RiderTripPlanController.CancelTripPlan.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int tripPlanId`.
- Request field contract: `int tripPlanId`.
- Service execution: IRiderTripPlanService.CancelTripPlanAsync: Task<bool> CancelTripPlanAsync( int userId, int tripPlanId ) [IRiderTripPlanService.cs:32](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:32>) / Task<bool> CancelTripPlanAsync( int userId, int tripPlanId) [RiderTripPlanService.cs:245](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:245>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { message = "Trip plan cancelled successfully." });`.


### 119. GET `/api/rider/trip-plans/smoking-preference`


- Controller/action: [RiderTripPlanController.cs:201](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:201>) RiderTripPlanController.GetSmokingPreference.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IRiderTripPlanService.GetSmokingPreferenceIdAsync: Task<int> GetSmokingPreferenceIdAsync() [IRiderTripPlanService.cs:23](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:23>) / Task<int> GetSmokingPreferenceIdAsync() [RiderTripPlanService.cs:574](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:574>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { preferenceId = preferenceId });`.


### 120. PUT `/api/rides/{rideId:int}/tracking/sharing`


- Controller/action: [RideTrackingController.cs:36](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:36>) RideTrackingController.SetSharing.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,
            [FromBody] LocationSharingDto request`.
- Request field contract: `LocationSharingDto { BookingId: int?; Enabled: bool? }`.
- Service execution: IRideTrackingService.SetSharingAsync: Task<ParticipantLocationDto> SetSharingAsync( int userId, int rideId, LocationSharingDto request ) [IRideTrackingService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideTrackingService.cs:8>) / Task<ParticipantLocationDto> SetSharingAsync( int userId, int rideId, LocationSharingDto request) [RideTrackingService.cs:40](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:40>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `ParticipantLocationDto { UserId: int; BookingId: int?; ParticipantRole: string; TravelStatus: string; LocationSharingEnabled: bool; Latitude: decimal?; Longitude: decimal?; AccuracyMeters: decimal?; HeadingDegrees: short?; SpeedKmh: decimal?; RouteProgressKm: decimal?; CapturedAt: DateTimeOffset?; ReceivedAt: DateTimeOffset?; IsLocationStale: bool; IsAccurateForNavigation: bool }`
- Return/projection source: `Ok(result);`.


### 121. POST `/api/rides/{rideId:int}/tracking/location`


- Controller/action: [RideTrackingController.cs:59](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:59>) RideTrackingController.UpdateLocation.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,
            [FromBody] LocationUpdateDto request`.
- Request field contract: `LocationUpdateDto { BookingId: int?; Latitude: decimal?; Longitude: decimal?; AccuracyMeters: decimal?; HeadingDegrees: short?; SpeedKmh: decimal?; CapturedAt: DateTimeOffset? }`.
- Service execution: IRideTrackingService.UpdateLocationAsync: Task<ParticipantLocationDto> UpdateLocationAsync( int userId, int rideId, LocationUpdateDto request ) [IRideTrackingService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideTrackingService.cs:15>) / Task<ParticipantLocationDto> UpdateLocationAsync( int userId, int rideId, LocationUpdateDto request) [RideTrackingService.cs:166](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:166>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `ParticipantLocationDto { UserId: int; BookingId: int?; ParticipantRole: string; TravelStatus: string; LocationSharingEnabled: bool; Latitude: decimal?; Longitude: decimal?; AccuracyMeters: decimal?; HeadingDegrees: short?; SpeedKmh: decimal?; RouteProgressKm: decimal?; CapturedAt: DateTimeOffset?; ReceivedAt: DateTimeOffset?; IsLocationStale: bool; IsAccurateForNavigation: bool }`
- Return/projection source: `Ok(result);`.


### 122. GET `/api/rides/{rideId:int}/tracking`


- Controller/action: [RideTrackingController.cs:82](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:82>) RideTrackingController.GetTracking.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IRideTrackingService.GetTrackingAsync: Task<RideTrackingDto> GetTrackingAsync( int userId, int rideId ) [IRideTrackingService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideTrackingService.cs:22>) / Task<RideTrackingDto> GetTrackingAsync( int userId, int rideId) [RideTrackingService.cs:317](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:317>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RideTrackingDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; Driver: ParticipantLocationDto?; Riders: List<ParticipantLocationDto> }`
- Return/projection source: `Ok(result);`.


### 123. GET `/api/routing/limits`


- Controller/action: [RoutingController.cs:22](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs:22>) RoutingController.GetLimits.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: _limits.GetEffectiveRiderFlexibilityMeters: .
- Declared return: `IActionResult`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { _limits.DefaultDriverDetourKm, _limits.MaximumDriverDetourKm, RiderLocationFlexibilityMeters = _limits.EffectiveRiderLocationFlexibilityMeters, _limits.MaximumRiderLocationFlexibilityMeters, EffectiveMaximumRiderLocationFlexibilityMeters = _limits.GetEffectiveRiderFlexibilityMeters(_limits.MaximumRiderLocationFlexibilityMeters), _limits.IndividualRiderFlexibilityEnabled, _limits.StopoverCorridorKm, _limits.MaximumStopoverCorridorKm, _limits.MaximumPlannedExtraPercent, _limits.MaximumPlannedExtraKm });`.


### 124. POST `/api/routing/routes`


- Controller/action: [RoutingController.cs:38](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs:38>) RoutingController.GetRoutes.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] RouteRequestDto request,
            CancellationToken cancellationToken`.
- Request field contract: `RouteRequestDto { Pickup: CoordinateDto?; Destination: CoordinateDto?; Stopovers: List<CoordinateDto?>?; BaselineRouteIndex: int; IncludeAlternatives: bool; IncludeSteps: bool }`.
- Service execution: PlannedStopRouteService.GetRoutesAsync: Task<List<GroupRouteDto>> GetRoutesAsync(int userId, int groupId) [GroupService.cs:462](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:462>) / Task<List<GroupRouteDto>> GetRoutesAsync(int userId, int groupId) [IGroupService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:22>) / Task<RouteResponseDto> GetRoutesAsync( RouteRequestDto request, CancellationToken cancellationToken = default ) [IRoutingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/IRoutingService.cs:5>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `RouteResponseDto { StraightLineDistanceMeters: double; AlternativesRequested: bool; Routes: List<RouteOptionDto>; Waypoints: List<RouteWaypointDto> }; GroupRouteDto { GroupRouteId: int; GroupId: int }`
- Return/projection source: `Ok(result);`; `StatusCode(502, new { code = ex.Code, message = ex.Message });`; `StatusCode(503, new { message = "Routing engine is unavailable." });`; `StatusCode(504, new { message = "Routing request timed out." });`.


### 125. POST `/api/safety/rides/{rideId:int}/sos`


- Controller/action: [SafetyController.cs:11](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:11>) SafetyController.Sos.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,SosRequestDto input`.
- Request field contract: `SosRequestDto { ClientEventId: Guid; BookingId: int?; Note: string?; Latitude: double?; Longitude: double? }`.
- Service execution: IEmergencyService.SosAsync: Task<object> SosAsync(int userId,int rideId,SosRequestDto input) [EmergencyService.cs:38](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:38>) / Task<object> SosAsync(int userId,int rideId,SosRequestDto input) [IEmergencyService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/IEmergencyService.cs:5>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await service.SosAsync(id,rideId,input)):Unauthorized();`.


### 126. POST `/api/safety/rides/{rideId:int}/issues`


- Controller/action: [SafetyController.cs:13](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:13>) SafetyController.Report.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,IssueRequestDto input`.
- Request field contract: `IssueRequestDto { BookingId: int?; Title: string; Description: string }`.
- Service execution: IEmergencyService.ReportAsync: Task<object> ReportAsync(int userId,int rideId,IssueRequestDto input) [EmergencyService.cs:72](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:72>) / Task<object> ReportAsync(int userId,int rideId,IssueRequestDto input) [IEmergencyService.cs:6](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/IEmergencyService.cs:6>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await service.ReportAsync(id,rideId,input)):Unauthorized();`.


### 127. GET `/api/safety/issues`


- Controller/action: [SafetyController.cs:15](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:15>) SafetyController.MyIssues.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IEmergencyService.GetReportsAsync: Task<object> GetReportsAsync(int userId) [EmergencyService.cs:88](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:88>) / Task<object> GetReportsAsync(int userId) [IEmergencyService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/IEmergencyService.cs:7>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await service.GetReportsAsync(id)):Unauthorized();`.


### 128. GET `/api/profile/saved-locations`


- Controller/action: [SavedPlacesController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:26>) SavedPlacesController.Locations.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: ISavedPlacesService.Locations: Task<List<SavedLocation>> Locations(int userId) [SavedPlacesService.cs:59](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:59>) / Task<List<SavedLocation>> Locations(int userId) [SavedPlacesService.cs:68](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:68>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `SavedLocation { SavedLocationId: int; UserId: int; CreatedAt: DateTime; UpdatedAt: DateTime? }`
- Return/projection source: `Ok(await service.Locations(UserId));`.


### 129. GET `/api/profile/saved-locations/{id:int}`


- Controller/action: [SavedPlacesController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:28>) SavedPlacesController.Location.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: ISavedPlacesService.Locations: Task<List<SavedLocation>> Locations(int userId) [SavedPlacesService.cs:59](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:59>) / Task<List<SavedLocation>> Locations(int userId) [SavedPlacesService.cs:68](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:68>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `SavedLocation { SavedLocationId: int; UserId: int; CreatedAt: DateTime; UpdatedAt: DateTime? }`
- Return/projection source: `Ok(row);`.


### 130. POST `/api/profile/saved-locations`


- Controller/action: [SavedPlacesController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:35>) SavedPlacesController.CreateLocation.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `SavedLocationInput input`.
- Request field contract: `SavedLocationInput { Label: string; Address: string; Latitude: decimal; Longitude: decimal }`.
- Service execution: Controller/local resource response.
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 131. PUT `/api/profile/saved-locations/{id:int}`


- Controller/action: [SavedPlacesController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:37>) SavedPlacesController.UpdateLocation.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id, SavedLocationInput input`.
- Request field contract: `SavedLocationInput { Label: string; Address: string; Latitude: decimal; Longitude: decimal }`.
- Service execution: Controller/local resource response.
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 132. DELETE `/api/profile/saved-locations/{id:int}`


- Controller/action: [SavedPlacesController.cs:49](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:49>) SavedPlacesController.DeleteLocation.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: ISavedPlacesService.DeleteLocation: Task<bool> DeleteLocation(int userId, int id) [SavedPlacesService.cs:63](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:63>) / Task<bool> DeleteLocation(int userId, int id) [SavedPlacesService.cs:125](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:125>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent() : NotFound();`.


### 133. GET `/api/profile/saved-routes`


- Controller/action: [SavedPlacesController.cs:53](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:53>) SavedPlacesController.Routes.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: ISavedPlacesService.Routes: Task<List<SavedRoute>> Routes(int userId) [SavedPlacesService.cs:60](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:60>) / Task<List<SavedRoute>> Routes(int userId) [SavedPlacesService.cs:70](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:70>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`
- Return/projection source: `Ok((await service.Routes(UserId)).Select(RouteView));`.


### 134. GET `/api/profile/saved-routes/{id:int}`


- Controller/action: [SavedPlacesController.cs:56](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:56>) SavedPlacesController.RouteById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: ISavedPlacesService.Routes: Task<List<SavedRoute>> Routes(int userId) [SavedPlacesService.cs:60](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:60>) / Task<List<SavedRoute>> Routes(int userId) [SavedPlacesService.cs:70](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:70>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`
- Return/projection source: `Ok(RouteView(row));`.


### 135. POST `/api/profile/saved-routes`


- Controller/action: [SavedPlacesController.cs:63](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:63>) SavedPlacesController.CreateRoute.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `SavedRouteInput input`.
- Request field contract: `SavedRouteInput { RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; Stopovers: List<SavedPoint> }`.
- Service execution: Controller/local resource response.
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 136. PUT `/api/profile/saved-routes/{id:int}`


- Controller/action: [SavedPlacesController.cs:65](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:65>) SavedPlacesController.UpdateRoute.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id, SavedRouteInput input`.
- Request field contract: `SavedRouteInput { RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; Stopovers: List<SavedPoint> }`.
- Service execution: Controller/local resource response.
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.


### 137. DELETE `/api/profile/saved-routes/{id:int}`


- Controller/action: [SavedPlacesController.cs:78](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:78>) SavedPlacesController.DeleteRoute.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: ISavedPlacesService.DeleteRoute: Task<bool> DeleteRoute(int userId, int id) [SavedPlacesService.cs:64](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:64>) / Task<bool> DeleteRoute(int userId, int id) [SavedPlacesService.cs:127](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:127>).
- Declared return: `Task<IActionResult>`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent() : NotFound();`.


### 138. GET `/api/tiles/{zoom:int}/{x:int}/{y:int}.pbf`


- Controller/action: [TilesController.cs:19](<D:/fyp_Humrah/fyp_Humrah/Controllers/TilesController.cs:19>) TilesController.GetTile.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `int zoom, int x, int y`.
- Request field contract: `int zoom, int x, int y`.
- Service execution: IMapTileService.IsValidTile: bool IsValidTile(int zoom, int x, int y) [IMapTileService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/IMapTileService.cs:10>) / bool IsValidTile(int zoom, int x, int y) [MapTileService.cs:41](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/MapTileService.cs:41>); IMapTileService.GetTile: byte[]? GetTile(int zoom, int x, int y) [IMapTileService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/IMapTileService.cs:13>) / byte[]? GetTile(int zoom, int x, int y) [MapTileService.cs:56](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/MapTileService.cs:56>).
- Declared return: `IActionResult`. Referenced result/type fields (may be internal; actual HTTP body is the return/projection below): No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `File( tileData, "application/vnd.mapbox-vector-tile" );`.



## Shared request/response DTO and record field catalog

### EmergencyContactRequestDto

[EmergencyContactRequestDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/EmergencyContactRequestDto.cs:5>)

| Field | C# type |
| --- | --- |
| ContactName | string |
| PhoneNumber | string |
| Relationship | string |

### LoginRequestDto

[LoginRequestDto.cs:6](<D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/LoginRequestDto.cs:6>)

| Field | C# type |
| --- | --- |
| DeviceLabel | string? |
| Identifier | string |
| Password | string |

### SignupRequestDto

[SignupRequestDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/Authentication/SignupRequestDto.cs:4>)

| Field | C# type |
| --- | --- |
| EmailAddress | string? |
| PhoneNumber | string? |
| Password | string |
| ConfirmPassword | string |
| FullName | string |
| Gender | string |
| EmergencyContacts | List<EmergencyContactRequestDto> |

### AcceptBookingDto

[AcceptBookingDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/Booking/AcceptBookingDto.cs:5>)

| Field | C# type |
| --- | --- |
| RideRowVersion | byte[] |
| AcceptedPreferenceAgreement | Dictionary<int, bool> |
| MaximumAcceptedAmount | decimal? |

### BookingResponseDto

[BookingResponseDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Booking/BookingResponseDto.cs:3>)

| Field | C# type |
| --- | --- |
| BookingId | int |
| RequestId | int |
| RideShareId | int |
| TripPlanId | int |
| DriverUserId | int |
| RiderUserId | int |
| BookingStatus | string |
| PickupLocation | string |
| DropoffLocation | string |
| ConfirmedAt | DateTimeOffset? |
| ScheduledPickupAt | DateTimeOffset? |
| PickupTime | DateTimeOffset? |
| DropoffTime | DateTimeOffset? |
| SeatNumbers | List<int> |
| PreferenceAgreement | Dictionary<int, bool> |
| EstimatedAmount | decimal? |
| MaximumAcceptedAmount | decimal? |
| LockedAmount | decimal? |
| CurrentAmount | decimal? |
| FinalAmount | decimal? |
| CalculationStatus | string? |
| Currency | string |
| CanCancel | bool |

### PassengerCostInputDto

[CostAllocationDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostAllocationDto.cs:4>)

| Field | C# type |
| --- | --- |
| TripPlanId | int |
| PickupRouteKm | decimal |
| DropoffRouteKm | decimal |
| Seats | int |
| MaximumPayableAmount | decimal? |

### CostSegmentDto

[CostAllocationDto.cs:23](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostAllocationDto.cs:23>)

| Field | C# type |
| --- | --- |
| StartKm | decimal |
| EndKm | decimal |
| DistanceKm | decimal |
| TotalOccupants | int |
| RiderSeats | int |
| SegmentCost | decimal |
| Contribution | decimal |

### PassengerCostDto

[CostAllocationDto.cs:44](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostAllocationDto.cs:44>)

| Field | C# type |
| --- | --- |
| TripPlanId | int |
| SharedDistanceKm | decimal |
| SharedJourneyAmount | decimal |
| EligibleDetourAmount | decimal |
| PlatformFeeAmount | decimal |
| CapAdjustmentAmount | decimal |
| PayableAmount | decimal |
| Segments | List<CostSegmentDto> |

### CostAllocationResultDto

[CostAllocationDto.cs:66](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostAllocationDto.cs:66>)

| Field | C# type |
| --- | --- |
| BaseJourneyCost | decimal |
| AdditionalJourneyCost | decimal |
| EligibleDetourCost | decimal |
| TotalJourneyCost | decimal |
| DriverContribution | decimal |
| Passengers | List<PassengerCostDto> |

### CostSharingOptions

[CostSharingOptions.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/CostSharingOptions.cs:3>)

| Field | C# type |
| --- | --- |
| FuelPricePerLiter | decimal |
| DefaultFuelEfficiencyKmPerLiter | decimal |

### DriverFinancialSummaryDto

[DriverFinancialSummaryDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/DriverFinancialSummaryDto.cs:3>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| RideStatus | string |
| Currency | string |
| BaseJourneyCost | decimal? |
| AdditionalJourneyCost | decimal? |
| TotalJourneyCost | decimal? |
| PassengerContributionTotal | decimal? |
| BaseCostBalance | decimal? |
| ContributionCoveragePercentage | decimal? |
| DriverContribution | decimal? |
| NetSavings | decimal? |
| SavingsPercentage | decimal? |
| ContributionsComplete | bool |
| IsFinalized | bool |
| CalculationState | string |
| AsOfUtc | DateTimeOffset |
| RowVersion | byte[] |
| Passengers | List<DriverPassengerContributionDto> |

### DriverPassengerContributionDto

[DriverFinancialSummaryDto.cs:58](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/DriverFinancialSummaryDto.cs:58>)

| Field | C# type |
| --- | --- |
| BookingId | int |
| RiderName | string? |
| BookingStatus | string |
| LockedAmount | decimal? |
| CurrentAmount | decimal? |
| FinalAmount | decimal? |
| PayableAmount | decimal? |
| CalculationStatus | string? |
| IsIncluded | bool |

### FareQuoteDto

[FareQuoteDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/FareQuoteDto.cs:3>)

| Field | C# type |
| --- | --- |
| JourneyCostSnapshot | decimal |
| EstimatedAmount | decimal |
| MaximumAmount | decimal |
| SharedDistanceKm | decimal |
| SharedJourneyAmount | decimal |
| EligibleDetourAmount | decimal |
| PlatformFeeAmount | decimal |
| Currency | string |
| Segments | List<CostSegmentDto> |

### JourneyCostEstimateDto

[JourneyCostEstimateDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/CostSharing/JourneyCostEstimateDto.cs:3>)

| Field | C# type |
| --- | --- |
| DistanceKm | decimal |
| JourneyCost | decimal |
| Currency | string |
| FuelPricePerLiter | decimal |
| FuelEfficiencyKmPerLiter | decimal |
| EstimatedFuelLiters | decimal |

### DriverDocumentDto

[DriverDocumentDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverDocuments/DriverDocumentDto.cs:4>)

| Field | C# type |
| --- | --- |
| DocumentId | int |
| VehicleId | int? |
| DocumentType | string? |
| VerificationStatus | string? |
| ExpiryDate | DateOnly? |
| UploadedAt | DateTime? |
| FileUrl | string |

### DriverRideResponseDto

[DriverRideResponseDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/DriverRideResponseDto.cs:5>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| DriverUserId | int |
| VehicleId | int? |
| Origin | string |
| Destination | string |
| RideMode | string |
| Pickup | CoordinateDto? |
| DropOff | CoordinateDto? |
| RouteDistanceKm | decimal? |
| Geometry | RouteGeometryDto? |
| DepartureTime | DateTime? |
| TotalSeats | int |
| AvailableSeats | int |
| LuggageCapacity | short |
| DetourToleranceKm | decimal |
| JourneyCost | decimal? |
| RideStatus | string |
| Visibility | string |
| GroupId | int? |
| GroupScheduleId | int? |
| Stopovers | List<RideStopoverResponseDto> |
| RowVersion | byte[] |
| Preferences | List<RidePreferenceInputDto> |

### RideStopoverResponseDto

[DriverRideResponseDto.cs:71](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/DriverRideResponseDto.cs:71>)

| Field | C# type |
| --- | --- |
| StopoverId | int |
| LocationName | string |
| Latitude | double |
| Longitude | double |
| StopOrder | int |
| RouteKm | decimal |
| EstimatedArrivalTime | DateTime? |

### PublishRideRequestDto

[PublishRideRequestDto.cs:6](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/PublishRideRequestDto.cs:6>)

| Field | C# type |
| --- | --- |
| GroupId | int? |
| GroupScheduleId | int? |
| Visibility | string |
| VehicleId | int |
| Origin | string |
| Destination | string |
| Pickup | CoordinateDto? |
| DropOff | CoordinateDto? |
| SelectedRouteIndex | int |
| RideMode | string |
| SelectedRouteCoordinates | List<double[]>? |
| Stopovers | List<DriverStopoverDto> |
| DepartureTime | DateTimeOffset? |
| AvailableSeats | int |
| LuggageCapacity | short |
| DetourToleranceKm | decimal? |
| BaselineRouteIndex | int |
| Preferences | List<RidePreferenceInputDto> |

### DriverStopoverDto

[PublishRideRequestDto.cs:70](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/PublishRideRequestDto.cs:70>)

| Field | C# type |
| --- | --- |
| LocationName | string |
| Location | CoordinateDto? |

### RidePreferenceInputDto

[PublishRideRequestDto.cs:82](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverRide/PublishRideRequestDto.cs:82>)

| Field | C# type |
| --- | --- |
| PreferenceId | int |
| BooleanValue | bool? |
| NumberValue | int? |
| AllowCompromise | bool |

### DriverVerificationRequestDto

[DriverVerificationRequestDto.cs:6](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverVerification/DriverVerificationRequestDto.cs:6>)

| Field | C# type |
| --- | --- |
| VehicleType | string? |
| CnicNumber | string |
| CnicFront | IFormFile |
| CnicBack | IFormFile |
| IdentityPhoto | IFormFile |
| LicenseNumber | string |
| LicenseExpiryDate | DateTime? |
| DrivingLicenseImage | IFormFile |
| VehicleRegistrationDocument | IFormFile |
| Make | string |
| Model | string |
| ModelYear | short? |
| Color | string |
| RegistrationNumber | string |
| PassengerCapacity | int? |
| RegistrationAuthority | string? |
| VehicleFrontPhoto | IFormFile |
| VehicleRearPhoto | IFormFile |
| VehicleSidePhoto | IFormFile |

### DriverVerificationStatusDto

[DriverVerificationStatusDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/DriverVerification/DriverVerificationStatusDto.cs:4>)

| Field | C# type |
| --- | --- |
| DriverVerified | bool |
| CanSubmit | bool |

### CreateGroupDto

[GroupDtos.cs:7](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:7>)

| Field | C# type |
| --- | --- |
| GroupName | string |
| Description | string? |

### GroupDto

[GroupDtos.cs:15](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:15>)

| Field | C# type |
| --- | --- |
| GroupId | int |
| CreatorUserId | int |
| GroupName | string |
| Description | string? |
| IsActive | bool |
| CanManage | bool |
| MemberUserIds | List<int> |

### GroupInviteDto

[GroupDtos.cs:26](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:26>)

| Field | C# type |
| --- | --- |
| ReceiverUserId | int |

### GroupInvitationDto

[GroupDtos.cs:32](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:32>)

| Field | C# type |
| --- | --- |
| InvitationId | int |
| GroupId | int |
| SenderUserId | int |
| ReceiverUserId | int |
| Status | string |
| ExpiresAt | DateTime? |

### GroupStopDto

[GroupDtos.cs:43](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:43>)

| Field | C# type |
| --- | --- |
| LocationName | string |
| Location | CoordinateDto? |

### CreateGroupRouteDto

[GroupDtos.cs:51](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:51>)

| Field | C# type |
| --- | --- |
| RouteName | string |
| Origin | string |
| Destination | string |
| Pickup | CoordinateDto? |
| DropOff | CoordinateDto? |
| Stops | List<GroupStopDto> |

### GroupRouteDto

[GroupDtos.cs:66](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:66>)

| Field | C# type |
| --- | --- |
| GroupRouteId | int |
| GroupId | int |

### CreateGroupScheduleDto

[GroupDtos.cs:73](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:73>)

| Field | C# type |
| --- | --- |
| GroupRouteId | int |
| DaysOfWeekMask | int |
| DepartureTime | TimeOnly |
| WindowStartTime | TimeOnly |
| WindowEndTime | TimeOnly |
| EffectiveFrom | DateOnly |
| EffectiveUntil | DateOnly? |

### GroupScheduleDto

[GroupDtos.cs:86](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:86>)

| Field | C# type |
| --- | --- |
| GroupScheduleId | int |
| GroupId | int |

### GroupOccurrenceDto

[GroupDtos.cs:93](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:93>)

| Field | C# type |
| --- | --- |
| LocalDate | DateOnly |
| DepartureUtc | DateTime |
| Status | string |
| Rides | List<GroupOccurrenceRideDto> |

### GroupOccurrenceRideDto

[GroupDtos.cs:101](<D:/fyp_Humrah/fyp_Humrah/DTOs/Groups/GroupDtos.cs:101>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| DriverUserId | int? |
| DepartureUtc | DateTime |
| Status | string |

### LocationDto

[LocationDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Locations/LocationDto.cs:3>)

| Field | C# type |
| --- | --- |
| Id | long |
| Name | string |
| Category | string |
| Latitude | double |
| Longitude | double |
| DistanceMeters | double? |

### MatchingOptions

[MatchingOptions.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/MatchingOptions.cs:3>)

| Field | C# type |
| --- | --- |
| DefaultDriverDetourKm | decimal |
| MaximumDriverDetourKm | decimal |
| IndividualRiderFlexibilityEnabled | bool |
| RiderLocationFlexibilityMeters | double |
| MaximumRiderLocationFlexibilityMeters | double |
| StopoverCorridorKm | double |
| MaximumStopoverCorridorKm | double |
| MaximumPlannedExtraPercent | double |
| MaximumPlannedExtraKm | double |
| MaximumEndpointDistanceMeters | double |
| OverlapCorridorMeters | double |
| MinimumOverlapPercent | double |
| MinimumDriverRetentionPercent | double |
| MaximumSnapDistanceMeters | double |
| MaximumCandidates | int |
| MaximumResults | int |

### RideMatchDto

[RideMatchDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/RideMatchDto.cs:5>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| TripPlanId | int |
| DriverUserId | int |
| RiderUserId | int |
| DriverOrigin | string |
| DriverDestination | string |
| RiderOrigin | string |
| RiderDestination | string |
| Fare | FareQuoteDto? |
| DriverRouteDistanceKm | double |
| RiderReferenceDistanceKm | double |
| SharedDistanceKm | double |
| RouteOverlapPercent | double |
| DriverRouteRetentionPercent | double |
| PickupDistanceFromRouteMeters | double |
| DropOffDistanceFromRouteMeters | double |
| RideMode | string |
| TripMode | string |
| PickupRouteKm | double |
| DropOffRouteKm | double |
| ProposedRouteDistanceKm | double |
| TotalDetourKm | double |
| DriverDepartureTime | DateTimeOffset |
| EstimatedPickupAt | DateTimeOffset |
| EstimatedDropOffAt | DateTimeOffset |
| MatchScore | double |
| PreferenceAgreement | Dictionary<int, bool> |
| RideRowVersion | byte[] |

### RideMatchingResponseDto

[RideMatchDto.cs:104](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/RideMatchDto.cs:104>)

| Field | C# type |
| --- | --- |
| CandidatesConsidered | int |
| CandidateLimitReached | bool |
| Matches | List<RideMatchDto> |

### RouteProjectionDto

[RouteProjectionDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/RouteProjectionDto.cs:5>)

| Field | C# type |
| --- | --- |
| SegmentIndex | int |
| Fraction | double |
| Location | CoordinateDto |
| DistanceFromRouteMeters | double |
| DistanceAlongRouteMeters | double |

### OrderedRouteMatchDto

[RouteProjectionDto.cs:24](<D:/fyp_Humrah/fyp_Humrah/DTOs/Matching/RouteProjectionDto.cs:24>)

| Field | C# type |
| --- | --- |
| Pickup | RouteProjectionDto |
| DropOff | RouteProjectionDto |
| GeometryLengthMeters | double |
| SharedGeometryDistanceMeters | double |

### MessageIdempotencyOptions

[MessageIdempotencyOptions.cs:2](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/MessageIdempotencyOptions.cs:2>)

| Field | C# type |
| --- | --- |
| Enabled | bool |

### SendRideMessageDto

[RideMessageDto.cs:7](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/RideMessageDto.cs:7>)

| Field | C# type |
| --- | --- |
| ClientMessageId | Guid? |
| MessageText | string |

### MarkMessagesReadDto

[RideMessageDto.cs:19](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/RideMessageDto.cs:19>)

| Field | C# type |
| --- | --- |
| ThroughMessageId | int |

### RideMessageDto

[RideMessageDto.cs:25](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/RideMessageDto.cs:25>)

| Field | C# type |
| --- | --- |
| MessageId | int |
| ClientMessageId | Guid? |
| RideShareId | int |
| BookingId | int |
| SenderUserId | int |
| RecipientUserId | int |
| MessageText | string |
| SentAt | DateTimeOffset? |
| ReadAt | DateTimeOffset? |
| IsMine | bool |

### RideMessagePageDto

[RideMessageDto.cs:41](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/RideMessageDto.cs:41>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| BookingId | int |
| OtherUserId | int |
| CanSend | bool |
| Items | List<RideMessageDto> |
| HasMore | bool |
| NextBeforeId | int? |
| LastMessageId | int? |

### ConversationDto

[RideMessageDto.cs:53](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/RideMessageDto.cs:53>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| BookingId | int |
| OtherUserId | int |
| RideStatus | string |
| BookingStatus | string |
| CanSend | bool |
| UnreadCount | int |
| LastMessage | RideMessageDto? |

### ConversationPageDto

[RideMessageDto.cs:65](<D:/fyp_Humrah/fyp_Humrah/DTOs/Messaging/RideMessageDto.cs:65>)

| Field | C# type |
| --- | --- |
| Items | List<ConversationDto> |
| NextBeforeBookingId | int? |

### NotificationDto

[NotificationDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/Notifications/NotificationDto.cs:4>)

| Field | C# type |
| --- | --- |
| NotificationId | int |
| Title | string |
| Message | string |
| NotificationType | string |
| RideShareId | int? |
| BookingId | int? |
| RideEventId | int? |
| IsRead | bool |
| DeliveryStatus | string |
| AcknowledgedAt | DateTimeOffset? |
| CreatedAt | DateTimeOffset? |

### NotificationPageDto

[NotificationDto.cs:19](<D:/fyp_Humrah/fyp_Humrah/DTOs/Notifications/NotificationDto.cs:19>)

| Field | C# type |
| --- | --- |
| Items | List<NotificationDto> |
| NextBeforeId | int? |

### CreateNotificationDto

[NotificationDto.cs:27](<D:/fyp_Humrah/fyp_Humrah/DTOs/Notifications/NotificationDto.cs:27>)

| Field | C# type |
| --- | --- |
| UserId | int |
| Title | string |
| Message | string |
| NotificationType | string |
| DedupKey | string |
| RideShareId | int? |
| BookingId | int? |
| RideEventId | int? |

### NotificationOptions

[NotificationOptions.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Notifications/NotificationOptions.cs:3>)

| Field | C# type |
| --- | --- |
| PollSeconds | int |
| BatchSize | int |
| SendTimeoutSeconds | int |
| RetrySeconds | int[] |

### AddEmergencyContactDto

[AddEmergencyContactDto.cs:6](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/AddEmergencyContactDto.cs:6>)

| Field | C# type |
| --- | --- |
| ContactName | string |
| PhoneNumber | string |
| Relationship | string |

### ChangePasswordDto

[ChangePasswordDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/ChangePasswordDto.cs:4>)

| Field | C# type |
| --- | --- |
| CurrentPassword | string |
| NewPassword | string |
| ConfirmPassword | string |

### DriverEligibilityDto

[DriverEligibilityDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/DriverEligibilityDto.cs:3>)

| Field | C# type |
| --- | --- |
| DriverVerified | bool |
| HasVerifiedVehicle | bool |
| CanPublishRide | bool |
| Status | string |
| MissingRequirements | List<string> |

### DriverPreferenceDto

[DriverPreferenceDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/DriverPreferenceDto.cs:4>)

| Field | C# type |
| --- | --- |
| PreferenceId | int |
| PreferenceCode | string? |
| PreferenceName | string? |
| ValueType | string? |
| BooleanValue | bool? |
| NumberValue | int? |

### EmergencyContactDto

[EmergencyContactDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/EmergencyContactDto.cs:3>)

| Field | C# type |
| --- | --- |
| ContactId | int |
| ContactName | string? |
| PhoneNumber | string? |
| Relationship | string? |
| IsPrimary | bool? |

### MyProfileDto

[MyProfileDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/MyProfileDto.cs:3>)

| Field | C# type |
| --- | --- |
| UserId | int |
| FullName | string? |
| Email | string? |
| PhoneNumber | string? |
| Gender | string? |
| CurrentMode | string? |
| DriverVerified | bool |
| EmailVerified | bool |
| PhoneVerified | bool |
| EmergencyContactCount | int |
| ProfileCompletion | ProfileCompletionDto |
| CreatedAt | DateTime? |
| ProfileImageUrl | string? |
| DriverEligibility | DriverEligibilityDto? |

### ProfileCompletionDto

[ProfileCompletionDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/ProfileCompletionDto.cs:4>)

| Field | C# type |
| --- | --- |
| Percentage | int |
| MissingFields | List<string> |

### RiderPreferenceDto

[RiderPreferenceDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/RiderPreferenceDto.cs:3>)

| Field | C# type |
| --- | --- |
| PreferenceId | int |
| PreferenceCode | string? |
| PreferenceName | string? |
| ValueType | string? |
| BooleanValue | bool? |
| NumberValue | int? |

### SaveDriverPreferencesDto

[SaveDriverPreferencesDto.cs:6](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/SaveDriverPreferencesDto.cs:6>)

| Field | C# type |
| --- | --- |
| Preferences | List<DriverPreferenceValueDto> |

### DriverPreferenceValueDto

[SaveDriverPreferencesDto.cs:13](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/SaveDriverPreferencesDto.cs:13>)

| Field | C# type |
| --- | --- |
| PreferenceId | int |
| BooleanValue | bool? |
| NumberValue | int? |

### SaveRiderPreferencesDto

[SaveRiderPreferencesDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/SaveRiderPreferencesDto.cs:3>)

| Field | C# type |
| --- | --- |
| Preferences | List<RiderPreferenceValueDto> |

### RiderPreferenceValueDto

[SaveRiderPreferencesDto.cs:8](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/SaveRiderPreferencesDto.cs:8>)

| Field | C# type |
| --- | --- |
| PreferenceId | int |
| BooleanValue | bool? |
| NumberValue | int? |

### UpdateEmailDto

[UpdateEmailDto.cs:6](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdateEmailDto.cs:6>)

| Field | C# type |
| --- | --- |
| NewEmail | string |
| CurrentPassword | string |

### UpdateModeDto

[UpdateModeDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdateModeDto.cs:5>)

| Field | C# type |
| --- | --- |
| Mode | string |

### UpdatePersonalInfoDto

[UpdatePersonalInfoDto.cs:6](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdatePersonalInfoDto.cs:6>)

| Field | C# type |
| --- | --- |
| FullName | string |
| Gender | string? |

### UpdatePhoneNumberDto

[UpdatePhoneNumberDto.cs:6](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/UpdatePhoneNumberDto.cs:6>)

| Field | C# type |
| --- | --- |
| NewPhoneNumber | string |
| CurrentPassword | string |

### ActivityOverviewDto

[ActivityOverviewDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/ProfileActivity/ActivityOverviewDto.cs:5>)

| Field | C# type |
| --- | --- |
| Role | string |
| TotalRides | int |
| CompletedRides | int |
| RatingCount | int |
| AverageRating | double? |
| History | List<RideHistoryItemDto> |
| ReceivedRatings | List<ReceivedRatingDto> |

### RideHistoryItemDto

[ActivityOverviewDto.cs:23](<D:/fyp_Humrah/fyp_Humrah/DTOs/ProfileActivity/ActivityOverviewDto.cs:23>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| BookingId | int? |
| Origin | string? |
| Destination | string? |
| DepartureTime | DateTime? |
| Status | string? |

### ReceivedRatingDto

[ActivityOverviewDto.cs:39](<D:/fyp_Humrah/fyp_Humrah/DTOs/ProfileActivity/ActivityOverviewDto.cs:39>)

| Field | C# type |
| --- | --- |
| RatingId | int |
| BookingId | int? |
| Score | int? |
| ReviewText | string? |
| CreatedAt | DateTime? |

### RatingStatusDto

[RatingStatusDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/Ratings/RatingStatusDto.cs:4>)

| Field | C# type |
| --- | --- |
| BookingId | int |
| ReviewerRole | string |
| ReviewedUserId | int |
| ReviewedUserName | string |
| CanRate | bool |
| AlreadyRated | bool |
| UnavailableReason | string? |
| FeedbackOptions | List<string> |
| MyRating | MySubmittedRatingDto? |

### MySubmittedRatingDto

[RatingStatusDto.cs:25](<D:/fyp_Humrah/fyp_Humrah/DTOs/Ratings/RatingStatusDto.cs:25>)

| Field | C# type |
| --- | --- |
| RatingId | int |
| Score | int |
| ReviewText | string? |
| FeedbackTags | List<string> |
| CreatedAt | DateTime? |

### SubmitRideRatingDto

[SubmitRideRatingDto.cs:6](<D:/fyp_Humrah/fyp_Humrah/DTOs/Ratings/SubmitRideRatingDto.cs:6>)

| Field | C# type |
| --- | --- |
| Score | int |
| ReviewText | string? |
| FeedbackTags | List<string> |

### RealtimeChangedDto

[RealtimeChangedDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/RealTime/RealtimeChangedDto.cs:5>)

| Field | C# type |
| --- | --- |
| Resource | string |
| ServerTime | DateTimeOffset |

### JourneyTimingOptions

[JourneyTimingOptions.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/JourneyTimingOptions.cs:3>)

| Field | C# type |
| --- | --- |
| InstantDepartureMinutes | int |
| InstantPickupWindowMinutes | int |
| EarlyStartMinutes | int |
| NoShowWaitMinutes | int |

### RideLifecycleDto

[RideLifecycleDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/RideLifecycleDto.cs:3>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| DriverUserId | int |
| DriverName | string? |
| DriverProfileImageUrl | string? |
| Vehicle | LifecycleVehicleDto? |
| RideMode | string |
| RideStatus | string |
| Origin | string |
| Destination | string |
| NextStopId | int? |
| NextStopType | string? |
| NextStopOrder | int? |
| CanCompleteDriverStop | bool |
| DepartureTime | DateTimeOffset? |
| StartedAt | DateTimeOffset? |
| CompletedAt | DateTimeOffset? |
| CancelledAt | DateTimeOffset? |
| RowVersion | byte[] |
| CanStart | bool |
| CanComplete | bool |
| CanCancel | bool |
| Passengers | List<PassengerLifecycleDto> |
| Events | List<RideEventDto> |

### PassengerLifecycleDto

[RideLifecycleDto.cs:70](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/RideLifecycleDto.cs:70>)

| Field | C# type |
| --- | --- |
| BookingId | int |
| RiderUserId | int |
| RiderName | string? |
| RiderProfileImageUrl | string? |
| SeatNumbers | List<int> |
| BookingStatus | string |
| PickupLocation | string |
| DropoffLocation | string |
| ScheduledPickupAt | DateTimeOffset? |
| ArrivedAt | DateTimeOffset? |
| PickupTime | DateTimeOffset? |
| DropoffTime | DateTimeOffset? |
| RequestedSeats | int |
| CurrentAmount | decimal? |
| FinalAmount | decimal? |
| CanArrive | bool |
| CanPickup | bool |
| CanDropoff | bool |
| CanMarkNoShow | bool |
| CanCancel | bool |

### LifecycleVehicleDto

[RideLifecycleDto.cs:117](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/RideLifecycleDto.cs:117>)

| Field | C# type |
| --- | --- |
| VehicleId | int |
| Make | string? |
| Model | string? |
| Color | string? |
| RegistrationNumber | string? |

### RideEventDto

[RideLifecycleDto.cs:126](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideLifecycle/RideLifecycleDto.cs:126>)

| Field | C# type |
| --- | --- |
| EventId | int |
| BookingId | int? |
| EventType | string |
| OccurredAt | DateTimeOffset? |

### CreateRideRequestDto

[CreateRideRequestDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideRequest/CreateRideRequestDto.cs:5>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| TripPlanId | int |
| RideRowVersion | byte[] |
| AcceptedPreferenceAgreement | Dictionary<int, bool> |
| MaximumAcceptedAmount | decimal? |

### RideRequestResponseDto

[RideRequestResponseDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideRequest/RideRequestResponseDto.cs:5>)

| Field | C# type |
| --- | --- |
| RequestId | int |
| RideShareId | int |
| TripPlanId | int |
| DriverUserId | int |
| RiderUserId | int |
| InitiatedByUserId | int |
| RecipientUserId | int |
| RequestType | string |
| Direction | string |
| PickupLocation | string |
| DropoffLocation | string |
| Pickup | CoordinateDto? |
| DropOff | CoordinateDto? |
| PickupRouteKm | decimal? |
| DropoffRouteKm | decimal? |
| RequestedSeats | int |
| LuggageBags | int |
| RequestStatus | string |
| RequestedAt | DateTimeOffset? |
| PreferenceAgreement | Dictionary<int, bool> |
| EstimatedAmount | decimal? |
| MaximumAcceptedAmount | decimal? |
| LockedAmount | decimal? |
| CurrentAmount | decimal? |
| FinalAmount | decimal? |
| CalculationStatus | string? |
| Currency | string |
| CanAccept | bool |
| CanReject | bool |
| CanCancel | bool |

### CreateTripPlanDto

[CreateTripPlanDto.cs:9](<D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/CreateTripPlanDto.cs:9>)

| Field | C# type |
| --- | --- |
| Origin | string |
| Destination | string |
| Pickup | CoordinateDto? |
| DropOff | CoordinateDto? |
| DepartureWindowStart | DateTimeOffset? |
| TripMode | string |
| DepartureWindowEnd | DateTimeOffset? |
| ExpiresAt | DateTimeOffset? |
| RequiredSeats | int |
| RiderLocationFlexibilityMeters | double? |
| LuggageBags | short |
| Preferences | List<RidePreferenceInputDto> |

### TripPlanResponseDto

[TripPlanResponseDto.cs:7](<D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/TripPlanResponseDto.cs:7>)

| Field | C# type |
| --- | --- |
| TripPlanId | int |
| UserId | int |
| Origin | string |
| Destination | string |
| Pickup | CoordinateDto? |
| DropOff | CoordinateDto? |
| DepartureWindowStart | DateTimeOffset? |
| DepartureWindowEnd | DateTimeOffset? |
| ExpiresAt | DateTimeOffset? |
| RequiredSeats | int |
| RiderLocationFlexibilityMeters | double? |
| LuggageBags | short |
| PlanStatus | string |
| TripMode | string |
| CreatedAt | DateTimeOffset? |
| Preferences | List<RidePreferenceInputDto> |

### LocationSharingDto

[LocationSharingDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/LocationSharingDto.cs:5>)

| Field | C# type |
| --- | --- |
| BookingId | int? |
| Enabled | bool? |

### LocationUpdateDto

[LocationUpdateDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/LocationUpdateDto.cs:5>)

| Field | C# type |
| --- | --- |
| BookingId | int? |
| Latitude | decimal? |
| Longitude | decimal? |
| AccuracyMeters | decimal? |
| HeadingDegrees | short? |
| SpeedKmh | decimal? |
| CapturedAt | DateTimeOffset? |

### NavigationDto

[NavigationDto.cs:5](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/NavigationDto.cs:5>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| RideMode | string |
| Status | string |
| HasFreshDriverLocation | bool |
| RouteId | Guid? |
| IsRouteUsable | bool |
| IsReroutingRequired | bool |
| ConsecutiveOffRoute | int |
| DistanceFromRouteMeters | double? |
| ProgressMeters | double? |
| RemainingDistanceMeters | double? |
| CalculatedAt | DateTimeOffset? |
| ProcessedGpsAt | DateTimeOffset? |
| ServerTime | DateTimeOffset |
| Route | RouteOptionDto? |
| Guidance | VisualGuidanceDto? |

### NavigationOptions

[NavigationOptions.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/NavigationOptions.cs:3>)

| Field | C# type |
| --- | --- |
| OffRouteMeters | double |
| RequiredOffRouteFixes | int |
| MaximumFixGapSeconds | int |
| RerouteCooldownSeconds | int |
| MaximumSnapDistanceMeters | double |
| BacktrackMeters | double |
| MinimumLookAheadMeters | double |
| MaximumProgressSpeedMps | double |

### PassengerPickupEtaDto

[PickupEtaDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/PickupEtaDto.cs:3>)

| Field | C# type |
| --- | --- |
| BookingId | int |
| BookingStatus | string |
| ScheduledPickupAt | DateTimeOffset? |
| DriverDistanceToPickupKm | decimal? |
| DriverEtaToPickupMinutes | short? |
| DriverEstimatedArrivalAt | DateTimeOffset? |
| CalculatedAt | DateTimeOffset? |
| EstimateMethod | string? |
| IsEstimateAvailable | bool |

### PickupEtaDto

[PickupEtaDto.cs:20](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/PickupEtaDto.cs:20>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| RideMode | string |
| RideStatus | string |
| ServerTime | DateTimeOffset |
| HasFreshDriverLocation | bool |
| NextStopId | int? |
| NextStopType | string? |
| NextBookingId | int? |
| CanCompleteDriverStop | bool |
| Passengers | List<PassengerPickupEtaDto> |

### PickupEtaOptions

[PickupEtaOptions.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/PickupEtaOptions.cs:3>)

| Field | C# type |
| --- | --- |
| RefreshSeconds | int |
| StaleSeconds | int |
| PickupDwellSeconds | int |
| DropoffDwellSeconds | int |
| DriverStopDwellSeconds | int |
| MaximumSnapDistanceMeters | double |

### ParticipantLocationDto

[RideTrackingDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/RideTrackingDto.cs:3>)

| Field | C# type |
| --- | --- |
| UserId | int |
| BookingId | int? |
| ParticipantRole | string |
| TravelStatus | string |
| LocationSharingEnabled | bool |
| Latitude | decimal? |
| Longitude | decimal? |
| AccuracyMeters | decimal? |
| HeadingDegrees | short? |
| SpeedKmh | decimal? |
| RouteProgressKm | decimal? |
| CapturedAt | DateTimeOffset? |
| ReceivedAt | DateTimeOffset? |
| IsLocationStale | bool |
| IsAccurateForNavigation | bool |

### RideTrackingDto

[RideTrackingDto.cs:38](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/RideTrackingDto.cs:38>)

| Field | C# type |
| --- | --- |
| RideShareId | int |
| RideMode | string |
| RideStatus | string |
| ServerTime | DateTimeOffset |
| Driver | ParticipantLocationDto? |
| Riders | List<ParticipantLocationDto> |

### TrackingOptions

[TrackingOptions.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/TrackingOptions.cs:3>)

| Field | C# type |
| --- | --- |
| StaleLocationSeconds | int |
| MaximumFutureSeconds | int |
| MaximumAccuracyMeters | decimal |
| NavigationAccuracyMeters | decimal |
| RiderEarlyTrackingMinutes | int |

### VisualGuidanceDto

[VisualGuidanceDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/RideTracking/VisualGuidanceDto.cs:3>)

| Field | C# type |
| --- | --- |
| Status | string |
| Instruction | string |
| IconKey | string |
| RoadName | string |
| ManeuverType | string |
| Modifier | string |
| Exit | int? |
| DistanceToManeuverMeters | double? |
| RemainingDrivingDistanceMeters | double? |
| RemainingDrivingSeconds | double? |
| NextStopoverId | int? |
| NextBookingId | int? |
| NextStopType | string |
| LegIndex | int? |
| StepIndex | int? |

### CoordinateDto

[CoordinateDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/CoordinateDto.cs:3>)

| Field | C# type |
| --- | --- |
| Latitude | double |
| Longitude | double |

### RouteRequestDto

[RouteRequestDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteRequestDto.cs:3>)

| Field | C# type |
| --- | --- |
| Pickup | CoordinateDto? |
| Destination | CoordinateDto? |
| Stopovers | List<CoordinateDto?>? |
| BaselineRouteIndex | int |
| IncludeAlternatives | bool |
| IncludeSteps | bool |

### RouteResponseDto

[RouteResponseDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteResponseDto.cs:3>)

| Field | C# type |
| --- | --- |
| StraightLineDistanceMeters | double |
| AlternativesRequested | bool |
| Routes | List<RouteOptionDto> |
| Waypoints | List<RouteWaypointDto> |

### RouteOptionDto

[RouteResponseDto.cs:20](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteResponseDto.cs:20>)

| Field | C# type |
| --- | --- |
| RouteIndex | int |
| DistanceMeters | double |
| DurationSeconds | double |
| Geometry | RouteGeometryDto |
| Legs | List<RouteLegDto> |

### RouteGeometryDto

[RouteResponseDto.cs:40](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteResponseDto.cs:40>)

| Field | C# type |
| --- | --- |
| Type | string |
| Coordinates | List<double[]> |

### RouteLegDto

[RouteResponseDto.cs:49](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteResponseDto.cs:49>)

| Field | C# type |
| --- | --- |
| DistanceMeters | double |
| DurationSeconds | double |
| Steps | List<RouteStepDto> |

### RouteWaypointDto

[RouteResponseDto.cs:59](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteResponseDto.cs:59>)

| Field | C# type |
| --- | --- |
| Latitude | double |
| Longitude | double |
| SnapDistanceMeters | double |

### RouteStepDto

[RouteStepDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Routing/RouteStepDto.cs:3>)

| Field | C# type |
| --- | --- |
| DistanceMeters | double |
| DurationSeconds | double |
| Name | string |
| RoadRef | string |
| ManeuverType | string |
| Modifier | string |
| Exit | int? |
| ManeuverLocation | List<double> |
| Geometry | RouteGeometryDto |

### SosRequestDto

[SafetyDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Safety/SafetyDto.cs:3>)

| Field | C# type |
| --- | --- |
| ClientEventId | Guid |
| BookingId | int? |
| Note | string? |
| Latitude | double? |
| Longitude | double? |

### IssueRequestDto

[SafetyDto.cs:11](<D:/fyp_Humrah/fyp_Humrah/DTOs/Safety/SafetyDto.cs:11>)

| Field | C# type |
| --- | --- |
| BookingId | int? |
| Title | string |
| Description | string |

### UpdateVehicleDto

[UpdateVehicleDto.cs:6](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/UpdateVehicleDto.cs:6>)

| Field | C# type |
| --- | --- |
| RowVersion | byte[]? |
| VehicleType | string? |
| Make | string |
| Model | string |
| ModelYear | short? |
| Color | string |
| PassengerCapacity | int? |

### VehicleDto

[VehicleDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleDto.cs:4>)

| Field | C# type |
| --- | --- |
| VehicleId | int |
| VehicleType | string? |
| IsActive | bool? |
| DeletedAt | DateTime? |
| RowVersion | byte[]? |
| Make | string? |
| Model | string? |
| ModelYear | short? |
| Color | string? |
| RegistrationNumber | string? |
| RegistrationAuthority | string? |
| PassengerCapacity | int? |
| IsVerified | bool |

### VehicleManagementOptions

[VehicleManagementDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleManagementDto.cs:3>)

| Field | C# type |
| --- | --- |
| Enabled | bool |

### RegisterVehicleDto

[VehicleManagementDto.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleManagementDto.cs:4>)

| Field | C# type |
| --- | --- |
| VehicleType | string? |
| RegistrationNumber | string |
| RegistrationAuthority | string? |

### VehicleStateDto

[VehicleManagementDto.cs:10](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleManagementDto.cs:10>)

| Field | C# type |
| --- | --- |
| RowVersion | byte[] |

### VehicleDocumentUploadDto

[VehicleManagementDto.cs:11](<D:/fyp_Humrah/fyp_Humrah/DTOs/Vehicle/VehicleManagementDto.cs:11>)

| Field | C# type |
| --- | --- |
| File | IFormFile |
| DocumentType | string |
| DocumentNumber | string? |

### AuthCompletionOptions

[AuthSessionModels.cs:3](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:3>)

| Field | C# type |
| --- | --- |
| Enabled | bool |

### AuthSession

[AuthSessionModels.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:4>)

| Field | C# type |
| --- | --- |
| SessionId | Guid |
| UserId | int |
| CreatedAt | DateTime |
| ExpiresAt | DateTime |
| DeviceLabel | string? |
| LastUsedAt | DateTime? |
| RevokedAt | DateTime? |
| RevocationReason | string? |

### AuthRefreshToken

[AuthSessionModels.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:15>)

| Field | C# type |
| --- | --- |
| RefreshTokenId | long |
| SessionId | Guid |
| TokenHash | byte[] |
| CreatedAt | DateTime |
| ExpiresAt | DateTime |
| ConsumedAt | DateTime? |
| RevokedAt | DateTime? |
| RotatedFromTokenId | long? |

### PasswordRecovery

[AuthSessionModels.cs:26](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:26>)

| Field | C# type |
| --- | --- |
| RecoveryId | long |
| UserId | int |
| CodeHash | byte[] |
| CreatedAt | DateTime |
| ConsumedAt | DateTime? |
| RevokedAt | DateTime? |

### RefreshRequest

[AuthSessionModels.cs:35](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:35>)

| Field | C# type |
| --- | --- |
| RefreshToken | string |

### RecoverySetupRequest

[AuthSessionModels.cs:36](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:36>)

| Field | C# type |
| --- | --- |
| CurrentPassword | string |

### RecoveryResetRequest

[AuthSessionModels.cs:37](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionModels.cs:37>)

| Field | C# type |
| --- | --- |
| RecoveryCode | string |
| NewPassword | string |

### AuthSessionService

[AuthSessionService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:13>)

| Field | C# type |
| --- | --- |
| Enabled | bool |

### JourneyShareOptions

[JourneyShare.cs:3](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/JourneyShare.cs:3>)

| Field | C# type |
| --- | --- |
| Enabled | bool |

### CreateJourneyShareDto

[JourneyShare.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/JourneyShare.cs:4>)

| Field | C# type |
| --- | --- |
| BookingId | int? |
| ExpiresMinutes | int |
| IncludeOwnLocation | bool |

### ReadJourneyShareDto

[JourneyShare.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/JourneyShare.cs:10>)

| Field | C# type |
| --- | --- |
| Token | string |

### SavedPoint

[SavedPlacesService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:10>)

| Field | C# type |
| --- | --- |
| LocationName | string |
| Latitude | decimal |
| Longitude | decimal |

### SavedLocationInput

[SavedPlacesService.cs:17](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:17>)

| Field | C# type |
| --- | --- |
| Label | string |
| Address | string |
| Latitude | decimal |
| Longitude | decimal |

### SavedRouteInput

[SavedPlacesService.cs:24](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:24>)

| Field | C# type |
| --- | --- |
| RouteName | string |
| Origin | string |
| Destination | string |
| OriginLatitude | decimal |
| OriginLongitude | decimal |
| DestinationLatitude | decimal |
| DestinationLongitude | decimal |
| Stopovers | List<SavedPoint> |

### SavedLocation

[SavedPlacesService.cs:35](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:35>)

| Field | C# type |
| --- | --- |
| SavedLocationId | int |
| UserId | int |
| CreatedAt | DateTime |
| UpdatedAt | DateTime? |

### SavedRoute

[SavedPlacesService.cs:42](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:42>)

| Field | C# type |
| --- | --- |
| SavedRouteId | int |
| UserId | int |
| RouteName | string |
| Origin | string |
| Destination | string |
| OriginLatitude | decimal |
| OriginLongitude | decimal |
| DestinationLatitude | decimal |
| DestinationLongitude | decimal |
| StopoversJson | string |
| CreatedAt | DateTime |
| UpdatedAt | DateTime? |

### AddEmergencyContactResult

[AddEmergencyContactResult.cs:4](<D:/fyp_Humrah/fyp_Humrah/DTOs/Profile/AddEmergencyContactResult.cs:4>)

| Field | C# type |
| --- | --- |
| ContactId | int? |
| Error | string? |



## Delegated and anonymous response expansion

The following source expansions complement the declared DTO catalog. They include error projections where present; a property in an error projection is not an extra field in every success body. Binary/204/HTML responses are identified explicitly. No runtime response was fabricated.

### AuthController.Signup — response expansion

Referenced response/data types: `SignupResult { IdentityResult: IdentityResult; UserId: int? }`; `SignupRequestDto { EmailAddress: string?; PhoneNumber: string?; Password: string; ConfirmPassword: string; FullName: string; Gender: string; EmergencyContacts: List<EmergencyContactRequestDto> }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Email or phone is already registered." })
{ Message = "Signup failed", Errors = errors.Select(e => new { e.Code, e.Description }) })
{ e.Code, e.Description })
{ Message = "Signup result is missing UserId." })
{message="Account created. Sign in to start a session.",userId,accountCreated=true,requiresLogin=true,code="session_unavailable"})
{ Message = "Account created successfully", UserId = userId, AccessToken = token, TokenType = "Bearer" })
```

Service definitions: [SignupService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupService.cs:27>), [JwtTokenService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/JwtTokenService.cs:16>).

### AuthController.GetCurrentUser — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "JWT is valid", UserId = userId })
```

Service definitions: [AuthController.cs:107](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:107>).

### AuthController.Login — response expansion

Referenced response/data types: `LoginResult { Result: SignInResult; UserId: int? }`; `LoginRequestDto { DeviceLabel: string?; Identifier: string; Password: string }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Invalid email/phone or password." })
{ Message = "Unable to complete login." })
{ Message = "Login successful", UserId = userId, AccessToken = token, TokenType = "Bearer" })
```

Service definitions: [LoginService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginService.cs:27>), [JwtTokenService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/JwtTokenService.cs:16>).

### AuthSessionsController.Refresh — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [AuthSessionService.cs:57](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:57>).

### AuthSessionsController.List — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{s.SessionId,s.DeviceLabel,createdAt=DateTime.SpecifyKind(s.CreatedAt,DateTimeKind.Utc),expiresAt=DateTime.SpecifyKind(s.ExpiresAt,DateTimeKind.Utc), lastUsedAt=s.LastUsedAt.HasValue?(DateTime?)DateTime.SpecifyKind(s.LastUsedAt.Value,DateTimeKind.Utc):null, revokedAt=s.RevokedAt.HasValue?(DateTime?)DateTime.SpecifyKind(s.RevokedAt.Value,DateTimeKind.Utc):null})
```

Service definitions: [AuthSessionService.cs:102](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:102>).

### AuthSessionsController.Logout — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>).

### AuthSessionsController.LogoutAll — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>).

### AuthSessionsController.Revoke — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>).

### AuthSessionsController.Generate — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{recoveryCode=raw,notice="Save this code offline. It is shown once and replaces the previous recovery code."};
```

Service definitions: [AuthSessionService.cs:118](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:118>).

### AuthSessionsController.Reset — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [AuthSessionService.cs:129](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:129>).

### BookingController.AcceptRequest — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [BookingController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:39>).

### BookingController.GetMyBookings — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [BookingController.cs:64](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:64>).

### BookingController.GetBooking — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [BookingController.cs:82](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:82>).

### BookingController.CancelBooking — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Booking cancelled successfully." })
```

Service definitions: [BookingService.cs:743](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:743>).

### DriverDocumentsController.GetMyDocuments — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [DriverDocumentsController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:27>).

### DriverDocumentsController.GetDocumentById — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Invalid document ID." })
{ Message = "Document not found." })
```

Service definitions: [DriverDocumentsController.cs:46](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:46>).

### DriverDocumentsController.GetDocumentFile — response expansion

Success returns binary file bytes with a declared Content-Type, not JSON fields.

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Invalid document ID." })
{ Message = "Document file not found." })
```

Service definitions: [DriverDocumentsController.cs:77](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:77>).

### DriverFinancialSummaryController.GetFinances — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Invalid ride ID." })
{ message = "Ride not found." })
{ message = "Journey finances are being updated. " + "Retrieve the summary again." })
```

Service definitions: [DriverFinancialSummaryController.cs:34](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverFinancialSummaryController.cs:34>).

### DriverRideController.EstimateCost — response expansion

Referenced response/data types: `JourneyCostEstimateDto { DistanceKm: decimal; JourneyCost: decimal; Currency: string; FuelPricePerLiter: decimal; FuelEfficiencyKmPerLiter: decimal; EstimatedFuelLiters: decimal }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Route distance must be positive." })
{ message = "Invalid route distance." })
```

Service definitions: [CostEstimationService.cs:73](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs:73>).

### DriverRideController.PublishRide — response expansion

Referenced response/data types: `DriverRideResponseDto { RideShareId: int; DriverUserId: int; VehicleId: int?; Origin: string; Destination: string; RideMode: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; RouteDistanceKm: decimal?; Geometry: RouteGeometryDto?; DepartureTime: DateTime?; TotalSeats: int; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal; JourneyCost: decimal?; RideStatus: string; Visibility: string; GroupId: int?; GroupScheduleId: int?; Stopovers: List<RideStopoverResponseDto>; RowVersion: byte[]; Preferences: List<RidePreferenceInputDto> }`; `PublishRideRequestDto { GroupId: int?; GroupScheduleId: int?; Visibility: string; VehicleId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; SelectedRouteIndex: int; RideMode: string; SelectedRouteCoordinates: List<double[]>?; Stopovers: List<DriverStopoverDto>; DepartureTime: DateTimeOffset?; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal?; BaselineRouteIndex: int; Preferences: List<RidePreferenceInputDto> }`; `RouteOptionDto { RouteIndex: int; DistanceMeters: double; DurationSeconds: double; Geometry: RouteGeometryDto; Legs: List<RouteLegDto> }`; `CreateNotificationDto { UserId: int; Title: string; Message: string; NotificationType: string; DedupKey: string; RideShareId: int?; BookingId: int?; RideEventId: int? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ rideId = ride.RideShareId },
```

Service definitions: [DriverRideService.cs:72](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:72>).

### DriverRideController.GetMyRides — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [DriverRideController.cs:114](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:114>).

### DriverRideController.GetRideById — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Ride not found." })
```

Service definitions: [DriverRideController.cs:131](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:131>).

### DriverRideController.UpdateRide — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Ride not found." })
```

Service definitions: [DriverRideController.cs:160](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:160>).

### DriverRideController.CancelRide — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Ride not found." })
{ message = "Ride cancelled successfully." })
```

Service definitions: [DriverRideService.cs:356](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:356>).

### DriverVehiclesController.GetMyVehicles — response expansion

Referenced response/data types: `VehicleDto { VehicleId: int; VehicleType: string?; IsActive: bool?; DeletedAt: DateTime?; RowVersion: byte[]?; Make: string?; Model: string?; ModelYear: short?; Color: string?; RegistrationNumber: string?; RegistrationAuthority: string?; PassengerCapacity: int?; IsVerified: bool }`.

Service definitions: [DriverVehicleService.cs:24](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs:24>).

### DriverVehiclesController.GetVehicleById — response expansion

Referenced response/data types: `VehicleDto { VehicleId: int; VehicleType: string?; IsActive: bool?; DeletedAt: DateTime?; RowVersion: byte[]?; Make: string?; Model: string?; ModelYear: short?; Color: string?; RegistrationNumber: string?; RegistrationAuthority: string?; PassengerCapacity: int?; IsVerified: bool }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Invalid vehicle ID." })
{ Message = "Vehicle not found." })
```

Service definitions: [DriverVehicleService.cs:52](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs:52>).

### DriverVehiclesController.UpdateVehicle — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: `UpdateVehicleDto { RowVersion: byte[]?; VehicleType: string?; Make: string; Model: string; ModelYear: short?; Color: string; PassengerCapacity: int? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Invalid vehicle ID." })
{ Message = "Vehicle not found." })
{ Message = "Vehicle is linked to ride history and cannot be edited." })
{ Message = "Invalid vehicle details." })
```

Service definitions: [DriverVehicleService.cs:82](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs:82>).

### DriverVehiclesController.Register — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [DriverVehiclesController.cs:145](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:145>).

### DriverVehiclesController.ChangeState — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [DriverVehiclesController.cs:171](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:171>).

### DriverVehiclesController.Documents — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [DriverVehiclesController.cs:199](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:199>).

### DriverVehiclesController.UploadDocument — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ documentId = documentId })
```

Service definitions: [DriverVehiclesController.cs:220](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:220>).

### DriverVerificationController.Submit — response expansion

Referenced response/data types: `DriverVerificationRequestDto { VehicleType: string?; CnicNumber: string; CnicFront: IFormFile; CnicBack: IFormFile; IdentityPhoto: IFormFile; LicenseNumber: string; LicenseExpiryDate: DateTime?; DrivingLicenseImage: IFormFile; VehicleRegistrationDocument: IFormFile; Make: string; Model: string; ModelYear: short?; Color: string; RegistrationNumber: string; PassengerCapacity: int?; RegistrationAuthority: string?; VehicleFrontPhoto: IFormFile; VehicleRearPhoto: IFormFile; VehicleSidePhoto: IFormFile }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Driver verification completed (demo approval).", VehicleId = vehicleId, DriverVerified = true })
{ Message = ex.Message })
{ Message = "Vehicle registration is already in use." })
```

Service definitions: [DriverVerificationService.cs:143](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs:143>).

### DriverVerificationController.GetStatus — response expansion

Referenced response/data types: `DriverVerificationStatusDto { DriverVerified: bool; CanSubmit: bool }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "User not found." })
```

Service definitions: [DriverVerificationService.cs:118](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs:118>).

### GroupsController.Create — response expansion

Referenced response/data types: `GroupDto { GroupId: int; CreatorUserId: int; GroupName: string; Description: string?; IsActive: bool; CanManage: bool; MemberUserIds: List<int> }`; `CreateGroupDto { GroupName: string; Description: string? }`.

Service definitions: [GroupService.cs:38](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:38>).

### GroupsController.Mine — response expansion

Referenced response/data types: `GroupDto { GroupId: int; CreatorUserId: int; GroupName: string; Description: string?; IsActive: bool; CanManage: bool; MemberUserIds: List<int> }`.

Service definitions: [GroupService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:69>).

### GroupsController.Get — response expansion

Referenced response/data types: `GroupDto { GroupId: int; CreatorUserId: int; GroupName: string; Description: string?; IsActive: bool; CanManage: bool; MemberUserIds: List<int> }`.

Service definitions: [GroupService.cs:66](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:66>).

### GroupsController.Update — response expansion

Referenced response/data types: `GroupDto { GroupId: int; CreatorUserId: int; GroupName: string; Description: string?; IsActive: bool; CanManage: bool; MemberUserIds: List<int> }`; `CreateGroupDto { GroupName: string; Description: string? }`.

Service definitions: [GroupService.cs:99](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:99>).

### GroupsController.Leave — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [GroupService.cs:117](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:117>).

### GroupsController.Remove — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [GroupService.cs:122](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:122>).

### GroupsController.Deactivate — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [GroupService.cs:159](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:159>).

### GroupsController.Invite — response expansion

Referenced response/data types: `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`; `GroupInviteDto { ReceiverUserId: int }`.

Service definitions: [GroupService.cs:259](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:259>).

### GroupsController.Invitations — response expansion

Referenced response/data types: `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`.

Service definitions: [GroupService.cs:308](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:308>).

### GroupsController.Accept — response expansion

Referenced response/data types: `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ i.GroupId })
```

Service definitions: [GroupService.cs:318](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:318>).

### GroupsController.Reject — response expansion

Referenced response/data types: `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ i.GroupId })
```

Service definitions: [GroupService.cs:318](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:318>).

### GroupsController.CreateRoute — response expansion

Referenced response/data types: `GroupRouteDto { GroupRouteId: int; GroupId: int }`; `CreateGroupRouteDto { RouteName: string; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; Stops: List<GroupStopDto> }`; `RouteRequestDto { Pickup: CoordinateDto?; Destination: CoordinateDto?; Stopovers: List<CoordinateDto?>?; BaselineRouteIndex: int; IncludeAlternatives: bool; IncludeSteps: bool }`.

Service definitions: [GroupService.cs:392](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:392>).

### GroupsController.Routes — response expansion

Referenced response/data types: `GroupRouteDto { GroupRouteId: int; GroupId: int }`.

Service definitions: [GroupService.cs:412](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:412>).

### GroupsController.DeactivateRoute — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [GroupService.cs:595](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:595>).

### GroupsController.CreateSchedule — response expansion

Referenced response/data types: `GroupScheduleDto { GroupScheduleId: int; GroupId: int }`; `CreateGroupScheduleDto { GroupRouteId: int; DaysOfWeekMask: int; DepartureTime: TimeOnly; WindowStartTime: TimeOnly; WindowEndTime: TimeOnly; EffectiveFrom: DateOnly; EffectiveUntil: DateOnly? }`.

Service definitions: [GroupService.cs:517](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:517>).

### GroupsController.Schedules — response expansion

Referenced response/data types: `GroupScheduleDto { GroupScheduleId: int; GroupId: int }`.

Service definitions: [GroupService.cs:561](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:561>).

### GroupsController.DeactivateSchedule — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [GroupService.cs:622](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:622>).

### GroupsController.Occurrences — response expansion

Referenced response/data types: `GroupOccurrenceDto { LocalDate: DateOnly; DepartureUtc: DateTime; Status: string; Rides: List<GroupOccurrenceRideDto> }`; `GroupOccurrenceRideDto { RideShareId: int; DriverUserId: int?; DepartureUtc: DateTime; Status: string }`.

Service definitions: [GroupService.cs:664](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:664>).

### JourneySharingController.Create — response expansion

Referenced response/data types: `CreateJourneyShareDto { BookingId: int?; ExpiresMinutes: int; IncludeOwnLocation: bool }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{row.ShareRideId,row.ExpiresAt,relativeUrl=$"/journey-share#token={raw}",notice="Works only while the viewer can reach this server over the local network."};
```

Service definitions: [RideSharingService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:15>).

### JourneySharingController.List — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{s.ShareRideId,s.RideShareId,s.BookingId,s.CreatedAt,s.ExpiresAt,s.RevokedAt,s.IncludeOwnLocation})
```

Service definitions: [RideSharingService.cs:39](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:39>).

### JourneySharingController.Revoke — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [RideSharingService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:29>).

### JourneySharingController.Read — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{rideStatus=ride.RideStatus,bookingStatus,ownerRole=driver?"Driver":"Rider",row.ExpiresAt, latitude=fresh?live!.Latitude:null,longitude=fresh?live!.Longitude:null,capturedAt=fresh?live!.LocationCapturedAt:null, notice=fresh?"Last received location; not a guaranteed real-time emergency service.":"Location unavailable, stale or not shared."};
```

Service definitions: [RideSharingService.cs:44](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:44>).

### JourneySharingController.Viewer — response expansion

Success returns HTML, not a JSON DTO.

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [JourneySharingController.cs:33](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:33>).

### LocationsController.Search — response expansion

Referenced response/data types: `LocationDto { Id: long; Name: string; Category: string; Latitude: double; Longitude: double; DistanceMeters: double? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Search query must contain 2 to 100 characters." })
{ message = "Location search is unavailable." })
```

Service definitions: [LocationService.cs:36](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs:36>).

### LocationsController.ReverseGeocode — response expansion

Referenced response/data types: `CoordinateDto { Latitude: double; Longitude: double }`; `LocationDto { Id: long; Name: string; Category: string; Latitude: double; Longitude: double; DistanceMeters: double? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Latitude and longitude are required." })
{ message = "Invalid coordinates." })
{ message = "No nearby named location found." })
{ message = "Reverse geocoding is unavailable." })
```

Service definitions: [LocationService.cs:121](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs:121>).

### NotificationController.Get — response expansion

Referenced response/data types: `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }`.

Service definitions: [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>).

### NotificationController.GetUnreadCount — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ unreadCount = await _notifications.GetUnreadCountAsync(userId) })
```

Service definitions: [NotificationService.cs:103](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:103>).

### NotificationController.GetById — response expansion

Referenced response/data types: `NotificationDto { NotificationId: int; Title: string; Message: string; NotificationType: string; RideShareId: int?; BookingId: int?; RideEventId: int?; IsRead: bool; DeliveryStatus: string; AcknowledgedAt: DateTimeOffset?; CreatedAt: DateTimeOffset? }`.

Service definitions: [NotificationService.cs:93](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:93>).

### NotificationController.Acknowledge — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [NotificationService.cs:109](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:109>).

### NotificationController.MarkRead — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [NotificationService.cs:114](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:114>).

### NotificationController.MarkAllRead — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [NotificationService.cs:147](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:147>).

### PickupEtaController.Refresh — response expansion

Referenced response/data types: `PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`; `RouteRequestDto { Pickup: CoordinateDto?; Destination: CoordinateDto?; Stopovers: List<CoordinateDto?>?; BaselineRouteIndex: int; IncludeAlternatives: bool; IncludeSteps: bool }`; `CoordinateDto { Latitude: double; Longitude: double }`.

Service definitions: [PickupEtaService.cs:68](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:68>).

### PickupEtaController.Get — response expansion

Referenced response/data types: `PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`; `PassengerPickupEtaDto { BookingId: int; BookingStatus: string; ScheduledPickupAt: DateTimeOffset?; DriverDistanceToPickupKm: decimal?; DriverEtaToPickupMinutes: short?; DriverEstimatedArrivalAt: DateTimeOffset?; CalculatedAt: DateTimeOffset?; EstimateMethod: string?; IsEstimateAvailable: bool }`.

Service definitions: [PickupEtaService.cs:75](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:75>).

### PickupEtaController.CompleteDriverStop — response expansion

Referenced response/data types: `PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ stopoverId = stopId })
```

Service definitions: [PickupEtaService.cs:513](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:513>).

### ProfileActivityController.GetRiderActivity — response expansion

Referenced response/data types: `ActivityOverviewDto { Role: string; TotalRides: int; CompletedRides: int; RatingCount: int; AverageRating: double?; History: List<RideHistoryItemDto>; ReceivedRatings: List<ReceivedRatingDto> }`; `RideHistoryItemDto { RideShareId: int; BookingId: int?; Origin: string?; Destination: string?; DepartureTime: DateTime?; Status: string? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "User not found." })
{ booking, ride };
```

Service definitions: [ProfileActivityService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs:21>).

### ProfileActivityController.GetDriverActivity — response expansion

Referenced response/data types: `ActivityOverviewDto { Role: string; TotalRides: int; CompletedRides: int; RatingCount: int; AverageRating: double?; History: List<RideHistoryItemDto>; ReceivedRatings: List<ReceivedRatingDto> }`; `RideHistoryItemDto { RideShareId: int; BookingId: int?; Origin: string?; Destination: string?; DepartureTime: DateTime?; Status: string? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "User not found." })
```

Service definitions: [ProfileActivityService.cs:83](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs:83>).

### ProfileController.GetMyProfile — response expansion

Referenced response/data types: `MyProfileDto { UserId: int; FullName: string?; Email: string?; PhoneNumber: string?; Gender: string?; CurrentMode: string?; DriverVerified: bool; EmailVerified: bool; PhoneVerified: bool; EmergencyContactCount: int; ProfileCompletion: ProfileCompletionDto; CreatedAt: DateTime?; ProfileImageUrl: string?; DriverEligibility: DriverEligibilityDto? }`; `DriverEligibilityDto { DriverVerified: bool; HasVerifiedVehicle: bool; CanPublishRide: bool; Status: string; MissingRequirements: List<string> }`; `ProfileCompletionDto { Percentage: int; MissingFields: List<string> }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Profile not found." })
```

Service definitions: [ProfileService.cs:33](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:33>).

### ProfileController.GetMode — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Mode = await _profileService.GetModeAsync(userId) })
```

Service definitions: [ProfileService.cs:173](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:173>).

### ProfileController.UpdateMode — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Mode must be Rider or Driver." })
{ Message = "Finish your active journey before changing mode." })
```

Service definitions: [ProfileService.cs:179](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:179>).

### ProfileController.UpdatePersonalInfo — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: `UpdatePersonalInfoDto { FullName: string; Gender: string? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Full name is required." })
{ Message = "User not found." })
```

Service definitions: [ProfileService.cs:219](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:219>).

### ProfileController.GetEmergencyContacts — response expansion

Referenced response/data types: `EmergencyContactDto { ContactId: int; ContactName: string?; PhoneNumber: string?; Relationship: string?; IsPrimary: bool? }`.

Service definitions: [ProfileService.cs:240](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:240>).

### ProfileController.AddEmergencyContact — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Maximum 3 emergency contacts are allowed." })
{ Message = "User not found." })
{ Message = "Emergency contact already exists." })
{ result.ContactId })
```

Service definitions: [ProfileController.cs:107](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:107>).

### ProfileController.UpdateEmergencyContact — response expansion

Referenced response/data types: `AddEmergencyContactDto { ContactName: string; PhoneNumber: string; Relationship: string }`.

Service definitions: [ProfileService.cs:308](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:308>).

### ProfileController.DeleteEmergencyContact — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [ProfileService.cs:349](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:349>).

### ProfileController.SetPrimaryEmergencyContact — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [ProfileService.cs:403](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:403>).

### ProfileController.UpdateEmail — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: `UpdateEmailDto { NewEmail: string; CurrentPassword: string }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Incorrect current password." })
{ Message = "New email is same as current email." })
{ Message = "Email already registered." })
{ Message = "Email update failed." })
```

Service definitions: [ProfileService.cs:443](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:443>).

### ProfileController.UpdatePhoneNumber — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: `UpdatePhoneNumberDto { NewPhoneNumber: string; CurrentPassword: string }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Incorrect current password." })
{ Message = "Phone number is unchanged." })
{ Message = "Phone number already registered." })
{ Message = "Could not update phone number." })
```

Service definitions: [ProfileService.cs:534](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:534>).

### ProfileController.AddEmail — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: `UpdateEmailDto { NewEmail: string; CurrentPassword: string }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Email already exists. Use Update Email." })
{ Message = "Email is already registered." })
{ Message = "Incorrect current password." })
```

Service definitions: [ProfileService.cs:607](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:607>).

### ProfileController.AddPhone — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: `UpdatePhoneNumberDto { NewPhoneNumber: string; CurrentPassword: string }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Phone already exists. Use Update Phone." })
{ Message = "Phone number already registered." })
{ Message = "Incorrect current password." })
```

Service definitions: [ProfileService.cs:690](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:690>).

### ProfileController.ChangePassword — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: `ChangePasswordDto { CurrentPassword: string; NewPassword: string; ConfirmPassword: string }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "User not found." })
{ Message = "Current password is incorrect." })
{ Message = "New password does not meet password requirements." })
{ Message = "Password update failed." })
```

Service definitions: [ProfileService.cs:762](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:762>).

### ProfileController.UploadProfilePhoto — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Profile photo updated.", ProfileImageUrl = "/api/profile/photo" })
{ Message = "Maximum photo size is 2 MB." })
{ Message = "Only valid JPG/PNG images are allowed." })
```

Service definitions: [ProfileService.cs:804](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:804>).

### ProfileController.GetProfilePhoto — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [ProfileService.cs:876](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:876>).

### ProfileController.GetRiderPreferences — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [ProfileController.cs:494](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:494>).

### ProfileController.SaveRiderPreferences — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Invalid rider preferences." })
```

Service definitions: [ProfileController.cs:508](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:508>).

### ProfileController.GetDriverPreferences — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [ProfileController.cs:538](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:538>).

### ProfileController.SaveDriverPreferences — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Invalid driver preferences." })
```

Service definitions: [ProfileController.cs:552](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:552>).

### ProfileController.GetDriverJourneyPreferences — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [ProfileController.cs:581](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:581>).

### RideLifecycleController.GetState — response expansion

Referenced response/data types: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`; `LifecycleVehicleDto { VehicleId: int; Make: string?; Model: string?; Color: string?; RegistrationNumber: string? }`; `PassengerLifecycleDto { BookingId: int; RiderUserId: int; RiderName: string?; RiderProfileImageUrl: string?; SeatNumbers: List<int>; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ScheduledPickupAt: DateTimeOffset?; ArrivedAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; RequestedSeats: int; CurrentAmount: decimal?; FinalAmount: decimal?; CanArrive: bool; CanPickup: bool; CanDropoff: bool; CanMarkNoShow: bool; CanCancel: bool }`; `RideEventDto { EventId: int; BookingId: int?; EventType: string; OccurredAt: DateTimeOffset? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ u.FullName, u.ProfileImageUrl })
{ u.UserId, u.FullName, u.ProfileImageUrl })
{ BookingId = seat.BookingId!.Value, Number = seat.SeatNumber!.Value })
```

Service definitions: [RideLifecycleService.cs:173](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:173>).

### RideLifecycleController.Start — response expansion

Referenced response/data types: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`.

Service definitions: [RideLifecycleService.cs:63](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:63>).

### RideLifecycleController.Complete — response expansion

Referenced response/data types: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`.

Service definitions: [RideLifecycleService.cs:63](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:63>).

### RideLifecycleController.Arrive — response expansion

Referenced response/data types: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`.

Service definitions: [RideLifecycleService.cs:77](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:77>).

### RideLifecycleController.Pickup — response expansion

Referenced response/data types: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`.

Service definitions: [RideLifecycleService.cs:77](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:77>).

### RideLifecycleController.Dropoff — response expansion

Referenced response/data types: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`.

Service definitions: [RideLifecycleService.cs:77](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:77>).

### RideLifecycleController.NoShow — response expansion

Referenced response/data types: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`.

Service definitions: [RideLifecycleService.cs:77](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:77>).

### RideMatchingController.FindRides — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [RideMatchingController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:35>).

### RideMatchingController.FindRiders — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [RideMatchingController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:58>).

### RideMessagingController.GetConversations — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [RideMessagingController.cs:25](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:25>).

### RideMessagingController.GetMessages — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [RideMessagingController.cs:36](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:36>).

### RideMessagingController.Send — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [RideMessagingController.cs:47](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:47>).

### RideMessagingController.MarkRead — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [RideMessagingController.cs:56](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:56>).

### RideNavigationController.Process — response expansion

Referenced response/data types: `NavigationDto { RideShareId: int; RideMode: string; Status: string; HasFreshDriverLocation: bool; RouteId: Guid?; IsRouteUsable: bool; IsReroutingRequired: bool; ConsecutiveOffRoute: int; DistanceFromRouteMeters: double?; ProgressMeters: double?; RemainingDistanceMeters: double?; CalculatedAt: DateTimeOffset?; ProcessedGpsAt: DateTimeOffset?; ServerTime: DateTimeOffset; Route: RouteOptionDto?; Guidance: VisualGuidanceDto? }`; `RouteOptionDto { RouteIndex: int; DistanceMeters: double; DurationSeconds: double; Geometry: RouteGeometryDto; Legs: List<RouteLegDto> }`; `RouteRequestDto { Pickup: CoordinateDto?; Destination: CoordinateDto?; Stopovers: List<CoordinateDto?>?; BaselineRouteIndex: int; IncludeAlternatives: bool; IncludeSteps: bool }`.

Service definitions: [RideNavigationService.cs:55](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs:55>).

### RideNavigationController.Get — response expansion

Referenced response/data types: `NavigationDto { RideShareId: int; RideMode: string; Status: string; HasFreshDriverLocation: bool; RouteId: Guid?; IsRouteUsable: bool; IsReroutingRequired: bool; ConsecutiveOffRoute: int; DistanceFromRouteMeters: double?; ProgressMeters: double?; RemainingDistanceMeters: double?; CalculatedAt: DateTimeOffset?; ProcessedGpsAt: DateTimeOffset?; ServerTime: DateTimeOffset; Route: RouteOptionDto?; Guidance: VisualGuidanceDto? }`.

Service definitions: [RideNavigationService.cs:62](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs:62>).

### RideRatingsController.GetMyRatingStatus — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ Message = "Booking not found." })
```

Service definitions: [RideRatingsController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:27>).

### RideRatingsController.SubmitRating — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ bookingId },
{ Message = "Booking not found or access denied." })
{ Message = "You have already rated this booking." })
{ Message = "This ride is not completed for rating yet." })
{ Message = "Invalid rating or feedback." })
```

Service definitions: [RideRatingsController.cs:61](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:61>).

### RideRequestController.Create — response expansion

Referenced response/data types: `RideRequestResponseDto { RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; InitiatedByUserId: int; RecipientUserId: int; RequestType: string; Direction: string; PickupLocation: string; DropoffLocation: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; PickupRouteKm: decimal?; DropoffRouteKm: decimal?; RequestedSeats: int; LuggageBags: int; RequestStatus: string; RequestedAt: DateTimeOffset?; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanAccept: bool; CanReject: bool; CanCancel: bool }`; `CreateRideRequestDto { RideShareId: int; TripPlanId: int; RideRowVersion: byte[]; AcceptedPreferenceAgreement: Dictionary<int, bool>; MaximumAcceptedAmount: decimal? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ requestId = result.RequestId },
{ r.GroupId, r.DriverUserId })
```

Service definitions: [RideRequestService.cs:73](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:73>).

### RideRequestController.GetMyRequests — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Direction must be incoming or outgoing." })
```

Service definitions: [RideRequestController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:67>).

### RideRequestController.GetById — response expansion

Referenced response/data types: `RideRequestResponseDto { RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; InitiatedByUserId: int; RecipientUserId: int; RequestType: string; Direction: string; PickupLocation: string; DropoffLocation: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; PickupRouteKm: decimal?; DropoffRouteKm: decimal?; RequestedSeats: int; LuggageBags: int; RequestStatus: string; RequestedAt: DateTimeOffset?; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanAccept: bool; CanReject: bool; CanCancel: bool }`.

Service definitions: [RideRequestService.cs:450](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:450>).

### RideRequestController.Preview — response expansion

Referenced response/data types: `RideMatchDto { RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; DriverOrigin: string; DriverDestination: string; RiderOrigin: string; RiderDestination: string; Fare: FareQuoteDto?; DriverRouteDistanceKm: double; RiderReferenceDistanceKm: double; SharedDistanceKm: double; RouteOverlapPercent: double; DriverRouteRetentionPercent: double; PickupDistanceFromRouteMeters: double; DropOffDistanceFromRouteMeters: double; RideMode: string; TripMode: string; PickupRouteKm: double; DropOffRouteKm: double; ProposedRouteDistanceKm: double; TotalDetourKm: double; DriverDepartureTime: DateTimeOffset; EstimatedPickupAt: DateTimeOffset; EstimatedDropOffAt: DateTimeOffset; MatchScore: double; PreferenceAgreement: Dictionary<int, bool>; RideRowVersion: byte[] }`.

Service definitions: [RideRequestService.cs:497](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:497>).

### RideRequestController.Reject — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Ride request rejected successfully." })
```

Service definitions: [RideRequestService.cs:597](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:597>).

### RideRequestController.Cancel — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Ride request cancelled successfully." })
```

Service definitions: [RideRequestService.cs:613](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:613>).

### RiderTripPlanController.CreateTripPlan — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ tripPlanId = plan.TripPlanId },
```

Service definitions: [RiderTripPlanController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:35>).

### RiderTripPlanController.GetMyTripPlans — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Service definitions: [RiderTripPlanController.cs:63](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:63>).

### RiderTripPlanController.GetTripPlanById — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Trip plan not found." })
```

Service definitions: [RiderTripPlanController.cs:80](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:80>).

### RiderTripPlanController.UpdateTripPlan — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Trip plan not found." })
```

Service definitions: [RiderTripPlanController.cs:109](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:109>).

### RiderTripPlanController.CancelTripPlan — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Trip plan not found." })
{ message = "Trip plan cancelled successfully." })
```

Service definitions: [RiderTripPlanController.cs:140](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:140>).

### RiderTripPlanController.GetSmokingPreference — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ preferenceId = preferenceId })
```

Service definitions: [RiderTripPlanService.cs:574](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:574>).

### RideTrackingController.SetSharing — response expansion

Referenced response/data types: `ParticipantLocationDto { UserId: int; BookingId: int?; ParticipantRole: string; TravelStatus: string; LocationSharingEnabled: bool; Latitude: decimal?; Longitude: decimal?; AccuracyMeters: decimal?; HeadingDegrees: short?; SpeedKmh: decimal?; RouteProgressKm: decimal?; CapturedAt: DateTimeOffset?; ReceivedAt: DateTimeOffset?; IsLocationStale: bool; IsAccurateForNavigation: bool }`; `LocationSharingDto { BookingId: int?; Enabled: bool? }`.

Service definitions: [RideTrackingService.cs:40](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:40>).

### RideTrackingController.UpdateLocation — response expansion

Referenced response/data types: `ParticipantLocationDto { UserId: int; BookingId: int?; ParticipantRole: string; TravelStatus: string; LocationSharingEnabled: bool; Latitude: decimal?; Longitude: decimal?; AccuracyMeters: decimal?; HeadingDegrees: short?; SpeedKmh: decimal?; RouteProgressKm: decimal?; CapturedAt: DateTimeOffset?; ReceivedAt: DateTimeOffset?; IsLocationStale: bool; IsAccurateForNavigation: bool }`; `LocationUpdateDto { BookingId: int?; Latitude: decimal?; Longitude: decimal?; AccuracyMeters: decimal?; HeadingDegrees: short?; SpeedKmh: decimal?; CapturedAt: DateTimeOffset? }`.

Service definitions: [RideTrackingService.cs:166](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:166>).

### RideTrackingController.GetTracking — response expansion

Referenced response/data types: `RideTrackingDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; Driver: ParticipantLocationDto?; Riders: List<ParticipantLocationDto> }`.

Service definitions: [RideTrackingService.cs:317](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:317>).

### RoutingController.GetLimits — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ _limits.DefaultDriverDetourKm, _limits.MaximumDriverDetourKm, RiderLocationFlexibilityMeters = _limits.EffectiveRiderLocationFlexibilityMeters, _limits.MaximumRiderLocationFlexibilityMeters, EffectiveMaximumRiderLocationFlexibilityMeters = _limits.GetEffectiveRiderFlexibilityMeters(_limits.MaximumRiderLocationFlexibilityMeters), _limits.IndividualRiderFlexibilityEnabled, _limits.StopoverCorridorKm, _limits.MaximumStopoverCorridorKm, _limits.MaximumPlannedExtraPercent, _limits.MaximumPlannedExtraKm })
```

Service definitions: [RoutingController.cs:22](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs:22>).

### RoutingController.GetRoutes — response expansion

Referenced response/data types: `RouteResponseDto { StraightLineDistanceMeters: double; AlternativesRequested: bool; Routes: List<RouteOptionDto>; Waypoints: List<RouteWaypointDto> }`; `RouteRequestDto { Pickup: CoordinateDto?; Destination: CoordinateDto?; Stopovers: List<CoordinateDto?>?; BaselineRouteIndex: int; IncludeAlternatives: bool; IncludeSteps: bool }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Maximum five stopovers are allowed." })
{ code = ex.Code, message = ex.Message })
{ message = "Routing engine is unavailable." })
{ message = "Routing request timed out." })
```

Service definitions: [PlannedStopRouteService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/PlannedStopRouteService.cs:9>).

### SafetyController.Sos — response expansion

Referenced response/data types: `SosRequestDto { ClientEventId: Guid; BookingId: int?; Note: string?; Latitude: double?; Longitude: double? }`; `CreateNotificationDto { UserId: int; Title: string; Message: string; NotificationType: string; DedupKey: string; RideShareId: int?; BookingId: int?; RideEventId: int? }`.

Service definitions: [EmergencyService.cs:38](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:38>).

### SafetyController.Report — response expansion

Referenced response/data types: `IssueRequestDto { BookingId: int?; Title: string; Description: string }`; `CreateNotificationDto { UserId: int; Title: string; Message: string; NotificationType: string; DedupKey: string; RideShareId: int?; BookingId: int?; RideEventId: int? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{reportId=report.ReportId,status=report.ReportStatus};
```

Service definitions: [EmergencyService.cs:72](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:72>).

### SafetyController.MyIssues — response expansion

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{r.ReportId,r.RideShareId,r.BookingId,r.Title,r.Description,r.ReportStatus,r.CreatedAt})
```

Service definitions: [EmergencyService.cs:88](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:88>).

### SavedPlacesController.Locations — response expansion

Referenced response/data types: `SavedLocation { SavedLocationId: int; UserId: int; CreatedAt: DateTime; UpdatedAt: DateTime? }`; `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ id = row.SavedLocationId },
{ Message = "Saved location limit reached." })
{ row.SavedRouteId, row.RouteName, row.Origin, row.Destination, row.OriginLatitude, row.OriginLongitude, row.DestinationLatitude, row.DestinationLongitude, Stopovers = JsonSerializer.Deserialize<List<SavedPoint>>(row.StopoversJson), row.CreatedAt, row.UpdatedAt };
```

Service definitions: [SavedPlacesService.cs:59](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:59>).

### SavedPlacesController.Location — response expansion

Referenced response/data types: `SavedLocation { SavedLocationId: int; UserId: int; CreatedAt: DateTime; UpdatedAt: DateTime? }`; `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ id = row.SavedLocationId },
{ Message = "Saved location limit reached." })
{ row.SavedRouteId, row.RouteName, row.Origin, row.Destination, row.OriginLatitude, row.OriginLongitude, row.DestinationLatitude, row.DestinationLongitude, Stopovers = JsonSerializer.Deserialize<List<SavedPoint>>(row.StopoversJson), row.CreatedAt, row.UpdatedAt };
```

Service definitions: [SavedPlacesService.cs:59](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:59>).

### SavedPlacesController.CreateLocation — response expansion

Referenced response/data types: `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ id = row.SavedLocationId },
{ Message = "Saved location limit reached." })
{ row.SavedRouteId, row.RouteName, row.Origin, row.Destination, row.OriginLatitude, row.OriginLongitude, row.DestinationLatitude, row.DestinationLongitude, Stopovers = JsonSerializer.Deserialize<List<SavedPoint>>(row.StopoversJson), row.CreatedAt, row.UpdatedAt };
```

Service definitions: [SavedPlacesController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:35>).

### SavedPlacesController.UpdateLocation — response expansion

Referenced response/data types: `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ id = row.SavedLocationId },
{ Message = "Saved location limit reached." })
{ row.SavedRouteId, row.RouteName, row.Origin, row.Destination, row.OriginLatitude, row.OriginLongitude, row.DestinationLatitude, row.DestinationLongitude, Stopovers = JsonSerializer.Deserialize<List<SavedPoint>>(row.StopoversJson), row.CreatedAt, row.UpdatedAt };
```

Service definitions: [SavedPlacesController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:37>).

### SavedPlacesController.DeleteLocation — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: `SavedLocation { SavedLocationId: int; UserId: int; CreatedAt: DateTime; UpdatedAt: DateTime? }`; `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ id = row.SavedLocationId },
{ Message = "Saved location limit reached." })
{ row.SavedRouteId, row.RouteName, row.Origin, row.Destination, row.OriginLatitude, row.OriginLongitude, row.DestinationLatitude, row.DestinationLongitude, Stopovers = JsonSerializer.Deserialize<List<SavedPoint>>(row.StopoversJson), row.CreatedAt, row.UpdatedAt };
```

Service definitions: [SavedPlacesService.cs:63](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:63>).

### SavedPlacesController.Routes — response expansion

Referenced response/data types: `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ id = row.SavedRouteId },
{ Message = "Invalid route stopovers." })
{ Message = "Saved route limit reached." })
{ row.SavedRouteId, row.RouteName, row.Origin, row.Destination, row.OriginLatitude, row.OriginLongitude, row.DestinationLatitude, row.DestinationLongitude, Stopovers = JsonSerializer.Deserialize<List<SavedPoint>>(row.StopoversJson), row.CreatedAt, row.UpdatedAt };
```

Service definitions: [SavedPlacesService.cs:60](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:60>).

### SavedPlacesController.RouteById — response expansion

Referenced response/data types: `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ id = row.SavedRouteId },
{ Message = "Invalid route stopovers." })
{ Message = "Saved route limit reached." })
{ row.SavedRouteId, row.RouteName, row.Origin, row.Destination, row.OriginLatitude, row.OriginLongitude, row.DestinationLatitude, row.DestinationLongitude, Stopovers = JsonSerializer.Deserialize<List<SavedPoint>>(row.StopoversJson), row.CreatedAt, row.UpdatedAt };
```

Service definitions: [SavedPlacesService.cs:60](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:60>).

### SavedPlacesController.CreateRoute — response expansion

Referenced response/data types: `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ id = row.SavedRouteId },
{ Message = "Invalid route stopovers." })
{ Message = "Saved route limit reached." })
{ row.SavedRouteId, row.RouteName, row.Origin, row.Destination, row.OriginLatitude, row.OriginLongitude, row.DestinationLatitude, row.DestinationLongitude, Stopovers = JsonSerializer.Deserialize<List<SavedPoint>>(row.StopoversJson), row.CreatedAt, row.UpdatedAt };
```

Service definitions: [SavedPlacesController.cs:63](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:63>).

### SavedPlacesController.UpdateRoute — response expansion

Referenced response/data types: `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ id = row.SavedRouteId },
{ Message = "Invalid route stopovers." })
{ Message = "Saved route limit reached." })
{ row.SavedRouteId, row.RouteName, row.Origin, row.Destination, row.OriginLatitude, row.OriginLongitude, row.DestinationLatitude, row.DestinationLongitude, Stopovers = JsonSerializer.Deserialize<List<SavedPoint>>(row.StopoversJson), row.CreatedAt, row.UpdatedAt };
```

Service definitions: [SavedPlacesController.cs:65](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:65>).

### SavedPlacesController.DeleteRoute — response expansion

Success can return HTTP 204 with no response fields; switch/authorization/error branches remain as linked.

Referenced response/data types: `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ id = row.SavedRouteId },
{ Message = "Invalid route stopovers." })
{ Message = "Saved route limit reached." })
{ row.SavedRouteId, row.RouteName, row.Origin, row.Destination, row.OriginLatitude, row.OriginLongitude, row.DestinationLatitude, row.DestinationLongitude, Stopovers = JsonSerializer.Deserialize<List<SavedPoint>>(row.StopoversJson), row.CreatedAt, row.UpdatedAt };
```

Service definitions: [SavedPlacesService.cs:64](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:64>).

### TilesController.GetTile — response expansion

Success returns binary file bytes with a declared Content-Type, not JSON fields.

Referenced response/data types: No named response/data DTO in this source expansion.

Exact anonymous projections (may include error and nested projection branches):

```csharp
{ message = "Invalid tile coordinates." })
```

Service definitions: [MapTileService.cs:41](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/MapTileService.cs:41>), [MapTileService.cs:56](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/MapTileService.cs:56>).


## SignalR contract

Hub URL: /hubs/humrah on the API host. JWT authentication and session validation remain active, with authentication-expiry handling. HumRahHub joins its connection to the server-derived user:<sub> group. Public hub methods include Ping, RequestSync and SyncMyDevices; no client-supplied arbitrary user group join is exposed. Business services emit RealtimeChanged hints after committed changes, and clients refetch authorized REST state. The hint is not an authoritative fare/seat/location mutation. Resource filtering/coalescing and Sync/unknown-resource resynchronization are implemented in existing Flutter realtime services. Do not introduce ride/booking join methods absent from this hub.

See existing Hubs/HumRahHub.cs, session hub filter, backend realtime service and Flutter realtime_service.dart/shared_realtime_service.dart. Resource categories currently subscribed by screens include RideRequests,Lifecycle,Tracking,Navigation,PickupEta,Messages,Notifications; Sync is used for resynchronization. Runtime WebSocket delivery, cross-tab refresh and reconnect behaviour must be verified separately.

## Local map resources

- GET /api/tiles/{zoom}/{x}/{y}.pbf: anonymous vector PBF; application/vnd.mapbox-vector-tile; gzip header only when bytes are gzip.400 invalid XYZ/zoom;404 absent tile.
- GET /maps/styles/humrah-light.json: public static style; Flutter rewrites relative resource paths.
- GET /maps/fonts/{fontstack}/{range}.pbf and sprite JSON/PNG resources: static files, not additional controller operations.
- GET /api/locations/search and /reverse: authenticated SQLite search/reverse geocoding.
- POST /api/routing/routes and GET /api/routing/limits: authenticated local OSRM/planned-route APIs.

## Critical business compatibility rules

Backend remains authoritative for matching, eligibility, fare agreement, seat availability and lifecycle permission flags. Keep transactions, resource locks, request idempotency and RowVersion protections. Driver stopovers shape the planned route but are not physical stopping commitments. Passenger actions follow RouteKm/stable StopoverId order, permitting geographic interleaving. Retired/passed optional points must not cause backtracking, dwell time or false DriverStopCompleted events. The manual driver-stop endpoint is compatibility-only for the active Flutter journey. Journey completion depends on terminal passenger bookings, including zero-passenger completion, rather than optional confirmation.

## Verification and known limitations

Source attributes were rechecked at138 operations. DTO/projection detail was reconstructed from the existing same-day exhaustive source audit and cross-checked against current controller source. The prior audit observed API5275/5285 unreachable; that is dated evidence, not a fresh connectivity check here. No backend-contract E2E execution is claimed. No tests/builds were rerun for documentation only. Read DATABASE_DESIGN.md and OFFLINE_MAP_IMPLEMENTATION_GUIDE.md alongside this contract. Groups/safety/session-management APIs exist even where Flutter does not yet consume them. Existing feature flags and schema guards must be respected; commented guard calls in Program.cs are an existing startup risk, not a change made for this document.
