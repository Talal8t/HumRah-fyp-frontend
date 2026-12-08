# HumRah — Business logic and database audit

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

## Actual schema and isolation

Fresh read-only diagnostics connected to fyp_Humrah and fyp_Humrah_Test. Testing identity: not sysadmin, not db_owner, HAS_DBACCESS(main)=0. No DB-dependent mutation tests were run. Main has35 physical tables including sysdiagrams;34 are application tables. Testing34 application tables. Both have355 application columns and65 FK constraints/84 FK column links. All application column type/length/precision/scale/nullability/identity definitions matched in this comparison. Main19/test20 check constraints; only test has CK_RiderTripPlan_FlexibilityNonnegative. Some restricted test definitions are hidden; do not report hidden definitions as missing constraints. FK/check disabled flags are false; returned FK trust flags are false for IsNotTrusted. Main76 indexes including sysdiagrams; test74. Exact FK delete/update actions and19 defaults were queried now.

| Table | Columns | Primary key | Relationships |
| --- | --- | --- | --- |
| AuthRefreshToken | 8 | RefreshTokenId | RotatedFromTokenId→AuthRefreshToken.RefreshTokenId; SessionId→AuthRefreshToken.SessionId; SessionId→AuthSession.SessionId |
| AuthSession | 8 | SessionId | UserId→User.UserId |
| BookingPickupEstimate | 10 | BookingId | BookingId→RideBooking.BookingId |
| DriverDocument | 9 | DocumentId | UserId→User.UserId; VehicleId→Vehicle.VehicleId; UserId→Vehicle.UserId |
| EmergencyContact | 7 | ContactId | UserId→User.UserId |
| GroupInvitation | 7 | InvitationId | GroupId→RideGroup.GroupId; ReceiverUserId→User.UserId; SenderUserId→User.UserId |
| GroupMembers | 5 | GroupMemberId | GroupId→RideGroup.GroupId; UserId→User.UserId |
| GroupRoute | 10 | GroupRouteId | GroupId→RideGroup.GroupId |
| GroupRouteStop | 6 | GroupRouteStopId | GroupRouteId→GroupRoute.GroupRouteId |
| GroupSchedule | 10 | GroupScheduleId | GroupRouteId→GroupRoute.GroupRouteId; GroupId→GroupRoute.GroupId |
| IssueReport | 10 | ReportId | BookingId→RideBooking.BookingId; RideShareId→RideBooking.RideShareId; ReportedByUserId→User.UserId; RideEventId→RideEvent.EventId; RideShareId→RideEvent.RideShareId; RideShareId→RideShare.RideShareId |
| JourneyPreference | 7 | JourneyPreferenceId | PreferenceId→Preference.PreferenceId; RiderTripPlanId→RiderTripPlan.TripPlanId; RideShareId→RideShare.RideShareId |
| Notification | 16 | NotificationId | BookingId→RideBooking.BookingId; RideShareId→RideBooking.RideShareId; RideEventId→RideEvent.EventId; RideShareId→RideEvent.RideShareId; RideShareId→RideShare.RideShareId; UserId→User.UserId |
| PasswordRecovery | 6 | RecoveryId | UserId→User.UserId |
| Preference | 5 | PreferenceId | CreatedByUserId→User.UserId |
| Rating | 8 | RatingId | BookingId→RideBooking.BookingId; ReviewedUserId→User.UserId; ReviewerUserId→User.UserId |
| RideBooking | 9 | BookingId | RequestId→RideRequest.RequestId; RideShareId→RideRequest.RideShareId; RiderUserId→RideRequest.RiderUserId |
| RideCostCalculation | 17 | CostCalculationId | RequestId→RideRequest.RequestId |
| RideEvent | 7 | EventId | BookingId→RideBooking.BookingId; RideShareId→RideBooking.RideShareId; RideShareId→RideShare.RideShareId; UserId→User.UserId |
| RideGroup | 6 | GroupId | CreatedByUserId→User.UserId |
| RideLiveStatus | 19 | LiveStatusId | BookingId→RideBooking.BookingId; RideShareId→RideBooking.RideShareId; UserId→RideBooking.RiderUserId; RideShareId→RideShare.RideShareId; UserId→User.UserId |
| RideMessage | 9 | MessageId | BookingId→RideBooking.BookingId; RideShareId→RideBooking.RideShareId; RecipientUserId→User.UserId; SenderUserId→User.UserId |
| RideNavigationState | 15 | RideShareId | RideShareId→RideShare.RideShareId |
| RideRequest | 18 | RequestId | InitiatedByUserId→User.UserId; RiderUserId→User.UserId; RideShareId→RideShare.RideShareId; TripPlanId→RiderTripPlan.TripPlanId; RiderUserId→RiderTripPlan.UserId |
| RiderTripPlan | 17 | TripPlanId | UserId→User.UserId |
| RideSeat | 4 | RideSeatId | BookingId→RideBooking.BookingId; RideShareId→RideBooking.RideShareId; RideShareId→RideShare.RideShareId |
| RideShare | 22 | RideShareId | DriverUserId→User.UserId; GroupId→RideGroup.GroupId; GroupScheduleId→GroupSchedule.GroupScheduleId; GroupId→GroupSchedule.GroupId; VehicleId→Vehicle.VehicleId; DriverUserId→Vehicle.UserId |
| SavedLocation | 8 | SavedLocationId | UserId→User.UserId |
| SavedRoute | 12 | SavedRouteId | UserId→User.UserId |
| ShareRide | 9 | ShareRideId | BookingId→RideBooking.BookingId; RideShareId→RideBooking.RideShareId; RideShareId→RideShare.RideShareId; SharedByUserId→User.UserId |
| Stopover | 10 | StopoverId | BookingId→RideBooking.BookingId; RideShareId→RideBooking.RideShareId; RideShareId→RideShare.RideShareId |
| User | 20 | UserId |  |
| UserPreference | 5 | UserId,PreferenceId | PreferenceId→Preference.PreferenceId; UserId→User.UserId |
| Vehicle | 16 | VehicleId | UserId→User.UserId |

## Executed aggregate integrity results

No personal/business rows or credentials were printed.65 FK anti-join aggregates per catalog returned zero orphans. Additional duplicate/negative/state queries returned zero for duplicate RideShareId+SeatNumber, duplicate booking RequestId, negative cost fields, PickedUp without PickupTime, Completed booking without DropoffTime, allocated seat tied to a different ride, Cancelled/NoShow booking still allocated, completed ride with active bookings, and reversed trip departure window. These are snapshot checks, not proof that every possible business invariant or concurrent write is correct. Empty/limited fixture populations also do not prove a transition test passed.

| Catalog | Aggregate check | Violation count |
| --- | --- | --- |
| Main | RideSeatDuplicate | 0 |
| Main | BookingRequestDuplicate | 0 |
| Main | NegativeCost | 0 |
| Testing | RideSeatDuplicate | 0 |
| Testing | BookingRequestDuplicate | 0 |
| Testing | NegativeCost | 0 |
| Main | PickedUpMissingPickupTime | 0 |
| Main | CompletedMissingDropoffTime | 0 |
| Main | AllocatedSeatWrongRide | 0 |
| Main | CancelledNoShowStillAllocated | 0 |
| Main | CompletedRideActiveBookings | 0 |
| Main | TripInvalidWindow | 0 |
| Testing | PickedUpMissingPickupTime | 0 |
| Testing | CompletedMissingDropoffTime | 0 |
| Testing | AllocatedSeatWrongRide | 0 |
| Testing | CancelledNoShowStillAllocated | 0 |
| Testing | CompletedRideActiveBookings | 0 |
| Testing | TripInvalidWindow | 0 |

## Transactions, authorization and races

| Operation | Boundary/keys | Fresh validation | Persistence |
| --- | --- | --- | --- |
| DriverRideService.UpdateRideAsync | Serializable; User(driver), optional Group, Ride; fresh parent check | OSRM before transaction; request/history and RowVersion rechecked inside | Two saves remove/recreate child graph; one transaction commit |
| RiderTripPlanService.UpdateTripPlanAsync | Serializable; User(rider), TripPlan | Active/unexpired and ANY request history rechecked inside | Preferences removed/recreated atomically; no client optimistic revision |
| RideRequestService.CreateAsync | Serializable; User(actor/driver/rider), optional Group, Ride, TripPlan; coordinated order | Fresh ride/version/plan/visibility and consent after route work | Request/fare/notification commit; stale input409 |
| BookingService.AcceptRequestAsync | Serializable; same relevant User/Group/Ride/TripPlan keys plus locked ride row | Fresh request/visibility/rowVersion/seat/terms and accepted retry handling | Booking, seats, stops, cost and notifications in coordinated transaction |
| RideLifecycleService | Existing coordinated journey locks and transactions | Actor, state, geographic next mandatory action, timing/no-show | Seats/events/fare/remaining route kept consistent; no optional-stop blocker |
| GroupService | Serializable; User or Group as required; membership/creator checks | Group active/member/owner fresh checks; template revalidated | Group/member/invitation/template updates + notifications; history retained |
| EmergencyService | Serializable; User(actor), Ride | Participant and active SOS status; same UUID exact payload check | Event/report/notification commit; postcommit hints |
| RideSharingService | Serializable; Ride shared coordination on create/revoke/read | Owner/participant and active booking on anonymous read, expiry/revocation | Secret hash stored; raw secret only one create response |
| SavedPlaces/ratings/messaging | Existing owner/participant scope plus corresponding write protections | Coordinates/limits, rating eligibility/duplicates, ClientMessageId | Preserve existing services; runtime/provider changes not inferred from UI tests |

