# HumRah — Confirmed errors and minimum remaining work

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

No confirmed P0 blocker was observed. Two P1 scope-alignment corrections are reproduced. P2 items include confirmed source facts and explicitly labelled unverified runtime consequences. No absent core backend module was established.

| ID | Priority | Module | Problem | Evidence | Responsibility | Database impact | Minimum correction | Regression checks | FYP blocker |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| FIN-01 | P1 | Driver publication / final scope | Published ride remains editable by its eligible owner through full PUT. | Fresh Testing ride165; authenticated full PUT returned200; normal update persisted. Limited PATCH returned404. | Backend; [DriverRideController.cs:161](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs:161>); UpdateRide → DriverRideService.UpdateRideAsync | Disable path; no schema or data migration. Preserve history and cancellation. | Remove only the PUT controller action and unused update interface/service operation/DTO if no references, or return a consistent explicit disabled response before routing/mutation. Keep publication/cancellation DTOs and shared helpers. | Owner and outsider attempts must never mutate any field/child row/version/cost; full publication, cancellation, group publication and booking acceptance still pass. | Required before final scope sign-off; not a demonstrated unsafe edit of an accepted booking. |
| FIN-02 | P1 | Rider planning / final scope | Persisted active unrequested trip plan remains editable through PUT. | Fresh Testing unrequested plan from live fixture; owner PUT changed luggage and returned200. | Backend; [RiderTripPlanController.cs:110](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:110>); UpdateTripPlan → RiderTripPlanService.UpdateTripPlanAsync | No schema change. Preserve plan/request/booking history and cancellation. | Disable/remove only persisted-plan update path; retain CreateTripPlanDto for creation and all cancellation/validation helpers. Do not build a trip editor. | Owner/outsider PUT never changes persisted plan/preferences; create, cancel, republish/new-plan, matching and accepted-trip protections remain. | Required before final scope sign-off. |
| FIN-03 | P2 | Privacy / diagnostics | Unnecessary raw private payload/contact logging remains. | Lifecycle formatted JSON printed line-by-line; emergency contact name/phone printed; document/preference response bodies logged. No real-user disclosure was demonstrated. | Flutter; [ride_lifecycle_service.dart](<D:/fyp/lib/services/ride_lifecycle_service.dart>); RideLifecycleService.getRideState; EmergencyContactsScreen.build; DriverDocumentService.getVehicleDocuments; ProfileService.getDriverPreferences | None | Remove or redact sensitive response/contact logs; retain concise status/context messages without tokens or private fields. | Run analyzer/tests and inspect synthetic flow logs; ensure no contact/document/lifecycle private bodies. | No; correct before sharing demonstration logs/APK. |
| FIN-04 | P2 | Profile secondary safety shortcut | Personal information editor safety action shows “Safety screen coming soon” despite implemented safety screens. | Reachable via PersonalInformationScreen; lines270–273 contain placeholder snackbar. Main profile and home safety paths are functional source chains. | Flutter; [edit_personal_information_screen.dart](<D:/fyp/lib/Screens/Common/edit_personal_information_screen.dart>); _EditPersonalInformationScreenState.build / HumRahTopBar.onSafetyTap | None | Wire the intended existing safety destination using the established session contract, or remove that secondary action if not intended. Do not replace SafetySecurityScreen with SafetyCentreScreen. | Navigate profile→personal editor→safety and back; preserve unsaved edit handling and correct account/journey separation. | No; secondary shortcut only. |
| FIN-05 | P2 | Driver invitation latency | Invitation creation uses ordinary10s timeout although it performs fresh route work; its list GET uses45s. | No timeout override at POST lines17–22; ApiService default10s, routing45s, matching90s. Actual slow-network timeout failure was not reproduced. | Flutter verification, then narrow correction if confirmed; [driver_invitation_service.dart](<D:/fyp/lib/services/driver_invitation_service.dart>); DriverInvitationService.sendInvitation | None | Exercise delayed OSRM first; if needed select the existing bounded routing timeout and preserve uncertain-outcome reconciliation with outgoing requests. Never blindly replay POST. | Delay route response >10s, network loss after server commit, retry/reconciliation and session change. | No observed blocker; latency scenario remains unverified. |
| FIN-06 | P2 | Build/static analysis quality | Analyzer/build warnings remain while all requested builds succeed. | Flutter57 findings =0 errors/3 warnings/54 infos. Backend2 warnings/0 errors. Android Gradle/JDK/deprecation warnings disclosed. | Flutter/backend proportional cleanup; [profilescreen.dart](<D:/fyp/lib/Screens/Common/profilescreen.dart>); _completeVerification; drawer unused import; StopoverSheet._selectionVersion; backend generated context and BuildVehicle | None; do not resaffold or modify schema | Remove only confirmed dead declarations/imports in an approved correction task; inspect nullable warning guard before changing logic. Keep Database First and avoid dependency upgrades. | Fresh analyzer/build after any approved changes; preserve tests and device demo. | No; warnings are not failed functionality. |

