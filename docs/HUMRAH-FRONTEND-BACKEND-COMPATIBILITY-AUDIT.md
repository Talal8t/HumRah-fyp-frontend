# HumRah frontend and backend compatibility audit

28 November 2026, Asia/Karachi. Deadline: 2 December 2026. Frontend: D:/fyp. Backend: D:/fyp_Humrah, main. Inspection only: no application/source, schema, firewall, packages, fixtures, commits or pushes changed. Diagnostic cache/build output and this single report only.

## A. Executive summary

**Decision: NOT READY for a complete frontend/backend carpool demonstration.** The current frontend is a UI prototype with actual login and access-token validation. It differs materially from historical chat checkpoints describing a broadly integrated app. Current files, not those checkpoints, determine these results.

There are 32 existing screen files/classes: 18 Common, 14 Driver, zero Rider. Only TWO distinct backend operations are consumed in production lib: POST /api/auth/login and GET /api/auth/me. Backend exposes 133 documented controller operations across 26 controllers; 131 are not consumed. Most forms update local Maps/callbacks, not SQL-backed resources.

P0 blockers: main API5275 unavailable; main schema fingerprint does not match startup guard; signup drops the password and never posts an account; Rider choice is a snackbar; Driver publishing stops at Vehicle & Seats coming later; local verification marks success without backend approval; refresh/revoke sessions are missing; maps require public raster tiles and cannot use local vector PBF as currently implemented.

A reduced core demo may be possible with two experienced implementers, a stable Testing API, available Android devices and restricted scope. Completing all missing groups/safety/communication/session views plus local maps and E2E by2Dec is high-risk; not a credible solo guarantee. Figma fidelity and device responsiveness remain UNVERIFIED.

## B. Inventory and classification

Architecture: MaterialApp, Navigator/MaterialPageRoute, StatefulWidget/StatelessWidget, setState, local Maps/callbacks. Reuse it; no BLoC/Riverpod/Clean Architecture rewrite required. Central ApiConfig exists. ApiService only implements GET/POST, 10-second timeout, manual token argument; no injected HTTP client, multipart, other verbs, unified errors or refresh coordinator.

| Category | Total | COMPLETE | PARTIAL | UI ONLY | INCOMPATIBLE | BROKEN | UNVERIFIED |
|---|---:|---:|---:|---:|---:|---:|---:|
| Existing screens |32|0|2|25|3|2|0|
| Common |18|0|2|13|1|2|0|
| Driver |14|0|0|12|2|0|0|
| Rider existing |0|0|0|0|0|0|0|

All screen runtime integration is additionally UNVERIFIED, even where source proves a UI-only or incompatible action. COMPLETE requires successful runtime evidence; none meets it. BROKEN means confirmed missing/broken task flow, not necessarily a compiler error.

| Other inventory | Finding |
|---|---|
| lib Dart files |52|
| Screen files/classes |32; all statically reachable through constructor-reference graph from main|
| Reusable widgets |13|
| Models |1: Stopover(name, LatLng); no ride/booking/session API models|
| Services |3: ApiService, AuthService, SessionService|
| Config/theme/app entry |1 each|
| lib source size |14,116 split lines including terminal lines|
| Test files |1, with3 widget tests|
| Manual tools |2 Dart entrypoints; not integration proof|
| Assets |splash.svg, splashpng.png; no custom fonts declared|
| Unreferenced lib files |None detected by incoming filename-reference scan, excluding main. Does not prove every branch works|
| Duplicate screen classes |None detected; repeated local state/image/map handling exists|
| Dependencies |8 non-Flutter packages; cupertino_icons/flutter_svg have no current lib imports|

Inline map Scaffold routes and StopoverSheet are supporting views, not extra completed screens. Missing surfaces are listed separately in G.

## C. Screen-by-screen audit

Paths are relative to D:/fyp/. Every row has a source UI and incoming static navigation. Static reachability does not certify actual buttons, forms, back stacks or persisted actions. P0 = required core journey, P1 = supporting features, P2 = polish.

