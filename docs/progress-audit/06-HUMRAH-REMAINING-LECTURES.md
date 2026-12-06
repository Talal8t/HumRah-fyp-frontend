# HumRah — Remaining manual lectures

Audit date: 6 December 2026 (Asia/Karachi). Source inspection and current diagnostics are distinguished from historical test records. Audit only: no implementation fixes.

## Numbering and starting point

Historical source notes include backend Lecture59 audit, Lecture60 infrastructure and Lecture61 registration, and frontend Lecture19 authentication notes. Numbering was not consistent across later waypoint/refresh/SignalR phases. The lectures below are a NEW continuation plan numbered 62–82 for clarity, not a claim that those historical lecture numbers were already agreed or that all earlier lectures were completed. Begin at 62 (environment gate), then 63 (accept the current saved-route work). Do not restart SignalR implementation, notifications, inbox, ratings or saved-place screens.

Coding style: simple Dart models/services, StatefulWidget/StatelessWidget, setState, async/await, Navigator/MaterialPageRoute, meaningful Roman Urdu comments and explanations of important lines. Preserve the existing Figma-inspired UI. No new BLoC/Riverpod/Clean Architecture layer. The backend remains authoritative for fares, matching, eligibility, seats and permissions. Keep transactions/locks/security/Database First; no migrations or dummy success.

## Continuation lecture 62 — Bring up guarded Testing API and attach device

- Module: Environment and evidence; priority P0.
- Objective: Restricted SQL identity/main access 0; API5285 reachable; debug target5285; no main mutations.
- Existing code to inspect: [Program.cs:1](<D:/fyp_Humrah/fyp_Humrah/Program.cs:1>); [TestEnvironmentGuard.cs:1](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/TestEnvironmentGuard.cs:1>); tests/Api; [api_config.dart:1](<D:/fyp/lib/config/api_config.dart:1>).
- Concept: Testing isolation, environment selection and device loopback.
- API/DTO: Existing /api/Auth/login, /api/Auth/me and local map resources.
- Files to create or modify: Use existing Testing launcher/configuration; no new endpoint or schema. Existing targets: Program.cs; Infrastructure/TestEnvironmentGuard.cs; tests/Api; lib/config/api_config.dart.
- Dependencies: Existing DPAPI/test setup and Android device.
- Expected result: Bring up guarded Testing API and attach device with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 1–3h, Medium.

Implementation/verification steps:

1. Inspect TestEnvironmentGuard and the existing Testing launcher before starting any API. Confirm database catalog, restricted identity, main access denial and test signing settings without printing secrets.
2. Use the existing isolated configuration; verify port 5285, then choose HUMRAH_API_URL for the Flutter test run. Attach Android only when available and inspect reverse mappings.
3. Record safe connectivity and guarded startup evidence. Do not mutate main or disable guards.

Testing steps and completion criteria: Restricted SQL identity/main access 0; API5285 reachable; debug target5285; no main mutations. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 63 — Accept saved locations/routes and route reuse

- Module: Latest checkpoint; priority P0.
- Objective: Create/edit/delete/reload; coordinate and stopover validation; ownership denial; driver and rider Use Route preserve point order; cancelled dialogs do not mutate published rides.
- Existing code to inspect: [saved_locations_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_locations_screen.dart:1>); [saved_location_form.dart:1](<D:/fyp/lib/Screens/Common/saved_location_form.dart:1>); [saved_routes_screen.dart:1](<D:/fyp/lib/Screens/Common/saved_routes_screen.dart:1>); [saved_route_form.dart:1](<D:/fyp/lib/Screens/Common/saved_route_form.dart:1>); [saved_places_service.dart:1](<D:/fyp/lib/services/saved_places_service.dart:1>); [driverhome.dart:1](<D:/fyp/lib/Screens/Driver/driverhome.dart:1>); [riderhome.dart:1](<D:/fyp/lib/Screens/Rider/riderhome.dart:1>); [driverroutestopover.dart:1](<D:/fyp/lib/Screens/Driver/driverroutestopover.dart:1>); [ridertripplan.dart:1](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:1>).
- Concept: Persistent CRUD, route-shaping points and parent return values.
- API/DTO: SavedPlacesController 10 operations; SavedLocationInput, SavedRouteInput, SavedPoint; Routing DTOs.
- Files to create or modify: No new source expected until a failing case is reproduced. Existing targets: saved_locations_screen.dart; saved_location_form.dart; saved_routes_screen.dart; saved_route_form.dart; saved_places_service.dart; driverhome.dart; riderhome.dart; driverroutestopover.dart; ridertripplan.dart.
- Dependencies: Isolated API and logged-in test user. Complete the relevant predecessor/environment gates first.
- Expected result: Accept saved locations/routes and route reuse with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 3–6h, Medium.

