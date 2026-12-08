# HumRah — Final feature completion implementation
Date: 8 Dec 2026 (Asia/Karachi)
Repositories: D:/fyp and D:/fyp_Humrah

## Result
Implemented the requested invitation data correction, offline route selection/previews, compact group and matching layouts, Home notification bells, drawer cleanup, Safety navigation and conservative server-authoritative ride expiry. Basic verification is complete; full API, multi-user and physical-device regression remains pending.

The current local work was inspected and retained. Figma reference mnCxDaZi5p1kfcy9guvzRk was read for Group Details, Regular Groups, Saved Routes and Rider Matching. The two described problem screenshots were not attached as image files; their written descriptions were used. Existing Flutter components, icons and AppColors were reused.

## Problems and corrections
- Driver invitations skipped cost-estimate persistence because estimate creation was inside the rider-initiated branch. Outgoing requests consequently had no saved estimate. Both paths now save the authoritative matching quote in their existing transaction. Driver invitations have Estimated status and no accepted maximum, locked amount, current amount or final amount. Rider acceptance updates that same provisional row with explicit consent, then the existing LockAsync locks the latest valid quote. Fare mathematics is unchanged.
- Outgoing DTOs lacked participant names and booking association. Authorized request reads now return only the actual rider/driver display names and an actual associated booking ID.
- Saved and group route forms already supported local search, but lacked map selection and a validated road preview. Both now reuse OfflineMap, LocationService and RoutingService; saving requires a successful preview for the exact current coordinate sequence. Generation and session checks discard stale results. The validation key captured by the rendered preview prevents an older response validating newer points.
- Lists use a lightweight drawing of actual OSRM geometry rather than multiple embedded native maps. Opening a route displays one interactive offline map with origin, destination and ordered stopover markers. Distance/duration are OSRM results. Reverse geocoding labels the tapped coordinate without replacing it. If no local address exists, the user supplies a name; a drivable route is still required.
- Group Details now has an information card, member count/role, responsive action grid, compact member preview and secondary management section. Receiver names are returned for authorized pending group invitations. Existing removal, invitation, chat and post-ride invitation workflows remain.
- Weekly schedule clocks remain PKT TimeOnly values. Next departure is derived server-side from active status, weekday mask and effective dates. No occurrence or ride is created automatically.
- Shared Home headers now accept an optional trailing action. Only Driver/Rider Home use the notification bell. The authoritative unread-count endpoint is reused, including totals above one notification page.
- Drawer equivalents of Find Ride, My Rides, Upcoming Rides, Settings and FAQs were removed; underlying screens and other entry points remain.
- Empty or Coming Soon Safety callbacks now open the existing Safety Centre through shared session-bound navigation. Existing save/upload guards are retained. Navigation pushes a page, preserving the preceding form and its back protections. Journey Safety sheets and emergency/SOS/share authorization and consent code are unchanged.
- Affected response readers now decode UTF-8 bytes, including shared private-chat JSON readers and API error messages. Existing JourneyState UTC parsing is reused for display. PKT schedule fields avoid a second device-timezone conversion. Matching cards expose passenger locations, departure and contribution information; technical route details are expandable.
- Sent Invitations show actual names/initials, seats, status, saved estimate, proposed maximum, shared distance and authoritative timestamps. Details distinguish accepted maximum, locked/current/final amounts when present. Withdrawal confirms, calls the existing PATCH once, and reconciles uncertain results through GET. View Booking appears only for a real booking ID. Counters distinguish loading, retrieval failure, closed matching and not-yet-checked matching from zero.

## Backend methods and contracts
All paths below are relative to D:/fyp_Humrah.

