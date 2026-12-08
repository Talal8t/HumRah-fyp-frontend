# HumRah — Complete data-flow audit

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

## Shared request/return chain

Screen/action validation → module service → ProtectedApiService → ApiService → JWT/sub/sid + active session → controller/DTO → business service/validation → existing transaction and locks → EF/SQL → response DTO/JSON → parser → mounted/generation/session checks → setState/reload. Public tiles and the anonymous sharing viewer are documented exceptions to protected transport. GET refreshes once after401; writes preflight session identity and do not blindly replay uncertain mutations. Backend authorization and state checks remain authoritative.

New journey/group/safety/share/booking flows clear or reject old-session and background responses. Legacy cached profile screens require separate privacy verification. Route-shaped waypoint retirement never substitutes for passenger confirmation or a physical visit.

## Module 1 — Authentication and Registration

- Entry/actions: [loginscreen.dart](<D:/fyp/lib/Screens/Common/loginscreen.dart>), [profilesetup.dart](<D:/fyp/lib/Screens/Common/profilesetup.dart>), [forgot_password_screen.dart](<D:/fyp/lib/Screens/Common/forgot_password_screen.dart>), [splash.dart](<D:/fyp/lib/Screens/Common/splash.dart>), [choosemode.dart](<D:/fyp/lib/Screens/Common/choosemode.dart>).
- Client layer: [auth_service.dart](<D:/fyp/lib/services/auth_service.dart>), [session_service.dart](<D:/fyp/lib/services/session_service.dart>), [mode_service.dart](<D:/fyp/lib/services/mode_service.dart>).
- Controllers/business/DTO mapping: [AuthController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthController.cs>), [AuthSessionsController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/AuthSessionsController.cs>), [SignupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Signup/SignupService.cs>), [LoginService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Login/LoginService.cs>), [AuthSessionService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Authentication/Sessions/AuthSessionService.cs>). Exact routes/types in reports04–05.
- Chain: RegistrationDraft validation → signup/login/recovery → Identity/session services → account/session response → secure storage/mode navigation.
- Persistence: User, EmergencyContact, AuthSession, AuthRefreshToken, PasswordRecovery.
- Rules/transaction/locks: Password/contact validation; hashed opaque refresh/recovery secrets; sub+sid JWT/session binding; refresh rotation and revocation; write preflight; no device-session UI required.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: 106-test suite signup validation/auth primitives + live signup/JWT rejection/mode operations. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 2 — User Profile Management

- Entry/actions: [profilescreen.dart](<D:/fyp/lib/Screens/Common/profilescreen.dart>), [personalinformationscreen.dart](<D:/fyp/lib/Screens/Common/personalinformationscreen.dart>), [contact_information_screen.dart](<D:/fyp/lib/Screens/Common/contact_information_screen.dart>), [safety_security_screen.dart](<D:/fyp/lib/Screens/Common/safety_security_screen.dart>), [rider_preferences_screen.dart](<D:/fyp/lib/Screens/Rider/rider_preferences_screen.dart>).
- Client layer: [profile_service.dart](<D:/fyp/lib/services/profile_service.dart>).
- Controllers/business/DTO mapping: [ProfileController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/ProfileController.cs>), [ProfileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/UserManagement/Profile/ProfileService.cs>). Exact routes/types in reports04–05.
- Chain: Profile/menu/editor → field validation → profile API → owner-filtered service → persisted profile/preferences/contact DTO → refresh parent.
- Persistence: User, UserPreference, Preference, EmergencyContact.
- Rules/transaction/locks: JWT owner; supported fields only; normalised contacts; transaction/uniqueness checks; old profile cache lifetime remains unverified.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: SOURCE navigation: ProfileScreen → SafetySecurityScreen; home → SafetyCentreScreen; not device-clicked. Full subfeature limits are in report02.
- Gap: Secondary safety shortcut is a placeholder; legacy cached profile session lifetime is not runtime verified.

## Module 3 — Driver Verification and Vehicle Management