Implementation/verification steps:

1. Read SavedPlacesService locationBody/routeBody/readRecord and SavedPlacesController validation/projections alongside the existing forms.
2. Execute create/edit/delete/reload and Use Route with isolated users; include origin/destination/ordered stopovers, driver/rider modes, cancellation and invalid coordinates.
3. Record actual HTTP/UI results. Only propose a narrowly reproduced fix; do not rebuild the new screens or change accepted route/fare commitments.

Testing steps and completion criteria: Create/edit/delete/reload; coordinate and stopover validation; ownership denial; driver and rider Use Route preserve point order; cancelled dialogs do not mutate published rides. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 64 — Investigate splash test failure

- Module: Authentication; priority P0.
- Objective: Deterministic signed-out/restored/unavailable tests; no real-storage wait; offline temporary failure does not revoke valid session.
- Existing code to inspect: test/widget_test.dart; [splash.dart:1](<D:/fyp/lib/Screens/Common/splash.dart:1>); [session_service.dart:1](<D:/fyp/lib/services/session_service.dart:1>); [main.dart:1](<D:/fyp/lib/main.dart:1>).
- Concept: Async startup, secure-storage mocks and deterministic widget tests.
- API/DTO: /api/auth/refresh and /api/Auth/me; session response.
- Files to create or modify: Narrow test seam or restoration fix only after diagnosis. Existing targets: test/widget_test.dart; lib/Screens/Common/splash.dart; lib/services/session_service.dart; lib/main.dart.
- Dependencies: Current 47 passing tests retained. Complete the relevant predecessor/environment gates first.
- Expected result: Investigate splash test failure with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 1–3h, Medium.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Deterministic signed-out/restored/unavailable tests; no real-storage wait; offline temporary failure does not revoke valid session. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 65 — Two-user complete journey and fare/seat verification

- Module: Core journey; priority P0.
- Objective: Publish→match→agree→book→start→arrive→pickup→dropoff→complete; geographic interleaving, cancellation/no-show, zero passengers, repeated complete; agreed fares and seats unchanged.
- Existing code to inspect: driver/rider journey, request details, lifecycle/tracking/navigation/ETA services; backend existing lifecycle/booking/cost services.
- Concept: Server-authoritative state machines, geographic ordering and concurrency.
- API/DTO: Booking, Lifecycle, Tracking, Navigation, PickupEta and financial DTOs.
- Files to create or modify: No new algorithm/service; fix only reproduced failures. Existing targets: driver/rider journey, request details, lifecycle/tracking/navigation/ETA services; backend existing lifecycle/booking/cost services.
- Dependencies: Isolated API, fixtures, two clients; fresh GPS/device. Complete the relevant predecessor/environment gates first.
- Expected result: Two-user complete journey and fare/seat verification with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 6–10h, High.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Publish→match→agree→book→start→arrive→pickup→dropoff→complete; geographic interleaving, cancellation/no-show, zero passengers, repeated complete; agreed fares and seats unchanged. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 66 — Verify timeout budget for send invitation