Evidence: [DriverRideService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs:1>), [RiderTripPlanService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:1>), [RideRequestService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/RideRequest/RideRequestService.cs:1>), [BookingService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:1>), [RideLifecycleService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RideLifecycle/RideLifecycleService.cs:1>), [HumrahWriteCoordinator.cs:1](<D:/fyp_Humrah/fyp_Humrah/Infrastructure/HumrahWriteCoordinator.cs:1>), [GroupRideAccessService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/Groups/GroupRideAccessService.cs:1>). Resource/account locks are cooperative SQL/application coordination and Serializable protects the relevant reads; neither substitutes for a client version token. Shared keys between request/accept/edit mean a request winning the lock causes the edit history check to reject; an edit winning causes stale rideVersion/route/plan inputs to be rechecked. This is source reasoning, not an executed concurrent SQL race here.

## Financial algorithm (unchanged)

[CostEstimationService.cs:41](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs:41>) estimates base journey cost from routed kilometres / configured DefaultFuelEfficiencyKmPerLiter × FuelPricePerLiter, rounded to2 decimal places AwayFromZero. It uses the configured default efficiency; do not claim a per-vehicle efficiency field is authoritative when this service does not read one.

[CostAllocationService.cs:58](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostAllocation/CostAllocationService.cs:58>): cost per km = base journey cost / original route distance. Pickup/dropoff boundaries partition route segments. Segment occupancy includes driver plus passenger seats; segment contribution is per-person share × passenger seats. Shared amounts accumulate at full decimal precision and rider-facing segment increments use the existing FloorMoney difference. Eligible detour costs are distributed by passenger seat-kilometres. Additional journey distance contributes to total cost; platform fee is0 in this FYP. Driver contribution is total journey cost minus passenger totals. Monetary rounding/flooring must not be rewritten in an editor.

[CostFinalizationService.cs:306](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs:306>): current payable is capped at min(LockedAmount,MaximumAcceptedAmount), with corresponding cap adjustment, and finalization/settlement persists the existing agreed protections. Locked amount is a protective ceiling here, not a minimum charge. Booking/request acceptance checks the actual agreement and maximum contribution; a rider cannot change consent via later trip editing because ANY request history blocks those edits. EditRide currently recomputes JourneyCost using current options/verified route before requests exist; no accepted booking fare history can be touched by a successful normal edit path. Do not recompute historic amounts from a new quote in Booking Details.

MaximumAcceptedAmount belongs to CreateRideRequestDto/AcceptBookingDto and RideCostCalculation. It is not a CreateTripPlanDto field and must not be invented as an editable trip field. Decimal precision is in the column inventory below; nullable final/current amounts remain unavailable until the server sets them, not zero-valued success.

## Date, ordering and state consistency

Driver/trip writes convert DateTimeOffset to UTC before SQL. SQL datetime2 does not retain DateTime.Kind. Existing driver departure parsing reconstructs unzoned saved UTC; trip mapping uses ReadUtcTime; booking mapping uses AsUtc. Group schedule TimeOnly is Pakistan wall time, DateOnly is a calendar date; Monday bit1 toSunday64 agrees on both sides, and occurrence dates convert via+5/-5 hours. New editors must convert a selected local time once and preserve canonical UTC comparisons. Do not treat .toLocal() as a universal fix for an unzoned SQL UTC string.

Mandatory passenger sequence is RouteKm then stable StopoverId, not request acceptance/insertion order; interleaving is supported. Lifecycle next-stop checks and permission flags reference that mandatory sequence. Optional driver waypoints may retire through reliable GPS progress or later passenger actions; they do not add dwell or prevent passenger actions/completion. Retired means inactive for navigation, not physically visited. Existing manual compatibility completion is not a new required UI step. Cancellation uses the same CanCancelBooking rule in booking projection and lifecycle: ride Scheduled, future departure, booking Confirmed and no pickup. This comparison found no source mismatch in that rule.

## Groups, safety and sharing integrity

Creator/member restrictions and active group checks are server-side. GroupFirst public release is30 minutes after CreatedAt, not30 minutes before departure; visibility is applied before candidate limiting and rechecked for request/booking. Per-driver/schedule/Pakistan-date duplicate active offers are checked under shared keys. Template routes and group identity cannot be silently altered through edit. Membership changes preserve existing booking history; accepted retry access is deliberately treated separately from new offer visibility. No phone invitation or admin functionality is required.

SOS deduplicates actor+UUID and exact serialized payload under actor/ride locks; issue reporting has no equivalent idempotency key, so its UI blocks blind replay. Notifications are in-app records, not proof of emergency contact/SMS dispatch. Sharing stores only hash, returns fragment secret once, and each anonymous read checks current owner participation and only owner location with sharing/freshness conditions. New viewer is self-contained inline markup/script/style. Raw tokens are not returned in history or logged in URL query by this implementation. Browser/network delivery and multi-party privacy are still NOT TESTED live.

## Defaults

| Table | Column | Default constraint | Definition |
| --- | --- | --- | --- |
| AuthRefreshToken | CreatedAt | DF_AuthRefreshToken_Created | (sysutcdatetime()) |
| AuthSession | CreatedAt | DF_AuthSession_Created | (sysutcdatetime()) |
| JourneyPreference | AllowCompromise | DF_JourneyPreference_AllowCompromise | ((0)) |
| PasswordRecovery | CreatedAt | DF_PasswordRecovery_Created | (sysutcdatetime()) |
| RideNavigationState | ConsecutiveOffRoute | DF__RideNavig__Conse__2334397B | ((0)) |
| RideNavigationState | GeometryLengthMeters | DF__RideNavig__Geome__22401542 | ((0)) |
| RideNavigationState | GeometryProgressMeters | DF__RideNavig__Geome__214BF109 | ((0)) |
| RiderTripPlan | TripMode | DF_RiderTripPlan_TripMode | ('Scheduled') |
| RideShare | RideMode | DF_RideShare_RideMode | ('Scheduled') |
| SavedLocation | CreatedAt | DF_SavedLocation_Created | (sysutcdatetime()) |
| SavedRoute | CreatedAt | DF_SavedRoute_Created | (sysutcdatetime()) |
| SavedRoute | StopoversJson | DF_SavedRoute_Stopovers | (N'[]') |
| ShareRide | IncludeOwnLocation | DF_ShareRide_OwnLocation | ((0)) |
| User | AccessFailedCount | DF__User__AccessFail__51300E55 | ((0)) |
| User | EmailConfirmed | DF__User__EmailConfi__4E53A1AA | ((0)) |
| User | LockoutEnabled | DF__User__LockoutEna__503BEA1C | ((1)) |
| User | PhoneNumberConfirmed | DF__User__PhoneNumbe__4F47C5E3 | ((0)) |
| UserPreference | AllowCompromise | DF_UserPreference_AllowCompromise | ((0)) |
| Vehicle | IsActive | DF_Vehicle_IsActive | ((1)) |

## Check constraints