- Entry/actions: [driververification.dart](<D:/fyp/lib/Screens/Driver/driververification.dart>), [my_vehicles_screen.dart](<D:/fyp/lib/Screens/Driver/my_vehicles_screen.dart>), [vehicle_details_screen.dart](<D:/fyp/lib/Screens/Driver/vehicle_details_screen.dart>), [vehicle_documents_screen.dart](<D:/fyp/lib/Screens/Driver/vehicle_documents_screen.dart>), [driver_verification_status_screen.dart](<D:/fyp/lib/Screens/Driver/driver_verification_status_screen.dart>).
- Client layer: [driver_verification_service.dart](<D:/fyp/lib/services/driver_verification_service.dart>), [driver_vehicle_service.dart](<D:/fyp/lib/services/driver_vehicle_service.dart>), [driver_document_service.dart](<D:/fyp/lib/services/driver_document_service.dart>).
- Controllers/business/DTO mapping: [DriverVerificationController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVerificationController.cs>), [DriverVerificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Verification/DriverVerification/DriverVerificationService.cs>), [DriverVehiclesController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverVehiclesController.cs>), [DriverVehicleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/VehicleManagement/DriverVehicleService.cs>), [DriverDocumentService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/DriverDocuments/DriverDocumentService.cs>). Exact routes/types in reports04–05.
- Chain: Document/camera/file selection → multipart validation → verification/vehicle API → owner, eligibility and file checks → transactional rows/files → status/vehicle reload.
- Persistence: User, Vehicle, DriverDocument; private Testing file storage.
- Rules/transaction/locks: Local demo approval; no external authority; active verified owner vehicle, capacity and approved unexpired licence; private file ownership/path/MIME validation.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Fresh HTTP multipart demo approval + publication + capacity policy unit tests. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 4 — Offline Maps and Location Services

- Entry/actions: [driverhome.dart](<D:/fyp/lib/Screens/Driver/driverhome.dart>), [riderhome.dart](<D:/fyp/lib/Screens/Rider/riderhome.dart>), [driverroutestopover.dart](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart>), [offline_map.dart](<D:/fyp/lib/widgets/offline_map.dart>).
- Client layer: [location_service.dart](<D:/fyp/lib/services/location_service.dart>), [routing_service.dart](<D:/fyp/lib/services/routing_service.dart>), [map_style_service.dart](<D:/fyp/lib/services/map_style_service.dart>), [gps_service.dart](<D:/fyp/lib/services/gps_service.dart>).
- Controllers/business/DTO mapping: [TilesController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/TilesController.cs>), [MapTileService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/MapTile/MapTileService.cs>), [LocationsController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/LocationsController.cs>), [LocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/LocationSearch/LocationService.cs>), [RoutingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RoutingController.cs>), [PlannedStopRouteService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/PlannedStopRouteService.cs>), [OsrmRoutingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Routing/OsrmRoutingService.cs>). Exact routes/types in reports04–05.
- Chain: Location search or GPS → [lat,lon] DTO → SQLite/OSRM/local tile API → GeoJSON [lon,lat] → LatLng and MapLibre markers/route.
- Persistence: MBTiles and location SQLite; route geometry persisted on RideShare/GroupRoute.
- Rules/transaction/locks: Local infrastructure needs backend connectivity; no paid map provider; stop corridor and alternative route validation; actual Android renderer and permissions require a device.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: LIVE tiles/style/fonts/sprites/search/routing; route/coordinate unit tests. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 5 — Driver Ride Publication

- Entry/actions: [driverhome.dart](<D:/fyp/lib/Screens/Driver/driverhome.dart>), [driverroutestopover.dart](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart>), [drivervehicleseats.dart](<D:/fyp/lib/Screens/Driver/drivervehicleseats.dart>), [driverdeparturepreferences.dart](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart>), [driverridereview.dart](<D:/fyp/lib/Screens/Driver/driverridereview.dart>), [driverridedetails.dart](<D:/fyp/lib/Screens/Driver/driverridedetails.dart>), [drivermyrides.dart](<D:/fyp/lib/Screens/Driver/drivermyrides.dart>).
- Client layer: [driver_ride_service.dart](<D:/fyp/lib/services/driver_ride_service.dart>).
- Controllers/business/DTO mapping: [DriverRideController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs>), [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>). Exact routes/types in reports04–05.
- Chain: Planning screens → review inputs/cost → publish → trusted OSRM and eligibility/group checks → serial transaction and child rows → published/manage screen → permitted cancel.
- Persistence: RideShare, RideSeat, Stopover, JourneyPreference, Vehicle, DriverDocument, RideEvent.
- Rules/transaction/locks: User/Group/Ride locks; accepted-history guards; no frontend published editor; full PUT still violates final cancel/republish scope.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Fresh ordinary publication/matching API, group publication and vehicle/cost validations. Full subfeature limits are in report02.
- Gap: Published ride full PUT violates final no-edit rule (FIN-01).