| Screen / mode | Actual file | Status | UI/navigation/buttons and data | API/request-response compatibility and correction | Priority |
|---|---|---|---|---|---|
|account_verification_screen / Common|lib/Screens/Common/account_verification_screen.dart|UI ONLY|Constructor contact status; safety placeholder; static path present, runtime UNVERIFIED|GET profile flags; no format-only verification; no API exists except Login/Splash|P1|
|add_change_phone_screen / Common|lib/Screens/Common/add_change_phone_screen.dart|UI ONLY|Local phone validator; returns verified=true; static path present, runtime UNVERIFIED|newPhoneNumber + currentPassword; server status; no API exists except Login/Splash|P1|
|add_edit_emergency_contact_screen / Common|lib/Screens/Common/add_edit_emergency_contact_screen.dart|UI ONLY|Local form/duplicate list; returns name/phone/isPrimary; static path present, runtime UNVERIFIED|contactName/phoneNumber/relationship + server contactId; primary PATCH; no API exists except Login/Splash|P1|
|change_email_screen / Common|lib/Screens/Common/change_email_screen.dart|UI ONLY|Local email validator; returns verified=true; static path present, runtime UNVERIFIED|newEmail/currentPassword, consume result and refetch profile; no API exists except Login/Splash|P1|
|change_password_screen / Common|lib/Screens/Common/change_password_screen.dart|UI ONLY|Validation-success notice explicitly says no backend; static path present, runtime UNVERIFIED|Actual change-password DTO and session revocation; no API exists except Login/Splash|P1|
|choosemode / Common|lib/Screens/Common/choosemode.dart|BROKEN|Driver opens home; Rider only snackbar; static path present, runtime UNVERIFIED|Rider destination + GET/PUT mode; handle active-journey409; no API exists except Login/Splash|P0|
|contact_information_screen / Common|lib/Screens/Common/contact_information_screen.dart|UI ONLY|Local phone/contacts; email result ignored; static path present, runtime UNVERIFIED|Profile/contacts reads and persistent edits; no invented flags; no API exists except Login/Splash|P1|
|edit_personal_information_screen / Common|lib/Screens/Common/edit_personal_information_screen.dart|UI ONLY|Local validator/discard guard/result pop; static path present, runtime UNVERIFIED|PUT personal, use actual bounds and saved response; no API exists except Login/Splash|P1|
|emergency_contacts_screen / Common|lib/Screens/Common/emergency_contacts_screen.dart|UI ONLY|Local CRUD/primary; truncates initial list to3; static path present, runtime UNVERIFIED|Server CRUD and IDs; preserve legacy excess contacts for correction; no API exists except Login/Splash|P1|
|loginscreen / Common|lib/Screens/Common/loginscreen.dart|PARTIAL|Real login/loading/errors; forgot-password empty; static path present, runtime UNVERIFIED|Initial shape matches; store full session and refresh/revoke; no API exists except Login/Splash|P0|
|personalinformationscreen / Common|lib/Screens/Common/personalinformationscreen.dart|UI ONLY|Local data/edit result; mixed-case import; static path present, runtime UNVERIFIED|Read profile and persist edits; normalize import case; no API exists except Login/Splash|P1|
|profilescreen / Common|lib/Screens/Common/profilescreen.dart|UI ONLY|Constructor identity; local verification, empty child data; static path present, runtime UNVERIFIED|MyProfileDto/photo/contacts/eligibility, refresh after edits; no API exists except Login/Splash|P1|
|profilesetup / Common|lib/Screens/Common/profilesetup.dart|BROKEN|Validates then opens mode; no signup/password input; static path present, runtime UNVERIFIED|Carry complete signup draft; POST signup and special201 handling; no API exists except Login/Splash|P0|
|safety_security_screen / Common|lib/Screens/Common/safety_security_screen.dart|UI ONLY|Security navigation/local contacts; safety placeholder; static path present, runtime UNVERIFIED|Account APIs and distinct SOS/share/report functions; no API exists except Login/Splash|P1|
|selectregistration / Common|lib/Screens/Common/selectregistration.dart|UI ONLY|Email/phone selector opens signup; static path present, runtime UNVERIFIED|Carry identity mode into actual signup; no API exists except Login/Splash|P0|
|setpassword / Common|lib/Screens/Common/setpassword.dart|INCOMPATIBLE|8-character/equality only; password discarded on navigation; static path present, runtime UNVERIFIED|Carry draft; Identity upper/lower/digit/symbol rules; no API exists except Login/Splash|P0|
|signup / Common|lib/Screens/Common/signup.dart|UI ONLY|Nonempty identifier check and next page; static path present, runtime UNVERIFIED|Validate selected identity type; actual signup draft; no API exists except Login/Splash|P0|
|splash / Common|lib/Screens/Common/splash.dart|PARTIAL|Animation end checks access token; unavailable retry; static path present, runtime UNVERIFIED|No refresh/recovery; add controlled test fixtures and restore server state; no API exists except Login/Splash|P0|
|add_edit_vehicle_screen / Driver|lib/Screens/Driver/add_edit_vehicle_screen.dart|UI ONLY|Local fields/photo paths; returns local vehicle map; static path present, runtime UNVERIFIED|VehicleType, IDs, rowVersion and DTO names; motorcycle=1; upload; no API exists except Login/Splash|P1|
|driverhome / Driver|lib/Screens/Driver/driverhome.dart|INCOMPATIBLE|One-shot GPS; sample identity; local verified guard; no geocoding; static path present, runtime UNVERIFIED|Real eligibility/location/route and publish/active-ride navigation; no API exists except Login/Splash|P0|
|driverroutestopover / Driver|lib/Screens/Driver/driverroutestopover.dart|UI ONLY|Local stops CRUD/reorder; Continue is placeholder; static path present, runtime UNVERIFIED|Road route/corridor, vehicle/seats/schedule/preferences/publish; no API exists except Login/Splash|P0|
|driververification / Driver|lib/Screens/Driver/driververification.dart|INCOMPATIBLE|Local three steps/photos; final pop true; static path present, runtime UNVERIFIED|Actual multipart submit/status; backend eligibility; no API exists except Login/Splash|P0|
|driver_activity_ratings_screen / Driver|lib/Screens/Driver/driver_activity_ratings_screen.dart|UI ONLY|Empty constructor lists; PascalCase local keys; static path present, runtime UNVERIFIED|Activity overview + camelCase history/status and rating DTO; no API exists except Login/Splash|P1|
|driver_documents_screen / Driver|lib/Screens/Driver/driver_documents_screen.dart|UI ONLY|Local paths/licence metadata/callbacks; static path present, runtime UNVERIFIED|Metadata and authorized files; vehicle-specific documents; no API exists except Login/Splash|P1|
|driver_document_photo_screen / Driver|lib/Screens/Driver/driver_document_photo_screen.dart|UI ONLY|Camera/gallery, local Image.file/result; static path present, runtime UNVERIFIED|Type/size validation, upload bytes, private response; no API exists except Login/Splash|P1|
|driver_ride_history_screen / Driver|lib/Screens/Driver/driver_ride_history_screen.dart|UI ONLY|Empty constructor list/PascalCase RideStatus; static path present, runtime UNVERIFIED|history[].status, IDs/date/origin/destination from actual response; no API exists except Login/Splash|P1|
|driver_verification_status_screen / Driver|lib/Screens/Driver/driver_verification_status_screen.dart|UI ONLY|Parent Boolean/date; empty default document screen; static path present, runtime UNVERIFIED|Fetch actual status/documents, preserve lifecycle; no API exists except Login/Splash|P1|
|driving_preferences_screen / Driver|lib/Screens/Driver/driving_preferences_screen.dart|UI ONLY|Local optional preference map, empty state; static path present, runtime UNVERIFIED|Read/write actual catalog-backed values; no API exists except Login/Splash|P1|
|edit_driving_preferences_screen / Driver|lib/Screens/Driver/edit_driving_preferences_screen.dart|UI ONLY|Returns detour/bags/quiet local settings; static path present, runtime UNVERIFIED|preferences[{preferenceId,booleanValue,numberValue}]; detour/luggage distinct ride fields; no API exists except Login/Splash|P1|
|my_vehicles_screen / Driver|lib/Screens/Driver/my_vehicles_screen.dart|UI ONLY|Temporary empty list/local add and edit; static path present, runtime UNVERIFIED|Actual owner vehicles/state/rowVersion/backend CRUD; no API exists except Login/Splash|P1|
|vehicle_details_screen / Driver|lib/Screens/Driver/vehicle_details_screen.dart|UI ONLY|Local map/photo editing callbacks; static path present, runtime UNVERIFIED|Actual detail/edit/state operations and current rowVersion; no API exists except Login/Splash|P1|
|vehicle_photos_screen / Driver|lib/Screens/Driver/vehicle_photos_screen.dart|UI ONLY|Requires3 selected photos, returns paths; static path present, runtime UNVERIFIED|VehicleId-associated upload and authorized private retrieval; no API exists except Login/Splash|P1|

### Validation, loading, error, empty and data states for every screen

Local empty-text detection does not prove an API empty-state implementation. “No API” means network loading/error/unauthorized handling is missing, even when local validation messages exist.

| File | Validation | Loading | Error | Empty/default | Data source |
|---|---|---|---|---|---|
|account_verification_screen.dart|No form / child form|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|add_change_phone_screen.dart|Local validators; server rules incomplete|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|add_edit_emergency_contact_screen.dart|Local validators; server rules incomplete|No API loading|No network handling|Local/default handling|Local maps/constructor/file paths/static UI|
|change_email_screen.dart|Local validators; server rules incomplete|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|change_password_screen.dart|Local validators; server rules incomplete|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|choosemode.dart|No form / child form|No API loading|Local messages only|Not established / N/A|Local maps/constructor/file paths/static UI|
|contact_information_screen.dart|No form / child form|No API loading|No network handling|Local/default handling|Local maps/constructor/file paths/static UI|
|edit_personal_information_screen.dart|Local validators; server rules incomplete|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|emergency_contacts_screen.dart|No form / child form|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|loginscreen.dart|Basic length/nonempty checks|Present|Generic/unavailable, no refresh|Local/default handling|Real auth probe only|
|personalinformationscreen.dart|No form / child form|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|profilescreen.dart|No form / child form|No API loading|Local messages only|Not established / N/A|Local maps/constructor/file paths/static UI|
|profilesetup.dart|Local validators; server rules incomplete|No API loading|No network handling|Local/default handling|Local maps/constructor/file paths/static UI|
|safety_security_screen.dart|No form / child form|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|selectregistration.dart|No form / child form|No API loading|No network handling|Not established / N/A|Local maps/constructor/file paths/static UI|
|setpassword.dart|Basic length/nonempty checks|No API loading|No network handling|Not established / N/A|Local maps/constructor/file paths/static UI|
|signup.dart|Basic length/nonempty checks|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|splash.dart|No form / child form|Present|Generic/unavailable, no refresh|Not established / N/A|Real auth probe only|
|add_edit_vehicle_screen.dart|Local validators; server rules incomplete|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|driverhome.dart|No form / child form|No API loading|Local messages only|Not established / N/A|Sample identity/local eligibility/GPS|
|driverroutestopover.dart|No form / child form|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|driververification.dart|Local validators; server rules incomplete|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|driver_activity_ratings_screen.dart|No form / child form|No API loading|No network handling|Local/default handling|Local maps/constructor/file paths/static UI|
|driver_documents_screen.dart|No form / child form|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|driver_document_photo_screen.dart|No form / child form|No API loading|Local messages only|Local/default handling|Local maps/constructor/file paths/static UI|
|driver_ride_history_screen.dart|No form / child form|No API loading|No network handling|Local/default handling|Local maps/constructor/file paths/static UI|
|driver_verification_status_screen.dart|No form / child form|No API loading|Local messages only|Not established / N/A|Local maps/constructor/file paths/static UI|
|driving_preferences_screen.dart|No form / child form|No API loading|No network handling|Not established / N/A|Local maps/constructor/file paths/static UI|
|edit_driving_preferences_screen.dart|No form / child form|No API loading|No network handling|Not established / N/A|Local maps/constructor/file paths/static UI|
|my_vehicles_screen.dart|No form / child form|No API loading|No network handling|Local/default handling|Local maps/constructor/file paths/static UI|
|vehicle_details_screen.dart|No form / child form|No API loading|No network handling|Local/default handling|Local maps/constructor/file paths/static UI|
|vehicle_photos_screen.dart|No form / child form|No API loading|Local messages only|Not established / N/A|Local maps/constructor/file paths/static UI|