| File | Modified/new methods or DTO members |
| --- | --- |
| fyp_Humrah/Services/CostSharing/CostFinalization/ICostFinalizationService.cs | CreateEstimateAsync: accepted maximum is nullable internally |
| fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs | CreateEstimateAsync: provisional driver estimate and same-row consent update |
| fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs | CreateAsync, GetByIdAsync, ChangeStatusAsync, MapResponse; new ReadRequestExpiry and ReadQuotedMaximum |
| fyp_Humrah/DTOs/RideRequest/RideRequestResponseDto.cs | RiderName, DriverName, BookingId, ExpiresAt, MaximumAmount, SharedDistanceKm |
| fyp_Humrah/DTOs/Groups/GroupDtos.cs | GroupInvitationDto.ReceiverName; GroupRouteDto.IsActive; GroupScheduleDto.IsActive and NextDepartureUtc |
| fyp_Humrah/Services/Groups/GroupService.cs | GetInvitationsAsync, MapInvitationAsync, MapInvitation, MapRouteAsync, MapSchedule, GetOccurrencesAsync; new NextScheduleDepartureUtc and ScheduleDepartureUtc |
| fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs | ExpireUnstartedAsync |
| fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs | new ShouldExpireUnbooked and ExpireUnstartedAsync; StartRideAsync and GetStateAsync permission consistency |
| fyp_Humrah/Services/Common/Notifications/NotificationDeliveryWorker.cs | ExecuteAsync: reuse the existing periodic scan with a separate scoped lifecycle instance |
| fyp_Humrah/Services/Common/Notifications/RideNotificationService.cs | RequestAsync expiry wording; new RideExpiredAsync |

No REST endpoint was added or removed. Additions are response-only fields on existing ride-request and group endpoints. Existing PATCH /api/ride-requests/{id}/cancel is reused. Pending request cancellation/rejection also checks effective server-time expiry. Existing POST /api/ride-requests request shape and explicit rider maximum-consent requirements remain.

MaximumAmount is the saved quote's proposed ceiling; MaximumAcceptedAmount remains the rider's consent. They are separate fields. No outgoing pickup ETA was invented: an authoritative persisted estimated-pickup timestamp is not part of that existing request contract.

RideExpired is a new notification classification handled by Notifications screen navigation. No RideEvent event type was introduced.

## Ride expiry policy
The existing matching/request/acceptance cutoff is the published DepartureTime, including the existing instant departure calculation. No extra grace interval was invented.
- At or after departure, a Scheduled ride without Confirmed, Arrived or PickedUp bookings can transition to Expired.
- Pending requests/invitations on overdue Scheduled rides become Expired. History and provisional calculation records remain.
- Scheduled rides with active confirmed obligations are not automatically cancelled or expired. They remain on their existing start/cancel workflow, including existing late-start behavior. They cannot attract new matches or acceptance after the existing departure cutoff.
- InProgress, Completed, Cancelled and already Expired rides do not expire again. Unbooked overdue starts are rejected even before the periodic status update; lifecycle CanStart uses the same predicate.
- Processing uses server UTC, the existing ordered resource coordinator, SQL row locks and Serializable transactions. Keys and eligibility are rechecked under locks. A competing participant change defers processing. Each scan handles up to 100 candidates.
- The existing notification worker performs the scan about every 30 seconds when Notifications:WorkerEnabled is enabled (default). Read-only deployments that deliberately disable this worker do not persist background expiry; existing matching/acceptance cutoffs and the start guard still apply.
- Expiry does not change seats, accepted/locked fares, original route commitments or physical-stop history. Durable expiry notifications are saved in the transaction; existing Lifecycle hints follow commit. Driver Live Responses and Rider My Trips already subscribe to Lifecycle and RideRequests.
- Existing active-status filters omit persisted Expired rides; My Rides/history retain them. Group occurrence/duplicate-offer queries already use explicit Scheduled/InProgress/Completed filters and need no rewrite.

An automatic terminal policy for overdue booked rides would require a separate owner decision about booking cancellation and financial settlement. That policy has deliberately not been invented here.

## Notification and Safety synchronization
NotificationBadge uses GET /api/notifications/unread-count, hides zero/unavailable counts and shows 99+ above 99. It refreshes on Notifications hints, resume, return from Notifications, successful read/read-all and session changes, with a 30-second foreground fallback. An in-flight request is coalesced with queued refreshes. Session changes immediately clear the old count; response/session checks reject stale data. Token rotation within the same session does not reset the badge.