| Table | Name | Definition | Disabled |
| --- | --- | --- | --- |
| AuthRefreshToken | CK_AuthRefreshToken_Expiry | ([ExpiresAt]>[CreatedAt]) | false |
| AuthRefreshToken | CK_AuthRefreshToken_NotSelf | ([RotatedFromTokenId] IS NULL OR [RotatedFromTokenId]<>[RefreshTokenId]) | false |
| AuthSession | CK_AuthSession_Expiry | ([ExpiresAt]>[CreatedAt]) | false |
| DriverDocument | CK_DriverDocument_DocumentType | ([DocumentType]='VEHICLE_SIDE' OR [DocumentType]='VEHICLE_REAR' OR [DocumentType]='VEHICLE_FRONT' OR [DocumentType]='VEHICLE_REGISTRATION' OR [DocumentType]='LICENSE' OR [DocumentType]='IDENTITY_PHOTO' OR [DocumentType]='CNIC_BACK' OR [DocumentType]='CNIC_FRONT') | false |
| DriverDocument | CK_DriverDocument_VehicleType | ([VehicleId] IS NULL OR [UserId] IS NOT NULL AND [DocumentType] IS NOT NULL AND ([DocumentType]='VEHICLE_SIDE' OR [DocumentType]='VEHICLE_REAR' OR [DocumentType]='VEHICLE_FRONT' OR [DocumentType]='VEHICLE_REGISTRATION')) | false |
| DriverDocument | CK_DriverDocument_VerificationStatus | ([VerificationStatus]='Rejected' OR [VerificationStatus]='Approved' OR [VerificationStatus]='Pending') | false |
| Rating | CK_Rating_ValidSubmission | ([BookingId] IS NOT NULL AND [ReviewerUserId] IS NOT NULL AND [ReviewedUserId] IS NOT NULL AND ([Score]>=(1) AND [Score]<=(5)) AND [ReviewerUserId]<>[ReviewedUserId]) | false |
| RiderTripPlan | CK_RiderTripPlan_TripMode | ([TripMode]='Scheduled' OR [TripMode]='Instant') | false |
| RideShare | CK_RideShare_RideMode | ([RideMode]='Scheduled' OR [RideMode]='Instant') | false |
| SavedLocation | CK_SavedLocation_Coordinates | ([Latitude]>=(-90) AND [Latitude]<=(90) AND ([Longitude]>=(-180) AND [Longitude]<=(180))) | false |
| SavedRoute | CK_SavedRoute_Coordinates | ([OriginLatitude]>=(-90) AND [OriginLatitude]<=(90) AND ([DestinationLatitude]>=(-90) AND [DestinationLatitude]<=(90)) AND ([OriginLongitude]>=(-180) AND [OriginLongitude]<=(180)) AND ([DestinationLongitude]>=(-180) AND [DestinationLongitude]<=(180))) | false |
| SavedRoute | CK_SavedRoute_Stopovers | (isjson([StopoversJson],ARRAY)=(1) AND datalength([StopoversJson])<=(16384)) | false |
| ShareRide | CK_ShareRide_BoundBooking | ([BookingId] IS NULL OR [RideShareId] IS NOT NULL AND [SharedByUserId] IS NOT NULL AND [ShareTokenHash] IS NOT NULL AND [CreatedAt] IS NOT NULL AND [ExpiresAt] IS NOT NULL AND [ExpiresAt]>[CreatedAt]) | false |
| User | CK_User_EmailOrPhone | (nullif(ltrim(rtrim([Email])),N'') IS NOT NULL OR nullif(ltrim(rtrim([PhoneNumber])),N'') IS NOT NULL) | false |
| Vehicle | CK_Vehicle_ActiveDates | ([IsActive]=(1) AND [DeletedAt] IS NULL AND [DeactivatedAt] IS NULL OR [IsActive]=(0) AND [DeactivatedAt] IS NOT NULL AND ([DeletedAt] IS NULL OR [DeletedAt]>=[DeactivatedAt])) | false |
| Vehicle | CK_Vehicle_ModelYear | ([ModelYear]>=(1980) AND [ModelYear]<=(2100)) | false |
| Vehicle | CK_Vehicle_PassengerCapacity | ([PassengerCapacity]>(0)) | false |
| Vehicle | CK_Vehicle_Removal | ([DeletedAt] IS NULL OR [IsActive]=(0)) | false |
| Vehicle | CK_Vehicle_Type | ([VehicleType]='Motorcycle' OR [VehicleType]='Car') | false |

## FK actions and trust

| Table | Name | Delete | Update | Disabled | Not trusted |
| --- | --- | --- | --- | --- | --- |
| AuthRefreshToken | FK_AuthRefreshToken_PreviousSameSession | NO_ACTION | NO_ACTION | false | false |
| AuthRefreshToken | FK_AuthRefreshToken_Session | NO_ACTION | NO_ACTION | false | false |
| AuthSession | FK_AuthSession_User | NO_ACTION | NO_ACTION | false | false |
| BookingPickupEstimate | FK_BookingPickupEstimate_BookingId_RideBooking | NO_ACTION | NO_ACTION | false | false |
| DriverDocument | FK_DriverDocument_UserId_User | NO_ACTION | NO_ACTION | false | false |
| DriverDocument | FK_DriverDocument_VehicleOwner | NO_ACTION | NO_ACTION | false | false |
| EmergencyContact | FK_EmergencyContact_UserId_User | NO_ACTION | NO_ACTION | false | false |
| GroupInvitation | FK_GroupInvitation_GroupId_RideGroup | NO_ACTION | NO_ACTION | false | false |
| GroupInvitation | FK_GroupInvitation_ReceiverUserId_User | NO_ACTION | NO_ACTION | false | false |
| GroupInvitation | FK_GroupInvitation_SenderUserId_User | NO_ACTION | NO_ACTION | false | false |
| GroupMembers | FK_GroupMembers_GroupId_RideGroup | NO_ACTION | NO_ACTION | false | false |
| GroupMembers | FK_GroupMembers_UserId_User | NO_ACTION | NO_ACTION | false | false |
| GroupRoute | FK_GroupRoute_GroupId_RideGroup | NO_ACTION | NO_ACTION | false | false |
| GroupRouteStop | FK_GroupRouteStop_GroupRouteId_GroupRoute | NO_ACTION | NO_ACTION | false | false |
| GroupSchedule | FK_GroupSchedule_GroupRouteId_GroupId_GroupRoute | NO_ACTION | NO_ACTION | false | false |
| IssueReport | FK_IssueReport_BookingId_RideShareId_RideBooking | NO_ACTION | NO_ACTION | false | false |
| IssueReport | FK_IssueReport_ReportedByUserId_User | NO_ACTION | NO_ACTION | false | false |
| IssueReport | FK_IssueReport_RideEventId_RideShareId_RideEvent | NO_ACTION | NO_ACTION | false | false |
| IssueReport | FK_IssueReport_RideShareId_RideShare | NO_ACTION | NO_ACTION | false | false |
| JourneyPreference | FK_JourneyPreference_PreferenceId_Preference | NO_ACTION | NO_ACTION | false | false |
| JourneyPreference | FK_JourneyPreference_RiderTripPlanId_RiderTripPlan | NO_ACTION | NO_ACTION | false | false |
| JourneyPreference | FK_JourneyPreference_RideShareId_RideShare | NO_ACTION | NO_ACTION | false | false |
| Notification | FK_Notification_BookingId_RideShareId_RideBooking | NO_ACTION | NO_ACTION | false | false |
| Notification | FK_Notification_RideEventId_RideShareId_RideEvent | NO_ACTION | NO_ACTION | false | false |
| Notification | FK_Notification_RideShareId_RideShare | NO_ACTION | NO_ACTION | false | false |
| Notification | FK_Notification_UserId_User | NO_ACTION | NO_ACTION | false | false |
| PasswordRecovery | FK_PasswordRecovery_User | NO_ACTION | NO_ACTION | false | false |
| Preference | FK_Preference_CreatedByUserId_User | NO_ACTION | NO_ACTION | false | false |
| Rating | FK_Rating_BookingId_RideBooking | NO_ACTION | NO_ACTION | false | false |
| Rating | FK_Rating_ReviewedUserId_User | NO_ACTION | NO_ACTION | false | false |
| Rating | FK_Rating_ReviewerUserId_User | NO_ACTION | NO_ACTION | false | false |
| RideBooking | FK_RideBooking_RequestId_RideShareId_RiderUserId_RideRequest | NO_ACTION | NO_ACTION | false | false |
| RideCostCalculation | FK_RideCostCalculation_RequestId_RideRequest | NO_ACTION | NO_ACTION | false | false |
| RideEvent | FK_RideEvent_BookingId_RideShareId_RideBooking | NO_ACTION | NO_ACTION | false | false |
| RideEvent | FK_RideEvent_RideShareId_RideShare | NO_ACTION | NO_ACTION | false | false |
| RideEvent | FK_RideEvent_UserId_User | NO_ACTION | NO_ACTION | false | false |
| RideGroup | FK_RideGroup_CreatedByUserId_User | NO_ACTION | NO_ACTION | false | false |
| RideLiveStatus | FK_RideLiveStatus_BookingId_RideShareId_UserId_RideBooking | NO_ACTION | NO_ACTION | false | false |
| RideLiveStatus | FK_RideLiveStatus_RideShareId_RideShare | NO_ACTION | NO_ACTION | false | false |
| RideLiveStatus | FK_RideLiveStatus_UserId_User | NO_ACTION | NO_ACTION | false | false |
| RideMessage | FK_RideMessage_BookingId_RideShareId_RideBooking | NO_ACTION | NO_ACTION | false | false |
| RideMessage | FK_RideMessage_RecipientUserId_User | NO_ACTION | NO_ACTION | false | false |
| RideMessage | FK_RideMessage_SenderUserId_User | NO_ACTION | NO_ACTION | false | false |
| RideNavigationState | FK_RideNavigationState_RideShare | NO_ACTION | NO_ACTION | false | false |
| RideRequest | FK_RideRequest_InitiatedByUserId_User | NO_ACTION | NO_ACTION | false | false |
| RideRequest | FK_RideRequest_RiderUserId_User | NO_ACTION | NO_ACTION | false | false |
| RideRequest | FK_RideRequest_RideShareId_RideShare | NO_ACTION | NO_ACTION | false | false |
| RideRequest | FK_RideRequest_TripPlanId_RiderUserId_RiderTripPlan | NO_ACTION | NO_ACTION | false | false |
| RiderTripPlan | FK_RiderTripPlan_UserId_User | NO_ACTION | NO_ACTION | false | false |
| RideSeat | FK_RideSeat_BookingId_RideShareId_RideBooking | NO_ACTION | NO_ACTION | false | false |
| RideSeat | FK_RideSeat_RideShareId_RideShare | NO_ACTION | NO_ACTION | false | false |
| RideShare | FK_RideShare_DriverUserId_User | NO_ACTION | NO_ACTION | false | false |
| RideShare | FK_RideShare_GroupId_RideGroup | NO_ACTION | NO_ACTION | false | false |
| RideShare | FK_RideShare_GroupScheduleId_GroupId_GroupSchedule | NO_ACTION | NO_ACTION | false | false |
| RideShare | FK_RideShare_VehicleId_DriverUserId_Vehicle | NO_ACTION | NO_ACTION | false | false |
| SavedLocation | FK_SavedLocation_User | NO_ACTION | NO_ACTION | false | false |
| SavedRoute | FK_SavedRoute_User | NO_ACTION | NO_ACTION | false | false |
| ShareRide | FK_ShareRide_BookingRide | NO_ACTION | NO_ACTION | false | false |
| ShareRide | FK_ShareRide_RideShareId_RideShare | NO_ACTION | NO_ACTION | false | false |
| ShareRide | FK_ShareRide_SharedByUserId_User | NO_ACTION | NO_ACTION | false | false |
| Stopover | FK_Stopover_BookingId_RideShareId_RideBooking | NO_ACTION | NO_ACTION | false | false |
| Stopover | FK_Stopover_RideShareId_RideShare | NO_ACTION | NO_ACTION | false | false |
| UserPreference | FK_UserPreference_PreferenceId_Preference | NO_ACTION | NO_ACTION | false | false |
| UserPreference | FK_UserPreference_UserId_User | NO_ACTION | NO_ACTION | false | false |
| Vehicle | FK_Vehicle_UserId_User | NO_ACTION | NO_ACTION | false | false |