Profile header is an icon avatar, not actual profile-photo retrieval. Existing local image selection is not backend document persistence.

## D. API compatibility matrix

Exhaustive production-lib call sites: TWO. ApiService wrappers are not additional endpoints. Lowercase auth paths are accepted by ASP.NET route matching.

| Frontend screen/service | Method | Frontend endpoint | Actual backend endpoint | Request compatibility | Response compatibility | Status | Correction |
|---|---|---|---|---|---|---|---|
|Login / services/auth_service.dart:27|POST|/api/auth/login|AuthController.Login /api/Auth/login|identifier/password JSON legal; optional deviceLabel omitted|accessToken legal, refreshToken/sessionId/sessionExpiresAt ignored|PARTIAL; source-shape compatible, main runtime BLOCKED|Secure full session, single-flight refresh/revoke|
|Splash / services/session_service.dart:47|GET|/api/auth/me|AuthController.GetCurrentUser /api/Auth/me|Bearer header legal, no body|Uses200/401 status only; legal probe|PARTIAL; no renewal|Refresh eligible session before deleting token, recover profile/mode/commitments|

Diagnostic-only tool/lecture17_api_test.dart calls GET auth/me, intentionally nonexistent GET /api/lecture17-not-found (expected404), POST login {} (expected400). It prints statuses/title, not secrets; not run against unavailable main. tool/lecture18_session_test.dart is a manual screen with its own secure-storage key; not an automated refresh/replay suite. Neither counts toward production API breadth.

The shared client does not normalize ProblemDetails/field errors, business message, empty401/404/204,409 state/concurrency,410 share expiry,429 throttle or503 unavailable. Login handles200/400/401 and otherwise reports generic failure. Missing verbs/multipart prevent many requests entirely.

**Expected business results are not integration defects:**400 invalid fields;401 absent/expired/revoked JWT;403/404 forbidden/hidden resources;409 fare/capacity/version/duplicates;410 expired/revoked share;429 throttling;503 feature/dependency unavailable.500 is unexpected/server failure. Disconnected forms do not currently emit those requests; predicted400/409 from posting local Maps unchanged are latent, not observed HTTP failures.

### Every backend operation and frontend coverage

Controller route extraction was cross-checked with actual current controllers. DTOs/service responses were examined for consumed auth contracts and local-to-server adapters. For unconsumed operations there is no Flutter serializer/parser to certify. This list is not runtime verification.