## Module 6 — Rider Trip Planning

- Entry/actions: [ridertripplan.dart](<D:/fyp/lib/Screens/Rider/ridertripplan.dart>), [riderfindingride.dart](<D:/fyp/lib/Screens/Rider/riderfindingride.dart>), [ridermytrips.dart](<D:/fyp/lib/Screens/Rider/ridermytrips.dart>).
- Client layer: [rider_trip_plan_service.dart](<D:/fyp/lib/services/rider_trip_plan_service.dart>), [rider_activity_service.dart](<D:/fyp/lib/services/rider_activity_service.dart>).
- Controllers/business/DTO mapping: [RiderTripPlanController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs>), [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>). Exact routes/types in reports04–05.
- Chain: Trip inputs/preferences/flexibility → create POST → timing/coordinate/preference checks → persisted plan → matching/find screen → cancel or separate new plan.
- Persistence: RiderTripPlan, JourneyPreference, RideRequest, RideBooking, RideSeat.
- Rules/transaction/locks: Instant/scheduled timing; active/unexpired plans; atomic cancellation with request/booking lifecycle checks; remaining full PUT violates final scope.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Fresh scheduled plan and rider-flexibility request fixture; SQL read-back. Full subfeature limits are in report02.
- Gap: Persisted trip full PUT violates final no-edit rule (FIN-02).

## Module 7 — Ride Matching

- Entry/actions: [ridermatchingrides.dart](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart>), [driverliveresponses.dart](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart>).
- Client layer: [matching_service.dart](<D:/fyp/lib/services/matching_service.dart>), [driver_matching_service.dart](<D:/fyp/lib/services/driver_matching_service.dart>).
- Controllers/business/DTO mapping: [RideMatchingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMatchingController.cs>), [RideMatchingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RideMatching/RideMatchingService.cs>), [MatchingFilterService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/MatchingFilters/MatchingFilterService.cs>), [RouteMatchingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Matching/RouteMatching/RouteMatchingService.cs>). Exact routes/types in reports04–05.
- Chain: Find rides/riders → protected matching GET → visibility/filtering → ordered projections/overlap and real OSRM proposals → fare/agreement/RowVersion match DTO → cards.
- Persistence: RideShare, RiderTripPlan, RideSeat, RideBooking, RideRequest, JourneyPreference, GroupMembers.
- Rules/transaction/locks: Fresh driver/vehicle/time/group/seats/luggage/preferences and projected order; route-retention and bounded detour; no self/expired/cancelled match.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Both real OSRM matching directions + ordered projection/preference/corridor unit tests. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 8 — Ride Requests and Driver Invitations

- Entry/actions: [driverliveresponses.dart](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart>), [driverriderequestdetails.dart](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart>), [riderrequeststatus.dart](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart>), [riderinvitationdetails.dart](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart>).
- Client layer: [ride_request_service.dart](<D:/fyp/lib/services/ride_request_service.dart>), [driver_invitation_service.dart](<D:/fyp/lib/services/driver_invitation_service.dart>), [matching_service.dart](<D:/fyp/lib/services/matching_service.dart>).
- Controllers/business/DTO mapping: [RideRequestController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRequestController.cs>), [RideRequestService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs>). Exact routes/types in reports04–05.
- Chain: Request/invite consent → POST ride-requests → actor direction + fresh matching + RowVersion/locks → pending request/estimate/notification → list/preview refresh → accept/reject/cancel.
- Persistence: RideRequest, RideCostCalculation, Notification, RideShare, RiderTripPlan.
- Rules/transaction/locks: Driver never invents rider maximum; rider consent on request or invitation acceptance; history preserved; duplicate/stale/expired operations rejected; invitation POST ordinary timeout remains 10s.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: LIVE rider request + driver invitation + accepted consent/ceiling persistence. Full subfeature limits are in report02.
- Gap: Driver invitation POST uses10s; delayed-routing consequence not reproduced.

## Module 9 — Booking Management and Seat Allocation