## Reassessment of previous findings

| Finding | Classification | Current evidence |
| --- | --- | --- |
| AUD-01 | ACCEPTED FYP LIMITATION | Detailed schema-guard invocations intentionally remain commented; classes retained; TestEnvironmentGuard active. No restoration required. |
| AUD-02 | ACCEPTED FYP LIMITATION | Documented metadata difference: Testing-only CK_RiderTripPlan_FlexibilityNonnegative; main-only sysdiagrams is design tooling, not missing application schema. |
| AUD-03 | PENDING | Editing is excluded. Limited PATCH absent; full driver PUT still mutable (FIN-01). Not NOT APPLICABLE until disabled. |
| AUD-04 | PENDING | Trip editing is excluded. Full trip PUT still mutable (FIN-02); do not implement stale-edit infrastructure instead of disabling it. |
| AUD-05 | RESOLVED | Current BookingService reader validates ID/shape/session; details screen uses actual supported nullable DTO fields; 11 Flutter reader tests, live participant GET and APK compilation pass. Device UI not tested. |
| AUD-06 | RESOLVED | Driver list, rider list and detail label current allocations; released seats never claimed as original history. |
| AUD-07 | NOT VERIFIED | Legacy ProfileScreen cache is not pinned/cleared like new session-aware screens; ProtectedApiService protects in-flight requests. No cross-account cached-data exposure reproduced. |
| AUD-08 | PENDING | POST ordinary10s remains; GET45s. Source mismatch is confirmed, delayed-route user failure not reproduced. FIN-05. |
| AUD-09 | ACCEPTED FYP LIMITATION | Web map engine CDN dependency remains a separately documented Web limitation; Android local assets are available. No cold-cache browser run. |
| AUD-10 | ACCEPTED FYP LIMITATION | MultipartFile.fromPath remains native-path dependent; browser upload unverified. Android upload API smoke passes with synthetic multipart. |
| AUD-11 | RESOLVED | Testing API freshly started and verified on127.0.0.1:5285; guarded JWT/HTTP/SignalR smoke passed. Main5275 was not started. |
| AUD-12 | CONFIRMED DEFECT | Unnecessary private/contact/full-payload logs in current Flutter source (FIN-03); actual real-user disclosure not demonstrated. |
| AUD-13 | PENDING | 57 analyzer findings and two backend warnings; fresh tests and Android builds pass. FIN-06. |
| AUD-14 | NOT VERIFIED | BookingService.GetByIdAsync uses separate AsNoTracking reads without one snapshot transaction; no inconsistent concurrent view reproduced. Low presentation consistency risk, no schema fix justified. |

## Verification work is not automatically missing implementation