## Index/unique constraints

| Table | Name | Key columns | PK | Unique | Filter |
| --- | --- | --- | --- | --- | --- |
| AuthRefreshToken | IX_AuthRefreshToken_Session | SessionId | false | false | — |
| AuthRefreshToken | PK_AuthRefreshToken | RefreshTokenId | true | true | — |
| AuthRefreshToken | UQ_AuthRefreshToken_Hash | TokenHash | false | true | — |
| AuthRefreshToken | UQ_AuthRefreshToken_Id_Session | RefreshTokenId,SessionId | false | true | — |
| AuthRefreshToken | UX_AuthRefreshToken_Rotation | RotatedFromTokenId | false | true | ([RotatedFromTokenId] IS NOT NULL) |
| AuthSession | IX_AuthSession_User | UserId,ExpiresAt | false | false | — |
| AuthSession | PK_AuthSession | SessionId | true | true | — |
| BookingPickupEstimate | PK_BookingPickupEstimate | BookingId | true | true | — |
| DriverDocument | IX_DriverDocument_UserId_Status | UserId,VerificationStatus | false | false | — |
| DriverDocument | IX_DriverDocument_VehicleOwner | VehicleId,UserId | false | false | ([VehicleId] IS NOT NULL) |
| DriverDocument | PK_DriverDocument | DocumentId | true | true | — |
| DriverDocument | UX_DriverDocument_Vehicle_Type_Pending | UserId,DocumentType,VehicleId | false | true | ([UserId] IS NOT NULL AND [DocumentType] IS NOT NULL AND [VerificationStatus]='Pending') |
| EmergencyContact | PK_EmergencyContact | ContactId | true | true | — |
| GroupInvitation | PK_GroupInvitation | InvitationId | true | true | — |
| GroupInvitation | UX_GroupInvitation_Pending | GroupId,ReceiverUserId | false | true | ([GroupId] IS NOT NULL AND [ReceiverUserId] IS NOT NULL AND [InvitationStatus]='Pending') |
| GroupMembers | PK_GroupMembers | GroupMemberId | true | true | — |
| GroupMembers | UX_GroupMembers_Group_User | GroupId,UserId | false | true | ([GroupId] IS NOT NULL AND [UserId] IS NOT NULL) |
| GroupRoute | PK_GroupRoute | GroupRouteId | true | true | — |
| GroupRoute | UQ_GroupRoute_GroupRouteId_GroupId | GroupRouteId,GroupId | false | true | — |
| GroupRouteStop | PK_GroupRouteStop | GroupRouteStopId | true | true | — |
| GroupRouteStop | UX_GroupRouteStop_Route_Order | GroupRouteId,StopOrder | false | true | ([GroupRouteId] IS NOT NULL AND [StopOrder] IS NOT NULL) |
| GroupSchedule | PK_GroupSchedule | GroupScheduleId | true | true | — |
| GroupSchedule | UQ_GroupSchedule_GroupScheduleId_GroupId | GroupScheduleId,GroupId | false | true | — |
| IssueReport | PK_IssueReport | ReportId | true | true | — |
| JourneyPreference | PK_JourneyPreference | JourneyPreferenceId | true | true | — |
| Notification | IX_Notification_DeliveryDue | UserId,AttemptCount,AcknowledgedAt,DeliveryStatus,NextAttemptAt,NotificationId | false | false | — |
| Notification | IX_Notification_User_Inbox | IsRead,UserId,NotificationId | false | false | — |
| Notification | PK_Notification | NotificationId | true | true | — |
| Notification | UX_Notification_User_Dedup | UserId,DedupKey | false | true | ([DedupKey] IS NOT NULL) |
| PasswordRecovery | PK_PasswordRecovery | RecoveryId | true | true | — |
| PasswordRecovery | UQ_PasswordRecovery_Hash | CodeHash | false | true | — |
| PasswordRecovery | UX_PasswordRecovery_ActiveUser | UserId | false | true | ([ConsumedAt] IS NULL AND [RevokedAt] IS NULL) |
| Preference | PK_Preference | PreferenceId | true | true | — |
| Preference | UX_Preference_Code | PreferenceCode | false | true | ([PreferenceCode] IS NOT NULL) |
| Rating | PK_Rating | RatingId | true | true | — |
| Rating | UX_Rating_Booking_Reviewer | BookingId,ReviewerUserId | false | true | — |
| RideBooking | PK_RideBooking | BookingId | true | true | — |
| RideBooking | UQ_RideBooking_BookingId_RideShareId | BookingId,RideShareId | false | true | — |
| RideBooking | UQ_RideBooking_BookingId_RideShareId_RiderUserId | BookingId,RideShareId,RiderUserId | false | true | — |
| RideBooking | UX_RideBooking_Request | RequestId | false | true | ([RequestId] IS NOT NULL) |
| RideCostCalculation | PK_RideCostCalculation | CostCalculationId | true | true | — |
| RideEvent | PK_RideEvent | EventId | true | true | — |
| RideEvent | UQ_RideEvent_EventId_RideShareId | EventId,RideShareId | false | true | — |
| RideGroup | PK_RideGroup | GroupId | true | true | — |
| RideLiveStatus | PK_RideLiveStatus | LiveStatusId | true | true | — |
| RideMessage | IX_RideMessage_Booking_Message | RideShareId,SenderUserId,RecipientUserId,ReadAt,BookingId,MessageId | false | false | — |
| RideMessage | IX_RideMessage_Recipient_Booking_Unread | RideShareId,SenderUserId,ReadAt,RecipientUserId,BookingId,MessageId | false | false | ([ReadAt] IS NULL) |
| RideMessage | PK_RideMessage | MessageId | true | true | — |
| RideMessage | UX_RideMessage_Sender_ClientId | SenderUserId,ClientMessageId | false | true | ([SenderUserId] IS NOT NULL AND [ClientMessageId] IS NOT NULL) |
| RideNavigationState | PK__RideNavi__65B352F42209017F | RideShareId | true | true | — |
| RideRequest | PK_RideRequest | RequestId | true | true | — |
| RideRequest | UQ_RideRequest_RequestId_RideShareId_RiderUserId | RequestId,RideShareId,RiderUserId | false | true | — |
| RideRequest | UX_RideRequest_Active_Ride_Rider | RideShareId,RiderUserId | false | true | ([RideShareId] IS NOT NULL AND [RiderUserId] IS NOT NULL AND ([RequestStatus] IN ('Pending', 'Accepted'))) |
| RiderTripPlan | PK_RiderTripPlan | TripPlanId | true | true | — |
| RiderTripPlan | UQ_RiderTripPlan_TripPlanId_UserId | TripPlanId,UserId | false | true | — |
| RideSeat | PK_RideSeat | RideSeatId | true | true | — |
| RideSeat | UX_RideSeat_Ride_SeatNumber | RideShareId,SeatNumber | false | true | ([RideShareId] IS NOT NULL AND [SeatNumber] IS NOT NULL) |
| RideShare | PK_RideShare | RideShareId | true | true | — |
| SavedLocation | IX_SavedLocation_User | UserId,SavedLocationId | false | false | — |
| SavedLocation | PK_SavedLocation | SavedLocationId | true | true | — |
| SavedRoute | IX_SavedRoute_User | UserId,SavedRouteId | false | false | — |
| SavedRoute | PK_SavedRoute | SavedRouteId | true | true | — |
| ShareRide | IX_ShareRide_Owner | SharedByUserId,RideShareId,ExpiresAt | false | false | — |
| ShareRide | PK_ShareRide | ShareRideId | true | true | — |
| ShareRide | UX_ShareRide_TokenHash | ShareTokenHash | false | true | ([ShareTokenHash] IS NOT NULL) |
| Stopover | PK_Stopover | StopoverId | true | true | — |
| User | PK_User | UserId | true | true | — |
| User | UX_User_NormalizedEmail | NormalizedEmail | false | true | ([NormalizedEmail] IS NOT NULL) |
| User | UX_User_PhoneNumber | PhoneNumber | false | true | ([PhoneNumber] IS NOT NULL) |
| UserPreference | PK_UserPreference | UserId,PreferenceId | true | true | — |
| Vehicle | IX_Vehicle_UserId | UserId | false | false | — |
| Vehicle | PK_Vehicle | VehicleId | true | true | — |
| Vehicle | UQ_Vehicle_VehicleId_UserId | VehicleId,UserId | false | true | — |
| Vehicle | UX_Vehicle_Authority_Registration | RegistrationAuthority,NormalizedRegistrationNumber | false | true | ([RegistrationAuthority] IS NOT NULL AND [RegistrationNumber] IS NOT NULL) |