- Entry/actions: [driverbookings.dart](<D:/fyp/lib/Screens/Driver/driverbookings.dart>), [ridermytrips.dart](<D:/fyp/lib/Screens/Rider/ridermytrips.dart>), [booking_details_screen.dart](<D:/fyp/lib/Screens/Common/booking_details_screen.dart>).
- Client layer: [booking_service.dart](<D:/fyp/lib/services/booking_service.dart>).
- Controllers/business/DTO mapping: [BookingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs>), [BookingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs>), [SeatAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/SeatAllocation/SeatAllocationService.cs>). Exact routes/types in reports04–05.
- Chain: Accept → consent + version → serial locks/fresh match → booking + seats + passenger stops + locked fare in one transaction → GET booking DTO → parsed lists/read-only details.
- Persistence: RideBooking, RideRequest, RideSeat, RideCostCalculation, Stopover, Notification.
- Rules/transaction/locks: Participant GET; validated relationship chain; current seat projection; session-bound details read; nullable values not invented; no booking editor.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: LIVE both acceptance directions and protected booking GET; SQL provider cancellation/seat protection; 11 Booking Details Flutter tests. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 10 — Ride Lifecycle

- Entry/actions: [driverjourney.dart](<D:/fyp/lib/Screens/Driver/driverjourney.dart>), [riderjourney.dart](<D:/fyp/lib/Screens/Rider/riderjourney.dart>).
- Client layer: [ride_lifecycle_service.dart](<D:/fyp/lib/services/ride_lifecycle_service.dart>).
- Controllers/business/DTO mapping: [RideLifecycleController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideLifecycleController.cs>), [RideLifecycleService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs>). Exact routes/types in reports04–05.
- Chain: Authoritative permission flags → action POST → participant/status/time/order checks under locks → state/events/fare/retirement persistence → returned state + REST/SignalR refresh.
- Persistence: RideShare, RideBooking, RideEvent, RideSeat, Stopover, RideNavigationState, RideCostCalculation.
- Rules/transaction/locks: RouteKm + StopoverId stable order; pickup/drop-off interleave; optional DriverStop cannot block passenger actions or terminal completion; no invented physical visit.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: 24 waypoint SQL scenarios plus live invitation journey and group two-passenger lifecycle. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 11 — Financial and Cost-Sharing Logic

- Entry/actions: [driverridereview.dart](<D:/fyp/lib/Screens/Driver/driverridereview.dart>), [driver_financial_summary_widget.dart](<D:/fyp/lib/widgets/driver_financial_summary_widget.dart>), [rider_fare_breakdown_widget.dart](<D:/fyp/lib/widgets/rider_fare_breakdown_widget.dart>), [booking_details_screen.dart](<D:/fyp/lib/Screens/Common/booking_details_screen.dart>).
- Client layer: [driver_ride_service.dart](<D:/fyp/lib/services/driver_ride_service.dart>), [booking_service.dart](<D:/fyp/lib/services/booking_service.dart>).
- Controllers/business/DTO mapping: [CostEstimationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs>), [CostAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostAllocation/CostAllocationService.cs>), [CostFinalizationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs>), [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>). Exact routes/types in reports04–05.
- Chain: Routed quote → accepted maximum → estimate row → acceptance lock → lifecycle recalculation → completion finalization → contribution/summary DTO → labelled UI.
- Persistence: RideShare, RideRequest, RideBooking, RideSeat, RideCostCalculation.
- Rules/transaction/locks: Fuel price/efficiency; occupancy includes driver + seats; route-segment occupancy; downward rider rounding; min(locked,maximum) ceiling; no actual unverified detour charge; no payment gateway.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Segment allocation unit tests; SQL fare preservation; LIVE group independent decimal formula and invitation final ceilings. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 12 — Live Tracking and Navigation