| Method/path | Controller action | Frontend support | Priority |
|---|---|---|---|
|POST /api/Auth/signup|AuthController.Signup|NOT CONSUMED|P0|
|GET /api/Auth/me|AuthController.GetCurrentUser|PARTIAL|P0|
|POST /api/Auth/login|AuthController.Login|PARTIAL|P0|
|POST /api/auth/refresh|AuthSessionsController.Refresh|NOT CONSUMED|P1|
|GET /api/auth/sessions|AuthSessionsController.List|NOT CONSUMED|P1|
|POST /api/auth/logout|AuthSessionsController.Logout|NOT CONSUMED|P1|
|POST /api/auth/logout-all|AuthSessionsController.LogoutAll|NOT CONSUMED|P1|
|DELETE /api/auth/sessions/{sessionId}|AuthSessionsController.Revoke|NOT CONSUMED|P1|
|POST /api/auth/recovery-code|AuthSessionsController.Generate|NOT CONSUMED|P1|
|POST /api/auth/recovery/reset|AuthSessionsController.Reset|NOT CONSUMED|P1|
|POST /api/bookings/requests/{requestId}/accept|BookingController.AcceptRequest|NOT CONSUMED|P0|
|GET /api/bookings|BookingController.GetMyBookings|NOT CONSUMED|P0|
|GET /api/bookings/{bookingId}|BookingController.GetBooking|NOT CONSUMED|P0|
|PATCH /api/bookings/{bookingId}/cancel|BookingController.CancelBooking|NOT CONSUMED|P0|
|GET /api/driver/documents|DriverDocumentsController.GetMyDocuments|NOT CONSUMED|P1|
|GET /api/driver/documents/{documentId}|DriverDocumentsController.GetDocumentById|NOT CONSUMED|P1|
|GET /api/driver/documents/{documentId}/file|DriverDocumentsController.GetDocumentFile|NOT CONSUMED|P1|
|POST /api/driver/rides|DriverRideController.PublishRide|NOT CONSUMED|P0|
|GET /api/driver/rides|DriverRideController.GetMyRides|NOT CONSUMED|P0|
|GET /api/driver/rides/{rideId}|DriverRideController.GetRideById|NOT CONSUMED|P0|
|PUT /api/driver/rides/{rideId}|DriverRideController.UpdateRide|NOT CONSUMED|P0|
|PATCH /api/driver/rides/{rideId}/cancel|DriverRideController.CancelRide|NOT CONSUMED|P0|
|GET /api/driver/vehicles|DriverVehiclesController.GetMyVehicles|NOT CONSUMED|P1|
|GET /api/driver/vehicles/{vehicleId}|DriverVehiclesController.GetVehicleById|NOT CONSUMED|P1|
|PUT /api/driver/vehicles/{vehicleId}|DriverVehiclesController.UpdateVehicle|NOT CONSUMED|P1|
|POST /api/driver/vehicles|DriverVehiclesController.Register|NOT CONSUMED|P1|
|POST /api/driver/vehicles/{vehicleId}/{operation}|DriverVehiclesController.ChangeState|NOT CONSUMED|P1|
|GET /api/driver/vehicles/{vehicleId}/documents|DriverVehiclesController.Documents|NOT CONSUMED|P1|
|POST /api/driver/vehicles/{vehicleId}/documents|DriverVehiclesController.UploadDocument|NOT CONSUMED|P1|
|POST /api/driver-verification/submit|DriverVerificationController.Submit|NOT CONSUMED|P1|
|GET /api/driver-verification/status|DriverVerificationController.GetStatus|NOT CONSUMED|P1|
|POST /api/groups|GroupsController.Create|NOT CONSUMED|P1|
|GET /api/groups|GroupsController.Mine|NOT CONSUMED|P1|
|GET /api/groups/{groupId}|GroupsController.Get|NOT CONSUMED|P1|
|PUT /api/groups/{groupId}|GroupsController.Update|NOT CONSUMED|P1|
|POST /api/groups/{groupId}/leave|GroupsController.Leave|NOT CONSUMED|P1|
|DELETE /api/groups/{groupId}/members/{memberUserId}|GroupsController.Remove|NOT CONSUMED|P1|
|POST /api/groups/{groupId}/deactivate|GroupsController.Deactivate|NOT CONSUMED|P1|
|POST /api/groups/{groupId}/invitations|GroupsController.Invite|NOT CONSUMED|P1|
|GET /api/groups/invitations|GroupsController.Invitations|NOT CONSUMED|P1|
|POST /api/groups/invitations/{invitationId}/accept|GroupsController.Accept|NOT CONSUMED|P1|
|POST /api/groups/invitations/{invitationId}/reject|GroupsController.Reject|NOT CONSUMED|P1|
|POST /api/groups/{groupId}/routes|GroupsController.CreateRoute|NOT CONSUMED|P1|
|GET /api/groups/{groupId}/routes|GroupsController.Routes|NOT CONSUMED|P1|
|POST /api/groups/{groupId}/routes/{routeId}/deactivate|GroupsController.DeactivateRoute|NOT CONSUMED|P1|
|POST /api/groups/{groupId}/schedules|GroupsController.CreateSchedule|NOT CONSUMED|P1|
|GET /api/groups/{groupId}/schedules|GroupsController.Schedules|NOT CONSUMED|P1|
|POST /api/groups/{groupId}/schedules/{scheduleId}/deactivate|GroupsController.DeactivateSchedule|NOT CONSUMED|P1|
|GET /api/groups/{groupId}/schedules/{scheduleId}/occurrences|GroupsController.Occurrences|NOT CONSUMED|P1|
|POST /api/safety/rides/{rideId}/shares|JourneySharingController.Create|NOT CONSUMED|P1|
|GET /api/safety/shares|JourneySharingController.List|NOT CONSUMED|P1|
|DELETE /api/safety/shares/{shareId}|JourneySharingController.Revoke|NOT CONSUMED|P1|
|POST /api/safety/shared-journeys/read|JourneySharingController.Read|NOT CONSUMED|P1|
|GET /journey-share|JourneySharingController.Viewer|NOT CONSUMED|P1|
|GET /api/locations/search|LocationsController.Search|NOT CONSUMED|P0|
|GET /api/locations/reverse|LocationsController.ReverseGeocode|NOT CONSUMED|P0|
|GET /api/notifications|NotificationController.Get|NOT CONSUMED|P1|
|GET /api/notifications/unread-count|NotificationController.GetUnreadCount|NOT CONSUMED|P1|
|GET /api/notifications/{id}|NotificationController.GetById|NOT CONSUMED|P1|
|PATCH /api/notifications/{id}/acknowledge|NotificationController.Acknowledge|NOT CONSUMED|P1|
|PATCH /api/notifications/{id}/read|NotificationController.MarkRead|NOT CONSUMED|P1|
|PATCH /api/notifications/read-all|NotificationController.MarkAllRead|NOT CONSUMED|P1|
|POST /api/rides/{rideId}/tracking/pickup-eta/refresh|PickupEtaController.Refresh|NOT CONSUMED|P1|
|GET /api/rides/{rideId}/tracking/pickup-eta|PickupEtaController.Get|NOT CONSUMED|P1|
|POST /api/rides/{rideId}/tracking/driver-stops/{stopId}/complete|PickupEtaController.CompleteDriverStop|NOT CONSUMED|P1|
|GET /api/profile/rider/activity|ProfileActivityController.GetRiderActivity|NOT CONSUMED|P1|
|GET /api/profile/driver/activity|ProfileActivityController.GetDriverActivity|NOT CONSUMED|P1|
|GET /api/Profile/me|ProfileController.GetMyProfile|NOT CONSUMED|P1|
|GET /api/Profile/mode|ProfileController.GetMode|NOT CONSUMED|P1|
|PUT /api/Profile/mode|ProfileController.UpdateMode|NOT CONSUMED|P1|
|PUT /api/Profile/personal|ProfileController.UpdatePersonalInfo|NOT CONSUMED|P1|
|GET /api/Profile/emergency-contacts|ProfileController.GetEmergencyContacts|NOT CONSUMED|P1|
|POST /api/Profile/emergency-contacts|ProfileController.AddEmergencyContact|NOT CONSUMED|P1|
|PUT /api/Profile/emergency-contacts/{contactId}|ProfileController.UpdateEmergencyContact|NOT CONSUMED|P1|
|DELETE /api/Profile/emergency-contacts/{contactId}|ProfileController.DeleteEmergencyContact|NOT CONSUMED|P1|
|PATCH /api/Profile/emergency-contacts/{contactId}/primary|ProfileController.SetPrimaryEmergencyContact|NOT CONSUMED|P1|
|PUT /api/Profile/email|ProfileController.UpdateEmail|NOT CONSUMED|P1|
|PUT /api/Profile/phone|ProfileController.UpdatePhoneNumber|NOT CONSUMED|P1|
|POST /api/Profile/email|ProfileController.AddEmail|NOT CONSUMED|P1|
|POST /api/Profile/phone|ProfileController.AddPhone|NOT CONSUMED|P1|
|PUT /api/Profile/password|ProfileController.ChangePassword|NOT CONSUMED|P1|
|PUT /api/Profile/photo|ProfileController.UploadProfilePhoto|NOT CONSUMED|P1|
|GET /api/Profile/photo|ProfileController.GetProfilePhoto|NOT CONSUMED|P1|
|GET /api/Profile/rider/preferences|ProfileController.GetRiderPreferences|NOT CONSUMED|P1|
|PUT /api/Profile/rider/preferences|ProfileController.SaveRiderPreferences|NOT CONSUMED|P1|
|GET /api/Profile/driver/preferences|ProfileController.GetDriverPreferences|NOT CONSUMED|P1|
|PUT /api/Profile/driver/preferences|ProfileController.SaveDriverPreferences|NOT CONSUMED|P1|
|GET /api/rides/{rideId}/lifecycle|RideLifecycleController.GetState|NOT CONSUMED|P0|
|POST /api/rides/{rideId}/lifecycle/start|RideLifecycleController.Start|NOT CONSUMED|P0|
|POST /api/rides/{rideId}/lifecycle/complete|RideLifecycleController.Complete|NOT CONSUMED|P0|
|POST /api/rides/{rideId}/lifecycle/bookings/{bookingId}/arrive|RideLifecycleController.Arrive|NOT CONSUMED|P0|
|POST /api/rides/{rideId}/lifecycle/bookings/{bookingId}/pickup|RideLifecycleController.Pickup|NOT CONSUMED|P0|
|POST /api/rides/{rideId}/lifecycle/bookings/{bookingId}/drop-off|RideLifecycleController.Dropoff|NOT CONSUMED|P0|
|POST /api/rides/{rideId}/lifecycle/bookings/{bookingId}/no-show|RideLifecycleController.NoShow|NOT CONSUMED|P0|
|GET /api/matching/rider/{tripPlanId}/rides|RideMatchingController.FindRides|NOT CONSUMED|P0|
|GET /api/matching/driver/{rideId}/riders|RideMatchingController.FindRiders|NOT CONSUMED|P0|
|GET /api/messages/conversations|RideMessagingController.GetConversations|NOT CONSUMED|P1|
|GET /api/messages/rides/{rideId}/bookings/{bookingId}|RideMessagingController.GetMessages|NOT CONSUMED|P1|
|POST /api/messages/rides/{rideId}/bookings/{bookingId}|RideMessagingController.Send|NOT CONSUMED|P1|
|PATCH /api/messages/rides/{rideId}/bookings/{bookingId}/read|RideMessagingController.MarkRead|NOT CONSUMED|P1|
|POST /api/rides/{rideId}/tracking/navigation/process|RideNavigationController.Process|NOT CONSUMED|P1|
|GET /api/rides/{rideId}/tracking/navigation|RideNavigationController.Get|NOT CONSUMED|P1|
|GET /api/ratings/bookings/{bookingId}/mine|RideRatingsController.GetMyRatingStatus|NOT CONSUMED|P1|
|POST /api/ratings/bookings/{bookingId}|RideRatingsController.SubmitRating|NOT CONSUMED|P1|
|POST /api/ride-requests|RideRequestController.Create|NOT CONSUMED|P0|
|GET /api/ride-requests|RideRequestController.GetMyRequests|NOT CONSUMED|P0|
|GET /api/ride-requests/{requestId}|RideRequestController.GetById|NOT CONSUMED|P0|
|GET /api/ride-requests/{requestId}/preview|RideRequestController.Preview|NOT CONSUMED|P0|
|PATCH /api/ride-requests/{requestId}/reject|RideRequestController.Reject|NOT CONSUMED|P0|
|PATCH /api/ride-requests/{requestId}/cancel|RideRequestController.Cancel|NOT CONSUMED|P0|
|POST /api/rider/trip-plans|RiderTripPlanController.CreateTripPlan|NOT CONSUMED|P0|
|GET /api/rider/trip-plans|RiderTripPlanController.GetMyTripPlans|NOT CONSUMED|P0|
|GET /api/rider/trip-plans/{tripPlanId}|RiderTripPlanController.GetTripPlanById|NOT CONSUMED|P0|
|PUT /api/rider/trip-plans/{tripPlanId}|RiderTripPlanController.UpdateTripPlan|NOT CONSUMED|P0|
|PATCH /api/rider/trip-plans/{tripPlanId}/cancel|RiderTripPlanController.CancelTripPlan|NOT CONSUMED|P0|
|PUT /api/rides/{rideId}/tracking/sharing|RideTrackingController.SetSharing|NOT CONSUMED|P1|
|POST /api/rides/{rideId}/tracking/location|RideTrackingController.UpdateLocation|NOT CONSUMED|P1|
|GET /api/rides/{rideId}/tracking|RideTrackingController.GetTracking|NOT CONSUMED|P1|
|POST /api/routing/routes|RoutingController.GetRoutes|NOT CONSUMED|P0|
|POST /api/safety/rides/{rideId}/sos|SafetyController.Sos|NOT CONSUMED|P1|
|POST /api/safety/rides/{rideId}/issues|SafetyController.Report|NOT CONSUMED|P1|
|GET /api/safety/issues|SafetyController.MyIssues|NOT CONSUMED|P1|
|GET /api/profile/saved-locations|SavedPlacesController.Locations|NOT CONSUMED|P1|
|GET /api/profile/saved-locations/{id}|SavedPlacesController.Location|NOT CONSUMED|P1|
|POST /api/profile/saved-locations|SavedPlacesController.CreateLocation|NOT CONSUMED|P1|
|PUT /api/profile/saved-locations/{id}|SavedPlacesController.UpdateLocation|NOT CONSUMED|P1|
|DELETE /api/profile/saved-locations/{id}|SavedPlacesController.DeleteLocation|NOT CONSUMED|P1|
|GET /api/profile/saved-routes|SavedPlacesController.Routes|NOT CONSUMED|P1|
|GET /api/profile/saved-routes/{id}|SavedPlacesController.RouteById|NOT CONSUMED|P1|
|POST /api/profile/saved-routes|SavedPlacesController.CreateRoute|NOT CONSUMED|P1|
|PUT /api/profile/saved-routes/{id}|SavedPlacesController.UpdateRoute|NOT CONSUMED|P1|
|DELETE /api/profile/saved-routes/{id}|SavedPlacesController.DeleteRoute|NOT CONSUMED|P1|
|GET /api/tiles/{zoom}/{x}/{y}.pbf|TilesController.GetTile|NOT CONSUMED|P1|

