# HumRah — Frontend audit

Audit date: 6 December 2026 (Asia/Karachi). Source inspection and current diagnostics are distinguished from historical test records. Audit only: no implementation fixes.

## Scope and counts

134 active lib Dart files; 63 screen files (Common 28, Driver 26, Rider 9), containing 64 public screen widget classes. 26 widget files, 35 services/helpers, 7 models; remaining 3 lib files are entry/config/theme. The repository scan contains 166 Dart files outside generated build/.dart_tool exclusions, including preview/tests/tools. All 63 screens are inventoried below.

Windows import resolution is case-insensitive: personalinformationscreen.dart imports package:fyp/screens/common/edit_personal_information_screen.dart whereas the directory is Screens/Common. The editor IS reachable on this workstation. A literal case-sensitive graph initially omitted it; no missing-editor feature is inferred. Normalize import casing in a later portability cleanup only if the target platform requires it. Four screen files have no main import path: gpstestscreen.dart, driverincomingrequests.dart, drivermatchingriders.dart and vehicle_photos_screen.dart. The latter three overlap newer response/details/document paths; do not delete them without checking intended use. driver_navigation_widget.dart and live_participant_map.dart are older map widgets not used by the current journey; JourneyLiveMap owns the current path. session_refresh_lock_web.dart is conditionally imported, not unused.

## Architecture and dependencies

main.dart uses MaterialApp and Navigator/MaterialPageRoute. Screens use StatefulWidget/setState and simple map models. Services call ApiService through ProtectedApiService; SessionService uses flutter_secure_storage. The server owns matching/fare/seat/permissions. ApiConfig defaults to http://127.0.0.1:5275 and accepts HUMRAH_API_URL at build time; Android loopback needs USB reverse or another reachable host. Normal API timeout 10s, routing 45s, matching 90s; map style 15s; backend OSRM 20s. sendInvitation still uses the normal timeout, while getSentInvitations uses routingTimeout: audit the slow POST path before changing. Existing HTTP write preflight GET /api/Auth/me is intentional; multiple write requests incur extra reads. Do not add blind retries for ambiguous booking/publication writes.

Resolved Flutter 3.47.5 / Dart 3.13.4; http 1.6.0, geolocator 14.1.2, maplibre_gl 0.28.1, signalr_core_new pinned 1.0.3, secure storage 11.2.0. pub deps exits 0; prior SignalR dependency conflict is resolved for current resolution/compilation. There is no current package-solver failure.

Android manifest declares Internet/coarse/fine location. No background-location service/permission is provided; foreground GPS is the supported path. Main release manifest has no explicit cleartext exception; debug manifest uses a network_security_config with cleartext disabled by default and a127.0.0.1-only exception; it must not be mistaken for deployment HTTPS validation. No Android device is attached. Web upload path uses MultipartFile.fromPath for driver/vehicle submission; browser byte upload support remains a gap. Web cold-start map JS/CSS default to unpkg even though map tiles/style/fonts/sprites are local.

## Screen matrix

UI presence, token evidence and import reachability are static findings. “API-backed” does not assert a successful persistence test. Parent-fed display and registration draft steps are intentional.

