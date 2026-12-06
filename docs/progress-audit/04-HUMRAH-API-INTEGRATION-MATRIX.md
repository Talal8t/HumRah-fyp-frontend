# HumRah — API integration matrix

Audit date: 6 December 2026 (Asia/Karachi). Source inspection and current diagnostics are distinguished from historical test records. Audit only: no implementation fixes.

## Counting and evidence rules

138 controller route-template operations across 27 controllers (137 /api operations and one /journey-share HTML viewer). The vehicle operation regex expands to four concrete actions; the expanded total is 141. SignalR /hubs/humrah and static map assets are separate, not counted as REST operations. 106/138 operations have Flutter HTTP wrappers; 103/138 (74.64%) have a screen/widget call path. Three wrappers have no active caller and 32 operations have no Flutter HTTP caller. Source integration is not end-to-end verification.

Source traversal resolves service helpers, constants, Uri builders and generic lifecycle actions. Windows path resolution is case-insensitive. RideNavigationService is called through JourneyMapDataService.loadDriverNavigation → JourneyLiveMap; it is not limited to the old driver_navigation_widget. Tiles are consumed by MapLibre resource URLs; Auth refresh is consumed by SessionService/ProtectedApiService. “IMPLEMENTED” means a source call path, not COMPLETE AND VERIFIED. Zero full authenticated E2E API operations were verified in this audit. A complete contract catalog is included below; dynamic/anonymous responses are explicitly identified rather than assigned invented DTO fields.

## Matrix: all 138 operations