- M01-02: Login through supported credentials (Authentication and Registration); inspect/accept the existing chain before proposing any code change.
- M01-05: Secure token storage (Authentication and Registration); inspect/accept the existing chain before proposing any code change.
- M01-06: Session restoration (Authentication and Registration); inspect/accept the existing chain before proposing any code change.
- M01-07: Token refresh (Authentication and Registration); inspect/accept the existing chain before proposing any code change.
- M01-08: Logout (Authentication and Registration); inspect/accept the existing chain before proposing any code change.
- M01-09: Password recovery (Authentication and Registration); inspect/accept the existing chain before proposing any code change.
- M01-10: Recovery code generation and reset (Authentication and Registration); inspect/accept the existing chain before proposing any code change.
- M02-01: View profile (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M02-02: Edit personal information (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M02-03: Profile picture (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M02-04: Contact information (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M02-05: Phone and email management (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M02-06: Password change (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M02-07: Emergency contacts (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M02-08: Rider preferences (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M02-09: Driver preferences (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M02-10: Account verification information (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M02-11: Correct account ownership (User Profile Management); inspect/accept the existing chain before proposing any code change.
- M03-04: Vehicle documents and photographs (Driver Verification and Vehicle Management); inspect/accept the existing chain before proposing any code change.
- M03-05: Verification status (Driver Verification and Vehicle Management); inspect/accept the existing chain before proposing any code change.
- M03-07: Additional vehicle registration (Driver Verification and Vehicle Management); inspect/accept the existing chain before proposing any code change.
- M03-08: View registered vehicles (Driver Verification and Vehicle Management); inspect/accept the existing chain before proposing any code change.
- M03-09: Edit supported vehicle information (Driver Verification and Vehicle Management); inspect/accept the existing chain before proposing any code change.
- M03-10: Vehicle deactivation/reactivation (Driver Verification and Vehicle Management); inspect/accept the existing chain before proposing any code change.
- M03-11: Vehicle removal (Driver Verification and Vehicle Management); inspect/accept the existing chain before proposing any code change.
- M03-12: Vehicle reverification (Driver Verification and Vehicle Management); inspect/accept the existing chain before proposing any code change.
- M03-16: Document access authorization (Driver Verification and Vehicle Management); inspect/accept the existing chain before proposing any code change.
- M04-01: Local MapLibre map rendering (Offline Maps and Location Services); inspect/accept the existing chain before proposing any code change.
- M04-06: Reverse geocoding (Offline Maps and Location Services); inspect/accept the existing chain before proposing any code change.
- M04-08: Route alternatives (Offline Maps and Location Services); inspect/accept the existing chain before proposing any code change.
- M04-10: GPS location retrieval (Offline Maps and Location Services); inspect/accept the existing chain before proposing any code change.
- M04-12: Pickup and destination selection (Offline Maps and Location Services); inspect/accept the existing chain before proposing any code change.
- M04-13: Stopover selection (Offline Maps and Location Services); inspect/accept the existing chain before proposing any code change.
- M04-15: Offline map loading on Android (Offline Maps and Location Services); inspect/accept the existing chain before proposing any code change.
- M05-04: Alternative route selection (Driver Ride Publication); inspect/accept the existing chain before proposing any code change.
- M05-05: Driver stopovers (Driver Ride Publication); inspect/accept the existing chain before proposing any code change.
- M05-11: Instant rides (Driver Ride Publication); inspect/accept the existing chain before proposing any code change.
- M05-14: Group visibility (Driver Ride Publication); inspect/accept the existing chain before proposing any code change.
- M05-15: Ride review (Driver Ride Publication); inspect/accept the existing chain before proposing any code change.
- M05-18: Duplicate publication prevention where applicable (Driver Ride Publication); inspect/accept the existing chain before proposing any code change.
- M05-19: Published ride management (Driver Ride Publication); inspect/accept the existing chain before proposing any code change.
- M05-20: Ride cancellation (Driver Ride Publication); inspect/accept the existing chain before proposing any code change.
- M06-02: Instant and scheduled trip modes (Rider Trip Planning); inspect/accept the existing chain before proposing any code change.
- M06-09: Trip-plan expiry (Rider Trip Planning); inspect/accept the existing chain before proposing any code change.
- M06-10: Saved route reuse (Rider Trip Planning); inspect/accept the existing chain before proposing any code change.
- M06-11: Trip cancellation (Rider Trip Planning); inspect/accept the existing chain before proposing any code change.
- M06-12: New trip-plan creation after cancellation (Rider Trip Planning); inspect/accept the existing chain before proposing any code change.
- M07-09: Seat availability (Ride Matching); inspect/accept the existing chain before proposing any code change.
- M07-10: Luggage compatibility (Ride Matching); inspect/accept the existing chain before proposing any code change.
- M07-12: Group visibility (Ride Matching); inspect/accept the existing chain before proposing any code change.
- M07-13: Expired and cancelled ride exclusion (Ride Matching); inspect/accept the existing chain before proposing any code change.
- M07-14: Self-matching prevention (Ride Matching); inspect/accept the existing chain before proposing any code change.
- M07-15: Matching score and ordering (Ride Matching); inspect/accept the existing chain before proposing any code change.
- M07-17: Fresh validation before creating requests and accepting bookings (Ride Matching); inspect/accept the existing chain before proposing any code change.
- M08-03: Driver accepts or rejects request (Ride Requests and Driver Invitations); inspect/accept the existing chain before proposing any code change.
- M08-04: Rider cancels pending request (Ride Requests and Driver Invitations); inspect/accept the existing chain before proposing any code change.
- M08-07: Rider accepts or rejects invitation (Ride Requests and Driver Invitations); inspect/accept the existing chain before proposing any code change.
- M08-08: Driver cancels eligible invitation (Ride Requests and Driver Invitations); inspect/accept the existing chain before proposing any code change.
- M08-09: Request history (Ride Requests and Driver Invitations); inspect/accept the existing chain before proposing any code change.
- M08-10: Request expiry (Ride Requests and Driver Invitations); inspect/accept the existing chain before proposing any code change.
- M08-11: Duplicate request prevention (Ride Requests and Driver Invitations); inspect/accept the existing chain before proposing any code change.
- M08-14: Stale matching and RowVersion checks (Ride Requests and Driver Invitations); inspect/accept the existing chain before proposing any code change.
- M08-15: Correct notification generation (Ride Requests and Driver Invitations); inspect/accept the existing chain before proposing any code change.
- M08-16: Slow routing and timeout behaviour (Ride Requests and Driver Invitations); inspect/accept the existing chain before proposing any code change.
- M09-05: Multiple-seat booking (Booking Management and Seat Allocation); inspect/accept the existing chain before proposing any code change.
- M09-07: Concurrent acceptance of the last available seat (Booking Management and Seat Allocation); inspect/accept the existing chain before proposing any code change.
- M09-08: Prevention of double booking (Booking Management and Seat Allocation); inspect/accept the existing chain before proposing any code change.
- M09-12: Driver booking list (Booking Management and Seat Allocation); inspect/accept the existing chain before proposing any code change.
- M09-13: Rider booking list (Booking Management and Seat Allocation); inspect/accept the existing chain before proposing any code change.
- M11-11: Eligible detour contribution (Financial and Cost-Sharing Logic); inspect/accept the existing chain before proposing any code change.
- M12-05: Live ride position (Live Tracking and Navigation); inspect/accept the existing chain before proposing any code change.
- M12-08: Estimated arrival time (Live Tracking and Navigation); inspect/accept the existing chain before proposing any code change.
- M12-11: Rerouting (Live Tracking and Navigation); inspect/accept the existing chain before proposing any code change.
- M12-12: Off-route detection (Live Tracking and Navigation); inspect/accept the existing chain before proposing any code change.
- M12-14: SignalR updates (Live Tracking and Navigation); inspect/accept the existing chain before proposing any code change.
- M12-16: Reconnection (Live Tracking and Navigation); inspect/accept the existing chain before proposing any code change.
- M12-17: Background and foreground behaviour (Live Tracking and Navigation); inspect/accept the existing chain before proposing any code change.
- M13-08: Leave group (Regular Commute Groups); inspect/accept the existing chain before proposing any code change.
- M13-17: Duplicate scheduled offer prevention (Regular Commute Groups); inspect/accept the existing chain before proposing any code change.
- M13-19: GroupFirst visibility (Regular Commute Groups); inspect/accept the existing chain before proposing any code change.
- M13-20: Public visibility (Regular Commute Groups); inspect/accept the existing chain before proposing any code change.
- M14-01: Journey safety sheet (Safety and SOS); inspect/accept the existing chain before proposing any code change.
- M14-03: Emergency contact information (Safety and SOS); inspect/accept the existing chain before proposing any code change.
- M14-04: Optional current-location inclusion (Safety and SOS); inspect/accept the existing chain before proposing any code change.
- M14-06: Duplicate SOS prevention (Safety and SOS); inspect/accept the existing chain before proposing any code change.
- M14-09: Safety Centre (Safety and SOS); inspect/accept the existing chain before proposing any code change.
- M15-02: Copy sharing link (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-04: Optional own-location sharing (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-05: View sharing history (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-06: Revoke link (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-07: Token hashing (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-08: Expiry (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-10: Local network accessibility (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-11: Owner-only location disclosure (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-12: Rejection of invalid or revoked links (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-14: Browser viewer refresh (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-15: No raw token exposure in history or logs (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M15-16: Honest warning when the copied link is loopback-only (Journey Sharing); inspect/accept the existing chain before proposing any code change.
- M16-04: Notification details (Notifications); inspect/accept the existing chain before proposing any code change.
- M16-05: Mark as read (Notifications); inspect/accept the existing chain before proposing any code change.
- M16-07: Relevant acknowledgement operations (Notifications); inspect/accept the existing chain before proposing any code change.
- M16-08: Ride request notifications (Notifications); inspect/accept the existing chain before proposing any code change.
- M16-09: Invitation notifications (Notifications); inspect/accept the existing chain before proposing any code change.
- M16-10: Booking notifications (Notifications); inspect/accept the existing chain before proposing any code change.
- M16-11: Journey notifications (Notifications); inspect/accept the existing chain before proposing any code change.
- M16-14: Safety-related in-app notifications (Notifications); inspect/accept the existing chain before proposing any code change.
- M16-15: SignalR-based refresh (Notifications); inspect/accept the existing chain before proposing any code change.
- M16-16: Existing notification worker (Notifications); inspect/accept the existing chain before proposing any code change.
- M16-17: Expiry and retry rules where applicable (Notifications); inspect/accept the existing chain before proposing any code change.
- M17-04: Conversation list (Messaging); inspect/accept the existing chain before proposing any code change.
- M17-05: Unread messages (Messaging); inspect/accept the existing chain before proposing any code change.
- M17-07: SignalR updates (Messaging); inspect/accept the existing chain before proposing any code change.
- M17-09: Message ordering (Messaging); inspect/accept the existing chain before proposing any code change.
- M17-11: Failed send handling (Messaging); inspect/accept the existing chain before proposing any code change.
- M17-12: Session isolation (Messaging); inspect/accept the existing chain before proposing any code change.
- M18-07: Accurate rating history (Ratings and Feedback); inspect/accept the existing chain before proposing any code change.
- M18-09: Rating authorization (Ratings and Feedback); inspect/accept the existing chain before proposing any code change.
- M19-01: Create saved location (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-02: View saved locations (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-03: Edit saved location (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-04: Delete saved location (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-05: Create saved route (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-06: View saved routes (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-07: Edit saved route (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-08: Delete saved route (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-09: Ordered saved stopovers (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-10: Saved-route reuse by driver (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-11: Saved-route reuse by rider (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-12: Ownership protection (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M19-14: Correct navigation and return values (Saved Places and Routes); inspect/accept the existing chain before proposing any code change.
- M20-02: Rider trip history (Activity and History); inspect/accept the existing chain before proposing any code change.
- M20-04: Cancelled rides (Activity and History); inspect/accept the existing chain before proposing any code change.
- M20-05: Cancelled bookings (Activity and History); inspect/accept the existing chain before proposing any code change.