- Entry/actions: [driverjourney.dart](<D:/fyp/lib/Screens/Driver/driverjourney.dart>), [riderjourney.dart](<D:/fyp/lib/Screens/Rider/riderjourney.dart>), [live_tracking_widget.dart](<D:/fyp/lib/widgets/live_tracking_widget.dart>), [driver_navigation_widget.dart](<D:/fyp/lib/widgets/driver_navigation_widget.dart>), [pickup_eta_widget.dart](<D:/fyp/lib/widgets/pickup_eta_widget.dart>).
- Client layer: [gps_service.dart](<D:/fyp/lib/services/gps_service.dart>), [ride_tracking_service.dart](<D:/fyp/lib/services/ride_tracking_service.dart>), [ride_navigation_service.dart](<D:/fyp/lib/services/ride_navigation_service.dart>), [pickup_eta_service.dart](<D:/fyp/lib/services/pickup_eta_service.dart>), [journey_map_data_service.dart](<D:/fyp/lib/services/journey_map_data_service.dart>), [shared_realtime_service.dart](<D:/fyp/lib/services/shared_realtime_service.dart>).
- Controllers/business/DTO mapping: [RideTrackingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideTrackingService.cs>), [RideNavigationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/RideNavigationService.cs>), [PickupEtaService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideTracking/PickupEtaService.cs>). Exact routes/types in reports04–05.
- Chain: Foreground GPS with consent → capturedAt/accuracy → tracking POST → reliable fix/projection/progress → optional retirement/navigation/ETA → participant-limited REST DTO + hints → map.
- Persistence: RideLiveStatus, RideNavigationState, BookingPickupEstimate, RideEvent, Stopover.
- Rules/transaction/locks: GPS generation/session guards; freshness/accuracy; existing route progress; no manual driver-stop button; optional stops have no dwell; synthetic GPS is not physical driving.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Synthetic GPS HTTP + SQL provider reliable/unreliable progress and ETA tests; Flutter queue/session/GPS tests; physical GPS NOT TESTED. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 13 — Regular Commute Groups

- Entry/actions: [regular_groups_screen.dart](<D:/fyp/lib/Screens/Common/regular_groups_screen.dart>), [group_details_screen.dart](<D:/fyp/lib/Screens/Common/group_details_screen.dart>), [group_routes_screen.dart](<D:/fyp/lib/Screens/Common/group_routes_screen.dart>), [group_schedules_screen.dart](<D:/fyp/lib/Screens/Common/group_schedules_screen.dart>), [group_occurrences_screen.dart](<D:/fyp/lib/Screens/Common/group_occurrences_screen.dart>).
- Client layer: [group_service.dart](<D:/fyp/lib/services/group_service.dart>).
- Controllers/business/DTO mapping: [GroupsController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/GroupsController.cs>), [GroupService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupService.cs>), [GroupRideAccessService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs>). Exact routes/types in reports04–05.
- Chain: Group/member/route/schedule forms → protected API → creator/member checks and locks → groups/ordered templates/recurrence metadata → occurrence UTC projection → existing publication flow.
- Persistence: RideGroup, GroupMembers, GroupInvitation, GroupRoute, GroupRouteStop, GroupSchedule, RideShare, Notification.
- Rules/transaction/locks: User-ID invitations; PKT recurrence; unique scheduled offers; GroupOnly/GroupFirst/Public access; remove/leave/deactivate preserve accepted booking history.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Serialized 79-assertion live group workflow and persisted template/membership/occurrence data. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 14 — Safety and SOS

- Entry/actions: [safety_centre_screen.dart](<D:/fyp/lib/Screens/Common/safety_centre_screen.dart>), [ride_safety_sheet.dart](<D:/fyp/lib/widgets/ride_safety_sheet.dart>), [report_issue_sheet.dart](<D:/fyp/lib/widgets/report_issue_sheet.dart>).
- Client layer: [safety_service.dart](<D:/fyp/lib/services/safety_service.dart>).
- Controllers/business/DTO mapping: [SafetyController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/SafetyController.cs>), [EmergencyService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Emergency/EmergencyService.cs>). Exact routes/types in reports04–05.
- Chain: Safety sheet and stable UUID → consent/optional coordinates → SOS/issue POST → participant/state/idempotency checks → event/report persistence → truthful result/history UI.
- Persistence: RideEvent, IssueReport, EmergencyContact, RideShare, RideBooking.
- Rules/transaction/locks: No dispatch, calls or SMS; uncertain submission keeps retry identity; profile account-security screen remains separate.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Fresh SOS retry/issue/outsider checks and Flutter safety session/uncertainty tests. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 15 — Journey Sharing