- Module: Invitation stability; priority P0.
- Objective: Slow valid invitation does not timeout before backend budget; same terms/rowVersion preserved; ambiguous response reconciled.
- Existing code to inspect: [driver_invitation_service.dart:1](<D:/fyp/lib/services/driver_invitation_service.dart:1>); [protected_api_service.dart:1](<D:/fyp/lib/services/protected_api_service.dart:1>); [api_service.dart:1](<D:/fyp/lib/services/api_service.dart:1>).
- Concept: Bounded HTTP time budgets and ambiguous mutation reconciliation.
- API/DTO: POST /api/ride-requests and actual invitation endpoint in matrix; CreateRideRequestDto.
- Files to create or modify: Compare sendInvitation slow POST with matching/routing call duration; no blind mutation retry. Existing targets: lib/services/driver_invitation_service.dart:11; protected_api_service.dart; api_service.dart.
- Dependencies: Isolated slow-routing test; current 10/45/90s settings. Complete the relevant predecessor/environment gates first.
- Expected result: Verify timeout budget for send invitation with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 1–2h, Low.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Slow valid invitation does not timeout before backend budget; same terms/rowVersion preserved; ambiguous response reconciled. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 67 — Device/background/reconnect acceptance

- Module: Realtime/GPS/session; priority P0.
- Objective: One hub/account; events refetch right screens; hide/resume/logout/account switch, no stale private data; GPS outage/freshness; Web cross-tab refresh if supported.
- Existing code to inspect: [shared_realtime_service.dart:1](<D:/fyp/lib/services/shared_realtime_service.dart:1>); [realtime_service.dart:1](<D:/fyp/lib/services/realtime_service.dart:1>); [session_service.dart:1](<D:/fyp/lib/services/session_service.dart:1>); session_refresh_lock*.dart; [gps_service.dart:1](<D:/fyp/lib/services/gps_service.dart:1>); [journey_live_map.dart:1](<D:/fyp/lib/widgets/journey_live_map.dart:1>).
- Concept: Resource-scoped REST invalidation, foreground lifecycle and secure cross-tab locking.
- API/DTO: /hubs/humrah RealtimeChanged; tracking/navigation/ETA.
- Files to create or modify: Existing resource subscribers retained; no Phase2B rewrite. Existing targets: shared_realtime_service.dart; realtime_service.dart; session_service.dart; session_refresh_lock*.dart; gps_service.dart; journey_live_map.dart.
- Dependencies: Two authenticated clients; secure Web context for locks. Complete the relevant predecessor/environment gates first.
- Expected result: Device/background/reconnect acceptance with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 4–8h, High.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: One hub/account; events refetch right screens; hide/resume/logout/account switch, no stale private data; GPS outage/freshness; Web cross-tab refresh if supported. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 68 — Accept notification acknowledgement/reminders

- Module: Communications; priority P1.
- Objective: Unread count, read/unread, acknowledgement ownership, navigation, reminders and reconnect refetch observed; no double acknowledgement effect.
- Existing code to inspect: [notifications_screen.dart:1](<D:/fyp/lib/Screens/Common/notifications_screen.dart:1>); [notification_badge.dart:1](<D:/fyp/lib/widgets/notification_badge.dart:1>); [notification_service.dart:1](<D:/fyp/lib/services/notification_service.dart:1>); backend NotificationDeliveryWorker/RideReminderService.
- Concept: Acknowledged versus read notifications, worker delivery and ownership.
- API/DTO: NotificationDto; notifications GET/count/ack/read/read-all.
- Files to create or modify: Existing implementation, no new notification screen. Existing targets: notifications_screen.dart; notification_badge.dart; notification_service.dart; backend NotificationDeliveryWorker/RideReminderService.
- Dependencies: Testing worker enabled only in isolated setup. Complete the relevant predecessor/environment gates first.
- Expected result: Accept notification acknowledgement/reminders with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 2–4h, Medium.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Unread count, read/unread, acknowledgement ownership, navigation, reminders and reconnect refetch observed; no double acknowledgement effect. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 69 — Accept inbox/chat read receipts/idempotency