## E. Backend feature coverage

| Backend feature | Frontend support | Compatibility / missing work | Priority |
|---|---|---|---|
| Signup |Local multi-page flow|No POST; password lost; requiresLogin special201 not handled|P0|
| Login and JWT |Real request + secure access token|Initial JSON shape legal; full session incomplete|P0|
| Refresh/sessions/recovery/logout |Access-token deletion only|No refresh storage/rotation/single-flight/session list/revoke/recovery/server logout|P0 refresh/logout; P1 supporting views|
| Profile/contacts |Local forms|No reads/writes/photo/private file or primary API; preserve mandatory contact|P1; signup contact P0|
| Mode |Local choice|No server mode, Rider route absent|P0|
| Verification |Image checklist/local success|No multipart/status/DB eligibility|P0|
| Vehicles |Local Maps/photos|No server IDs/type/state/rowVersion/documents/reverification|P0 vehicle selection; P1 full CRUD|
| Preferences |Local detour/bags/quiet|No catalog IDs/BooleanValue/NumberValue; strict/flexible Rider UI missing|P1|
| Mapping/geocoding/routing |Public tiles, GPS/map taps|Local vector rendering and backend location/OSRM calls missing|P0|
| Driver publication |Stops UI only|No vehicle/seats/schedule/preferences/public/group visibility or POST|P0|
| Rider planning/matching |No Rider views|Actual plan, match detail and server quote missing|P0|
| Requests/booking |No views/services|Fare commitment, accept/reject, IDs/seats/version/cancel/rebook missing|P0|
| Lifecycle |No views/services|Start/arrive/pickup/drop-off/no-show/complete absent|P0|
| GPS/ETA/navigation |One local location fix|No sharing/sample upload, lifecycle cleanup, ETA or deviation processing|P0 basic tracking; P1 full guidance|
| Activity/ratings |Driver default empty local views|Overview/camelCase adapters, actual history and eligible ratings missing|P1; demo history P0|
| SignalR |No client|JWT, refresh/reconnect, revocation, RealtimeChanged->REST resync missing|P1|
| Messages/notifications |Drawer labels only|Stable UUID, history/pagination/read/unread/ack APIs missing|P1|
| Groups |Drawer label only|Create/membership/invites/routes/schedules/occurrences/visibility missing|P1|
| Saved locations/routes |No service/views|Owner CRUD/limits/stopovers missing|P1|
| Safety/SOS/share/issues |Security/account page only|Journey safety UI, UUID, own contacts, report/share/revoke/consent missing|P1|

## F. Critical incompatibilities with source evidence

Paths below are relative to D:/fyp/ unless explicitly backend. Line numbers reflect this inspection. Disconnected forms do not currently emit invalid requests: predicted errors are **latent**, not observed API failures.