Safety remains in the drawer and on both active journey screens. Placeholder header callbacks delegate to HumRahTopBar.openSafetyCentre; existing screen busy guards prevent leaving during writes. SOS still records the existing incident only: it does not automatically contact police, emergency services or SMS recipients.

## Verification actually executed
| Check | Result |
| --- | --- |
| dotnet build D:/fyp_Humrah/fyp_Humrah/fyp_Humrah.csproj -c Release --no-restore | PASS, exit 0, zero errors; 2 existing warnings (scaffold connection warning and nullable driver-verification warning) |
| Focused backend tests, Release, no restore | PASS, exit 0: 16 passed, 0 failed |
| dart format on all 55 changed Dart files | PASS, exit 0; subsequent additions/reader edits formatted as well |
| flutter test --no-pub test/final_feature_completion_test.dart test/booking_details_service_test.dart test/jorney_time_display_test.dart | PASS, exit 0: 26 passed, 0 failed |
| flutter analyze --no-pub | Zero errors; exit 1 because 29 existing findings remain: 1 unused-element warning and 28 informational lints |
| UTF-8 validity and suspicious mojibake scan of changed source/test files | PASS; no invalid UTF-8 or suspicious mojibake found |
| Git scope/history | Both HEADs unchanged; no unexpected new source modifications outside the task inventory |
| git diff --check | Frontend PASS; backend reports pre-existing trailing whitespace in Program.cs line 205, which this task did not modify |

Backend filter: FullyQualifiedName~FeatureTimingTests|FullyQualifiedName~InvitationEstimateProviderTests.
The guarded runner loaded the existing DPAPI test connection and verified DB_NAME=fyp_Humrah_Test, ORIGINAL_LOGIN=humrah_test_user, no main-database access and no sysadmin/db_owner role before testing. All three financial provider fixtures run inside transactions and roll back. Main database records were not modified. The main database was queried read-only for relevant schema constraints.

The 16 backend cases cover 8 expiry predicate boundaries/statuses, 5 PKT/effective-date schedule cases and 3 SQL-backed financial cases. SQL cases verify provisional null consent/locked/current/final amounts, authorized rider identity and quote DTO fields, same-row acceptance/locking, required rider consent, and rejection of locking without consent or changing the journey snapshot.

The 26 Flutter cases include existing booking/time regressions and 12 new cases: authoritative unread total, read invalidation, failed read-all behavior, invitation Unicode, uncertain withdrawal, direct/nested route coordinates, invalid coordinates, PKT display, session notifications, compact header compatibility, retained unsaved form across Safety navigation, and private-chat Unicode. Widget tests do not constitute a real emergency, server-authentication or physical-device test.

Intermediate failures were corrected and rerun: the SQL DTO assertion exposed an omitted proposed-maximum projection; the first new write tests lacked the pre-write /api/Auth/me mock. Earlier build/analysis also caught and corrected a route DTO assignment and Dart Path import conflict.

Backend TRX: D:/fyp_Humrah/tests/.local/final-feature-results/final-feature-focused.trx.
Detailed Flutter logs are retained in the local final-feature-work evidence folder used during this implementation.

## Database and preservation
No migrations, tables, columns, constraints, indexes or schemas were changed. No SQL change script is required. Read-only SQL inspection found only the existing RideMode check on RideShare and no status/event/type check on the inspected RideShare, RideEvent and Notification tables. Expired fits the existing string status storage; the nullable cost columns already support provisional estimates.

JWT, authorization, TestEnvironmentGuard, transactions, concurrency protection, matching algorithms, fare mathematics, seat allocation, route commitments, existing waypoint corrections and recently added group chat were retained. Startup schema guard invocations and existing guard classes were not changed. No dependencies were upgraded, and nothing was committed or pushed.