- Module: Communications; priority P1.
- Objective: Only visible incoming messages marked read; stable ClientMessageId retries; duplicate persistence prevented; unauthorized/terminal booking behaviour tested.
- Existing code to inspect: [conversations_screen.dart:1](<D:/fyp/lib/Screens/Common/conversations_screen.dart:1>); [ridechat.dart:1](<D:/fyp/lib/Screens/Common/ridechat.dart:1>); [ride_message_service.dart:1](<D:/fyp/lib/services/ride_message_service.dart:1>).
- Concept: Booking-scoped messaging, idempotency and visibility-based read receipts.
- API/DTO: Conversation/message DTOs, SendRideMessageDto, MarkMessagesReadDto; four messaging operations.
- Files to create or modify: Existing implementation; no new inbox. Existing targets: conversations_screen.dart; ridechat.dart; ride_message_service.dart.
- Dependencies: Two participants and nonparticipant test users. Complete the relevant predecessor/environment gates first.
- Expected result: Accept inbox/chat read receipts/idempotency with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 3–5h, Medium.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Only visible incoming messages marked read; stable ClientMessageId retries; duplicate persistence prevented; unauthorized/terminal booking behaviour tested. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 70 — Accept ratings and history

- Module: Activity; priority P1.
- Objective: Completed eligibility, duplicate 409, 201 parse, both roles, review displayed after reload.
- Existing code to inspect: [rating_sheet.dart:1](<D:/fyp/lib/widgets/rating_sheet.dart:1>); [rating_service.dart:1](<D:/fyp/lib/services/rating_service.dart:1>); [driverjourney.dart:1](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1>); [riderjourney.dart:1](<D:/fyp/lib/Screens/Rider/riderjourney.dart:1>); [driver_activity_ratings_screen.dart:1](<D:/fyp/lib/Screens/Driver/driver_activity_ratings_screen.dart:1>).
- Concept: Server permission flags and duplicate-safe rating submission.
- API/DTO: RatingStatusDto, SubmitRideRatingDto; /api/ratings/bookings/....
- Files to create or modify: Existing 1–5 score/1000 text/3 tag rules; do not invent UI again. Existing targets: rating_sheet.dart; rating_service.dart; driverjourney.dart; riderjourney.dart; driver_activity_ratings_screen.dart.
- Dependencies: Completed isolated booking. Complete the relevant predecessor/environment gates first.
- Expected result: Accept ratings and history with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 2–3h, Low.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Completed eligibility, duplicate 409, 201 parse, both roles, review displayed after reload. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 71 — Session manager and logout-all UI

- Module: Account; priority P1.
- Objective: List own devices only; revoke another/current session; logout-all clears hub/private UI and invalidates tokens as backend defines.
- Existing code to inspect: [session_service.dart:1](<D:/fyp/lib/services/session_service.dart:1>); [auth_service.dart:1](<D:/fyp/lib/services/auth_service.dart:1>); [safety_security_screen.dart:1](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:1>); backend AuthSessionsController.
- Concept: Session identity, revoke semantics and cross-device logout.
- API/DTO: GET /api/auth/sessions; DELETE /api/auth/sessions/{sessionId}; POST /api/auth/logout-all.
- Files to create or modify: New session_management_screen.dart and small service methods if needed. Existing targets: session_service.dart; auth_service.dart; safety_security_screen.dart; backend AuthSessionsController.
- Dependencies: Authenticated session contracts inspected. Complete the relevant predecessor/environment gates first.
- Expected result: Session manager and logout-all UI with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 3–5h, Medium.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: List own devices only; revoke another/current session; logout-all clears hub/private UI and invalidates tokens as backend defines. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 72 — Driver ride edit and rider trip-plan edit