1. **P0 signup bypass:** Screens/Common/profilesetup.dart:65 validates and navigates to mode selection. setpassword.dart:266 passes only identifier/useEmail, losing password/confirmation. Backend AuthController.Signup requires emailAddress and/or phoneNumber, password, confirmPassword, fullName, gender, emergencyContacts. Fix: a simple registration draft shared through existing pages, actual signup, handling200 and201 accountCreated/requiresLogin. Never repeat signup after account creation if only session issuance failed.
2. **P0 session contract:** services/auth_service.dart:38-47 parses accessToken only. session_service.dart:56 clears it on401. Backend also returns refreshToken, sessionId, sessionExpiresAt and uses session-bound JWTs. Fix: secure full-session persistence, one in-flight refresh and atomic rotated-token replacement; do not retry a consumed token blindly. SessionExpiresAt is not access-token expiry. Existing secure storage is a positive foundation, not plaintext storage.
3. **P0 logout:** widgets/drawer.dart:60 deletes local token only. Backend POST /api/auth/logout revokes current sid; logout-all and DELETE sessions/{id} exist. No server revocation, all-device UI, or SignalR disconnect. Implement explicit server/logout availability policy; do not claim a local clear revoked other devices.
4. **P0 mode/Rider:** choosemode.dart:117 only shows Rider Home snackbar; Driver navigation has no PUT /api/Profile/mode. Expected:204,400 unsupported,409 actual active started participation. Existing future rides/requests do not block switching. Keep commitments; ownership is independent of selected mode.
5. **P0 verification authority:** driververification.dart:219 returns true locally; driverhome.dart:409 and profilescreen.dart:65 set local verified. No files/vehicle/verification persist. Expected multipart /api/driver-verification/submit and status/eligibility reads. Map driverPhoto->IdentityPhoto, licenseFront->DrivingLicenseImage, registrationDocument->VehicleRegistrationDocument and front/rear/side photo fields. Existing licence-back UI is extra; DTO has one DrivingLicenseImage, not a separate LicenseBack. Read backend result before showing success.
6. **P0 publish dead end:** driverroutestopover.dart:548-552 only announces Vehicle & Seats coming later. DriverHome onPickupChanged/onDestinationChanged:93-105 clear coordinates without lookup; canOfferRide checks text. Fix: backend geocoding, selected road geometry/corridor, vehicle/seats/departure/preferences and real publish. No independent Flutter matching/fare algorithm exists; keep calculations server-side when integrating.
7. **P0 offline maps:** widgets/osmmap.dart:72 and routemap.dart:61 fetch https://tile.openstreetmap.org PNGs. Backend /api/tiles returns vector PBF. A URL swap into raster TileLayer is insufficient; implement compatible local vector style/glyph/sprite pipeline. RouteMap has markers only, no OSRM road polyline. Default Rawalpindi center is viewport fallback, not a claimed GPS fix.
8. **P0 connection:** config/api_config.dart:6 defaults http://127.0.0.1:5275; Android debug allows loopback cleartext only. Phone localhost is phone, and backend redirects non-loopback HTTP to HTTPS. Testing5285 is loopback-bound. Use approved desktop SSH tunnel or trusted phone HTTPS gateway/VPN; no network/certificate/firewall changes performed here.
9. **P0 main startup:** actual live main fingerprint differs from Infrastructure/MainDatabaseSchemaGuard.cs expected hash (read-only comparison confirmed). Earlier schema inspection found sysdiagrams support table; not proven to be the only delta. Owner must inspect complete metadata change and decide support-object handling without blindly changing hashes/dropping guards. Main5275 is currently unavailable; listener absence alone does not establish why it stopped. No backend fix authorized/performed in this audit.
10. **P1 vehicle map/constraints:** add_edit_vehicle_screen.dart:257 returns year,registration,capacity,photos rather than modelYear,registrationNumber,passengerCapacity and real vehicleId/vehicleType/rowVersion. Backend edits/state/re-registration require concurrency rules; motorcycle supports1 passenger. Current generic1-20 validation misses motorcycle policy; year validator:151 rejects next-year models although service permits currentYear+1. Existing local duplicate comparison does not replace normalized SQL uniqueness. Posting raw local map would cause latent400/409.
11. **P1 emergency contacts:** add_edit_emergency_contact_screen.dart:124 uses name/phone/isPrimary; backend requires contactName/phoneNumber/relationship and separate primary PATCH. Retain server contactId. emergency_contacts_screen.dart:36 uses take(3), hiding legacy excess contacts that must remain correctable/removable. Do not discard those rows in a future adapter.
12. **P1 email/phone flags:** add_change_phone_screen.dart:92 and change_email_screen.dart:67 fabricate verified=true. Actual DTOs require currentPassword plus newPhoneNumber/newEmail and return204; profile owns confirmation state. ContactInformation email action:160 does not consume edited result. Add required authentication fields and refetch persisted profile; no email/SMS verification service should be invented.
13. **P1 password and form validation:** setpassword.dart:47 only length/equality; change_password_screen.dart:54-60 only letter+digit. Backend Program.cs:113-117 Identity requires8/upper/lower/digit/symbol. ChangePasswordDto fields: currentPassword,newPassword,confirmPassword. ProfileSetup gender dropdown lacks required validation despite required signup gender; optional secondary contact lacks type checks when nonempty. Signup identifier only nonempty. Align these rules; do not weaken backend.
14. **P1 activity shape:** driver_activity_ratings_screen.dart:27/38 and driver_ride_history_screen.dart:15 read RideStatus/Score/ReviewText. Backend ActivityOverviewDto returns an object with history[].status, origin,destination,departureTime and receivedRatings[].score/reviewText. Add explicit adapter and use backend counts/average; current constructor defaults are empty, not fetched data.
15. **P1 preferences:** edit_driving_preferences_screen.dart:62 returns detourToleranceKm/smallBagsAllowed/quietRidePreferred. Actual SaveDriverPreferencesDto has preferences:[{preferenceId,booleanValue,numberValue}]. Read catalog definitions; ride detour/luggage is not a fabricated preference code; music/pets IDs must not be guessed.
16. **P1 iOS:** ios/Runner/Info.plist lacks location/camera/photo usage descriptions and local-network configuration. iOS cannot be built/validated on this Windows machine. Android image_picker delegates to platform picker/camera; absence of an app CAMERA declaration alone is not proof Android camera is broken. Actual camera selection needs device tests.
17. **P2 portability/resources:** personalinformationscreen.dart:5 imports lowercase screens/common versus actual Screens/Common. Windows can hide case-sensitive build problems. Splash owns ApiService but lacks dispose/api.close. Login and most forms dispose controllers; async handlers commonly check mounted. No actual GPS stream or timer subscriptions were found, so no fabricated subscription-leak claim. Focus/controller disposal during dynamic contact removal still needs device testing.

### Authentication, UUID and security coverage

No session-list/revoke/recovery views/services exist; no refresh-token storage or single-flight mechanism exists. Initial access token uses flutter_secure_storage; no password/JWT prints found in production lib. Tool prints contain status/title only. No global certificate-validation bypass found.

SignalR client is absent, including token factory, reconnect/refresh/revocation, RealtimeChanged handler and REST recovery. Message clientMessageId stable UUID/retry payload/legacy-null handling is absent because messaging is absent. SOS clientEventId and emergencyServicesContacted=false presentation/native dialer are absent. Journey sharing has no UI, so no insecure local token implementation was found; backend secure token must be used, never generated in Flutter.

## G. Missing screens and functionality

The following30 missing UI surfaces are the explicit scope denominator used in M. Related operations may share one screen; these are planning surfaces, not a requirement for30 separate Dart files.

- Common (5): device/session management; recovery-code setup/reset; saved locations/routes; notifications; private conversations/messages.
- Driver (6): vehicle/seat/ride configuration + publish; published ride management; incoming request/fare/acceptance; active pickup/boarding/drop-off; live navigation/ETA/stops; passenger rating submission.
- Rider (9): Rider Home; search/trip form; match list; ride/match detail; request/fare/status; confirmed booking/cancel; active tracking/ETA; completion/final fare/rating; activity/history.
- Groups (7): listing/create; detail/members; invitations; route editor/list; schedule editor/list; occurrences; group visibility/ride booking selection (reuse core).
- Safety (3): active SOS/contact actions; issue submit/history; secure share create/list/revoke/consent.

Existing security page is not active-journey safety. Minimum Rider demo: real account/session -> Rider Home -> plan/match -> fare/preferences -> request -> booking -> tracking/status -> completion/history. Driver must have corresponding publication/acceptance/lifecycle controls. All IDs/fares/seats/states must come from backend. A requestId is not a bookingId, pending requests do not reserve seats, and Driver cannot approve Rider fare commitment on their behalf.

## H. Offline and physical-device readiness