| Method | Endpoint | Backend Controller | Flutter Service | Flutter Screen | Request Compatibility | Response Compatibility | Runtime Evidence | Status | Remaining Work |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| POST | `/api/Auth/signup` | [AuthController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:39>) Signup | [auth_service.dart:147](<D:/fyp/lib/services/auth_service.dart:147>) signup | [profilesetup.dart:258](<D:/fyp/lib/Screens/Common/profilesetup.dart:258>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/Auth/me` | [AuthController.cs:107](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:107>) GetCurrentUser | [notifications_screen.dart:102](<D:/fyp/lib/Screens/Common/notifications_screen.dart:102>) isDriverOfRide; [session_service.dart:194](<D:/fyp/lib/services/session_service.dart:194>) checkSession; [session_service.dart:275](<D:/fyp/lib/services/session_service.dart:275>) renewSession | [notifications_screen.dart:102](<D:/fyp/lib/Screens/Common/notifications_screen.dart:102>); [splash.dart:39](<D:/fyp/lib/Screens/Common/splash.dart:39>); [recovery_code_dialog.dart:51](<D:/fyp/lib/widgets/recovery_code_dialog.dart:51>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/Auth/login` | [AuthController.cs:121](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:121>) Login | [auth_service.dart:48](<D:/fyp/lib/services/auth_service.dart:48>) login | [loginscreen.dart:129](<D:/fyp/lib/Screens/Common/loginscreen.dart:129>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/auth/refresh` | [AuthSessionsController.cs:11](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:11>) Refresh | [session_service.dart:293](<D:/fyp/lib/services/session_service.dart:293>) renewSession | [protected_api_service.dart:1](<D:/fyp/lib/services/protected_api_service.dart:1>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/auth/sessions` | [AuthSessionsController.cs:13](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:13>) List | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/auth/logout` | [AuthSessionsController.cs:14](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:14>) Logout | [session_service.dart:158](<D:/fyp/lib/services/session_service.dart:158>) logout | [drawer.dart:103](<D:/fyp/lib/widgets/drawer.dart:103>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/auth/logout-all` | [AuthSessionsController.cs:19](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:19>) LogoutAll | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| DELETE | `/api/auth/sessions/{sessionId:guid}` | [AuthSessionsController.cs:20](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:20>) Revoke | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/auth/recovery-code` | [AuthSessionsController.cs:21](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:21>) Generate | [auth_service.dart:277](<D:/fyp/lib/services/auth_service.dart:277>) generateRecoveryCode | [recovery_code_dialog.dart:51](<D:/fyp/lib/widgets/recovery_code_dialog.dart:51>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/auth/recovery/reset` | [AuthSessionsController.cs:23](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:23>) Reset | [auth_service.dart:111](<D:/fyp/lib/services/auth_service.dart:111>) resetPassword | [forgot_password_screen.dart:59](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:59>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/bookings/requests/{requestId:int}/accept` | [BookingController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:39>) AcceptRequest | [booking_service.dart:22](<D:/fyp/lib/services/booking_service.dart:22>) acceptRequest | [driverriderequestdetails.dart:201](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:201>); [riderinvitationdetails.dart:607](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:607>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/bookings` | [BookingController.cs:64](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:64>) GetMyBookings | [booking_service.dart:59](<D:/fyp/lib/services/booking_service.dart:59>) getRideBookings; [rider_activity_service.dart:74](<D:/fyp/lib/services/rider_activity_service.dart:74>) getMyBookings | [driverbookings.dart:67](<D:/fyp/lib/Screens/Driver/driverbookings.dart:67>); [riderfindingride.dart:463](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:463>); [riderinvitationdetails.dart:429](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:429>); [ridermytrips.dart:851](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:851>); [riderrequeststatus.dart:321](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:321>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/bookings/{bookingId:int}` | [BookingController.cs:82](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:82>) GetBooking | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| PATCH | `/api/bookings/{bookingId:int}/cancel` | [BookingController.cs:103](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:103>) CancelBooking | [booking_service.dart:78](<D:/fyp/lib/services/booking_service.dart:78>) cancelBooking; [rider_activity_service.dart:147](<D:/fyp/lib/services/rider_activity_service.dart:147>) cancelBooking | [driverbookings.dart:158](<D:/fyp/lib/Screens/Driver/driverbookings.dart:158>); [ridermytrips.dart:661](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:661>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver/documents` | [DriverDocumentsController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:27>) GetMyDocuments | [driver_document_service.dart:13](<D:/fyp/lib/services/driver_document_service.dart:13>) getMyDocuments | [driver_documents_screen.dart:73](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:73>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver/documents/{documentId:int}` | [DriverDocumentsController.cs:46](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:46>) GetDocumentById | [driver_document_service.dart:42](<D:/fyp/lib/services/driver_document_service.dart:42>) getDocumentById | [driver_document_photo_screen.dart:406](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:406>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver/documents/{documentId:int}/file` | [DriverDocumentsController.cs:77](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:77>) GetDocumentFile | [driver_document_service.dart:66](<D:/fyp/lib/services/driver_document_service.dart:66>) getDocumentFile | [driver_document_photo_screen.dart:415](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:415>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver/rides/{rideId:int}/finances` | [DriverFinancialSummaryController.cs:34](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverFinancialSummaryController.cs:34>) GetFinances | [driver_ride_service.dart:278](<D:/fyp/lib/services/driver_ride_service.dart:278>) getFinancialSummary | [driverjourney.dart:813](<D:/fyp/lib/Screens/Driver/driverjourney.dart:813>); [driverridedetails.dart:131](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:131>); [driverridereview.dart:584](<D:/fyp/lib/Screens/Driver/driverridereview.dart:584>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver/rides/estimate` | [DriverRideController.cs:41](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:41>) EstimateCost | [driver_ride_service.dart:110](<D:/fyp/lib/services/driver_ride_service.dart:110>) estimateJourneyCost; [driver_ride_service.dart:157](<D:/fyp/lib/services/driver_ride_service.dart:157>) estimateJourneyCostDetails | [driverridereview.dart:279](<D:/fyp/lib/Screens/Driver/driverridereview.dart:279>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/driver/rides` | [DriverRideController.cs:86](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:86>) PublishRide | [driver_ride_service.dart:28](<D:/fyp/lib/services/driver_ride_service.dart:28>) publishRide | [driverridereview.dart:351](<D:/fyp/lib/Screens/Driver/driverridereview.dart:351>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver/rides` | [DriverRideController.cs:114](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:114>) GetMyRides | [driver_ride_service.dart:213](<D:/fyp/lib/services/driver_ride_service.dart:213>) getMyRides | [drivermyrides.dart:70](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:70>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver/rides/{rideId:int}` | [DriverRideController.cs:131](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:131>) GetRideById | [notifications_screen.dart:120](<D:/fyp/lib/Screens/Common/notifications_screen.dart:120>) isDriverOfRide; [driver_ride_service.dart:234](<D:/fyp/lib/services/driver_ride_service.dart:234>) getRideById | [notifications_screen.dart:120](<D:/fyp/lib/Screens/Common/notifications_screen.dart:120>); [driverliveresponses.dart:378](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:378>); [driverridedetails.dart:122](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:122>); [driverridereview.dart:499](<D:/fyp/lib/Screens/Driver/driverridereview.dart:499>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/driver/rides/{rideId:int}` | [DriverRideController.cs:160](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:160>) UpdateRide | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| PATCH | `/api/driver/rides/{rideId:int}/cancel` | [DriverRideController.cs:192](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:192>) CancelRide | [driver_ride_service.dart:345](<D:/fyp/lib/services/driver_ride_service.dart:345>) cancelRide | [driverridedetails.dart:382](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:382>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver/vehicles` | [DriverVehiclesController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:28>) GetMyVehicles | [driver_vehicle_service.dart:15](<D:/fyp/lib/services/driver_vehicle_service.dart:15>) getMyVehicles | [drivervehicleseats.dart:196](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:196>); [my_vehicles_screen.dart:54](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:54>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver/vehicles/{vehicleId:int}` | [DriverVehiclesController.cs:50](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:50>) GetVehicleById | [driver_vehicle_service.dart:41](<D:/fyp/lib/services/driver_vehicle_service.dart:41>) getVehicleById | [vehicle_details_screen.dart:106](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:106>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/driver/vehicles/{vehicleId:int}` | [DriverVehiclesController.cs:84](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:84>) UpdateVehicle | [driver_vehicle_service.dart:85](<D:/fyp/lib/services/driver_vehicle_service.dart:85>) updateVehicle | [add_edit_vehicle_screen.dart:288](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:288>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/driver/vehicles` | [DriverVehiclesController.cs:145](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:145>) Register | [driver_vehicle_service.dart:68](<D:/fyp/lib/services/driver_vehicle_service.dart:68>) registerVehicle | [add_edit_vehicle_screen.dart:291](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:291>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/driver/vehicles/{vehicleId:int}/{operation:regex(^(deactivate\|reactivate\|remove\|reverify)$)}` | [DriverVehiclesController.cs:171](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:171>) ChangeState | [driver_vehicle_service.dart:134](<D:/fyp/lib/services/driver_vehicle_service.dart:134>) changeVehicleState | [vehicle_details_screen.dart:242](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:242>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver/vehicles/{vehicleId:int}/documents` | [DriverVehiclesController.cs:199](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:199>) Documents | [driver_document_service.dart:82](<D:/fyp/lib/services/driver_document_service.dart:82>) getVehicleDocuments | [vehicle_documents_screen.dart:94](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:94>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/driver/vehicles/{vehicleId:int}/documents` | [DriverVehiclesController.cs:220](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:220>) UploadDocument | [driver_document_service.dart:115](<D:/fyp/lib/services/driver_document_service.dart:115>) uploadVehicleDocument | [vehicle_documents_screen.dart:213](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:213>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/driver-verification/submit` | [DriverVerificationController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs:26>) Submit | [driver_verification_service.dart:40](<D:/fyp/lib/services/driver_verification_service.dart:40>) submitVerification | [driververification.dart:190](<D:/fyp/lib/Screens/Driver/driververification.dart:190>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/driver-verification/status` | [DriverVerificationController.cs:71](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs:71>) GetStatus | [driver_verification_service.dart:15](<D:/fyp/lib/services/driver_verification_service.dart:15>) getStatus | [driververification.dart:102](<D:/fyp/lib/Screens/Driver/driververification.dart:102>); [driver_verification_status_screen.dart:84](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:84>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/groups` | [GroupsController.cs:21](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:21>) Create | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/api/groups` | [GroupsController.cs:25](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:25>) Mine | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/api/groups/{groupId:int}` | [GroupsController.cs:29](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:29>) Get | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| PUT | `/api/groups/{groupId:int}` | [GroupsController.cs:33](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:33>) Update | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/groups/{groupId:int}/leave` | [GroupsController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:37>) Leave | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| DELETE | `/api/groups/{groupId:int}/members/{memberUserId:int}` | [GroupsController.cs:41](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:41>) Remove | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/groups/{groupId:int}/deactivate` | [GroupsController.cs:46](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:46>) Deactivate | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/groups/{groupId:int}/invitations` | [GroupsController.cs:50](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:50>) Invite | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/api/groups/invitations` | [GroupsController.cs:54](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:54>) Invitations | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/groups/invitations/{invitationId:int}/accept` | [GroupsController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:58>) Accept | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/groups/invitations/{invitationId:int}/reject` | [GroupsController.cs:62](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:62>) Reject | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/groups/{groupId:int}/routes` | [GroupsController.cs:66](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:66>) CreateRoute | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/api/groups/{groupId:int}/routes` | [GroupsController.cs:71](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:71>) Routes | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/groups/{groupId:int}/routes/{routeId:int}/deactivate` | [GroupsController.cs:75](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:75>) DeactivateRoute | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/groups/{groupId:int}/schedules` | [GroupsController.cs:80](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:80>) CreateSchedule | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/api/groups/{groupId:int}/schedules` | [GroupsController.cs:85](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:85>) Schedules | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/groups/{groupId:int}/schedules/{scheduleId:int}/deactivate` | [GroupsController.cs:89](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:89>) DeactivateSchedule | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/api/groups/{groupId:int}/schedules/{scheduleId:int}/occurrences` | [GroupsController.cs:94](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:94>) Occurrences | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/safety/rides/{rideId:int}/shares` | [JourneySharingController.cs:10](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:10>) Create | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/api/safety/shares` | [JourneySharingController.cs:17](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:17>) List | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| DELETE | `/api/safety/shares/{shareId:int}` | [JourneySharingController.cs:24](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:24>) Revoke | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/safety/shared-journeys/read` | [JourneySharingController.cs:30](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:30>) Read | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/journey-share` | [JourneySharingController.cs:33](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:33>) Viewer | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/api/locations/search` | [LocationsController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs:28>) Search | [location_service.dart:17](<D:/fyp/lib/services/location_service.dart:17>) searchLocations | [saved_location_form.dart:299](<D:/fyp/lib/Screens/Common/saved_location_form.dart:299>); [saved_route_form.dart:491](<D:/fyp/lib/Screens/Common/saved_route_form.dart:491>); [driverhome.dart:411](<D:/fyp/lib/Screens/Driver/driverhome.dart:411>); [riderhome.dart:441](<D:/fyp/lib/Screens/Rider/riderhome.dart:441>); [stopoversheet.dart:169](<D:/fyp/lib/widgets/stopoversheet.dart:169>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/locations/reverse` | [LocationsController.cs:69](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs:69>) ReverseGeocode | [location_service.dart:64](<D:/fyp/lib/services/location_service.dart:64>) reverseGeocode | [driverhome.dart:782](<D:/fyp/lib/Screens/Driver/driverhome.dart:782>); [driverroutestopover.dart:726](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:726>); [riderhome.dart:599](<D:/fyp/lib/Screens/Rider/riderhome.dart:599>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/notifications` | [NotificationController.cs:22](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:22>) Get | [notification_service.dart:11](<D:/fyp/lib/services/notification_service.dart:11>) getNotifications | [notifications_screen.dart:369](<D:/fyp/lib/Screens/Common/notifications_screen.dart:369>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/notifications/unread-count` | [NotificationController.cs:30](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:30>) GetUnreadCount | [notification_service.dart:45](<D:/fyp/lib/services/notification_service.dart:45>) getUnreadCount | [notification_badge.dart:98](<D:/fyp/lib/widgets/notification_badge.dart:98>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/notifications/{id:int}` | [NotificationController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:39>) GetById | [notification_service.dart:65](<D:/fyp/lib/services/notification_service.dart:65>) getNotificationById | [notifications_screen.dart:557](<D:/fyp/lib/Screens/Common/notifications_screen.dart:557>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PATCH | `/api/notifications/{id:int}/acknowledge` | [NotificationController.cs:46](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:46>) Acknowledge | [notification_service.dart:87](<D:/fyp/lib/services/notification_service.dart:87>) acknowledgeNotification | [notifications_screen.dart:473](<D:/fyp/lib/Screens/Common/notifications_screen.dart:473>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PATCH | `/api/notifications/{id:int}/read` | [NotificationController.cs:57](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:57>) MarkRead | [notification_service.dart:101](<D:/fyp/lib/services/notification_service.dart:101>) markAsRead | [notifications_screen.dart:543](<D:/fyp/lib/Screens/Common/notifications_screen.dart:543>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PATCH | `/api/notifications/read-all` | [NotificationController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:67>) MarkAllRead | [notification_service.dart:115](<D:/fyp/lib/services/notification_service.dart:115>) markAllAsRead | [notifications_screen.dart:539](<D:/fyp/lib/Screens/Common/notifications_screen.dart:539>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rides/{rideId:int}/tracking/pickup-eta/refresh` | [PickupEtaController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:26>) Refresh | [pickup_eta_service.dart:20](<D:/fyp/lib/services/pickup_eta_service.dart:20>) refreshEta | [pickup_eta_widget.dart:343](<D:/fyp/lib/widgets/pickup_eta_widget.dart:343>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/rides/{rideId:int}/tracking/pickup-eta` | [PickupEtaController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:39>) Get | [pickup_eta_service.dart:12](<D:/fyp/lib/services/pickup_eta_service.dart:12>) getEta | [pickup_eta_widget.dart:315](<D:/fyp/lib/widgets/pickup_eta_widget.dart:315>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rides/{rideId:int}/tracking/driver-stops/{stopId:int}/complete` | [PickupEtaController.cs:50](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:50>) CompleteDriverStop | [pickup_eta_service.dart:33](<D:/fyp/lib/services/pickup_eta_service.dart:33>) completeDriverStop | None | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | PARTIALLY INTEGRATED (wrapper only) | Keep compatibility; do not add active manual stop action |
| GET | `/api/profile/rider/activity` | [ProfileActivityController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileActivityController.cs:27>) GetRiderActivity | [profile_activity_service.dart:52](<D:/fyp/lib/services/profile_activity_service.dart:52>) getRiderActivity | [driver_activity_ratings_screen.dart:72](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:72>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/profile/driver/activity` | [ProfileActivityController.cs:57](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileActivityController.cs:57>) GetDriverActivity | [profile_activity_service.dart:12](<D:/fyp/lib/services/profile_activity_service.dart:12>) getDriverActivity | [driver_activity_ratings_screen.dart:73](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:73>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/Profile/me` | [ProfileController.cs:21](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:21>) GetMyProfile | [profile_service.dart:17](<D:/fyp/lib/services/profile_service.dart:17>) getMyProfile; [rider_activity_service.dart:15](<D:/fyp/lib/services/rider_activity_service.dart:15>) getUserId | [account_verification_screen.dart:77](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:77>); [contact_information_screen.dart:120](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:120>); [profilescreen.dart:105](<D:/fyp/lib/Screens/Common/profilescreen.dart:105>); [safety_security_screen.dart:99](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:99>); [driverhome.dart:524](<D:/fyp/lib/Screens/Driver/driverhome.dart:524>); [driver_verification_status_screen.dart:89](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:89>); [riderhome.dart:323](<D:/fyp/lib/Screens/Rider/riderhome.dart:323>); [riderfindingride.dart:440](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:440>); [riderinvitationdetails.dart:383](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:383>); [ridermytrips.dart:829](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:829>); [riderrequeststatus.dart:299](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:299>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/Profile/mode` | [ProfileController.cs:42](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:42>) GetMode | [mode_service.dart:15](<D:/fyp/lib/services/mode_service.dart:15>) getMode; [profile_service.dart:584](<D:/fyp/lib/services/profile_service.dart:584>) getMode | [loginscreen.dart:57](<D:/fyp/lib/Screens/Common/loginscreen.dart:57>); [mode_loading_screen.dart:64](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:64>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/Profile/mode` | [ProfileController.cs:51](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:51>) UpdateMode | [mode_service.dart:52](<D:/fyp/lib/services/mode_service.dart:52>) updateMode; [profile_service.dart:554](<D:/fyp/lib/services/profile_service.dart:554>) changeMode | [choosemode.dart:69](<D:/fyp/lib/Screens/Common/choosemode.dart:69>); [driverhome.dart:114](<D:/fyp/lib/Screens/Driver/driverhome.dart:114>); [riderhome.dart:80](<D:/fyp/lib/Screens/Rider/riderhome.dart:80>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/Profile/personal` | [ProfileController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:67>) UpdatePersonalInfo | [profile_service.dart:60](<D:/fyp/lib/services/profile_service.dart:60>) updatePersonalInfo | [edit_personal_information_screen.dart:186](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:186>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/Profile/emergency-contacts` | [ProfileController.cs:93](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:93>) GetEmergencyContacts | [profile_service.dart:85](<D:/fyp/lib/services/profile_service.dart:85>) getEmergencyContacts | [contact_information_screen.dart:125](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:125>); [emergency_contacts_screen.dart:61](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:61>); [safety_security_screen.dart:104](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:104>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/Profile/emergency-contacts` | [ProfileController.cs:107](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:107>) AddEmergencyContact | [profile_service.dart:311](<D:/fyp/lib/services/profile_service.dart:311>) addEmergencyContact | [add_edit_emergency_contact_screen.dart:191](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:191>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/Profile/emergency-contacts/{contactId:int}` | [ProfileController.cs:144](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:144>) UpdateEmergencyContact | [profile_service.dart:337](<D:/fyp/lib/services/profile_service.dart:337>) updateEmergencyContact | [add_edit_emergency_contact_screen.dart:183](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:183>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| DELETE | `/api/Profile/emergency-contacts/{contactId:int}` | [ProfileController.cs:158](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:158>) DeleteEmergencyContact | [profile_service.dart:204](<D:/fyp/lib/services/profile_service.dart:204>) deleteEmergencyContact | [emergency_contacts_screen.dart:251](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:251>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PATCH | `/api/Profile/emergency-contacts/{contactId:int}/primary` | [ProfileController.cs:171](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:171>) SetPrimaryEmergencyContact | [profile_service.dart:225](<D:/fyp/lib/services/profile_service.dart:225>) setPrimaryEmergencyContact | [emergency_contacts_screen.dart:168](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:168>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/Profile/email` | [ProfileController.cs:208](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:208>) UpdateEmail | [profile_service.dart:111](<D:/fyp/lib/services/profile_service.dart:111>) saveEmail | [change_email_screen.dart:109](<D:/fyp/lib/Screens/Common/change_email_screen.dart:109>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/Profile/phone` | [ProfileController.cs:259](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:259>) UpdatePhoneNumber | [profile_service.dart:162](<D:/fyp/lib/services/profile_service.dart:162>) savePhoneNumber | [add_change_phone_screen.dart:139](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:139>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/Profile/email` | [ProfileController.cs:305](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:305>) AddEmail | [profile_service.dart:112](<D:/fyp/lib/services/profile_service.dart:112>) saveEmail | [change_email_screen.dart:109](<D:/fyp/lib/Screens/Common/change_email_screen.dart:109>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/Profile/phone` | [ProfileController.cs:343](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:343>) AddPhone | [profile_service.dart:163](<D:/fyp/lib/services/profile_service.dart:163>) savePhoneNumber | [add_change_phone_screen.dart:139](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:139>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/Profile/password` | [ProfileController.cs:384](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:384>) ChangePassword | [profile_service.dart:359](<D:/fyp/lib/services/profile_service.dart:359>) changePassword | [change_password_screen.dart:148](<D:/fyp/lib/Screens/Common/change_password_screen.dart:148>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/Profile/photo` | [ProfileController.cs:431](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:431>) UploadProfilePhoto | [profile_service.dart:442](<D:/fyp/lib/services/profile_service.dart:442>) uploadProfilePhoto | [profileheadercard.dart:298](<D:/fyp/lib/widgets/profileheadercard.dart:298>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/Profile/photo` | [ProfileController.cs:474](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:474>) GetProfilePhoto | [profile_service.dart:414](<D:/fyp/lib/services/profile_service.dart:414>) getProfilePhoto | [driverhome.dart:614](<D:/fyp/lib/Screens/Driver/driverhome.dart:614>); [riderhome.dart:359](<D:/fyp/lib/Screens/Rider/riderhome.dart:359>); [profileheadercard.dart:99](<D:/fyp/lib/widgets/profileheadercard.dart:99>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/Profile/rider/preferences` | [ProfileController.cs:494](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:494>) GetRiderPreferences | [rider_trip_plan_service.dart:79](<D:/fyp/lib/services/rider_trip_plan_service.dart:79>) getRiderPreferences | [riderinvitationdetails.dart:416](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:416>); [ridermatchingrides.dart:141](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:141>); [ridertripplan.dart:318](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:318>); [rider_preferences_screen.dart:50](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:50>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/Profile/rider/preferences` | [ProfileController.cs:508](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:508>) SaveRiderPreferences | [rider_trip_plan_service.dart:142](<D:/fyp/lib/services/rider_trip_plan_service.dart:142>) saveRiderPreferences | [rider_preferences_screen.dart:107](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:107>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/Profile/driver/preferences` | [ProfileController.cs:538](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:538>) GetDriverPreferences | [profile_service.dart:485](<D:/fyp/lib/services/profile_service.dart:485>) getDriverPreferences | [driving_preferences_screen.dart:76](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:76>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/Profile/driver/preferences` | [ProfileController.cs:552](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:552>) SaveDriverPreferences | [profile_service.dart:516](<D:/fyp/lib/services/profile_service.dart:516>) saveDriverPreferences | [edit_driving_preferences_screen.dart:167](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:167>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/Profile/driver/journey-preferences` | [ProfileController.cs:581](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:581>) GetDriverJourneyPreferences | [profile_service.dart:605](<D:/fyp/lib/services/profile_service.dart:605>) getDriverJourneyPreferences | [driverdeparturepreferences.dart:188](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:188>); [driverliveresponses.dart:466](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:466>); [drivermatchingriders.dart:78](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:78>); [driverriderequestdetails.dart:285](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:285>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/rides/{rideId:int}/lifecycle` | [RideLifecycleController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:28>) GetState | [ride_lifecycle_service.dart:16](<D:/fyp/lib/services/ride_lifecycle_service.dart:16>) getRideState | [driverjourney.dart:787](<D:/fyp/lib/Screens/Driver/driverjourney.dart:787>); [driverridereview.dart:510](<D:/fyp/lib/Screens/Driver/driverridereview.dart:510>); [riderjourney.dart:674](<D:/fyp/lib/Screens/Rider/riderjourney.dart:674>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rides/{rideId:int}/lifecycle/start` | [RideLifecycleController.cs:33](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:33>) Start | [ride_lifecycle_service.dart:37](<D:/fyp/lib/services/ride_lifecycle_service.dart:37>) startRide | [driverjourney.dart:1006](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1006>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rides/{rideId:int}/lifecycle/complete` | [RideLifecycleController.cs:38](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:38>) Complete | [ride_lifecycle_service.dart:83](<D:/fyp/lib/services/ride_lifecycle_service.dart:83>) completeRide | [driverjourney.dart:1960](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1960>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/arrive` | [RideLifecycleController.cs:43](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:43>) Arrive | [ride_lifecycle_service.dart:45](<D:/fyp/lib/services/ride_lifecycle_service.dart:45>) arriveAtPickup | [driverjourney.dart:972](<D:/fyp/lib/Screens/Driver/driverjourney.dart:972>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/pickup` | [RideLifecycleController.cs:48](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:48>) Pickup | [ride_lifecycle_service.dart:53](<D:/fyp/lib/services/ride_lifecycle_service.dart:53>) pickupPassenger | [driverjourney.dart:981](<D:/fyp/lib/Screens/Driver/driverjourney.dart:981>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/drop-off` | [RideLifecycleController.cs:53](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:53>) Dropoff | [ride_lifecycle_service.dart:64](<D:/fyp/lib/services/ride_lifecycle_service.dart:64>) dropoffPassenger | [driverjourney.dart:990](<D:/fyp/lib/Screens/Driver/driverjourney.dart:990>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/no-show` | [RideLifecycleController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:58>) NoShow | [ride_lifecycle_service.dart:75](<D:/fyp/lib/services/ride_lifecycle_service.dart:75>) markNoShow | [driverjourney.dart:1052](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1052>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/matching/rider/{tripPlanId:int}/rides` | [RideMatchingController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:35>) FindRides | [matching_service.dart:15](<D:/fyp/lib/services/matching_service.dart:15>) findMatchingRides | [riderfindingride.dart:620](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:620>); [ridermatchingrides.dart:150](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:150>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/matching/driver/{rideId:int}/riders` | [RideMatchingController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:58>) FindRiders | [driver_matching_service.dart:21](<D:/fyp/lib/services/driver_matching_service.dart:21>) findMatchingRiders | [driverliveresponses.dart:480](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:480>); [drivermatchingriders.dart:84](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:84>); [driverridereview.dart:689](<D:/fyp/lib/Screens/Driver/driverridereview.dart:689>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/messages/conversations` | [RideMessagingController.cs:25](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:25>) GetConversations | [ride_message_service.dart:37](<D:/fyp/lib/services/ride_message_service.dart:37>) getConversations | [conversations_screen.dart:237](<D:/fyp/lib/Screens/Common/conversations_screen.dart:237>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}` | [RideMessagingController.cs:36](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:36>) GetMessages | [ride_message_service.dart:87](<D:/fyp/lib/services/ride_message_service.dart:87>) getMessages | [ridechat.dart:451](<D:/fyp/lib/Screens/Common/ridechat.dart:451>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}` | [RideMessagingController.cs:47](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:47>) Send | [ride_message_service.dart:110](<D:/fyp/lib/services/ride_message_service.dart:110>) sendMessage | [ridechat.dart:564](<D:/fyp/lib/Screens/Common/ridechat.dart:564>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PATCH | `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}/read` | [RideMessagingController.cs:56](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:56>) MarkRead | [ride_message_service.dart:140](<D:/fyp/lib/services/ride_message_service.dart:140>) markMessagesAsRead | [ridechat.dart:183](<D:/fyp/lib/Screens/Common/ridechat.dart:183>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rides/{rideId:int}/tracking/navigation/process` | [RideNavigationController.cs:25](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideNavigationController.cs:25>) Process | [ride_navigation_service.dart:21](<D:/fyp/lib/services/ride_navigation_service.dart:21>) processNavigation | [driver_navigation_widget.dart:123](<D:/fyp/lib/widgets/driver_navigation_widget.dart:123>); [journey_live_map.dart:428](<D:/fyp/lib/widgets/journey_live_map.dart:428>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/rides/{rideId:int}/tracking/navigation` | [RideNavigationController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideNavigationController.cs:35>) Get | [ride_navigation_service.dart:12](<D:/fyp/lib/services/ride_navigation_service.dart:12>) getNavigation | [driver_navigation_widget.dart:119](<D:/fyp/lib/widgets/driver_navigation_widget.dart:119>); [journey_live_map.dart:428](<D:/fyp/lib/widgets/journey_live_map.dart:428>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/ratings/bookings/{bookingId:int}/mine` | [RideRatingsController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:27>) GetMyRatingStatus | [rating_service.dart:22](<D:/fyp/lib/services/rating_service.dart:22>) getMyRatingStatus | [driverjourney.dart:252](<D:/fyp/lib/Screens/Driver/driverjourney.dart:252>); [riderjourney.dart:99](<D:/fyp/lib/Screens/Rider/riderjourney.dart:99>); [rating_sheet.dart:365](<D:/fyp/lib/widgets/rating_sheet.dart:365>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/ratings/bookings/{bookingId:int}` | [RideRatingsController.cs:61](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:61>) SubmitRating | [rating_service.dart:71](<D:/fyp/lib/services/rating_service.dart:71>) submitRating | [rating_sheet.dart:313](<D:/fyp/lib/widgets/rating_sheet.dart:313>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/ride-requests` | [RideRequestController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:37>) Create | [driver_invitation_service.dart:17](<D:/fyp/lib/services/driver_invitation_service.dart:17>) sendInvitation; [matching_service.dart:42](<D:/fyp/lib/services/matching_service.dart:42>) sendRideRequest | [driverliveresponses.dart:836](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:836>); [drivermatchingriders.dart:235](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:235>); [ridermatchingrides.dart:566](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:566>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/ride-requests` | [RideRequestController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:67>) GetMyRequests | [driver_invitation_service.dart:60](<D:/fyp/lib/services/driver_invitation_service.dart:60>) getSentInvitations; [matching_service.dart:77](<D:/fyp/lib/services/matching_service.dart:77>) getOutgoingRequests; [rider_activity_service.dart:51](<D:/fyp/lib/services/rider_activity_service.dart:51>) getMyRequests; [ride_request_service.dart:15](<D:/fyp/lib/services/ride_request_service.dart:15>) getMyRequests; [ride_request_service.dart:94](<D:/fyp/lib/services/ride_request_service.dart:94>) getIncomingRequests | [driverliveresponses.dart:320](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:320>); [drivermatchingriders.dart:74](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:74>); [ridermatchingrides.dart:637](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:637>); [riderfindingride.dart:462](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:462>); [ridermytrips.dart:849](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:849>); [driverincomingrequests.dart:63](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:63>); [driverridereview.dart:594](<D:/fyp/lib/Screens/Driver/driverridereview.dart:594>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/ride-requests/{requestId:int}` | [RideRequestController.cs:118](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:118>) GetById | [ride_request_service.dart:39](<D:/fyp/lib/services/ride_request_service.dart:39>) getRequestById | [driverriderequestdetails.dart:262](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:262>); [riderinvitationdetails.dart:385](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:385>); [riderrequeststatus.dart:479](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:479>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/ride-requests/{requestId:int}/preview` | [RideRequestController.cs:139](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:139>) Preview | [ride_request_service.dart:67](<D:/fyp/lib/services/ride_request_service.dart:67>) getRequestPreview | [driverriderequestdetails.dart:273](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:273>); [riderinvitationdetails.dart:408](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:408>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PATCH | `/api/ride-requests/{requestId:int}/reject` | [RideRequestController.cs:162](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:162>) Reject | [rider_activity_service.dart:129](<D:/fyp/lib/services/rider_activity_service.dart:129>) rejectInvitation; [ride_request_service.dart:143](<D:/fyp/lib/services/ride_request_service.dart:143>) rejectRequest | [ridermytrips.dart:644](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:644>); [driverriderequestdetails.dart:397](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:397>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PATCH | `/api/ride-requests/{requestId:int}/cancel` | [RideRequestController.cs:186](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:186>) Cancel | [rider_activity_service.dart:111](<D:/fyp/lib/services/rider_activity_service.dart:111>) cancelRequest | [ridermytrips.dart:629](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:629>); [riderrequeststatus.dart:495](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:495>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rider/trip-plans` | [RiderTripPlanController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:35>) CreateTripPlan | [rider_trip_plan_service.dart:12](<D:/fyp/lib/services/rider_trip_plan_service.dart:12>) createTripPlan | [ridertripplan.dart:742](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:742>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/rider/trip-plans` | [RiderTripPlanController.cs:63](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:63>) GetMyTripPlans | [rider_activity_service.dart:37](<D:/fyp/lib/services/rider_activity_service.dart:37>) getMyTrips; [rider_trip_plan_service.dart:126](<D:/fyp/lib/services/rider_trip_plan_service.dart:126>) getMyTripPlans | [ridermytrips.dart:836](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:836>); [ridertripplan.dart:823](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:823>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/rider/trip-plans/{tripPlanId:int}` | [RiderTripPlanController.cs:80](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:80>) GetTripPlanById | [riderfindingride.dart:443](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:443>) refresh; [riderrequeststatus.dart:346](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:346>) refresh | [riderfindingride.dart:443](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:443>); [riderrequeststatus.dart:346](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:346>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/rider/trip-plans/{tripPlanId:int}` | [RiderTripPlanController.cs:109](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:109>) UpdateTripPlan | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| PATCH | `/api/rider/trip-plans/{tripPlanId:int}/cancel` | [RiderTripPlanController.cs:140](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:140>) CancelTripPlan | [rider_activity_service.dart:95](<D:/fyp/lib/services/rider_activity_service.dart:95>) cancelTrip | [ridermytrips.dart:614](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:614>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/rider/trip-plans/smoking-preference` | [RiderTripPlanController.cs:201](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:201>) GetSmokingPreference | [rider_trip_plan_service.dart:102](<D:/fyp/lib/services/rider_trip_plan_service.dart:102>) getSmokingPreferenceId | None | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | PARTIALLY INTEGRATED (wrapper only) | Confirm intentional unused wrapper before wiring |
| PUT | `/api/rides/{rideId:int}/tracking/sharing` | [RideTrackingController.cs:36](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:36>) SetSharing | [ride_tracking_service.dart:19](<D:/fyp/lib/services/ride_tracking_service.dart:19>) setSharing | [live_tracking_widget.dart:608](<D:/fyp/lib/widgets/live_tracking_widget.dart:608>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/rides/{rideId:int}/tracking/location` | [RideTrackingController.cs:59](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:59>) UpdateLocation | [ride_tracking_service.dart:42](<D:/fyp/lib/services/ride_tracking_service.dart:42>) updateLocation | [live_tracking_widget.dart:489](<D:/fyp/lib/widgets/live_tracking_widget.dart:489>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/rides/{rideId:int}/tracking` | [RideTrackingController.cs:82](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:82>) GetTracking | [ride_tracking_service.dart:67](<D:/fyp/lib/services/ride_tracking_service.dart:67>) getTracking | [live_participant_map.dart:132](<D:/fyp/lib/widgets/live_participant_map.dart:132>); [live_tracking_widget.dart:232](<D:/fyp/lib/widgets/live_tracking_widget.dart:232>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/routing/limits` | [RoutingController.cs:22](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs:22>) GetLimits | [rider_trip_plan_service.dart:58](<D:/fyp/lib/services/rider_trip_plan_service.dart:58>) getRoutingLimits; [routing_service.dart:20](<D:/fyp/lib/services/routing_service.dart:20>) getLimits | [ridertripplan.dart:248](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:248>); [driverroutestopover.dart:304](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:304>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/routing/routes` | [RoutingController.cs:38](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs:38>) GetRoutes | [routing_service.dart:101](<D:/fyp/lib/services/routing_service.dart:101>) getRoutes | [saved_routes_screen.dart:209](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:209>); [driverhome.dart:222](<D:/fyp/lib/Screens/Driver/driverhome.dart:222>); [driverroutestopover.dart:908](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:908>); [riderfindingride.dart:366](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:366>); [riderhome.dart:824](<D:/fyp/lib/Screens/Rider/riderhome.dart:824>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/safety/rides/{rideId:int}/sos` | [SafetyController.cs:11](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:11>) Sos | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| POST | `/api/safety/rides/{rideId:int}/issues` | [SafetyController.cs:13](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:13>) Report | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/api/safety/issues` | [SafetyController.cs:15](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:15>) MyIssues | No Flutter HTTP call | None | No client to compare | No client to compare | API offline; no authenticated E2E | BACKEND ONLY | Implement UI only if in scope |
| GET | `/api/profile/saved-locations` | [SavedPlacesController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:26>) Locations | [saved_places_service.dart:20](<D:/fyp/lib/services/saved_places_service.dart:20>) getSavedLocations | [saved_locations_screen.dart:147](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:147>); [saved_route_form.dart:253](<D:/fyp/lib/Screens/Common/saved_route_form.dart:253>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/profile/saved-locations/{id:int}` | [SavedPlacesController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:28>) Location | [saved_places_service.dart:30](<D:/fyp/lib/services/saved_places_service.dart:30>) getSavedLocation | None | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | PARTIALLY INTEGRATED (wrapper only) | Confirm intentional unused wrapper before wiring |
| POST | `/api/profile/saved-locations` | [SavedPlacesController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:35>) CreateLocation | [saved_places_service.dart:42](<D:/fyp/lib/services/saved_places_service.dart:42>) createSavedLocation | [saved_location_form.dart:455](<D:/fyp/lib/Screens/Common/saved_location_form.dart:455>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/profile/saved-locations/{id:int}` | [SavedPlacesController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:37>) UpdateLocation | [saved_places_service.dart:65](<D:/fyp/lib/services/saved_places_service.dart:65>) updateSavedLocation | [saved_location_form.dart:446](<D:/fyp/lib/Screens/Common/saved_location_form.dart:446>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| DELETE | `/api/profile/saved-locations/{id:int}` | [SavedPlacesController.cs:49](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:49>) DeleteLocation | [saved_places_service.dart:90](<D:/fyp/lib/services/saved_places_service.dart:90>) deleteSavedLocation | [saved_locations_screen.dart:346](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:346>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/profile/saved-routes` | [SavedPlacesController.cs:53](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:53>) Routes | [saved_places_service.dart:105](<D:/fyp/lib/services/saved_places_service.dart:105>) getSavedRoutes | [saved_routes_screen.dart:397](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:397>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/profile/saved-routes/{id:int}` | [SavedPlacesController.cs:56](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:56>) RouteById | [saved_places_service.dart:115](<D:/fyp/lib/services/saved_places_service.dart:115>) getSavedRoute | [saved_routes_screen.dart:150](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:150>); [saved_route_form.dart:246](<D:/fyp/lib/Screens/Common/saved_route_form.dart:246>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| POST | `/api/profile/saved-routes` | [SavedPlacesController.cs:63](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:63>) CreateRoute | [saved_places_service.dart:127](<D:/fyp/lib/services/saved_places_service.dart:127>) createSavedRoute | [saved_route_form.dart:713](<D:/fyp/lib/Screens/Common/saved_route_form.dart:713>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| PUT | `/api/profile/saved-routes/{id:int}` | [SavedPlacesController.cs:65](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:65>) UpdateRoute | [saved_places_service.dart:157](<D:/fyp/lib/services/saved_places_service.dart:157>) updateSavedRoute | [saved_route_form.dart:692](<D:/fyp/lib/Screens/Common/saved_route_form.dart:692>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| DELETE | `/api/profile/saved-routes/{id:int}` | [SavedPlacesController.cs:78](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:78>) DeleteRoute | [saved_places_service.dart:190](<D:/fyp/lib/services/saved_places_service.dart:190>) deleteSavedRoute | [saved_routes_screen.dart:596](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:596>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |
| GET | `/api/tiles/{zoom:int}/{x:int}/{y:int}.pbf` | [TilesController.cs:19](<D:/fyp_Humrah/fyp_Humrah/Controllers/TilesController.cs:19>) GetTile | [offline_map.dart:1](<D:/fyp/lib/widgets/offline_map.dart:1>) localStyle | [offline_map.dart:1](<D:/fyp/lib/widgets/offline_map.dart:1>) | Source route/payload path exists; constraints below | Parser/JSON path exists; runtime NOT TESTED | API offline; no authenticated E2E | IMPLEMENTED | Isolated runtime/ownership/error checks |

## Module coverage

| Controller | Total | Screen/widget call path | Wrapper only | No Flutter HTTP caller |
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

## Uncalled wrappers and uncovered APIs

| HTTP | Route | Reason/next step |
| --- | --- | --- |
| GET | /api/auth/sessions | No active Flutter call path; inspect corresponding future module |
| POST | /api/auth/logout-all | No active Flutter call path; inspect corresponding future module |
| DELETE | /api/auth/sessions/{sessionId:guid} | No active Flutter call path; inspect corresponding future module |
| GET | /api/bookings/{bookingId:int} | No active Flutter call path; inspect corresponding future module |
| PUT | /api/driver/rides/{rideId:int} | No active Flutter call path; inspect corresponding future module |
| POST | /api/groups | No active Flutter call path; inspect corresponding future module |
| GET | /api/groups | No active Flutter call path; inspect corresponding future module |
| GET | /api/groups/{groupId:int} | No active Flutter call path; inspect corresponding future module |
| PUT | /api/groups/{groupId:int} | No active Flutter call path; inspect corresponding future module |
| POST | /api/groups/{groupId:int}/leave | No active Flutter call path; inspect corresponding future module |
| DELETE | /api/groups/{groupId:int}/members/{memberUserId:int} | No active Flutter call path; inspect corresponding future module |
| POST | /api/groups/{groupId:int}/deactivate | No active Flutter call path; inspect corresponding future module |
| POST | /api/groups/{groupId:int}/invitations | No active Flutter call path; inspect corresponding future module |
| GET | /api/groups/invitations | No active Flutter call path; inspect corresponding future module |
| POST | /api/groups/invitations/{invitationId:int}/accept | No active Flutter call path; inspect corresponding future module |
| POST | /api/groups/invitations/{invitationId:int}/reject | No active Flutter call path; inspect corresponding future module |
| POST | /api/groups/{groupId:int}/routes | No active Flutter call path; inspect corresponding future module |
| GET | /api/groups/{groupId:int}/routes | No active Flutter call path; inspect corresponding future module |
| POST | /api/groups/{groupId:int}/routes/{routeId:int}/deactivate | No active Flutter call path; inspect corresponding future module |
| POST | /api/groups/{groupId:int}/schedules | No active Flutter call path; inspect corresponding future module |
| GET | /api/groups/{groupId:int}/schedules | No active Flutter call path; inspect corresponding future module |
| POST | /api/groups/{groupId:int}/schedules/{scheduleId:int}/deactivate | No active Flutter call path; inspect corresponding future module |
| GET | /api/groups/{groupId:int}/schedules/{scheduleId:int}/occurrences | No active Flutter call path; inspect corresponding future module |
| POST | /api/safety/rides/{rideId:int}/shares | No active Flutter call path; inspect corresponding future module |
| GET | /api/safety/shares | No active Flutter call path; inspect corresponding future module |
| DELETE | /api/safety/shares/{shareId:int} | No active Flutter call path; inspect corresponding future module |
| POST | /api/safety/shared-journeys/read | No active Flutter call path; inspect corresponding future module |
| GET | /journey-share | No active Flutter call path; inspect corresponding future module |
| POST | /api/rides/{rideId:int}/tracking/driver-stops/{stopId:int}/complete | Manual driver-stop compatibility action intentionally unused; NEVER mandatory |
| PUT | /api/rider/trip-plans/{tripPlanId:int} | No active Flutter call path; inspect corresponding future module |
| GET | /api/rider/trip-plans/smoking-preference | Legacy single-preference helper; full preference path exists |
| POST | /api/safety/rides/{rideId:int}/sos | No active Flutter call path; inspect corresponding future module |
| POST | /api/safety/rides/{rideId:int}/issues | No active Flutter call path; inspect corresponding future module |
| GET | /api/safety/issues | No active Flutter call path; inspect corresponding future module |
| GET | /api/profile/saved-locations/{id:int} | Detail wrapper not used; list object drives edit |

## Request/response compatibility and integration limits

All current routes were matched against the actual URL-building paths, including saved-place constants, messages Uri construction, lifecycle generic action and navigation wrapper. Signup uses emailAddress/phoneNumber/password/confirmPassword/fullName/gender/emergencyContacts rather than inventing a single generic contact field. Ratings use score, reviewText, feedbackTags, parse a RatingStatusDto-shaped body and require HTTP 201 for submission; 409 triggers refresh guidance. Saved-route bodies use routeName/origin/destination/originLatitude/originLongitude/destinationLatitude/destinationLongitude/stopovers with locationName/latitude/longitude; the backend RouteView projects stopovers from stored JSON. Messaging uses ClientMessageId and booking-scoped routes; repeat send must retain the same identifier until reconciled. Lifecycle/booking operations carry the relevant concurrency terms; do not omit or regenerate accepted fares on retry.

ProtectedApiService injects bearer tokens, verifies the session before/after responses, refreshes rejected GETs once, and preflights writes through /api/Auth/me. It does not blindly replay ambiguous mutations. ApiConfig defaults to main 5275: tests MUST override to isolated 5285, and main API must not receive mutation tests. Ordinary requests are 10s, routing 45s, matching 90s. DriverInvitationService.sendInvitation has no slow override while its list method uses routingTimeout; treat slow invitation POST as a remaining timeout-consistency risk. postMultipart still uses fromPath, which requires a native file path and is a Web limitation. Direct map style reads use public static resources; authenticated location/routing calls and anonymous tile reads are distinct.

No incorrect endpoint literal was established after helper resolution. No claim of universal field/nullability compatibility is made: dynamic Map parsing, multipart browser behaviour, newly wired features and feature-flagged endpoints still require isolated HTTP contract tests. Repeated polling/refetches are guarded/coalesced in live screens; backend write preflight and initial map GET/process fallback are intentional additional reads, not automatically duplicate mutation bugs. Old map widgets must not be mounted alongside JourneyLiveMap.

## Operation-by-operation binding and contract evidence

Property names below are C# declaration names; ASP.NET JSON web defaults use camelCase unless explicit attributes override them. Nullable markers and collection types are retained. Nested types have their own entries in the catalog. Request validation annotations remain authoritative in the linked source; existence of a property does not make it optional.

### 1. POST `/api/Auth/signup`

- Controller/action: [AuthController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:39>) AuthController.Signup.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `[FromBody] SignupRequestDto request`.
- Request field contract: `SignupRequestDto { EmailAddress: string?; PhoneNumber: string?; Password: string; ConfirmPassword: string; FullName: string; Gender: string; EmergencyContacts: List<EmergencyContactRequestDto> }`.
- Service execution: ISignupService.SignupAsync: Task<SignupResult> SignupAsync(SignupRequestDto request) [ISignupService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/ISignupService.cs:8>) / Task<SignupResult> SignupAsync( SignupRequestDto request) [SignupService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupService.cs:27>); _sessions.IssueAsync: Task<object> IssueAsync(int userId,string password,string? device=null) [AuthSessionService.cs:37](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:37>); IJwtTokenService.GenerateToken: string GenerateToken(int userId) [IJwtTokenService.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:4>) / string GenerateToken(int userId, Guid sessionId) [IJwtTokenService.cs:6](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:6>) / string GenerateToken(int userId, Guid sessionId, DateTime expiresAt) [IJwtTokenService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:7>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `SignupResult { IdentityResult: IdentityResult; UserId: int? }`
- Return/projection source: `StatusCode(500, new { Message = "Signup result is missing UserId." });`; `Ok(await _sessions.IssueAsync(userId,request.Password));`; `StatusCode(201,new{message="Account created. Sign in to start a session.",userId,accountCreated=true,requiresLogin=true,code="session_unavailable"});`; `Ok(new { Message = "Account created successfully", UserId = userId, AccessToken = token, TokenType = "Bearer" });`.
- Flutter binding: [auth_service.dart:147](<D:/fyp/lib/services/auth_service.dart:147>) signup — request keys: path/query/delegated map; parsed keys: accessToken, accountCreated, requiresLogin.
- Caller: [profilesetup.dart:258](<D:/fyp/lib/Screens/Common/profilesetup.dart:258>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 2. GET `/api/Auth/me`

- Controller/action: [AuthController.cs:107](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:107>) AuthController.GetCurrentUser.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: `User.FindFirst`.
- Declared return: `IActionResult`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { Message = "JWT is valid", UserId = userId });`.
- Flutter binding: [notifications_screen.dart:102](<D:/fyp/lib/Screens/Common/notifications_screen.dart:102>) isDriverOfRide — request keys: path/query/delegated map; parsed keys: userId, driverUserId; [session_service.dart:194](<D:/fyp/lib/services/session_service.dart:194>) checkSession — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode; [session_service.dart:275](<D:/fyp/lib/services/session_service.dart:275>) renewSession — request keys: refreshToken; parsed keys: sessionId, accessToken, refreshToken.
- Caller: [notifications_screen.dart:102](<D:/fyp/lib/Screens/Common/notifications_screen.dart:102>); [splash.dart:39](<D:/fyp/lib/Screens/Common/splash.dart:39>); [recovery_code_dialog.dart:51](<D:/fyp/lib/widgets/recovery_code_dialog.dart:51>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 3. POST `/api/Auth/login`

- Controller/action: [AuthController.cs:121](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs:121>) AuthController.Login.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `[FromBody] LoginRequestDto request`.
- Request field contract: `LoginRequestDto { DeviceLabel: string?; Identifier: string; Password: string }`.
- Service execution: ILoginService.LoginAsync: Task<LoginResult> LoginAsync( LoginRequestDto request ) [ILoginService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/ILoginService.cs:7>) / Task<LoginResult> LoginAsync( LoginRequestDto request) [LoginService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginService.cs:27>); _sessions.IssueAsync: Task<object> IssueAsync(int userId,string password,string? device=null) [AuthSessionService.cs:37](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:37>); IJwtTokenService.GenerateToken: string GenerateToken(int userId) [IJwtTokenService.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:4>) / string GenerateToken(int userId, Guid sessionId) [IJwtTokenService.cs:6](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:6>) / string GenerateToken(int userId, Guid sessionId, DateTime expiresAt) [IJwtTokenService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Jwt/IJwtTokenService.cs:7>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `LoginResult { Result: SignInResult; UserId: int? }`
- Return/projection source: `StatusCode(500, new { Message = "Unable to complete login." });`; `Ok(await _sessions.IssueAsync(userId, request.Password, request.DeviceLabel));`; `Ok(new { Message = "Login successful", UserId = userId, AccessToken = token, TokenType = "Bearer" });`.
- Flutter binding: [auth_service.dart:48](<D:/fyp/lib/services/auth_service.dart:48>) login — request keys: identifier, password; parsed keys: delegated/dynamic decode.
- Caller: [loginscreen.dart:129](<D:/fyp/lib/Screens/Common/loginscreen.dart:129>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 4. POST `/api/auth/refresh`

- Controller/action: [AuthSessionsController.cs:11](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:11>) AuthSessionsController.Refresh.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `RefreshRequest input`.
- Request field contract: `RefreshRequest { RefreshToken: string }`.
- Service execution: AuthSessionService.RefreshAsync: Task<object> RefreshAsync(string raw) [AuthSessionService.cs:57](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:57>) / Task<PickupEtaDto> RefreshAsync( int userId, int rideId, CancellationToken cancellationToken = default) [IPickupEtaService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:8>) / Task<PickupEtaDto> RefreshAsync( int userId, int rideId, CancellationToken cancellationToken = default) [PickupEtaService.cs:68](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:68>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(await sessions.RefreshAsync(input.RefreshToken));`.
- Flutter binding: [session_service.dart:293](<D:/fyp/lib/services/session_service.dart:293>) renewSession — request keys: refreshToken; parsed keys: sessionId, accessToken, refreshToken.
- Caller: [protected_api_service.dart:1](<D:/fyp/lib/services/protected_api_service.dart:1>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 5. GET `/api/auth/sessions`

- Controller/action: [AuthSessionsController.cs:13](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:13>) AuthSessionsController.List.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: AuthSessionService.ListAsync: Task<object> ListAsync(int userId) [AuthSessionService.cs:102](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:102>) / Task<object> ListAsync(int userId) [IRideSharingService.cs:6](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:6>) / Task<object> ListAsync(int userId) [RideSharingService.cs:39](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:39>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await sessions.ListAsync(UserId));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 6. POST `/api/auth/logout`

- Controller/action: [AuthSessionsController.cs:14](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:14>) AuthSessionsController.Logout.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: AuthSessionService.RevokeAsync: Task RevokeAsync(int userId,Guid? sessionId) [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>) / Task RevokeAsync(int userId,int shareId) [IRideSharingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:5>) / Task RevokeAsync(int userId,int shareId) [RideSharingService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:29>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.
- Flutter binding: [session_service.dart:158](<D:/fyp/lib/services/session_service.dart:158>) logout — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [drawer.dart:103](<D:/fyp/lib/widgets/drawer.dart:103>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 7. POST `/api/auth/logout-all`

- Controller/action: [AuthSessionsController.cs:19](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:19>) AuthSessionsController.LogoutAll.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: AuthSessionService.RevokeAsync: Task RevokeAsync(int userId,Guid? sessionId) [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>) / Task RevokeAsync(int userId,int shareId) [IRideSharingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:5>) / Task RevokeAsync(int userId,int shareId) [RideSharingService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:29>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 8. DELETE `/api/auth/sessions/{sessionId:guid}`

- Controller/action: [AuthSessionsController.cs:20](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:20>) AuthSessionsController.Revoke.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `Guid sessionId`.
- Request field contract: `Guid sessionId`.
- Service execution: AuthSessionService.RevokeAsync: Task RevokeAsync(int userId,Guid? sessionId) [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>) / Task RevokeAsync(int userId,int shareId) [IRideSharingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:5>) / Task RevokeAsync(int userId,int shareId) [RideSharingService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:29>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 9. POST `/api/auth/recovery-code`

- Controller/action: [AuthSessionsController.cs:21](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:21>) AuthSessionsController.Generate.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `RecoverySetupRequest input`.
- Request field contract: `RecoverySetupRequest { CurrentPassword: string }`.
- Service execution: AuthSessionService.GenerateRecoveryAsync: Task<object> GenerateRecoveryAsync(int userId,string currentPassword) [AuthSessionService.cs:118](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:118>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await sessions.GenerateRecoveryAsync(UserId,input.CurrentPassword));`.
- Flutter binding: [auth_service.dart:277](<D:/fyp/lib/services/auth_service.dart:277>) generateRecoveryCode — request keys: currentPassword; parsed keys: recoveryCode.
- Caller: [recovery_code_dialog.dart:51](<D:/fyp/lib/widgets/recovery_code_dialog.dart:51>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 10. POST `/api/auth/recovery/reset`

- Controller/action: [AuthSessionsController.cs:23](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs:23>) AuthSessionsController.Reset.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `RecoveryResetRequest input`.
- Request field contract: `RecoveryResetRequest { RecoveryCode: string; NewPassword: string }`.
- Service execution: AuthSessionService.ResetAsync: Task ResetAsync(RecoveryResetRequest input) [AuthSessionService.cs:129](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:129>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.
- Flutter binding: [auth_service.dart:111](<D:/fyp/lib/services/auth_service.dart:111>) resetPassword — request keys: recoveryCode, newPassword; parsed keys: delegated/dynamic decode.
- Caller: [forgot_password_screen.dart:59](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart:59>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 11. POST `/api/bookings/requests/{requestId:int}/accept`

- Controller/action: [BookingController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:39>) BookingController.AcceptRequest.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int requestId,
            [FromBody] AcceptBookingDto input,
            CancellationToken cancellationToken`.
- Request field contract: `AcceptBookingDto { RideRowVersion: byte[]; AcceptedPreferenceAgreement: Dictionary<int, bool>; MaximumAcceptedAmount: decimal? }`.
- Service execution: IBookingService.AcceptRequestAsync: Task<BookingResponseDto> AcceptRequestAsync( int userId, int requestId, AcceptBookingDto input, CancellationToken cancellationToken = default) [BookingService.cs:90](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:90>) / Task<BookingResponseDto> AcceptRequestAsync( int userId, int requestId, AcceptBookingDto input, CancellationToken cancellationToken = default ) [IBookingService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:8>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `BookingResponseDto { BookingId: int; RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ConfirmedAt: DateTimeOffset?; ScheduledPickupAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; SeatNumbers: List<int>; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanCancel: bool }`
- Return/projection source: `Ok(booking);`.
- Flutter binding: [booking_service.dart:22](<D:/fyp/lib/services/booking_service.dart:22>) acceptRequest — request keys: rideRowVersion, acceptedPreferenceAgreement, maximumAcceptedAmount; parsed keys: bookingId, requestId.
- Caller: [driverriderequestdetails.dart:201](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:201>); [riderinvitationdetails.dart:607](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:607>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 12. GET `/api/bookings`

- Controller/action: [BookingController.cs:64](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:64>) BookingController.GetMyBookings.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IBookingService.GetMyBookingsAsync: Task<List<BookingResponseDto>> GetMyBookingsAsync(int userId) [BookingService.cs:561](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:561>) / Task<List<BookingResponseDto>> GetMyBookingsAsync( int userId ) [IBookingService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:16>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `BookingResponseDto { BookingId: int; RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ConfirmedAt: DateTimeOffset?; ScheduledPickupAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; SeatNumbers: List<int>; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanCancel: bool }`
- Return/projection source: `Ok(bookings);`.
- Flutter binding: [booking_service.dart:59](<D:/fyp/lib/services/booking_service.dart:59>) getRideBookings — request keys: path/query/delegated map; parsed keys: rideShareId; [rider_activity_service.dart:74](<D:/fyp/lib/services/rider_activity_service.dart:74>) getMyBookings — request keys: path/query/delegated map; parsed keys: riderUserId.
- Caller: [driverbookings.dart:67](<D:/fyp/lib/Screens/Driver/driverbookings.dart:67>); [riderfindingride.dart:463](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:463>); [riderinvitationdetails.dart:429](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:429>); [ridermytrips.dart:851](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:851>); [riderrequeststatus.dart:321](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:321>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 13. GET `/api/bookings/{bookingId:int}`

- Controller/action: [BookingController.cs:82](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:82>) BookingController.GetBooking.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int bookingId`.
- Request field contract: `int bookingId`.
- Service execution: IBookingService.GetByIdAsync: await GetByIdAsync(userId, id) ) [BookingService.cs:584](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:584>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId) [BookingService.cs:597](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:597>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId ) [IBookingService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:21>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `BookingResponseDto { BookingId: int; RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ConfirmedAt: DateTimeOffset?; ScheduledPickupAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; SeatNumbers: List<int>; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanCancel: bool }`
- Return/projection source: `Ok(booking);`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 14. PATCH `/api/bookings/{bookingId:int}/cancel`

- Controller/action: [BookingController.cs:103](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:103>) BookingController.CancelBooking.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int bookingId`.
- Request field contract: `int bookingId`.
- Service execution: IBookingService.CancelAsync: Task CancelAsync(int userId, int bookingId) [BookingService.cs:743](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:743>) / Task CancelAsync( int userId, int bookingId ) [IBookingService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:27>) / Task CancelAsync( int userId, int requestId ) [IRideRequestService.cs:40](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:40>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { message = "Booking cancelled successfully." });`.
- Flutter binding: [booking_service.dart:78](<D:/fyp/lib/services/booking_service.dart:78>) cancelBooking — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode; [rider_activity_service.dart:147](<D:/fyp/lib/services/rider_activity_service.dart:147>) cancelBooking — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverbookings.dart:158](<D:/fyp/lib/Screens/Driver/driverbookings.dart:158>); [ridermytrips.dart:661](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:661>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 15. GET `/api/driver/documents`

- Controller/action: [DriverDocumentsController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:27>) DriverDocumentsController.GetMyDocuments.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IDriverDocumentService.GetMyDocumentsAsync: Task<List<DriverDocumentDto>> GetMyDocumentsAsync(int userId) [DriverDocumentService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/DriverDocumentService.cs:27>) / Task<List<DriverDocumentDto>> GetMyDocumentsAsync( int userId) [IDriverDocumentService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/IDriverDocumentService.cs:8>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `DriverDocumentDto { DocumentId: int; VehicleId: int?; DocumentType: string?; VerificationStatus: string?; ExpiryDate: DateOnly?; UploadedAt: DateTime?; FileUrl: string }`
- Return/projection source: `Ok(documents);`.
- Flutter binding: [driver_document_service.dart:13](<D:/fyp/lib/services/driver_document_service.dart:13>) getMyDocuments — request keys: path/query/delegated map; parsed keys: documentId, documentType, vehicleId.
- Caller: [driver_documents_screen.dart:73](<D:/fyp/lib/Screens/Driver/driver_documents_screen.dart:73>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 16. GET `/api/driver/documents/{documentId:int}`

- Controller/action: [DriverDocumentsController.cs:46](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:46>) DriverDocumentsController.GetDocumentById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int documentId`.
- Request field contract: `int documentId`.
- Service execution: IDriverDocumentService.GetDocumentByIdAsync: Task<DriverDocumentDto?> GetDocumentByIdAsync( int userId, int documentId) [DriverDocumentService.cs:64](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/DriverDocumentService.cs:64>) / Task<DriverDocumentDto?> GetDocumentByIdAsync( int userId, int documentId) [IDriverDocumentService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/IDriverDocumentService.cs:12>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `DriverDocumentDto { DocumentId: int; VehicleId: int?; DocumentType: string?; VerificationStatus: string?; ExpiryDate: DateOnly?; UploadedAt: DateTime?; FileUrl: string }`
- Return/projection source: `Ok(document);`.
- Flutter binding: [driver_document_service.dart:42](<D:/fyp/lib/services/driver_document_service.dart:42>) getDocumentById — request keys: path/query/delegated map; parsed keys: documentId.
- Caller: [driver_document_photo_screen.dart:406](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:406>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 17. GET `/api/driver/documents/{documentId:int}/file`

- Controller/action: [DriverDocumentsController.cs:77](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverDocumentsController.cs:77>) DriverDocumentsController.GetDocumentFile.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int documentId`.
- Request field contract: `int documentId`.
- Service execution: IDriverDocumentService.GetDocumentFileAsync: .
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `File( documentFile.Value.Content, documentFile.Value.ContentType);`.
- Flutter binding: [driver_document_service.dart:66](<D:/fyp/lib/services/driver_document_service.dart:66>) getDocumentFile — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driver_document_photo_screen.dart:415](<D:/fyp/lib/Screens/Driver/driver_document_photo_screen.dart:415>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 18. GET `/api/driver/rides/{rideId:int}/finances`

- Controller/action: [DriverFinancialSummaryController.cs:34](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverFinancialSummaryController.cs:34>) DriverFinancialSummaryController.GetFinances.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: DriverFinancialSummaryService.GetAsync: Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [INotificationService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:10>) / Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>) / Task<PickupEtaDto> GetAsync(int userId, int rideId) [IPickupEtaService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:13>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }; PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [driver_ride_service.dart:278](<D:/fyp/lib/services/driver_ride_service.dart:278>) getFinancialSummary — request keys: path/query/delegated map; parsed keys: rowVersion, rideStatus, rideShareId, currency, contributionsComplete, isFinalized, calculationState, passengers, bookingId, bookingStatus, isIncluded, payableAmount.
- Caller: [driverjourney.dart:813](<D:/fyp/lib/Screens/Driver/driverjourney.dart:813>); [driverridedetails.dart:131](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:131>); [driverridereview.dart:584](<D:/fyp/lib/Screens/Driver/driverridereview.dart:584>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 19. GET `/api/driver/rides/estimate`

- Controller/action: [DriverRideController.cs:41](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:41>) DriverRideController.EstimateCost.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] decimal distanceKm`.
- Request field contract: `[FromQuery] decimal distanceKm`.
- Service execution: ICostEstimationService.EstimateJourneyCostDetails: JourneyCostEstimateDto EstimateJourneyCostDetails( decimal distanceKm) [CostEstimationService.cs:73](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs:73>) / JourneyCostEstimateDto EstimateJourneyCostDetails( decimal distanceKm ) [ICostEstimationService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/ICostEstimationService.cs:15>).
- Declared return: `IActionResult`. Response DTO fields: `JourneyCostEstimateDto { DistanceKm: decimal; JourneyCost: decimal; Currency: string; FuelPricePerLiter: decimal; FuelEfficiencyKmPerLiter: decimal; EstimatedFuelLiters: decimal }`
- Return/projection source: `Ok(estimate);`.
- Flutter binding: [driver_ride_service.dart:110](<D:/fyp/lib/services/driver_ride_service.dart:110>) estimateJourneyCost — request keys: path/query/delegated map; parsed keys: journeyCost; [driver_ride_service.dart:157](<D:/fyp/lib/services/driver_ride_service.dart:157>) estimateJourneyCostDetails — request keys: path/query/delegated map; parsed keys: distanceKm, currency, fuelPricePerLiter, fuelEfficiencyKmPerLiter, estimatedFuelLiters.
- Caller: [driverridereview.dart:279](<D:/fyp/lib/Screens/Driver/driverridereview.dart:279>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 20. POST `/api/driver/rides`

- Controller/action: [DriverRideController.cs:86](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:86>) DriverRideController.PublishRide.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] PublishRideRequestDto request`.
- Request field contract: `PublishRideRequestDto { GroupId: int?; GroupScheduleId: int?; Visibility: string; VehicleId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; SelectedRouteIndex: int; RideMode: string; SelectedRouteCoordinates: List<double[]>?; Stopovers: List<DriverStopoverDto>; DepartureTime: DateTimeOffset?; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal?; BaselineRouteIndex: int; Preferences: List<RidePreferenceInputDto> }`.
- Service execution: IDriverRideService.PublishRideAsync: Task<DriverRideResponseDto> PublishRideAsync( int userId, PublishRideRequestDto request) [DriverRideService.cs:72](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:72>) / Task<DriverRideResponseDto> PublishRideAsync( int userId, PublishRideRequestDto request ) [IDriverRideService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:8>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `DriverRideResponseDto { RideShareId: int; DriverUserId: int; VehicleId: int?; Origin: string; Destination: string; RideMode: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; RouteDistanceKm: decimal?; Geometry: RouteGeometryDto?; DepartureTime: DateTime?; TotalSeats: int; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal; JourneyCost: decimal?; RideStatus: string; Visibility: string; GroupId: int?; GroupScheduleId: int?; Stopovers: List<RideStopoverResponseDto>; RowVersion: byte[]; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [driver_ride_service.dart:28](<D:/fyp/lib/services/driver_ride_service.dart:28>) publishRide — request keys: path/query/delegated map; parsed keys: rideShareId.
- Caller: [driverridereview.dart:351](<D:/fyp/lib/Screens/Driver/driverridereview.dart:351>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 21. GET `/api/driver/rides`

- Controller/action: [DriverRideController.cs:114](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:114>) DriverRideController.GetMyRides.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IDriverRideService.GetMyRidesAsync: Task<List<DriverRideResponseDto>> GetMyRidesAsync(int userId) [DriverRideService.cs:174](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:174>) / Task<List<DriverRideResponseDto>> GetMyRidesAsync( int userId ) [IDriverRideService.cs:14](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:14>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `DriverRideResponseDto { RideShareId: int; DriverUserId: int; VehicleId: int?; Origin: string; Destination: string; RideMode: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; RouteDistanceKm: decimal?; Geometry: RouteGeometryDto?; DepartureTime: DateTime?; TotalSeats: int; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal; JourneyCost: decimal?; RideStatus: string; Visibility: string; GroupId: int?; GroupScheduleId: int?; Stopovers: List<RideStopoverResponseDto>; RowVersion: byte[]; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(rides);`.
- Flutter binding: [driver_ride_service.dart:213](<D:/fyp/lib/services/driver_ride_service.dart:213>) getMyRides — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [drivermyrides.dart:70](<D:/fyp/lib/Screens/Driver/drivermyrides.dart:70>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 22. GET `/api/driver/rides/{rideId:int}`

- Controller/action: [DriverRideController.cs:131](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:131>) DriverRideController.GetRideById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IDriverRideService.GetRideByIdAsync: Task<DriverRideResponseDto?> GetRideByIdAsync(int userId, int rideId) [DriverRideService.cs:200](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:200>) / Task<DriverRideResponseDto?> GetRideByIdAsync( int userId, int rideId ) [IDriverRideService.cs:19](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:19>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `DriverRideResponseDto { RideShareId: int; DriverUserId: int; VehicleId: int?; Origin: string; Destination: string; RideMode: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; RouteDistanceKm: decimal?; Geometry: RouteGeometryDto?; DepartureTime: DateTime?; TotalSeats: int; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal; JourneyCost: decimal?; RideStatus: string; Visibility: string; GroupId: int?; GroupScheduleId: int?; Stopovers: List<RideStopoverResponseDto>; RowVersion: byte[]; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(ride);`.
- Flutter binding: [notifications_screen.dart:120](<D:/fyp/lib/Screens/Common/notifications_screen.dart:120>) isDriverOfRide — request keys: path/query/delegated map; parsed keys: userId, driverUserId; [driver_ride_service.dart:234](<D:/fyp/lib/services/driver_ride_service.dart:234>) getRideById — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [notifications_screen.dart:120](<D:/fyp/lib/Screens/Common/notifications_screen.dart:120>); [driverliveresponses.dart:378](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:378>); [driverridedetails.dart:122](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:122>); [driverridereview.dart:499](<D:/fyp/lib/Screens/Driver/driverridereview.dart:499>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 23. PUT `/api/driver/rides/{rideId:int}`

- Controller/action: [DriverRideController.cs:160](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:160>) DriverRideController.UpdateRide.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,
            [FromBody] UpdateRideRequestDto request`.
- Request field contract: `UpdateRideRequestDto { RowVersion: byte[] }`.
- Service execution: IDriverRideService.UpdateRideAsync: Task<DriverRideResponseDto?> UpdateRideAsync( int userId, int rideId, PublishRideRequestDto request, byte[] rowVersion) [DriverRideService.cs:224](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:224>) / Task<DriverRideResponseDto?> UpdateRideAsync( int userId, int rideId, PublishRideRequestDto request, byte[] rowVersion ) [IDriverRideService.cs:25](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:25>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `DriverRideResponseDto { RideShareId: int; DriverUserId: int; VehicleId: int?; Origin: string; Destination: string; RideMode: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; RouteDistanceKm: decimal?; Geometry: RouteGeometryDto?; DepartureTime: DateTime?; TotalSeats: int; AvailableSeats: int; LuggageCapacity: short; DetourToleranceKm: decimal; JourneyCost: decimal?; RideStatus: string; Visibility: string; GroupId: int?; GroupScheduleId: int?; Stopovers: List<RideStopoverResponseDto>; RowVersion: byte[]; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(ride);`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 24. PATCH `/api/driver/rides/{rideId:int}/cancel`

- Controller/action: [DriverRideController.cs:192](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:192>) DriverRideController.CancelRide.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,
            [FromBody] CancelRideRequestDto request`.
- Request field contract: `CancelRideRequestDto { RowVersion: byte[] }`.
- Service execution: IDriverRideService.CancelRideAsync: Task<bool> CancelRideAsync( int userId, int rideId, byte[] rowVersion) [DriverRideService.cs:356](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:356>) / Task<bool> CancelRideAsync( int userId, int rideId, byte[] rowVersion ) [IDriverRideService.cs:33](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs:33>) / await CancelRideAsync(ride, userId) [RideLifecycleService.cs:280](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:280>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { message = "Ride cancelled successfully." });`.
- Flutter binding: [driver_ride_service.dart:345](<D:/fyp/lib/services/driver_ride_service.dart:345>) cancelRide — request keys: rowVersion; parsed keys: delegated/dynamic decode.
- Caller: [driverridedetails.dart:382](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:382>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 25. GET `/api/driver/vehicles`

- Controller/action: [DriverVehiclesController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:28>) DriverVehiclesController.GetMyVehicles.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IDriverVehicleService.GetMyVehiclesAsync: Task<List<VehicleDto>> GetMyVehiclesAsync( int userId) [DriverVehicleService.cs:24](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs:24>) / Task<List<VehicleDto>> GetMyVehiclesAsync(int userId) [IDriverVehicleService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:12>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `VehicleDto { VehicleId: int; VehicleType: string?; IsActive: bool?; DeletedAt: DateTime?; RowVersion: byte[]?; Make: string?; Model: string?; ModelYear: short?; Color: string?; RegistrationNumber: string?; RegistrationAuthority: string?; PassengerCapacity: int?; IsVerified: bool }`
- Return/projection source: `Ok(vehicles);`.
- Flutter binding: [driver_vehicle_service.dart:15](<D:/fyp/lib/services/driver_vehicle_service.dart:15>) getMyVehicles — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [drivervehicleseats.dart:196](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart:196>); [my_vehicles_screen.dart:54](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart:54>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 26. GET `/api/driver/vehicles/{vehicleId:int}`

- Controller/action: [DriverVehiclesController.cs:50](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:50>) DriverVehiclesController.GetVehicleById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int vehicleId`.
- Request field contract: `int vehicleId`.
- Service execution: IDriverVehicleService.GetVehicleByIdAsync: Task<VehicleDto?> GetVehicleByIdAsync( int userId, int vehicleId) [DriverVehicleService.cs:52](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs:52>) / Task<VehicleDto?> GetVehicleByIdAsync(int userId,int vehicleId) [IDriverVehicleService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:15>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `VehicleDto { VehicleId: int; VehicleType: string?; IsActive: bool?; DeletedAt: DateTime?; RowVersion: byte[]?; Make: string?; Model: string?; ModelYear: short?; Color: string?; RegistrationNumber: string?; RegistrationAuthority: string?; PassengerCapacity: int?; IsVerified: bool }`
- Return/projection source: `Ok(vehicle);`.
- Flutter binding: [driver_vehicle_service.dart:41](<D:/fyp/lib/services/driver_vehicle_service.dart:41>) getVehicleById — request keys: path/query/delegated map; parsed keys: vehicleId.
- Caller: [vehicle_details_screen.dart:106](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:106>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 27. PUT `/api/driver/vehicles/{vehicleId:int}`

- Controller/action: [DriverVehiclesController.cs:84](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:84>) DriverVehiclesController.UpdateVehicle.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int vehicleId,
        [FromBody] UpdateVehicleDto request`.
- Request field contract: `UpdateVehicleDto { RowVersion: byte[]?; VehicleType: string?; Make: string; Model: string; ModelYear: short?; Color: string; PassengerCapacity: int? }`.
- Service execution: IDriverVehicleService.UpdateVehicleAsync: Task<VehicleUpdateResult> UpdateVehicleAsync( int userId, int vehicleId, UpdateVehicleDto request) [DriverVehicleService.cs:82](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs:82>) / Task<VehicleUpdateResult> UpdateVehicleAsync(int userId,int vehicleId,UpdateVehicleDto request) [IDriverVehicleService.cs:18](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:18>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), VehicleUpdateResult.NotFound => NotFound(new { Message = "Vehicle not found." }), VehicleUpdateResult.InUse => Conflict(new { Message = "Vehicle is linked to ride history and cannot be edited." }), VehicleUpdateResult.InvalidDetails => BadRequest(new { Message = "Invalid vehicle details." }), _ => StatusCode(500) };`.
- Flutter binding: [driver_vehicle_service.dart:85](<D:/fyp/lib/services/driver_vehicle_service.dart:85>) updateVehicle — request keys: path/query/delegated map; parsed keys: message.
- Caller: [add_edit_vehicle_screen.dart:288](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:288>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 28. POST `/api/driver/vehicles`

- Controller/action: [DriverVehiclesController.cs:145](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:145>) DriverVehiclesController.Register.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] RegisterVehicleDto input`.
- Request field contract: `RegisterVehicleDto { VehicleType: string?; RegistrationNumber: string; RegistrationAuthority: string? }`.
- Service execution: IDriverVehicleService.RegisterAsync: Task<VehicleDto> RegisterAsync( int userId, RegisterVehicleDto input) [DriverVehicleService.Management.cs:164](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs:164>) / Task<VehicleDto> RegisterAsync(int userId,RegisterVehicleDto input) [IDriverVehicleService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:7>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `VehicleDto { VehicleId: int; VehicleType: string?; IsActive: bool?; DeletedAt: DateTime?; RowVersion: byte[]?; Make: string?; Model: string?; ModelYear: short?; Color: string?; RegistrationNumber: string?; RegistrationAuthority: string?; PassengerCapacity: int?; IsVerified: bool }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [driver_vehicle_service.dart:68](<D:/fyp/lib/services/driver_vehicle_service.dart:68>) registerVehicle — request keys: path/query/delegated map; parsed keys: vehicleId.
- Caller: [add_edit_vehicle_screen.dart:291](<D:/fyp/lib/Screens/Driver/add_edit_vehicle_screen.dart:291>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 29. POST `/api/driver/vehicles/{vehicleId:int}/{operation:regex(^(deactivate|reactivate|remove|reverify)$)}`

- Controller/action: [DriverVehiclesController.cs:171](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:171>) DriverVehiclesController.ChangeState.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int vehicleId,
        string operation,
        [FromBody] VehicleStateDto input`.
- Request field contract: `VehicleStateDto { RowVersion: byte[] }`.
- Service execution: IDriverVehicleService.ChangeStateAsync: Task<VehicleDto> ChangeStateAsync( int userId, int vehicleId, string action, byte[] rowVersion) [DriverVehicleService.Management.cs:352](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs:352>) / Task<VehicleDto> ChangeStateAsync(int userId,int vehicleId,string action,byte[] rowVersion) [IDriverVehicleService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:9>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `VehicleDto { VehicleId: int; VehicleType: string?; IsActive: bool?; DeletedAt: DateTime?; RowVersion: byte[]?; Make: string?; Model: string?; ModelYear: short?; Color: string?; RegistrationNumber: string?; RegistrationAuthority: string?; PassengerCapacity: int?; IsVerified: bool }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [driver_vehicle_service.dart:134](<D:/fyp/lib/services/driver_vehicle_service.dart:134>) changeVehicleState — request keys: rowVersion; parsed keys: vehicleId.
- Caller: [vehicle_details_screen.dart:242](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart:242>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 30. GET `/api/driver/vehicles/{vehicleId:int}/documents`

- Controller/action: [DriverVehiclesController.cs:199](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:199>) DriverVehiclesController.Documents.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int vehicleId`.
- Request field contract: `int vehicleId`.
- Service execution: IDriverVehicleService.GetVehicleDocumentsAsync: Task<List<DriverDocumentDto>> GetVehicleDocumentsAsync( int userId, int vehicleId) [DriverVehicleService.Management.cs:762](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs:762>) / Task<List<fyp_Humrah.DTOs.DriverDocuments.DriverDocumentDto>> GetVehicleDocumentsAsync(int userId,int vehicleId) [IDriverVehicleService.cs:11](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:11>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `DriverDocumentDto { DocumentId: int; VehicleId: int?; DocumentType: string?; VerificationStatus: string?; ExpiryDate: DateOnly?; UploadedAt: DateTime?; FileUrl: string }`
- Return/projection source: `Ok(documents);`.
- Flutter binding: [driver_document_service.dart:82](<D:/fyp/lib/services/driver_document_service.dart:82>) getVehicleDocuments — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [vehicle_documents_screen.dart:94](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:94>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 31. POST `/api/driver/vehicles/{vehicleId:int}/documents`

- Controller/action: [DriverVehiclesController.cs:220](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs:220>) DriverVehiclesController.UploadDocument.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int vehicleId,
        [FromForm] VehicleDocumentUploadDto input,
        CancellationToken ct`.
- Request field contract: `VehicleDocumentUploadDto { File: IFormFile; DocumentType: string; DocumentNumber: string? }`.
- Service execution: IDriverVehicleService.UploadDocumentAsync: Task<int> UploadDocumentAsync( int userId, int vehicleId, VehicleDocumentUploadDto input, CancellationToken ct = default) [DriverVehicleService.Management.cs:816](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.Management.cs:816>) / Task<int> UploadDocumentAsync(int userId,int vehicleId,VehicleDocumentUploadDto input, CancellationToken ct=default) [IDriverVehicleService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/IDriverVehicleService.cs:10>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { documentId = documentId });`.
- Flutter binding: [driver_document_service.dart:115](<D:/fyp/lib/services/driver_document_service.dart:115>) uploadVehicleDocument — request keys: documentType, file; parsed keys: documentNumber, message.
- Caller: [vehicle_documents_screen.dart:213](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart:213>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 32. POST `/api/driver-verification/submit`

- Controller/action: [DriverVerificationController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs:26>) DriverVerificationController.Submit.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromForm] DriverVerificationRequestDto request,
        CancellationToken cancellationToken`.
- Request field contract: `DriverVerificationRequestDto { VehicleType: string?; CnicNumber: string; CnicFront: IFormFile; CnicBack: IFormFile; IdentityPhoto: IFormFile; LicenseNumber: string; LicenseExpiryDate: DateTime?; DrivingLicenseImage: IFormFile; VehicleRegistrationDocument: IFormFile; Make: string; Model: string; ModelYear: short?; Color: string; RegistrationNumber: string; PassengerCapacity: int?; RegistrationAuthority: string?; VehicleFrontPhoto: IFormFile; VehicleRearPhoto: IFormFile; VehicleSidePhoto: IFormFile }`.
- Service execution: IDriverVerificationService.SubmitDriverVerificationAsync: Task<int> SubmitDriverVerificationAsync( int userId, DriverVerificationRequestDto request, CancellationToken cancellationToken = default) [DriverVerificationService.cs:143](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs:143>) / Task<int> SubmitDriverVerificationAsync( int userId, DriverVerificationRequestDto request, CancellationToken cancellationToken = default) [IDriverVerificationService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/IDriverVerificationService.cs:8>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { Message = "Driver verification completed (demo approval).", VehicleId = vehicleId, DriverVerified = true });`.
- Flutter binding: [driver_verification_service.dart:40](<D:/fyp/lib/services/driver_verification_service.dart:40>) submitVerification — request keys: path/query/delegated map; parsed keys: driverVerified, vehicleId, message, errors.
- Caller: [driververification.dart:190](<D:/fyp/lib/Screens/Driver/driververification.dart:190>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 33. GET `/api/driver-verification/status`

- Controller/action: [DriverVerificationController.cs:71](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs:71>) DriverVerificationController.GetStatus.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `CancellationToken cancellationToken`.
- Request field contract: `CancellationToken cancellationToken`.
- Service execution: IDriverVerificationService.GetStatusAsync: Task<DriverVerificationStatusDto?> GetStatusAsync( int userId, CancellationToken cancellationToken = default) [DriverVerificationService.cs:118](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs:118>) / Task<DriverVerificationStatusDto?> GetStatusAsync( int userId, CancellationToken cancellationToken = default) [IDriverVerificationService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/IDriverVerificationService.cs:12>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `DriverVerificationStatusDto { DriverVerified: bool; CanSubmit: bool }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [driver_verification_service.dart:15](<D:/fyp/lib/services/driver_verification_service.dart:15>) getStatus — request keys: path/query/delegated map; parsed keys: driverVerified, canSubmit.
- Caller: [driververification.dart:102](<D:/fyp/lib/Screens/Driver/driververification.dart:102>); [driver_verification_status_screen.dart:84](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:84>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 34. POST `/api/groups`

- Controller/action: [GroupsController.cs:21](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:21>) GroupsController.Create.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `CreateGroupDto input`.
- Request field contract: `CreateGroupDto { GroupName: string; Description: string? }`.
- Service execution: IGroupService.CreateAsync: Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default ) [IRideRequestService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:9>) / Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default) [RideRequestService.cs:73](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:73>) / Task<object> CreateAsync(int userId,int rideId,CreateJourneyShareDto input) [IRideSharingService.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:4>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideRequestResponseDto { RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; InitiatedByUserId: int; RecipientUserId: int; RequestType: string; Direction: string; PickupLocation: string; DropoffLocation: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; PickupRouteKm: decimal?; DropoffRouteKm: decimal?; RequestedSeats: int; LuggageBags: int; RequestStatus: string; RequestedAt: DateTimeOffset?; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanAccept: bool; CanReject: bool; CanCancel: bool }`
- Return/projection source: `Ok(await _groups.CreateAsync(u, input)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 35. GET `/api/groups`

- Controller/action: [GroupsController.cs:25](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:25>) GroupsController.Mine.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IGroupService.GetMineAsync: Task<List<GroupDto>> GetMineAsync(int userId) [GroupService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:69>) / Task<List<GroupDto>> GetMineAsync(int userId) [IGroupService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:8>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupDto { GroupId: int; CreatorUserId: int; GroupName: string; Description: string?; IsActive: bool; CanManage: bool; MemberUserIds: List<int> }`
- Return/projection source: `Ok(await _groups.GetMineAsync(u)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 36. GET `/api/groups/{groupId:int}`

- Controller/action: [GroupsController.cs:29](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:29>) GroupsController.Get.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId`.
- Request field contract: `int groupId`.
- Service execution: IGroupService.GetAsync: Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [INotificationService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:10>) / Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>) / Task<PickupEtaDto> GetAsync(int userId, int rideId) [IPickupEtaService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:13>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }; PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(await _groups.GetAsync(u, groupId)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 37. PUT `/api/groups/{groupId:int}`

- Controller/action: [GroupsController.cs:33](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:33>) GroupsController.Update.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, CreateGroupDto input`.
- Request field contract: `CreateGroupDto { GroupName: string; Description: string? }`.
- Service execution: IGroupService.UpdateAsync: Task UpdateAsync( RideShare ride, bool finalize) [JourneyFareUpdater.cs:28](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/JourneyFareUpdater.cs:28>) / Task<GroupDto> UpdateAsync(int userId, int groupId, CreateGroupDto input) [GroupService.cs:99](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:99>) / Task<GroupDto> UpdateAsync(int userId, int groupId, CreateGroupDto input) [IGroupService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:10>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupDto { GroupId: int; CreatorUserId: int; GroupName: string; Description: string?; IsActive: bool; CanManage: bool; MemberUserIds: List<int> }`
- Return/projection source: `Ok(await _groups.UpdateAsync(u, groupId, input)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 38. POST `/api/groups/{groupId:int}/leave`

- Controller/action: [GroupsController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:37>) GroupsController.Leave.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId`.
- Request field contract: `int groupId`.
- Service execution: IGroupService.LeaveAsync: Task LeaveAsync(int userId, int groupId) [GroupService.cs:117](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:117>) / Task LeaveAsync(int userId, int groupId) [IGroupService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:12>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 39. DELETE `/api/groups/{groupId:int}/members/{memberUserId:int}`

- Controller/action: [GroupsController.cs:41](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:41>) GroupsController.Remove.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, int memberUserId`.
- Request field contract: `int groupId, int memberUserId`.
- Service execution: IGroupService.RemoveAsync: Task RemoveAsync(int userId, int groupId, int memberUserId) [GroupService.cs:122](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:122>) / Task RemoveAsync(int userId, int groupId, int memberUserId) [IGroupService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:13>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 40. POST `/api/groups/{groupId:int}/deactivate`

- Controller/action: [GroupsController.cs:46](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:46>) GroupsController.Deactivate.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId`.
- Request field contract: `int groupId`.
- Service execution: IGroupService.DeactivateAsync: Task DeactivateAsync(int userId, int groupId) [GroupService.cs:159](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:159>) / Task DeactivateAsync(int userId, int groupId) [IGroupService.cs:14](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:14>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 41. POST `/api/groups/{groupId:int}/invitations`

- Controller/action: [GroupsController.cs:50](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:50>) GroupsController.Invite.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, GroupInviteDto input`.
- Request field contract: `GroupInviteDto { ReceiverUserId: int }`.
- Service execution: IGroupService.InviteAsync: Task<GroupInvitationDto> InviteAsync(int userId, int groupId, GroupInviteDto input) [GroupService.cs:259](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:259>) / Task<GroupInvitationDto> InviteAsync(int userId, int groupId, GroupInviteDto input) [IGroupService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:15>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`
- Return/projection source: `Ok(await _groups.InviteAsync(u, groupId, input)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 42. GET `/api/groups/invitations`

- Controller/action: [GroupsController.cs:54](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:54>) GroupsController.Invitations.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IGroupService.GetInvitationsAsync: Task<List<GroupInvitationDto>> GetInvitationsAsync( int userId) [GroupService.cs:308](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:308>) / Task<List<GroupInvitationDto>> GetInvitationsAsync(int userId) [IGroupService.cs:17](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:17>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`
- Return/projection source: `Ok(await _groups.GetInvitationsAsync(u)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 43. POST `/api/groups/invitations/{invitationId:int}/accept`

- Controller/action: [GroupsController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:58>) GroupsController.Accept.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int invitationId`.
- Request field contract: `int invitationId`.
- Service execution: IGroupService.RespondAsync: Task<GroupInvitationDto> RespondAsync(int userId, int invitationId, bool accept) [GroupService.cs:318](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:318>) / Task<GroupInvitationDto> RespondAsync(int userId, int invitationId, bool accept) [IGroupService.cs:18](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:18>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`
- Return/projection source: `Ok(await _groups.RespondAsync(u, invitationId, true)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 44. POST `/api/groups/invitations/{invitationId:int}/reject`

- Controller/action: [GroupsController.cs:62](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:62>) GroupsController.Reject.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int invitationId`.
- Request field contract: `int invitationId`.
- Service execution: IGroupService.RespondAsync: Task<GroupInvitationDto> RespondAsync(int userId, int invitationId, bool accept) [GroupService.cs:318](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:318>) / Task<GroupInvitationDto> RespondAsync(int userId, int invitationId, bool accept) [IGroupService.cs:18](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:18>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupInvitationDto { InvitationId: int; GroupId: int; SenderUserId: int; ReceiverUserId: int; Status: string; ExpiresAt: DateTime? }`
- Return/projection source: `Ok(await _groups.RespondAsync(u, invitationId, false)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 45. POST `/api/groups/{groupId:int}/routes`

- Controller/action: [GroupsController.cs:66](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:66>) GroupsController.CreateRoute.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, CreateGroupRouteDto input,
        CancellationToken ct`.
- Request field contract: `CreateGroupRouteDto { RouteName: string; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; Stops: List<GroupStopDto> }`.
- Service execution: IGroupService.CreateRouteAsync: Task<GroupRouteDto> CreateRouteAsync(int userId, int groupId, CreateGroupRouteDto input, CancellationToken ct) [GroupService.cs:392](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:392>) / Task<GroupRouteDto> CreateRouteAsync(int userId, int groupId, CreateGroupRouteDto input, CancellationToken ct) [IGroupService.cs:20](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:20>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupRouteDto { GroupRouteId: int; GroupId: int }`
- Return/projection source: `Ok(await _groups.CreateRouteAsync(u, groupId, input, ct)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 46. GET `/api/groups/{groupId:int}/routes`

- Controller/action: [GroupsController.cs:71](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:71>) GroupsController.Routes.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId`.
- Request field contract: `int groupId`.
- Service execution: IGroupService.GetRoutesAsync: Task<List<GroupRouteDto>> GetRoutesAsync(int userId, int groupId) [GroupService.cs:462](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:462>) / Task<List<GroupRouteDto>> GetRoutesAsync(int userId, int groupId) [IGroupService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:22>) / Task<RouteResponseDto> GetRoutesAsync( RouteRequestDto request, CancellationToken cancellationToken = default ) [IRoutingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/IRoutingService.cs:5>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupRouteDto { GroupRouteId: int; GroupId: int }; RouteResponseDto { StraightLineDistanceMeters: double; AlternativesRequested: bool; Routes: List<RouteOptionDto>; Waypoints: List<RouteWaypointDto> }`
- Return/projection source: `Ok(await _groups.GetRoutesAsync(u, groupId)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 47. POST `/api/groups/{groupId:int}/routes/{routeId:int}/deactivate`

- Controller/action: [GroupsController.cs:75](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:75>) GroupsController.DeactivateRoute.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, int routeId`.
- Request field contract: `int groupId, int routeId`.
- Service execution: IGroupService.DeactivateRouteAsync: Task DeactivateRouteAsync(int userId, int groupId, int routeId) [GroupService.cs:595](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:595>) / Task DeactivateRouteAsync(int userId, int groupId, int routeId) [IGroupService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:27>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 48. POST `/api/groups/{groupId:int}/schedules`

- Controller/action: [GroupsController.cs:80](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:80>) GroupsController.CreateSchedule.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId,
        CreateGroupScheduleDto input`.
- Request field contract: `CreateGroupScheduleDto { GroupRouteId: int; DaysOfWeekMask: int; DepartureTime: TimeOnly; WindowStartTime: TimeOnly; WindowEndTime: TimeOnly; EffectiveFrom: DateOnly; EffectiveUntil: DateOnly? }`.
- Service execution: IGroupService.CreateScheduleAsync: Task<GroupScheduleDto> CreateScheduleAsync(int userId, int groupId, CreateGroupScheduleDto input) [GroupService.cs:517](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:517>) / Task<GroupScheduleDto> CreateScheduleAsync(int userId, int groupId, CreateGroupScheduleDto input) [IGroupService.cs:23](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:23>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupScheduleDto { GroupScheduleId: int; GroupId: int }`
- Return/projection source: `Ok(await _groups.CreateScheduleAsync(u, groupId, input)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 49. GET `/api/groups/{groupId:int}/schedules`

- Controller/action: [GroupsController.cs:85](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:85>) GroupsController.Schedules.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId`.
- Request field contract: `int groupId`.
- Service execution: IGroupService.GetSchedulesAsync: Task<List<GroupScheduleDto>> GetSchedulesAsync(int userId, int groupId) [GroupService.cs:561](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:561>) / Task<List<GroupScheduleDto>> GetSchedulesAsync(int userId, int groupId) [IGroupService.cs:25](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:25>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupScheduleDto { GroupScheduleId: int; GroupId: int }`
- Return/projection source: `Ok(await _groups.GetSchedulesAsync(u, groupId)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 50. POST `/api/groups/{groupId:int}/schedules/{scheduleId:int}/deactivate`

- Controller/action: [GroupsController.cs:89](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:89>) GroupsController.DeactivateSchedule.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, int scheduleId`.
- Request field contract: `int groupId, int scheduleId`.
- Service execution: IGroupService.DeactivateScheduleAsync: Task DeactivateScheduleAsync(int userId, int groupId, int scheduleId) [GroupService.cs:622](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:622>) / Task DeactivateScheduleAsync(int userId, int groupId, int scheduleId) [IGroupService.cs:28](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:28>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 51. GET `/api/groups/{groupId:int}/schedules/{scheduleId:int}/occurrences`

- Controller/action: [GroupsController.cs:94](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs:94>) GroupsController.Occurrences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int groupId, int scheduleId, [FromQuery] int days = 14`.
- Request field contract: `int groupId, int scheduleId, [FromQuery] int days = 14`.
- Service execution: IGroupService.GetOccurrencesAsync: Task<List<GroupOccurrenceDto>> GetOccurrencesAsync( int userId, int groupId, int scheduleId, int days) [GroupService.cs:664](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:664>) / Task<List<GroupOccurrenceDto>> GetOccurrencesAsync( int userId, int groupId, int scheduleId, int days) [IGroupService.cs:30](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:30>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `GroupOccurrenceDto { LocalDate: DateOnly; DepartureUtc: DateTime; Status: string; Rides: List<GroupOccurrenceRideDto> }`
- Return/projection source: `Ok(await _groups.GetOccurrencesAsync(u, groupId, scheduleId, days)));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 52. POST `/api/safety/rides/{rideId:int}/shares`

- Controller/action: [JourneySharingController.cs:10](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:10>) JourneySharingController.Create.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,CreateJourneyShareDto input`.
- Request field contract: `CreateJourneyShareDto { BookingId: int?; ExpiresMinutes: int; IncludeOwnLocation: bool }`.
- Service execution: IRideSharingService.CreateAsync: Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default ) [IRideRequestService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:9>) / Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default) [RideRequestService.cs:73](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:73>) / Task<object> CreateAsync(int userId,int rideId,CreateJourneyShareDto input) [IRideSharingService.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:4>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideRequestResponseDto { RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; InitiatedByUserId: int; RecipientUserId: int; RequestType: string; Direction: string; PickupLocation: string; DropoffLocation: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; PickupRouteKm: decimal?; DropoffRouteKm: decimal?; RequestedSeats: int; LuggageBags: int; RequestStatus: string; RequestedAt: DateTimeOffset?; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanAccept: bool; CanReject: bool; CanCancel: bool }`
- Return/projection source: `Ok(await sharing.CreateAsync(id,rideId,input));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 53. GET `/api/safety/shares`

- Controller/action: [JourneySharingController.cs:17](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:17>) JourneySharingController.List.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IRideSharingService.ListAsync: Task<object> ListAsync(int userId) [AuthSessionService.cs:102](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:102>) / Task<object> ListAsync(int userId) [IRideSharingService.cs:6](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:6>) / Task<object> ListAsync(int userId) [RideSharingService.cs:39](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:39>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await sharing.ListAsync(id));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 54. DELETE `/api/safety/shares/{shareId:int}`

- Controller/action: [JourneySharingController.cs:24](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:24>) JourneySharingController.Revoke.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int shareId`.
- Request field contract: `int shareId`.
- Service execution: IRideSharingService.RevokeAsync: Task RevokeAsync(int userId,Guid? sessionId) [AuthSessionService.cs:96](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:96>) / Task RevokeAsync(int userId,int shareId) [IRideSharingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:5>) / Task RevokeAsync(int userId,int shareId) [RideSharingService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:29>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 55. POST `/api/safety/shared-journeys/read`

- Controller/action: [JourneySharingController.cs:30](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:30>) JourneySharingController.Read.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `ReadJourneyShareDto input`.
- Request field contract: `ReadJourneyShareDto { Token: string }`.
- Service execution: IRideSharingService.ReadAsync: Task<object> ReadAsync(string token) [IRideSharingService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:7>) / Task<object> ReadAsync(string token) [RideSharingService.cs:44](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs:44>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await sharing.ReadAsync(input.Token));`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 56. GET `/journey-share`

- Controller/action: [JourneySharingController.cs:33](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs:33>) JourneySharingController.Viewer.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: `hash.slice`, `history.replaceState`, `JSON.stringify`, `r.json`, `document.getElementById`, `JSON.stringify`, `document.getElementById`.
- Declared return: `ContentResult`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Content(""" <!doctype html><html><head><meta name="viewport" content="width=device-width, initial-scale=1"><title>HumRah journey</title></head><body><h1>HumRah shared journey</h1><p>Local network access is required. This does not contact emergency services.</p><pre id="state">Loading…</pre><script> const token=new URLSearchParams(location.hash.slice(1)).get('token');`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 57. GET `/api/locations/search`

- Controller/action: [LocationsController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs:28>) LocationsController.Search.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] string? query`.
- Request field contract: `[FromQuery] string? query`.
- Service execution: ILocationService.Search: List<LocationDto> Search(string query) [ILocationService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/ILocationService.cs:8>) / List<LocationDto> Search(string query) [LocationService.cs:36](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs:36>); _logger.LogError: .
- Declared return: `IActionResult`. Response DTO fields: `LocationDto { Id: long; Name: string; Category: string; Latitude: double; Longitude: double; DistanceMeters: double? }`
- Return/projection source: `Ok(locations);`; `StatusCode(503, new { message = "Location search is unavailable." });`.
- Flutter binding: [location_service.dart:17](<D:/fyp/lib/services/location_service.dart:17>) searchLocations — request keys: query; parsed keys: delegated/dynamic decode.
- Caller: [saved_location_form.dart:299](<D:/fyp/lib/Screens/Common/saved_location_form.dart:299>); [saved_route_form.dart:491](<D:/fyp/lib/Screens/Common/saved_route_form.dart:491>); [driverhome.dart:411](<D:/fyp/lib/Screens/Driver/driverhome.dart:411>); [riderhome.dart:441](<D:/fyp/lib/Screens/Rider/riderhome.dart:441>); [stopoversheet.dart:169](<D:/fyp/lib/widgets/stopoversheet.dart:169>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 58. GET `/api/locations/reverse`

- Controller/action: [LocationsController.cs:69](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs:69>) LocationsController.ReverseGeocode.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] double? latitude,
            [FromQuery] double? longitude`.
- Request field contract: `[FromQuery] double? latitude,
            [FromQuery] double? longitude`.
- Service execution: ILocationService.ReverseGeocode: LocationDto? ReverseGeocode( CoordinateDto point ) [ILocationService.cs:11](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/ILocationService.cs:11>) / LocationDto? ReverseGeocode( CoordinateDto point) [LocationService.cs:121](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs:121>); _logger.LogError: .
- Declared return: `IActionResult`. Response DTO fields: `CoordinateDto { Latitude: double; Longitude: double }; LocationDto { Id: long; Name: string; Category: string; Latitude: double; Longitude: double; DistanceMeters: double? }`
- Return/projection source: `Ok(location);`; `StatusCode(503, new { message = "Reverse geocoding is unavailable." });`.
- Flutter binding: [location_service.dart:64](<D:/fyp/lib/services/location_service.dart:64>) reverseGeocode — request keys: latitude, longitude; parsed keys: delegated/dynamic decode.
- Caller: [driverhome.dart:782](<D:/fyp/lib/Screens/Driver/driverhome.dart:782>); [driverroutestopover.dart:726](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:726>); [riderhome.dart:599](<D:/fyp/lib/Screens/Rider/riderhome.dart:599>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 59. GET `/api/notifications`

- Controller/action: [NotificationController.cs:22](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:22>) NotificationController.Get.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] int? beforeId = null,
            [FromQuery] int take = 30`.
- Request field contract: `[FromQuery] int? beforeId = null,
            [FromQuery] int take = 30`.
- Service execution: INotificationService.GetAsync: Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [INotificationService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:10>) / Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>) / Task<PickupEtaDto> GetAsync(int userId, int rideId) [IPickupEtaService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:13>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }; PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok( await _notifications.GetAsync(userId, beforeId, take)));`.
- Flutter binding: [notification_service.dart:11](<D:/fyp/lib/services/notification_service.dart:11>) getNotifications — request keys: path/query/delegated map; parsed keys: items.
- Caller: [notifications_screen.dart:369](<D:/fyp/lib/Screens/Common/notifications_screen.dart:369>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 60. GET `/api/notifications/unread-count`

- Controller/action: [NotificationController.cs:30](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:30>) NotificationController.GetUnreadCount.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: INotificationService.GetUnreadCountAsync: Task<int> GetUnreadCountAsync(int userId) [INotificationService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:13>) / Task<int> GetUnreadCountAsync(int userId) [NotificationService.cs:103](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:103>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { unreadCount = await _notifications.GetUnreadCountAsync(userId) }));`.
- Flutter binding: [notification_service.dart:45](<D:/fyp/lib/services/notification_service.dart:45>) getUnreadCount — request keys: path/query/delegated map; parsed keys: unreadCount.
- Caller: [notification_badge.dart:98](<D:/fyp/lib/widgets/notification_badge.dart:98>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 61. GET `/api/notifications/{id:int}`

- Controller/action: [NotificationController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:39>) NotificationController.GetById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: INotificationService.GetByIdAsync: await GetByIdAsync(userId, id) ) [BookingService.cs:584](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:584>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId) [BookingService.cs:597](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:597>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId ) [IBookingService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:21>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `BookingResponseDto { BookingId: int; RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ConfirmedAt: DateTimeOffset?; ScheduledPickupAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; SeatNumbers: List<int>; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanCancel: bool }`
- Return/projection source: `Ok( await _notifications.GetByIdAsync(userId, id)));`.
- Flutter binding: [notification_service.dart:65](<D:/fyp/lib/services/notification_service.dart:65>) getNotificationById — request keys: path/query/delegated map; parsed keys: notificationId.
- Caller: [notifications_screen.dart:557](<D:/fyp/lib/Screens/Common/notifications_screen.dart:557>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 62. PATCH `/api/notifications/{id:int}/acknowledge`

- Controller/action: [NotificationController.cs:46](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:46>) NotificationController.Acknowledge.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: INotificationService.AcknowledgeAsync: Task AcknowledgeAsync(int userId, int id) [INotificationService.cs:14](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:14>) / Task AcknowledgeAsync(int userId, int id) [NotificationService.cs:109](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:109>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.
- Flutter binding: [notification_service.dart:87](<D:/fyp/lib/services/notification_service.dart:87>) acknowledgeNotification — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [notifications_screen.dart:473](<D:/fyp/lib/Screens/Common/notifications_screen.dart:473>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 63. PATCH `/api/notifications/{id:int}/read`

- Controller/action: [NotificationController.cs:57](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:57>) NotificationController.MarkRead.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: INotificationService.MarkReadAsync: Task MarkReadAsync(int userId, int rideId, int bookingId, MarkMessagesReadDto input) [IMessagingService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs:22>) / Task MarkReadAsync(int userId, int rideId, int bookingId, MarkMessagesReadDto input) [MessagingService.cs:276](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:276>) / Task MarkReadAsync(int userId, int id) [INotificationService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:15>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.
- Flutter binding: [notification_service.dart:101](<D:/fyp/lib/services/notification_service.dart:101>) markAsRead — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [notifications_screen.dart:543](<D:/fyp/lib/Screens/Common/notifications_screen.dart:543>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 64. PATCH `/api/notifications/read-all`

- Controller/action: [NotificationController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs:67>) NotificationController.MarkAllRead.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: INotificationService.MarkAllReadAsync: Task MarkAllReadAsync(int userId) [INotificationService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:16>) / Task MarkAllReadAsync(int userId) [NotificationService.cs:147](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:147>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.
- Flutter binding: [notification_service.dart:115](<D:/fyp/lib/services/notification_service.dart:115>) markAllAsRead — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [notifications_screen.dart:539](<D:/fyp/lib/Screens/Common/notifications_screen.dart:539>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 65. POST `/api/rides/{rideId:int}/tracking/pickup-eta/refresh`

- Controller/action: [PickupEtaController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:26>) PickupEtaController.Refresh.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, CancellationToken cancellationToken`.
- Request field contract: `int rideId, CancellationToken cancellationToken`.
- Service execution: IPickupEtaService.RefreshAsync: Task<object> RefreshAsync(string raw) [AuthSessionService.cs:57](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:57>) / Task<PickupEtaDto> RefreshAsync( int userId, int rideId, CancellationToken cancellationToken = default) [IPickupEtaService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:8>) / Task<PickupEtaDto> RefreshAsync( int userId, int rideId, CancellationToken cancellationToken = default) [PickupEtaService.cs:68](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:68>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [pickup_eta_service.dart:20](<D:/fyp/lib/services/pickup_eta_service.dart:20>) refreshEta — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [pickup_eta_widget.dart:343](<D:/fyp/lib/widgets/pickup_eta_widget.dart:343>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 66. GET `/api/rides/{rideId:int}/tracking/pickup-eta`

- Controller/action: [PickupEtaController.cs:39](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:39>) PickupEtaController.Get.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IPickupEtaService.GetAsync: Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [INotificationService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:10>) / Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>) / Task<PickupEtaDto> GetAsync(int userId, int rideId) [IPickupEtaService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:13>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }; PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [pickup_eta_service.dart:12](<D:/fyp/lib/services/pickup_eta_service.dart:12>) getEta — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [pickup_eta_widget.dart:315](<D:/fyp/lib/widgets/pickup_eta_widget.dart:315>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 67. POST `/api/rides/{rideId:int}/tracking/driver-stops/{stopId:int}/complete`

- Controller/action: [PickupEtaController.cs:50](<D:/fyp_Humrah/fyp_Humrah/Controllers/PickupEtaController.cs:50>) PickupEtaController.CompleteDriverStop.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int stopId`.
- Request field contract: `int rideId, int stopId`.
- Service execution: IPickupEtaService.CompleteDriverStopAsync: Task<PickupEtaDto> CompleteDriverStopAsync( int userId, int rideId, int stopId) [IPickupEtaService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:16>) / Task<PickupEtaDto> CompleteDriverStopAsync( int userId, int rideId, int stopId) [PickupEtaService.cs:513](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs:513>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [pickup_eta_service.dart:33](<D:/fyp/lib/services/pickup_eta_service.dart:33>) completeDriverStop — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 68. GET `/api/profile/rider/activity`

- Controller/action: [ProfileActivityController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileActivityController.cs:27>) ProfileActivityController.GetRiderActivity.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileActivityService.GetRiderActivityAsync: Task<ActivityOverviewDto?> GetRiderActivityAsync(int userId) [IProfileActivityService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/IProfileActivityService.cs:8>) / Task<ActivityOverviewDto?> GetRiderActivityAsync( int userId) [ProfileActivityService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs:21>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `ActivityOverviewDto { Role: string; TotalRides: int; CompletedRides: int; RatingCount: int; AverageRating: double?; History: List<RideHistoryItemDto>; ReceivedRatings: List<ReceivedRatingDto> }`
- Return/projection source: `Ok(activity);`.
- Flutter binding: [profile_activity_service.dart:52](<D:/fyp/lib/services/profile_activity_service.dart:52>) getRiderActivity — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driver_activity_ratings_screen.dart:72](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:72>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 69. GET `/api/profile/driver/activity`

- Controller/action: [ProfileActivityController.cs:57](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileActivityController.cs:57>) ProfileActivityController.GetDriverActivity.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileActivityService.GetDriverActivityAsync: Task<ActivityOverviewDto?> GetDriverActivityAsync(int userId) [IProfileActivityService.cs:11](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/IProfileActivityService.cs:11>) / Task<ActivityOverviewDto?> GetDriverActivityAsync( int userId) [ProfileActivityService.cs:83](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs:83>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `ActivityOverviewDto { Role: string; TotalRides: int; CompletedRides: int; RatingCount: int; AverageRating: double?; History: List<RideHistoryItemDto>; ReceivedRatings: List<ReceivedRatingDto> }`
- Return/projection source: `Ok(activity);`.
- Flutter binding: [profile_activity_service.dart:12](<D:/fyp/lib/services/profile_activity_service.dart:12>) getDriverActivity — request keys: path/query/delegated map; parsed keys: role, totalRides, completedRides, ratingCount, history, receivedRatings, averageRating.
- Caller: [driver_activity_ratings_screen.dart:73](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:73>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 70. GET `/api/Profile/me`

- Controller/action: [ProfileController.cs:21](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:21>) ProfileController.GetMyProfile.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetMyProfileAsync: Task<MyProfileDto?> GetMyProfileAsync(int userId) [IProfileService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:7>) / Task<MyProfileDto?> GetMyProfileAsync(int userId) [ProfileService.cs:33](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:33>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `MyProfileDto { UserId: int; FullName: string?; Email: string?; PhoneNumber: string?; Gender: string?; CurrentMode: string?; DriverVerified: bool; EmailVerified: bool; PhoneVerified: bool; EmergencyContactCount: int; ProfileCompletion: ProfileCompletionDto; CreatedAt: DateTime?; ProfileImageUrl: string?; DriverEligibility: DriverEligibilityDto? }`
- Return/projection source: `Ok(profile);`.
- Flutter binding: [profile_service.dart:17](<D:/fyp/lib/services/profile_service.dart:17>) getMyProfile — request keys: path/query/delegated map; parsed keys: currentMode, driverVerified, driverEligibility; [rider_activity_service.dart:15](<D:/fyp/lib/services/rider_activity_service.dart:15>) getUserId — request keys: path/query/delegated map; parsed keys: userId.
- Caller: [account_verification_screen.dart:77](<D:/fyp/lib/Screens/Common/account_verification_screen.dart:77>); [contact_information_screen.dart:120](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:120>); [profilescreen.dart:105](<D:/fyp/lib/Screens/Common/profilescreen.dart:105>); [safety_security_screen.dart:99](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:99>); [driverhome.dart:524](<D:/fyp/lib/Screens/Driver/driverhome.dart:524>); [driver_verification_status_screen.dart:89](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart:89>); [riderhome.dart:323](<D:/fyp/lib/Screens/Rider/riderhome.dart:323>); [riderfindingride.dart:440](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:440>); [riderinvitationdetails.dart:383](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:383>); [ridermytrips.dart:829](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:829>); [riderrequeststatus.dart:299](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:299>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 71. GET `/api/Profile/mode`

- Controller/action: [ProfileController.cs:42](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:42>) ProfileController.GetMode.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetModeAsync: Task<string?> GetModeAsync(int userId) [IProfileService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:7>) / Task<string?> GetModeAsync(int userId) [ProfileService.cs:173](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:173>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { Mode = await _profileService.GetModeAsync(userId) });`.
- Flutter binding: [mode_service.dart:15](<D:/fyp/lib/services/mode_service.dart:15>) getMode — request keys: path/query/delegated map; parsed keys: mode; [profile_service.dart:584](<D:/fyp/lib/services/profile_service.dart:584>) getMode — request keys: path/query/delegated map; parsed keys: mode.
- Caller: [loginscreen.dart:57](<D:/fyp/lib/Screens/Common/loginscreen.dart:57>); [mode_loading_screen.dart:64](<D:/fyp/lib/Screens/Common/mode_loading_screen.dart:64>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 72. PUT `/api/Profile/mode`

- Controller/action: [ProfileController.cs:51](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:51>) ProfileController.UpdateMode.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdateModeDto request`.
- Request field contract: `UpdateModeDto { Mode: string }`.
- Service execution: IProfileService.ChangeModeAsync: Task<ModeChangeResult> ChangeModeAsync(int userId, string mode) [IProfileService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:9>) / Task<ModeChangeResult> ChangeModeAsync(int userId, string mode) [ProfileService.cs:179](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:179>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), ModeChangeResult.InvalidMode => BadRequest(new { Message = "Mode must be Rider or Driver." }), ModeChangeResult.ActiveJourney => Conflict(new { Message = "Finish your active journey before changing mode." }), _ => NotFound() };`.
- Flutter binding: [mode_service.dart:52](<D:/fyp/lib/services/mode_service.dart:52>) updateMode — request keys: mode; parsed keys: message; [profile_service.dart:554](<D:/fyp/lib/services/profile_service.dart:554>) changeMode — request keys: mode; parsed keys: delegated/dynamic decode.
- Caller: [choosemode.dart:69](<D:/fyp/lib/Screens/Common/choosemode.dart:69>); [driverhome.dart:114](<D:/fyp/lib/Screens/Driver/driverhome.dart:114>); [riderhome.dart:80](<D:/fyp/lib/Screens/Rider/riderhome.dart:80>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 73. PUT `/api/Profile/personal`

- Controller/action: [ProfileController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:67>) ProfileController.UpdatePersonalInfo.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdatePersonalInfoDto request`.
- Request field contract: `UpdatePersonalInfoDto { FullName: string; Gender: string? }`.
- Service execution: IProfileService.UpdatePersonalInfoAsync: Task<bool> UpdatePersonalInfoAsync(int userId,UpdatePersonalInfoDto request) [IProfileService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:12>) / Task<bool> UpdatePersonalInfoAsync( int userId, UpdatePersonalInfoDto request) [ProfileService.cs:219](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:219>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.
- Flutter binding: [profile_service.dart:60](<D:/fyp/lib/services/profile_service.dart:60>) updatePersonalInfo — request keys: fullName, gender; parsed keys: delegated/dynamic decode.
- Caller: [edit_personal_information_screen.dart:186](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart:186>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 74. GET `/api/Profile/emergency-contacts`

- Controller/action: [ProfileController.cs:93](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:93>) ProfileController.GetEmergencyContacts.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetEmergencyContactsAsync: Task<List<EmergencyContactDto>> GetEmergencyContactsAsync(int userId) [IProfileService.cs:12](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:12>) / Task<List<EmergencyContactDto>> GetEmergencyContactsAsync(int userId) [ProfileService.cs:240](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:240>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `EmergencyContactDto { ContactId: int; ContactName: string?; PhoneNumber: string?; Relationship: string?; IsPrimary: bool? }`
- Return/projection source: `Ok(contacts);`.
- Flutter binding: [profile_service.dart:85](<D:/fyp/lib/services/profile_service.dart:85>) getEmergencyContacts — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [contact_information_screen.dart:125](<D:/fyp/lib/Screens/Common/contact_information_screen.dart:125>); [emergency_contacts_screen.dart:61](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:61>); [safety_security_screen.dart:104](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:104>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 75. POST `/api/Profile/emergency-contacts`

- Controller/action: [ProfileController.cs:107](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:107>) ProfileController.AddEmergencyContact.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] AddEmergencyContactDto request`.
- Request field contract: `AddEmergencyContactDto { ContactName: string; PhoneNumber: string; Relationship: string }`.
- Service execution: IProfileService.AddEmergencyContactAsync: Task<AddEmergencyContactResult> AddEmergencyContactAsync(int userId,AddEmergencyContactDto request) [IProfileService.cs:14](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:14>) / Task<AddEmergencyContactResult> AddEmergencyContactAsync( int userId, AddEmergencyContactDto request) [ProfileService.cs:260](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:260>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `AddEmergencyContactResult { ContactId: int?; Error: string? }`
- Return/projection source: `Created( $"/api/profile/emergency-contacts/{result.ContactId}", new { result.ContactId });`.
- Flutter binding: [profile_service.dart:311](<D:/fyp/lib/services/profile_service.dart:311>) addEmergencyContact — request keys: contactName, phoneNumber, relationship; parsed keys: delegated/dynamic decode.
- Caller: [add_edit_emergency_contact_screen.dart:191](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:191>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 76. PUT `/api/Profile/emergency-contacts/{contactId:int}`

- Controller/action: [ProfileController.cs:144](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:144>) ProfileController.UpdateEmergencyContact.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int contactId,
            [FromBody] AddEmergencyContactDto request`.
- Request field contract: `AddEmergencyContactDto { ContactName: string; PhoneNumber: string; Relationship: string }`.
- Service execution: IProfileService.UpdateEmergencyContactAsync: Task<ContactChangeResult> UpdateEmergencyContactAsync(int userId,int contactId,AddEmergencyContactDto request) [IProfileService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:16>) / Task<ContactChangeResult> UpdateEmergencyContactAsync(int userId, int contactId, AddEmergencyContactDto request) [ProfileService.cs:308](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:308>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [profile_service.dart:337](<D:/fyp/lib/services/profile_service.dart:337>) updateEmergencyContact — request keys: contactName, phoneNumber, relationship; parsed keys: delegated/dynamic decode.
- Caller: [add_edit_emergency_contact_screen.dart:183](<D:/fyp/lib/Screens/Common/add_edit_emergency_contact_screen.dart:183>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 77. DELETE `/api/Profile/emergency-contacts/{contactId:int}`

- Controller/action: [ProfileController.cs:158](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:158>) ProfileController.DeleteEmergencyContact.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int contactId`.
- Request field contract: `int contactId`.
- Service execution: IProfileService.DeleteEmergencyContactAsync: Task<ContactChangeResult> DeleteEmergencyContactAsync(int userId,int contactId) [IProfileService.cs:18](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:18>) / Task<ContactChangeResult> DeleteEmergencyContactAsync(int userId, int contactId) [ProfileService.cs:349](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:349>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [profile_service.dart:204](<D:/fyp/lib/services/profile_service.dart:204>) deleteEmergencyContact — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [emergency_contacts_screen.dart:251](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:251>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 78. PATCH `/api/Profile/emergency-contacts/{contactId:int}/primary`

- Controller/action: [ProfileController.cs:171](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:171>) ProfileController.SetPrimaryEmergencyContact.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int contactId`.
- Request field contract: `int contactId`.
- Service execution: IProfileService.SetPrimaryEmergencyContactAsync: Task<ContactChangeResult> SetPrimaryEmergencyContactAsync(int userId,int contactId) [IProfileService.cs:20](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:20>) / Task<ContactChangeResult> SetPrimaryEmergencyContactAsync(int userId, int contactId) [ProfileService.cs:403](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:403>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [profile_service.dart:225](<D:/fyp/lib/services/profile_service.dart:225>) setPrimaryEmergencyContact — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [emergency_contacts_screen.dart:168](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:168>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 79. PUT `/api/Profile/email`

- Controller/action: [ProfileController.cs:208](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:208>) ProfileController.UpdateEmail.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdateEmailDto request`.
- Request field contract: `UpdateEmailDto { NewEmail: string; CurrentPassword: string }`.
- Service execution: IProfileService.UpdateEmailAsync: Task<EmailUpdateResult> UpdateEmailAsync(int userId,UpdateEmailDto request) [IProfileService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:22>) / Task<EmailUpdateResult> UpdateEmailAsync( int userId, UpdateEmailDto request) [ProfileService.cs:443](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:443>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), EmailUpdateResult.UserNotFound => NotFound(), EmailUpdateResult.WrongPassword => BadRequest(new { Message = "Incorrect current password." }), EmailUpdateResult.SameEmail => BadRequest(new { Message = "New email is same as current email." }), EmailUpdateResult.EmailAlreadyUsed => Conflict(new { Message = "Email already registered." }), _ => StatusCode(500, new { Message = "Email update failed." }) };`.
- Flutter binding: [profile_service.dart:111](<D:/fyp/lib/services/profile_service.dart:111>) saveEmail — request keys: newEmail, currentPassword; parsed keys: message.
- Caller: [change_email_screen.dart:109](<D:/fyp/lib/Screens/Common/change_email_screen.dart:109>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 80. PUT `/api/Profile/phone`

- Controller/action: [ProfileController.cs:259](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:259>) ProfileController.UpdatePhoneNumber.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdatePhoneNumberDto request`.
- Request field contract: `UpdatePhoneNumberDto { NewPhoneNumber: string; CurrentPassword: string }`.
- Service execution: IProfileService.UpdatePhoneNumberAsync: Task<PhoneUpdateResult> UpdatePhoneNumberAsync(int userId,UpdatePhoneNumberDto request) [IProfileService.cs:24](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:24>) / Task<PhoneUpdateResult> UpdatePhoneNumberAsync( int userId, UpdatePhoneNumberDto request) [ProfileService.cs:534](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:534>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), PhoneUpdateResult.UserNotFound => NotFound(), PhoneUpdateResult.WrongPassword => BadRequest(new { Message = "Incorrect current password." }), PhoneUpdateResult.SamePhone => BadRequest(new { Message = "Phone number is unchanged." }), PhoneUpdateResult.PhoneAlreadyUsed => Conflict(new { Message = "Phone number already registered." }), _ => StatusCode(500, new { Message = "Could not update phone number." }) };`.
- Flutter binding: [profile_service.dart:162](<D:/fyp/lib/services/profile_service.dart:162>) savePhoneNumber — request keys: newPhoneNumber, currentPassword; parsed keys: message.
- Caller: [add_change_phone_screen.dart:139](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:139>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 81. POST `/api/Profile/email`

- Controller/action: [ProfileController.cs:305](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:305>) ProfileController.AddEmail.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdateEmailDto request`.
- Request field contract: `UpdateEmailDto { NewEmail: string; CurrentPassword: string }`.
- Service execution: IProfileService.AddEmailAsync: Task<EmailUpdateResult> AddEmailAsync(int userId, UpdateEmailDto request) [IProfileService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:27>) / Task<EmailUpdateResult> AddEmailAsync( int userId, UpdateEmailDto request) [ProfileService.cs:607](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:607>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), EmailUpdateResult.EmailAlreadyPresent => Conflict(new { Message = "Email already exists. Use Update Email." }), EmailUpdateResult.EmailAlreadyUsed => Conflict(new { Message = "Email is already registered." }), EmailUpdateResult.WrongPassword => BadRequest(new { Message = "Incorrect current password." }), EmailUpdateResult.UserNotFound => NotFound(), _ => StatusCode(500) };`.
- Flutter binding: [profile_service.dart:112](<D:/fyp/lib/services/profile_service.dart:112>) saveEmail — request keys: newEmail, currentPassword; parsed keys: message.
- Caller: [change_email_screen.dart:109](<D:/fyp/lib/Screens/Common/change_email_screen.dart:109>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 82. POST `/api/Profile/phone`

- Controller/action: [ProfileController.cs:343](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:343>) ProfileController.AddPhone.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] UpdatePhoneNumberDto request`.
- Request field contract: `UpdatePhoneNumberDto { NewPhoneNumber: string; CurrentPassword: string }`.
- Service execution: IProfileService.AddPhoneNumberAsync: Task<PhoneUpdateResult> AddPhoneNumberAsync(int userId, UpdatePhoneNumberDto request) [IProfileService.cs:28](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:28>) / Task<PhoneUpdateResult> AddPhoneNumberAsync( int userId, UpdatePhoneNumberDto request) [ProfileService.cs:690](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:690>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), PhoneUpdateResult.PhoneAlreadyPresent => Conflict(new { Message = "Phone already exists. Use Update Phone." }), PhoneUpdateResult.PhoneAlreadyUsed => Conflict(new { Message = "Phone number already registered." }), PhoneUpdateResult.WrongPassword => BadRequest(new { Message = "Incorrect current password." }), PhoneUpdateResult.UserNotFound => NotFound(), _ => StatusCode(500) };`.
- Flutter binding: [profile_service.dart:163](<D:/fyp/lib/services/profile_service.dart:163>) savePhoneNumber — request keys: newPhoneNumber, currentPassword; parsed keys: message.
- Caller: [add_change_phone_screen.dart:139](<D:/fyp/lib/Screens/Common/add_change_phone_screen.dart:139>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 83. PUT `/api/Profile/password`

- Controller/action: [ProfileController.cs:384](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:384>) ProfileController.ChangePassword.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] ChangePasswordDto request`.
- Request field contract: `ChangePasswordDto { CurrentPassword: string; NewPassword: string; ConfirmPassword: string }`.
- Service execution: IProfileService.ChangePasswordAsync: Task<IdentityResult> ChangePasswordAsync(int userId,string current,string replacement) [AuthSessionService.cs:109](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs:109>) / Task<PasswordChangeResult> ChangePasswordAsync(int userId, ChangePasswordDto request) [IProfileService.cs:29](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:29>) / Task<PasswordChangeResult> ChangePasswordAsync(int userId, ChangePasswordDto request) [ProfileService.cs:762](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:762>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), PasswordChangeResult.UserNotFound => NotFound(new { Message = "User not found." }), PasswordChangeResult.WrongCurrentPassword => BadRequest(new { Message = "Current password is incorrect." }), PasswordChangeResult.WeakPassword => BadRequest(new { Message = "New password does not meet password requirements." }), _ => StatusCode(500, new { Message = "Password update failed." }) };`.
- Flutter binding: [profile_service.dart:359](<D:/fyp/lib/services/profile_service.dart:359>) changePassword — request keys: currentPassword, newPassword, confirmPassword; parsed keys: message, errors.
- Caller: [change_password_screen.dart:148](<D:/fyp/lib/Screens/Common/change_password_screen.dart:148>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 84. PUT `/api/Profile/photo`

- Controller/action: [ProfileController.cs:431](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:431>) ProfileController.UploadProfilePhoto.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromForm] IFormFile? image`.
- Request field contract: `[FromForm] IFormFile? image`.
- Service execution: IProfileService.UploadProfilePhotoAsync: Task<ProfilePhotoUploadResult> UploadProfilePhotoAsync(int userId,IFormFile? image) [IProfileService.cs:31](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:31>) / Task<ProfilePhotoUploadResult> UploadProfilePhotoAsync( int userId, IFormFile? image) [ProfileService.cs:804](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:804>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { Message = "Profile photo updated.", ProfileImageUrl = "/api/profile/photo" }), ProfilePhotoUploadResult.UserNotFound => NotFound(), ProfilePhotoUploadResult.FileTooLarge => BadRequest(new { Message = "Maximum photo size is 2 MB." }), ProfilePhotoUploadResult.InvalidFile => BadRequest(new { Message = "Only valid JPG/PNG images are allowed." }), _ => StatusCode(500) };`.
- Flutter binding: [profile_service.dart:442](<D:/fyp/lib/services/profile_service.dart:442>) uploadProfilePhoto — request keys: path/query/delegated map; parsed keys: message.
- Caller: [profileheadercard.dart:298](<D:/fyp/lib/widgets/profileheadercard.dart:298>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 85. GET `/api/Profile/photo`

- Controller/action: [ProfileController.cs:474](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:474>) ProfileController.GetProfilePhoto.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetProfilePhotoAsync: Task<ProfilePhotoFile?> GetProfilePhotoAsync(int userId) [IProfileService.cs:34](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:34>) / Task<ProfilePhotoFile?> GetProfilePhotoAsync( int userId) [ProfileService.cs:876](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:876>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `ProfilePhotoFile { Content: byte[]; ContentType: string }`
- Return/projection source: `File(photo.Content, photo.ContentType);`.
- Flutter binding: [profile_service.dart:414](<D:/fyp/lib/services/profile_service.dart:414>) getProfilePhoto — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverhome.dart:614](<D:/fyp/lib/Screens/Driver/driverhome.dart:614>); [riderhome.dart:359](<D:/fyp/lib/Screens/Rider/riderhome.dart:359>); [profileheadercard.dart:99](<D:/fyp/lib/widgets/profileheadercard.dart:99>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 86. GET `/api/Profile/rider/preferences`

- Controller/action: [ProfileController.cs:494](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:494>) ProfileController.GetRiderPreferences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetRiderPreferencesAsync: Task<List<RiderPreferenceDto>> GetRiderPreferencesAsync(int userId) [IProfileService.cs:36](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:36>) / Task<List<RiderPreferenceDto>> GetRiderPreferencesAsync(int userId) [ProfileService.cs:904](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:904>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RiderPreferenceDto { PreferenceId: int; PreferenceCode: string?; PreferenceName: string?; ValueType: string?; BooleanValue: bool?; NumberValue: int? }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [rider_trip_plan_service.dart:79](<D:/fyp/lib/services/rider_trip_plan_service.dart:79>) getRiderPreferences — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [riderinvitationdetails.dart:416](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:416>); [ridermatchingrides.dart:141](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:141>); [ridertripplan.dart:318](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:318>); [rider_preferences_screen.dart:50](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:50>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 87. PUT `/api/Profile/rider/preferences`

- Controller/action: [ProfileController.cs:508](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:508>) ProfileController.SaveRiderPreferences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] SaveRiderPreferencesDto request`.
- Request field contract: `SaveRiderPreferencesDto { Preferences: List<RiderPreferenceValueDto> }`.
- Service execution: IProfileService.SaveRiderPreferencesAsync: Task<RiderPreferenceResult> SaveRiderPreferencesAsync(int userId,SaveRiderPreferencesDto request) [IProfileService.cs:38](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:38>) / Task<RiderPreferenceResult> SaveRiderPreferencesAsync( int userId, SaveRiderPreferencesDto request) [ProfileService.cs:960](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:960>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), RiderPreferenceResult.UserNotFound => NotFound(), RiderPreferenceResult.InvalidPreference => BadRequest(new { Message = "Invalid rider preferences." }), _ => StatusCode(500) };`.
- Flutter binding: [rider_trip_plan_service.dart:142](<D:/fyp/lib/services/rider_trip_plan_service.dart:142>) saveRiderPreferences — request keys: preferences; parsed keys: delegated/dynamic decode.
- Caller: [rider_preferences_screen.dart:107](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart:107>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 88. GET `/api/Profile/driver/preferences`

- Controller/action: [ProfileController.cs:538](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:538>) ProfileController.GetDriverPreferences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetDriverPreferencesAsync: Task<List<DriverPreferenceDto>> GetDriverPreferencesAsync(int userId) [IProfileService.cs:40](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:40>) / Task<List<DriverPreferenceDto>> GetDriverPreferencesAsync(int userId) [ProfileService.cs:1103](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:1103>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `DriverPreferenceDto { PreferenceId: int; PreferenceCode: string?; PreferenceName: string?; ValueType: string?; BooleanValue: bool?; NumberValue: int? }`
- Return/projection source: `Ok(preferences);`.
- Flutter binding: [profile_service.dart:485](<D:/fyp/lib/services/profile_service.dart:485>) getDriverPreferences — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driving_preferences_screen.dart:76](<D:/fyp/lib/Screens/Driver/driving_preferences_screen.dart:76>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 89. PUT `/api/Profile/driver/preferences`

- Controller/action: [ProfileController.cs:552](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:552>) ProfileController.SaveDriverPreferences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] SaveDriverPreferencesDto request`.
- Request field contract: `SaveDriverPreferencesDto { Preferences: List<DriverPreferenceValueDto> }`.
- Service execution: IProfileService.SaveDriverPreferencesAsync: Task<DriverPreferenceResult> SaveDriverPreferencesAsync(int userId,SaveDriverPreferencesDto request) [IProfileService.cs:42](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/IProfileService.cs:42>) / Task<DriverPreferenceResult> SaveDriverPreferencesAsync( int userId, SaveDriverPreferencesDto request) [ProfileService.cs:1150](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:1150>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent(), DriverPreferenceResult.UserNotFound => NotFound(), DriverPreferenceResult.InvalidPreference => BadRequest(new { Message = "Invalid driver preferences." }), _ => StatusCode(500) };`.
- Flutter binding: [profile_service.dart:516](<D:/fyp/lib/services/profile_service.dart:516>) saveDriverPreferences — request keys: preferences; parsed keys: message.
- Caller: [edit_driving_preferences_screen.dart:167](<D:/fyp/lib/Screens/Driver/edit_driving_preferences_screen.dart:167>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 90. GET `/api/Profile/driver/journey-preferences`

- Controller/action: [ProfileController.cs:581](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs:581>) ProfileController.GetDriverJourneyPreferences.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IProfileService.GetDriverJourneyPreferencesAsync: Task<List<DriverPreferenceDto>> GetDriverJourneyPreferencesAsync(int userId) [ProfileService.cs:1280](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs:1280>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `DriverPreferenceDto { PreferenceId: int; PreferenceCode: string?; PreferenceName: string?; ValueType: string?; BooleanValue: bool?; NumberValue: int? }`
- Return/projection source: `Ok(preferences);`.
- Flutter binding: [profile_service.dart:605](<D:/fyp/lib/services/profile_service.dart:605>) getDriverJourneyPreferences — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverdeparturepreferences.dart:188](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:188>); [driverliveresponses.dart:466](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:466>); [drivermatchingriders.dart:78](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:78>); [driverriderequestdetails.dart:285](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:285>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 91. GET `/api/rides/{rideId:int}/lifecycle`

- Controller/action: [RideLifecycleController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:28>) RideLifecycleController.GetState.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IRideLifecycleService.GetStateAsync: Task<RideLifecycleDto> GetStateAsync( int userId, int rideId ) [IRideLifecycleService.cs:66](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:66>) / Task<RideLifecycleDto> GetStateAsync( int userId, int rideId) [RideLifecycleService.cs:1339](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:1339>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [ride_lifecycle_service.dart:16](<D:/fyp/lib/services/ride_lifecycle_service.dart:16>) getRideState — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverjourney.dart:787](<D:/fyp/lib/Screens/Driver/driverjourney.dart:787>); [driverridereview.dart:510](<D:/fyp/lib/Screens/Driver/driverridereview.dart:510>); [riderjourney.dart:674](<D:/fyp/lib/Screens/Rider/riderjourney.dart:674>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 92. POST `/api/rides/{rideId:int}/lifecycle/start`

- Controller/action: [RideLifecycleController.cs:33](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:33>) RideLifecycleController.Start.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IRideLifecycleService.ChangeRideAsync: Task<RideLifecycleDto> ChangeRideAsync( int userId, int rideId, string action, byte[]? expectedVersion = null ) [IRideLifecycleService.cs:72](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:72>) / await ChangeRideAsync( userId, rideId, "start" ) [RideLifecycleService.cs:62](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:62>) / await ChangeRideAsync( userId, rideId, "complete" ) [RideLifecycleService.cs:135](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:135>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [ride_lifecycle_service.dart:37](<D:/fyp/lib/services/ride_lifecycle_service.dart:37>) startRide — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverjourney.dart:1006](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1006>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 93. POST `/api/rides/{rideId:int}/lifecycle/complete`

- Controller/action: [RideLifecycleController.cs:38](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:38>) RideLifecycleController.Complete.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IRideLifecycleService.ChangeRideAsync: Task<RideLifecycleDto> ChangeRideAsync( int userId, int rideId, string action, byte[]? expectedVersion = null ) [IRideLifecycleService.cs:72](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:72>) / await ChangeRideAsync( userId, rideId, "start" ) [RideLifecycleService.cs:62](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:62>) / await ChangeRideAsync( userId, rideId, "complete" ) [RideLifecycleService.cs:135](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:135>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [ride_lifecycle_service.dart:83](<D:/fyp/lib/services/ride_lifecycle_service.dart:83>) completeRide — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverjourney.dart:1960](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1960>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 94. POST `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/arrive`

- Controller/action: [RideLifecycleController.cs:43](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:43>) RideLifecycleController.Arrive.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId`.
- Request field contract: `int rideId, int bookingId`.
- Service execution: IRideLifecycleService.ChangePassengerAsync: Task<RideLifecycleDto> ChangePassengerAsync( int userId, int rideId, int bookingId, string action ) [IRideLifecycleService.cs:80](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:80>) / await ChangePassengerAsync( userId, rideId, bookingId, "arrive" ) [RideLifecycleService.cs:76](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:76>) / await ChangePassengerAsync( userId, rideId, bookingId, "pickup" ) [RideLifecycleService.cs:91](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:91>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [ride_lifecycle_service.dart:45](<D:/fyp/lib/services/ride_lifecycle_service.dart:45>) arriveAtPickup — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverjourney.dart:972](<D:/fyp/lib/Screens/Driver/driverjourney.dart:972>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 95. POST `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/pickup`

- Controller/action: [RideLifecycleController.cs:48](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:48>) RideLifecycleController.Pickup.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId`.
- Request field contract: `int rideId, int bookingId`.
- Service execution: IRideLifecycleService.ChangePassengerAsync: Task<RideLifecycleDto> ChangePassengerAsync( int userId, int rideId, int bookingId, string action ) [IRideLifecycleService.cs:80](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:80>) / await ChangePassengerAsync( userId, rideId, bookingId, "arrive" ) [RideLifecycleService.cs:76](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:76>) / await ChangePassengerAsync( userId, rideId, bookingId, "pickup" ) [RideLifecycleService.cs:91](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:91>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [ride_lifecycle_service.dart:53](<D:/fyp/lib/services/ride_lifecycle_service.dart:53>) pickupPassenger — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverjourney.dart:981](<D:/fyp/lib/Screens/Driver/driverjourney.dart:981>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 96. POST `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/drop-off`

- Controller/action: [RideLifecycleController.cs:53](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:53>) RideLifecycleController.Dropoff.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId`.
- Request field contract: `int rideId, int bookingId`.
- Service execution: IRideLifecycleService.ChangePassengerAsync: Task<RideLifecycleDto> ChangePassengerAsync( int userId, int rideId, int bookingId, string action ) [IRideLifecycleService.cs:80](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:80>) / await ChangePassengerAsync( userId, rideId, bookingId, "arrive" ) [RideLifecycleService.cs:76](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:76>) / await ChangePassengerAsync( userId, rideId, bookingId, "pickup" ) [RideLifecycleService.cs:91](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:91>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [ride_lifecycle_service.dart:64](<D:/fyp/lib/services/ride_lifecycle_service.dart:64>) dropoffPassenger — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverjourney.dart:990](<D:/fyp/lib/Screens/Driver/driverjourney.dart:990>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 97. POST `/api/rides/{rideId:int}/lifecycle/bookings/{bookingId:int}/no-show`

- Controller/action: [RideLifecycleController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs:58>) RideLifecycleController.NoShow.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId`.
- Request field contract: `int rideId, int bookingId`.
- Service execution: IRideLifecycleService.ChangePassengerAsync: Task<RideLifecycleDto> ChangePassengerAsync( int userId, int rideId, int bookingId, string action ) [IRideLifecycleService.cs:80](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs:80>) / await ChangePassengerAsync( userId, rideId, bookingId, "arrive" ) [RideLifecycleService.cs:76](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:76>) / await ChangePassengerAsync( userId, rideId, bookingId, "pickup" ) [RideLifecycleService.cs:91](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:91>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideLifecycleDto { RideShareId: int; DriverUserId: int; DriverName: string?; DriverProfileImageUrl: string?; Vehicle: LifecycleVehicleDto?; RideMode: string; RideStatus: string; Origin: string; Destination: string; NextStopId: int?; NextStopType: string?; NextStopOrder: int?; CanCompleteDriverStop: bool; DepartureTime: DateTimeOffset?; StartedAt: DateTimeOffset?; CompletedAt: DateTimeOffset?; CancelledAt: DateTimeOffset?; RowVersion: byte[]; CanStart: bool; CanComplete: bool; CanCancel: bool; Passengers: List<PassengerLifecycleDto>; Events: List<RideEventDto> }`
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [ride_lifecycle_service.dart:75](<D:/fyp/lib/services/ride_lifecycle_service.dart:75>) markNoShow — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverjourney.dart:1052](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1052>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 98. GET `/api/matching/rider/{tripPlanId:int}/rides`

- Controller/action: [RideMatchingController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:35>) RideMatchingController.FindRides.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int tripPlanId,
            CancellationToken cancellationToken`.
- Request field contract: `int tripPlanId,
            CancellationToken cancellationToken`.
- Service execution: IRideMatchingService.FindRidesForRiderAsync: Task<RideMatchingResponseDto> FindRidesForRiderAsync( int userId, int tripPlanId, CancellationToken cancellationToken = default ) [IRideMatchingService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/IRideMatchingService.cs:8>) / Task<RideMatchingResponseDto> FindRidesForRiderAsync( int userId, int tripPlanId, CancellationToken cancellationToken = default) [RideMatchingService.cs:47](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/RideMatchingService.cs:47>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideMatchingResponseDto { CandidatesConsidered: int; CandidateLimitReached: bool; Matches: List<RideMatchDto> }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [matching_service.dart:15](<D:/fyp/lib/services/matching_service.dart:15>) findMatchingRides — request keys: path/query/delegated map; parsed keys: matches.
- Caller: [riderfindingride.dart:620](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:620>); [ridermatchingrides.dart:150](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:150>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 99. GET `/api/matching/driver/{rideId:int}/riders`

- Controller/action: [RideMatchingController.cs:58](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs:58>) RideMatchingController.FindRiders.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,
            CancellationToken cancellationToken`.
- Request field contract: `int rideId,
            CancellationToken cancellationToken`.
- Service execution: IRideMatchingService.FindRidersForDriverAsync: Task<RideMatchingResponseDto> FindRidersForDriverAsync( int userId, int rideId, CancellationToken cancellationToken = default ) [IRideMatchingService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/IRideMatchingService.cs:16>) / Task<RideMatchingResponseDto> FindRidersForDriverAsync( int userId, int rideId, CancellationToken cancellationToken = default) [RideMatchingService.cs:185](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/RideMatchingService.cs:185>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideMatchingResponseDto { CandidatesConsidered: int; CandidateLimitReached: bool; Matches: List<RideMatchDto> }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [driver_matching_service.dart:21](<D:/fyp/lib/services/driver_matching_service.dart:21>) findMatchingRiders — request keys: path/query/delegated map; parsed keys: matches.
- Caller: [driverliveresponses.dart:480](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:480>); [drivermatchingriders.dart:84](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:84>); [driverridereview.dart:689](<D:/fyp/lib/Screens/Driver/driverridereview.dart:689>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 100. GET `/api/messages/conversations`

- Controller/action: [RideMessagingController.cs:25](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:25>) RideMessagingController.GetConversations.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] int? beforeBookingId = null,
            [FromQuery] int take = 20`.
- Request field contract: `[FromQuery] int? beforeBookingId = null,
            [FromQuery] int take = 20`.
- Service execution: IRideMessagingService.GetConversationsAsync: Task<ConversationPageDto> GetConversationsAsync(int userId, int? beforeBookingId = null, int take = 20) [IMessagingService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs:8>) / Task<ConversationPageDto> GetConversationsAsync( int userId, int? beforeBookingId = null, int take = 20) [MessagingService.cs:32](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:32>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `ConversationPageDto { Items: List<ConversationDto>; NextBeforeBookingId: int? }`
- Return/projection source: `Ok( await _messaging.GetConversationsAsync(userId, beforeBookingId, take)));`.
- Flutter binding: [ride_message_service.dart:37](<D:/fyp/lib/services/ride_message_service.dart:37>) getConversations — request keys: path/query/delegated map; parsed keys: items.
- Caller: [conversations_screen.dart:237](<D:/fyp/lib/Screens/Common/conversations_screen.dart:237>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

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
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideMessagePageDto { RideShareId: int; BookingId: int; OtherUserId: int; CanSend: bool; Items: List<RideMessageDto>; HasMore: bool; NextBeforeId: int?; LastMessageId: int? }`
- Return/projection source: `Ok( await _messaging.GetMessagesAsync(userId, rideId, bookingId, beforeId, afterId, take)));`.
- Flutter binding: [ride_message_service.dart:87](<D:/fyp/lib/services/ride_message_service.dart:87>) getMessages — request keys: path/query/delegated map; parsed keys: items, canSend.
- Caller: [ridechat.dart:451](<D:/fyp/lib/Screens/Common/ridechat.dart:451>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 102. POST `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}`

- Controller/action: [RideMessagingController.cs:47](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:47>) RideMessagingController.Send.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId,
            [FromBody] SendRideMessageDto input`.
- Request field contract: `SendRideMessageDto { ClientMessageId: Guid?; MessageText: string }`.
- Service execution: IRideMessagingService.SendAsync: Task<RideMessageDto> SendAsync(int userId, int rideId, int bookingId, SendRideMessageDto input) [IMessagingService.cs:18](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs:18>) / Task<RideMessageDto> SendAsync(int userId, int rideId, int bookingId, SendRideMessageDto input) [MessagingService.cs:149](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:149>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideMessageDto { MessageId: int; ClientMessageId: Guid?; RideShareId: int; BookingId: int; SenderUserId: int; RecipientUserId: int; MessageText: string; SentAt: DateTimeOffset?; ReadAt: DateTimeOffset?; IsMine: bool }`
- Return/projection source: `Ok( await _messaging.SendAsync(userId, rideId, bookingId, input)));`.
- Flutter binding: [ride_message_service.dart:110](<D:/fyp/lib/services/ride_message_service.dart:110>) sendMessage — request keys: clientMessageId, messageText; parsed keys: messageId.
- Caller: [ridechat.dart:564](<D:/fyp/lib/Screens/Common/ridechat.dart:564>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 103. PATCH `/api/messages/rides/{rideId:int}/bookings/{bookingId:int}/read`

- Controller/action: [RideMessagingController.cs:56](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs:56>) RideMessagingController.MarkRead.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, int bookingId,
            [FromBody] MarkMessagesReadDto input`.
- Request field contract: `MarkMessagesReadDto { ThroughMessageId: int }`.
- Service execution: IRideMessagingService.MarkReadAsync: Task MarkReadAsync(int userId, int rideId, int bookingId, MarkMessagesReadDto input) [IMessagingService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/IMessagingService.cs:22>) / Task MarkReadAsync(int userId, int rideId, int bookingId, MarkMessagesReadDto input) [MessagingService.cs:276](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs:276>) / Task MarkReadAsync(int userId, int id) [INotificationService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:15>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent();`.
- Flutter binding: [ride_message_service.dart:140](<D:/fyp/lib/services/ride_message_service.dart:140>) markMessagesAsRead — request keys: throughMessageId; parsed keys: delegated/dynamic decode.
- Caller: [ridechat.dart:183](<D:/fyp/lib/Screens/Common/ridechat.dart:183>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 104. POST `/api/rides/{rideId:int}/tracking/navigation/process`

- Controller/action: [RideNavigationController.cs:25](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideNavigationController.cs:25>) RideNavigationController.Process.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId, CancellationToken cancellationToken`.
- Request field contract: `int rideId, CancellationToken cancellationToken`.
- Service execution: IRideNavigationService.ProcessAsync: Task<NavigationDto> ProcessAsync( int userId, int rideId, CancellationToken cancellationToken = default) [IRideNavigationService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideNavigationService.cs:8>) / Task<NavigationDto> ProcessAsync( int userId, int rideId, CancellationToken cancellationToken = default) [RideNavigationService.cs:55](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs:55>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `NavigationDto { RideShareId: int; RideMode: string; Status: string; HasFreshDriverLocation: bool; RouteId: Guid?; IsRouteUsable: bool; IsReroutingRequired: bool; ConsecutiveOffRoute: int; DistanceFromRouteMeters: double?; ProgressMeters: double?; RemainingDistanceMeters: double?; CalculatedAt: DateTimeOffset?; ProcessedGpsAt: DateTimeOffset?; ServerTime: DateTimeOffset; Route: RouteOptionDto?; Guidance: VisualGuidanceDto? }`
- Return/projection source: `Ok( await _navigation.ProcessAsync( userId, rideId, cancellationToken)));`.
- Flutter binding: [ride_navigation_service.dart:21](<D:/fyp/lib/services/ride_navigation_service.dart:21>) processNavigation — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driver_navigation_widget.dart:123](<D:/fyp/lib/widgets/driver_navigation_widget.dart:123>); [journey_live_map.dart:428](<D:/fyp/lib/widgets/journey_live_map.dart:428>) via JourneyMapDataService.loadDriverNavigation.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 105. GET `/api/rides/{rideId:int}/tracking/navigation`

- Controller/action: [RideNavigationController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideNavigationController.cs:35>) RideNavigationController.Get.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IRideNavigationService.GetAsync: Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [INotificationService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/INotificationService.cs:10>) / Task<NotificationPageDto> GetAsync(int userId, int? beforeId = null, int take = 30) [NotificationService.cs:69](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs:69>) / Task<PickupEtaDto> GetAsync(int userId, int rideId) [IPickupEtaService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IPickupEtaService.cs:13>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `NotificationPageDto { Items: List<NotificationDto>; NextBeforeId: int? }; PickupEtaDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; HasFreshDriverLocation: bool; NextStopId: int?; NextStopType: string?; NextBookingId: int?; CanCompleteDriverStop: bool; Passengers: List<PassengerPickupEtaDto> }`
- Return/projection source: `Ok( await _navigation.GetAsync(userId, rideId)));`.
- Flutter binding: [ride_navigation_service.dart:12](<D:/fyp/lib/services/ride_navigation_service.dart:12>) getNavigation — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driver_navigation_widget.dart:119](<D:/fyp/lib/widgets/driver_navigation_widget.dart:119>); [journey_live_map.dart:428](<D:/fyp/lib/widgets/journey_live_map.dart:428>) via JourneyMapDataService.loadDriverNavigation.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 106. GET `/api/ratings/bookings/{bookingId:int}/mine`

- Controller/action: [RideRatingsController.cs:27](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:27>) RideRatingsController.GetMyRatingStatus.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int bookingId`.
- Request field contract: `int bookingId`.
- Service execution: IRideRatingService.GetMyRatingStatusAsync: Task<RatingStatusDto?> GetMyRatingStatusAsync( int userId, int bookingId) [IRatingService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/IRatingService.cs:21>) / Task<RatingStatusDto?> GetMyRatingStatusAsync( int userId, int bookingId) [RatingService.cs:33](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/RatingService.cs:33>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RatingStatusDto { BookingId: int; ReviewerRole: string; ReviewedUserId: int; ReviewedUserName: string; CanRate: bool; AlreadyRated: bool; UnavailableReason: string?; FeedbackOptions: List<string>; MyRating: MySubmittedRatingDto? }`
- Return/projection source: `Ok(status);`.
- Flutter binding: [rating_service.dart:22](<D:/fyp/lib/services/rating_service.dart:22>) getMyRatingStatus — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverjourney.dart:252](<D:/fyp/lib/Screens/Driver/driverjourney.dart:252>); [riderjourney.dart:99](<D:/fyp/lib/Screens/Rider/riderjourney.dart:99>); [rating_sheet.dart:365](<D:/fyp/lib/widgets/rating_sheet.dart:365>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 107. POST `/api/ratings/bookings/{bookingId:int}`

- Controller/action: [RideRatingsController.cs:61](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs:61>) RideRatingsController.SubmitRating.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int bookingId,
        [FromBody] SubmitRideRatingDto request`.
- Request field contract: `SubmitRideRatingDto { Score: int; ReviewText: string?; FeedbackTags: List<string> }`.
- Service execution: IRideRatingService.SubmitRatingAsync: Task<SubmitRatingResult> SubmitRatingAsync( int userId, int bookingId, SubmitRideRatingDto request) [IRatingService.cs:26](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/IRatingService.cs:26>) / Task<SubmitRatingResult> SubmitRatingAsync( int userId, int bookingId, SubmitRideRatingDto request) [RatingService.cs:179](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/RatingService.cs:179>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `SubmitRatingResult { Outcome: SubmitRatingOutcome; Data: RatingStatusDto? }`
- Return/projection source: `StatusCode(500) };`.
- Flutter binding: [rating_service.dart:71](<D:/fyp/lib/services/rating_service.dart:71>) submitRating — request keys: score, reviewText, feedbackTags; parsed keys: delegated/dynamic decode.
- Caller: [rating_sheet.dart:313](<D:/fyp/lib/widgets/rating_sheet.dart:313>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 108. POST `/api/ride-requests`

- Controller/action: [RideRequestController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:37>) RideRequestController.Create.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] CreateRideRequestDto request,
            CancellationToken cancellationToken`.
- Request field contract: `CreateRideRequestDto { RideShareId: int; TripPlanId: int; RideRowVersion: byte[]; AcceptedPreferenceAgreement: Dictionary<int, bool>; MaximumAcceptedAmount: decimal? }`.
- Service execution: IRideRequestService.CreateAsync: Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default ) [IRideRequestService.cs:9](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:9>) / Task<RideRequestResponseDto> CreateAsync( int userId, CreateRideRequestDto request, CancellationToken cancellationToken = default) [RideRequestService.cs:73](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:73>) / Task<object> CreateAsync(int userId,int rideId,CreateJourneyShareDto input) [IRideSharingService.cs:4](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/IRideSharingService.cs:4>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideRequestResponseDto { RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; InitiatedByUserId: int; RecipientUserId: int; RequestType: string; Direction: string; PickupLocation: string; DropoffLocation: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; PickupRouteKm: decimal?; DropoffRouteKm: decimal?; RequestedSeats: int; LuggageBags: int; RequestStatus: string; RequestedAt: DateTimeOffset?; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanAccept: bool; CanReject: bool; CanCancel: bool }`
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [driver_invitation_service.dart:17](<D:/fyp/lib/services/driver_invitation_service.dart:17>) sendInvitation — request keys: rideShareId, tripPlanId, rideRowVersion, acceptedPreferenceAgreement; parsed keys: requestId, rideShareId, tripPlanId, requestType, direction, message; [matching_service.dart:42](<D:/fyp/lib/services/matching_service.dart:42>) sendRideRequest — request keys: path/query/delegated map; parsed keys: requestId, rideShareId, tripPlanId.
- Caller: [driverliveresponses.dart:836](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:836>); [drivermatchingriders.dart:235](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:235>); [ridermatchingrides.dart:566](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:566>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 109. GET `/api/ride-requests`

- Controller/action: [RideRequestController.cs:67](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:67>) RideRequestController.GetMyRequests.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromQuery] string? direction`.
- Request field contract: `[FromQuery] string? direction`.
- Service execution: IRideRequestService.GetMyRequestsAsync: Task<List<RideRequestResponseDto>> GetMyRequestsAsync( int userId ) [IRideRequestService.cs:16](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:16>) / Task<List<RideRequestResponseDto>> GetMyRequestsAsync(int userId) [RideRequestService.cs:417](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:417>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideRequestResponseDto { RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; InitiatedByUserId: int; RecipientUserId: int; RequestType: string; Direction: string; PickupLocation: string; DropoffLocation: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; PickupRouteKm: decimal?; DropoffRouteKm: decimal?; RequestedSeats: int; LuggageBags: int; RequestStatus: string; RequestedAt: DateTimeOffset?; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanAccept: bool; CanReject: bool; CanCancel: bool }`
- Return/projection source: `Ok(requests);`.
- Flutter binding: [driver_invitation_service.dart:60](<D:/fyp/lib/services/driver_invitation_service.dart:60>) getSentInvitations — request keys: path/query/delegated map; parsed keys: rideShareId, requestType, direction; [matching_service.dart:77](<D:/fyp/lib/services/matching_service.dart:77>) getOutgoingRequests — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode; [rider_activity_service.dart:51](<D:/fyp/lib/services/rider_activity_service.dart:51>) getMyRequests — request keys: path/query/delegated map; parsed keys: riderUserId; [ride_request_service.dart:15](<D:/fyp/lib/services/ride_request_service.dart:15>) getMyRequests — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode; [ride_request_service.dart:94](<D:/fyp/lib/services/ride_request_service.dart:94>) getIncomingRequests — request keys: path/query/delegated map; parsed keys: rideShareId, requestType, message.
- Caller: [driverliveresponses.dart:320](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:320>); [drivermatchingriders.dart:74](<D:/fyp/lib/Screens/Driver/drivermatchingriders.dart:74>); [ridermatchingrides.dart:637](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:637>); [riderfindingride.dart:462](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:462>); [ridermytrips.dart:849](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:849>); [driverincomingrequests.dart:63](<D:/fyp/lib/Screens/Driver/driverincomingrequests.dart:63>); [driverridereview.dart:594](<D:/fyp/lib/Screens/Driver/driverridereview.dart:594>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 110. GET `/api/ride-requests/{requestId:int}`

- Controller/action: [RideRequestController.cs:118](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:118>) RideRequestController.GetById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int requestId`.
- Request field contract: `int requestId`.
- Service execution: IRideRequestService.GetByIdAsync: await GetByIdAsync(userId, id) ) [BookingService.cs:584](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:584>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId) [BookingService.cs:597](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:597>) / Task<BookingResponseDto> GetByIdAsync( int userId, int bookingId ) [IBookingService.cs:21](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:21>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `BookingResponseDto { BookingId: int; RequestId: int; RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; BookingStatus: string; PickupLocation: string; DropoffLocation: string; ConfirmedAt: DateTimeOffset?; ScheduledPickupAt: DateTimeOffset?; PickupTime: DateTimeOffset?; DropoffTime: DateTimeOffset?; SeatNumbers: List<int>; PreferenceAgreement: Dictionary<int, bool>; EstimatedAmount: decimal?; MaximumAcceptedAmount: decimal?; LockedAmount: decimal?; CurrentAmount: decimal?; FinalAmount: decimal?; CalculationStatus: string?; Currency: string; CanCancel: bool }`
- Return/projection source: `Ok(request);`.
- Flutter binding: [ride_request_service.dart:39](<D:/fyp/lib/services/ride_request_service.dart:39>) getRequestById — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverriderequestdetails.dart:262](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:262>); [riderinvitationdetails.dart:385](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:385>); [riderrequeststatus.dart:479](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:479>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 111. GET `/api/ride-requests/{requestId:int}/preview`

- Controller/action: [RideRequestController.cs:139](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:139>) RideRequestController.Preview.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int requestId,
            CancellationToken cancellationToken`.
- Request field contract: `int requestId,
            CancellationToken cancellationToken`.
- Service execution: IRideRequestService.PreviewAsync: Task<RideMatchDto> PreviewAsync( int userId, int requestId, CancellationToken cancellationToken = default ) [IRideRequestService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:27>) / Task<RideMatchDto> PreviewAsync( int userId, int requestId, CancellationToken cancellationToken = default) [RideRequestService.cs:497](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:497>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideMatchDto { RideShareId: int; TripPlanId: int; DriverUserId: int; RiderUserId: int; DriverOrigin: string; DriverDestination: string; RiderOrigin: string; RiderDestination: string; Fare: FareQuoteDto?; DriverRouteDistanceKm: double; RiderReferenceDistanceKm: double; SharedDistanceKm: double; RouteOverlapPercent: double; DriverRouteRetentionPercent: double; PickupDistanceFromRouteMeters: double; DropOffDistanceFromRouteMeters: double; RideMode: string; TripMode: string; PickupRouteKm: double; DropOffRouteKm: double; ProposedRouteDistanceKm: double; TotalDetourKm: double; DriverDepartureTime: DateTimeOffset; EstimatedPickupAt: DateTimeOffset; EstimatedDropOffAt: DateTimeOffset; MatchScore: double; PreferenceAgreement: Dictionary<int, bool>; RideRowVersion: byte[] }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [ride_request_service.dart:67](<D:/fyp/lib/services/ride_request_service.dart:67>) getRequestPreview — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [driverriderequestdetails.dart:273](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:273>); [riderinvitationdetails.dart:408](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:408>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 112. PATCH `/api/ride-requests/{requestId:int}/reject`

- Controller/action: [RideRequestController.cs:162](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:162>) RideRequestController.Reject.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int requestId`.
- Request field contract: `int requestId`.
- Service execution: IRideRequestService.RejectAsync: Task RejectAsync( int userId, int requestId ) [IRideRequestService.cs:34](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:34>) / Task RejectAsync( int userId, int requestId) [RideRequestService.cs:597](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:597>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { message = "Ride request rejected successfully." });`.
- Flutter binding: [rider_activity_service.dart:129](<D:/fyp/lib/services/rider_activity_service.dart:129>) rejectInvitation — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode; [ride_request_service.dart:143](<D:/fyp/lib/services/ride_request_service.dart:143>) rejectRequest — request keys: path/query/delegated map; parsed keys: message.
- Caller: [ridermytrips.dart:644](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:644>); [driverriderequestdetails.dart:397](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:397>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 113. PATCH `/api/ride-requests/{requestId:int}/cancel`

- Controller/action: [RideRequestController.cs:186](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs:186>) RideRequestController.Cancel.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int requestId`.
- Request field contract: `int requestId`.
- Service execution: IRideRequestService.CancelAsync: Task CancelAsync(int userId, int bookingId) [BookingService.cs:743](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:743>) / Task CancelAsync( int userId, int bookingId ) [IBookingService.cs:27](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/IBookingService.cs:27>) / Task CancelAsync( int userId, int requestId ) [IRideRequestService.cs:40](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/IRideRequestService.cs:40>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { message = "Ride request cancelled successfully." });`.
- Flutter binding: [rider_activity_service.dart:111](<D:/fyp/lib/services/rider_activity_service.dart:111>) cancelRequest — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [ridermytrips.dart:629](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:629>); [riderrequeststatus.dart:495](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:495>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 114. POST `/api/rider/trip-plans`

- Controller/action: [RiderTripPlanController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:35>) RiderTripPlanController.CreateTripPlan.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] CreateTripPlanDto request`.
- Request field contract: `CreateTripPlanDto { Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; TripMode: string; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; Preferences: List<RidePreferenceInputDto> }`.
- Service execution: IRiderTripPlanService.CreateTripPlanAsync: Task<TripPlanResponseDto> CreateTripPlanAsync( int userId, CreateTripPlanDto request ) [IRiderTripPlanService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:8>) / Task<TripPlanResponseDto> CreateTripPlanAsync( int userId, CreateTripPlanDto request) [RiderTripPlanService.cs:48](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:48>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `TripPlanResponseDto { TripPlanId: int; UserId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; PlanStatus: string; TripMode: string; CreatedAt: DateTimeOffset?; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [rider_trip_plan_service.dart:12](<D:/fyp/lib/services/rider_trip_plan_service.dart:12>) createTripPlan — request keys: path/query/delegated map; parsed keys: tripPlanId, message, title.
- Caller: [ridertripplan.dart:742](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:742>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 115. GET `/api/rider/trip-plans`

- Controller/action: [RiderTripPlanController.cs:63](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:63>) RiderTripPlanController.GetMyTripPlans.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IRiderTripPlanService.GetMyTripPlansAsync: Task<List<TripPlanResponseDto>> GetMyTripPlansAsync( int userId ) [IRiderTripPlanService.cs:14](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:14>) / Task<List<TripPlanResponseDto>> GetMyTripPlansAsync(int userId) [RiderTripPlanService.cs:116](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:116>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `TripPlanResponseDto { TripPlanId: int; UserId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; PlanStatus: string; TripMode: string; CreatedAt: DateTimeOffset?; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(plans);`.
- Flutter binding: [rider_activity_service.dart:37](<D:/fyp/lib/services/rider_activity_service.dart:37>) getMyTrips — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode; [rider_trip_plan_service.dart:126](<D:/fyp/lib/services/rider_trip_plan_service.dart:126>) getMyTripPlans — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [ridermytrips.dart:836](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:836>); [ridertripplan.dart:823](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:823>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 116. GET `/api/rider/trip-plans/{tripPlanId:int}`

- Controller/action: [RiderTripPlanController.cs:80](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:80>) RiderTripPlanController.GetTripPlanById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int tripPlanId`.
- Request field contract: `int tripPlanId`.
- Service execution: IRiderTripPlanService.GetTripPlanByIdAsync: Task<TripPlanResponseDto?> GetTripPlanByIdAsync( int userId, int tripPlanId ) [IRiderTripPlanService.cs:19](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:19>) / Task<TripPlanResponseDto?> GetTripPlanByIdAsync( int userId, int tripPlanId) [RiderTripPlanService.cs:144](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:144>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `TripPlanResponseDto { TripPlanId: int; UserId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; PlanStatus: string; TripMode: string; CreatedAt: DateTimeOffset?; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(plan);`.
- Flutter binding: [riderfindingride.dart:443](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:443>) refresh — request keys: path/query/delegated map; parsed keys: tripPlanId, userId, bookingStatus, riderUserId, requestStatus, requestId; [riderrequeststatus.dart:346](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:346>) refresh — request keys: path/query/delegated map; parsed keys: requestId, riderUserId, direction, requestType, rideShareId, tripPlanId, requestStatus, bookingId, userId.
- Caller: [riderfindingride.dart:443](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:443>); [riderrequeststatus.dart:346](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:346>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 117. PUT `/api/rider/trip-plans/{tripPlanId:int}`

- Controller/action: [RiderTripPlanController.cs:109](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:109>) RiderTripPlanController.UpdateTripPlan.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int tripPlanId,
            [FromBody] CreateTripPlanDto request`.
- Request field contract: `CreateTripPlanDto { Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; TripMode: string; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; Preferences: List<RidePreferenceInputDto> }`.
- Service execution: IRiderTripPlanService.UpdateTripPlanAsync: Task<TripPlanResponseDto?> UpdateTripPlanAsync( int userId, int tripPlanId, CreateTripPlanDto request ) [IRiderTripPlanService.cs:25](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:25>) / Task<TripPlanResponseDto?> UpdateTripPlanAsync( int userId, int tripPlanId, CreateTripPlanDto request) [RiderTripPlanService.cs:170](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:170>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `TripPlanResponseDto { TripPlanId: int; UserId: int; Origin: string; Destination: string; Pickup: CoordinateDto?; DropOff: CoordinateDto?; DepartureWindowStart: DateTimeOffset?; DepartureWindowEnd: DateTimeOffset?; ExpiresAt: DateTimeOffset?; RequiredSeats: int; RiderLocationFlexibilityMeters: double?; LuggageBags: short; PlanStatus: string; TripMode: string; CreatedAt: DateTimeOffset?; Preferences: List<RidePreferenceInputDto> }`
- Return/projection source: `Ok(plan);`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 118. PATCH `/api/rider/trip-plans/{tripPlanId:int}/cancel`

- Controller/action: [RiderTripPlanController.cs:140](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:140>) RiderTripPlanController.CancelTripPlan.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int tripPlanId`.
- Request field contract: `int tripPlanId`.
- Service execution: IRiderTripPlanService.CancelTripPlanAsync: Task<bool> CancelTripPlanAsync( int userId, int tripPlanId ) [IRiderTripPlanService.cs:32](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:32>) / Task<bool> CancelTripPlanAsync( int userId, int tripPlanId) [RiderTripPlanService.cs:245](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:245>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { message = "Trip plan cancelled successfully." });`.
- Flutter binding: [rider_activity_service.dart:95](<D:/fyp/lib/services/rider_activity_service.dart:95>) cancelTrip — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [ridermytrips.dart:614](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:614>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 119. GET `/api/rider/trip-plans/smoking-preference`

- Controller/action: [RiderTripPlanController.cs:201](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:201>) RiderTripPlanController.GetSmokingPreference.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IRiderTripPlanService.GetSmokingPreferenceIdAsync: Task<int> GetSmokingPreferenceIdAsync() [IRiderTripPlanService.cs:23](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs:23>) / Task<int> GetSmokingPreferenceIdAsync() [RiderTripPlanService.cs:574](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:574>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { preferenceId = preferenceId });`.
- Flutter binding: [rider_trip_plan_service.dart:102](<D:/fyp/lib/services/rider_trip_plan_service.dart:102>) getSmokingPreferenceId — request keys: path/query/delegated map; parsed keys: preferenceId.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 120. PUT `/api/rides/{rideId:int}/tracking/sharing`

- Controller/action: [RideTrackingController.cs:36](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:36>) RideTrackingController.SetSharing.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,
            [FromBody] LocationSharingDto request`.
- Request field contract: `LocationSharingDto { BookingId: int?; Enabled: bool? }`.
- Service execution: IRideTrackingService.SetSharingAsync: Task<ParticipantLocationDto> SetSharingAsync( int userId, int rideId, LocationSharingDto request ) [IRideTrackingService.cs:8](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideTrackingService.cs:8>) / Task<ParticipantLocationDto> SetSharingAsync( int userId, int rideId, LocationSharingDto request) [RideTrackingService.cs:40](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:40>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `ParticipantLocationDto { UserId: int; BookingId: int?; ParticipantRole: string; TravelStatus: string; LocationSharingEnabled: bool; Latitude: decimal?; Longitude: decimal?; AccuracyMeters: decimal?; HeadingDegrees: short?; SpeedKmh: decimal?; RouteProgressKm: decimal?; CapturedAt: DateTimeOffset?; ReceivedAt: DateTimeOffset?; IsLocationStale: bool; IsAccurateForNavigation: bool }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [ride_tracking_service.dart:19](<D:/fyp/lib/services/ride_tracking_service.dart:19>) setSharing — request keys: bookingId, enabled; parsed keys: delegated/dynamic decode.
- Caller: [live_tracking_widget.dart:608](<D:/fyp/lib/widgets/live_tracking_widget.dart:608>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 121. POST `/api/rides/{rideId:int}/tracking/location`

- Controller/action: [RideTrackingController.cs:59](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:59>) RideTrackingController.UpdateLocation.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,
            [FromBody] LocationUpdateDto request`.
- Request field contract: `LocationUpdateDto { BookingId: int?; Latitude: decimal?; Longitude: decimal?; AccuracyMeters: decimal?; HeadingDegrees: short?; SpeedKmh: decimal?; CapturedAt: DateTimeOffset? }`.
- Service execution: IRideTrackingService.UpdateLocationAsync: Task<ParticipantLocationDto> UpdateLocationAsync( int userId, int rideId, LocationUpdateDto request ) [IRideTrackingService.cs:15](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideTrackingService.cs:15>) / Task<ParticipantLocationDto> UpdateLocationAsync( int userId, int rideId, LocationUpdateDto request) [RideTrackingService.cs:166](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:166>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `ParticipantLocationDto { UserId: int; BookingId: int?; ParticipantRole: string; TravelStatus: string; LocationSharingEnabled: bool; Latitude: decimal?; Longitude: decimal?; AccuracyMeters: decimal?; HeadingDegrees: short?; SpeedKmh: decimal?; RouteProgressKm: decimal?; CapturedAt: DateTimeOffset?; ReceivedAt: DateTimeOffset?; IsLocationStale: bool; IsAccurateForNavigation: bool }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [ride_tracking_service.dart:42](<D:/fyp/lib/services/ride_tracking_service.dart:42>) updateLocation — request keys: bookingId, latitude, longitude, accuracyMeters, capturedAt, headingDegrees, speedKmh; parsed keys: delegated/dynamic decode.
- Caller: [live_tracking_widget.dart:489](<D:/fyp/lib/widgets/live_tracking_widget.dart:489>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 122. GET `/api/rides/{rideId:int}/tracking`

- Controller/action: [RideTrackingController.cs:82](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideTrackingController.cs:82>) RideTrackingController.GetTracking.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId`.
- Request field contract: `int rideId`.
- Service execution: IRideTrackingService.GetTrackingAsync: Task<RideTrackingDto> GetTrackingAsync( int userId, int rideId ) [IRideTrackingService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/IRideTrackingService.cs:22>) / Task<RideTrackingDto> GetTrackingAsync( int userId, int rideId) [RideTrackingService.cs:317](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs:317>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RideTrackingDto { RideShareId: int; RideMode: string; RideStatus: string; ServerTime: DateTimeOffset; Driver: ParticipantLocationDto?; Riders: List<ParticipantLocationDto> }`
- Return/projection source: `Ok(result);`.
- Flutter binding: [ride_tracking_service.dart:67](<D:/fyp/lib/services/ride_tracking_service.dart:67>) getTracking — request keys: path/query/delegated map; parsed keys: rideShareId, riders.
- Caller: [live_participant_map.dart:132](<D:/fyp/lib/widgets/live_participant_map.dart:132>); [live_tracking_widget.dart:232](<D:/fyp/lib/widgets/live_tracking_widget.dart:232>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 123. GET `/api/routing/limits`

- Controller/action: [RoutingController.cs:22](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs:22>) RoutingController.GetLimits.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: _limits.GetEffectiveRiderFlexibilityMeters: .
- Declared return: `IActionResult`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(new { _limits.DefaultDriverDetourKm, _limits.MaximumDriverDetourKm, RiderLocationFlexibilityMeters = _limits.EffectiveRiderLocationFlexibilityMeters, _limits.MaximumRiderLocationFlexibilityMeters, EffectiveMaximumRiderLocationFlexibilityMeters = _limits.GetEffectiveRiderFlexibilityMeters(_limits.MaximumRiderLocationFlexibilityMeters), _limits.IndividualRiderFlexibilityEnabled, _limits.StopoverCorridorKm, _limits.MaximumStopoverCorridorKm, _limits.MaximumPlannedExtraPercent, _limits.MaximumPlannedExtraKm });`.
- Flutter binding: [rider_trip_plan_service.dart:58](<D:/fyp/lib/services/rider_trip_plan_service.dart:58>) getRoutingLimits — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode; [routing_service.dart:20](<D:/fyp/lib/services/routing_service.dart:20>) getLimits — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [ridertripplan.dart:248](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:248>); [driverroutestopover.dart:304](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:304>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 124. POST `/api/routing/routes`

- Controller/action: [RoutingController.cs:38](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs:38>) RoutingController.GetRoutes.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `[FromBody] RouteRequestDto request,
            CancellationToken cancellationToken`.
- Request field contract: `RouteRequestDto { Pickup: CoordinateDto?; Destination: CoordinateDto?; Stopovers: List<CoordinateDto?>?; BaselineRouteIndex: int; IncludeAlternatives: bool; IncludeSteps: bool }`.
- Service execution: PlannedStopRouteService.GetRoutesAsync: Task<List<GroupRouteDto>> GetRoutesAsync(int userId, int groupId) [GroupService.cs:462](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs:462>) / Task<List<GroupRouteDto>> GetRoutesAsync(int userId, int groupId) [IGroupService.cs:22](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/IGroupService.cs:22>) / Task<RouteResponseDto> GetRoutesAsync( RouteRequestDto request, CancellationToken cancellationToken = default ) [IRoutingService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/IRoutingService.cs:5>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `RouteResponseDto { StraightLineDistanceMeters: double; AlternativesRequested: bool; Routes: List<RouteOptionDto>; Waypoints: List<RouteWaypointDto> }; GroupRouteDto { GroupRouteId: int; GroupId: int }`
- Return/projection source: `Ok(result);`; `StatusCode(502, new { code = ex.Code, message = ex.Message });`; `StatusCode(503, new { message = "Routing engine is unavailable." });`; `StatusCode(504, new { message = "Routing request timed out." });`.
- Flutter binding: [routing_service.dart:101](<D:/fyp/lib/services/routing_service.dart:101>) getRoutes — request keys: pickup, destination, stopovers, baselineRouteIndex, includeAlternatives, includeSteps; parsed keys: delegated/dynamic decode.
- Caller: [saved_routes_screen.dart:209](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:209>); [driverhome.dart:222](<D:/fyp/lib/Screens/Driver/driverhome.dart:222>); [driverroutestopover.dart:908](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:908>); [riderfindingride.dart:366](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:366>); [riderhome.dart:824](<D:/fyp/lib/Screens/Rider/riderhome.dart:824>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 125. POST `/api/safety/rides/{rideId:int}/sos`

- Controller/action: [SafetyController.cs:11](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:11>) SafetyController.Sos.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,SosRequestDto input`.
- Request field contract: `SosRequestDto { ClientEventId: Guid; BookingId: int?; Note: string?; Latitude: double?; Longitude: double? }`.
- Service execution: IEmergencyService.SosAsync: Task<object> SosAsync(int userId,int rideId,SosRequestDto input) [EmergencyService.cs:38](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:38>) / Task<object> SosAsync(int userId,int rideId,SosRequestDto input) [IEmergencyService.cs:5](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/IEmergencyService.cs:5>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await service.SosAsync(id,rideId,input)):Unauthorized();`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 126. POST `/api/safety/rides/{rideId:int}/issues`

- Controller/action: [SafetyController.cs:13](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:13>) SafetyController.Report.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int rideId,IssueRequestDto input`.
- Request field contract: `IssueRequestDto { BookingId: int?; Title: string; Description: string }`.
- Service execution: IEmergencyService.ReportAsync: Task<object> ReportAsync(int userId,int rideId,IssueRequestDto input) [EmergencyService.cs:72](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:72>) / Task<object> ReportAsync(int userId,int rideId,IssueRequestDto input) [IEmergencyService.cs:6](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/IEmergencyService.cs:6>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await service.ReportAsync(id,rideId,input)):Unauthorized();`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 127. GET `/api/safety/issues`

- Controller/action: [SafetyController.cs:15](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs:15>) SafetyController.MyIssues.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: IEmergencyService.GetReportsAsync: Task<object> GetReportsAsync(int userId) [EmergencyService.cs:88](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs:88>) / Task<object> GetReportsAsync(int userId) [IEmergencyService.cs:7](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/IEmergencyService.cs:7>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `Ok(await service.GetReportsAsync(id)):Unauthorized();`.
- Flutter binding: No Flutter method found.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 128. GET `/api/profile/saved-locations`

- Controller/action: [SavedPlacesController.cs:26](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:26>) SavedPlacesController.Locations.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: ISavedPlacesService.Locations: Task<List<SavedLocation>> Locations(int userId) [SavedPlacesService.cs:59](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:59>) / Task<List<SavedLocation>> Locations(int userId) [SavedPlacesService.cs:68](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:68>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `SavedLocation { SavedLocationId: int; UserId: int; CreatedAt: DateTime; UpdatedAt: DateTime? }`
- Return/projection source: `Ok(await service.Locations(UserId));`.
- Flutter binding: [saved_places_service.dart:20](<D:/fyp/lib/services/saved_places_service.dart:20>) getSavedLocations — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [saved_locations_screen.dart:147](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:147>); [saved_route_form.dart:253](<D:/fyp/lib/Screens/Common/saved_route_form.dart:253>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 129. GET `/api/profile/saved-locations/{id:int}`

- Controller/action: [SavedPlacesController.cs:28](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:28>) SavedPlacesController.Location.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: ISavedPlacesService.Locations: Task<List<SavedLocation>> Locations(int userId) [SavedPlacesService.cs:59](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:59>) / Task<List<SavedLocation>> Locations(int userId) [SavedPlacesService.cs:68](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:68>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `SavedLocation { SavedLocationId: int; UserId: int; CreatedAt: DateTime; UpdatedAt: DateTime? }`
- Return/projection source: `Ok(row);`.
- Flutter binding: [saved_places_service.dart:30](<D:/fyp/lib/services/saved_places_service.dart:30>) getSavedLocation — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: No screen/widget caller.
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 130. POST `/api/profile/saved-locations`

- Controller/action: [SavedPlacesController.cs:35](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:35>) SavedPlacesController.CreateLocation.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `SavedLocationInput input`.
- Request field contract: `SavedLocationInput { Label: string; Address: string; Latitude: decimal; Longitude: decimal }`.
- Service execution: Controller/local resource response.
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [saved_places_service.dart:42](<D:/fyp/lib/services/saved_places_service.dart:42>) createSavedLocation — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [saved_location_form.dart:455](<D:/fyp/lib/Screens/Common/saved_location_form.dart:455>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 131. PUT `/api/profile/saved-locations/{id:int}`

- Controller/action: [SavedPlacesController.cs:37](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:37>) SavedPlacesController.UpdateLocation.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id, SavedLocationInput input`.
- Request field contract: `SavedLocationInput { Label: string; Address: string; Latitude: decimal; Longitude: decimal }`.
- Service execution: Controller/local resource response.
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [saved_places_service.dart:65](<D:/fyp/lib/services/saved_places_service.dart:65>) updateSavedLocation — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [saved_location_form.dart:446](<D:/fyp/lib/Screens/Common/saved_location_form.dart:446>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 132. DELETE `/api/profile/saved-locations/{id:int}`

- Controller/action: [SavedPlacesController.cs:49](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:49>) SavedPlacesController.DeleteLocation.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: ISavedPlacesService.DeleteLocation: Task<bool> DeleteLocation(int userId, int id) [SavedPlacesService.cs:63](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:63>) / Task<bool> DeleteLocation(int userId, int id) [SavedPlacesService.cs:125](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:125>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent() : NotFound();`.
- Flutter binding: [saved_places_service.dart:90](<D:/fyp/lib/services/saved_places_service.dart:90>) deleteSavedLocation — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [saved_locations_screen.dart:346](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:346>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 133. GET `/api/profile/saved-routes`

- Controller/action: [SavedPlacesController.cs:53](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:53>) SavedPlacesController.Routes.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `none`.
- Request field contract: `No body; route/query parameters only`.
- Service execution: ISavedPlacesService.Routes: Task<List<SavedRoute>> Routes(int userId) [SavedPlacesService.cs:60](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:60>) / Task<List<SavedRoute>> Routes(int userId) [SavedPlacesService.cs:70](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:70>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`
- Return/projection source: `Ok((await service.Routes(UserId)).Select(RouteView));`.
- Flutter binding: [saved_places_service.dart:105](<D:/fyp/lib/services/saved_places_service.dart:105>) getSavedRoutes — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [saved_routes_screen.dart:397](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:397>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 134. GET `/api/profile/saved-routes/{id:int}`

- Controller/action: [SavedPlacesController.cs:56](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:56>) SavedPlacesController.RouteById.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: ISavedPlacesService.Routes: Task<List<SavedRoute>> Routes(int userId) [SavedPlacesService.cs:60](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:60>) / Task<List<SavedRoute>> Routes(int userId) [SavedPlacesService.cs:70](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:70>).
- Declared return: `Task<IActionResult>`. Response DTO fields: `SavedRoute { SavedRouteId: int; UserId: int; RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; StopoversJson: string; CreatedAt: DateTime; UpdatedAt: DateTime? }`
- Return/projection source: `Ok(RouteView(row));`.
- Flutter binding: [saved_places_service.dart:115](<D:/fyp/lib/services/saved_places_service.dart:115>) getSavedRoute — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [saved_routes_screen.dart:150](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:150>); [saved_route_form.dart:246](<D:/fyp/lib/Screens/Common/saved_route_form.dart:246>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 135. POST `/api/profile/saved-routes`

- Controller/action: [SavedPlacesController.cs:63](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:63>) SavedPlacesController.CreateRoute.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `SavedRouteInput input`.
- Request field contract: `SavedRouteInput { RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; Stopovers: List<SavedPoint> }`.
- Service execution: Controller/local resource response.
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [saved_places_service.dart:127](<D:/fyp/lib/services/saved_places_service.dart:127>) createSavedRoute — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [saved_route_form.dart:713](<D:/fyp/lib/Screens/Common/saved_route_form.dart:713>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 136. PUT `/api/profile/saved-routes/{id:int}`

- Controller/action: [SavedPlacesController.cs:65](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:65>) SavedPlacesController.UpdateRoute.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id, SavedRouteInput input`.
- Request field contract: `SavedRouteInput { RouteName: string; Origin: string; Destination: string; OriginLatitude: decimal; OriginLongitude: decimal; DestinationLatitude: decimal; DestinationLongitude: decimal; Stopovers: List<SavedPoint> }`.
- Service execution: Controller/local resource response.
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: See linked action for delegated return value.
- Flutter binding: [saved_places_service.dart:157](<D:/fyp/lib/services/saved_places_service.dart:157>) updateSavedRoute — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [saved_route_form.dart:692](<D:/fyp/lib/Screens/Common/saved_route_form.dart:692>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 137. DELETE `/api/profile/saved-routes/{id:int}`

- Controller/action: [SavedPlacesController.cs:78](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs:78>) SavedPlacesController.DeleteRoute.
- Authentication: JWT; ownership/participant checks in service.
- Parameters/binding: `int id`.
- Request field contract: `int id`.
- Service execution: ISavedPlacesService.DeleteRoute: Task<bool> DeleteRoute(int userId, int id) [SavedPlacesService.cs:64](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:64>) / Task<bool> DeleteRoute(int userId, int id) [SavedPlacesService.cs:127](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs:127>).
- Declared return: `Task<IActionResult>`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `NoContent() : NotFound();`.
- Flutter binding: [saved_places_service.dart:190](<D:/fyp/lib/services/saved_places_service.dart:190>) deleteSavedRoute — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [saved_routes_screen.dart:596](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:596>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

### 138. GET `/api/tiles/{zoom:int}/{x:int}/{y:int}.pbf`

- Controller/action: [TilesController.cs:19](<D:/fyp_Humrah/fyp_Humrah/Controllers/TilesController.cs:19>) TilesController.GetTile.
- Authentication: Anonymous; refresh/recovery/share secret required where applicable.
- Parameters/binding: `int zoom, int x, int y`.
- Request field contract: `int zoom, int x, int y`.
- Service execution: IMapTileService.IsValidTile: bool IsValidTile(int zoom, int x, int y) [IMapTileService.cs:10](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/IMapTileService.cs:10>) / bool IsValidTile(int zoom, int x, int y) [MapTileService.cs:41](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/MapTileService.cs:41>); IMapTileService.GetTile: byte[]? GetTile(int zoom, int x, int y) [IMapTileService.cs:13](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/IMapTileService.cs:13>) / byte[]? GetTile(int zoom, int x, int y) [MapTileService.cs:56](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/MapTileService.cs:56>).
- Declared return: `IActionResult`. Response DTO fields: No uniquely named DTO inferred from this controller method; use the exact return/projection and service signature below. Dynamic response is not treated as a verified typed contract.
- Return/projection source: `File( tileData, "application/vnd.mapbox-vector-tile" );`.
- Flutter binding: [offline_map.dart:1](<D:/fyp/lib/widgets/offline_map.dart:1>) localStyle — request keys: path/query/delegated map; parsed keys: delegated/dynamic decode.
- Caller: [offline_map.dart:1](<D:/fyp/lib/widgets/offline_map.dart:1>).
- Runtime result: NOT TESTED; API ports unreachable. Static mapping does not prove JSON compatibility, authorization, database persistence or user-visible success.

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


## Non-controller transports

SignalR: /hubs/humrah, authenticated hub, RealtimeChanged hint; source resource mapping is in report 07. Static resources: /maps/styles/humrah-light.json, /maps/fonts/{fontstack}/{range}.pbf and /maps/sprites/sprite resources. These are not extra controller operations. /journey-share is an HTML viewer included in the 138 route operations.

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