- Module: Ride management; priority P1.
- Objective: Owner/state gating; RowVersion 409; existing booking fare/route commitments never silently changed.
- Existing code to inspect: [driverridedetails.dart:1](<D:/fyp/lib/Screens/Driver/driverridedetails.dart:1>); [driver_ride_service.dart:1](<D:/fyp/lib/services/driver_ride_service.dart:1>); [ridermytrips.dart:1](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1>); [rider_trip_plan_service.dart:1](<D:/fyp/lib/services/rider_trip_plan_service.dart:1>).
- Concept: Optimistic concurrency and immutable accepted commitments.
- API/DTO: DriverRide PUT and RiderTripPlan PUT; request DTOs in report04.
- Files to create or modify: New simple edit forms only if required; reuse planning components. Existing targets: driverridedetails.dart; driver_ride_service.dart; ridermytrips.dart; rider_trip_plan_service.dart.
- Dependencies: Core journey acceptance green. Complete the relevant predecessor/environment gates first.
- Expected result: Driver ride edit and rider trip-plan edit with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 5–8h, Medium.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Owner/state gating; RowVersion 409; existing booking fare/route commitments never silently changed. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 73 — Group creation/list/details and member invitations

- Module: Groups; priority P1.
- Objective: Persist group; owner-only changes; accept/reject/leave/remove; outsider cannot access membership.
- Existing code to inspect: New group service/simple screens; [drawer.dart:1](<D:/fyp/lib/widgets/drawer.dart:1>); [driverhome.dart:1](<D:/fyp/lib/Screens/Driver/driverhome.dart:1>); [riderhome.dart:1](<D:/fyp/lib/Screens/Rider/riderhome.dart:1>); backend Services/Groups.
- Concept: Membership ownership and invitation state transitions.
- API/DTO: GroupsController group/member/invitation DTOs and operations.
- Files to create or modify: New group_service.dart; groups_screen.dart; group_details_screen.dart; invite/manage screens as necessary. Existing targets: New group service/simple screens; drawer.dart; driverhome.dart; riderhome.dart; backend Services/Groups.
- Dependencies: Existing group contracts and isolated users. Complete the relevant predecessor/environment gates first.
- Expected result: Group creation/list/details and member invitations with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 8–12h, Medium.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Persist group; owner-only changes; accept/reject/leave/remove; outsider cannot access membership. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 74 — Routes/stopovers/schedules/occurrences/publication

- Module: Groups; priority P1.
- Objective: Ordered stops; schedule dates/timezone; occurrence idempotency; publish with existing eligibility/seat/fare rules.
- Existing code to inspect: New group route/schedule screens; reuse routing/stopover/planning widgets; Services/Groups.
- Concept: Recurring schedule occurrences, ordered route points and idempotent publication.
- API/DTO: Remaining GroupsController route/schedule/occurrence/publish operations; Group DTOs.
- Files to create or modify: New group_route_form.dart; group_schedule_form.dart; occurrences view. Existing targets: New group route/schedule screens; reuse routing/stopover/planning widgets; Services/Groups.
- Dependencies: Group membership module accepted. Complete the relevant predecessor/environment gates first.
- Expected result: Routes/stopovers/schedules/occurrences/publication with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 10–16h, High.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Ordered stops; schedule dates/timezone; occurrence idempotency; publish with existing eligibility/seat/fare rules. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 75 — Visibility and group matching/booking

- Module: Groups; priority P1.
- Objective: Public/GroupOnly/GroupFirst honour membership and access; nonmember forbidden; booking concurrency unchanged.
- Existing code to inspect: [driverdeparturepreferences.dart:1](<D:/fyp/lib/Screens/Driver/driverdeparturepreferences.dart:1>); [driverridereview.dart:1](<D:/fyp/lib/Screens/Driver/driverridereview.dart:1>); matching/rider screens; group UI.
- Concept: Membership-aware visibility and matching access checks.
- API/DTO: PublishRideRequestDto visibility/group fields; existing matching/booking DTOs.
- Files to create or modify: Choose an authorized real group; no dummy groupId. Existing targets: driverdeparturepreferences.dart; driverridereview.dart; matching/rider screens; group UI.
- Dependencies: Group CRUD and scheduled publication. Complete the relevant predecessor/environment gates first.
- Expected result: Visibility and group matching/booking with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 4–6h, High.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Public/GroupOnly/GroupFirst honour membership and access; nonmember forbidden; booking concurrency unchanged. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 76 — SOS and issue reporting/history