| Area | Actual source | Finding |
|---|---|---|
| Tiles |2 public raster OSM consumers|Requires internet; incompatible with local vector pipeline|
| Local vector styles/glyphs/sprites |No configured frontend pipeline|Missing integration; not a proven offline map|
| Local place search/reverse |No API calls|Manual input has no coordinate resolution|
| Road routes/alternatives/steps |No routing call/polyline|OSRM server works but Flutter does not consume it|
| GPS |One-shot Geolocator high accuracy; checks service/denied/deniedForever|Partial; no bounded fix timeout, freshness/accuracy checks, samples/upload or app lifecycle recovery|
| Coordinates |LatLng(latitude,longitude) local use|GeoJSON/OSRM [longitude,latitude] serialization absent/unverified|
| Attribution |Present in both map widgets|Source implemented; physical visibility unverified|
| Fonts/images |System fonts + bundled splash; local Image.file|No CDN/font runtime calls found; local file web portability risk|
| Other external providers |No Geoapify/Nominatim/Google Directions/Mapbox service/public OSRM/Firebase in lib|Source absence, not network interception proof|

Internet independence still requires local LAN/API connectivity. Current map tiles prevent internet-free runtime. GPS does not itself require an internet API, but permission/fix/server availability still matters. No fabricated straight-line routing fallback found.

Android INTERNET/coarse/fine location declared; debug cleartext only127.0.0.1, main/profile have no LAN HTTP exception. Flutter-managed min/target/compileSDK; applicationId com.example.fyp; release uses debug signing. iOS missing usage descriptions; no iOS build. dart:io/Image.file has no inspected web-specific branch. Do not claim browser portability merely because Chrome is installed.

For team desktops, approved SSH tunnel to owner's loopback backend is reproducible once SSH is provisioned. Physical phones need reachable trusted HTTPS gateway/listener on LAN/VPN and WebSocket forwarding. LAN-IP:5275 alone redirects HTTPS; no certificate bypass. Browser CORS currently allows only http://localhost:8085 in Development; Testing does not apply it. Same-origin gateway or exact approved origin is needed. No ADB/reverse instructions or network changes executed. Physical Android/emulator absent from doctor -> NOT VERIFIED.

## I. Quality and visual review

Reusable theme/widgets and simple setState/async code are suitable for FYP. Keep this structure. Main risks are local constructor/callback copies instead of persistent API state, sample identity/verification, missing DTO models and a client without injection/refresh/error contracts.

Large files: driververification772, driverhome738, driver_documents582, driverroutestopover563, emergency_contacts549, profilescreen526 lines. Extract small typed models/services and helpers only where needed. Two map views duplicate tile provider configuration. cupertino_icons/flutter_svg unused by current lib scan; confirm intent before removal.

Thirteen lib files contain an explicit empty onSafetyTap. Other safety actions are snackbar placeholders; Login forgot-password is empty; Driver drawer and quick actions mostly show later; publish Continue does not continue. Back/discard/result handling exists in local edit views, but actual device stacks not tested. Screens commonly use SafeArea/scroll layouts, but keyboard/overflow/tablet/small-device behavior remains UNVERIFIED. No Figma reference was available for direct comparison; no claim of pixel-perfect fidelity or redesign.

No duplicate class declarations or orphan lib files found by static scan; no proof of real user-flow completeness. No polling/stream implementation currently exists to cause excessive ride calls, but session client lacks future single-flight protection. Splash HttpClient is unclosed; other mounted/disposal guards are positive, not a blanket safety guarantee.

## J. Implementation effort estimates

Engineering hours, not guarantees. Assumptions: existing theme reused, stable backend after guard repair, eligible synthetic Testing users/vehicle available, one physical Android device, no new schema/features. Dependency waits excluded. Separate existing-UI integration from new UI. Ranges overlap shared work and should not be summed as an exact quote.

| Work batch | Existing UI integration/correction | Missing UI development | Combined estimate |
|---|---:|---:|---:|
| Connectivity/shared client/refresh/logout |8-12|2-4|10-16|
| Signup/profile/contacts/mode |7-11|0-2|7-13|
| Driver verification/vehicles/publish |10-15|6-10|16-25|
| Rider planning/matching/request/booking |2-4|12-18|14-22|
| Driver requests/lifecycle + Rider progress/history |6-9|8-13|14-22|
| Local maps/geocoding/routes/GPS/ETA |8-13|3-5|11-18|
| Full session/recovery/saved-place UI |3-5|5-8|8-13|
| SignalR/messages/notifications |3-5|6-10|9-15|
| Groups |1-3|10-16|11-19|
| Journey safety/share/report |2-4|5-8|7-12|
| Physical/E2E/regression/demo |8-12|0|8-12|

Full scope is approximately115-185 engineering hours after shared-work consolidation, before unexpected defects. A reduced core journey reusing verified Testing fixtures and existing layouts might require50-75 hours. One person at8 focused hours/day has roughly32-40 hours through2Dec depending on remaining28Nov time; two people64-80 nominal hours before coordination overhead. Full completion by deadline is high-risk; core demonstration requires explicit scope decisions and uninterrupted test time.

## K. Deadline-based consolidated plan: 28 November-2 December

| Date | Batch and dependency | Acceptance checkpoint |
|---|---|---|
|28Nov|Owner reviews main schema delta/SSMS objects without weakening guard. Agree isolated API/device connection. Shared client/full secure session/single-flight refresh/logout; signup draft.|Authorized actual login/restore and persistent signup in Testing; no main fixture creation|
|29Nov|Common profile/mode/verification. Driver developer: vehicle selection, route/stopovers/publish. Rider developer: Home, trip, match/detail in parallel after shared contracts.|Persisted published ride and compatible Rider plan/match/actual quote|
|30Nov|Driver requests/accept-reject; Rider fare/request/booking/cancel. Begin corresponding lifecycle controls and restart readers.|Accepted SQL-backed booking with locked fare/unique seat; state/conflict/cancel checks|
|1Dec|Local map pipeline/GPS/ETA, journey completion/history/rating; realtime resync if core stable.|Two-device full journey; internet off with local infrastructure still reachable|
|2Dec|Reserve device/E2E regression, JWT expiry, permissions, empty/error/null states, startup/demo rehearsal.|Reproducible complete journey with no fake IDs, statuses, matches or fare|

Groups/full safety/full sessions UI require scope prioritization if core slips; never silently mark them complete. Keep final test buffer; avoid late architecture changes. Parallel work is a suggested staffing plan, not agents/development started by this audit.

## L. Exact recommended implementation order

1. **P0 backend-owner prerequisite:** D:/fyp_Humrah/fyp_Humrah/Infrastructure/MainDatabaseSchemaGuard.cs versus live metadata. Inspect full delta (including sysdiagrams) and authorize support-object handling. No implementation in this inspection.
2. **P0 shared infrastructure:** D:/fyp/lib/config/api_config.dart; services/api_service.dart, session_service.dart, auth_service.dart. Add verbs/multipart, injected HTTP client, DTO/error adapters, secure complete session and one refresh flight. widgets/drawer.dart must revoke server session, then handle navigation/hub closure.
3. **P0 account flow:** Screens/Common/signup.dart, setpassword.dart, profilesetup.dart, splash.dart, choosemode.dart. Preserve password draft, actual signup/201 special response, profile/mode restore and real Rider destination. Fix deterministic test fixtures rather than changing production behavior to satisfy a stale assumption.
4. **P0 Driver:** Screens/Driver/driververification.dart, driverhome.dart, driverroutestopover.dart; widgets/osmmap.dart, routemap.dart, stopoversheet.dart. Fetch backend eligibility, upload multipart, geocode, use road geometry, select actual vehicle/seat/schedule and publish. Adapt add_edit_vehicle_screen with actual type/IDs/version before full CRUD.
5. **P0 new views:** Rider Home/search/match/detail/request/booking and Driver incoming requests/lifecycle screens. Use actual DTOs and permission/state flags; distinct ride/trip/request/booking IDs, passenger commitment and backend-owned fare/seats.
6. **P0 recover/test:** server state after restart, consented tracking/ETA, drop-off/whole ride completion/history, physical Driver-Rider test. Proposed new file names are deliberately not presented as existing code.
7. **P1:** existing profile/contact/preferences/document/vehicle state/history views; full sessions/recovery/saved places, SignalR/communication/groups/safety in agreed scope.
8. **P2:** actionable consistent messages, small-screen/back/keyboard checks, import case, unused variable/import, asset/theme polish. No UI redesign.