## Limitations and pending runtime checks
- Older invitations with no saved quote were not backfilled or repriced. They show an explanation; the rider's existing fresh acceptance preview remains authoritative.
- Live HTTP creation/acceptance/withdrawal, concurrent start/acceptance/expiry, worker idempotence across multiple instances, and full financial/group/journey regression are NOT TESTED in this round. The shared predicates and SQL cost service were tested; that is not a claim of full lifecycle execution.
- Multi-device notification counts, logout/account changes across browser tabs, SignalR disconnect/reconnect and push timing need runtime verification.
- MapLibre transitions, native-view memory, local tile coverage, reverse-geocoder coverage and route preview/save/use on real Android and Web devices remain NOT TESTED. No online map dependency was added.
- Safety service authorization, emergency contacts, SOS, real sharing consent, link expiry/revocation and live tracking were preserved by inspection; those real-service/device scenarios were not rerun.
- Detailed full Flutter/backend suites and Android/Web release builds were deferred as requested.
- The remaining analyzer warning/lints and pre-existing Program.cs whitespace are reported, not silently claimed clean.
- No API was started or restarted during this task. Restart the backend from the updated source before manual integration checks; an already running Debug process can still serve its older DLL.

## Exact files for this task
The inventory below excludes unrelated Git changes that already existed when this work started. All existing local work was retained. In addition to these 67 source/test files, this report is new.

### D:/fyp

- MODIFIED: lib/models/journey_state.dart
- MODIFIED: lib/Screens/Common/account_verification_screen.dart
- MODIFIED: lib/Screens/Common/add_change_phone_screen.dart
- MODIFIED: lib/Screens/Common/add_edit_emergency_contact_screen.dart
- MODIFIED: lib/Screens/Common/change_email_screen.dart
- MODIFIED: lib/Screens/Common/change_password_screen.dart
- MODIFIED: lib/Screens/Common/contact_information_screen.dart
- MODIFIED: lib/Screens/Common/edit_personal_information_screen.dart
- MODIFIED: lib/Screens/Common/emergency_contacts_screen.dart
- MODIFIED: lib/Screens/Common/group_details_screen.dart
- MODIFIED: lib/Screens/Common/group_occurrences_screen.dart
- MODIFIED: lib/Screens/Common/group_route_form.dart
- MODIFIED: lib/Screens/Common/group_routes_screen.dart
- MODIFIED: lib/Screens/Common/group_schedules_screen.dart
- MODIFIED: lib/Screens/Common/notifications_screen.dart
- MODIFIED: lib/Screens/Common/personalinformationscreen.dart
- MODIFIED: lib/Screens/Common/profilescreen.dart
- MODIFIED: lib/Screens/Common/regular_groups_screen.dart
- MODIFIED: lib/Screens/Common/safety_security_screen.dart
- MODIFIED: lib/Screens/Common/saved_route_form.dart
- MODIFIED: lib/Screens/Common/saved_routes_screen.dart
- MODIFIED: lib/Screens/Driver/add_edit_vehicle_screen.dart
- MODIFIED: lib/Screens/Driver/driver_activity_ratings_screen.dart
- MODIFIED: lib/Screens/Driver/driver_document_photo_screen.dart
- MODIFIED: lib/Screens/Driver/driver_documents_screen.dart
- MODIFIED: lib/Screens/Driver/driver_ride_history_screen.dart
- MODIFIED: lib/Screens/Driver/driver_verification_status_screen.dart
- MODIFIED: lib/Screens/Driver/driverdeparturepreferences.dart
- MODIFIED: lib/Screens/Driver/driverhome.dart
- MODIFIED: lib/Screens/Driver/driverliveresponses.dart
- MODIFIED: lib/Screens/Driver/drivermyrides.dart
- MODIFIED: lib/Screens/Driver/driverridereview.dart
- MODIFIED: lib/Screens/Driver/driverroutestopover.dart
- MODIFIED: lib/Screens/Driver/drivervehicleseats.dart
- MODIFIED: lib/Screens/Driver/driving_preferences_screen.dart
- MODIFIED: lib/Screens/Driver/edit_driving_preferences_screen.dart
- MODIFIED: lib/Screens/Driver/my_vehicles_screen.dart
- MODIFIED: lib/Screens/Driver/vehicle_details_screen.dart
- MODIFIED: lib/Screens/Driver/vehicle_documents_screen.dart
- MODIFIED: lib/Screens/Driver/vehicle_photos_screen.dart
- MODIFIED: lib/Screens/Rider/riderhome.dart
- MODIFIED: lib/Screens/Rider/ridermatchingrides.dart
- MODIFIED: lib/services/booking_service.dart
- MODIFIED: lib/services/driver_ride_service.dart
- MODIFIED: lib/services/matching_service.dart
- MODIFIED: lib/services/notification_service.dart
- MODIFIED: lib/services/ride_message_service.dart
- MODIFIED: lib/services/ride_request_service.dart
- MODIFIED: lib/services/session_service.dart
- MODIFIED: lib/widgets/drawer.dart
- MODIFIED: lib/widgets/notification_badge.dart
- NEW: lib/widgets/offline_location_picker.dart
- NEW: lib/widgets/offline_route_preview.dart
- MODIFIED: lib/widgets/topbar.dart
- NEW: test/final_feature_completion_test.dart