| Screen | File Path | UI | Navigation | API Integration | Real Data | Testing | Issues | Remaining Work | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| AccountVerificationScreen | [account_verification_screen.dart:1](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/me | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | 213: content: Text('Safety tools will be connected later'), | Connect unfinished shortcuts and test main actions | IMPLEMENTED |
| AddChangePhoneScreen | [add_change_phone_screen.dart:1](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | PUT /api/Profile/phone; POST /api/Profile/phone | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| AddEditEmergencyContactScreen | [add_edit_emergency_contact_screen.dart:1](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | POST /api/Profile/emergency-contacts; PUT /api/Profile/emergency-contacts/{contactId:int} | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| ChangeEmailScreen | [change_email_screen.dart:1](<D:/fyp/lib/Screens/Common/change_email_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | PUT /api/Profile/email; POST /api/Profile/email | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | 216: content: Text('Safety screen will be connected later'), | Connect unfinished shortcuts and test main actions | IMPLEMENTED |
| ChangePasswordScreen | [change_password_screen.dart:1](<D:/fyp/lib/Screens/Common/change_password_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | PUT /api/Profile/password | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | 295: content: Text('Safety tools will be connected later'), | Connect unfinished shortcuts and test main actions | IMPLEMENTED |
| ChooseModeScreen | [choosemode.dart:1](<D:/fyp/lib/Screens/Common/choosemode.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | PUT /api/Profile/mode | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| ContactInformationScreen | [contact_information_screen.dart:1](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/me; GET /api/Profile/emergency-contacts | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | 240: content: Text('Safety screen will be connected later'), | Connect unfinished shortcuts and test main actions | IMPLEMENTED |
| ConversationsScreen | [conversations_screen.dart:1](<D:/fyp/lib/Screens/Common/conversations_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/messages/conversations | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| EditPersonalInformationScreen | [edit_personal_information_screen.dart:1](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | PUT /api/Profile/personal | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | 272: const SnackBar(content: Text('Safety screen coming soon')), | Connect unfinished shortcuts and test main actions | IMPLEMENTED |
| EmergencyContactsScreen | [emergency_contacts_screen.dart:1](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/emergency-contacts; DELETE /api/Profile/emergency-contacts/{contactId:int}; PATCH /api/Profile/emergency-contacts/{contactId:int}/primary | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| ForgotPasswordScreen | [forgot_password_screen.dart:1](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | POST /api/auth/recovery/reset | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| GpsTestScreen | [gpstestscreen.dart:1](<D:/fyp/lib/Screens/Common/gpstestscreen.dart:1>) | Source UI exists | No main import path | gps_service.dart | NOT TESTED | No screen E2E evidence | Unreferenced from main app | Confirm legacy/diagnostic purpose before changing | IMPLEMENTED; inactive/diagnostic |
| Loginscreen | [loginscreen.dart:1](<D:/fyp/lib/Screens/Common/loginscreen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | POST /api/Auth/login; GET /api/Profile/mode | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| ModeLoadingScreen | [mode_loading_screen.dart:1](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/mode | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| NotificationsScreen | [notifications_screen.dart:1](<D:/fyp/lib/Screens/Common/notifications_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Auth/me; GET /api/driver/rides/{rideId:int}; GET /api/notifications; GET /api/notifications/{id:int}; PATCH /api/notifications/{id:int}/acknowledge; PATCH /api/notifications/{id:int}/read; PATCH /api/notifications/read-all | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| PersonalInformationScreen | [personalinformationscreen.dart:1](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | Parent data/local step | Draft/parent data; intentionally no direct persistence | No screen E2E evidence | 91: content: Text('Safety screen will be connected later'), | Connect unfinished shortcuts and test main actions | IMPLEMENTED (parent/draft data) |
| ProfileScreen | [profilescreen.dart:1](<D:/fyp/lib/Screens/Common/profilescreen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/me | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | 485: content: Text('Safety screen will be connected later'), | Connect unfinished shortcuts and test main actions | IMPLEMENTED |
| ProfileSetupScreen | [profilesetup.dart:1](<D:/fyp/lib/Screens/Common/profilesetup.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | POST /api/Auth/signup | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| RegistrationAccountScreen | [registrationscreen.dart:1](<D:/fyp/lib/Screens/Common/registrationscreen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | Parent data/local step | Draft/parent data; intentionally no direct persistence | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED (parent/draft data) |
| RideChatScreen | [ridechat.dart:1](<D:/fyp/lib/Screens/Common/ridechat.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/messages/rides/{rideId:int}/bookings/{bookingId:int}; POST /api/messages/rides/{rideId:int}/bookings/{bookingId:int}; PATCH /api/messages/rides/{rideId:int}/bookings/{bookingId:int}/read | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| SafetySecurityScreen | [safety_security_screen.dart:1](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/me; GET /api/Profile/emergency-contacts | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | 271: _showMessage('Safety tools will be connected later'); | Connect unfinished shortcuts and test main actions | IMPLEMENTED |
| SavedLocationsScreen | [saved_locations_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/profile/saved-locations; DELETE /api/profile/saved-locations/{id:int} | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| SavedLocationForm | [saved_location_form.dart:1](<D:/fyp/lib/Screens/Common/saved_location_form.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/locations/search; POST /api/profile/saved-locations; PUT /api/profile/saved-locations/{id:int} | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| SavedRoutesScreen | [saved_routes_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | POST /api/routing/routes; GET /api/profile/saved-routes; GET /api/profile/saved-routes/{id:int}; DELETE /api/profile/saved-routes/{id:int} | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| SavedRouteForm | [saved_route_form.dart:1](<D:/fyp/lib/Screens/Common/saved_route_form.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/locations/search; GET /api/profile/saved-locations; GET /api/profile/saved-routes/{id:int}; POST /api/profile/saved-routes; PUT /api/profile/saved-routes/{id:int} | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| CreatePasswordScreen | [setpassword.dart:1](<D:/fyp/lib/Screens/Common/setpassword.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | Parent data/local step | Draft/parent data; intentionally no direct persistence | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED (parent/draft data) |
| SignUpScreen | [signup.dart:1](<D:/fyp/lib/Screens/Common/signup.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | Parent data/local step | Draft/parent data; intentionally no direct persistence | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED (parent/draft data) |
| Splash | [splash.dart:1](<D:/fyp/lib/Screens/Common/splash.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Auth/me | API-backed source; DB persistence NOT TESTED | Failing test/widget_test.dart:19 | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | BROKEN (widget test) |
| AddEditVehicleScreen | [add_edit_vehicle_screen.dart:1](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | PUT /api/driver/vehicles/{vehicleId:int}; POST /api/driver/vehicles | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverBookingsScreen | [driverbookings.dart:1](<D:/fyp/lib/Screens/Driver/driverbookings.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/bookings; PATCH /api/bookings/{bookingId:int}/cancel | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverDeparturePreferencesScreen | [driverdeparturepreferences.dart:1](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/driver/journey-preferences | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverHomeScreen | [driverhome.dart:1](<D:/fyp/lib/Screens/Driver/driverhome.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/locations/search; GET /api/locations/reverse; GET /api/Profile/me; PUT /api/Profile/mode; GET /api/Profile/photo; POST /api/routing/routes | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | 1444: showMessage('$title screen will be connected later');; 1468: showMessage('$title screen will be connected later'); | Connect unfinished shortcuts and test main actions | IMPLEMENTED |
| DriverIncomingRequestsScreen | [driverincomingrequests.dart:1](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:1>) | Source UI exists | No main import path | GET /api/ride-requests | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | Unreferenced from main app | Confirm legacy/diagnostic purpose before changing | IMPLEMENTED; inactive/diagnostic |
| DriverJourneyScreen | [driverjourney.dart:1](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/rides/{rideId:int}/finances; GET /api/rides/{rideId:int}/lifecycle; POST /api/rides/{rideId:int}/lifecycle/start; POST /api/rides/{rideId:int}/lifecycle/complete; POST /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/arrive; POST /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/pickup; POST /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/drop-off; POST /api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/no-show; GET /api/ratings/bookings/{bookingId:int}/mine | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverLiveResponsesScreen | [driverliveresponses.dart:1](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/rides/{rideId:int}; GET /api/Profile/driver/journey-preferences; GET /api/matching/driver/{rideId:int}/riders; POST /api/ride-requests; GET /api/ride-requests | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverMatchingRidersScreen | [drivermatchingriders.dart:1](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:1>) | Source UI exists | No main import path | GET /api/Profile/driver/journey-preferences; GET /api/matching/driver/{rideId:int}/riders; POST /api/ride-requests; GET /api/ride-requests | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | Unreferenced from main app | Confirm legacy/diagnostic purpose before changing | IMPLEMENTED; inactive/diagnostic |
| DriverMyRidesScreen | [drivermyrides.dart:1](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/rides | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverRideDetailsScreen | [driverridedetails.dart:1](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/rides/{rideId:int}/finances; GET /api/driver/rides/{rideId:int}; PATCH /api/driver/rides/{rideId:int}/cancel | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverRequestDetailsScreen | [driverriderequestdetails.dart:1](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | POST /api/bookings/requests/{requestId:int}/accept; GET /api/Profile/driver/journey-preferences; GET /api/ride-requests/{requestId:int}; GET /api/ride-requests/{requestId:int}/preview; PATCH /api/ride-requests/{requestId:int}/reject | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverRideReviewScreen | [driverridereview.dart:1](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/rides/{rideId:int}/finances; GET /api/driver/rides/estimate; POST /api/driver/rides; GET /api/driver/rides/{rideId:int}; GET /api/rides/{rideId:int}/lifecycle; GET /api/matching/driver/{rideId:int}/riders; GET /api/ride-requests | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverRouteStopoversScreen | [driverroutestopover.dart:1](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/locations/reverse; GET /api/routing/limits; POST /api/routing/routes | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverVehicleSeatsScreen | [drivervehicleseats.dart:1](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/vehicles | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverVerificationScreen | [driververification.dart:1](<D:/fyp/lib/Screens/Driver/driververification.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | POST /api/driver-verification/submit; GET /api/driver-verification/status | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverActivityRatingsScreen | [driver_activity_ratings_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/profile/rider/activity; GET /api/profile/driver/activity | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverDocumentsScreen | [driver_documents_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/documents | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverDocumentPhotoScreen, SavedDriverDocumentScreen | [driver_document_photo_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/documents/{documentId:int}; GET /api/driver/documents/{documentId:int}/file | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| DriverRideHistoryScreen | [driver_ride_history_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_ride_history_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | Parent data/local step | Draft/parent data; intentionally no direct persistence | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED (parent/draft data) |
| DriverVerificationStatusScreen | [driver_verification_status_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver-verification/status; GET /api/Profile/me | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | 523: content: Text('Safety tools will be connected later'), | Connect unfinished shortcuts and test main actions | IMPLEMENTED |
| DrivingPreferencesScreen | [driving_preferences_screen.dart:1](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/driver/preferences | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| EditDrivingPreferencesScreen | [edit_driving_preferences_screen.dart:1](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | PUT /api/Profile/driver/preferences | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| MyVehiclesScreen | [my_vehicles_screen.dart:1](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/vehicles | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| VehicleDetailsScreen | [vehicle_details_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/vehicles/{vehicleId:int}; POST /api/driver/vehicles/{vehicleId:int}/{operation:regex(^(deactivate\|reactivate\|remove\|reverify)$)} | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| VehicleDocumentsScreen | [vehicle_documents_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/driver/vehicles/{vehicleId:int}/documents; POST /api/driver/vehicles/{vehicleId:int}/documents | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| VehiclePhotosScreen | [vehicle_photos_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_photos_screen.dart:1>) | Source UI exists | No main import path | Parent data/local step | NOT TESTED | No screen E2E evidence | Unreferenced from main app | Confirm legacy/diagnostic purpose before changing | IMPLEMENTED; inactive/diagnostic |
| RiderFindingRideScreen | [riderfindingride.dart:1](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/bookings; GET /api/Profile/me; GET /api/matching/rider/{tripPlanId:int}/rides; GET /api/ride-requests; GET /api/rider/trip-plans/{tripPlanId:int}; POST /api/routing/routes | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| RiderHomeScreen | [riderhome.dart:1](<D:/fyp/lib/Screens/Rider/riderhome.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/locations/search; GET /api/locations/reverse; GET /api/Profile/me; PUT /api/Profile/mode; GET /api/Profile/photo; POST /api/routing/routes | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | 1029: showMessage('$title screen will be connected later.'); | Connect unfinished shortcuts and test main actions | IMPLEMENTED |
| RiderInvitationDetailsScreen | [riderinvitationdetails.dart:1](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | POST /api/bookings/requests/{requestId:int}/accept; GET /api/bookings; GET /api/Profile/me; GET /api/Profile/rider/preferences; GET /api/ride-requests/{requestId:int}; GET /api/ride-requests/{requestId:int}/preview | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| RiderJourneyScreen | [riderjourney.dart:1](<D:/fyp/lib/Screens/Rider/riderjourney.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/rides/{rideId:int}/lifecycle; GET /api/ratings/bookings/{bookingId:int}/mine | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| RiderMatchingRidesScreen | [ridermatchingrides.dart:1](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/rider/preferences; GET /api/matching/rider/{tripPlanId:int}/rides; POST /api/ride-requests; GET /api/ride-requests | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| RiderMyTripsScreen | [ridermytrips.dart:1](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/bookings; PATCH /api/bookings/{bookingId:int}/cancel; GET /api/Profile/me; GET /api/ride-requests; PATCH /api/ride-requests/{requestId:int}/reject; PATCH /api/ride-requests/{requestId:int}/cancel; GET /api/rider/trip-plans; PATCH /api/rider/trip-plans/{tripPlanId:int}/cancel | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| RiderRequestStatusScreen | [riderrequeststatus.dart:1](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/bookings; GET /api/Profile/me; GET /api/ride-requests/{requestId:int}; PATCH /api/ride-requests/{requestId:int}/cancel; GET /api/rider/trip-plans/{tripPlanId:int} | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| RiderTripPlanScreen | [ridertripplan.dart:1](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/rider/preferences; POST /api/rider/trip-plans; GET /api/rider/trip-plans; GET /api/routing/limits | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |
| RiderPreferencesScreen | [rider_preferences_screen.dart:1](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:1>) | Source UI exists | Import reachable; button/runtime NOT TESTED | GET /api/Profile/rider/preferences; PUT /api/Profile/rider/preferences | API-backed source; DB persistence NOT TESTED | No screen E2E evidence | No specific failure established by inspection | Run isolated success, empty, error and re-entry checks | IMPLEMENTED |

## Per-screen action, validation and lifecycle evidence

### account_verification_screen.dart

[account_verification_screen.dart:1](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:1>) — 406 lines. Actions: `initState`, `loadVerificationStatus`, `_openEmailScreen`, `_openPhoneScreen`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [account_verification_screen.dart:52](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:52>) `bool _isLoading = true;`; [account_verification_screen.dart:71](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:71>) `_isLoading = true;` |
| Error | [account_verification_screen.dart:53](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:53>) `String? _errorMessage;`; [account_verification_screen.dart:72](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:72>) `_errorMessage = null;` |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | [account_verification_screen.dart:60](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:60>) `loadVerificationStatus();`; [account_verification_screen.dart:67](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:67>) `Future<void> loadVerificationStatus() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [account_verification_screen.dart:149](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:149>) `void dispose() {`; [account_verification_screen.dart:151](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:151>) `super.dispose();` |
| Stale response/session guard | [account_verification_screen.dart:68](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:68>) `if (!mounted) return;`; [account_verification_screen.dart:79](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:79>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### add_change_phone_screen.dart

[add_change_phone_screen.dart:1](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:1>) — 530 lines. Actions: `initState`, `dispose`, `_normalizePhone`, `_validatePhone`, `_savePhoneNumber`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [add_change_phone_screen.dart:87](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:87>) `String? _validatePhone(String? value) {`; [add_change_phone_screen.dart:116](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:116>) `if (!_formKey.currentState!.validate()) {` |
| Loading | [add_change_phone_screen.dart:31](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:31>) `// API loading state`; [add_change_phone_screen.dart:504](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:504>) `child: CircularProgressIndicator(` |
| Error | [add_change_phone_screen.dart:144](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:144>) `} catch (e) {`; [add_change_phone_screen.dart:159](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:159>) `.showSnackBar(SnackBar(content: Text(error)));` |
| Empty | [add_change_phone_screen.dart:90](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:90>) `if (phone.isEmpty) {`; [add_change_phone_screen.dart:401](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:401>) `if (value == null \|\| value.isEmpty) {` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [add_change_phone_screen.dart:57](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:57>) `void dispose() {`; [add_change_phone_screen.dart:58](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:58>) `_phoneController.dispose();` |
| Stale response/session guard | [add_change_phone_screen.dart:150](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:150>) `if (!mounted) return;` |
| Form request keys | [add_change_phone_screen.dart:168](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:168>) `Navigator.pop(context, <String, dynamic>{'phoneNumber': fullPhoneNumber});` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### add_edit_emergency_contact_screen.dart

[add_edit_emergency_contact_screen.dart:1](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:1>) — 553 lines. Actions: `initState`, `dispose`, `_normalizePhone`, `_validatePhone`, `_saveContact`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [add_edit_emergency_contact_screen.dart:120](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:120>) `String? _validatePhone(String? value) {`; [add_edit_emergency_contact_screen.dart:148](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:148>) `if (!_formKey.currentState!.validate()) {` |
| Loading | [add_edit_emergency_contact_screen.dart:47](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:47>) `// Save request ki loading state`; [add_edit_emergency_contact_screen.dart:530](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:530>) `child: CircularProgressIndicator(` |
| Error | [add_edit_emergency_contact_screen.dart:169](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:169>) `.showSnackBar(const SnackBar(content: Text('Invalid contact ID.')));`; [add_edit_emergency_contact_screen.dart:197](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:197>) `} catch (e) {` |
| Empty | [add_edit_emergency_contact_screen.dart:123](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:123>) `if (phone.isEmpty) {` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [add_edit_emergency_contact_screen.dart:93](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:93>) `void dispose() {`; [add_edit_emergency_contact_screen.dart:94](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:94>) `_nameController.dispose();` |
| Stale response/session guard | [add_edit_emergency_contact_screen.dart:203](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:203>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### change_email_screen.dart

[change_email_screen.dart:1](<D:/fyp/lib/Screens/Common/change_email_screen.dart:1>) — 556 lines. Actions: `dispose`, `_validateEmail`, `_saveEmail`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [change_email_screen.dart:57](<D:/fyp/lib/Screens/Common/change_email_screen.dart:57>) `String? _validateEmail(String? value) {`; [change_email_screen.dart:87](<D:/fyp/lib/Screens/Common/change_email_screen.dart:87>) `if (!_formKey.currentState!.validate()) {` |
| Loading | [change_email_screen.dart:35](<D:/fyp/lib/Screens/Common/change_email_screen.dart:35>) `// Save request ki loading state`; [change_email_screen.dart:532](<D:/fyp/lib/Screens/Common/change_email_screen.dart:532>) `child: CircularProgressIndicator(` |
| Error | [change_email_screen.dart:114](<D:/fyp/lib/Screens/Common/change_email_screen.dart:114>) `} catch (e) {`; [change_email_screen.dart:129](<D:/fyp/lib/Screens/Common/change_email_screen.dart:129>) `.showSnackBar(SnackBar(content: Text(error)));` |
| Empty | [change_email_screen.dart:61](<D:/fyp/lib/Screens/Common/change_email_screen.dart:61>) `if (email.isEmpty) {`; [change_email_screen.dart:185](<D:/fyp/lib/Screens/Common/change_email_screen.dart:185>) `final displayCurrentEmail = currentEmail.isEmpty` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [change_email_screen.dart:46](<D:/fyp/lib/Screens/Common/change_email_screen.dart:46>) `void dispose() {`; [change_email_screen.dart:47](<D:/fyp/lib/Screens/Common/change_email_screen.dart:47>) `_emailController.dispose();` |
| Stale response/session guard | [change_email_screen.dart:120](<D:/fyp/lib/Screens/Common/change_email_screen.dart:120>) `if (!mounted) return;` |
| Form request keys | [change_email_screen.dart:138](<D:/fyp/lib/Screens/Common/change_email_screen.dart:138>) `Navigator.pop(context, <String, dynamic>{'email': newEmail});` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### change_password_screen.dart

[change_password_screen.dart:1](<D:/fyp/lib/Screens/Common/change_password_screen.dart:1>) — 572 lines. Actions: `dispose`, `_validateCurrentPassword`, `_validateNewPassword`, `_validateConfirmPassword`, `_updatePassword`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [change_password_screen.dart:57](<D:/fyp/lib/Screens/Common/change_password_screen.dart:57>) `String? _validateCurrentPassword(String? value) {`; [change_password_screen.dart:65](<D:/fyp/lib/Screens/Common/change_password_screen.dart:65>) `String? _validateNewPassword(String? value) {` |
| Loading | [change_password_screen.dart:29](<D:/fyp/lib/Screens/Common/change_password_screen.dart:29>) `// Password update ki loading state`; [change_password_screen.dart:549](<D:/fyp/lib/Screens/Common/change_password_screen.dart:549>) `child: CircularProgressIndicator(` |
| Error | [change_password_screen.dart:153](<D:/fyp/lib/Screens/Common/change_password_screen.dart:153>) `} catch (e) {`; [change_password_screen.dart:168](<D:/fyp/lib/Screens/Common/change_password_screen.dart:168>) `.showSnackBar(SnackBar(content: Text(error)));` |
| Empty | [change_password_screen.dart:58](<D:/fyp/lib/Screens/Common/change_password_screen.dart:58>) `if (value == null \|\| value.isEmpty) {`; [change_password_screen.dart:68](<D:/fyp/lib/Screens/Common/change_password_screen.dart:68>) `if (password.isEmpty) {` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [change_password_screen.dart:42](<D:/fyp/lib/Screens/Common/change_password_screen.dart:42>) `void dispose() {`; [change_password_screen.dart:44](<D:/fyp/lib/Screens/Common/change_password_screen.dart:44>) `_currentPasswordController.dispose();` |
| Stale response/session guard | [change_password_screen.dart:159](<D:/fyp/lib/Screens/Common/change_password_screen.dart:159>) `if (!mounted) return;`; [change_password_screen.dart:183](<D:/fyp/lib/Screens/Common/change_password_screen.dart:183>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### choosemode.dart

[choosemode.dart:1](<D:/fyp/lib/Screens/Common/choosemode.dart:1>) — 429 lines. Actions: `_showMessage`, `continueWithMode`, `buildModeCard`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [choosemode.dart:37](<D:/fyp/lib/Screens/Common/choosemode.dart:37>) `// API request ki loading state`; [choosemode.dart:407](<D:/fyp/lib/Screens/Common/choosemode.dart:407>) `child: CircularProgressIndicator(` |
| Error | [choosemode.dart:48](<D:/fyp/lib/Screens/Common/choosemode.dart:48>) `.showSnackBar(SnackBar(content: Text(message)));`; [choosemode.dart:90](<D:/fyp/lib/Screens/Common/choosemode.dart:90>) `} catch (e) {` |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [choosemode.dart:226](<D:/fyp/lib/Screens/Common/choosemode.dart:226>) `void dispose() {`; [choosemode.dart:229](<D:/fyp/lib/Screens/Common/choosemode.dart:229>) `super.dispose();` |
| Stale response/session guard | [choosemode.dart:45](<D:/fyp/lib/Screens/Common/choosemode.dart:45>) `if (!mounted) return;`; [choosemode.dart:71](<D:/fyp/lib/Screens/Common/choosemode.dart:71>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### contact_information_screen.dart

[contact_information_screen.dart:1](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:1>) — 358 lines. Actions: `_openEmailScreen`, `_openPhoneScreen`, `initState`, `loadContactInformation`, `_openEmergencyContacts`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [contact_information_screen.dart:196](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:196>) `final emailSubtitle = email.trim().isEmpty`; [contact_information_screen.dart:201](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:201>) `final phoneSubtitle = phone.trim().isEmpty` |
| Loading | [contact_information_screen.dart:54](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:54>) `if (_profile == null \|\| _isLoading) return;`; [contact_information_screen.dart:74](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:74>) `if (_profile == null \|\| _isLoading) return;` |
| Error | [contact_information_screen.dart:98](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:98>) `String? _errorMessage;`; [contact_information_screen.dart:115](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:115>) `_errorMessage = null;` |
| Empty | [contact_information_screen.dart:196](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:196>) `final emailSubtitle = email.trim().isEmpty`; [contact_information_screen.dart:201](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:201>) `final phoneSubtitle = phone.trim().isEmpty` |
| Refresh | [contact_information_screen.dart:69](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:69>) `await loadContactInformation();`; [contact_information_screen.dart:87](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:87>) `await loadContactInformation();` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [contact_information_screen.dart:173](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:173>) `void dispose() {`; [contact_information_screen.dart:177](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:177>) `super.dispose();` |
| Stale response/session guard | [contact_information_screen.dart:66](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:66>) `if (!mounted) return;`; [contact_information_screen.dart:84](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:84>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### conversations_screen.dart

[conversations_screen.dart:1](<D:/fyp/lib/Screens/Common/conversations_screen.dart:1>) — 922 lines. Actions: `initState`, `startAutomaticUpdates`, `scheduleRefresh`, `stopAutomaticUpdates`, `didChangeAppLifecycleState`, `verifySession`, `clearPrivateData`, `loadConversations`, `openChat`, `formatTime`, `buildFilters`, `buildConversationCard`, `buildConversationList`, `build`, `dispose`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [conversations_screen.dart:51](<D:/fyp/lib/Screens/Common/conversations_screen.dart:51>) `bool isLoading = false;`; [conversations_screen.dart:128](<D:/fyp/lib/Screens/Common/conversations_screen.dart:128>) `if (!foreground \|\| isLoading \|\| isOpeningChat) {` |
| Error | [conversations_screen.dart:56](<D:/fyp/lib/Screens/Common/conversations_screen.dart:56>) `String? errorMessage;`; [conversations_screen.dart:201](<D:/fyp/lib/Screens/Common/conversations_screen.dart:201>) `errorMessage = 'Session unavailable. Please reopen this screen.';` |
| Empty | [conversations_screen.dart:517](<D:/fyp/lib/Screens/Common/conversations_screen.dart:517>) `String preview = 'No messages yet';`; [conversations_screen.dart:684](<D:/fyp/lib/Screens/Common/conversations_screen.dart:684>) `if (isLoading && conversations.isEmpty) {` |
| Refresh | [conversations_screen.dart:27](<D:/fyp/lib/Screens/Common/conversations_screen.dart:27>) `Timer? refreshTimer;`; [conversations_screen.dart:29](<D:/fyp/lib/Screens/Common/conversations_screen.dart:29>) `// Pending realtime refresh` |
| Realtime | [conversations_screen.dart:104](<D:/fyp/lib/Screens/Common/conversations_screen.dart:104>) `unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe((` |
| Disposal | [conversations_screen.dart:111](<D:/fyp/lib/Screens/Common/conversations_screen.dart:111>) `refreshTimer?.cancel();`; [conversations_screen.dart:140](<D:/fyp/lib/Screens/Common/conversations_screen.dart:140>) `refreshTimer?.cancel();` |
| Stale response/session guard | [conversations_screen.dart:99](<D:/fyp/lib/Screens/Common/conversations_screen.dart:99>) `if (!mounted \|\| !foreground \|\| sessionLost) {`; [conversations_screen.dart:124](<D:/fyp/lib/Screens/Common/conversations_screen.dart:124>) `if (!mounted \|\| sessionLost) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### edit_personal_information_screen.dart

[edit_personal_information_screen.dart:1](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:1>) — 529 lines. Actions: `initState`, `dispose`, `_handleBack`, `_closeScreen`, `_saveChanges`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [edit_personal_information_screen.dart:166](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:166>) `if (!_formKey.currentState!.validate()) {`; [edit_personal_information_screen.dart:355](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:355>) `validator: (value) {` |
| Loading | [edit_personal_information_screen.dart:36](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:36>) `// Save request ki loading state`; [edit_personal_information_screen.dart:506](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:506>) `child: CircularProgressIndicator(` |
| Error | [edit_personal_information_screen.dart:190](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:190>) `} catch (e) {`; [edit_personal_information_screen.dart:207](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:207>) `.showSnackBar(SnackBar(content: Text(error)));` |
| Empty | [edit_personal_information_screen.dart:358](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:358>) `if (name.isEmpty) {` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [edit_personal_information_screen.dart:74](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:74>) `void dispose() {`; [edit_personal_information_screen.dart:75](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:75>) `_nameController.dispose();` |
| Stale response/session guard | [edit_personal_information_screen.dart:136](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:136>) `if (!mounted \|\| discard != true) return;`; [edit_personal_information_screen.dart:145](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:145>) `if (!mounted \|\| _allowPop) return;` |
| Form request keys | [edit_personal_information_screen.dart:213](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:213>) `_closeScreen({'fullName': updatedName, 'gender': updatedGender});` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### emergency_contacts_screen.dart

[emergency_contacts_screen.dart:1](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:1>) — 640 lines. Actions: `initState`, `loadContacts`, `_notifyParent`, `_showMessage`, `_openContactForm`, `_setPrimary`, `_deleteContact`, `_showManageContacts`, `_contactDetails`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [emergency_contacts_screen.dart:39](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:39>) `bool _isLoading = true;`; [emergency_contacts_screen.dart:55](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:55>) `_isLoading = true;` |
| Error | [emergency_contacts_screen.dart:42](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:42>) `String? _errorMessage;`; [emergency_contacts_screen.dart:56](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:56>) `_errorMessage = null;` |
| Empty | [emergency_contacts_screen.dart:123](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:123>) `mustBePrimary: editIndex == null ? _contacts.isEmpty : false,`; [emergency_contacts_screen.dart:283](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:283>) `if (_contacts.isEmpty) {` |
| Refresh | [emergency_contacts_screen.dart:47](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:47>) `loadContacts();`; [emergency_contacts_screen.dart:51](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:51>) `Future<void> loadContacts() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Stale response/session guard | [emergency_contacts_screen.dart:52](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:52>) `if (!mounted) return;`; [emergency_contacts_screen.dart:63](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:63>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### forgot_password_screen.dart

[forgot_password_screen.dart:1](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:1>) — 318 lines. Actions: `isValidPassword`, `resetPassword`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [forgot_password_screen.dart:33](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:33>) `bool isValidPassword(String password) {`; [forgot_password_screen.dart:47](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:47>) `if (!formKey.currentState!.validate()) {` |
| Loading | [forgot_password_screen.dart:29](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:29>) `bool isLoading = false;`; [forgot_password_screen.dart:44](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:44>) `if (isLoading) return;` |
| Error | [forgot_password_screen.dart:73](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:73>) `.showSnackBar(SnackBar(content: Text(error)));`; [forgot_password_screen.dart:86](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:86>) `} catch (_) {` |
| Empty | [forgot_password_screen.dart:189](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:189>) `if (value == null \|\| value.trim().isEmpty) {`; [forgot_password_screen.dart:263](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:263>) `if (value == null \|\| value.isEmpty) {` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [forgot_password_screen.dart:114](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:114>) `void dispose() {`; [forgot_password_screen.dart:116](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:116>) `recoveryController.dispose();` |
| Stale response/session guard | [forgot_password_screen.dart:64](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:64>) `if (!mounted) return;`; [forgot_password_screen.dart:87](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:87>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### gpstestscreen.dart

[gpstestscreen.dart:1](<D:/fyp/lib/Screens/Common/gpstestscreen.dart:1>) — 202 lines. Actions: `initState`, `startTracking`, `stopTracking`, `didChangeAppLifecycleState`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Error | [gpstestscreen.dart:24](<D:/fyp/lib/Screens/Common/gpstestscreen.dart:24>) `String? errorMessage;`; [gpstestscreen.dart:40](<D:/fyp/lib/Screens/Common/gpstestscreen.dart:40>) `errorMessage = null;` |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [gpstestscreen.dart:104](<D:/fyp/lib/Screens/Common/gpstestscreen.dart:104>) `await subscription?.cancel();`; [gpstestscreen.dart:118](<D:/fyp/lib/Screens/Common/gpstestscreen.dart:118>) `void dispose() {` |
| Stale response/session guard | [gpstestscreen.dart:48](<D:/fyp/lib/Screens/Common/gpstestscreen.dart:48>) `if (!mounted \|\| version != trackingVersion) return;`; [gpstestscreen.dart:57](<D:/fyp/lib/Screens/Common/gpstestscreen.dart:57>) `if (!mounted \|\| version != trackingVersion) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Public/draft/display/navigation component; parent/service can own authentication. Persistence: no business rows were changed to verify this screen.

### loginscreen.dart

[loginscreen.dart:1](<D:/fyp/lib/Screens/Common/loginscreen.dart:1>) — 387 lines. Actions: `isValidEmail`, `isValidPhone`, `openHomeScreen`, `startLogin`, `dispose`, `buildOption`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [loginscreen.dart:41](<D:/fyp/lib/Screens/Common/loginscreen.dart:41>) `bool isValidEmail(String email) {`; [loginscreen.dart:46](<D:/fyp/lib/Screens/Common/loginscreen.dart:46>) `bool isValidPhone(String phone) {` |
| Loading | [loginscreen.dart:3](<D:/fyp/lib/Screens/Common/loginscreen.dart:3>) `import 'package:fyp/Screens/Common/mode_loading_screen.dart';`; [loginscreen.dart:309](<D:/fyp/lib/Screens/Common/loginscreen.dart:309>) `loadingColor: Colors.black,` |
| Error | [loginscreen.dart:96](<D:/fyp/lib/Screens/Common/loginscreen.dart:96>) `).showSnackBar(const SnackBar(content: Text('Please fill all fields.')));`; [loginscreen.dart:103](<D:/fyp/lib/Screens/Common/loginscreen.dart:103>) `ScaffoldMessenger.of(context).showSnackBar(` |
| Empty | [loginscreen.dart:93](<D:/fyp/lib/Screens/Common/loginscreen.dart:93>) `if (identifier.isEmpty \|\| password.isEmpty) {` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [loginscreen.dart:162](<D:/fyp/lib/Screens/Common/loginscreen.dart:162>) `void dispose() {`; [loginscreen.dart:164](<D:/fyp/lib/Screens/Common/loginscreen.dart:164>) `passwordController.dispose();` |
| Stale response/session guard | [loginscreen.dart:59](<D:/fyp/lib/Screens/Common/loginscreen.dart:59>) `if (!mounted) return;`; [loginscreen.dart:134](<D:/fyp/lib/Screens/Common/loginscreen.dart:134>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### mode_loading_screen.dart

[mode_loading_screen.dart:1](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:1>) — 205 lines. Actions: `initState`, `loadMode`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [mode_loading_screen.dart:38](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:38>) `bool isLoading = false;`; [mode_loading_screen.dart:55](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:55>) `if (isLoading \|\| !mounted) return;` |
| Error | [mode_loading_screen.dart:40](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:40>) `String? errorMessage;`; [mode_loading_screen.dart:59](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:59>) `errorMessage = null;` |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | [mode_loading_screen.dart:46](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:46>) `loadMode();`; [mode_loading_screen.dart:53](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:53>) `Future<void> loadMode() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [mode_loading_screen.dart:106](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:106>) `void dispose() {`; [mode_loading_screen.dart:109](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:109>) `super.dispose();` |
| Stale response/session guard | [mode_loading_screen.dart:55](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:55>) `if (isLoading \|\| !mounted) return;`; [mode_loading_screen.dart:66](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:66>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### notifications_screen.dart

[notifications_screen.dart:1](<D:/fyp/lib/Screens/Common/notifications_screen.dart:1>) — 1142 lines. Actions: `initState`, `scheduleRefresh`, `isDriverOfRide`, `getRelatedScreen`, `openRelatedScreen`, `hasSameSession`, `clearPrivateData`, `loadNotifications`, `acknowledgeReceivedNotifications`, `updateReadStatus`, `openNotification`, `showNotificationDetails`, `formatTime`, `buildNotificationCard`, `buildNotificationList`, `build`, `dispose`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [notifications_screen.dart:35](<D:/fyp/lib/Screens/Common/notifications_screen.dart:35>) `bool isLoading = false;`; [notifications_screen.dart:89](<D:/fyp/lib/Screens/Common/notifications_screen.dart:89>) `if (isLoading \|\| isUpdating) {` |
| Error | [notifications_screen.dart:39](<D:/fyp/lib/Screens/Common/notifications_screen.dart:39>) `String? errorMessage;`; [notifications_screen.dart:274](<D:/fyp/lib/Screens/Common/notifications_screen.dart:274>) `ScaffoldMessenger.of(context).showSnackBar(` |
| Empty | [notifications_screen.dart:901](<D:/fyp/lib/Screens/Common/notifications_screen.dart:901>) `if (isLoading && notifications.isEmpty) {`; [notifications_screen.dart:924](<D:/fyp/lib/Screens/Common/notifications_screen.dart:924>) `if (notifications.isEmpty) {` |
| Refresh | [notifications_screen.dart:53](<D:/fyp/lib/Screens/Common/notifications_screen.dart:53>) `// Backup refresh timer`; [notifications_screen.dart:54](<D:/fyp/lib/Screens/Common/notifications_screen.dart:54>) `Timer? refreshTimer;` |
| Realtime | [notifications_screen.dart:69](<D:/fyp/lib/Screens/Common/notifications_screen.dart:69>) `unsubscribe = SharedRealtimeService.instance.subscribe((resources) {` |
| Disposal | [notifications_screen.dart:1129](<D:/fyp/lib/Screens/Common/notifications_screen.dart:1129>) `void dispose() {`; [notifications_screen.dart:1134](<D:/fyp/lib/Screens/Common/notifications_screen.dart:1134>) `refreshTimer?.cancel();` |
| Stale response/session guard | [notifications_screen.dart:86](<D:/fyp/lib/Screens/Common/notifications_screen.dart:86>) `if (!mounted \|\| sessionLost) return;`; [notifications_screen.dart:252](<D:/fyp/lib/Screens/Common/notifications_screen.dart:252>) `if (!mounted) return;` |
| Form request keys | [notifications_screen.dart:157](<D:/fyp/lib/Screens/Common/notifications_screen.dart:157>) `case 'RideRequestReceived':`; [notifications_screen.dart:163](<D:/fyp/lib/Screens/Common/notifications_screen.dart:163>) `case 'RideInvitationReceived':`; [notifications_screen.dart:164](<D:/fyp/lib/Screens/Common/notifications_screen.dart:164>) `case 'RideRequestExpired':`; [notifications_screen.dart:168](<D:/fyp/lib/Screens/Common/notifications_screen.dart:168>) `case 'RideRequestRejected':`; [notifications_screen.dart:169](<D:/fyp/lib/Screens/Common/notifications_screen.dart:169>) `case 'RideRequestCancelled':`; [notifications_screen.dart:181](<D:/fyp/lib/Screens/Common/notifications_screen.dart:181>) `case 'BookingConfirmed':`; [notifications_screen.dart:182](<D:/fyp/lib/Screens/Common/notifications_screen.dart:182>) `case 'BookingCancelled':`; [notifications_screen.dart:183](<D:/fyp/lib/Screens/Common/notifications_screen.dart:183>) `case 'PassengerNoShow':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### personalinformationscreen.dart

[personalinformationscreen.dart:1](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:1>) — 262 lines. Actions: `initState`, `_openEditScreen`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [personalinformationscreen.dart:66](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:66>) `final String displayGender = (_gender == null \|\| _gender!.trim().isEmpty)`; [personalinformationscreen.dart:161](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:161>) `_fullName.trim().isEmpty ? 'Not added' : _fullName,` |
| Loading | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Error | [personalinformationscreen.dart:89](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:89>) `ScaffoldMessenger.of(context).showSnackBar(`; [personalinformationscreen.dart:90](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:90>) `const SnackBar(` |
| Empty | [personalinformationscreen.dart:66](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:66>) `final String displayGender = (_gender == null \|\| _gender!.trim().isEmpty)`; [personalinformationscreen.dart:161](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:161>) `_fullName.trim().isEmpty ? 'Not added' : _fullName,` |
| Refresh | [personalinformationscreen.dart:56](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:56>) `// Save Changes ke baad UI refresh karo` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Stale response/session guard | [personalinformationscreen.dart:52](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:52>) `if (!mounted \|\| result == null) {` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Public/draft/display/navigation component; parent/service can own authentication. Persistence: no business rows were changed to verify this screen.

### profilescreen.dart

[profilescreen.dart:1](<D:/fyp/lib/Screens/Common/profilescreen.dart:1>) — 752 lines. Actions: `getFieldLabel`, `loadProfile`, `initState`, `_updateVerificationStatus`, `_completeVerification`, `_openVerificationStatus`, `_handleEligibilityTap`, `buildMenuCard`, `buildRiderSummaryCard`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [profilescreen.dart:66](<D:/fyp/lib/Screens/Common/profilescreen.dart:66>) `// Screen ki loading aur error states`; [profilescreen.dart:67](<D:/fyp/lib/Screens/Common/profilescreen.dart:67>) `bool _isLoading = false;` |
| Error | [profilescreen.dart:68](<D:/fyp/lib/Screens/Common/profilescreen.dart:68>) `String? _errorMessage;`; [profilescreen.dart:100](<D:/fyp/lib/Screens/Common/profilescreen.dart:100>) `_errorMessage = null;` |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | [profilescreen.dart:93](<D:/fyp/lib/Screens/Common/profilescreen.dart:93>) `Future<void> loadProfile() async {`; [profilescreen.dart:145](<D:/fyp/lib/Screens/Common/profilescreen.dart:145>) `loadProfile();` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [profilescreen.dart:359](<D:/fyp/lib/Screens/Common/profilescreen.dart:359>) `void dispose() {`; [profilescreen.dart:363](<D:/fyp/lib/Screens/Common/profilescreen.dart:363>) `super.dispose();` |
| Stale response/session guard | [profilescreen.dart:108](<D:/fyp/lib/Screens/Common/profilescreen.dart:108>) `if (!mounted) return;`; [profilescreen.dart:116](<D:/fyp/lib/Screens/Common/profilescreen.dart:116>) `if (!mounted) return;` |
| Form request keys | [profilescreen.dart:72](<D:/fyp/lib/Screens/Common/profilescreen.dart:72>) `case 'fullName':`; [profilescreen.dart:75](<D:/fyp/lib/Screens/Common/profilescreen.dart:75>) `case 'email':`; [profilescreen.dart:78](<D:/fyp/lib/Screens/Common/profilescreen.dart:78>) `case 'phoneNumber':`; [profilescreen.dart:81](<D:/fyp/lib/Screens/Common/profilescreen.dart:81>) `case 'gender':`; [profilescreen.dart:84](<D:/fyp/lib/Screens/Common/profilescreen.dart:84>) `case 'emergencyContacts':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### profilesetup.dart

[profilesetup.dart:1](<D:/fyp/lib/Screens/Common/profilesetup.dart:1>) — 763 lines. Actions: `dispose`, `isValidEmail`, `normalizePhone`, `isValidPhone`, `showError`, `openChooseMode`, `openLogin`, `hasDuplicateContacts`, `addContact`, `removeContact`, `completeProfile`, `dispose`, `buildEmergencyContact`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [profilesetup.dart:62](<D:/fyp/lib/Screens/Common/profilesetup.dart:62>) `bool isValidEmail(String email) {`; [profilesetup.dart:87](<D:/fyp/lib/Screens/Common/profilesetup.dart:87>) `bool isValidPhone(String phone) {` |
| Loading | [profilesetup.dart:52](<D:/fyp/lib/Screens/Common/profilesetup.dart:52>) `// Signup request ki loading state`; [profilesetup.dart:53](<D:/fyp/lib/Screens/Common/profilesetup.dart:53>) `bool isLoading = false;` |
| Error | [profilesetup.dart:94](<D:/fyp/lib/Screens/Common/profilesetup.dart:94>) `.showSnackBar(SnackBar(content: Text(message)));`; [profilesetup.dart:301](<D:/fyp/lib/Screens/Common/profilesetup.dart:301>) `} catch (e) {` |
| Empty | [profilesetup.dart:197](<D:/fyp/lib/Screens/Common/profilesetup.dart:197>) `otherContact: otherContact.isEmpty ? null : otherContact,`; [profilesetup.dart:220](<D:/fyp/lib/Screens/Common/profilesetup.dart:220>) `if (contacts.isEmpty) {` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [profilesetup.dart:19](<D:/fyp/lib/Screens/Common/profilesetup.dart:19>) `void dispose() {`; [profilesetup.dart:20](<D:/fyp/lib/Screens/Common/profilesetup.dart:20>) `nameController.dispose();` |
| Stale response/session guard | [profilesetup.dart:261](<D:/fyp/lib/Screens/Common/profilesetup.dart:261>) `if (!mounted) return;`; [profilesetup.dart:268](<D:/fyp/lib/Screens/Common/profilesetup.dart:268>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### registrationscreen.dart

[registrationscreen.dart:1](<D:/fyp/lib/Screens/Common/registrationscreen.dart:1>) — 182 lines. Actions: `openSignup`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Error | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Stale response/session guard | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Public/draft/display/navigation component; parent/service can own authentication. Persistence: no business rows were changed to verify this screen.

### ridechat.dart

[ridechat.dart:1](<D:/fyp/lib/Screens/Common/ridechat.dart:1>) — 952 lines. Actions: `initState`, `getLatestUnreadMessageId`, `markIncomingMessagesAsRead`, `scheduleReadReceipt`, `startPolling`, `scheduleRefresh`, `flushRefresh`, `didChangeAppLifecycleState`, `dispose`, `mergeMessages`, `clearIfCommitted`, `denyAccess`, `verifyChatSession`, `loadMessages`, `scrollToBottom`, `send`, `timeLabel`, `bubble`, `quickReply`, `composer`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [ridechat.dart:834](<D:/fyp/lib/Screens/Common/ridechat.dart:834>) `final name = widget.participantName.trim().isEmpty` |
| Loading | [ridechat.dart:76](<D:/fyp/lib/Screens/Common/ridechat.dart:76>) `bool loading = false;`; [ridechat.dart:136](<D:/fyp/lib/Screens/Common/ridechat.dart:136>) `loading \|\|` |
| Error | [ridechat.dart:209](<D:/fyp/lib/Screens/Common/ridechat.dart:209>) `} catch (_) {`; [ridechat.dart:487](<D:/fyp/lib/Screens/Common/ridechat.dart:487>) `} catch (_) {` |
| Empty | [ridechat.dart:538](<D:/fyp/lib/Screens/Common/ridechat.dart:538>) `if (text.isEmpty \|\| text.length > 500) return;`; [ridechat.dart:834](<D:/fyp/lib/Screens/Common/ridechat.dart:834>) `final name = widget.participantName.trim().isEmpty` |
| Refresh | [ridechat.dart:71](<D:/fyp/lib/Screens/Common/ridechat.dart:71>) `bool refreshQueued = false;`; [ridechat.dart:200](<D:/fyp/lib/Screens/Common/ridechat.dart:200>) `refreshQueued = true;` |
| Realtime | [ridechat.dart:249](<D:/fyp/lib/Screens/Common/ridechat.dart:249>) `unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(` |
| Disposal | [ridechat.dart:244](<D:/fyp/lib/Screens/Common/ridechat.dart:244>) `timer?.cancel();`; [ridechat.dart:268](<D:/fyp/lib/Screens/Common/ridechat.dart:268>) `eventTimer?.cancel();` |
| Stale response/session guard | [ridechat.dart:83](<D:/fyp/lib/Screens/Common/ridechat.dart:83>) `int generation = 0;`; [ridechat.dart:133](<D:/fyp/lib/Screens/Common/ridechat.dart:133>) `if (!mounted \|\|` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### safety_security_screen.dart

[safety_security_screen.dart:1](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:1>) — 421 lines. Actions: `initState`, `_openChangePassword`, `loadSafetyInformation`, `_showMessage`, `_openRecoveryCode`, `_openEmergencyContacts`, `_openAccountVerification`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [safety_security_screen.dart:183](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:183>) `if (email.trim().isEmpty) {`; [safety_security_screen.dart:192](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:192>) `if (phone.trim().isEmpty) {` |
| Loading | [safety_security_screen.dart:65](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:65>) `bool _isLoading = true;`; [safety_security_screen.dart:78](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:78>) `if (_isLoading) return;` |
| Error | [safety_security_screen.dart:66](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:66>) `String? _errorMessage;`; [safety_security_screen.dart:94](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:94>) `_errorMessage = null;` |
| Empty | [safety_security_screen.dart:183](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:183>) `if (email.trim().isEmpty) {`; [safety_security_screen.dart:192](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:192>) `if (phone.trim().isEmpty) {` |
| Refresh | [safety_security_screen.dart:73](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:73>) `loadSafetyInformation();`; [safety_security_screen.dart:89](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:89>) `Future<void> loadSafetyInformation() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [safety_security_screen.dart:245](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:245>) `void dispose() {`; [safety_security_screen.dart:247](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:247>) `super.dispose();` |
| Stale response/session guard | [safety_security_screen.dart:90](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:90>) `if (!mounted) return;`; [safety_security_screen.dart:101](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:101>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### saved_locations_screen.dart

[saved_locations_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:1>) — 841 lines. Actions: `initState`, `verifySession`, `clearSessionData`, `loadLocations`, `openLocationForm`, `deleteLocation`, `showMessage`, `didChangeAppLifecycleState`, `buildAddButton`, `buildLocationMenu`, `buildLocationCard`, `buildEmptyState`, `buildLoading`, `buildError`, `build`, `dispose`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [saved_locations_screen.dart:37](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:37>) `bool isLoading = false;`; [saved_locations_screen.dart:58](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:58>) `isLoading \|\|` |
| Error | [saved_locations_screen.dart:48](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:48>) `String? errorMessage;`; [saved_locations_screen.dart:62](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:62>) `errorMessage != null \|\|` |
| Empty | [saved_locations_screen.dart:626](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:626>) `Widget buildEmptyState() {`; [saved_locations_screen.dart:637](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:637>) `'No saved places yet',` |
| Refresh | [saved_locations_screen.dart:84](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:84>) `loadLocations();`; [saved_locations_screen.dart:125](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:125>) `Future<void> loadLocations() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [saved_locations_screen.dart:831](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:831>) `void dispose() {`; [saved_locations_screen.dart:834](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:834>) `WidgetsBinding.instance.removeObserver(this);` |
| Stale response/session guard | [saved_locations_screen.dart:46](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:46>) `int generation = 0;`; [saved_locations_screen.dart:106](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:106>) `if (!mounted) return;` |
| Form request keys | [saved_locations_screen.dart:443](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:443>) `case 'home':`; [saved_locations_screen.dart:446](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:446>) `case 'office':`; [saved_locations_screen.dart:447](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:447>) `case 'work':`; [saved_locations_screen.dart:450](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:450>) `case 'university':`; [saved_locations_screen.dart:451](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:451>) `case 'college':`; [saved_locations_screen.dart:452](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:452>) `case 'school':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### saved_location_form.dart

[saved_location_form.dart:1](<D:/fyp/lib/Screens/Common/saved_location_form.dart:1>) — 783 lines. Actions: `initState`, `initializeForm`, `verifySession`, `clearSessionData`, `didChangeAppLifecycleState`, `checkSessionOnResume`, `addressChanged`, `searchLocations`, `selectLocation`, `closeSuggestions`, `saveLocation`, `inputCard`, `build`, `dispose`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [saved_location_form.dart:578](<D:/fyp/lib/Screens/Common/saved_location_form.dart:578>) `child: CircularProgressIndicator(color: AppColors.orange),`; [saved_location_form.dart:681](<D:/fyp/lib/Screens/Common/saved_location_form.dart:681>) `isLoading: isSearching,` |
| Error | [saved_location_form.dart:85](<D:/fyp/lib/Screens/Common/saved_location_form.dart:85>) `String? errorMessage;`; [saved_location_form.dart:147](<D:/fyp/lib/Screens/Common/saved_location_form.dart:147>) `} catch (_) {` |
| Empty | [saved_location_form.dart:398](<D:/fyp/lib/Screens/Common/saved_location_form.dart:398>) `if (name.isEmpty \|\| name.length > 100) {`; [saved_location_form.dart:406](<D:/fyp/lib/Screens/Common/saved_location_form.dart:406>) `if (address.isEmpty \|\| address.length > 300 \|\| lat == null \|\| lng == null) {` |
| Refresh | [saved_location_form.dart:500](<D:/fyp/lib/Screens/Common/saved_location_form.dart:500>) `'Return to Saved Places and refresh '` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [saved_location_form.dart:769](<D:/fyp/lib/Screens/Common/saved_location_form.dart:769>) `void dispose() {`; [saved_location_form.dart:772](<D:/fyp/lib/Screens/Common/saved_location_form.dart:772>) `WidgetsBinding.instance.removeObserver(this);` |
| Stale response/session guard | [saved_location_form.dart:129](<D:/fyp/lib/Screens/Common/saved_location_form.dart:129>) `if (!mounted) return;`; [saved_location_form.dart:166](<D:/fyp/lib/Screens/Common/saved_location_form.dart:166>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### saved_routes_screen.dart

[saved_routes_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:1>) — 1216 lines. Actions: `confirmRiderStopovers`, `openRiderRoute`, `buildUseRouteButton`, `initState`, `verifySession`, `isAuthenticationError`, `clearSessionData`, `loadRoutes`, `openRouteForm`, `deleteRoute`, `showMessage`, `didChangeAppLifecycleState`, `getStopovers`, `buildRoutePoint`, `buildRouteLocations`, `buildRouteMenu`, `buildRouteCard`, `buildAddButton`, `buildEmptyState`, `buildLoading`, `buildError`, `buildHeading`, `build`, `dispose`.

| Concern | Source evidence |
| --- | --- |
| Validation | [saved_routes_screen.dart:76](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:76>) `savedPlacesService.validateCoordinates(lat, lng);`; [saved_routes_screen.dart:163](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:163>) `final pickupText = savedPlacesService.validateText(` |
| Loading | [saved_routes_screen.dart:42](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:42>) `bool isLoading = false;`; [saved_routes_screen.dart:59](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:59>) `isLoading \|\|` |
| Error | [saved_routes_screen.dart:52](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:52>) `String? errorMessage;`; [saved_routes_screen.dart:63](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:63>) `errorMessage != null \|\|` |
| Empty | [saved_routes_screen.dart:226](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:226>) `if (preview.routes.isEmpty) {`; [saved_routes_screen.dart:227](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:227>) `throw StateError('No suitable route found.');` |
| Refresh | [saved_routes_screen.dart:282](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:282>) `await loadRoutes();`; [saved_routes_screen.dart:330](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:330>) `loadRoutes();` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [saved_routes_screen.dart:1206](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:1206>) `void dispose() {`; [saved_routes_screen.dart:1209](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:1209>) `WidgetsBinding.instance.removeObserver(this);` |
| Stale response/session guard | [saved_routes_screen.dart:50](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:50>) `int generation = 0;`; [saved_routes_screen.dart:122](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:122>) `if (!mounted \|\|` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### saved_route_form.dart

[saved_route_form.dart:1](<D:/fyp/lib/Screens/Common/saved_route_form.dart:1>) — 1402 lines. Actions: `initState`, `verifySession`, `isAuthenticationError`, `clearSessionData`, `createPoint`, `loadForm`, `populateRoute`, `openLocationSelector`, `closeLocationSelector`, `searchChanged`, `searchLocations`, `applyPoint`, `selectSearchResult`, `selectSavedLocation`, `removeStopover`, `saveRoute`, `didChangeAppLifecycleState`, `inputCard`, `buildPoint`, `buildLocationSelector`, `buildAddStopover`, `buildForm`, `buildSaveButton`, `buildError`, `build`, `dispose`.

| Concern | Source evidence |
| --- | --- |
| Validation | [saved_route_form.dart:204](<D:/fyp/lib/Screens/Common/saved_route_form.dart:204>) `savedPlacesService.validateCoordinates(lat, lng);`; [saved_route_form.dart:207](<D:/fyp/lib/Screens/Common/saved_route_form.dart:207>) `'locationName': savedPlacesService.validateText(` |
| Loading | [saved_route_form.dart:74](<D:/fyp/lib/Screens/Common/saved_route_form.dart:74>) `bool isLoading = false;`; [saved_route_form.dart:115](<D:/fyp/lib/Screens/Common/saved_route_form.dart:115>) `!isLoading &&` |
| Error | [saved_route_form.dart:98](<D:/fyp/lib/Screens/Common/saved_route_form.dart:98>) `String? errorMessage;`; [saved_route_form.dart:184](<D:/fyp/lib/Screens/Common/saved_route_form.dart:184>) `errorMessage = 'Session unavailable. Please reopen this screen.';` |
| Empty | [saved_route_form.dart:640](<D:/fyp/lib/Screens/Common/saved_route_form.dart:640>) `if (name.isEmpty \|\| name.length > 100) {` |
| Refresh | [saved_route_form.dart:142](<D:/fyp/lib/Screens/Common/saved_route_form.dart:142>) `loadForm();`; [saved_route_form.dart:223](<D:/fyp/lib/Screens/Common/saved_route_form.dart:223>) `Future<void> loadForm() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [saved_route_form.dart:1387](<D:/fyp/lib/Screens/Common/saved_route_form.dart:1387>) `void dispose() {`; [saved_route_form.dart:1391](<D:/fyp/lib/Screens/Common/saved_route_form.dart:1391>) `WidgetsBinding.instance.removeObserver(this);` |
| Stale response/session guard | [saved_route_form.dart:92](<D:/fyp/lib/Screens/Common/saved_route_form.dart:92>) `int generation = 0;`; [saved_route_form.dart:163](<D:/fyp/lib/Screens/Common/saved_route_form.dart:163>) `if (!mounted) return;` |
| Form request keys | [saved_route_form.dart:207](<D:/fyp/lib/Screens/Common/saved_route_form.dart:207>) `'locationName': savedPlacesService.validateText(`; [saved_route_form.dart:213](<D:/fyp/lib/Screens/Common/saved_route_form.dart:213>) `'latitude': lat,`; [saved_route_form.dart:215](<D:/fyp/lib/Screens/Common/saved_route_form.dart:215>) `'longitude': lng,` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### setpassword.dart

[setpassword.dart:1](<D:/fyp/lib/Screens/Common/setpassword.dart:1>) — 390 lines. Actions: `initState`, `updateScreen`, `dispose`, `buildRequirement`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [setpassword.dart:49](<D:/fyp/lib/Screens/Common/setpassword.dart:49>) `Widget buildRequirement(String title, bool isValid) {`; [setpassword.dart:56](<D:/fyp/lib/Screens/Common/setpassword.dart:56>) `isValid ? Icons.check_circle : Icons.radio_button_unchecked,` |
| Loading | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Error | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [setpassword.dart:42](<D:/fyp/lib/Screens/Common/setpassword.dart:42>) `void dispose() {`; [setpassword.dart:43](<D:/fyp/lib/Screens/Common/setpassword.dart:43>) `passwordController.dispose();` |
| Stale response/session guard | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Public/draft/display/navigation component; parent/service can own authentication. Persistence: no business rows were changed to verify this screen.

### signup.dart

[signup.dart:1](<D:/fyp/lib/Screens/Common/signup.dart:1>) — 254 lines. Actions: `isValidEmail`, `isValidPhone`, `showError`, `continueRegistration`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [signup.dart:21](<D:/fyp/lib/Screens/Common/signup.dart:21>) `bool isValidEmail(String email) {`; [signup.dart:26](<D:/fyp/lib/Screens/Common/signup.dart:26>) `bool isValidPhone(String phone) {` |
| Loading | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Error | [signup.dart:37](<D:/fyp/lib/Screens/Common/signup.dart:37>) `.showSnackBar(SnackBar(content: Text(message)));` |
| Empty | [signup.dart:46](<D:/fyp/lib/Screens/Common/signup.dart:46>) `if (enteredValue.isEmpty) {` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [signup.dart:86](<D:/fyp/lib/Screens/Common/signup.dart:86>) `void dispose() {`; [signup.dart:87](<D:/fyp/lib/Screens/Common/signup.dart:87>) `inputController.dispose();` |
| Stale response/session guard | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Public/draft/display/navigation component; parent/service can own authentication. Persistence: no business rows were changed to verify this screen.

### splash.dart

[splash.dart:1](<D:/fyp/lib/Screens/Common/splash.dart:1>) — 219 lines. Actions: `restoreSession`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [splash.dart:3](<D:/fyp/lib/Screens/Common/splash.dart:3>) `import 'package:fyp/Screens/Common/mode_loading_screen.dart';` |
| Error | [splash.dart:40](<D:/fyp/lib/Screens/Common/splash.dart:40>) `} catch (_) {` |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [splash.dart:69](<D:/fyp/lib/Screens/Common/splash.dart:69>) `void dispose() {`; [splash.dart:74](<D:/fyp/lib/Screens/Common/splash.dart:74>) `super.dispose();` |
| Stale response/session guard | [splash.dart:46](<D:/fyp/lib/Screens/Common/splash.dart:46>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### add_edit_vehicle_screen.dart

[add_edit_vehicle_screen.dart:1](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:1>) — 834 lines. Actions: `initState`, `_validateText`, `_validateYear`, `_validateCapacity`, `_normalizeRegistration`, `_validateRegistration`, `_showMessage`, `_saveVehicle`, `_buildVehicleType`, `_field`, `_buildVehicleForm`, `_buildInformationCard`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [add_edit_vehicle_screen.dart:108](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:108>) `String? _validateText(String? value) {`; [add_edit_vehicle_screen.dart:109](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:109>) `if ((value ?? '').trim().isEmpty) {` |
| Loading | [add_edit_vehicle_screen.dart:809](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:809>) `child: CircularProgressIndicator(` |
| Error | [add_edit_vehicle_screen.dart:196](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:196>) `.showSnackBar(SnackBar(content: Text(message)));`; [add_edit_vehicle_screen.dart:260](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:260>) `} catch (_) {` |
| Empty | [add_edit_vehicle_screen.dart:109](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:109>) `if ((value ?? '').trim().isEmpty) {`; [add_edit_vehicle_screen.dart:172](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:172>) `if (normalized.isEmpty \|\| registration.length > 30) {` |
| Refresh | [add_edit_vehicle_screen.dart:319](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:319>) `'Go back and refresh your vehicles.',` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [add_edit_vehicle_screen.dart:659](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:659>) `void dispose() {`; [add_edit_vehicle_screen.dart:661](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:661>) `_make.dispose();` |
| Stale response/session guard | [add_edit_vehicle_screen.dart:193](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:193>) `if (!mounted) return;`; [add_edit_vehicle_screen.dart:294](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:294>) `if (!mounted) return;` |
| Form request keys | [add_edit_vehicle_screen.dart:217](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:217>) `'vehicleType': _vehicleType,`; [add_edit_vehicle_screen.dart:219](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:219>) `'make': _make.text.trim(),`; [add_edit_vehicle_screen.dart:221](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:221>) `'model': _model.text.trim(),`; [add_edit_vehicle_screen.dart:223](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:223>) `'modelYear': int.parse(_year.text.trim()),`; [add_edit_vehicle_screen.dart:225](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:225>) `'color': _color.text.trim(),`; [add_edit_vehicle_screen.dart:227](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:227>) `'passengerCapacity': int.parse(_capacity.text.trim()),` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driverbookings.dart

[driverbookings.dart:1](<D:/fyp/lib/Screens/Driver/driverbookings.dart:1>) — 554 lines. Actions: `initState`, `dispose`, `loadBookings`, `showMessage`, `cancelBooking`, `formatAmount`, `formatTime`, `detailRow`, `buildSeats`, `bookingCard`, `buildContent`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [driverbookings.dart:37](<D:/fyp/lib/Screens/Driver/driverbookings.dart:37>) `bool isLoading = true;`; [driverbookings.dart:62](<D:/fyp/lib/Screens/Driver/driverbookings.dart:62>) `isLoading = true;` |
| Error | [driverbookings.dart:40](<D:/fyp/lib/Screens/Driver/driverbookings.dart:40>) `String? errorMessage;`; [driverbookings.dart:63](<D:/fyp/lib/Screens/Driver/driverbookings.dart:63>) `errorMessage = null;` |
| Empty | [driverbookings.dart:275](<D:/fyp/lib/Screens/Driver/driverbookings.dart:275>) `if (value is! List \|\| value.isEmpty) {`; [driverbookings.dart:508](<D:/fyp/lib/Screens/Driver/driverbookings.dart:508>) `if (bookings.isEmpty)` |
| Refresh | [driverbookings.dart:45](<D:/fyp/lib/Screens/Driver/driverbookings.dart:45>) `loadBookings();`; [driverbookings.dart:58](<D:/fyp/lib/Screens/Driver/driverbookings.dart:58>) `Future<void> loadBookings() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driverbookings.dart:49](<D:/fyp/lib/Screens/Driver/driverbookings.dart:49>) `void dispose() {`; [driverbookings.dart:51](<D:/fyp/lib/Screens/Driver/driverbookings.dart:51>) `super.dispose();` |
| Stale response/session guard | [driverbookings.dart:59](<D:/fyp/lib/Screens/Driver/driverbookings.dart:59>) `if (!mounted) return;`; [driverbookings.dart:69](<D:/fyp/lib/Screens/Driver/driverbookings.dart:69>) `if (!mounted) return;` |
| Form request keys | [driverbookings.dart:220](<D:/fyp/lib/Screens/Driver/driverbookings.dart:220>) `case 'Confirmed':`; [driverbookings.dart:223](<D:/fyp/lib/Screens/Driver/driverbookings.dart:223>) `case 'Arrived':`; [driverbookings.dart:224](<D:/fyp/lib/Screens/Driver/driverbookings.dart:224>) `case 'PickedUp':`; [driverbookings.dart:227](<D:/fyp/lib/Screens/Driver/driverbookings.dart:227>) `case 'Completed':`; [driverbookings.dart:230](<D:/fyp/lib/Screens/Driver/driverbookings.dart:230>) `case 'Cancelled':`; [driverbookings.dart:231](<D:/fyp/lib/Screens/Driver/driverbookings.dart:231>) `case 'NoShow':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driverdeparturepreferences.dart

[driverdeparturepreferences.dart:1](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:1>) — 1033 lines. Actions: `initState`, `dispose`, `loadPreferences`, `selectRideMode`, `selectDate`, `selectTime`, `showMessage`, `sectionCard`, `sectionTitle`, `modeCard`, `buildRideMode`, `buildDepartureCard`, `changeLuggage`, `buildLuggageCard`, `preferenceTitle`, `preferenceCard`, `buildPreferencesCard`, `summaryRow`, `buildJourneySummary`, `buildPreferenceData`, `coordinateToJson`, `buildRideData`, `continueJourney`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [driverdeparturepreferences.dart:189](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:189>) `final availablePreferences = JourneyPreferences.validateCatalog(result);` |
| Loading | [driverdeparturepreferences.dart:103](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:103>) `bool isLoading = true;`; [driverdeparturepreferences.dart:155](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:155>) `if (isLoading \|\| errorMessage != null) {` |
| Error | [driverdeparturepreferences.dart:105](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:105>) `String? errorMessage;`; [driverdeparturepreferences.dart:155](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:155>) `if (isLoading \|\| errorMessage != null) {` |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | [driverdeparturepreferences.dart:115](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:115>) `loadPreferences();`; [driverdeparturepreferences.dart:180](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:180>) `Future<void> loadPreferences() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driverdeparturepreferences.dart:119](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:119>) `void dispose() {`; [driverdeparturepreferences.dart:120](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:120>) `luggageController.dispose();` |
| Stale response/session guard | [driverdeparturepreferences.dart:199](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:199>) `if (!mounted) return;`; [driverdeparturepreferences.dart:211](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:211>) `if (!mounted) return;` |
| Form request keys | [driverdeparturepreferences.dart:643](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:643>) `return JourneyPreferences.title({'preferenceCode': code});`; [driverdeparturepreferences.dart:797](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:797>) `'preferenceId': id,`; [driverdeparturepreferences.dart:799](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:799>) `'booleanValue': value,`; [driverdeparturepreferences.dart:801](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:801>) `'numberValue': null,`; [driverdeparturepreferences.dart:803](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:803>) `'allowCompromise': compromiseValues[id] ?? false,`; [driverdeparturepreferences.dart:815](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:815>) `return {'latitude': point.latitude, 'longitude': point.longitude};`; [driverdeparturepreferences.dart:824](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:824>) `'visibility': 'Public',`; [driverdeparturepreferences.dart:826](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:826>) `'vehicleId': widget.vehicleId,` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driverhome.dart

[driverhome.dart:1](<D:/fyp/lib/Screens/Driver/driverhome.dart:1>) — 1951 lines. Actions: `switchToRiderMode`, `loadRoutePreview`, `openSavedRoutes`, `_startLocationSearch`, `openMyRides`, `_closeLocationSearch`, `openSavedPlaces`, `loadProfile`, `initState`, `loadDrawerPhoto`, `dispose`, `openProfile`, `onPickupChanged`, `onDestinationChanged`, `_onLocationFieldTap`, `_selectLocationResult`, `_formatCoordinates`, `_loadLocationName`, `useCurrentLocation`, `loadCurrentLocation`, `selectDestination`, `_findMapLocation`, `openFullMap`, `showMessage`, `_getRequirementLabel`, `_showEligibilityDialog`, `_requireDriverEligibility`, `_runDriverTask`, `_handleOfferRide`, `_onDriverDrawerItem`, `quickAction`, `buildRoutePreview`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [driverhome.dart:65](<D:/fyp/lib/Screens/Driver/driverhome.dart:65>) `// Search request ka loading status`; [driverhome.dart:74](<D:/fyp/lib/Screens/Driver/driverhome.dart:74>) `bool isLoadingRoute = false;` |
| Error | [driverhome.dart:126](<D:/fyp/lib/Screens/Driver/driverhome.dart:126>) `} catch (e) {`; [driverhome.dart:244](<D:/fyp/lib/Screens/Driver/driverhome.dart:244>) `} on StateError catch (e) {` |
| Empty | [driverhome.dart:235](<D:/fyp/lib/Screens/Driver/driverhome.dart:235>) `if (result.routes.isEmpty) {`; [driverhome.dart:236](<D:/fyp/lib/Screens/Driver/driverhome.dart:236>) `throw StateError('No suitable route found.');` |
| Refresh | [driverhome.dart:198](<D:/fyp/lib/Screens/Driver/driverhome.dart:198>) `Future<void> loadRoutePreview() async {`; [driverhome.dart:514](<D:/fyp/lib/Screens/Driver/driverhome.dart:514>) `Future<void> loadProfile({bool includePhoto = true}) async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driverhome.dart:379](<D:/fyp/lib/Screens/Driver/driverhome.dart:379>) `_searchTimer?.cancel();`; [driverhome.dart:457](<D:/fyp/lib/Screens/Driver/driverhome.dart:457>) `_searchTimer?.cancel();` |
| Stale response/session guard | [driverhome.dart:116](<D:/fyp/lib/Screens/Driver/driverhome.dart:116>) `if (!mounted) return;`; [driverhome.dart:127](<D:/fyp/lib/Screens/Driver/driverhome.dart:127>) `if (!mounted) return;` |
| Form request keys | [driverhome.dart:1053](<D:/fyp/lib/Screens/Driver/driverhome.dart:1053>) `case 'DriverVerification':`; [driverhome.dart:1056](<D:/fyp/lib/Screens/Driver/driverhome.dart:1056>) `case 'VerifiedVehicle':`; [driverhome.dart:1059](<D:/fyp/lib/Screens/Driver/driverhome.dart:1059>) `case 'EmergencyContact':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driverincomingrequests.dart

[driverincomingrequests.dart:1](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:1>) — 309 lines. Actions: `initState`, `dispose`, `loadRequests`, `openRequest`, `formatAmount`, `requestCard`, `buildContent`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [driverincomingrequests.dart:35](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:35>) `bool isLoading = true;`; [driverincomingrequests.dart:58](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:58>) `isLoading = true;` |
| Error | [driverincomingrequests.dart:36](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:36>) `String? errorMessage;`; [driverincomingrequests.dart:59](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:59>) `errorMessage = null;` |
| Empty | [driverincomingrequests.dart:282](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:282>) `if (requests.isEmpty)`; [driverincomingrequests.dart:286](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:286>) `child: Center(child: Text('No incoming requests yet.')),` |
| Refresh | [driverincomingrequests.dart:41](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:41>) `loadRequests();`; [driverincomingrequests.dart:54](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:54>) `Future<void> loadRequests() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driverincomingrequests.dart:45](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:45>) `void dispose() {`; [driverincomingrequests.dart:47](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:47>) `super.dispose();` |
| Stale response/session guard | [driverincomingrequests.dart:55](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:55>) `if (!mounted) return;`; [driverincomingrequests.dart:65](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:65>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driverjourney.dart

[driverjourney.dart:1](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1>) — 2224 lines. Actions: `loadPassengerRatings`, `openPassengerRating`, `buildPassengerRatingRow`, `buildPassengerRatings`, `initState`, `startAutomaticUpdates`, `scheduleRefresh`, `stopAutomaticUpdates`, `didChangeAppLifecycleState`, `didUpdateWidget`, `dispose`, `verifySession`, `clearSessionData`, `loadRide`, `showMessage`, `performAction`, `passengerActions`, `markNoShow`, `valueText`, `passengerName`, `formatDate`, `validAmount`, `formatAmount`, `assignedSeats`, `passengerStatus`, `openChat`, `card`, `title`, `label`, `detailRow`, `locationRow`, `passengerAvatar`, `actionButton`, `buildPassenger`, `buildPassengers`, `buildHistoricalPassengers`, `buildJourneyDetails`, `buildFinancialSummary`, `buildCompletedSummary`, `buildCancelledSummary`, `buildJourneyStatus`, `buildActiveJourney`, `buildError`, `buildContent`, `buildHeader`, `buildConnectionWarning`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [driverjourney.dart:1063](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1063>) `if (value is! String \|\| value.trim().isEmpty) {` |
| Loading | [driverjourney.dart:63](<D:/fyp/lib/Screens/Driver/driverjourney.dart:63>) `bool loadingRatings = false;`; [driverjourney.dart:188](<D:/fyp/lib/Screens/Driver/driverjourney.dart:188>) `loadingRatings \|\|` |
| Error | [driverjourney.dart:95](<D:/fyp/lib/Screens/Driver/driverjourney.dart:95>) `String? errorMessage;`; [driverjourney.dart:135](<D:/fyp/lib/Screens/Driver/driverjourney.dart:135>) `errorMessage != null;` |
| Empty | [driverjourney.dart:216](<D:/fyp/lib/Screens/Driver/driverjourney.dart:216>) `if (pendingIds.isEmpty) return;`; [driverjourney.dart:554](<D:/fyp/lib/Screens/Driver/driverjourney.dart:554>) `if (!completedRide \|\| completedPassengers.isEmpty \|\| sessionInvalid) {` |
| Refresh | [driverjourney.dart:90](<D:/fyp/lib/Screens/Driver/driverjourney.dart:90>) `bool refreshQueued = false;`; [driverjourney.dart:99](<D:/fyp/lib/Screens/Driver/driverjourney.dart:99>) `Timer? refreshTimer;` |
| Realtime | [driverjourney.dart:615](<D:/fyp/lib/Screens/Driver/driverjourney.dart:615>) `unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(` |
| Disposal | [driverjourney.dart:612](<D:/fyp/lib/Screens/Driver/driverjourney.dart:612>) `refreshTimer?.cancel();`; [driverjourney.dart:642](<D:/fyp/lib/Screens/Driver/driverjourney.dart:642>) `refreshTimer?.cancel();` |
| Stale response/session guard | [driverjourney.dart:106](<D:/fyp/lib/Screens/Driver/driverjourney.dart:106>) `int generation = 0;`; [driverjourney.dart:120](<D:/fyp/lib/Screens/Driver/driverjourney.dart:120>) `mounted &&` |
| Form request keys | [driverjourney.dart:1195](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1195>) `case 'Confirmed':`; [driverjourney.dart:1198](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1198>) `case 'Arrived':`; [driverjourney.dart:1201](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1201>) `case 'PickedUp':`; [driverjourney.dart:1204](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1204>) `case 'Completed':`; [driverjourney.dart:1207](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1207>) `case 'NoShow':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driverliveresponses.dart

[driverliveresponses.dart:1](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:1>) — 1805 lines. Actions: `initState`, `startUpdates`, `scheduleRefresh`, `stopUpdates`, `didChangeAppLifecycleState`, `dispose`, `verifySession`, `validResponse`, `clearPrivateData`, `refreshResponses`, `refreshMatches`, `openRequest`, `alreadyInvited`, `canInvite`, `confirmInvitation`, `sendInvitation`, `showMessage`, `valueText`, `formatDateTime`, `formatNumber`, `formatAmount`, `statusText`, `card`, `title`, `label`, `detailRow`, `locationRow`, `identity`, `primary`, `contribution`, `requestCard`, `matchCard`, `sentCard`, `tabItem`, `buildTabs`, `emptyState`, `connectionNotice`, `buildHistory`, `buildRequests`, `buildMatches`, `buildSent`, `tabContent`, `buildHeader`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [driverliveresponses.dart:465](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:465>) `final definitions = JourneyPreferences.validateCatalog(`; [driverliveresponses.dart:913](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:913>) `if (value is! String \|\| value.trim().isEmpty) {` |
| Loading | [driverliveresponses.dart:1534](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:1534>) `child: CircularProgressIndicator(color: accent),`; [driverliveresponses.dart:1565](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:1565>) `const Center(child: CircularProgressIndicator(color: accent))` |
| Error | [driverliveresponses.dart:336](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:336>) `} catch (_) {`; [driverliveresponses.dart:365](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:365>) `} catch (_) {` |
| Empty | [driverliveresponses.dart:746](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:746>) `if (agreement.isEmpty)`; [driverliveresponses.dart:913](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:913>) `if (value is! String \|\| value.trim().isEmpty) {` |
| Refresh | [driverliveresponses.dart:168](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:168>) `refreshResponses();`; [driverliveresponses.dart:190](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:190>) `timer = Timer.periodic(const Duration(seconds: 5), (_) {` |
| Realtime | [driverliveresponses.dart:184](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:184>) `unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(` |
| Disposal | [driverliveresponses.dart:177](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:177>) `timer?.cancel();`; [driverliveresponses.dart:209](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:209>) `timer?.cancel();` |
| Stale response/session guard | [driverliveresponses.dart:102](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:102>) `int generation = 0;`; [driverliveresponses.dart:119](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:119>) `mounted &&` |
| Form request keys | [driverliveresponses.dart:952](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:952>) `case 'Pending':`; [driverliveresponses.dart:955](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:955>) `case 'Accepted':`; [driverliveresponses.dart:958](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:958>) `case 'Rejected':`; [driverliveresponses.dart:961](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:961>) `case 'Cancelled':`; [driverliveresponses.dart:964](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:964>) `case 'Expired':`; [driverliveresponses.dart:1287](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:1287>) `case 'Pending':`; [driverliveresponses.dart:1293](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:1293>) `case 'Accepted':`; [driverliveresponses.dart:1299](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:1299>) `case 'Rejected':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### drivermatchingriders.dart

[drivermatchingriders.dart:1](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:1>) — 514 lines. Actions: `initState`, `dispose`, `loadMatchingRiders`, `showMessage`, `alreadyInvited`, `canInvite`, `confirmInvitation`, `sendInvitation`, `formatDateTime`, `formatNumber`, `formatAmount`, `detailRow`, `locationRow`, `buildRiderCard`, `buildBody`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [drivermatchingriders.dart:77](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:77>) `final definitions = JourneyPreferences.validateCatalog(` |
| Loading | [drivermatchingriders.dart:46](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:46>) `bool isLoading = true;`; [drivermatchingriders.dart:66](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:66>) `isLoading = true;` |
| Error | [drivermatchingriders.dart:48](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:48>) `String? errorMessage;`; [drivermatchingriders.dart:68](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:68>) `errorMessage = null;` |
| Empty | [drivermatchingriders.dart:193](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:193>) `if (agreement.isEmpty)`; [drivermatchingriders.dart:481](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:481>) `if (errorMessage == null && matches.isEmpty)` |
| Refresh | [drivermatchingriders.dart:53](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:53>) `loadMatchingRiders();`; [drivermatchingriders.dart:63](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:63>) `Future<void> loadMatchingRiders() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [drivermatchingriders.dart:57](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:57>) `void dispose() {`; [drivermatchingriders.dart:59](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:59>) `super.dispose();` |
| Stale response/session guard | [drivermatchingriders.dart:64](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:64>) `if (!mounted \|\| busy) return;`; [drivermatchingriders.dart:75](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:75>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### drivermyrides.dart

[drivermyrides.dart:1](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:1>) — 449 lines. Actions: `initState`, `dispose`, `loadRides`, `formatDeparture`, `formatCost`, `openRide`, `locationRow`, `rideCard`, `buildContent`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [drivermyrides.dart:39](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:39>) `bool isLoading = true;`; [drivermyrides.dart:65](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:65>) `isLoading = true;` |
| Error | [drivermyrides.dart:41](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:41>) `String? errorMessage;`; [drivermyrides.dart:66](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:66>) `errorMessage = null;` |
| Empty | [drivermyrides.dart:410](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:410>) `if (rides.isEmpty)` |
| Refresh | [drivermyrides.dart:47](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:47>) `loadRides();`; [drivermyrides.dart:61](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:61>) `Future<void> loadRides() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [drivermyrides.dart:51](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:51>) `void dispose() {`; [drivermyrides.dart:54](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:54>) `super.dispose();` |
| Stale response/session guard | [drivermyrides.dart:62](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:62>) `if (!mounted) return;`; [drivermyrides.dart:72](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:72>) `if (!mounted) return;` |
| Form request keys | [drivermyrides.dart:148](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:148>) `case 'scheduled':`; [drivermyrides.dart:151](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:151>) `case 'inprogress':`; [drivermyrides.dart:154](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:154>) `case 'completed':`; [drivermyrides.dart:157](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:157>) `case 'cancelled':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driverridedetails.dart

[driverridedetails.dart:1](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:1>) — 957 lines. Actions: `initState`, `dispose`, `findMatchingRiders`, `verifySession`, `loadRide`, `openJourney`, `openBookings`, `openIncomingRequests`, `showMessage`, `cancelRide`, `formatDeparture`, `formatNumber`, `detailRow`, `thinDivider`, `sectionCard`, `managementShortcut`, `buildManagement`, `locationRow`, `overviewMetric`, `formatWithUnit`, `buildDetails`, `buildContent`, `buildHeader`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [driverridedetails.dart:53](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:53>) `bool isLoading = true;`; [driverridedetails.dart:80](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:80>) `if (isLoading \|\| isCancelling \|\| isConfirming \|\| isOpeningJourney) return;` |
| Error | [driverridedetails.dart:62](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:62>) `String? errorMessage;`; [driverridedetails.dart:113](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:113>) `errorMessage = null;` |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | [driverridedetails.dart:68](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:68>) `loadRide();`; [driverridedetails.dart:91](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:91>) `if (mounted) await loadRide();` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driverridedetails.dart:72](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:72>) `void dispose() {`; [driverridedetails.dart:75](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:75>) `super.dispose();` |
| Stale response/session guard | [driverridedetails.dart:91](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:91>) `if (mounted) await loadRide();`; [driverridedetails.dart:108](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:108>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driverriderequestdetails.dart

[driverriderequestdetails.dart:1](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:1>) — 844 lines. Actions: `validAgreement`, `preferenceLabel`, `preferenceValue`, `acceptRequest`, `initState`, `dispose`, `loadRequest`, `showMessage`, `rejectRequest`, `formatAmount`, `buildAgreementCard`, `detailRow`, `sectionCard`, `buildRequestCard`, `buildSavedFareCard`, `buildPreviewCard`, `buildContent`, `buildRoutePreviewCard`, `formatDistance`, `formatPercentage`, `formatTime`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [driverriderequestdetails.dart:284](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:284>) `final catalog = JourneyPreferences.validateCatalog(` |
| Loading | [driverriderequestdetails.dart:43](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:43>) `bool isLoading = true;`; [driverriderequestdetails.dart:49](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:49>) `if (isLoading \|\|` |
| Error | [driverriderequestdetails.dart:46](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:46>) `String? errorMessage;`; [driverriderequestdetails.dart:78](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:78>) `} catch (_) {` |
| Empty | [driverriderequestdetails.dart:155](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:155>) `if (agreement.isEmpty)`; [driverriderequestdetails.dart:441](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:441>) `if (agreement.isEmpty) const Text('No specific journey preferences.'),` |
| Refresh | [driverriderequestdetails.dart:222](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:222>) `await loadRequest();`; [driverriderequestdetails.dart:235](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:235>) `loadRequest();` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driverriderequestdetails.dart:239](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:239>) `void dispose() {`; [driverriderequestdetails.dart:241](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:241>) `super.dispose();` |
| Stale response/session guard | [driverriderequestdetails.dart:197](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:197>) `if (!mounted \|\| confirmed != true) return;`; [driverriderequestdetails.dart:207](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:207>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driverridereview.dart

[driverridereview.dart:1](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1>) — 1902 lines. Actions: `initState`, `verifySession`, `invalidateSession`, `loadEstimatedCost`, `publishRide`, `startWaitingUpdates`, `scheduleRefresh`, `stopWaitingUpdates`, `validResponse`, `refreshWaiting`, `refreshMatches`, `didChangeAppLifecycleState`, `dispose`, `openPublishedPage`, `openResponses`, `openMatches`, `openJourney`, `openRideDetails`, `returnHome`, `goBack`, `formatDeparture`, `valueText`, `formatAmount`, `formatKm`, `title`, `label`, `sectionCard`, `summaryRow`, `locationRow`, `messageCard`, `buildRouteCard`, `buildRideDetails`, `buildPreferencesCard`, `buildCostCard`, `buildReviewContent`, `buildPublishingContent`, `buildPublishedSummary`, `responseMetric`, `buildResponsesCard`, `buildSuccessContent`, `buildBottomButton`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [driverridereview.dart:230](<D:/fyp/lib/Screens/Driver/driverridereview.dart:230>) `void invalidateSession() {`; [driverridereview.dart:301](<D:/fyp/lib/Screens/Driver/driverridereview.dart:301>) `invalidateSession();` |
| Loading | [driverridereview.dart:1238](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1238>) `const Center(child: CircularProgressIndicator(color: accent))`; [driverridereview.dart:1371](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1371>) `CircularProgressIndicator(color: accent, strokeWidth: 3),` |
| Error | [driverridereview.dart:101](<D:/fyp/lib/Screens/Driver/driverridereview.dart:101>) `String? errorMessage;`; [driverridereview.dart:251](<D:/fyp/lib/Screens/Driver/driverridereview.dart:251>) `errorMessage = 'Please reopen your ride.';` |
| Empty | [driverridereview.dart:945](<D:/fyp/lib/Screens/Driver/driverridereview.dart:945>) `return text.isEmpty ? 'Unavailable' : text;`; [driverridereview.dart:1209](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1209>) `if (preferences.isEmpty) label('No specific preferences selected.'),` |
| Refresh | [driverridereview.dart:120](<D:/fyp/lib/Screens/Driver/driverridereview.dart:120>) `bool refreshingResponses = false;`; [driverridereview.dart:121](<D:/fyp/lib/Screens/Driver/driverridereview.dart:121>) `bool refreshingMatches = false;` |
| Realtime | [driverridereview.dart:422](<D:/fyp/lib/Screens/Driver/driverridereview.dart:422>) `unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(` |
| Disposal | [driverridereview.dart:415](<D:/fyp/lib/Screens/Driver/driverridereview.dart:415>) `waitingTimer?.cancel();`; [driverridereview.dart:459](<D:/fyp/lib/Screens/Driver/driverridereview.dart:459>) `waitingTimer?.cancel();` |
| Stale response/session guard | [driverridereview.dart:144](<D:/fyp/lib/Screens/Driver/driverridereview.dart:144>) `int generation = 0;`; [driverridereview.dart:172](<D:/fyp/lib/Screens/Driver/driverridereview.dart:172>) `mounted &&` |
| Form request keys | [driverridereview.dart:1443](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1443>) `case 'Scheduled':`; [driverridereview.dart:1446](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1446>) `case 'InProgress':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driverroutestopover.dart

[driverroutestopover.dart:1](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:1>) — 1958 lines. Actions: `initState`, `dispose`, `invalidateRouteSession`, `verifyRouteSession`, `loadRoutes`, `selectRoute`, `openStopoverSheet`, `moveStopover`, `deleteStopover`, `toggleStopoverSelection`, `onStopoverMapTap`, `buildStopoverPolicy`, `applyStopovers`, `showMessage`, `openExpandedMap`, `continueJourney`, `routeField`, `buildRouteOptions`, `buildRouteCard`, `stopoverCard`, `buildDetourCard`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [driverroutestopover.dart:199](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:199>) `void invalidateRouteSession() {`; [driverroutestopover.dart:236](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:236>) `invalidateRouteSession();` |
| Loading | [driverroutestopover.dart:106](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:106>) `// Routing API loading status`; [driverroutestopover.dart:107](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:107>) `bool _isLoadingRoutes = false;` |
| Error | [driverroutestopover.dart:235](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:235>) `} catch (_) {`; [driverroutestopover.dart:408](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:408>) `} on StateError catch (e) {` |
| Empty | [driverroutestopover.dart:139](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:139>) `pendingSavedStops.isEmpty &&`; [driverroutestopover.dart:330](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:330>) `if (originalResult.routes.isEmpty) {` |
| Refresh | [driverroutestopover.dart:176](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:176>) `loadRoutes();`; [driverroutestopover.dart:245](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:245>) `Future<void> loadRoutes() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driverroutestopover.dart:180](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:180>) `void dispose() {`; [driverroutestopover.dart:184](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:184>) `pickupController.dispose();` |
| Stale response/session guard | [driverroutestopover.dart:200](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:200>) `if (!mounted) return;`; [driverroutestopover.dart:222](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:222>) `if (!mounted \|\| sessionInvalid) return false;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### drivervehicleseats.dart

[drivervehicleseats.dart:1](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:1>) — 1111 lines. Actions: `initState`, `dispose`, `isEligibleVehicle`, `loadVehicles`, `selectVehicle`, `toggleSeat`, `showMessage`, `buildSeat`, `buildCarLayout`, `buildMotorcycleLayout`, `continueJourney`, `vehicleCard`, `seatLegend`, `seatsCard`, `journeySummary`, `summaryRow`, `buildContent`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [drivervehicleseats.dart:80](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:80>) `bool isLoading = true;`; [drivervehicleseats.dart:100](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:100>) `return !isLoading &&` |
| Error | [drivervehicleseats.dart:82](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:82>) `String? errorMessage;`; [drivervehicleseats.dart:101](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:101>) `errorMessage == null &&` |
| Empty | [drivervehicleseats.dart:942](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:942>) `if (vehicles.isEmpty) {` |
| Refresh | [drivervehicleseats.dart:116](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:116>) `loadVehicles();`; [drivervehicleseats.dart:180](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:180>) `Future<void> loadVehicles() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [drivervehicleseats.dart:120](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:120>) `void dispose() {`; [drivervehicleseats.dart:123](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:123>) `super.dispose();` |
| Stale response/session guard | [drivervehicleseats.dart:202](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:202>) `if (!mounted) return;`; [drivervehicleseats.dart:210](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:210>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driververification.dart

[driververification.dart:1](<D:/fyp/lib/Screens/Driver/driververification.dart:1>) — 1044 lines. Actions: `_submitVerification`, `pickPhoto`, `buildField`, `twoColumns`, `showMessage`, `selectExpiryDate`, `nextStep`, `previousStep`, `dispose`, `buildIdentityStep`, `buildLicenseStep`, `buildVehicleStep`, `buildStepCircle`, `buildStepper`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [driververification.dart:321](<D:/fyp/lib/Screens/Driver/driververification.dart:321>) `validator:`; [driververification.dart:324](<D:/fyp/lib/Screens/Driver/driververification.dart:324>) `if (value == null \|\| value.trim().isEmpty) {` |
| Loading | [driververification.dart:33](<D:/fyp/lib/Screens/Driver/driververification.dart:33>) `// Submission ki loading state`; [driververification.dart:1018](<D:/fyp/lib/Screens/Driver/driververification.dart:1018>) `child: CircularProgressIndicator(` |
| Error | [driververification.dart:208](<D:/fyp/lib/Screens/Driver/driververification.dart:208>) `} on StateError catch (e) {`; [driververification.dart:212](<D:/fyp/lib/Screens/Driver/driververification.dart:212>) `} catch (e) {` |
| Empty | [driververification.dart:324](<D:/fyp/lib/Screens/Driver/driververification.dart:324>) `if (value == null \|\| value.trim().isEmpty) {` |
| Refresh | [driververification.dart:92](<D:/fyp/lib/Screens/Driver/driververification.dart:92>) `bool uploadStarted = false;`; [driververification.dart:109](<D:/fyp/lib/Screens/Driver/driververification.dart:109>) `'Go back and refresh your profile.',` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driververification.dart:445](<D:/fyp/lib/Screens/Driver/driververification.dart:445>) `void dispose() {`; [driververification.dart:446](<D:/fyp/lib/Screens/Driver/driververification.dart:446>) `capacityController.dispose();` |
| Stale response/session guard | [driververification.dart:95](<D:/fyp/lib/Screens/Driver/driververification.dart:95>) `final sessionId = await session.getSessionId();`; [driververification.dart:97](<D:/fyp/lib/Screens/Driver/driververification.dart:97>) `if (sessionId == null) {` |
| Form request keys | [driververification.dart:123](<D:/fyp/lib/Screens/Driver/driververification.dart:123>) `'cnicNumber': cnic,`; [driververification.dart:125](<D:/fyp/lib/Screens/Driver/driververification.dart:125>) `'licenseNumber': licenseController.text.trim(),`; [driververification.dart:127](<D:/fyp/lib/Screens/Driver/driververification.dart:127>) `'licenseExpiryDate': expiryDate!.toIso8601String().split('T').first,`; [driververification.dart:129](<D:/fyp/lib/Screens/Driver/driververification.dart:129>) `'vehicleType': vehicleType!,`; [driververification.dart:131](<D:/fyp/lib/Screens/Driver/driververification.dart:131>) `'make': makeController.text.trim(),`; [driververification.dart:133](<D:/fyp/lib/Screens/Driver/driververification.dart:133>) `'model': modelController.text.trim(),`; [driververification.dart:135](<D:/fyp/lib/Screens/Driver/driververification.dart:135>) `'modelYear': yearController.text.trim(),`; [driververification.dart:137](<D:/fyp/lib/Screens/Driver/driververification.dart:137>) `'color': colorController.text.trim(),` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driver_activity_ratings_screen.dart

[driver_activity_ratings_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:1>) — 605 lines. Actions: `initState`, `loadActivity`, `_formatDate`, `_openRideHistory`, `_detail`, `_buildOverviewCard`, `_emptyCard`, `_reviewCard`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [driver_activity_ratings_screen.dart:47](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:47>) `bool _isLoading = true;`; [driver_activity_ratings_screen.dart:66](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:66>) `_isLoading = true;` |
| Error | [driver_activity_ratings_screen.dart:48](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:48>) `String? _errorMessage;`; [driver_activity_ratings_screen.dart:67](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:67>) `_errorMessage = null;` |
| Empty | [driver_activity_ratings_screen.dart:398](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:398>) `review.isEmpty ? 'No written review' : review,`; [driver_activity_ratings_screen.dart:535](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:535>) `if (_receivedRatings.isEmpty)` |
| Refresh | [driver_activity_ratings_screen.dart:55](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:55>) `loadActivity();`; [driver_activity_ratings_screen.dart:62](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:62>) `Future<void> loadActivity() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driver_activity_ratings_screen.dart:412](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:412>) `void dispose() {`; [driver_activity_ratings_screen.dart:415](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:415>) `super.dispose();` |
| Stale response/session guard | [driver_activity_ratings_screen.dart:63](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:63>) `if (!mounted) return;`; [driver_activity_ratings_screen.dart:81](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:81>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driver_documents_screen.dart

[driver_documents_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:1>) — 564 lines. Actions: `initState`, `loadDocuments`, `_getDocumentTitle`, `_formatDate`, `_getStatus`, `_openDocument`, `_sectionCard`, `_documentRow`, `_personalDocumentRows`, `_buildVehicleDocuments`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [driver_documents_screen.dart:37](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:37>) `bool _isLoading = true;`; [driver_documents_screen.dart:68](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:68>) `_isLoading = true;` |
| Error | [driver_documents_screen.dart:38](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:38>) `String? _errorMessage;`; [driver_documents_screen.dart:69](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:69>) `_errorMessage = null;` |
| Empty | [driver_documents_screen.dart:310](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:310>) `if (documents.isEmpty) {` |
| Refresh | [driver_documents_screen.dart:57](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:57>) `loadDocuments();`; [driver_documents_screen.dart:64](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:64>) `Future<void> loadDocuments() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driver_documents_screen.dart:386](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:386>) `void dispose() {`; [driver_documents_screen.dart:389](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:389>) `super.dispose();` |
| Stale response/session guard | [driver_documents_screen.dart:65](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:65>) `if (!mounted) return;`; [driver_documents_screen.dart:80](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:80>) `if (!mounted) return;` |
| Form request keys | [driver_documents_screen.dart:45](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:45>) `'LICENSE': 'Driving License',` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driver_document_photo_screen.dart

[driver_document_photo_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:1>) — 713 lines. Actions: `initState`, `_showMessage`, `_choosePhoto`, `_savePhoto`, `build`, `initState`, `loadDocument`, `_formatDate`, `_detail`, `_buildDocumentCard`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [driver_document_photo_screen.dart:373](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:373>) `bool _isLoading = true;`; [driver_document_photo_screen.dart:391](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:391>) `_isLoading = true;` |
| Error | [driver_document_photo_screen.dart:46](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:46>) `.showSnackBar(SnackBar(content: Text(message)));`; [driver_document_photo_screen.dart:116](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:116>) `} catch (e) {` |
| Empty | [driver_document_photo_screen.dart:124](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:124>) `if (_photoPath == null \|\| _photoPath!.isEmpty) {` |
| Refresh | [driver_document_photo_screen.dart:380](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:380>) `loadDocument();`; [driver_document_photo_screen.dart:387](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:387>) `Future<void> loadDocument() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driver_document_photo_screen.dart:599](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:599>) `void dispose() {`; [driver_document_photo_screen.dart:609](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:609>) `super.dispose();` |
| Stale response/session guard | [driver_document_photo_screen.dart:78](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:78>) `if (source == null \|\| !mounted) return;`; [driver_document_photo_screen.dart:90](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:90>) `if (!mounted \|\| image == null) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driver_ride_history_screen.dart

[driver_ride_history_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_ride_history_screen.dart:1>) — 321 lines. Actions: `_formatDate`, `_informationCard`, `_rideCard`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Error | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Empty | [driver_ride_history_screen.dart:274](<D:/fyp/lib/Screens/Driver/driver_ride_history_screen.dart:274>) `if (rides.isEmpty)`; [driver_ride_history_screen.dart:276](<D:/fyp/lib/Screens/Driver/driver_ride_history_screen.dart:276>) `title: 'No rides yet',` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Stale response/session guard | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Public/draft/display/navigation component; parent/service can own authentication. Persistence: no business rows were changed to verify this screen.

### driver_verification_status_screen.dart

[driver_verification_status_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:1>) — 656 lines. Actions: `initState`, `loadVerificationStatus`, `_getRequirementLabel`, `_openDocuments`, `_completeVerification`, `_buildCard`, `_detail`, `_buildIdentityCard`, `_buildEligibilityCard`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [driver_verification_status_screen.dart:50](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:50>) `bool _isLoading = true;`; [driver_verification_status_screen.dart:71](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:71>) `_isLoading = true;` |
| Error | [driver_verification_status_screen.dart:51](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:51>) `String? _errorMessage;`; [driver_verification_status_screen.dart:72](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:72>) `_errorMessage = null;` |
| Empty | [driver_verification_status_screen.dart:459](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:459>) `if (eligibility.missingRequirements.isEmpty)` |
| Refresh | [driver_verification_status_screen.dart:60](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:60>) `loadVerificationStatus();`; [driver_verification_status_screen.dart:67](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:67>) `Future<void> loadVerificationStatus() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driver_verification_status_screen.dart:495](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:495>) `void dispose() {`; [driver_verification_status_screen.dart:497](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:497>) `super.dispose();` |
| Stale response/session guard | [driver_verification_status_screen.dart:68](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:68>) `if (!mounted) return;`; [driver_verification_status_screen.dart:77](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:77>) `final sessionId = await session.getSessionId();` |
| Form request keys | [driver_verification_status_screen.dart:167](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:167>) `case 'DriverVerification':`; [driver_verification_status_screen.dart:170](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:170>) `case 'VerifiedVehicle':`; [driver_verification_status_screen.dart:173](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:173>) `case 'EmergencyContact':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### driving_preferences_screen.dart

[driving_preferences_screen.dart:1](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:1>) — 491 lines. Actions: `initState`, `loadPreferences`, `_getPreferenceValue`, `_openEditScreen`, `_detail`, `_buildEmptyCard`, `_buildSavedCard`, `_buildInformationCard`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [driving_preferences_screen.dart:36](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:36>) `bool _isLoading = true;`; [driving_preferences_screen.dart:70](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:70>) `_isLoading = true;` |
| Error | [driving_preferences_screen.dart:37](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:37>) `String? _errorMessage;`; [driving_preferences_screen.dart:71](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:71>) `_errorMessage = null;` |
| Empty | [driving_preferences_screen.dart:133](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:133>) `if (_isLoading \|\| _errorMessage != null \|\| _preferences.isEmpty) {`; [driving_preferences_screen.dart:193](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:193>) `Widget _buildEmptyCard() {` |
| Refresh | [driving_preferences_screen.dart:59](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:59>) `loadPreferences();`; [driving_preferences_screen.dart:66](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:66>) `Future<void> loadPreferences() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [driving_preferences_screen.dart:345](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:345>) `void dispose() {`; [driving_preferences_screen.dart:347](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:347>) `super.dispose();` |
| Stale response/session guard | [driving_preferences_screen.dart:67](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:67>) `if (!mounted) return;`; [driving_preferences_screen.dart:78](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:78>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### edit_driving_preferences_screen.dart

[edit_driving_preferences_screen.dart:1](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:1>) — 447 lines. Actions: `initState`, `_getSelectedValue`, `_updatePreference`, `_showMessage`, `_savePreferences`, `_buildPreferenceInput`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [edit_driving_preferences_screen.dart:425](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:425>) `child: CircularProgressIndicator(` |
| Error | [edit_driving_preferences_screen.dart:132](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:132>) `.showSnackBar(SnackBar(content: Text(message)));`; [edit_driving_preferences_screen.dart:168](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:168>) `} catch (e) {` |
| Empty | [edit_driving_preferences_screen.dart:58](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:58>) `if (_preferences.isEmpty) return false;` |
| Refresh | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [edit_driving_preferences_screen.dart:279](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:279>) `void dispose() {`; [edit_driving_preferences_screen.dart:281](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:281>) `super.dispose();` |
| Stale response/session guard | [edit_driving_preferences_screen.dart:129](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:129>) `if (!mounted) return;`; [edit_driving_preferences_screen.dart:175](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:175>) `if (!mounted) return;` |
| Form request keys | [edit_driving_preferences_screen.dart:152](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:152>) `'preferenceId': preference['preferenceId'],`; [edit_driving_preferences_screen.dart:153](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:153>) `'booleanValue': value,`; [edit_driving_preferences_screen.dart:154](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:154>) `'numberValue': null,` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### my_vehicles_screen.dart

[my_vehicles_screen.dart:1](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:1>) — 531 lines. Actions: `dispose`, `loadVehicles`, `initState`, `_addVehicle`, `_openVehicleDetails`, `_getVerificationStatus`, `_getActiveStatus`, `_vehicleCard`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [my_vehicles_screen.dart:27](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:27>) `bool _isLoading = true;`; [my_vehicles_screen.dart:49](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:49>) `_isLoading = true;` |
| Error | [my_vehicles_screen.dart:28](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:28>) `String? _errorMessage; // BACKEND SERVICES`; [my_vehicles_screen.dart:50](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:50>) `_errorMessage = null;` |
| Empty | [my_vehicles_screen.dart:156](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:156>) `if (rowVersion is! String \|\| rowVersion.isEmpty) {`; [my_vehicles_screen.dart:192](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:192>) `final maskedRegistration = registration.isEmpty` |
| Refresh | [my_vehicles_screen.dart:45](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:45>) `Future<void> loadVehicles() async {`; [my_vehicles_screen.dart:88](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:88>) `loadVehicles();` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [my_vehicles_screen.dart:37](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:37>) `void dispose() {`; [my_vehicles_screen.dart:41](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:41>) `super.dispose();` |
| Stale response/session guard | [my_vehicles_screen.dart:46](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:46>) `if (!mounted) return;`; [my_vehicles_screen.dart:61](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:61>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### vehicle_details_screen.dart

[vehicle_details_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:1>) — 949 lines. Actions: `initState`, `loadVehicle`, `_showMessage`, `_editVehicle`, `_confirmAction`, `_changeVehicleState`, `_deactivateVehicle`, `_reactivateVehicle`, `_removeVehicle`, `_reverifyVehicle`, `_openVehiclePhotos`, `_openRegistration`, `_getValue`, `_buildCard`, `_detail`, `_buildVehicleDetails`, `_managementTile`, `_buildManagementCard`, `_buildInformationCard`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [vehicle_details_screen.dart:444](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:444>) `if (value == null \|\| value.toString().trim().isEmpty) {` |
| Loading | [vehicle_details_screen.dart:42](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:42>) `bool _isLoading = true;`; [vehicle_details_screen.dart:78](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:78>) `!_isLoading &&` |
| Error | [vehicle_details_screen.dart:45](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:45>) `String? _errorMessage;`; [vehicle_details_screen.dart:71](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:71>) `} catch (_) {` |
| Empty | [vehicle_details_screen.dart:65](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:65>) `if (version is! String \|\| version.isEmpty) {`; [vehicle_details_screen.dart:444](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:444>) `if (value == null \|\| value.toString().trim().isEmpty) {` |
| Refresh | [vehicle_details_screen.dart:90](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:90>) `loadVehicle();`; [vehicle_details_screen.dart:97](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:97>) `Future<void> loadVehicle() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [vehicle_details_screen.dart:772](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:772>) `void dispose() {`; [vehicle_details_screen.dart:775](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:775>) `super.dispose();` |
| Stale response/session guard | [vehicle_details_screen.dart:98](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:98>) `if (!mounted) return;`; [vehicle_details_screen.dart:108](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:108>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### vehicle_documents_screen.dart

[vehicle_documents_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:1>) — 533 lines. Actions: `initState`, `loadDocuments`, `_showMessage`, `_getDocuments`, `_viewDocument`, `_uploadDocument`, `_getStatus`, `_documentCard`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [vehicle_documents_screen.dart:171](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:171>) `widget.registrationNumber.trim().isEmpty) {` |
| Loading | [vehicle_documents_screen.dart:52](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:52>) `bool _isLoading = true;`; [vehicle_documents_screen.dart:53](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:53>) `bool _isUploading = false;` |
| Error | [vehicle_documents_screen.dart:56](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:56>) `String? _errorMessage;`; [vehicle_documents_screen.dart:90](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:90>) `_errorMessage = null;` |
| Empty | [vehicle_documents_screen.dart:171](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:171>) `widget.registrationNumber.trim().isEmpty) {`; [vehicle_documents_screen.dart:195](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:195>) `if (!mounted \|\| path == null \|\| path.isEmpty) {` |
| Refresh | [vehicle_documents_screen.dart:54](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:54>) `bool _uploadUncertain = false;`; [vehicle_documents_screen.dart:78](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:78>) `loadDocuments();` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [vehicle_documents_screen.dart:396](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:396>) `void dispose() {`; [vehicle_documents_screen.dart:399](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:399>) `super.dispose();` |
| Stale response/session guard | [vehicle_documents_screen.dart:86](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:86>) `if (!mounted) return;`; [vehicle_documents_screen.dart:98](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:98>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### vehicle_photos_screen.dart

[vehicle_photos_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_photos_screen.dart:1>) — 200 lines. Actions: `initState`, `_hasPhoto`, `_selectPhoto`, `_savePhotos`, `_photoTile`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Error | [vehicle_photos_screen.dart:61](<D:/fyp/lib/Screens/Driver/vehicle_photos_screen.dart:61>) `ScaffoldMessenger.of(context).showSnackBar(`; [vehicle_photos_screen.dart:62](<D:/fyp/lib/Screens/Driver/vehicle_photos_screen.dart:62>) `const SnackBar(content: Text('Please add Front, Rear and Side photos')),` |
| Empty | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Refresh | [vehicle_photos_screen.dart:75](<D:/fyp/lib/Screens/Driver/vehicle_photos_screen.dart:75>) `return AppImageUploadField(` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Stale response/session guard | [vehicle_photos_screen.dart:47](<D:/fyp/lib/Screens/Driver/vehicle_photos_screen.dart:47>) `if (!mounted \|\| path == null) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Public/draft/display/navigation component; parent/service can own authentication. Persistence: no business rows were changed to verify this screen.

### riderfindingride.dart

[riderfindingride.dart:1](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:1>) — 1605 lines. Actions: `initState`, `startUpdates`, `scheduleRefresh`, `stopUpdates`, `didChangeAppLifecycleState`, `dispose`, `verifySession`, `validResponse`, `loadRoute`, `clearSessionData`, `refresh`, `loadMatchingRides`, `openPage`, `openMatches`, `openResponse`, `openJourney`, `openTrips`, `leaveSearch`, `valueText`, `formatAmount`, `formatTime`, `formatKm`, `title`, `label`, `card`, `locationRow`, `detailRow`, `primaryButton`, `buildTripSummary`, `buildRoutePreview`, `buildSearchProgress`, `buildMatchCard`, `buildSearchingState`, `buildEmptyState`, `buildExistingJourney`, `buildErrorCard`, `buildContent`, `buildFooter`, `buildHeader`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [riderfindingride.dart:102](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:102>) `bool loadingRoute = false;`; [riderfindingride.dart:349](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:349>) `loadingRoute \|\|` |
| Error | [riderfindingride.dart:379](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:379>) `} catch (_) {`; [riderfindingride.dart:569](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:569>) `} catch (_) {` |
| Empty | [riderfindingride.dart:549](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:549>) `if (routes.isEmpty) {`; [riderfindingride.dart:821](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:821>) `return text.isEmpty ? 'Unavailable' : text;` |
| Refresh | [riderfindingride.dart:227](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:227>) `refresh(forceMatching: true);`; [riderfindingride.dart:229](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:229>) `timer = Timer.periodic(const Duration(seconds: 1), (_) {` |
| Realtime | [riderfindingride.dart:222](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:222>) `unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(` |
| Disposal | [riderfindingride.dart:215](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:215>) `timer?.cancel();`; [riderfindingride.dart:264](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:264>) `timer?.cancel();` |
| Stale response/session guard | [riderfindingride.dart:112](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:112>) `int generation = 0;`; [riderfindingride.dart:142](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:142>) `mounted &&` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### riderhome.dart

[riderhome.dart:1](<D:/fyp/lib/Screens/Rider/riderhome.dart:1>) — 1534 lines. Actions: `switchToDriverMode`, `openSavedRoutes`, `openSavedPlaces`, `initState`, `dispose`, `showMessage`, `loadProfile`, `loadDrawerPhoto`, `openProfile`, `_startLocationSearch`, `_closeLocationSearch`, `onPickupChanged`, `onDestinationChanged`, `_onLocationFieldTap`, `_selectLocationResult`, `_formatCoordinates`, `_loadLocationName`, `loadCurrentLocation`, `useCurrentLocation`, `selectDestination`, `_findMapLocation`, `loadRoutePreview`, `openFullMap`, `_handleFindRide`, `_onRiderDrawerItem`, `openMyTrips`, `quickAction`, `buildModeLabel`, `buildLocationCard`, `buildMap`, `buildRoutePreview`, `buildBottomPanel`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [riderhome.dart:192](<D:/fyp/lib/Screens/Rider/riderhome.dart:192>) `bool isLoadingLocation = false;`; [riderhome.dart:232](<D:/fyp/lib/Screens/Rider/riderhome.dart:232>) `bool isLoadingRoute = false;` |
| Error | [riderhome.dart:91](<D:/fyp/lib/Screens/Rider/riderhome.dart:91>) `} catch (e) {`; [riderhome.dart:131](<D:/fyp/lib/Screens/Rider/riderhome.dart:131>) `} catch (_) {` |
| Empty | [riderhome.dart:836](<D:/fyp/lib/Screens/Rider/riderhome.dart:836>) `if (result.routes.isEmpty) {`; [riderhome.dart:837](<D:/fyp/lib/Screens/Rider/riderhome.dart:837>) `throw StateError('No suitable route found.');` |
| Refresh | [riderhome.dart:248](<D:/fyp/lib/Screens/Rider/riderhome.dart:248>) `loadProfile();`; [riderhome.dart:250](<D:/fyp/lib/Screens/Rider/riderhome.dart:250>) `loadCurrentLocation();` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [riderhome.dart:254](<D:/fyp/lib/Screens/Rider/riderhome.dart:254>) `void dispose() {`; [riderhome.dart:255](<D:/fyp/lib/Screens/Rider/riderhome.dart:255>) `_searchTimer?.cancel();` |
| Stale response/session guard | [riderhome.dart:82](<D:/fyp/lib/Screens/Rider/riderhome.dart:82>) `if (!mounted) return;`; [riderhome.dart:92](<D:/fyp/lib/Screens/Rider/riderhome.dart:92>) `if (!mounted) return;` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### riderinvitationdetails.dart

[riderinvitationdetails.dart:1](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:1>) — 1031 lines. Actions: `initState`, `startUpdates`, `stopUpdates`, `didChangeAppLifecycleState`, `dispose`, `verifySession`, `validResponse`, `clearSessionData`, `sameTerms`, `loadInvitation`, `acceptInvitation`, `openJourney`, `amount`, `dateText`, `detail`, `card`, `buildAcceptedCard`, `buildContent`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [riderinvitationdetails.dart:415](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:415>) `final items = JourneyPreferences.validateCatalog(` |
| Loading | [riderinvitationdetails.dart:57](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:57>) `bool isLoading = false;`; [riderinvitationdetails.dart:137](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:137>) `if (!visible \|\| isBusy \|\| isLoading) return;` |
| Error | [riderinvitationdetails.dart:61](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:61>) `String? errorMessage;`; [riderinvitationdetails.dart:242](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:242>) `errorMessage = 'Session unavailable. Please reopen your invitation.';` |
| Empty | [riderinvitationdetails.dart:739](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:739>) `return status.isEmpty ? 'Checking invitation' : status;`; [riderinvitationdetails.dart:939](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:939>) `if (agreement.isEmpty)` |
| Refresh | [riderinvitationdetails.dart:116](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:116>) `loadInvitation();`; [riderinvitationdetails.dart:136](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:136>) `timer = Timer.periodic(const Duration(seconds: 1), (_) {` |
| Realtime | [riderinvitationdetails.dart:130](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:130>) `unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe((_) {` |
| Disposal | [riderinvitationdetails.dart:127](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:127>) `timer?.cancel();`; [riderinvitationdetails.dart:154](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:154>) `timer?.cancel();` |
| Stale response/session guard | [riderinvitationdetails.dart:79](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:79>) `int generation = 0;`; [riderinvitationdetails.dart:93](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:93>) `mounted &&` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### riderjourney.dart

[riderjourney.dart:1](<D:/fyp/lib/Screens/Rider/riderjourney.dart:1>) — 1815 lines. Actions: `loadRatingStatus`, `openRatingSheet`, `buildDriverRatingCard`, `initState`, `startAutomaticUpdates`, `scheduleRefresh`, `stopAutomaticUpdates`, `didChangeAppLifecycleState`, `didUpdateWidget`, `dispose`, `verifySession`, `clearSessionData`, `loadJourney`, `formatDate`, `formatAmount`, `valueText`, `assignedSeats`, `card`, `label`, `strong`, `routeRow`, `detailRow`, `buildDriverAvatar`, `driverCard`, `completedSummary`, `progressStep`, `progressCard`, `openChat`, `buildJourneyMap`, `buildJourney`, `buildHeader`, `buildContent`, `buildConnectionWarning`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [riderjourney.dart:790](<D:/fyp/lib/Screens/Rider/riderjourney.dart:790>) `if (value is! String \|\| value.trim().isEmpty) {` |
| Loading | [riderjourney.dart:51](<D:/fyp/lib/Screens/Rider/riderjourney.dart:51>) `bool loadingRating = false;`; [riderjourney.dart:69](<D:/fyp/lib/Screens/Rider/riderjourney.dart:69>) `loadingRating \|\|` |
| Error | [riderjourney.dart:67](<D:/fyp/lib/Screens/Rider/riderjourney.dart:67>) `errorMessage != null \|\|`; [riderjourney.dart:123](<D:/fyp/lib/Screens/Rider/riderjourney.dart:123>) `} catch (e) {` |
| Empty | [riderjourney.dart:790](<D:/fyp/lib/Screens/Rider/riderjourney.dart:790>) `if (value is! String \|\| value.trim().isEmpty) {`; [riderjourney.dart:888](<D:/fyp/lib/Screens/Rider/riderjourney.dart:888>) `if (seats.isEmpty) {` |
| Refresh | [riderjourney.dart:63](<D:/fyp/lib/Screens/Rider/riderjourney.dart:63>) `Future<void> loadRatingStatus() async {`; [riderjourney.dart:231](<D:/fyp/lib/Screens/Rider/riderjourney.dart:231>) `await loadJourney();` |
| Realtime | [riderjourney.dart:490](<D:/fyp/lib/Screens/Rider/riderjourney.dart:490>) `unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(` |
| Disposal | [riderjourney.dart:487](<D:/fyp/lib/Screens/Rider/riderjourney.dart:487>) `refreshTimer?.cancel();`; [riderjourney.dart:521](<D:/fyp/lib/Screens/Rider/riderjourney.dart:521>) `refreshTimer?.cancel();` |
| Stale response/session guard | [riderjourney.dart:64](<D:/fyp/lib/Screens/Rider/riderjourney.dart:64>) `if (!mounted \|\|`; [riderjourney.dart:79](<D:/fyp/lib/Screens/Rider/riderjourney.dart:79>) `final currentGeneration = generation;` |
| Form request keys | [riderjourney.dart:803](<D:/fyp/lib/Screens/Rider/riderjourney.dart:803>) `case 'Completed':`; [riderjourney.dart:806](<D:/fyp/lib/Screens/Rider/riderjourney.dart:806>) `case 'Cancelled':`; [riderjourney.dart:809](<D:/fyp/lib/Screens/Rider/riderjourney.dart:809>) `case 'NoShow':`; [riderjourney.dart:818](<D:/fyp/lib/Screens/Rider/riderjourney.dart:818>) `case 'PickedUp':`; [riderjourney.dart:821](<D:/fyp/lib/Screens/Rider/riderjourney.dart:821>) `case 'Arrived':`; [riderjourney.dart:824](<D:/fyp/lib/Screens/Rider/riderjourney.dart:824>) `case 'Confirmed':`; [riderjourney.dart:840](<D:/fyp/lib/Screens/Rider/riderjourney.dart:840>) `case 'Completed':`; [riderjourney.dart:843](<D:/fyp/lib/Screens/Rider/riderjourney.dart:843>) `case 'Cancelled':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### ridermatchingrides.dart

[ridermatchingrides.dart:1](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:1>) — 1253 lines. Actions: `initState`, `dispose`, `showMessage`, `loadMatchingRides`, `formatNumber`, `formatAmount`, `formatDateTime`, `validRowVersion`, `canRequest`, `buildFindingRideCard`, `buildPreferenceAgreement`, `confirmRideRequest`, `sendRideRequest`, `checkSentRequests`, `sectionCard`, `buildJourneyCard`, `detailRow`, `buildMatchCard`, `buildEmptyState`, `buildRequestStatusCard`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [ridermatchingrides.dart:140](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:140>) `final definitions = JourneyPreferences.validateCatalog(` |
| Loading | [ridermatchingrides.dart:75](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:75>) `bool isLoading = true;`; [ridermatchingrides.dart:133](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:133>) `isLoading = true;` |
| Error | [ridermatchingrides.dart:77](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:77>) `String? errorMessage;`; [ridermatchingrides.dart:120](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:120>) `.showSnackBar(SnackBar(content: Text(message)));` |
| Empty | [ridermatchingrides.dart:242](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:242>) `if (version is! String \|\| version.isEmpty) {`; [ridermatchingrides.dart:397](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:397>) `if (agreement.isEmpty) {` |
| Refresh | [ridermatchingrides.dart:102](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:102>) `loadMatchingRides();`; [ridermatchingrides.dart:127](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:127>) `Future<void> loadMatchingRides() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [ridermatchingrides.dart:106](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:106>) `void dispose() {`; [ridermatchingrides.dart:109](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:109>) `super.dispose();` |
| Stale response/session guard | [ridermatchingrides.dart:117](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:117>) `if (!mounted) return;`; [ridermatchingrides.dart:149](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:149>) `if (!mounted) return;` |
| Form request keys | [ridermatchingrides.dart:550](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:550>) `'rideShareId': rideId,`; [ridermatchingrides.dart:552](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:552>) `'tripPlanId': widget.tripPlanId,`; [ridermatchingrides.dart:554](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:554>) `'rideRowVersion': match['rideRowVersion'],`; [ridermatchingrides.dart:556](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:556>) `'acceptedPreferenceAgreement': agreement,`; [ridermatchingrides.dart:558](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:558>) `'maximumAcceptedAmount': fare['maximumAmount'],` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### ridermytrips.dart

[ridermytrips.dart:1](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1>) — 1906 lines. Actions: `initState`, `startAutomaticUpdates`, `scheduleRefresh`, `stopAutomaticUpdates`, `didChangeAppLifecycleState`, `dispose`, `verifySession`, `clearSessionData`, `loadRecords`, `orderRecords`, `changeTab`, `showMessage`, `formatDateTime`, `validAmount`, `formatAmount`, `textValue`, `isActiveTrip`, `beginAction`, `finishAction`, `confirmAction`, `performAction`, `cancelTrip`, `withdrawRequest`, `rejectInvitation`, `cancelBooking`, `openRequestStatus`, `prepareConfirmedBooking`, `openInvitation`, `openJourney`, `findMatchingRides`, `statusText`, `buildStatus`, `buildTab`, `buildTabs`, `buildCard`, `buildCardHeader`, `locationRow`, `buildLocations`, `detailRow`, `buildMoreDetails`, `primaryButton`, `buildCancelButton`, `buildTripCard`, `buildRequestCard`, `buildBookingCard`, `buildRecord`, `buildEmptyState`, `buildErrorState`, `buildContent`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [ridermytrips.dart:49](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:49>) `bool isLoading = false;`; [ridermytrips.dart:95](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:95>) `// Background loading ke waqt buttons disable nahi honge.` |
| Error | [ridermytrips.dart:55](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:55>) `String? errorMessage;`; [ridermytrips.dart:103](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:103>) `errorMessage != null;` |
| Empty | [ridermytrips.dart:480](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:480>) `return text.isEmpty ? 'Unavailable' : text;`; [ridermytrips.dart:1552](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1552>) `detailRow('Assigned seats', seats.isEmpty ? 'Not available' : seats),` |
| Refresh | [ridermytrips.dart:53](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:53>) `bool refreshQueued = false;`; [ridermytrips.dart:74](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:74>) `Timer? refreshTimer;` |
| Realtime | [ridermytrips.dart:139](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:139>) `unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(` |
| Disposal | [ridermytrips.dart:136](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:136>) `refreshTimer?.cancel();`; [ridermytrips.dart:167](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:167>) `refreshTimer?.cancel();` |
| Stale response/session guard | [ridermytrips.dart:82](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:82>) `int generation = 0;`; [ridermytrips.dart:90](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:90>) `mounted &&` |
| Form request keys | [ridermytrips.dart:1000](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1000>) `case 'active':`; [ridermytrips.dart:1001](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1001>) `case 'accepted':`; [ridermytrips.dart:1002](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1002>) `case 'confirmed':`; [ridermytrips.dart:1003](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1003>) `case 'completed':`; [ridermytrips.dart:1006](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1006>) `case 'pending':`; [ridermytrips.dart:1007](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1007>) `case 'arrived':`; [ridermytrips.dart:1008](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1008>) `case 'pickedup':`; [ridermytrips.dart:1009](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1009>) `case 'inprogress':` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### riderrequeststatus.dart

[riderrequeststatus.dart:1](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:1>) — 1440 lines. Actions: `initState`, `startTimer`, `didChangeAppLifecycleState`, `dispose`, `verifySession`, `validResponse`, `clearSessionData`, `refresh`, `withdraw`, `openJourney`, `otherRides`, `card`, `line`, `detail`, `step`, `money`, `buildFinancialCard`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Loading | [riderrequeststatus.dart:73](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:73>) `bool loading = false;`; [riderrequeststatus.dart:115](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:115>) `!loading &&` |
| Error | [riderrequeststatus.dart:367](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:367>) `} catch (_) {`; [riderrequeststatus.dart:392](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:392>) `} catch (_) {` |
| Empty | [riderrequeststatus.dart:680](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:680>) `return status.isEmpty ? 'Checking request' : 'Request status: $status';`; [riderrequeststatus.dart:1182](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:1182>) `: pending \|\| status.isEmpty` |
| Refresh | [riderrequeststatus.dart:145](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:145>) `refresh();`; [riderrequeststatus.dart:165](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:165>) `timer = Timer.periodic(const Duration(seconds: 1), (_) {` |
| Realtime | [riderrequeststatus.dart:159](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:159>) `unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe((_) {` |
| Disposal | [riderrequeststatus.dart:154](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:154>) `timer?.cancel();`; [riderrequeststatus.dart:207](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:207>) `timer?.cancel();` |
| Stale response/session guard | [riderrequeststatus.dart:84](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:84>) `int generation = 0;`; [riderrequeststatus.dart:95](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:95>) `mounted &&` |
| Form request keys | No direct token found; may be delegated/parent-provided. NOT runtime verified |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### ridertripplan.dart

[ridertripplan.dart:1](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:1>) — 2536 lines. Actions: `verifyPlanSession`, `initializeTrip`, `initState`, `dispose`, `showMessage`, `loadRoutingLimits`, `loadRiderPreferences`, `selectVehicleType`, `toggleSeat`, `changeStep`, `nextStep`, `skipSeatSelection`, `goBack`, `selectDepartureTime`, `formatDateTime`, `formatFlexibility`, `buildTripData`, `checkSavedTrips`, `sectionCard`, `buildStepIndicator`, `buildJourneyCard`, `vehicleOption`, `buildVehicleSelection`, `buildDriverSeat`, `openMatchingRides`, `buildPassengerSeat`, `buildCarLayout`, `buildMotorcycleLayout`, `seatLegend`, `buildSeatSelectionCard`, `buildVehicleSeatsStep`, `modeOption`, `buildTripModeCard`, `buildDepartureCard`, `buildRequirementsCard`, `buildFlexibilityCard`, `buildPreferenceData`, `buildPreferencesCard`, `reviewDetail`, `buildReviewCard`, `buildCurrentStep`, `buildCreatedTripCard`, `buildUncertainCard`, `buildBottomPanel`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [ridertripplan.dart:317](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:317>) `final result = JourneyPreferences.validateCatalog(`; [ridertripplan.dart:628](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:628>) `if (widget.pickupText.trim().isEmpty \|\|` |
| Loading | [ridertripplan.dart:143](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:143>) `bool isLoadingLimits = true;`; [ridertripplan.dart:161](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:161>) `bool isLoadingPreferences = true;` |
| Error | [ridertripplan.dart:68](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:68>) `} catch (_) {`; [ridertripplan.dart:231](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:231>) `.showSnackBar(SnackBar(content: Text(message)));` |
| Empty | [ridertripplan.dart:414](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:414>) `if (currentStep == 0 && selectedSeats.isEmpty) {`; [ridertripplan.dart:628](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:628>) `if (widget.pickupText.trim().isEmpty \|\|` |
| Refresh | [ridertripplan.dart:193](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:193>) `await Future.wait<void>([loadRoutingLimits(), loadRiderPreferences()]);`; [ridertripplan.dart:238](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:238>) `Future<void> loadRoutingLimits() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [ridertripplan.dart:216](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:216>) `void dispose() {`; [ridertripplan.dart:217](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:217>) `scrollController.dispose();` |
| Stale response/session guard | [ridertripplan.dart:52](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:52>) `if (!mounted \|\| sessionInvalid) {`; [ridertripplan.dart:59](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:59>) `if (!mounted) return false;` |
| Form request keys | [ridertripplan.dart:663](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:663>) `'origin': widget.pickupText.trim(),`; [ridertripplan.dart:665](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:665>) `'destination': widget.destinationText.trim(),`; [ridertripplan.dart:667](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:667>) `'pickup': {`; [ridertripplan.dart:668](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:668>) `'latitude': widget.pickupPoint.latitude,`; [ridertripplan.dart:670](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:670>) `'longitude': widget.pickupPoint.longitude,`; [ridertripplan.dart:673](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:673>) `'dropOff': {`; [ridertripplan.dart:674](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:674>) `'latitude': widget.destinationPoint.latitude,`; [ridertripplan.dart:676](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:676>) `'longitude': widget.destinationPoint.longitude,` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

### rider_preferences_screen.dart

[rider_preferences_screen.dart:1](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:1>) — 331 lines. Actions: `initState`, `loadPreferences`, `savePreferences`, `buildPreference`, `dispose`, `build`.

| Concern | Source evidence |
| --- | --- |
| Validation | [rider_preferences_screen.dart:75](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:75>) `if (formKey.currentState?.validate() != true) {`; [rider_preferences_screen.dart:214](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:214>) `validator: (value) {` |
| Loading | [rider_preferences_screen.dart:31](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:31>) `bool isLoading = true;`; [rider_preferences_screen.dart:45](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:45>) `isLoading = true;` |
| Error | [rider_preferences_screen.dart:34](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:34>) `String? errorMessage;`; [rider_preferences_screen.dart:46](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:46>) `errorMessage = null;` |
| Empty | [rider_preferences_screen.dart:217](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:217>) `if (text.isEmpty) return null;`; [rider_preferences_screen.dart:307](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:307>) `if (preferences.isEmpty)` |
| Refresh | [rider_preferences_screen.dart:40](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:40>) `loadPreferences();`; [rider_preferences_screen.dart:43](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:43>) `Future<void> loadPreferences() async {` |
| Realtime | No direct token found; may be delegated/parent-provided. NOT runtime verified |
| Disposal | [rider_preferences_screen.dart:244](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:244>) `void dispose() {`; [rider_preferences_screen.dart:247](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:247>) `super.dispose();` |
| Stale response/session guard | [rider_preferences_screen.dart:52](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:52>) `if (!mounted) return;`; [rider_preferences_screen.dart:58](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:58>) `if (!mounted) return;` |
| Form request keys | [rider_preferences_screen.dart:94](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:94>) `'preferenceId': preference['preferenceId'],`; [rider_preferences_screen.dart:96](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:96>) `'booleanValue': booleanValue,`; [rider_preferences_screen.dart:98](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:98>) `'numberValue': numberValue,` |
Authentication: Session/protected service imported; server remains authoritative. Persistence: no business rows were changed to verify this screen.

## Feature-by-feature audit (all requested A–M items)

### A. Authentication and Session Management

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Registration using email or phone | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Registration draft across multiple screens | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Password validation | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Emergency contact registration | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Login | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| JWT authentication | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Secure token storage | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Access token expiry | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Refresh token rotation | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Session restoration | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Splash screen | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | BROKEN | Investigate existing failing splash widget test using controlled restoration dependency |
| Logout | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Logout from all devices | IMPLEMENTED | NOT IMPLEMENTED | Sessions list/revoke/logout-all APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Session list, current-session label, revoke and logout-all confirmation |
| Session management | IMPLEMENTED | NOT IMPLEMENTED | Sessions list/revoke/logout-all APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Session list, current-session label, revoke and logout-all confirmation |
| Offline password recovery | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |

Evidence: [auth_service.dart:1](<D:/fyp/lib/services/auth_service.dart:1>), [session_service.dart:1](<D:/fyp/lib/services/session_service.dart:1>), [loginscreen.dart:1](<D:/fyp/lib/Screens/Common/loginscreen.dart:1>), [profilesetup.dart:1](<D:/fyp/lib/Screens/Common/profilesetup.dart:1>), [splash.dart:1](<D:/fyp/lib/Screens/Common/splash.dart:1>).

### B. Profile and Account Management

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Profile retrieval | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Profile photo | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Personal information | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Email management | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Phone number management | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Password changes | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Emergency contacts | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Primary emergency contact | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Rider and driver preferences | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Rider and Driver mode switching | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Account verification status | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |

Evidence: [profile_service.dart:1](<D:/fyp/lib/services/profile_service.dart:1>), [profilescreen.dart:1](<D:/fyp/lib/Screens/Common/profilescreen.dart:1>), [mode_service.dart:1](<D:/fyp/lib/services/mode_service.dart:1>).

### C. Driver Verification and Vehicle Management

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Driver registration | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| CNIC documents | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Driving licence | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Vehicle registration documents | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Vehicle photographs | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Multipart form submissions | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Verification status | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Driver eligibility | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Vehicle registration | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Multiple vehicles | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Vehicle editing | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Vehicle activation and deactivation | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Vehicle removal | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Vehicle reverification | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Private document retrieval | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| RowVersion conflict handling | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |

Evidence: [driver_vehicle_service.dart:1](<D:/fyp/lib/services/driver_vehicle_service.dart:1>), [driver_document_service.dart:1](<D:/fyp/lib/services/driver_document_service.dart:1>), [driver_verification_service.dart:1](<D:/fyp/lib/services/driver_verification_service.dart:1>).

### D. Offline Maps and Location Infrastructure

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Local Pakistan OpenStreetMap data | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Planetiler-generated MBTiles | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| TilesController | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| MapTileService | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| MapLibre integration | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Vector PBF rendering | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Local map styles | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Glyphs and sprites | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Map markers | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Device GPS | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Location permissions | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Current location | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| SQLite location search | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Reverse geocoding | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Pickup and destination selection | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| OSRM routing | IMPLEMENTED | IMPLEMENTED | Direct local OSRM HTTP 200; app API offline | NOT TESTED app E2E | IMPLEMENTED | Verify backend routing and Flutter rendering when API is available |
| Route alternatives | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Route polylines | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Distance and duration | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Stopovers | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Saved locations | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Saved routes | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |

Evidence: [offline_map.dart:1](<D:/fyp/lib/widgets/offline_map.dart:1>), [map_style_service.dart:1](<D:/fyp/lib/services/map_style_service.dart:1>), [location_service.dart:1](<D:/fyp/lib/services/location_service.dart:1>), [routing_service.dart:1](<D:/fyp/lib/services/routing_service.dart:1>), [saved_places_service.dart:1](<D:/fyp/lib/services/saved_places_service.dart:1>).

### E. Driver Ride Management

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Driver Home | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Origin and destination | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Route selection | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Stopovers | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Vehicle selection | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Available seats | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Instant rides | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Scheduled rides | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Journey preferences | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Fare estimation | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Ride visibility | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Ride publication | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Published rides | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Ride editing | IMPLEMENTED | NOT IMPLEMENTED | DriverRide PUT unconsumed | NOT TESTED app E2E | BACKEND ONLY | Owner-safe pre-start edit form; preserve RowVersion and booking restrictions |
| Ride cancellation | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Matching riders | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Incoming ride requests | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Request acceptance and rejection | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |

Evidence: [driverhome.dart:1](<D:/fyp/lib/Screens/Driver/driverhome.dart:1>), [driverridereview.dart:1](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1>), [driver_ride_service.dart:1](<D:/fyp/lib/services/driver_ride_service.dart:1>), [driverliveresponses.dart:1](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:1>).

### F. Rider Ride Management

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Rider Home | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Trip planning | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Pickup and drop-off | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Departure time | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Rider preferences | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Ride searching | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Route-based matching | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Match score | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Ride details | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Estimated contribution | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Sending ride requests | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Receiving invitations | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Request status | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Confirmed bookings | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Booking cancellation | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |

Evidence: [ridertripplan.dart:1](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:1>), [ridermatchingrides.dart:1](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:1>), [riderfindingride.dart:1](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:1>), [riderrequeststatus.dart:1](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:1>).

### G. Booking and Seat Allocation

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Request acceptance | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Fare agreement | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Booking confirmation | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Seat allocation | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Available seat updates | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Duplicate booking prevention | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Last-seat concurrency | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Booking cancellation | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Booking history | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Driver and rider booking synchronization | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |

Evidence: [booking_service.dart:1](<D:/fyp/lib/services/booking_service.dart:1>), [driverriderequestdetails.dart:1](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:1>), [riderinvitationdetails.dart:1](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:1>).

### H. Complete Journey Lifecycle

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Start ride | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Driver arrival | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Rider pickup | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Passenger boarding | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Stopover completion | IMPLEMENTED | Intentionally no manual active journey action | Compatibility endpoint wrapper unused | NOT TESTED app E2E | IMPLEMENTED | Preserve route-shaping/GPS retirement; never reintroduce a mandatory stop button |
| Passenger drop-off | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| No-show | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Ride completion | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Final fare settlement | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Driver contribution | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Rider history | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Driver history | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Ratings and reviews | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |

Evidence: [driverjourney.dart:1](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1>), [riderjourney.dart:1](<D:/fyp/lib/Screens/Rider/riderjourney.dart:1>), [ride_lifecycle_service.dart:1](<D:/fyp/lib/services/ride_lifecycle_service.dart:1>), [rating_sheet.dart:1](<D:/fyp/lib/widgets/rating_sheet.dart:1>).

### I. Live Tracking and Navigation

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Location sharing consent | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Live GPS updates | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Driver tracking | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Rider tracking | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Pickup ETA | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Dynamic ETA updates | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Driver navigation | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Route progress | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Route deviation detection | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Automatic rerouting | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Visual navigation instructions | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Tracking cleanup | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| GPS stream disposal | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |

Evidence: [gps_service.dart:1](<D:/fyp/lib/services/gps_service.dart:1>), [journey_live_map.dart:1](<D:/fyp/lib/widgets/journey_live_map.dart:1>), [journey_map_data_service.dart:1](<D:/fyp/lib/services/journey_map_data_service.dart:1>), [pickup_eta_widget.dart:1](<D:/fyp/lib/widgets/pickup_eta_widget.dart:1>).

### J. SignalR and Real-Time Communication

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| SignalR package and version | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Dependency compatibility with the current Flutter/Dart SDK | IMPLEMENTED | IMPLEMENTED | pub deps/analyzer/test compile succeeded | NOT TESTED app E2E | COMPLETE AND VERIFIED | Keep pinned compatible versions; device event delivery remains unverified |
| Compatibility with HTTP and geolocator packages | IMPLEMENTED | IMPLEMENTED | pub deps/analyzer/test compile succeeded | NOT TESTED app E2E | COMPLETE AND VERIFIED | Keep pinned compatible versions; device event delivery remains unverified |
| Shared real-time service | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Hub connection | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| `/hubs/humrah` | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| JWT authentication | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| `RealtimeChanged` event | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Event parsing | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Automatic reconnection | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Connection lifecycle | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Authentication expiry | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Token refresh | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Logout disconnection | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| REST refetch after real-time events | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Duplicate connections | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Event subscription disposal | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Integration into individual screens | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| Actual real-time event delivery evidence | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |

Evidence: [shared_realtime_service.dart:1](<D:/fyp/lib/services/shared_realtime_service.dart:1>), [realtime_service.dart:1](<D:/fyp/lib/services/realtime_service.dart:1>), [session_refresh_lock_web.dart:1](<D:/fyp/lib/services/session_refresh_lock_web.dart:1>).

### K. Notifications and Messaging

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Notification list | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Unread notification count | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Read and unread states | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Notification acknowledgement | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Real-time notifications | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Ride reminders | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Conversation list | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Booking-scoped messaging | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Sending and receiving messages | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Message history | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Read receipts | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| ClientMessageId | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Duplicate message prevention | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |
| Messaging permissions | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Latest source exists: test persistence, invalid input, ownership and account-change behaviour; do not reimplement |

Evidence: [notifications_screen.dart:1](<D:/fyp/lib/Screens/Common/notifications_screen.dart:1>), [notification_badge.dart:1](<D:/fyp/lib/widgets/notification_badge.dart:1>), [conversations_screen.dart:1](<D:/fyp/lib/Screens/Common/conversations_screen.dart:1>), [ridechat.dart:1](<D:/fyp/lib/Screens/Common/ridechat.dart:1>).

### L. Carpool Groups

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Group creation | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Group list | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Group details | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Invite friends | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Accept or reject invitations | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Group membership | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Remove members | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Leave groups | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Group routes | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Group stopovers | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Recurring schedules | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Schedule occurrences | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Group ride publication | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| GroupOnly visibility | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| GroupFirst visibility | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Public visibility | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |
| Group ride matching and booking | IMPLEMENTED | NOT IMPLEMENTED | 18 group APIs unconsumed | NOT TESTED app E2E | BACKEND ONLY | Create group/member/route/schedule screens and wire existing APIs |

Evidence: [GroupsController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:1>), [GroupService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/GroupManagement/Group/GroupService.cs:1>).

### M. Safety Features

| Feature | Backend Status | Frontend UI Status | API Integration | Runtime Testing | Overall Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- |
| Emergency contacts | IMPLEMENTED | IMPLEMENTED | Source call path; NOT TESTED end to end | NOT TESTED app E2E | IMPLEMENTED | Execute isolated authenticated success/error/reload checks |
| SOS event submission | IMPLEMENTED | NOT IMPLEMENTED | No Flutter safety/share service or action | NOT TESTED app E2E | BACKEND ONLY | Wire safety/report/share UI to existing API; validate privacy and expiry |
| Emergency contact calling | No telephony/emergency-dispatch service | NOT IMPLEMENTED | No Flutter safety/share service or action | NOT TESTED app E2E | NOT IMPLEMENTED | Add explicit user-triggered device calling UI; do not claim emergency-service dispatch |
| Issue reporting | IMPLEMENTED | NOT IMPLEMENTED | No Flutter safety/share service or action | NOT TESTED app E2E | BACKEND ONLY | Wire safety/report/share UI to existing API; validate privacy and expiry |
| Issue history | IMPLEMENTED | NOT IMPLEMENTED | No Flutter safety/share service or action | NOT TESTED app E2E | BACKEND ONLY | Wire safety/report/share UI to existing API; validate privacy and expiry |
| Journey sharing | IMPLEMENTED | NOT IMPLEMENTED | No Flutter safety/share service or action | NOT TESTED app E2E | BACKEND ONLY | Wire safety/report/share UI to existing API; validate privacy and expiry |
| Secure sharing links | IMPLEMENTED | NOT IMPLEMENTED | No Flutter safety/share service or action | NOT TESTED app E2E | BACKEND ONLY | Wire safety/report/share UI to existing API; validate privacy and expiry |
| Share expiry | IMPLEMENTED | NOT IMPLEMENTED | No Flutter safety/share service or action | NOT TESTED app E2E | BACKEND ONLY | Wire safety/report/share UI to existing API; validate privacy and expiry |
| Share revocation | IMPLEMENTED | NOT IMPLEMENTED | No Flutter safety/share service or action | NOT TESTED app E2E | BACKEND ONLY | Wire safety/report/share UI to existing API; validate privacy and expiry |
| Location sharing permissions | IMPLEMENTED | NOT IMPLEMENTED | No Flutter safety/share service or action | NOT TESTED app E2E | BACKEND ONLY | Wire safety/report/share UI to existing API; validate privacy and expiry |
| Shared journey viewer | IMPLEMENTED | NOT IMPLEMENTED | No Flutter safety/share service or action | NOT TESTED app E2E | BACKEND ONLY | Wire safety/report/share UI to existing API; validate privacy and expiry |

Evidence: [SafetyController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:1>), [JourneySharingController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:1>), [safety_security_screen.dart:1](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:1>).

## Complete lib file inventory

| File | Responsibility | Navigation/import reachability | Methods/classes |
| --- | --- | --- | --- |
| [api_config.dart:1](<D:/fyp/lib/config/api_config.dart:1>) | Configuration/theme/entry | Reachable import | ApiConfig |
| [main.dart:1](<D:/fyp/lib/main.dart:1>) | Configuration/theme/entry | Reachable import | build |
| [journey_state.dart:1](<D:/fyp/lib/models/journey_state.dart:1>) | Model | Reachable import | validId, driverCanOpen, riderCanOpen, canSearch, tripBookings, pendingRequests, outgoingRequest, reviewableInvitation |
| [location_result.dart:1](<D:/fyp/lib/models/location_result.dart:1>) | Model | Reachable import | LocationResult |
| [registration_draft.dart:1](<D:/fyp/lib/models/registration_draft.dart:1>) | Model | Reachable import | toJson, toJson |
| [route_result.dart:1](<D:/fyp/lib/models/route_result.dart:1>) | Model | Reachable import | RouteResult, RouteOption, RouteLeg, RouteWaypoint |
| [routing_limits.dart:1](<D:/fyp/lib/models/routing_limits.dart:1>) | Model | Reachable import | RoutingLimits |
| [stopover.dart:1](<D:/fyp/lib/models/stopover.dart:1>) | Model | Reachable import | Stopover |
| [user_profile.dart:1](<D:/fyp/lib/models/user_profile.dart:1>) | Model | Reachable import | ProfileCompletion, DriverEligibility, UserProfile |
| [account_verification_screen.dart:1](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:1>) | Screen | Reachable import | initState, loadVerificationStatus, _openEmailScreen, _openPhoneScreen, dispose, build |
| [add_change_phone_screen.dart:1](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:1>) | Screen | Reachable import | initState, dispose, _normalizePhone, _validatePhone, _savePhoneNumber, build |
| [add_edit_emergency_contact_screen.dart:1](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:1>) | Screen | Reachable import | initState, dispose, _normalizePhone, _validatePhone, _saveContact, build |
| [change_email_screen.dart:1](<D:/fyp/lib/Screens/Common/change_email_screen.dart:1>) | Screen | Reachable import | dispose, _validateEmail, _saveEmail, build |
| [change_password_screen.dart:1](<D:/fyp/lib/Screens/Common/change_password_screen.dart:1>) | Screen | Reachable import | dispose, _validateCurrentPassword, _validateNewPassword, _validateConfirmPassword, _updatePassword, build |
| [choosemode.dart:1](<D:/fyp/lib/Screens/Common/choosemode.dart:1>) | Screen | Reachable import | _showMessage, continueWithMode, buildModeCard, dispose, build |
| [contact_information_screen.dart:1](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:1>) | Screen | Reachable import | _openEmailScreen, _openPhoneScreen, initState, loadContactInformation, _openEmergencyContacts, dispose, build |
| [conversations_screen.dart:1](<D:/fyp/lib/Screens/Common/conversations_screen.dart:1>) | Screen | Reachable import | initState, startAutomaticUpdates, scheduleRefresh, stopAutomaticUpdates, didChangeAppLifecycleState, verifySession, clearPrivateData, loadConversations, openChat, formatTime, buildFilters, buildConversationCard, buildConversationList, build, dispose |
| [edit_personal_information_screen.dart:1](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:1>) | Screen | Reachable import | initState, dispose, _handleBack, _closeScreen, _saveChanges, build |
| [emergency_contacts_screen.dart:1](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:1>) | Screen | Reachable import | initState, loadContacts, _notifyParent, _showMessage, _openContactForm, _setPrimary, _deleteContact, _showManageContacts, _contactDetails, build |
| [forgot_password_screen.dart:1](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:1>) | Screen | Reachable import | isValidPassword, resetPassword, dispose, build |
| [gpstestscreen.dart:1](<D:/fyp/lib/Screens/Common/gpstestscreen.dart:1>) | Screen | No main import path | initState, startTracking, stopTracking, didChangeAppLifecycleState, dispose, build |
| [loginscreen.dart:1](<D:/fyp/lib/Screens/Common/loginscreen.dart:1>) | Screen | Reachable import | isValidEmail, isValidPhone, openHomeScreen, startLogin, dispose, buildOption, build |
| [mode_loading_screen.dart:1](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:1>) | Screen | Reachable import | initState, loadMode, dispose, build |
| [notifications_screen.dart:1](<D:/fyp/lib/Screens/Common/notifications_screen.dart:1>) | Screen | Reachable import | initState, scheduleRefresh, isDriverOfRide, getRelatedScreen, openRelatedScreen, hasSameSession, clearPrivateData, loadNotifications, acknowledgeReceivedNotifications, updateReadStatus, openNotification, showNotificationDetails, formatTime, buildNotificationCard, buildNotificationList, build, dispose |
| [personalinformationscreen.dart:1](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart:1>) | Screen | Reachable import | initState, _openEditScreen, build |
| [profilescreen.dart:1](<D:/fyp/lib/Screens/Common/profilescreen.dart:1>) | Screen | Reachable import | getFieldLabel, loadProfile, initState, _updateVerificationStatus, _completeVerification, _openVerificationStatus, _handleEligibilityTap, buildMenuCard, buildRiderSummaryCard, dispose, build |
| [profilesetup.dart:1](<D:/fyp/lib/Screens/Common/profilesetup.dart:1>) | Screen | Reachable import | dispose, isValidEmail, normalizePhone, isValidPhone, showError, openChooseMode, openLogin, hasDuplicateContacts, addContact, removeContact, completeProfile, dispose, buildEmergencyContact, build |
| [registrationscreen.dart:1](<D:/fyp/lib/Screens/Common/registrationscreen.dart:1>) | Screen | Reachable import | openSignup, build |
| [ridechat.dart:1](<D:/fyp/lib/Screens/Common/ridechat.dart:1>) | Screen | Reachable import | initState, getLatestUnreadMessageId, markIncomingMessagesAsRead, scheduleReadReceipt, startPolling, scheduleRefresh, flushRefresh, didChangeAppLifecycleState, dispose, mergeMessages, clearIfCommitted, denyAccess, verifyChatSession, loadMessages, scrollToBottom, send, timeLabel, bubble, quickReply, composer, build |
| [safety_security_screen.dart:1](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:1>) | Screen | Reachable import | initState, _openChangePassword, loadSafetyInformation, _showMessage, _openRecoveryCode, _openEmergencyContacts, _openAccountVerification, dispose, build |
| [saved_locations_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:1>) | Screen | Reachable import | initState, verifySession, clearSessionData, loadLocations, openLocationForm, deleteLocation, showMessage, didChangeAppLifecycleState, buildAddButton, buildLocationMenu, buildLocationCard, buildEmptyState, buildLoading, buildError, build, dispose |
| [saved_location_form.dart:1](<D:/fyp/lib/Screens/Common/saved_location_form.dart:1>) | Screen | Reachable import | initState, initializeForm, verifySession, clearSessionData, didChangeAppLifecycleState, checkSessionOnResume, addressChanged, searchLocations, selectLocation, closeSuggestions, saveLocation, inputCard, build, dispose |
| [saved_routes_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:1>) | Screen | Reachable import | confirmRiderStopovers, openRiderRoute, buildUseRouteButton, initState, verifySession, isAuthenticationError, clearSessionData, loadRoutes, openRouteForm, deleteRoute, showMessage, didChangeAppLifecycleState, getStopovers, buildRoutePoint, buildRouteLocations, buildRouteMenu, buildRouteCard, buildAddButton, buildEmptyState, buildLoading, buildError, buildHeading, build, dispose |
| [saved_route_form.dart:1](<D:/fyp/lib/Screens/Common/saved_route_form.dart:1>) | Screen | Reachable import | initState, verifySession, isAuthenticationError, clearSessionData, createPoint, loadForm, populateRoute, openLocationSelector, closeLocationSelector, searchChanged, searchLocations, applyPoint, selectSearchResult, selectSavedLocation, removeStopover, saveRoute, didChangeAppLifecycleState, inputCard, buildPoint, buildLocationSelector, buildAddStopover, buildForm, buildSaveButton, buildError, build, dispose |
| [setpassword.dart:1](<D:/fyp/lib/Screens/Common/setpassword.dart:1>) | Screen | Reachable import | initState, updateScreen, dispose, buildRequirement, build |
| [signup.dart:1](<D:/fyp/lib/Screens/Common/signup.dart:1>) | Screen | Reachable import | isValidEmail, isValidPhone, showError, continueRegistration, dispose, build |
| [splash.dart:1](<D:/fyp/lib/Screens/Common/splash.dart:1>) | Screen | Reachable import | restoreSession, dispose, build |
| [add_edit_vehicle_screen.dart:1](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:1>) | Screen | Reachable import | initState, _validateText, _validateYear, _validateCapacity, _normalizeRegistration, _validateRegistration, _showMessage, _saveVehicle, _buildVehicleType, _field, _buildVehicleForm, _buildInformationCard, dispose, build |
| [driverbookings.dart:1](<D:/fyp/lib/Screens/Driver/driverbookings.dart:1>) | Screen | Reachable import | initState, dispose, loadBookings, showMessage, cancelBooking, formatAmount, formatTime, detailRow, buildSeats, bookingCard, buildContent, build |
| [driverdeparturepreferences.dart:1](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:1>) | Screen | Reachable import | initState, dispose, loadPreferences, selectRideMode, selectDate, selectTime, showMessage, sectionCard, sectionTitle, modeCard, buildRideMode, buildDepartureCard, changeLuggage, buildLuggageCard, preferenceTitle, preferenceCard, buildPreferencesCard, summaryRow, buildJourneySummary, buildPreferenceData, coordinateToJson, buildRideData, continueJourney, build |
| [driverhome.dart:1](<D:/fyp/lib/Screens/Driver/driverhome.dart:1>) | Screen | Reachable import | switchToRiderMode, loadRoutePreview, openSavedRoutes, _startLocationSearch, openMyRides, _closeLocationSearch, openSavedPlaces, loadProfile, initState, loadDrawerPhoto, dispose, openProfile, onPickupChanged, onDestinationChanged, _onLocationFieldTap, _selectLocationResult, _formatCoordinates, _loadLocationName, useCurrentLocation, loadCurrentLocation, selectDestination, _findMapLocation, openFullMap, showMessage, _getRequirementLabel, _showEligibilityDialog, _requireDriverEligibility, _runDriverTask, _handleOfferRide, _onDriverDrawerItem, quickAction, buildRoutePreview, build |
| [driverincomingrequests.dart:1](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:1>) | Screen | No main import path | initState, dispose, loadRequests, openRequest, formatAmount, requestCard, buildContent, build |
| [driverjourney.dart:1](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1>) | Screen | Reachable import | loadPassengerRatings, openPassengerRating, buildPassengerRatingRow, buildPassengerRatings, initState, startAutomaticUpdates, scheduleRefresh, stopAutomaticUpdates, didChangeAppLifecycleState, didUpdateWidget, dispose, verifySession, clearSessionData, loadRide, showMessage, performAction, passengerActions, markNoShow, valueText, passengerName, formatDate, validAmount, formatAmount, assignedSeats, passengerStatus, openChat, card, title, label, detailRow, locationRow, passengerAvatar, actionButton, buildPassenger, buildPassengers, buildHistoricalPassengers, buildJourneyDetails, buildFinancialSummary, buildCompletedSummary, buildCancelledSummary, buildJourneyStatus, buildActiveJourney, buildError, buildContent, buildHeader, buildConnectionWarning, build |
| [driverliveresponses.dart:1](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:1>) | Screen | Reachable import | initState, startUpdates, scheduleRefresh, stopUpdates, didChangeAppLifecycleState, dispose, verifySession, validResponse, clearPrivateData, refreshResponses, refreshMatches, openRequest, alreadyInvited, canInvite, confirmInvitation, sendInvitation, showMessage, valueText, formatDateTime, formatNumber, formatAmount, statusText, card, title, label, detailRow, locationRow, identity, primary, contribution, requestCard, matchCard, sentCard, tabItem, buildTabs, emptyState, connectionNotice, buildHistory, buildRequests, buildMatches, buildSent, tabContent, buildHeader, build |
| [drivermatchingriders.dart:1](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:1>) | Screen | No main import path | initState, dispose, loadMatchingRiders, showMessage, alreadyInvited, canInvite, confirmInvitation, sendInvitation, formatDateTime, formatNumber, formatAmount, detailRow, locationRow, buildRiderCard, buildBody, build |
| [drivermyrides.dart:1](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:1>) | Screen | Reachable import | initState, dispose, loadRides, formatDeparture, formatCost, openRide, locationRow, rideCard, buildContent, build |
| [driverridedetails.dart:1](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:1>) | Screen | Reachable import | initState, dispose, findMatchingRiders, verifySession, loadRide, openJourney, openBookings, openIncomingRequests, showMessage, cancelRide, formatDeparture, formatNumber, detailRow, thinDivider, sectionCard, managementShortcut, buildManagement, locationRow, overviewMetric, formatWithUnit, buildDetails, buildContent, buildHeader, build |
| [driverriderequestdetails.dart:1](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:1>) | Screen | Reachable import | validAgreement, preferenceLabel, preferenceValue, acceptRequest, initState, dispose, loadRequest, showMessage, rejectRequest, formatAmount, buildAgreementCard, detailRow, sectionCard, buildRequestCard, buildSavedFareCard, buildPreviewCard, buildContent, buildRoutePreviewCard, formatDistance, formatPercentage, formatTime, build |
| [driverridereview.dart:1](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1>) | Screen | Reachable import | initState, verifySession, invalidateSession, loadEstimatedCost, publishRide, startWaitingUpdates, scheduleRefresh, stopWaitingUpdates, validResponse, refreshWaiting, refreshMatches, didChangeAppLifecycleState, dispose, openPublishedPage, openResponses, openMatches, openJourney, openRideDetails, returnHome, goBack, formatDeparture, valueText, formatAmount, formatKm, title, label, sectionCard, summaryRow, locationRow, messageCard, buildRouteCard, buildRideDetails, buildPreferencesCard, buildCostCard, buildReviewContent, buildPublishingContent, buildPublishedSummary, responseMetric, buildResponsesCard, buildSuccessContent, buildBottomButton, build |
| [driverroutestopover.dart:1](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:1>) | Screen | Reachable import | initState, dispose, invalidateRouteSession, verifyRouteSession, loadRoutes, selectRoute, openStopoverSheet, moveStopover, deleteStopover, toggleStopoverSelection, onStopoverMapTap, buildStopoverPolicy, applyStopovers, showMessage, openExpandedMap, continueJourney, routeField, buildRouteOptions, buildRouteCard, stopoverCard, buildDetourCard, build |
| [drivervehicleseats.dart:1](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:1>) | Screen | Reachable import | initState, dispose, isEligibleVehicle, loadVehicles, selectVehicle, toggleSeat, showMessage, buildSeat, buildCarLayout, buildMotorcycleLayout, continueJourney, vehicleCard, seatLegend, seatsCard, journeySummary, summaryRow, buildContent, build |
| [driververification.dart:1](<D:/fyp/lib/Screens/Driver/driververification.dart:1>) | Screen | Reachable import | _submitVerification, pickPhoto, buildField, twoColumns, showMessage, selectExpiryDate, nextStep, previousStep, dispose, buildIdentityStep, buildLicenseStep, buildVehicleStep, buildStepCircle, buildStepper, build |
| [driver_activity_ratings_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:1>) | Screen | Reachable import | initState, loadActivity, _formatDate, _openRideHistory, _detail, _buildOverviewCard, _emptyCard, _reviewCard, dispose, build |
| [driver_documents_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:1>) | Screen | Reachable import | initState, loadDocuments, _getDocumentTitle, _formatDate, _getStatus, _openDocument, _sectionCard, _documentRow, _personalDocumentRows, _buildVehicleDocuments, dispose, build |
| [driver_document_photo_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:1>) | Screen | Reachable import | initState, _showMessage, _choosePhoto, _savePhoto, build, initState, loadDocument, _formatDate, _detail, _buildDocumentCard, dispose, build |
| [driver_ride_history_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_ride_history_screen.dart:1>) | Screen | Reachable import | _formatDate, _informationCard, _rideCard, build |
| [driver_verification_status_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:1>) | Screen | Reachable import | initState, loadVerificationStatus, _getRequirementLabel, _openDocuments, _completeVerification, _buildCard, _detail, _buildIdentityCard, _buildEligibilityCard, dispose, build |
| [driving_preferences_screen.dart:1](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:1>) | Screen | Reachable import | initState, loadPreferences, _getPreferenceValue, _openEditScreen, _detail, _buildEmptyCard, _buildSavedCard, _buildInformationCard, dispose, build |
| [edit_driving_preferences_screen.dart:1](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:1>) | Screen | Reachable import | initState, _getSelectedValue, _updatePreference, _showMessage, _savePreferences, _buildPreferenceInput, dispose, build |
| [my_vehicles_screen.dart:1](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:1>) | Screen | Reachable import | dispose, loadVehicles, initState, _addVehicle, _openVehicleDetails, _getVerificationStatus, _getActiveStatus, _vehicleCard, build |
| [vehicle_details_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:1>) | Screen | Reachable import | initState, loadVehicle, _showMessage, _editVehicle, _confirmAction, _changeVehicleState, _deactivateVehicle, _reactivateVehicle, _removeVehicle, _reverifyVehicle, _openVehiclePhotos, _openRegistration, _getValue, _buildCard, _detail, _buildVehicleDetails, _managementTile, _buildManagementCard, _buildInformationCard, dispose, build |
| [vehicle_documents_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:1>) | Screen | Reachable import | initState, loadDocuments, _showMessage, _getDocuments, _viewDocument, _uploadDocument, _getStatus, _documentCard, dispose, build |
| [vehicle_photos_screen.dart:1](<D:/fyp/lib/Screens/Driver/vehicle_photos_screen.dart:1>) | Screen | No main import path | initState, _hasPhoto, _selectPhoto, _savePhotos, _photoTile, build |
| [riderfindingride.dart:1](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:1>) | Screen | Reachable import | initState, startUpdates, scheduleRefresh, stopUpdates, didChangeAppLifecycleState, dispose, verifySession, validResponse, loadRoute, clearSessionData, refresh, loadMatchingRides, openPage, openMatches, openResponse, openJourney, openTrips, leaveSearch, valueText, formatAmount, formatTime, formatKm, title, label, card, locationRow, detailRow, primaryButton, buildTripSummary, buildRoutePreview, buildSearchProgress, buildMatchCard, buildSearchingState, buildEmptyState, buildExistingJourney, buildErrorCard, buildContent, buildFooter, buildHeader, build |
| [riderhome.dart:1](<D:/fyp/lib/Screens/Rider/riderhome.dart:1>) | Screen | Reachable import | switchToDriverMode, openSavedRoutes, openSavedPlaces, initState, dispose, showMessage, loadProfile, loadDrawerPhoto, openProfile, _startLocationSearch, _closeLocationSearch, onPickupChanged, onDestinationChanged, _onLocationFieldTap, _selectLocationResult, _formatCoordinates, _loadLocationName, loadCurrentLocation, useCurrentLocation, selectDestination, _findMapLocation, loadRoutePreview, openFullMap, _handleFindRide, _onRiderDrawerItem, openMyTrips, quickAction, buildModeLabel, buildLocationCard, buildMap, buildRoutePreview, buildBottomPanel, build |
| [riderinvitationdetails.dart:1](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:1>) | Screen | Reachable import | initState, startUpdates, stopUpdates, didChangeAppLifecycleState, dispose, verifySession, validResponse, clearSessionData, sameTerms, loadInvitation, acceptInvitation, openJourney, amount, dateText, detail, card, buildAcceptedCard, buildContent, build |
| [riderjourney.dart:1](<D:/fyp/lib/Screens/Rider/riderjourney.dart:1>) | Screen | Reachable import | loadRatingStatus, openRatingSheet, buildDriverRatingCard, initState, startAutomaticUpdates, scheduleRefresh, stopAutomaticUpdates, didChangeAppLifecycleState, didUpdateWidget, dispose, verifySession, clearSessionData, loadJourney, formatDate, formatAmount, valueText, assignedSeats, card, label, strong, routeRow, detailRow, buildDriverAvatar, driverCard, completedSummary, progressStep, progressCard, openChat, buildJourneyMap, buildJourney, buildHeader, buildContent, buildConnectionWarning, build |
| [ridermatchingrides.dart:1](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:1>) | Screen | Reachable import | initState, dispose, showMessage, loadMatchingRides, formatNumber, formatAmount, formatDateTime, validRowVersion, canRequest, buildFindingRideCard, buildPreferenceAgreement, confirmRideRequest, sendRideRequest, checkSentRequests, sectionCard, buildJourneyCard, detailRow, buildMatchCard, buildEmptyState, buildRequestStatusCard, build |
| [ridermytrips.dart:1](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1>) | Screen | Reachable import | initState, startAutomaticUpdates, scheduleRefresh, stopAutomaticUpdates, didChangeAppLifecycleState, dispose, verifySession, clearSessionData, loadRecords, orderRecords, changeTab, showMessage, formatDateTime, validAmount, formatAmount, textValue, isActiveTrip, beginAction, finishAction, confirmAction, performAction, cancelTrip, withdrawRequest, rejectInvitation, cancelBooking, openRequestStatus, prepareConfirmedBooking, openInvitation, openJourney, findMatchingRides, statusText, buildStatus, buildTab, buildTabs, buildCard, buildCardHeader, locationRow, buildLocations, detailRow, buildMoreDetails, primaryButton, buildCancelButton, buildTripCard, buildRequestCard, buildBookingCard, buildRecord, buildEmptyState, buildErrorState, buildContent, build |
| [riderrequeststatus.dart:1](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:1>) | Screen | Reachable import | initState, startTimer, didChangeAppLifecycleState, dispose, verifySession, validResponse, clearSessionData, refresh, withdraw, openJourney, otherRides, card, line, detail, step, money, buildFinancialCard, build |
| [ridertripplan.dart:1](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:1>) | Screen | Reachable import | verifyPlanSession, initializeTrip, initState, dispose, showMessage, loadRoutingLimits, loadRiderPreferences, selectVehicleType, toggleSeat, changeStep, nextStep, skipSeatSelection, goBack, selectDepartureTime, formatDateTime, formatFlexibility, buildTripData, checkSavedTrips, sectionCard, buildStepIndicator, buildJourneyCard, vehicleOption, buildVehicleSelection, buildDriverSeat, openMatchingRides, buildPassengerSeat, buildCarLayout, buildMotorcycleLayout, seatLegend, buildSeatSelectionCard, buildVehicleSeatsStep, modeOption, buildTripModeCard, buildDepartureCard, buildRequirementsCard, buildFlexibilityCard, buildPreferenceData, buildPreferencesCard, reviewDetail, buildReviewCard, buildCurrentStep, buildCreatedTripCard, buildUncertainCard, buildBottomPanel, build |
| [rider_preferences_screen.dart:1](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:1>) | Screen | Reachable import | initState, loadPreferences, savePreferences, buildPreference, dispose, build |
| [api_service.dart:1](<D:/fyp/lib/services/api_service.dart:1>) | Service/helper | Reachable import | get, post, close, put, delete, patch, putMultipart, postMultipart |
| [auth_service.dart:1](<D:/fyp/lib/services/auth_service.dart:1>) | Service/helper | Reachable import | login, resetPassword, signup, generateRecoveryCode |
| [booking_service.dart:1](<D:/fyp/lib/services/booking_service.dart:1>) | Service/helper | Reachable import | acceptRequest, getRideBookings, cancelBooking, readBookingError |
| [driver_document_service.dart:1](<D:/fyp/lib/services/driver_document_service.dart:1>) | Service/helper | Reachable import | getMyDocuments, getDocumentById, getDocumentFile, getVehicleDocuments, uploadVehicleDocument |
| [driver_invitation_service.dart:1](<D:/fyp/lib/services/driver_invitation_service.dart:1>) | Service/helper | Reachable import | sendInvitation, getSentInvitations |
| [driver_matching_service.dart:1](<D:/fyp/lib/services/driver_matching_service.dart:1>) | Service/helper | Reachable import | findMatchingRiders |
| [driver_ride_service.dart:1](<D:/fyp/lib/services/driver_ride_service.dart:1>) | Service/helper | Reachable import | publishRide, readErrorMessage, estimateJourneyCost, estimateJourneyCostDetails, getMyRides, getRideById, getFinancialSummary, cancelRide |
| [driver_vehicle_service.dart:1](<D:/fyp/lib/services/driver_vehicle_service.dart:1>) | Service/helper | Reachable import | getMyVehicles, getVehicleById, registerVehicle, updateVehicle, changeVehicleState |
| [driver_verification_service.dart:1](<D:/fyp/lib/services/driver_verification_service.dart:1>) | Service/helper | Reachable import | getStatus, submitVerification |
| [gps_service.dart:1](<D:/fyp/lib/services/gps_service.dart:1>) | Service/helper | Reachable import | checkPermission, getCurrentPosition |
| [journey_map_data_service.dart:1](<D:/fyp/lib/services/journey_map_data_service.dart:1>) | Service/helper | Reachable import | loadTracking, isFresh, loadDriverNavigation, clearTracking, clearNavigation, clear, dispose |
| [location_service.dart:1](<D:/fyp/lib/services/location_service.dart:1>) | Service/helper | Reachable import | searchLocations, reverseGeocode |
| [map_style_service.dart:1](<D:/fyp/lib/services/map_style_service.dart:1>) | Service/helper | Reachable import | getMapStyle |
| [matching_service.dart:1](<D:/fyp/lib/services/matching_service.dart:1>) | Service/helper | Reachable import | findMatchingRides, sendRideRequest, getOutgoingRequests, getErrorMessage |
| [mode_service.dart:1](<D:/fyp/lib/services/mode_service.dart:1>) | Service/helper | Reachable import | getMode, updateMode |
| [notification_service.dart:1](<D:/fyp/lib/services/notification_service.dart:1>) | Service/helper | Reachable import | getNotifications, getUnreadCount, getNotificationById, acknowledgeNotification, markAsRead, markAllAsRead |
| [pickup_eta_service.dart:1](<D:/fyp/lib/services/pickup_eta_service.dart:1>) | Service/helper | Reachable import | getEta, refreshEta, completeDriverStop, readResponse |
| [profile_activity_service.dart:1](<D:/fyp/lib/services/profile_activity_service.dart:1>) | Service/helper | Reachable import | getDriverActivity, getRiderActivity |
| [profile_service.dart:1](<D:/fyp/lib/services/profile_service.dart:1>) | Service/helper | Reachable import | getMyProfile, updatePersonalInfo, getEmergencyContacts, saveEmail, savePhoneNumber, deleteEmergencyContact, setPrimaryEmergencyContact, _contactActionResult, addEmergencyContact, updateEmergencyContact, changePassword, getProfilePhoto, uploadProfilePhoto, getDriverPreferences, saveDriverPreferences, changeMode, getMode, getDriverJourneyPreferences |
| [protected_api_service.dart:1](<D:/fyp/lib/services/protected_api_service.dart:1>) | Service/helper | Reachable import | _bound, _checkSession, get, put, post, _getWriteToken, delete, patch, putMultipart, postMultipart |
| [rating_service.dart:1](<D:/fyp/lib/services/rating_service.dart:1>) | Service/helper | Reachable import | getMyRatingStatus, submitRating, readResponse |
| [realtime_service.dart:1](<D:/fyp/lib/services/realtime_service.dart:1>) | Service/helper | Reachable import | _isCurrent, connect, _connectHub, _scheduleRefresh, _startReconnectTimer, _setRetryDelay, _closeHub, _deactivate, pause, dispose |
| [rider_activity_service.dart:1](<D:/fyp/lib/services/rider_activity_service.dart:1>) | Service/helper | Reachable import | getUserId, getMyTrips, getMyRequests, getMyBookings, cancelTrip, cancelRequest, rejectInvitation, cancelBooking, errorMessage |
| [rider_trip_plan_service.dart:1](<D:/fyp/lib/services/rider_trip_plan_service.dart:1>) | Service/helper | Reachable import | createTripPlan, getRoutingLimits, getRiderPreferences, getSmokingPreferenceId, getMyTripPlans, saveRiderPreferences |
| [ride_lifecycle_service.dart:1](<D:/fyp/lib/services/ride_lifecycle_service.dart:1>) | Service/helper | Reachable import | getRideState, startRide, arriveAtPickup, pickupPassenger, dropoffPassenger, markNoShow, completeRide, performAction, readResponse |
| [ride_message_service.dart:1](<D:/fyp/lib/services/ride_message_service.dart:1>) | Service/helper | Reachable import | path, newMessageId, getConversations, getMessages, sendMessage, markMessagesAsRead, readResponse |
| [ride_navigation_service.dart:1](<D:/fyp/lib/services/ride_navigation_service.dart:1>) | Service/helper | Reachable import | getNavigation, processNavigation, readResponse |
| [ride_request_service.dart:1](<D:/fyp/lib/services/ride_request_service.dart:1>) | Service/helper | Reachable import | getMyRequests, getRequestById, getRequestPreview, getIncomingRequests, rejectRequest |
| [ride_tracking_service.dart:1](<D:/fyp/lib/services/ride_tracking_service.dart:1>) | Service/helper | Reachable import | setSharing, updateLocation, getTracking, readResponse |
| [routing_service.dart:1](<D:/fyp/lib/services/routing_service.dart:1>) | Service/helper | Reachable import | getLimits, _coordinateToJson, getRoutes, _readErrorMessage |
| [saved_places_service.dart:1](<D:/fyp/lib/services/saved_places_service.dart:1>) | Service/helper | Reachable import | getSavedLocations, getSavedLocation, createSavedLocation, updateSavedLocation, deleteSavedLocation, getSavedRoutes, getSavedRoute, createSavedRoute, updateSavedRoute, deleteSavedRoute, locationBody, routeBody, validateId, validateText, validateCoordinates, readList, readRecord, validateRecord |
| [session_refresh_lock.dart:1](<D:/fyp/lib/services/session_refresh_lock.dart:1>) | Service/helper | Reachable import |  |
| [session_refresh_lock_web.dart:1](<D:/fyp/lib/services/session_refresh_lock_web.dart:1>) | Service/helper | Conditional web import | Function |
| [session_service.dart:1](<D:/fyp/lib/services/session_service.dart:1>) | Service/helper | Reachable import | saveToken, saveSession, getSessionData, getToken, getRefreshToken, getSessionId, clearSession, logout, checkSession, refreshSession, renewSession, _refreshRejectedBeforeRotation |
| [shared_realtime_service.dart:1](<D:/fyp/lib/services/shared_realtime_service.dart:1>) | Service/helper | Reachable import | _connect, _notify, didChangeAppLifecycleState, stop |
| [app_colors.dart:1](<D:/fyp/lib/theme/app_colors.dart:1>) | Configuration/theme/entry | Reachable import | AppColors |
| [app_button.dart:1](<D:/fyp/lib/widgets/app_button.dart:1>) | Widget | Reachable import | build |
| [contact_action_tile.dart:1](<D:/fyp/lib/widgets/contact_action_tile.dart:1>) | Widget | Reachable import | build |
| [drawer.dart:1](<D:/fyp/lib/widgets/drawer.dart:1>) | Widget | Reachable import | getInitials, logout, selectItem, menuItem, sectionTitle, build |
| [drivereligibilitycard.dart:1](<D:/fyp/lib/widgets/drivereligibilitycard.dart:1>) | Widget | Reachable import | getRequirementLabel, build |
| [driver_financial_summary_widget.dart:1](<D:/fyp/lib/widgets/driver_financial_summary_widget.dart:1>) | Widget | Reachable import | validAmount, money, label, detail, statusText, passengerRow, build |
| [driver_navigation_widget.dart:1](<D:/fyp/lib/widgets/driver_navigation_widget.dart:1>) | Widget | No main import path | initState, didUpdateWidget, startReading, stopReading, didChangeAppLifecycleState, dispose, canApply, loadNavigation, formatDistance, formatDuration, detail, buildGuidance, buildActiveRouteMap, build |
| [image_picker.dart:1](<D:/fyp/lib/widgets/image_picker.dart:1>) | Widget | Reachable import | build |
| [journey_live_map.dart:1](<D:/fyp/lib/widgets/journey_live_map.dart:1>) | Widget | Reachable import | initState, startReading, checkUpdates, validResponse, verifySession, refreshData, sameRoutes, sameMarkers, updateMap, resetMapData, didUpdateWidget, didChangeAppLifecycleState, dispose, formatMeters, buildHeader, buildPlaceholder, buildMap, legendItem, buildLegend, metric, buildGuidance, build |
| [journey_preference_options.dart:1](<D:/fyp/lib/widgets/journey_preference_options.dart:1>) | Widget | Reachable import | isAc, validateCatalog, title, valueText, build |
| [live_participant_map.dart:1](<D:/fyp/lib/widgets/live_participant_map.dart:1>) | Widget | No main import path | initState, startReading, didChangeAppLifecycleState, isFresh, personKey, personLabel, loadLocations, dispose, build |
| [live_tracking_widget.dart:1](<D:/fyp/lib/widgets/live_tracking_widget.dart:1>) | Widget | Reachable import | initState, refreshUi, verifySession, errorText, finishOperation, loadStatus, enableSharing, validPosition, uploadPosition, requestStop, disableSharing, changeSharing, didChangeAppLifecycleState, dispose, buildLocationIcon, buildSwitch, buildConsentLoader, buildHeader, secondaryAction, build |
| [locationfield.dart:1](<D:/fyp/lib/widgets/locationfield.dart:1>) | Widget | Reachable import | build |
| [location_suggestions.dart:1](<D:/fyp/lib/widgets/location_suggestions.dart:1>) | Widget | Reachable import | build |
| [notification_badge.dart:1](<D:/fyp/lib/widgets/notification_badge.dart:1>) | Widget | Reachable import | initState, loadUnreadCount, build, dispose |
| [offline_map.dart:1](<D:/fyp/lib/widgets/offline_map.dart:1>) | Widget | Reachable import | drawRoutes, fitRoute, initState, loadMapStyle, onStyleLoaded, updateMarkers, moveCamera, centerOnMyLocation, didUpdateWidget, mapControlButton, dispose, build |
| [osmmap.dart:1](<D:/fyp/lib/widgets/osmmap.dart:1>) | Widget | Reachable import | build |
| [pickup_eta_widget.dart:1](<D:/fyp/lib/widgets/pickup_eta_widget.dart:1>) | Widget | Reachable import | initState, startReading, stopReading, didChangeAppLifecycleState, didUpdateWidget, dispose, verifySession, loadEta, formatTime, estimateAvailable, detailRow, buildHeader, metric, buildUnavailable, buildPassengerEstimate, buildUpcomingPickups, buildUpcomingPassenger, buildContent, build |
| [profileheadercard.dart:1](<D:/fyp/lib/widgets/profileheadercard.dart:1>) | Widget | Reachable import | initState, getInitials, loadProfilePhoto, _showMessage, _showPhotoOptions, _pickAndUploadPhoto, _buildInitials, _buildProfileAvatar, dispose, build |
| [profilemenutile.dart:1](<D:/fyp/lib/widgets/profilemenutile.dart:1>) | Widget | Reachable import | build |
| [rating_sheet.dart:1](<D:/fyp/lib/widgets/rating_sheet.dart:1>) | Widget | Reachable import | initState, verifySession, clearPrivateData, loadRatingStatus, applyRatingStatus, handleError, selectRating, toggleFeedback, submitRating, recoverRatingStatus, buildStars, buildFeedbackChips, buildRatingForm, buildSavedRating, buildError, closeSheet, buildButtons, build, dispose |
| [recovery_code_dialog.dart:1](<D:/fyp/lib/widgets/recovery_code_dialog.dart:1>) | Widget | Reachable import | generateCode, dispose, build |
| [rider_fare_breakdown_widget.dart:1](<D:/fyp/lib/widgets/rider_fare_breakdown_widget.dart:1>) | Widget | Reachable import | validNumber, money, distance, label, detailRow, buildUnavailableFare, buildCompactFare, buildPriceProtection, buildDetailedFare, build |
| [routemap.dart:1](<D:/fyp/lib/widgets/routemap.dart:1>) | Widget | Reachable import | build |
| [stopoversheet.dart:1](<D:/fyp/lib/widgets/stopoversheet.dart:1>) | Widget | Reachable import | initState, dispose, choosePoint, openFullMap, searchPlaces, closeSearch, selectSearchResult, saveStopover, build |
| [text_field.dart:1](<D:/fyp/lib/widgets/text_field.dart:1>) | Widget | Reachable import | build |
| [topbar.dart:1](<D:/fyp/lib/widgets/topbar.dart:1>) | Widget | Reachable import | build |

## Configuration, platform and tests inventory

| File | Purpose/status |
| --- | --- |
| [analysis_options.yaml:1](<D:/fyp/analysis_options.yaml:1>) | Inspected configuration; unchanged |
| [build.gradle.kts:1](<D:/fyp/android/app/build.gradle.kts:1>) | Inspected configuration; unchanged |
| [AndroidManifest.xml:1](<D:/fyp/android/app/src/debug/AndroidManifest.xml:1>) | Inspected configuration; unchanged |
| [AndroidManifest.xml:1](<D:/fyp/android/app/src/main/AndroidManifest.xml:1>) | Inspected configuration; unchanged |
| [AndroidManifest.xml:1](<D:/fyp/android/app/src/profile/AndroidManifest.xml:1>) | Inspected configuration; unchanged |
| [build.gradle.kts:1](<D:/fyp/android/build.gradle.kts:1>) | Inspected configuration; unchanged |
| [settings.gradle.kts:1](<D:/fyp/android/settings.gradle.kts:1>) | Inspected configuration; unchanged |
| [pubspec.lock:1](<D:/fyp/pubspec.lock:1>) | Inspected configuration; unchanged |
| [pubspec.yaml:1](<D:/fyp/pubspec.yaml:1>) | Inspected configuration; unchanged |
| [driver_waypoint_actions_test.dart:1](<D:/fyp/test/driver_waypoint_actions_test.dart:1>) | Existing test source; current aggregate 47 pass / 1 fail |
| [journey_refresh_gps_test.dart:1](<D:/fyp/test/journey_refresh_gps_test.dart:1>) | Existing test source; current aggregate 47 pass / 1 fail |
| [session_database_unavailable_test.dart:1](<D:/fyp/test/session_database_unavailable_test.dart:1>) | Existing test source; current aggregate 47 pass / 1 fail |
| [signalr_session_api_test.dart:1](<D:/fyp/test/signalr_session_api_test.dart:1>) | Existing test source; current aggregate 47 pass / 1 fail |
| [widget_test.dart:1](<D:/fyp/test/widget_test.dart:1>) | Existing test source; current aggregate 47 pass / 1 fail |
| [index.html:1](<D:/fyp/web/index.html:1>) | Inspected configuration; unchanged |

## Missing UI and remaining verification

No group CRUD/membership/invitation/route/schedule pages or Flutter group service; no journey SOS/issues/share management UI or safety service; no device session manager/logout-all page; no driver ride-edit or trip-plan-edit form; no emergency-call action. SafetySecurityScreen handles account security and contacts, not live journey safety. Several safety/home menu callbacks explicitly show “will be connected later.” New inbox, notification, rating and saved-place source should be accepted with isolated API/device tests before adding another module.