## M. Readiness and reproducible progress measurement

**NOT READY for full frontend/backend demonstration.** It is suitable for beginning staged integration and has reusable local UI. Backend completion contributes nothing to frontend progress percentages.

| Measurement | Result | Calculation and limitations |
|---|---|---|
| UI surface coverage |51.6%|32 existing / (32 existing +30 explicitly missing surfaces in G). Structural presence, not verified visual/interaction completion|
| Existing static navigation |100%|32 statically reachable /32 existing screen classes; includes conditional paths, not runtime button tests|
| Scope navigation coverage |51.6%|32/62 explicit surfaces; does not certify task completion or Rider navigation|
| Complete functional families |0% strict runtime evidence|0 fully verified frontend families /26 backend controller families. Partial login/session is recognized but no complete family was demonstrated|
| API integration breadth |1.5%|2 consumed distinct operations /133 backend controller operations; not user-value weighted; screens can share endpoints|
| Existing request shape compatibility |100% source-only|2 legal method/route/header/body shapes /2 consumed operations. NOT session-lifecycle compatibility or live integration success|
| Full session-lifecycle compatibility |0%|0 complete /1 examined account session lifecycle; refresh/revoke behavior missing|
| Offline map consumer readiness |0%|0 local-compatible providers /2 map tile consumers. Whole-app offline percentage is NOT VERIFIED without runnable module tests|
| Critical overall demo readiness |0% verified gates|0 complete demonstrated /12 E2E gates listed below. Existing UI is not zero-value; these gates require frontend runtime evidence|

Twelve critical demo gates: reachable frontend/API/device; durable session; signup/profile; driver eligibility/vehicle; road route; publication; Rider matching; request/fare; booking/seats; pickup/boarding; tracking/drop-off/completion; both histories. None was completed end-to-end through this current frontend during audit. A single averaged “overall completion” percentage would misleadingly mix layout existence and runtime proof, so it is not invented. UI fidelity itself has no measured percent because Figma/device rendering was unavailable.

Missing UI inventory breakdown: Common5, Driver6, Rider9, Groups7, Safety3 =30. These are unimplemented surfaces, not “broken existing screens.” No existing UI status was counted COMPLETE based only on source.

## Actual diagnostics and command evidence

SDK invoked by absolute path: C:/Users/UC/Downloads/Compressed/flutter/bin/flutter.bat. No dependency upgrades or installations. Commands below ran with existing packages/cache; no database mutation tests.

### SDK and doctor — available with warnings

Commands: flutter --version; flutter doctor -v

Actual SDK: Flutter3.47.5 stable, revision6a19cca564; Dart3.13.4; DevTools2.60.0. doctor exit0 but2 issue categories:
- Flutter and Dart executable not on PATH (absolute SDK path works).
- Visual Studio Desktop C++ workload missing (MSVC/CMake/Windows SDK); Windows native build BLOCKED, not Android toolchain failure.
- Android SDK37/toolchain/Java25/licenses PASS. Chrome and Windows checks PASS.
- Available devices: Windows, Chrome, Edge. No Android phone or emulator -> physical Android NOT VERIFIED.
- Network resources PASS; this does not establish offline behavior. iOS build NOT RUN on Windows.

### flutter analyze --no-pub — FAIL quality gate

Actual exit1, duration160.1s. No analyzer compilation errors; seven issues:

    warning unused_local_variable
      lib/Screens/Common/contact_information_screen.dart:104:11 (phoneSubtitle)
    warning unused_import
      lib/services/auth_service.dart:4:8 (flutter/material.dart)
    info avoid_print
      tool/lecture17_api_test.dart:13:5
      tool/lecture17_api_test.dart:18:5
      tool/lecture17_api_test.dart:23:5
      tool/lecture17_api_test.dart:28:5
      tool/lecture17_api_test.dart:37:5
    7 issues found. (ran in 160.1s)

### flutter test --no-pub — FAIL

Actual exit1:2 PASS,1 FAIL. Actual condensed output:

    HumRah opens on the splash screen and then shows login [E]
    Expected: no matching candidates
    Actual: Found 1 widget with type Splash
    test/widget_test.dart line 19
    Login switches between phone and email fields: PASS
    Create One opens registration and back returns to login: PASS
    +2 -1: Some tests failed.

Source DOES use TweenAnimationBuilder.onEnd:restoreSession (splash.dart:135); it is not missing automatic navigation. Session restore touches secure storage, which is not mocked in the test. The caught/unavailable branch can keep Splash visible. Without dependency fixtures the exact failing branch is UNVERIFIED; do not claim a proven production splash bug. Framework warning says HttpClient requests in widget tests return400 unless a test client is supplied. New AuthService/SessionService tests need injected HTTP and secure-storage fixtures. No 27-test suite exists here; current test file has3 tests.

### flutter build apk --debug --no-pub — PASS

Actual exit0:

    Running Gradle task 'assembleDebug'... 367.5s
    Built build/app/outputs/flutter-apk/app-debug.apk

Java/Gradle emitted a restricted native-access warning. It did not fail the build. This is an Android debug build only: no install, phone interaction, release signing or end-to-end API evidence. No Windows/iOS/release build claimed.

### Existing backend availability — read only

Bounded Invoke-WebRequest checks; servers were not started/reconfigured:

| Check | Actual | Result |
|---|---|---|
|Main5275 GET /api/auth/me|No response, HttpRequestException|BLOCKED|
|Main5275 GET /openapi/v1.json|No response|BLOCKED|
|Main5275 GET /api/tiles/0/0/0.pbf|No response|BLOCKED|
|Testing5285 GET /api/auth/me|HTTP401|PASS boundary only|
|Testing5285 GET /api/tiles/0/0/0.pbf|HTTP200 binary|PASS availability|
|LocalOSRM5000 route between actual Rawalpindi/Islamabad coordinates|HTTP200|PASS availability|
|Main schema fingerprint SQL compared with compiled-source expected hash|False|FAIL startup precondition|

An initial fingerprint command used an unquoted forward-slash path that sqlcmd misparsed; the corrected quoted Windows-path rerun confirmed False. No SQL writes or migrations. No authenticated main flow or Flutter live login performed (main unavailable); no credentials requested or printed. Testing401 is not proof of authenticated integration. Previously recorded backend acceptance is reference evidence, not rerun by this audit.

## Reference reconciliation and scope limits

Read the required API endpoints, Flutter integration, completion, final acceptance, main upgrade/demo and schema references; master Drawio artifact exists. Old preparation documents contain historical BLOCKED/Testing-only statements. Actual Program.cs, current DTO/controllers/services and later main upgrade report take priority; do not label existing backend modules absent based on those old notes. Current main mismatch remains a separate runtime prerequisite despite earlier successful main startup.

Backend controller route inventory was checked against current files, including combined attributes on AuthSessions/JourneySharing; all133 extracted operations are listed in D. Compared actual DTOs and return contracts for auth, profile/contacts, preferences, vehicles, verification, activity; inspected lifecycle, tracking/ETA/navigation, matching/booking, safety/groups/messaging/notifications/hub and startup/mapping source where needed. Unconsumed features have no Flutter request parser/serializer, so compatibility remains missing rather than “passed.” No private documents, credentials, secrets, password hashes or JWT values were included.

Only this consolidated audit report was created. Flutter diagnostic build/cache output is allowed by the task. Application code, database schema/data, network setup and repositories were not modified. No full backend regression, IIS, commits, pushes or experimental branch access.