- Module: Safety; priority P1.
- Objective: Authorized active participant report; repeated action semantics; own issue history; actual persistence; no claim of external dispatch.
- Existing code to inspect: [safety_security_screen.dart:1](<D:/fyp/lib/Screens/Common/safety_security_screen.dart:1>); [driverjourney.dart:1](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1>); [riderjourney.dart:1](<D:/fyp/lib/Screens/Rider/riderjourney.dart:1>); backend SafetyController.
- Concept: Participant-scoped safety actions and explicit user intent.
- API/DTO: SosRequestDto, IssueRequestDto; three safety operations.
- Files to create or modify: New safety_service.dart, issue_report_form.dart and issue_history_screen.dart; explicit SOS confirmation. Existing targets: safety_security_screen.dart; driverjourney.dart; riderjourney.dart; backend SafetyController.
- Dependencies: Authenticated isolated active journey. Complete the relevant predecessor/environment gates first.
- Expected result: SOS and issue reporting/history with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 5–8h, Medium.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Authorized active participant report; repeated action semantics; own issue history; actual persistence; no claim of external dispatch. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 77 — Journey sharing and revoke/expiry

- Module: Safety; priority P1.
- Objective: Create/list/revoke; expiry; participant scoping; public reader uses only intended secret-bound data; no token in query/logs.
- Existing code to inspect: New journey share UI/service; backend JourneySharingController.
- Concept: Secret-bound sharing, expiry, revocation and minimal disclosure.
- API/DTO: CreateJourneyShareDto, ReadJourneyShareDto and five share/viewer operations.
- Files to create or modify: Reuse existing viewer; new management sheet/page; keep secrets out of logs. Existing targets: New journey share UI/service; backend JourneySharingController.
- Dependencies: Safety scope and local network URL understood. Complete the relevant predecessor/environment gates first.
- Expected result: Journey sharing and revoke/expiry with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 5–8h, High.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Create/list/revoke; expiry; participant scoping; public reader uses only intended secret-bound data; no token in query/logs. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 78 — User-triggered emergency contact calling

- Module: Safety; priority P1.
- Objective: Selected correct contact; user confirms; cancel safe; unsupported platform displays explanation; no emergency-service integration claim.
- Existing code to inspect: [emergency_contacts_screen.dart:1](<D:/fyp/lib/Screens/Common/emergency_contacts_screen.dart:1>); journey safety UI.
- Concept: Device dial intent and honest capability messaging.
- API/DTO: Existing EmergencyContact DTO; device dial intent.
- Files to create or modify: Small explicit phone-launch action; plugin decision only in an implementation task. Existing targets: emergency_contacts_screen.dart; journey safety UI.
- Dependencies: Device capability and permission review. Complete the relevant predecessor/environment gates first.
- Expected result: User-triggered emergency contact calling with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 1–2h, Low.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Selected correct contact; user confirms; cancel safe; unsupported platform displays explanation; no emergency-service integration claim. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 79 — Review current guard and schema drift

- Module: Backend readiness; priority P1.
- Objective: Document main/test intended metadata; guard verification matches approved schema; no bypass or relaxed isolation.
- Existing code to inspect: [Program.cs:1](<D:/fyp_Humrah/fyp_Humrah/Program.cs:1>); schema guards; tests/Sql/15-ProposedIndividualRiderFlexibility.sql.
- Concept: Database First metadata parity and active startup guard enforcement.
- API/DTO: No API change; SQL metadata only.
- Files to create or modify: Separate authorized schema/guard task if needed; never autoapply proposed SQL. Existing targets: Program.cs:62,70,76,91,98; schema guards; tests/Sql/15-ProposedIndividualRiderFlexibility.sql.
- Dependencies: Database-owner review for any DDL; no DDL in this audit. Complete the relevant predecessor/environment gates first.
- Expected result: Review current guard and schema drift with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 3–6h, High.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Document main/test intended metadata; guard verification matches approved schema; no bypass or relaxed isolation. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 80 — Cold-start offline map resources and browser upload