### D:/fyp_Humrah

- MODIFIED: fyp_Humrah/DTOs/Groups/GroupDtos.cs
- MODIFIED: fyp_Humrah/DTOs/RideRequest/RideRequestResponseDto.cs
- MODIFIED: fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs
- MODIFIED: fyp_Humrah/Services/Common/Notifications/NotificationDeliveryWorker.cs
- MODIFIED: fyp_Humrah/Services/Common/Notifications/RideNotificationService.cs
- MODIFIED: fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs
- MODIFIED: fyp_Humrah/Services/CostSharing/CostFinalization/ICostFinalizationService.cs
- MODIFIED: fyp_Humrah/Services/Groups/GroupService.cs
- MODIFIED: fyp_Humrah/Services/RideManagement/RideLifecycle/IRideLifecycleService.cs
- MODIFIED: fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs
- NEW: tests/HumRah.Tests/Completion/FeatureTimingTests.cs
- NEW: tests/HumRah.Tests/Completion/InvitationEstimateProviderTests.cs

## Frontend method scope

- DriverLiveResponses: formatDateTime, identity, sentCard, openSentInvitation and tab/count presentation.
- GroupRouteForm and SavedRouteForm: chooseOnMap, routePreviewKey, saveRoute, buildLocationSelector and buildForm.
- GroupRoutes.routeCard; SavedRoutes.buildRouteCard; GroupDetails.buildContent and invitationRow; GroupSchedules.clockText/dateText/scheduleCard; RegularGroups.buildContent.
- GroupOccurrences.pakistanTime/dateLabel; DriverMyRides.formatDeparture/statusColor; DriverRideHistory._formatDate and header callback.
- Notifications.getRelatedScreen/showNotificationDetails/formatTime; DriverHome/RiderHome.build; shared drawer.build.
- JourneyState.displayLocalDateTime delegates to new displayDateTimeFields; new displayPakistanDateTime formats derived schedule occurrences.
- SessionService.saveToken/saveSession/clearSession publish sessionChanges; NotificationService successful markAsRead/markAllAsRead publish readChanges. Notification response readers decode UTF-8.
- RideRequestService response readers and new cancelRequest; matching, booking, driver-ride and private-message service response/error readers decode UTF-8 without changing their operations.
- HumRahTopBar.build and new openSafetyCentre; NotificationBadge initialization, loadUnreadCount, lifecycle/session callbacks, build and dispose.
- New OfflineLocationPicker, OfflineRoutePreview, route outline painter and full-map page implement selection, local geocoding, route loading, generation/session guards and native-map lifecycle cleanup.
- The additional Safety-only screen edits change build/header callbacks to the shared helper with existing busy guards. safety_security_screen also removes its now-unused private placeholder message helper. No underlying profile, contact, vehicle or verification business operation was rewritten.