## Complete column metadata: nullability/precision/rowversions

| Table | Column | SQL type | Bytes | Precision | Scale | Nullable | Identity |
| --- | --- | --- | --- | --- | --- | --- | --- |
| AuthRefreshToken | RefreshTokenId | bigint | 8 | 19 | 0 | false | true |
| AuthRefreshToken | SessionId | uniqueidentifier | 16 | 0 | 0 | false | false |
| AuthRefreshToken | TokenHash | binary | 32 | 0 | 0 | false | false |
| AuthRefreshToken | CreatedAt | datetime2 | 8 | 27 | 7 | false | false |
| AuthRefreshToken | ExpiresAt | datetime2 | 8 | 27 | 7 | false | false |
| AuthRefreshToken | ConsumedAt | datetime2 | 8 | 27 | 7 | true | false |
| AuthRefreshToken | RevokedAt | datetime2 | 8 | 27 | 7 | true | false |
| AuthRefreshToken | RotatedFromTokenId | bigint | 8 | 19 | 0 | true | false |
| AuthSession | SessionId | uniqueidentifier | 16 | 0 | 0 | false | false |
| AuthSession | UserId | int | 4 | 10 | 0 | false | false |
| AuthSession | CreatedAt | datetime2 | 8 | 27 | 7 | false | false |
| AuthSession | ExpiresAt | datetime2 | 8 | 27 | 7 | false | false |
| AuthSession | DeviceLabel | nvarchar | 200 | 0 | 0 | true | false |
| AuthSession | LastUsedAt | datetime2 | 8 | 27 | 7 | true | false |
| AuthSession | RevokedAt | datetime2 | 8 | 27 | 7 | true | false |
| AuthSession | RevocationReason | varchar | 32 | 0 | 0 | true | false |
| BookingPickupEstimate | BookingId | int | 4 | 10 | 0 | false | false |
| BookingPickupEstimate | DriverDistanceToPickupKm | decimal | 9 | 10 | 3 | true | false |
| BookingPickupEstimate | DriverEtaToPickupMinutes | smallint | 2 | 5 | 0 | true | false |
| BookingPickupEstimate | DriverEstimatedArrivalAt | datetime2 | 8 | 27 | 7 | true | false |
| BookingPickupEstimate | RiderDistanceToPickupKm | decimal | 9 | 10 | 3 | true | false |
| BookingPickupEstimate | RiderEtaToPickupMinutes | smallint | 2 | 5 | 0 | true | false |
| BookingPickupEstimate | EstimateMethod | varchar | 20 | 0 | 0 | true | false |
| BookingPickupEstimate | DriverLocationCapturedAt | datetime2 | 8 | 27 | 7 | true | false |
| BookingPickupEstimate | RiderLocationCapturedAt | datetime2 | 8 | 27 | 7 | true | false |
| BookingPickupEstimate | CalculatedAt | datetime2 | 8 | 27 | 7 | true | false |
| DriverDocument | DocumentId | int | 4 | 10 | 0 | false | true |
| DriverDocument | UserId | int | 4 | 10 | 0 | true | false |
| DriverDocument | DocumentType | varchar | 30 | 0 | 0 | true | false |
| DriverDocument | DocumentNumber | nvarchar | 200 | 0 | 0 | true | false |
| DriverDocument | DocumentPath | nvarchar | 1000 | 0 | 0 | true | false |
| DriverDocument | ExpiryDate | date | 3 | 10 | 0 | true | false |
| DriverDocument | VerificationStatus | varchar | 20 | 0 | 0 | true | false |
| DriverDocument | UploadedAt | datetime2 | 8 | 27 | 7 | true | false |
| DriverDocument | VehicleId | int | 4 | 10 | 0 | true | false |
| EmergencyContact | ContactId | int | 4 | 10 | 0 | false | true |
| EmergencyContact | UserId | int | 4 | 10 | 0 | true | false |
| EmergencyContact | ContactName | nvarchar | 200 | 0 | 0 | true | false |
| EmergencyContact | PhoneNumber | nvarchar | 60 | 0 | 0 | true | false |
| EmergencyContact | Relationship | nvarchar | 100 | 0 | 0 | true | false |
| EmergencyContact | IsPrimary | bit | 1 | 1 | 0 | true | false |
| EmergencyContact | IsActive | bit | 1 | 1 | 0 | true | false |
| GroupInvitation | InvitationId | int | 4 | 10 | 0 | false | true |
| GroupInvitation | GroupId | int | 4 | 10 | 0 | true | false |
| GroupInvitation | SenderUserId | int | 4 | 10 | 0 | true | false |
| GroupInvitation | ReceiverUserId | int | 4 | 10 | 0 | true | false |
| GroupInvitation | InvitationStatus | varchar | 20 | 0 | 0 | true | false |
| GroupInvitation | SentAt | datetime2 | 8 | 27 | 7 | true | false |
| GroupInvitation | ExpiresAt | datetime2 | 8 | 27 | 7 | true | false |
| GroupMembers | GroupMemberId | int | 4 | 10 | 0 | false | true |
| GroupMembers | GroupId | int | 4 | 10 | 0 | true | false |
| GroupMembers | UserId | int | 4 | 10 | 0 | true | false |
| GroupMembers | MembershipStatus | varchar | 20 | 0 | 0 | true | false |
| GroupMembers | JoinedAt | datetime2 | 8 | 27 | 7 | true | false |
| GroupRoute | GroupRouteId | int | 4 | 10 | 0 | false | true |
| GroupRoute | GroupId | int | 4 | 10 | 0 | true | false |
| GroupRoute | RouteName | nvarchar | 200 | 0 | 0 | true | false |
| GroupRoute | Origin | nvarchar | 400 | 0 | 0 | true | false |
| GroupRoute | Destination | nvarchar | 400 | 0 | 0 | true | false |
| GroupRoute | OriginLatitude | decimal | 5 | 9 | 6 | true | false |
| GroupRoute | OriginLongitude | decimal | 5 | 9 | 6 | true | false |
| GroupRoute | DestinationLatitude | decimal | 5 | 9 | 6 | true | false |
| GroupRoute | DestinationLongitude | decimal | 5 | 9 | 6 | true | false |
| GroupRoute | IsActive | bit | 1 | 1 | 0 | true | false |
| GroupRouteStop | GroupRouteStopId | int | 4 | 10 | 0 | false | true |
| GroupRouteStop | GroupRouteId | int | 4 | 10 | 0 | true | false |
| GroupRouteStop | StopOrder | int | 4 | 10 | 0 | true | false |
| GroupRouteStop | LocationName | nvarchar | 400 | 0 | 0 | true | false |
| GroupRouteStop | Latitude | decimal | 5 | 9 | 6 | true | false |
| GroupRouteStop | Longitude | decimal | 5 | 9 | 6 | true | false |
| GroupSchedule | GroupScheduleId | int | 4 | 10 | 0 | false | true |
| GroupSchedule | GroupRouteId | int | 4 | 10 | 0 | true | false |
| GroupSchedule | GroupId | int | 4 | 10 | 0 | true | false |
| GroupSchedule | DaysOfWeekMask | tinyint | 1 | 3 | 0 | true | false |
| GroupSchedule | DepartureTime | time | 5 | 16 | 7 | true | false |
| GroupSchedule | WindowStartTime | time | 5 | 16 | 7 | true | false |
| GroupSchedule | WindowEndTime | time | 5 | 16 | 7 | true | false |
| GroupSchedule | EffectiveFrom | date | 3 | 10 | 0 | true | false |
| GroupSchedule | EffectiveUntil | date | 3 | 10 | 0 | true | false |
| GroupSchedule | IsActive | bit | 1 | 1 | 0 | true | false |
| IssueReport | ReportId | int | 4 | 10 | 0 | false | true |
| IssueReport | ReportedByUserId | int | 4 | 10 | 0 | true | false |
| IssueReport | RideShareId | int | 4 | 10 | 0 | true | false |
| IssueReport | BookingId | int | 4 | 10 | 0 | true | false |
| IssueReport | RideEventId | int | 4 | 10 | 0 | true | false |
| IssueReport | Title | nvarchar | 300 | 0 | 0 | true | false |
| IssueReport | Description | nvarchar | 4000 | 0 | 0 | true | false |
| IssueReport | ReportStatus | varchar | 20 | 0 | 0 | true | false |
| IssueReport | CreatedAt | datetime2 | 8 | 27 | 7 | true | false |
| IssueReport | ResolvedAt | datetime2 | 8 | 27 | 7 | true | false |
| JourneyPreference | JourneyPreferenceId | int | 4 | 10 | 0 | false | true |
| JourneyPreference | PreferenceId | int | 4 | 10 | 0 | true | false |
| JourneyPreference | RiderTripPlanId | int | 4 | 10 | 0 | true | false |
| JourneyPreference | RideShareId | int | 4 | 10 | 0 | true | false |
| JourneyPreference | BooleanValue | bit | 1 | 1 | 0 | true | false |
| JourneyPreference | NumberValue | int | 4 | 10 | 0 | true | false |
| JourneyPreference | AllowCompromise | bit | 1 | 1 | 0 | false | false |
| Notification | NotificationId | int | 4 | 10 | 0 | false | true |
| Notification | UserId | int | 4 | 10 | 0 | true | false |
| Notification | Title | nvarchar | 300 | 0 | 0 | true | false |
| Notification | Message | nvarchar | 2000 | 0 | 0 | true | false |
| Notification | NotificationType | varchar | 50 | 0 | 0 | true | false |
| Notification | RideShareId | int | 4 | 10 | 0 | true | false |
| Notification | BookingId | int | 4 | 10 | 0 | true | false |
| Notification | RideEventId | int | 4 | 10 | 0 | true | false |
| Notification | DedupKey | nvarchar | 320 | 0 | 0 | true | false |
| Notification | IsRead | bit | 1 | 1 | 0 | true | false |
| Notification | DeliveryStatus | varchar | 20 | 0 | 0 | true | false |
| Notification | AttemptCount | int | 4 | 10 | 0 | true | false |
| Notification | LastAttemptAt | datetime2 | 8 | 27 | 7 | true | false |
| Notification | NextAttemptAt | datetime2 | 8 | 27 | 7 | true | false |
| Notification | AcknowledgedAt | datetime2 | 8 | 27 | 7 | true | false |
| Notification | CreatedAt | datetime2 | 8 | 27 | 7 | true | false |
| PasswordRecovery | RecoveryId | bigint | 8 | 19 | 0 | false | true |
| PasswordRecovery | UserId | int | 4 | 10 | 0 | false | false |
| PasswordRecovery | CodeHash | binary | 32 | 0 | 0 | false | false |
| PasswordRecovery | CreatedAt | datetime2 | 8 | 27 | 7 | false | false |
| PasswordRecovery | ConsumedAt | datetime2 | 8 | 27 | 7 | true | false |
| PasswordRecovery | RevokedAt | datetime2 | 8 | 27 | 7 | true | false |
| Preference | PreferenceId | int | 4 | 10 | 0 | false | true |
| Preference | PreferenceCode | varchar | 60 | 0 | 0 | true | false |
| Preference | PreferenceName | nvarchar | 200 | 0 | 0 | true | false |
| Preference | ValueType | varchar | 10 | 0 | 0 | true | false |
| Preference | CreatedByUserId | int | 4 | 10 | 0 | true | false |
| Rating | RatingId | int | 4 | 10 | 0 | false | true |
| Rating | BookingId | int | 4 | 10 | 0 | true | false |
| Rating | ReviewerUserId | int | 4 | 10 | 0 | true | false |
| Rating | ReviewedUserId | int | 4 | 10 | 0 | true | false |
| Rating | Score | int | 4 | 10 | 0 | true | false |
| Rating | ReviewText | nvarchar | 2000 | 0 | 0 | true | false |
| Rating | CreatedAt | datetime2 | 8 | 27 | 7 | true | false |
| Rating | FeedbackTagsJson | nvarchar | 800 | 0 | 0 | true | false |
| RideBooking | BookingId | int | 4 | 10 | 0 | false | true |
| RideBooking | RequestId | int | 4 | 10 | 0 | true | false |
| RideBooking | RideShareId | int | 4 | 10 | 0 | true | false |
| RideBooking | RiderUserId | int | 4 | 10 | 0 | true | false |
| RideBooking | BookingStatus | varchar | 20 | 0 | 0 | true | false |
| RideBooking | ConfirmedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideBooking | ScheduledPickupAt | datetime2 | 8 | 27 | 7 | true | false |
| RideBooking | PickupTime | datetime2 | 8 | 27 | 7 | true | false |
| RideBooking | DropoffTime | datetime2 | 8 | 27 | 7 | true | false |
| RideCostCalculation | CostCalculationId | int | 4 | 10 | 0 | false | true |
| RideCostCalculation | RequestId | int | 4 | 10 | 0 | true | false |
| RideCostCalculation | CalculationStatus | varchar | 20 | 0 | 0 | true | false |
| RideCostCalculation | JourneyCostSnapshot | decimal | 9 | 12 | 2 | true | false |
| RideCostCalculation | EstimatedAmount | decimal | 9 | 12 | 2 | true | false |
| RideCostCalculation | LockedAmount | decimal | 9 | 12 | 2 | true | false |
| RideCostCalculation | MaximumAcceptedAmount | decimal | 9 | 12 | 2 | true | false |
| RideCostCalculation | CurrentAmount | decimal | 9 | 12 | 2 | true | false |
| RideCostCalculation | FinalAmount | decimal | 9 | 12 | 2 | true | false |
| RideCostCalculation | SharedDistanceKm | decimal | 9 | 10 | 3 | true | false |
| RideCostCalculation | EligibleDetourAmount | decimal | 9 | 12 | 2 | true | false |
| RideCostCalculation | PlatformFeeAmount | decimal | 9 | 12 | 2 | true | false |
| RideCostCalculation | CapAdjustmentAmount | decimal | 9 | 12 | 2 | true | false |
| RideCostCalculation | SegmentBreakdownJson | nvarchar | -1 | 0 | 0 | true | false |
| RideCostCalculation | LastCalculatedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideCostCalculation | FinalizedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideCostCalculation | RowVersion | timestamp | 8 | 0 | 0 | false | false |
| RideEvent | EventId | int | 4 | 10 | 0 | false | true |
| RideEvent | RideShareId | int | 4 | 10 | 0 | true | false |
| RideEvent | BookingId | int | 4 | 10 | 0 | true | false |
| RideEvent | UserId | int | 4 | 10 | 0 | true | false |
| RideEvent | EventType | varchar | 50 | 0 | 0 | true | false |
| RideEvent | EventDataJson | nvarchar | -1 | 0 | 0 | true | false |
| RideEvent | OccurredAt | datetime2 | 8 | 27 | 7 | true | false |
| RideGroup | GroupId | int | 4 | 10 | 0 | false | true |
| RideGroup | CreatedByUserId | int | 4 | 10 | 0 | true | false |
| RideGroup | GroupName | nvarchar | 200 | 0 | 0 | true | false |
| RideGroup | Description | nvarchar | 1000 | 0 | 0 | true | false |
| RideGroup | IsActive | bit | 1 | 1 | 0 | true | false |
| RideGroup | CreatedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideLiveStatus | LiveStatusId | int | 4 | 10 | 0 | false | true |
| RideLiveStatus | RideShareId | int | 4 | 10 | 0 | true | false |
| RideLiveStatus | UserId | int | 4 | 10 | 0 | true | false |
| RideLiveStatus | BookingId | int | 4 | 10 | 0 | true | false |
| RideLiveStatus | ParticipantRole | varchar | 10 | 0 | 0 | true | false |
| RideLiveStatus | TravelStatus | varchar | 30 | 0 | 0 | true | false |
| RideLiveStatus | Latitude | decimal | 5 | 9 | 6 | true | false |
| RideLiveStatus | Longitude | decimal | 5 | 9 | 6 | true | false |
| RideLiveStatus | LocationAccuracyMeters | decimal | 5 | 8 | 2 | true | false |
| RideLiveStatus | HeadingDegrees | smallint | 2 | 5 | 0 | true | false |
| RideLiveStatus | SpeedKmh | decimal | 5 | 6 | 2 | true | false |
| RideLiveStatus | RouteProgressKm | decimal | 9 | 10 | 3 | true | false |
| RideLiveStatus | ExpectedReadyAt | datetime2 | 8 | 27 | 7 | true | false |
| RideLiveStatus | LocationSharingEnabled | bit | 1 | 1 | 0 | true | false |
| RideLiveStatus | LocationCapturedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideLiveStatus | LocationReceivedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideLiveStatus | StatusChangedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideLiveStatus | LastUpdatedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideLiveStatus | TrackingEndedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideMessage | MessageId | int | 4 | 10 | 0 | false | true |
| RideMessage | BookingId | int | 4 | 10 | 0 | true | false |
| RideMessage | RideShareId | int | 4 | 10 | 0 | true | false |
| RideMessage | SenderUserId | int | 4 | 10 | 0 | true | false |
| RideMessage | RecipientUserId | int | 4 | 10 | 0 | true | false |
| RideMessage | MessageText | nvarchar | 4000 | 0 | 0 | true | false |
| RideMessage | SentAt | datetime2 | 8 | 27 | 7 | true | false |
| RideMessage | ReadAt | datetime2 | 8 | 27 | 7 | true | false |
| RideMessage | ClientMessageId | uniqueidentifier | 16 | 0 | 0 | true | false |
| RideNavigationState | RideShareId | int | 4 | 10 | 0 | false | false |
| RideNavigationState | RouteId | uniqueidentifier | 16 | 0 | 0 | true | false |
| RideNavigationState | RideVersion | binary | 8 | 0 | 0 | true | false |
| RideNavigationState | RouteJson | nvarchar | -1 | 0 | 0 | true | false |
| RideNavigationState | Status | varchar | 32 | 0 | 0 | false | false |
| RideNavigationState | GeometryProgressMeters | float | 8 | 53 | 0 | false | false |
| RideNavigationState | GeometryLengthMeters | float | 8 | 53 | 0 | false | false |
| RideNavigationState | DistanceFromRouteMeters | float | 8 | 53 | 0 | true | false |
| RideNavigationState | ConsecutiveOffRoute | int | 4 | 10 | 0 | false | false |
| RideNavigationState | LastProcessedCapturedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideNavigationState | LastOnRouteCapturedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideNavigationState | LastOffRouteCapturedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideNavigationState | LastAttemptAt | datetime2 | 8 | 27 | 7 | true | false |
| RideNavigationState | CalculatedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideNavigationState | StateVersion | timestamp | 8 | 0 | 0 | false | false |
| RideRequest | RequestId | int | 4 | 10 | 0 | false | true |
| RideRequest | RideShareId | int | 4 | 10 | 0 | true | false |
| RideRequest | RiderUserId | int | 4 | 10 | 0 | true | false |
| RideRequest | InitiatedByUserId | int | 4 | 10 | 0 | true | false |
| RideRequest | TripPlanId | int | 4 | 10 | 0 | true | false |
| RideRequest | PickupLocation | nvarchar | 400 | 0 | 0 | true | false |
| RideRequest | DropoffLocation | nvarchar | 400 | 0 | 0 | true | false |
| RideRequest | PickupLatitude | decimal | 5 | 9 | 6 | true | false |
| RideRequest | PickupLongitude | decimal | 5 | 9 | 6 | true | false |
| RideRequest | DropoffLatitude | decimal | 5 | 9 | 6 | true | false |
| RideRequest | DropoffLongitude | decimal | 5 | 9 | 6 | true | false |
| RideRequest | PickupRouteKm | decimal | 9 | 10 | 3 | true | false |
| RideRequest | DropoffRouteKm | decimal | 9 | 10 | 3 | true | false |
| RideRequest | RequestedSeats | int | 4 | 10 | 0 | true | false |
| RideRequest | LuggageBags | smallint | 2 | 5 | 0 | true | false |
| RideRequest | PreferenceAgreementJson | nvarchar | -1 | 0 | 0 | true | false |
| RideRequest | RequestStatus | varchar | 20 | 0 | 0 | true | false |
| RideRequest | RequestedAt | datetime2 | 8 | 27 | 7 | true | false |
| RiderTripPlan | TripPlanId | int | 4 | 10 | 0 | false | true |
| RiderTripPlan | UserId | int | 4 | 10 | 0 | true | false |
| RiderTripPlan | Origin | nvarchar | 400 | 0 | 0 | true | false |
| RiderTripPlan | Destination | nvarchar | 400 | 0 | 0 | true | false |
| RiderTripPlan | OriginLatitude | decimal | 5 | 9 | 6 | true | false |
| RiderTripPlan | OriginLongitude | decimal | 5 | 9 | 6 | true | false |
| RiderTripPlan | DestinationLatitude | decimal | 5 | 9 | 6 | true | false |
| RiderTripPlan | DestinationLongitude | decimal | 5 | 9 | 6 | true | false |
| RiderTripPlan | DepartureWindowStart | datetime2 | 8 | 27 | 7 | true | false |
| RiderTripPlan | DepartureWindowEnd | datetime2 | 8 | 27 | 7 | true | false |
| RiderTripPlan | ExpiresAt | datetime2 | 8 | 27 | 7 | true | false |
| RiderTripPlan | RequiredSeats | int | 4 | 10 | 0 | true | false |
| RiderTripPlan | LuggageBags | smallint | 2 | 5 | 0 | true | false |
| RiderTripPlan | PlanStatus | varchar | 20 | 0 | 0 | true | false |
| RiderTripPlan | CreatedAt | datetime2 | 8 | 27 | 7 | true | false |
| RiderTripPlan | TripMode | varchar | 10 | 0 | 0 | false | false |
| RiderTripPlan | RiderLocationFlexibilityMeters | float | 8 | 53 | 0 | true | false |
| RideSeat | RideSeatId | int | 4 | 10 | 0 | false | true |
| RideSeat | RideShareId | int | 4 | 10 | 0 | true | false |
| RideSeat | SeatNumber | int | 4 | 10 | 0 | true | false |
| RideSeat | BookingId | int | 4 | 10 | 0 | true | false |
| RideShare | RideShareId | int | 4 | 10 | 0 | false | true |
| RideShare | DriverUserId | int | 4 | 10 | 0 | true | false |
| RideShare | VehicleId | int | 4 | 10 | 0 | true | false |
| RideShare | GroupId | int | 4 | 10 | 0 | true | false |
| RideShare | GroupScheduleId | int | 4 | 10 | 0 | true | false |
| RideShare | Visibility | varchar | 20 | 0 | 0 | true | false |
| RideShare | Origin | nvarchar | 400 | 0 | 0 | true | false |
| RideShare | Destination | nvarchar | 400 | 0 | 0 | true | false |
| RideShare | OriginLatitude | decimal | 5 | 9 | 6 | true | false |
| RideShare | OriginLongitude | decimal | 5 | 9 | 6 | true | false |
| RideShare | DestinationLatitude | decimal | 5 | 9 | 6 | true | false |
| RideShare | DestinationLongitude | decimal | 5 | 9 | 6 | true | false |
| RideShare | RouteDistanceKm | decimal | 9 | 10 | 3 | true | false |
| RideShare | RouteGeometryJson | nvarchar | -1 | 0 | 0 | true | false |
| RideShare | DepartureTime | datetime2 | 8 | 27 | 7 | true | false |
| RideShare | JourneyCost | decimal | 9 | 12 | 2 | true | false |
| RideShare | RideStatus | varchar | 20 | 0 | 0 | true | false |
| RideShare | RowVersion | timestamp | 8 | 0 | 0 | false | false |
| RideShare | LuggageCapacity | smallint | 2 | 5 | 0 | true | false |
| RideShare | DetourToleranceKm | decimal | 5 | 6 | 2 | true | false |
| RideShare | CreatedAt | datetime2 | 8 | 27 | 7 | true | false |
| RideShare | RideMode | varchar | 10 | 0 | 0 | false | false |
| SavedLocation | SavedLocationId | int | 4 | 10 | 0 | false | true |
| SavedLocation | UserId | int | 4 | 10 | 0 | false | false |
| SavedLocation | Label | nvarchar | 200 | 0 | 0 | false | false |
| SavedLocation | Address | nvarchar | 600 | 0 | 0 | false | false |
| SavedLocation | Latitude | decimal | 5 | 9 | 6 | false | false |
| SavedLocation | Longitude | decimal | 5 | 9 | 6 | false | false |
| SavedLocation | CreatedAt | datetime2 | 8 | 27 | 7 | false | false |
| SavedLocation | UpdatedAt | datetime2 | 8 | 27 | 7 | true | false |
| SavedRoute | SavedRouteId | int | 4 | 10 | 0 | false | true |
| SavedRoute | UserId | int | 4 | 10 | 0 | false | false |
| SavedRoute | RouteName | nvarchar | 200 | 0 | 0 | false | false |
| SavedRoute | Origin | nvarchar | 400 | 0 | 0 | false | false |
| SavedRoute | Destination | nvarchar | 400 | 0 | 0 | false | false |
| SavedRoute | OriginLatitude | decimal | 5 | 9 | 6 | false | false |
| SavedRoute | OriginLongitude | decimal | 5 | 9 | 6 | false | false |
| SavedRoute | DestinationLatitude | decimal | 5 | 9 | 6 | false | false |
| SavedRoute | DestinationLongitude | decimal | 5 | 9 | 6 | false | false |
| SavedRoute | StopoversJson | nvarchar | -1 | 0 | 0 | false | false |
| SavedRoute | CreatedAt | datetime2 | 8 | 27 | 7 | false | false |
| SavedRoute | UpdatedAt | datetime2 | 8 | 27 | 7 | true | false |
| ShareRide | ShareRideId | int | 4 | 10 | 0 | false | true |
| ShareRide | RideShareId | int | 4 | 10 | 0 | true | false |
| ShareRide | SharedByUserId | int | 4 | 10 | 0 | true | false |
| ShareRide | ShareTokenHash | binary | 32 | 0 | 0 | true | false |
| ShareRide | ExpiresAt | datetime2 | 8 | 27 | 7 | true | false |
| ShareRide | RevokedAt | datetime2 | 8 | 27 | 7 | true | false |
| ShareRide | CreatedAt | datetime2 | 8 | 27 | 7 | true | false |
| ShareRide | BookingId | int | 4 | 10 | 0 | true | false |
| ShareRide | IncludeOwnLocation | bit | 1 | 1 | 0 | false | false |
| Stopover | StopoverId | int | 4 | 10 | 0 | false | true |
| Stopover | RideShareId | int | 4 | 10 | 0 | true | false |
| Stopover | BookingId | int | 4 | 10 | 0 | true | false |
| Stopover | LocationName | nvarchar | 400 | 0 | 0 | true | false |
| Stopover | Latitude | decimal | 5 | 9 | 6 | true | false |
| Stopover | Longitude | decimal | 5 | 9 | 6 | true | false |
| Stopover | StopOrder | int | 4 | 10 | 0 | true | false |
| Stopover | RouteKm | decimal | 9 | 10 | 3 | true | false |
| Stopover | StopType | varchar | 20 | 0 | 0 | true | false |
| Stopover | EstimatedArrivalTime | datetime2 | 8 | 27 | 7 | true | false |
| User | UserId | int | 4 | 10 | 0 | false | true |
| User | FullName | nvarchar | 200 | 0 | 0 | true | false |
| User | UserName | nvarchar | 512 | 0 | 0 | true | false |
| User | Email | nvarchar | 512 | 0 | 0 | true | false |
| User | PasswordHash | nvarchar | 1024 | 0 | 0 | true | false |
| User | PhoneNumber | nvarchar | 60 | 0 | 0 | true | false |
| User | ProfileImageUrl | nvarchar | 1000 | 0 | 0 | true | false |
| User | CurrentMode | varchar | 10 | 0 | 0 | true | false |
| User | DriverVerified | bit | 1 | 1 | 0 | true | false |
| User | CreatedAt | datetime2 | 8 | 27 | 7 | true | false |
| User | NormalizedEmail | nvarchar | 512 | 0 | 0 | true | false |
| User | NormalizedUserName | nvarchar | 512 | 0 | 0 | true | false |
| User | EmailConfirmed | bit | 1 | 1 | 0 | false | false |
| User | PhoneNumberConfirmed | bit | 1 | 1 | 0 | false | false |
| User | SecurityStamp | nvarchar | -1 | 0 | 0 | true | false |
| User | ConcurrencyStamp | nvarchar | -1 | 0 | 0 | true | false |
| User | LockoutEnabled | bit | 1 | 1 | 0 | false | false |
| User | LockoutEnd | datetimeoffset | 10 | 34 | 7 | true | false |
| User | AccessFailedCount | int | 4 | 10 | 0 | false | false |
| User | Gender | nvarchar | 40 | 0 | 0 | true | false |
| UserPreference | UserId | int | 4 | 10 | 0 | false | false |
| UserPreference | PreferenceId | int | 4 | 10 | 0 | false | false |
| UserPreference | BooleanValue | bit | 1 | 1 | 0 | true | false |
| UserPreference | NumberValue | int | 4 | 10 | 0 | true | false |
| UserPreference | AllowCompromise | bit | 1 | 1 | 0 | false | false |
| Vehicle | VehicleId | int | 4 | 10 | 0 | false | true |
| Vehicle | UserId | int | 4 | 10 | 0 | true | false |
| Vehicle | Make | nvarchar | 100 | 0 | 0 | true | false |
| Vehicle | Model | nvarchar | 100 | 0 | 0 | true | false |
| Vehicle | ModelYear | smallint | 2 | 5 | 0 | true | false |
| Vehicle | Color | nvarchar | 60 | 0 | 0 | true | false |
| Vehicle | RegistrationNumber | nvarchar | 60 | 0 | 0 | true | false |
| Vehicle | PassengerCapacity | int | 4 | 10 | 0 | true | false |
| Vehicle | IsVerified | bit | 1 | 1 | 0 | true | false |
| Vehicle | RegistrationAuthority | nvarchar | 80 | 0 | 0 | true | false |
| Vehicle | NormalizedRegistrationNumber | nvarchar | 60 | 0 | 0 | true | false |
| Vehicle | VehicleType | varchar | 10 | 0 | 0 | true | false |
| Vehicle | IsActive | bit | 1 | 1 | 0 | false | false |
| Vehicle | DeactivatedAt | datetime2 | 8 | 27 | 7 | true | false |
| Vehicle | DeletedAt | datetime2 | 8 | 27 | 7 | true | false |
| Vehicle | RowVersion | timestamp | 8 | 0 | 0 | false | false |

## Startup guards and schema impacts

TestEnvironmentGuard is active. Main/message/vehicle/auth/share guard calls remain already commented at Program.cs62/70/76/91/98 (AUD-01); no check was disabled by this audit. Test-only check drift is AUD-02; no missing application column was found. Database First and original security/concurrency settings were preserved. Recommended editor safeguards do not require a new column/table/migration: use an agreed narrow preserved-field update and an expected-original client snapshot comparison if selected. Any proposed schema action must be reported separately and explicitly authorized.

## Additional historical-booking coverage aggregate

| Catalog | Check | Count |
| --- | --- | --- |
| Main | BookingsWithoutRequestId | 0 |
| Main | BookedRideNoRequestsNoAllocatedSeats | 0 |
| Testing | BookingsWithoutRequestId | 0 |
| Testing | BookedRideNoRequestsNoAllocatedSeats | 0 |

These counts are0 in both catalogs. The nullable schema still permits legacy null links, so the ride edit helper’s exact request/allocated-seat coverage is documented in report05 rather than claiming a direct all-booking history query.