- Module: Web/offline; priority P2.
- Objective: No Internet with cold cache: map loads; private upload works on Web; content/type/size ownership still checked.
- Existing code to inspect: web/index.html; [map_style_service.dart:1](<D:/fyp/lib/services/map_style_service.dart:1>); [api_service.dart:1](<D:/fyp/lib/services/api_service.dart:1>); verification/vehicle upload screens.
- Concept: Native versus Web file data and cold-cache asset dependencies.
- API/DTO: Static maps/glyphs/sprites/tiles and multipart DTOs.
- Files to create or modify: Bundle existing compatible map assets only in future task; byte upload path if Web is target. Existing targets: web/index.html; map_style_service.dart; api_service.dart; verification/vehicle upload screens.
- Dependencies: Platform target decision and package license/resource review. Complete the relevant predecessor/environment gates first.
- Expected result: Cold-start offline map resources and browser upload with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 6–10h, Medium.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: No Internet with cold cache: map loads; private upload works on Web; content/type/size ownership still checked. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 81 — Analyzer/lifecycle/logging cleanup and unused sources

- Module: Quality; priority P2.
- Objective: No analyzer errors; async mounted checks after awaits; no sensitive payload logging; regression suite retained.
- Existing code to inspect: [profilescreen.dart:1](<D:/fyp/lib/Screens/Common/profilescreen.dart:1>); [drawer.dart:1](<D:/fyp/lib/widgets/drawer.dart:1>); stopover_sheet.dart; rider async-context lines; request/ride services; legacy widgets/screens.
- Concept: Mounted checks, resource disposal and private-log minimization.
- API/DTO: No contract change.
- Files to create or modify: Fix 3 warnings/21 infos proportionately; redact private debug output; inspect before deleting legacy files. Existing targets: profilescreen.dart; drawer.dart; stopover_sheet.dart; rider async-context lines; request/ride services; legacy widgets/screens.
- Dependencies: Reproduced relevant warnings; no redesign. Complete the relevant predecessor/environment gates first.
- Expected result: Analyzer/lifecycle/logging cleanup and unused sources with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 3–5h, Low.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: No analyzer errors; async mounted checks after awaits; no sensitive payload logging; regression suite retained. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Continuation lecture 82 — Final isolated release checklist and handover

- Module: Delivery; priority P2.
- Objective: Current tests/builds, two-user traces, offline/device/runtime limitations and reproducible startup documented.
- Existing code to inspect: docs/progress-audit; existing tests; Android build configuration; deployment config.
- Concept: Evidence-based release acceptance and standalone handover.
- API/DTO: All implemented workflows plus static resources/hub.
- Files to create or modify: Add evidence only; no blanket green claim. Existing targets: docs/progress-audit; existing tests; Android build configuration; deployment config.
- Dependencies: P0/P1 acceptance complete. Complete the relevant predecessor/environment gates first.
- Expected result: Final isolated release checklist and handover with recorded server-confirmed behaviour.
- Estimated effort/difficulty: 4–8h, Medium.

Implementation/verification steps:

1. Read the existing files and report04 request/response contracts; map the actual button → service → controller → persistence path.
2. Implement only the missing behaviour stated in this lesson, or reproduce failures before changing already implemented behaviour. Reuse current widgets, setState and Navigator; explain important lines and add meaningful Roman Urdu comments.
3. Validate every server status rather than showing dummy success. Handle loading, empty, error, ownership/session change and dispose paths; keep the existing UI.

Testing steps and completion criteria: Current tests/builds, two-user traces, offline/device/runtime limitations and reproducible startup documented. Record the command/scenario, isolated database target, actual result and limitation; relevant existing regressions must stay green except the separately tracked splash failure until its lesson resolves it. A screen merely rendering is not completion.

## Suggested grouping

Module 1: 62–67, prove the current primary journey and stability. Module 2: 68–70, accept already implemented communications/activity. Module 3: 71–72, missing account/owner-management UI. Module 4: 73–75, groups and visibility. Module 5: 76–78, safety and calling. Module 6: 79–82, backend readiness review, portability, quality and final evidence. Lesson79 is a read/review gate; any database schema action requires a separate explicitly authorized task.