- Entry/actions: [journey_sharing_sheet.dart](<D:/fyp/lib/widgets/journey_sharing_sheet.dart>), [safety_centre_screen.dart](<D:/fyp/lib/Screens/Common/safety_centre_screen.dart>).
- Client layer: [journey_sharing_service.dart](<D:/fyp/lib/services/journey_sharing_service.dart>).
- Controllers/business/DTO mapping: [JourneySharingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/JourneySharingController.cs>), [RideSharingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/RideSharing/RideSharingService.cs>). Exact routes/types in reports04–05.
- Chain: Duration/own-location selection → create share → hashed token row + fragment relativeUrl → copy local link → anonymous POST read → owner-only live location → revoke/expiry/terminal denial.
- Persistence: ShareRide, RideShare, RideBooking, RideLiveStatus.
- Rules/transaction/locks: No raw token in history; secret fragment removed in browser; no-store/no-referrer; network reachability warning; browser UI/clipboard not device tested.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Fresh shared-journey anonymous read/terminal denial + 8 Flutter sharing service tests. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 16 — Notifications

- Entry/actions: [notifications_screen.dart](<D:/fyp/lib/Screens/Common/notifications_screen.dart>), [notification_badge.dart](<D:/fyp/lib/widgets/notification_badge.dart>).
- Client layer: [notification_service.dart](<D:/fyp/lib/services/notification_service.dart>), [shared_realtime_service.dart](<D:/fyp/lib/services/shared_realtime_service.dart>).
- Controllers/business/DTO mapping: [NotificationController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/NotificationController.cs>), [NotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationService.cs>), [RideNotificationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/RideNotificationService.cs>), [NotificationDeliveryWorker.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Notifications/NotificationDeliveryWorker.cs>). Exact routes/types in reports04–05.
- Chain: Transactional domain notification → list/count/detail → ACK/read/read-all → user-scoped persistence → badge/list refresh; worker delivers hints when enabled.
- Persistence: Notification and linked RideRequest/RideBooking/RideShare/Group records.
- Rules/transaction/locks: Worker deliberately disabled in this Testing session; durable creation/read works; delivery/retry/expiry not claimed verified.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Durable rows/read/count/204 mark-all; worker OFF and actual push delivery NOT TESTED. Full subfeature limits are in report02.
- Gap: Delivery worker is off; actual push/retry/expiry not verified.

## Module 17 — Messaging

- Entry/actions: [conversations_screen.dart](<D:/fyp/lib/Screens/Common/conversations_screen.dart>), [ridechat.dart](<D:/fyp/lib/Screens/Common/ridechat.dart>).
- Client layer: [ride_message_service.dart](<D:/fyp/lib/services/ride_message_service.dart>), [shared_realtime_service.dart](<D:/fyp/lib/services/shared_realtime_service.dart>).
- Controllers/business/DTO mapping: [RideMessagingController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideMessagingController.cs>), [MessagingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Messaging/MessagingService.cs>). Exact routes/types in reports04–05.
- Chain: Chat input + stable clientMessageId → validated POST → participant check + lock/transaction → message + notification → cursor response → ordered/deduped bubbles → throughMessageId read receipt.
- Persistence: RideMessage, Notification, RideShare, RideBooking.
- Rules/transaction/locks: Per-sender UUID/content idempotency; private conversation; terminal read but no new send; polling/SignalR and session invalidation.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Fresh identical UUID retry persisted one message; outsider404; exact throughMessageId receipt204; unit validation tests. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 18 — Ratings and Feedback

- Entry/actions: [rating_sheet.dart](<D:/fyp/lib/widgets/rating_sheet.dart>), [driver_activity_ratings_screen.dart](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart>).
- Client layer: [rating_service.dart](<D:/fyp/lib/services/rating_service.dart>), [profile_activity_service.dart](<D:/fyp/lib/services/profile_activity_service.dart>).
- Controllers/business/DTO mapping: [RideRatingsController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RideRatingsController.cs>), [RatingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Common/Ratings/RatingService.cs>), [ProfileActivityService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs>). Exact routes/types in reports04–05.
- Chain: Completed booking → eligibility GET → score/tags/review POST → actor/target/completion/duplicate checks → Rating row → status/history refresh.
- Persistence: Rating, RideBooking, RideShare, User.
- Rules/transaction/locks: One rating per booking and rater; completed counterpart; 1–5 score; no external review or payment system.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Fresh completed booking both directions201, duplicate409, status200. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 19 — Saved Places and Routes

