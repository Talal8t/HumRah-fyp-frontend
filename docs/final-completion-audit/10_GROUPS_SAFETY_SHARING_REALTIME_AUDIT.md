# HumRah — Groups, safety, sharing and real-time audit

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

## Groups

Active implementation is Services/Groups/GroupService.cs, not empty GroupManagement scaffolding. Current frontend supports group create/list/detail/edit, numeric-user invitations/responses, members/remove/leave/deactivate, ordered route templates, schedules and UTC occurrences, and publication through the existing driver flow. GroupRideAccessService enforces current membership, visibility and scheduled-offer rules during publication/matching/request/acceptance. Existing accepted booking/chat/history remains accessible after membership removal.

Serialized fresh group suite:79 assertions PASS,0 FAIL. It exercised owner/member/nonmember rules, duplicate pending invitation race, accepting/rejecting invitations, route/schedule persistence/deactivation, PKT projection, restricted publication, both passengers, former-member booking access, concurrent private messaging, location privacy, pickup ETA, ordered lifecycle and independent final fare calculation. Its conditional leave/accept-reject race branch was not necessarily reached after the second passenger was already a member; do not claim every conditional branch executed. GroupFirst timed public release and duplicate scheduled publication races are still NOT VERIFIED. First attempt had38PASS/3FAIL after a transient verification409; subsequent publication failures were dependent fixture failures, not reproduced missing group functionality.

## Safety and SOS

SafetySecurityScreen remains account security; SafetyCentreScreen is journey/safety history, opened from home with expectedSessionId. Journey safety sheet and issue form use participant-scoped APIs; SOS retains a stable clientEventId across uncertain retries. Fresh SOS duplicate retry returned200 twice with emergencyServicesContacted=false and SQL confirmed one SOS event for ride165. Issue creation/history passed; outsider SOS404. Flutter safety session/uncertainty tests pass. No dispatch, emergency calling/SMS, rescue integration or admin investigation is required. The editor secondary shortcut remains FIN-04.

## Journey sharing

CreateJourneyShareDto: bookingId?, expiresMinutes1..1440, includeOwnLocation. Service generates opaque secret, persists SHA256 hash and expiry, returns shareRideId/expiresAt/relativeUrl/notice. Secret is a URL fragment, not a query/access-log token; history projection omits raw secret. Anonymous viewer posts token in body, clears fragment, uses no-store/no-referrer/CSP and displays only the sharer’s eligible own location. Owner-only revoke, expiry and terminal-state checks remain. Fresh create/read passed; outsider revoke404; completion invalidated read410. Browser UI refresh, real clipboard/local-network reachability, expiry passage and actual device location disclosure remain unverified. UI warns for loopback-only links; no claim of public Internet accessibility.

## Notifications and messaging

Notifications are persisted by existing domain services within their transactions; list/count/read/ACK APIs are owner-scoped. Fresh list/count and correct204 read-all passed; group/message notification rows persisted. The notification worker is deliberately OFF in this Testing session, so delivery, retry/expiry and UI push handling are not live-certified. Durable rows are not proof of delivery.

Messaging has booking/participant authorization, stable client UUID, ordinal identical retry/content conflict checks, cursor ordering/read receipts and session-bound UI polling/SignalR. Fresh identical retry persisted one row; unrelated read404; group concurrent sends persisted two messages and notices. Correct PATCH body is {throughMessageId:positiveInt}; successful204 was verified after correcting audit-harness errors. Completed conversation reads remain allowed while new sends are restricted. No real-world message delivery/suspension test was performed.

## SignalR resource-to-subscriber mapping

| Subscriber source | Subscribed resources |
| --- | --- |
| [conversations_screen.dart:104](<D:/fyp/lib/Screens/Common/conversations_screen.dart:104>) | Messages, Lifecycle |
| [notifications_screen.dart:69](<D:/fyp/lib/Screens/Common/notifications_screen.dart:69>) | Notifications |
| [ridechat.dart:249](<D:/fyp/lib/Screens/Common/ridechat.dart:249>) | Messages, Lifecycle |
| [driverjourney.dart:620](<D:/fyp/lib/Screens/Driver/driverjourney.dart:620>) | Lifecycle |
| [driverliveresponses.dart:184](<D:/fyp/lib/Screens/Driver/driverliveresponses.dart:184>) | RideRequests, Lifecycle |
| [driverridereview.dart:431](<D:/fyp/lib/Screens/Driver/driverridereview.dart:431>) | RideRequests, Lifecycle |
| [riderfindingride.dart:225](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:225>) | RideRequests, Lifecycle |
| [riderinvitationdetails.dart:130](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:130>) | RideRequests, Lifecycle |
| [riderjourney.dart:494](<D:/fyp/lib/Screens/Rider/riderjourney.dart:494>) | Lifecycle |
| [ridermytrips.dart:140](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:140>) | RideRequests, Lifecycle |
| [riderrequeststatus.dart:162](<D:/fyp/lib/Screens/Rider/riderrequeststatus.dart:162>) | RideRequests, Lifecycle |
| [journey_live_map.dart:153](<D:/fyp/lib/widgets/journey_live_map.dart:153>) | Tracking, Navigation, Lifecycle |
| [notification_badge.dart:52](<D:/fyp/lib/widgets/notification_badge.dart:52>) | Notifications |
| [pickup_eta_widget.dart:165](<D:/fyp/lib/widgets/pickup_eta_widget.dart:165>) | PickupEta, Lifecycle |

Unknown events and reconnect yield Sync and trigger authoritative REST refresh for current subscribers. SharedRealtimeService multiplexes one connection, copies subscriber resource sets, filters by intersection, pins session/generation, pauses in background and removes/disposes when no listeners remain. RestRefreshQueue coalesces events/polling into one non-overlapping follow-up (fresh Flutter tests PASS). SignalR JWT negotiate and WebSocket JSON handshake passed; live user-resource delivery/reconnect/token-expiry across multiple clients remains NOT VERIFIED.

## Web session coordination

Conditional import uses native/process coordination or session_refresh_lock_web.dart. Browser navigator.locks.request obtains the same-origin named exclusive lock humrah-session-<storage key>. Refresh/logout read current storage inside that lock; pending refresh is shared in-process and session/token checks prevent an old account’s completion overwriting a new account. No raw token enters lock names/localStorage. Callback captures result/errors and returns a promise so lock lifetime covers async work.

If Web Locks is unavailable (including unsupported/insecure contexts), the implementation throws UnsupportedError rather than attempting unsafe token rotation. Session handling reports unavailability/relogin as applicable; logout still clears matching local credentials but cannot promise backend revocation. Web Locks coordinates same-origin tabs only, not other origins/devices. Real unsupported-browser/cross-tab refresh/logout races are NOT TESTED. This Web limitation does not automatically block Android FYP readiness.