- Entry/actions: [saved_locations_screen.dart](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart>), [saved_location_form.dart](<D:/fyp/lib/Screens/Common/saved_location_form.dart>), [saved_routes_screen.dart](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart>), [saved_route_form.dart](<D:/fyp/lib/Screens/Common/saved_route_form.dart>).
- Client layer: [saved_places_service.dart](<D:/fyp/lib/services/saved_places_service.dart>).
- Controllers/business/DTO mapping: [SavedPlacesController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/SavedPlacesController.cs>), [SavedPlacesService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/SavedPlaces/SavedPlacesService.cs>). Exact routes/types in reports04–05.
- Chain: Owner location/route forms → coordinates/ordered stops validation → CRUD → saved rows → fresh list → driver route selection or rider trip prefill.
- Persistence: SavedLocation, SavedRoute (ordered stopovers JSON).
- Rules/transaction/locks: Saved records remain editable; reuse creates a new plan/ride, never edits a published/persisted commitment; ownership and stop-count/coordinate bounds.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: SavedPlace DTO coordinate/stop-count tests; no fresh saved-place CRUD workflow. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Module 20 — Activity and History

- Entry/actions: [drivermyrides.dart](<D:/fyp/lib/Screens/Driver/drivermyrides.dart>), [ridermytrips.dart](<D:/fyp/lib/Screens/Rider/ridermytrips.dart>), [driver_activity_ratings_screen.dart](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart>), [driver_ride_history_screen.dart](<D:/fyp/lib/Screens/Driver/driver_ride_history_screen.dart>), [booking_details_screen.dart](<D:/fyp/lib/Screens/Common/booking_details_screen.dart>).
- Client layer: [driver_ride_service.dart](<D:/fyp/lib/services/driver_ride_service.dart>), [rider_activity_service.dart](<D:/fyp/lib/services/rider_activity_service.dart>), [profile_activity_service.dart](<D:/fyp/lib/services/profile_activity_service.dart>), [booking_service.dart](<D:/fyp/lib/services/booking_service.dart>).
- Controllers/business/DTO mapping: [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>), [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>), [ProfileActivityService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/ProfileActivity/ProfileActivityService.cs>), [BookingService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs>). Exact routes/types in reports04–05.
- Chain: History tabs/list → owner GET → linked status/amount/current seats projection → honest labels and detail/journey-summary navigation.
- Persistence: RideShare, RiderTripPlan, RideBooking, RideRequest, RideCostCalculation, Rating, RideSeat.
- Rules/transaction/locks: No physical deletion of cancelled/accepted history; released seats are current allocation, never reconstructed invented history; estimates/current/final labelled separately.
- Return: response parsing → current-session/generation checks where implemented → consuming screen state/reload. Realtime hints trigger authoritative REST refresh.
- Verification: Live activity/booking reads and completed contribution persistence; current seat labels source-reviewed. Full subfeature limits are in report02.
- Gap: No required connection defect confirmed in traced/executed paths; unexecuted branches remain NOT VERIFIED.

## Recent Booking Details field flow

| Server source | JSON contract | Flutter handling | Safeguard |
| --- | --- | --- | --- |
| RideBooking + owner/participant-qualified ride | bookingId,rideShareId,driverUserId,riderUserId | getBookingById IDs checked; detail rows | Wrong identity rejected; outsider404 |
| Frozen RideRequest locations | pickupLocation,dropoffLocation | locationRow/readText | No edit or guessed endpoints |
| Current RideSeat.BookingId association | seatNumbers | readSeats/current-allocation labels | Released seats never presented as original seats |
| Nullable RideCostCalculation decimal amounts | estimatedAmount,maximumAcceptedAmount,lockedAmount,currentAmount,finalAmount | readMoney; labels distinguish estimate/current/final | Null remains unavailable; ceilings server-owned |
| Nullable UTC timestamps | confirmedAt,scheduledPickupAt,pickupTime,dropoffTime | JourneyState.utcDate → PKT display | Missing remains unavailable |
| Recorded agreement JSON | preferenceAgreement | Dictionary IDs/bools displayed honestly | No invented preference names |
| Lifecycle-derived cancellation predicate | canCancel | Existing parent cancellation UI remains separate | Backend revalidates; detail page read-only |
