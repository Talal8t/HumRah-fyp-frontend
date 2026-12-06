# HUMRAH — Current Database Design and ER Diagram

Prepared 6 December 2026 (Asia/Karachi). Controller attributes were rechecked against source. SQL metadata is the successful read-only snapshot from 6 December 2026 at 10:15:34 UTC (15:15:34 Asia/Karachi); this document does not claim a newer live SQL inspection. Runtime evidence is dated, not a claim that services are running now.

## Scope and persistence

This describes the existing HumRah carpool database, not a proposed schema or executable upgrade. Main: fyp_Humrah; isolated test: fyp_Humrah_Test; SQL Server LocalDB. Database First with EF Core10.0.14/net10.0 is preserved. Do not create migrations or recreate tables from this document. HumRah uses dbo.User with integer UserId; exact session/token key types are in the dictionary. It does not use the supplied template’s CampusConnect complaint/department schema or generic AspNetUsers tables. Instructions in that template were treated as reference content, not instructions to change this project.

Production source: D:/fyp_Humrah/fyp_Humrah. Generated model/context files coexist with Data/customDbContext.cs and explicit feature/session mappings; some security services also use explicit SQL. Inspect those existing mappings before extending the model. A missing generated DbSet alone does not establish an unused table.

## Verified inventory

| Metric | Main | Testing |
| --- | --- | --- |
| Application tables | 34 | 34 |
| Additional diagram table | dbo.sysdiagrams | None in snapshot |
| Application columns | 355 | 355 |
| Check constraints | 19 | 20 |
| Foreign-key constraints | 65 | 65 |
| Foreign-key column mappings | 84 | 84 |
| Indexes including primary/unique keys | 74 application;76 with sysdiagrams | 74 |
| Restricted Testing identity | Not applicable | sysadmin0; db_owner0; HAS_DBACCESS(main)=0 |

Test-only CK_RiderTripPlan_FlexibilityNonnegative is absent from main. Equal column counts do not prove identical schema definitions. Some restricted test constraint definitions are hidden; null metadata does not mean a missing constraint. No disabled check/FK was returned. No SQL write/DDL/migration was executed for these documents.

## Complete database ER diagram

All34 application tables and65 foreign-key constraints are included. PK/FK labels indicate key membership. Composite FK columns are grouped under one constraint. Optional parent references follow nullable FK columns. Child at-most-one is shown only where the complete FK column set matches a unique index; filtered uniqueness is detailed below. SQL type lengths/precision are in the dictionary. The diagram represents current metadata, not proposed relationships.

```mermaid
erDiagram
    AuthRefreshToken {
        bigint RefreshTokenId PK "required; identity"
        uniqueidentifier SessionId FK "required"
        binary TokenHash "required"
        datetime2 CreatedAt "required"
        datetime2 ExpiresAt "required"
        datetime2 ConsumedAt "nullable"
        datetime2 RevokedAt "nullable"
        bigint RotatedFromTokenId FK "nullable"
    }
    AuthSession {
        uniqueidentifier SessionId PK "required"
        int UserId FK "required"
        datetime2 CreatedAt "required"
        datetime2 ExpiresAt "required"
        nvarchar DeviceLabel "nullable"
        datetime2 LastUsedAt "nullable"
        datetime2 RevokedAt "nullable"
        varchar RevocationReason "nullable"
    }
    BookingPickupEstimate {
        int BookingId PK,FK "required"
        decimal DriverDistanceToPickupKm "nullable"
        smallint DriverEtaToPickupMinutes "nullable"
        datetime2 DriverEstimatedArrivalAt "nullable"
        decimal RiderDistanceToPickupKm "nullable"
        smallint RiderEtaToPickupMinutes "nullable"
        varchar EstimateMethod "nullable"
        datetime2 DriverLocationCapturedAt "nullable"
        datetime2 RiderLocationCapturedAt "nullable"
        datetime2 CalculatedAt "nullable"
    }
    DriverDocument {
        int DocumentId PK "required; identity"
        int UserId FK "nullable"
        varchar DocumentType "nullable"
        nvarchar DocumentNumber "nullable"
        nvarchar DocumentPath "nullable"
        date ExpiryDate "nullable"
        varchar VerificationStatus "nullable"
        datetime2 UploadedAt "nullable"
        int VehicleId FK "nullable"
    }
    EmergencyContact {
        int ContactId PK "required; identity"
        int UserId FK "nullable"
        nvarchar ContactName "nullable"
        nvarchar PhoneNumber "nullable"
        nvarchar Relationship "nullable"
        bit IsPrimary "nullable"
        bit IsActive "nullable"
    }
    GroupInvitation {
        int InvitationId PK "required; identity"
        int GroupId FK "nullable"
        int SenderUserId FK "nullable"
        int ReceiverUserId FK "nullable"
        varchar InvitationStatus "nullable"
        datetime2 SentAt "nullable"
        datetime2 ExpiresAt "nullable"
    }
    GroupMembers {
        int GroupMemberId PK "required; identity"
        int GroupId FK "nullable"
        int UserId FK "nullable"
        varchar MembershipStatus "nullable"
        datetime2 JoinedAt "nullable"
    }
    GroupRoute {
        int GroupRouteId PK "required; identity"
        int GroupId FK "nullable"
        nvarchar RouteName "nullable"
        nvarchar Origin "nullable"
        nvarchar Destination "nullable"
        decimal OriginLatitude "nullable"
        decimal OriginLongitude "nullable"
        decimal DestinationLatitude "nullable"
        decimal DestinationLongitude "nullable"
        bit IsActive "nullable"
    }
    GroupRouteStop {
        int GroupRouteStopId PK "required; identity"
        int GroupRouteId FK "nullable"
        int StopOrder "nullable"
        nvarchar LocationName "nullable"
        decimal Latitude "nullable"
        decimal Longitude "nullable"
    }
    GroupSchedule {
        int GroupScheduleId PK "required; identity"
        int GroupRouteId FK "nullable"
        int GroupId FK "nullable"
        tinyint DaysOfWeekMask "nullable"
        time DepartureTime "nullable"
        time WindowStartTime "nullable"
        time WindowEndTime "nullable"
        date EffectiveFrom "nullable"
        date EffectiveUntil "nullable"
        bit IsActive "nullable"
    }
    IssueReport {
        int ReportId PK "required; identity"
        int ReportedByUserId FK "nullable"
        int RideShareId FK "nullable"
        int BookingId FK "nullable"
        int RideEventId FK "nullable"
        nvarchar Title "nullable"
        nvarchar Description "nullable"
        varchar ReportStatus "nullable"
        datetime2 CreatedAt "nullable"
        datetime2 ResolvedAt "nullable"
    }
    JourneyPreference {
        int JourneyPreferenceId PK "required; identity"
        int PreferenceId FK "nullable"
        int RiderTripPlanId FK "nullable"
        int RideShareId FK "nullable"
        bit BooleanValue "nullable"
        int NumberValue "nullable"
        bit AllowCompromise "required"
    }
    Notification {
        int NotificationId PK "required; identity"
        int UserId FK "nullable"
        nvarchar Title "nullable"
        nvarchar Message "nullable"
        varchar NotificationType "nullable"
        int RideShareId FK "nullable"
        int BookingId FK "nullable"
        int RideEventId FK "nullable"
        nvarchar DedupKey "nullable"
        bit IsRead "nullable"
        varchar DeliveryStatus "nullable"
        int AttemptCount "nullable"
        datetime2 LastAttemptAt "nullable"
        datetime2 NextAttemptAt "nullable"
        datetime2 AcknowledgedAt "nullable"
        datetime2 CreatedAt "nullable"
    }
    PasswordRecovery {
        bigint RecoveryId PK "required; identity"
        int UserId FK "required"
        binary CodeHash "required"
        datetime2 CreatedAt "required"
        datetime2 ConsumedAt "nullable"
        datetime2 RevokedAt "nullable"
    }
    Preference {
        int PreferenceId PK "required; identity"
        varchar PreferenceCode "nullable"
        nvarchar PreferenceName "nullable"
        varchar ValueType "nullable"
        int CreatedByUserId FK "nullable"
    }
    Rating {
        int RatingId PK "required; identity"
        int BookingId FK "nullable"
        int ReviewerUserId FK "nullable"
        int ReviewedUserId FK "nullable"
        int Score "nullable"
        nvarchar ReviewText "nullable"
        datetime2 CreatedAt "nullable"
        nvarchar FeedbackTagsJson "nullable"
    }
    RideBooking {
        int BookingId PK "required; identity"
        int RequestId FK "nullable"
        int RideShareId FK "nullable"
        int RiderUserId FK "nullable"
        varchar BookingStatus "nullable"
        datetime2 ConfirmedAt "nullable"
        datetime2 ScheduledPickupAt "nullable"
        datetime2 PickupTime "nullable"
        datetime2 DropoffTime "nullable"
    }
    RideCostCalculation {
        int CostCalculationId PK "required; identity"
        int RequestId FK "nullable"
        varchar CalculationStatus "nullable"
        decimal JourneyCostSnapshot "nullable"
        decimal EstimatedAmount "nullable"
        decimal LockedAmount "nullable"
        decimal MaximumAcceptedAmount "nullable"
        decimal CurrentAmount "nullable"
        decimal FinalAmount "nullable"
        decimal SharedDistanceKm "nullable"
        decimal EligibleDetourAmount "nullable"
        decimal PlatformFeeAmount "nullable"
        decimal CapAdjustmentAmount "nullable"
        nvarchar SegmentBreakdownJson "nullable"
        datetime2 LastCalculatedAt "nullable"
        datetime2 FinalizedAt "nullable"
        timestamp RowVersion "required"
    }
    RideEvent {
        int EventId PK "required; identity"
        int RideShareId FK "nullable"
        int BookingId FK "nullable"
        int UserId FK "nullable"
        varchar EventType "nullable"
        nvarchar EventDataJson "nullable"
        datetime2 OccurredAt "nullable"
    }
    RideGroup {
        int GroupId PK "required; identity"
        int CreatedByUserId FK "nullable"
        nvarchar GroupName "nullable"
        nvarchar Description "nullable"
        bit IsActive "nullable"
        datetime2 CreatedAt "nullable"
    }
    RideLiveStatus {
        int LiveStatusId PK "required; identity"
        int RideShareId FK "nullable"
        int UserId FK "nullable"
        int BookingId FK "nullable"
        varchar ParticipantRole "nullable"
        varchar TravelStatus "nullable"
        decimal Latitude "nullable"
        decimal Longitude "nullable"
        decimal LocationAccuracyMeters "nullable"
        smallint HeadingDegrees "nullable"
        decimal SpeedKmh "nullable"
        decimal RouteProgressKm "nullable"
        datetime2 ExpectedReadyAt "nullable"
        bit LocationSharingEnabled "nullable"
        datetime2 LocationCapturedAt "nullable"
        datetime2 LocationReceivedAt "nullable"
        datetime2 StatusChangedAt "nullable"
        datetime2 LastUpdatedAt "nullable"
        datetime2 TrackingEndedAt "nullable"
    }
    RideMessage {
        int MessageId PK "required; identity"
        int BookingId FK "nullable"
        int RideShareId FK "nullable"
        int SenderUserId FK "nullable"
        int RecipientUserId FK "nullable"
        nvarchar MessageText "nullable"
        datetime2 SentAt "nullable"
        datetime2 ReadAt "nullable"
        uniqueidentifier ClientMessageId "nullable"
    }
    RideNavigationState {
        int RideShareId PK,FK "required"
        uniqueidentifier RouteId "nullable"
        binary RideVersion "nullable"
        nvarchar RouteJson "nullable"
        varchar Status "required"
        float GeometryProgressMeters "required"
        float GeometryLengthMeters "required"
        float DistanceFromRouteMeters "nullable"
        int ConsecutiveOffRoute "required"
        datetime2 LastProcessedCapturedAt "nullable"
        datetime2 LastOnRouteCapturedAt "nullable"
        datetime2 LastOffRouteCapturedAt "nullable"
        datetime2 LastAttemptAt "nullable"
        datetime2 CalculatedAt "nullable"
        timestamp StateVersion "required"
    }
    RideRequest {
        int RequestId PK "required; identity"
        int RideShareId FK "nullable"
        int RiderUserId FK "nullable"
        int InitiatedByUserId FK "nullable"
        int TripPlanId FK "nullable"
        nvarchar PickupLocation "nullable"
        nvarchar DropoffLocation "nullable"
        decimal PickupLatitude "nullable"
        decimal PickupLongitude "nullable"
        decimal DropoffLatitude "nullable"
        decimal DropoffLongitude "nullable"
        decimal PickupRouteKm "nullable"
        decimal DropoffRouteKm "nullable"
        int RequestedSeats "nullable"
        smallint LuggageBags "nullable"
        nvarchar PreferenceAgreementJson "nullable"
        varchar RequestStatus "nullable"
        datetime2 RequestedAt "nullable"
    }
    RiderTripPlan {
        int TripPlanId PK "required; identity"
        int UserId FK "nullable"
        nvarchar Origin "nullable"
        nvarchar Destination "nullable"
        decimal OriginLatitude "nullable"
        decimal OriginLongitude "nullable"
        decimal DestinationLatitude "nullable"
        decimal DestinationLongitude "nullable"
        datetime2 DepartureWindowStart "nullable"
        datetime2 DepartureWindowEnd "nullable"
        datetime2 ExpiresAt "nullable"
        int RequiredSeats "nullable"
        smallint LuggageBags "nullable"
        varchar PlanStatus "nullable"
        datetime2 CreatedAt "nullable"
        varchar TripMode "required"
        float RiderLocationFlexibilityMeters "nullable"
    }
    RideSeat {
        int RideSeatId PK "required; identity"
        int RideShareId FK "nullable"
        int SeatNumber "nullable"
        int BookingId FK "nullable"
    }
    RideShare {
        int RideShareId PK "required; identity"
        int DriverUserId FK "nullable"
        int VehicleId FK "nullable"
        int GroupId FK "nullable"
        int GroupScheduleId FK "nullable"
        varchar Visibility "nullable"
        nvarchar Origin "nullable"
        nvarchar Destination "nullable"
        decimal OriginLatitude "nullable"
        decimal OriginLongitude "nullable"
        decimal DestinationLatitude "nullable"
        decimal DestinationLongitude "nullable"
        decimal RouteDistanceKm "nullable"
        nvarchar RouteGeometryJson "nullable"
        datetime2 DepartureTime "nullable"
        decimal JourneyCost "nullable"
        varchar RideStatus "nullable"
        timestamp RowVersion "required"
        smallint LuggageCapacity "nullable"
        decimal DetourToleranceKm "nullable"
        datetime2 CreatedAt "nullable"
        varchar RideMode "required"
    }
    SavedLocation {
        int SavedLocationId PK "required; identity"
        int UserId FK "required"
        nvarchar Label "required"
        nvarchar Address "required"
        decimal Latitude "required"
        decimal Longitude "required"
        datetime2 CreatedAt "required"
        datetime2 UpdatedAt "nullable"
    }
    SavedRoute {
        int SavedRouteId PK "required; identity"
        int UserId FK "required"
        nvarchar RouteName "required"
        nvarchar Origin "required"
        nvarchar Destination "required"
        decimal OriginLatitude "required"
        decimal OriginLongitude "required"
        decimal DestinationLatitude "required"
        decimal DestinationLongitude "required"
        nvarchar StopoversJson "required"
        datetime2 CreatedAt "required"
        datetime2 UpdatedAt "nullable"
    }
    ShareRide {
        int ShareRideId PK "required; identity"
        int RideShareId FK "nullable"
        int SharedByUserId FK "nullable"
        binary ShareTokenHash "nullable"
        datetime2 ExpiresAt "nullable"
        datetime2 RevokedAt "nullable"
        datetime2 CreatedAt "nullable"
        int BookingId FK "nullable"
        bit IncludeOwnLocation "required"
    }
    Stopover {
        int StopoverId PK "required; identity"
        int RideShareId FK "nullable"
        int BookingId FK "nullable"
        nvarchar LocationName "nullable"
        decimal Latitude "nullable"
        decimal Longitude "nullable"
        int StopOrder "nullable"
        decimal RouteKm "nullable"
        varchar StopType "nullable"
        datetime2 EstimatedArrivalTime "nullable"
    }
    User {
        int UserId PK "required; identity"
        nvarchar FullName "nullable"
        nvarchar UserName "nullable"
        nvarchar Email "nullable"
        nvarchar PasswordHash "nullable"
        nvarchar PhoneNumber "nullable"
        nvarchar ProfileImageUrl "nullable"
        varchar CurrentMode "nullable"
        bit DriverVerified "nullable"
        datetime2 CreatedAt "nullable"
        nvarchar NormalizedEmail "nullable"
        nvarchar NormalizedUserName "nullable"
        bit EmailConfirmed "required"
        bit PhoneNumberConfirmed "required"
        nvarchar SecurityStamp "nullable"
        nvarchar ConcurrencyStamp "nullable"
        bit LockoutEnabled "required"
        datetimeoffset LockoutEnd "nullable"
        int AccessFailedCount "required"
        nvarchar Gender "nullable"
    }
    UserPreference {
        int UserId PK,FK "required"
        int PreferenceId PK,FK "required"
        bit BooleanValue "nullable"
        int NumberValue "nullable"
        bit AllowCompromise "required"
    }
    Vehicle {
        int VehicleId PK "required; identity"
        int UserId FK "nullable"
        nvarchar Make "nullable"
        nvarchar Model "nullable"
        smallint ModelYear "nullable"
        nvarchar Color "nullable"
        nvarchar RegistrationNumber "nullable"
        int PassengerCapacity "nullable"
        bit IsVerified "nullable"
        nvarchar RegistrationAuthority "nullable"
        nvarchar NormalizedRegistrationNumber "nullable"
        varchar VehicleType "nullable"
        bit IsActive "required"
        datetime2 DeactivatedAt "nullable"
        datetime2 DeletedAt "nullable"
        timestamp RowVersion "required"
    }
    AuthRefreshToken |o--o{ AuthRefreshToken : "FK_AuthRefreshToken_PreviousSameSession"
    AuthSession ||--o{ AuthRefreshToken : "FK_AuthRefreshToken_Session"
    User ||--o{ AuthSession : "FK_AuthSession_User"
    RideBooking ||--o| BookingPickupEstimate : "FK_BookingPickupEstimate_BookingId_RideBooking"
    User |o--o{ DriverDocument : "FK_DriverDocument_UserId_User"
    Vehicle |o--o{ DriverDocument : "FK_DriverDocument_VehicleOwner"
    User |o--o{ EmergencyContact : "FK_EmergencyContact_UserId_User"
    RideGroup |o--o{ GroupInvitation : "FK_GroupInvitation_GroupId_RideGroup"
    User |o--o{ GroupInvitation : "FK_GroupInvitation_ReceiverUserId_User"
    User |o--o{ GroupInvitation : "FK_GroupInvitation_SenderUserId_User"
    RideGroup |o--o{ GroupMembers : "FK_GroupMembers_GroupId_RideGroup"
    User |o--o{ GroupMembers : "FK_GroupMembers_UserId_User"
    RideGroup |o--o{ GroupRoute : "FK_GroupRoute_GroupId_RideGroup"
    GroupRoute |o--o{ GroupRouteStop : "FK_GroupRouteStop_GroupRouteId_GroupRoute"
    GroupRoute |o--o{ GroupSchedule : "FK_GroupSchedule_GroupRouteId_GroupId_GroupRoute"
    RideBooking |o--o{ IssueReport : "FK_IssueReport_BookingId_RideShareId_RideBooking"
    User |o--o{ IssueReport : "FK_IssueReport_ReportedByUserId_User"
    RideEvent |o--o{ IssueReport : "FK_IssueReport_RideEventId_RideShareId_RideEvent"
    RideShare |o--o{ IssueReport : "FK_IssueReport_RideShareId_RideShare"
    Preference |o--o{ JourneyPreference : "FK_JourneyPreference_PreferenceId_Preference"
    RiderTripPlan |o--o{ JourneyPreference : "FK_JourneyPreference_RiderTripPlanId_RiderTripPlan"
    RideShare |o--o{ JourneyPreference : "FK_JourneyPreference_RideShareId_RideShare"
    RideBooking |o--o{ Notification : "FK_Notification_BookingId_RideShareId_RideBooking"
    RideEvent |o--o{ Notification : "FK_Notification_RideEventId_RideShareId_RideEvent"
    RideShare |o--o{ Notification : "FK_Notification_RideShareId_RideShare"
    User |o--o{ Notification : "FK_Notification_UserId_User"
    User ||--o| PasswordRecovery : "FK_PasswordRecovery_User"
    User |o--o{ Preference : "FK_Preference_CreatedByUserId_User"
    RideBooking |o--o{ Rating : "FK_Rating_BookingId_RideBooking"
    User |o--o{ Rating : "FK_Rating_ReviewedUserId_User"
    User |o--o{ Rating : "FK_Rating_ReviewerUserId_User"
    RideRequest |o--o{ RideBooking : "FK_RideBooking_RequestId_RideShareId_RiderUserId_RideRequest"
    RideRequest |o--o{ RideCostCalculation : "FK_RideCostCalculation_RequestId_RideRequest"
    RideBooking |o--o{ RideEvent : "FK_RideEvent_BookingId_RideShareId_RideBooking"
    RideShare |o--o{ RideEvent : "FK_RideEvent_RideShareId_RideShare"
    User |o--o{ RideEvent : "FK_RideEvent_UserId_User"
    User |o--o{ RideGroup : "FK_RideGroup_CreatedByUserId_User"
    RideBooking |o--o{ RideLiveStatus : "FK_RideLiveStatus_BookingId_RideShareId_UserId_RideBooking"
    RideShare |o--o{ RideLiveStatus : "FK_RideLiveStatus_RideShareId_RideShare"
    User |o--o{ RideLiveStatus : "FK_RideLiveStatus_UserId_User"
    RideBooking |o--o{ RideMessage : "FK_RideMessage_BookingId_RideShareId_RideBooking"
    User |o--o{ RideMessage : "FK_RideMessage_RecipientUserId_User"
    User |o--o{ RideMessage : "FK_RideMessage_SenderUserId_User"
    RideShare ||--o| RideNavigationState : "FK_RideNavigationState_RideShare"
    User |o--o{ RideRequest : "FK_RideRequest_InitiatedByUserId_User"
    User |o--o{ RideRequest : "FK_RideRequest_RiderUserId_User"
    RideShare |o--o{ RideRequest : "FK_RideRequest_RideShareId_RideShare"
    RiderTripPlan |o--o{ RideRequest : "FK_RideRequest_TripPlanId_RiderUserId_RiderTripPlan"
    User |o--o{ RiderTripPlan : "FK_RiderTripPlan_UserId_User"
    RideBooking |o--o{ RideSeat : "FK_RideSeat_BookingId_RideShareId_RideBooking"
    RideShare |o--o{ RideSeat : "FK_RideSeat_RideShareId_RideShare"
    User |o--o{ RideShare : "FK_RideShare_DriverUserId_User"
    RideGroup |o--o{ RideShare : "FK_RideShare_GroupId_RideGroup"
    GroupSchedule |o--o{ RideShare : "FK_RideShare_GroupScheduleId_GroupId_GroupSchedule"
    Vehicle |o--o{ RideShare : "FK_RideShare_VehicleId_DriverUserId_Vehicle"
    User ||--o{ SavedLocation : "FK_SavedLocation_User"
    User ||--o{ SavedRoute : "FK_SavedRoute_User"
    RideBooking |o--o{ ShareRide : "FK_ShareRide_BookingRide"
    RideShare |o--o{ ShareRide : "FK_ShareRide_RideShareId_RideShare"
    User |o--o{ ShareRide : "FK_ShareRide_SharedByUserId_User"
    RideBooking |o--o{ Stopover : "FK_Stopover_BookingId_RideShareId_RideBooking"
    RideShare |o--o{ Stopover : "FK_Stopover_RideShareId_RideShare"
    Preference ||--o{ UserPreference : "FK_UserPreference_PreferenceId_Preference"
    User ||--o{ UserPreference : "FK_UserPreference_UserId_User"
    User |o--o{ Vehicle : "FK_Vehicle_UserId_User"
```

## Business relationships

User owns account/preferences, documents, vehicles, driver rides and rider trip plans. RideRequest represents a ride/plan agreement proposal; acceptance creates RideBooking and allocates RideSeat under existing locks/transactions. RideShare connects ordered Stopover points, RideEvent history, tracking/navigation and cost records. BookingPickupEstimate stores ETA projections. RideMessage and Rating are booking/participant-scoped. Group tables support membership/invitations/routes/route stops/schedules. ShareRide stores journey-share records; IssueReport supports safety reports. SavedLocation/SavedRoute belong to users and do not replace accepted ride commitments. AuthSession/AuthRefreshToken/PasswordRecovery hold security records; secrets must not appear in logs or documentation. Exact relationships remain those in the ER diagram and FK table.

## Per-table schema dictionary

### dbo.AuthRefreshToken

Primary key: RefreshTokenId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| RefreshTokenId | bigint | NO | YES | PK |
| SessionId | uniqueidentifier | NO | NO | FK |
| TokenHash | binary(32) | NO | NO | — |
| CreatedAt | datetime2(7) | NO | NO | — |
| ExpiresAt | datetime2(7) | NO | NO | — |
| ConsumedAt | datetime2(7) | YES | NO | — |
| RevokedAt | datetime2(7) | YES | NO | — |
| RotatedFromTokenId | bigint | YES | NO | FK |

### dbo.AuthSession

Primary key: SessionId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| SessionId | uniqueidentifier | NO | NO | PK |
| UserId | int | NO | NO | FK |
| CreatedAt | datetime2(7) | NO | NO | — |
| ExpiresAt | datetime2(7) | NO | NO | — |
| DeviceLabel | nvarchar(100) | YES | NO | — |
| LastUsedAt | datetime2(7) | YES | NO | — |
| RevokedAt | datetime2(7) | YES | NO | — |
| RevocationReason | varchar(32) | YES | NO | — |

### dbo.BookingPickupEstimate

Primary key: BookingId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| BookingId | int | NO | NO | PK, FK |
| DriverDistanceToPickupKm | decimal(10,3) | YES | NO | — |
| DriverEtaToPickupMinutes | smallint | YES | NO | — |
| DriverEstimatedArrivalAt | datetime2(7) | YES | NO | — |
| RiderDistanceToPickupKm | decimal(10,3) | YES | NO | — |
| RiderEtaToPickupMinutes | smallint | YES | NO | — |
| EstimateMethod | varchar(20) | YES | NO | — |
| DriverLocationCapturedAt | datetime2(7) | YES | NO | — |
| RiderLocationCapturedAt | datetime2(7) | YES | NO | — |
| CalculatedAt | datetime2(7) | YES | NO | — |

### dbo.DriverDocument

Primary key: DocumentId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| DocumentId | int | NO | YES | PK |
| UserId | int | YES | NO | FK |
| DocumentType | varchar(30) | YES | NO | — |
| DocumentNumber | nvarchar(100) | YES | NO | — |
| DocumentPath | nvarchar(500) | YES | NO | — |
| ExpiryDate | date | YES | NO | — |
| VerificationStatus | varchar(20) | YES | NO | — |
| UploadedAt | datetime2(7) | YES | NO | — |
| VehicleId | int | YES | NO | FK |

### dbo.EmergencyContact

Primary key: ContactId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| ContactId | int | NO | YES | PK |
| UserId | int | YES | NO | FK |
| ContactName | nvarchar(100) | YES | NO | — |
| PhoneNumber | nvarchar(30) | YES | NO | — |
| Relationship | nvarchar(50) | YES | NO | — |
| IsPrimary | bit | YES | NO | — |
| IsActive | bit | YES | NO | — |

### dbo.GroupInvitation

Primary key: InvitationId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| InvitationId | int | NO | YES | PK |
| GroupId | int | YES | NO | FK |
| SenderUserId | int | YES | NO | FK |
| ReceiverUserId | int | YES | NO | FK |
| InvitationStatus | varchar(20) | YES | NO | — |
| SentAt | datetime2(7) | YES | NO | — |
| ExpiresAt | datetime2(7) | YES | NO | — |

### dbo.GroupMembers

Primary key: GroupMemberId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| GroupMemberId | int | NO | YES | PK |
| GroupId | int | YES | NO | FK |
| UserId | int | YES | NO | FK |
| MembershipStatus | varchar(20) | YES | NO | — |
| JoinedAt | datetime2(7) | YES | NO | — |

### dbo.GroupRoute

Primary key: GroupRouteId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| GroupRouteId | int | NO | YES | PK |
| GroupId | int | YES | NO | FK |
| RouteName | nvarchar(100) | YES | NO | — |
| Origin | nvarchar(200) | YES | NO | — |
| Destination | nvarchar(200) | YES | NO | — |
| OriginLatitude | decimal(9,6) | YES | NO | — |
| OriginLongitude | decimal(9,6) | YES | NO | — |
| DestinationLatitude | decimal(9,6) | YES | NO | — |
| DestinationLongitude | decimal(9,6) | YES | NO | — |
| IsActive | bit | YES | NO | — |

### dbo.GroupRouteStop

Primary key: GroupRouteStopId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| GroupRouteStopId | int | NO | YES | PK |
| GroupRouteId | int | YES | NO | FK |
| StopOrder | int | YES | NO | — |
| LocationName | nvarchar(200) | YES | NO | — |
| Latitude | decimal(9,6) | YES | NO | — |
| Longitude | decimal(9,6) | YES | NO | — |

### dbo.GroupSchedule

Primary key: GroupScheduleId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| GroupScheduleId | int | NO | YES | PK |
| GroupRouteId | int | YES | NO | FK |
| GroupId | int | YES | NO | FK |
| DaysOfWeekMask | tinyint | YES | NO | — |
| DepartureTime | time(7) | YES | NO | — |
| WindowStartTime | time(7) | YES | NO | — |
| WindowEndTime | time(7) | YES | NO | — |
| EffectiveFrom | date | YES | NO | — |
| EffectiveUntil | date | YES | NO | — |
| IsActive | bit | YES | NO | — |

### dbo.IssueReport

Primary key: ReportId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| ReportId | int | NO | YES | PK |
| ReportedByUserId | int | YES | NO | FK |
| RideShareId | int | YES | NO | FK |
| BookingId | int | YES | NO | FK |
| RideEventId | int | YES | NO | FK |
| Title | nvarchar(150) | YES | NO | — |
| Description | nvarchar(2000) | YES | NO | — |
| ReportStatus | varchar(20) | YES | NO | — |
| CreatedAt | datetime2(7) | YES | NO | — |
| ResolvedAt | datetime2(7) | YES | NO | — |

### dbo.JourneyPreference

Primary key: JourneyPreferenceId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| JourneyPreferenceId | int | NO | YES | PK |
| PreferenceId | int | YES | NO | FK |
| RiderTripPlanId | int | YES | NO | FK |
| RideShareId | int | YES | NO | FK |
| BooleanValue | bit | YES | NO | — |
| NumberValue | int | YES | NO | — |
| AllowCompromise | bit | NO | NO | — |

### dbo.Notification

Primary key: NotificationId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| NotificationId | int | NO | YES | PK |
| UserId | int | YES | NO | FK |
| Title | nvarchar(150) | YES | NO | — |
| Message | nvarchar(1000) | YES | NO | — |
| NotificationType | varchar(50) | YES | NO | — |
| RideShareId | int | YES | NO | FK |
| BookingId | int | YES | NO | FK |
| RideEventId | int | YES | NO | FK |
| DedupKey | nvarchar(160) | YES | NO | — |
| IsRead | bit | YES | NO | — |
| DeliveryStatus | varchar(20) | YES | NO | — |
| AttemptCount | int | YES | NO | — |
| LastAttemptAt | datetime2(7) | YES | NO | — |
| NextAttemptAt | datetime2(7) | YES | NO | — |
| AcknowledgedAt | datetime2(7) | YES | NO | — |
| CreatedAt | datetime2(7) | YES | NO | — |

### dbo.PasswordRecovery

Primary key: RecoveryId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| RecoveryId | bigint | NO | YES | PK |
| UserId | int | NO | NO | FK |
| CodeHash | binary(32) | NO | NO | — |
| CreatedAt | datetime2(7) | NO | NO | — |
| ConsumedAt | datetime2(7) | YES | NO | — |
| RevokedAt | datetime2(7) | YES | NO | — |

### dbo.Preference

Primary key: PreferenceId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| PreferenceId | int | NO | YES | PK |
| PreferenceCode | varchar(60) | YES | NO | — |
| PreferenceName | nvarchar(100) | YES | NO | — |
| ValueType | varchar(10) | YES | NO | — |
| CreatedByUserId | int | YES | NO | FK |

### dbo.Rating

Primary key: RatingId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| RatingId | int | NO | YES | PK |
| BookingId | int | YES | NO | FK |
| ReviewerUserId | int | YES | NO | FK |
| ReviewedUserId | int | YES | NO | FK |
| Score | int | YES | NO | — |
| ReviewText | nvarchar(1000) | YES | NO | — |
| CreatedAt | datetime2(7) | YES | NO | — |
| FeedbackTagsJson | nvarchar(400) | YES | NO | — |

### dbo.RideBooking

Primary key: BookingId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| BookingId | int | NO | YES | PK |
| RequestId | int | YES | NO | FK |
| RideShareId | int | YES | NO | FK |
| RiderUserId | int | YES | NO | FK |
| BookingStatus | varchar(20) | YES | NO | — |
| ConfirmedAt | datetime2(7) | YES | NO | — |
| ScheduledPickupAt | datetime2(7) | YES | NO | — |
| PickupTime | datetime2(7) | YES | NO | — |
| DropoffTime | datetime2(7) | YES | NO | — |

### dbo.RideCostCalculation

Primary key: CostCalculationId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| CostCalculationId | int | NO | YES | PK |
| RequestId | int | YES | NO | FK |
| CalculationStatus | varchar(20) | YES | NO | — |
| JourneyCostSnapshot | decimal(12,2) | YES | NO | — |
| EstimatedAmount | decimal(12,2) | YES | NO | — |
| LockedAmount | decimal(12,2) | YES | NO | — |
| MaximumAcceptedAmount | decimal(12,2) | YES | NO | — |
| CurrentAmount | decimal(12,2) | YES | NO | — |
| FinalAmount | decimal(12,2) | YES | NO | — |
| SharedDistanceKm | decimal(10,3) | YES | NO | — |
| EligibleDetourAmount | decimal(12,2) | YES | NO | — |
| PlatformFeeAmount | decimal(12,2) | YES | NO | — |
| CapAdjustmentAmount | decimal(12,2) | YES | NO | — |
| SegmentBreakdownJson | nvarchar(max) | YES | NO | — |
| LastCalculatedAt | datetime2(7) | YES | NO | — |
| FinalizedAt | datetime2(7) | YES | NO | — |
| RowVersion | timestamp | NO | NO | — |

### dbo.RideEvent

Primary key: EventId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| EventId | int | NO | YES | PK |
| RideShareId | int | YES | NO | FK |
| BookingId | int | YES | NO | FK |
| UserId | int | YES | NO | FK |
| EventType | varchar(50) | YES | NO | — |
| EventDataJson | nvarchar(max) | YES | NO | — |
| OccurredAt | datetime2(7) | YES | NO | — |

### dbo.RideGroup

Primary key: GroupId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| GroupId | int | NO | YES | PK |
| CreatedByUserId | int | YES | NO | FK |
| GroupName | nvarchar(100) | YES | NO | — |
| Description | nvarchar(500) | YES | NO | — |
| IsActive | bit | YES | NO | — |
| CreatedAt | datetime2(7) | YES | NO | — |

### dbo.RideLiveStatus

Primary key: LiveStatusId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| LiveStatusId | int | NO | YES | PK |
| RideShareId | int | YES | NO | FK |
| UserId | int | YES | NO | FK |
| BookingId | int | YES | NO | FK |
| ParticipantRole | varchar(10) | YES | NO | — |
| TravelStatus | varchar(30) | YES | NO | — |
| Latitude | decimal(9,6) | YES | NO | — |
| Longitude | decimal(9,6) | YES | NO | — |
| LocationAccuracyMeters | decimal(8,2) | YES | NO | — |
| HeadingDegrees | smallint | YES | NO | — |
| SpeedKmh | decimal(6,2) | YES | NO | — |
| RouteProgressKm | decimal(10,3) | YES | NO | — |
| ExpectedReadyAt | datetime2(7) | YES | NO | — |
| LocationSharingEnabled | bit | YES | NO | — |
| LocationCapturedAt | datetime2(7) | YES | NO | — |
| LocationReceivedAt | datetime2(7) | YES | NO | — |
| StatusChangedAt | datetime2(7) | YES | NO | — |
| LastUpdatedAt | datetime2(7) | YES | NO | — |
| TrackingEndedAt | datetime2(7) | YES | NO | — |

### dbo.RideMessage

Primary key: MessageId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| MessageId | int | NO | YES | PK |
| BookingId | int | YES | NO | FK |
| RideShareId | int | YES | NO | FK |
| SenderUserId | int | YES | NO | FK |
| RecipientUserId | int | YES | NO | FK |
| MessageText | nvarchar(2000) | YES | NO | — |
| SentAt | datetime2(7) | YES | NO | — |
| ReadAt | datetime2(7) | YES | NO | — |
| ClientMessageId | uniqueidentifier | YES | NO | — |

### dbo.RideNavigationState

Primary key: RideShareId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| RideShareId | int | NO | NO | PK, FK |
| RouteId | uniqueidentifier | YES | NO | — |
| RideVersion | binary(8) | YES | NO | — |
| RouteJson | nvarchar(max) | YES | NO | — |
| Status | varchar(32) | NO | NO | — |
| GeometryProgressMeters | float | NO | NO | — |
| GeometryLengthMeters | float | NO | NO | — |
| DistanceFromRouteMeters | float | YES | NO | — |
| ConsecutiveOffRoute | int | NO | NO | — |
| LastProcessedCapturedAt | datetime2(7) | YES | NO | — |
| LastOnRouteCapturedAt | datetime2(7) | YES | NO | — |
| LastOffRouteCapturedAt | datetime2(7) | YES | NO | — |
| LastAttemptAt | datetime2(7) | YES | NO | — |
| CalculatedAt | datetime2(7) | YES | NO | — |
| StateVersion | timestamp | NO | NO | — |

### dbo.RideRequest

Primary key: RequestId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| RequestId | int | NO | YES | PK |
| RideShareId | int | YES | NO | FK |
| RiderUserId | int | YES | NO | FK |
| InitiatedByUserId | int | YES | NO | FK |
| TripPlanId | int | YES | NO | FK |
| PickupLocation | nvarchar(200) | YES | NO | — |
| DropoffLocation | nvarchar(200) | YES | NO | — |
| PickupLatitude | decimal(9,6) | YES | NO | — |
| PickupLongitude | decimal(9,6) | YES | NO | — |
| DropoffLatitude | decimal(9,6) | YES | NO | — |
| DropoffLongitude | decimal(9,6) | YES | NO | — |
| PickupRouteKm | decimal(10,3) | YES | NO | — |
| DropoffRouteKm | decimal(10,3) | YES | NO | — |
| RequestedSeats | int | YES | NO | — |
| LuggageBags | smallint | YES | NO | — |
| PreferenceAgreementJson | nvarchar(max) | YES | NO | — |
| RequestStatus | varchar(20) | YES | NO | — |
| RequestedAt | datetime2(7) | YES | NO | — |

### dbo.RiderTripPlan

Primary key: TripPlanId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| TripPlanId | int | NO | YES | PK |
| UserId | int | YES | NO | FK |
| Origin | nvarchar(200) | YES | NO | — |
| Destination | nvarchar(200) | YES | NO | — |
| OriginLatitude | decimal(9,6) | YES | NO | — |
| OriginLongitude | decimal(9,6) | YES | NO | — |
| DestinationLatitude | decimal(9,6) | YES | NO | — |
| DestinationLongitude | decimal(9,6) | YES | NO | — |
| DepartureWindowStart | datetime2(7) | YES | NO | — |
| DepartureWindowEnd | datetime2(7) | YES | NO | — |
| ExpiresAt | datetime2(7) | YES | NO | — |
| RequiredSeats | int | YES | NO | — |
| LuggageBags | smallint | YES | NO | — |
| PlanStatus | varchar(20) | YES | NO | — |
| CreatedAt | datetime2(7) | YES | NO | — |
| TripMode | varchar(10) | NO | NO | — |
| RiderLocationFlexibilityMeters | float | YES | NO | — |

### dbo.RideSeat

Primary key: RideSeatId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| RideSeatId | int | NO | YES | PK |
| RideShareId | int | YES | NO | FK |
| SeatNumber | int | YES | NO | — |
| BookingId | int | YES | NO | FK |

### dbo.RideShare

Primary key: RideShareId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| RideShareId | int | NO | YES | PK |
| DriverUserId | int | YES | NO | FK |
| VehicleId | int | YES | NO | FK |
| GroupId | int | YES | NO | FK |
| GroupScheduleId | int | YES | NO | FK |
| Visibility | varchar(20) | YES | NO | — |
| Origin | nvarchar(200) | YES | NO | — |
| Destination | nvarchar(200) | YES | NO | — |
| OriginLatitude | decimal(9,6) | YES | NO | — |
| OriginLongitude | decimal(9,6) | YES | NO | — |
| DestinationLatitude | decimal(9,6) | YES | NO | — |
| DestinationLongitude | decimal(9,6) | YES | NO | — |
| RouteDistanceKm | decimal(10,3) | YES | NO | — |
| RouteGeometryJson | nvarchar(max) | YES | NO | — |
| DepartureTime | datetime2(7) | YES | NO | — |
| JourneyCost | decimal(12,2) | YES | NO | — |
| RideStatus | varchar(20) | YES | NO | — |
| RowVersion | timestamp | NO | NO | — |
| LuggageCapacity | smallint | YES | NO | — |
| DetourToleranceKm | decimal(6,2) | YES | NO | — |
| CreatedAt | datetime2(7) | YES | NO | — |
| RideMode | varchar(10) | NO | NO | — |

### dbo.SavedLocation

Primary key: SavedLocationId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| SavedLocationId | int | NO | YES | PK |
| UserId | int | NO | NO | FK |
| Label | nvarchar(100) | NO | NO | — |
| Address | nvarchar(300) | NO | NO | — |
| Latitude | decimal(9,6) | NO | NO | — |
| Longitude | decimal(9,6) | NO | NO | — |
| CreatedAt | datetime2(7) | NO | NO | — |
| UpdatedAt | datetime2(7) | YES | NO | — |

### dbo.SavedRoute

Primary key: SavedRouteId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| SavedRouteId | int | NO | YES | PK |
| UserId | int | NO | NO | FK |
| RouteName | nvarchar(100) | NO | NO | — |
| Origin | nvarchar(200) | NO | NO | — |
| Destination | nvarchar(200) | NO | NO | — |
| OriginLatitude | decimal(9,6) | NO | NO | — |
| OriginLongitude | decimal(9,6) | NO | NO | — |
| DestinationLatitude | decimal(9,6) | NO | NO | — |
| DestinationLongitude | decimal(9,6) | NO | NO | — |
| StopoversJson | nvarchar(max) | NO | NO | — |
| CreatedAt | datetime2(7) | NO | NO | — |
| UpdatedAt | datetime2(7) | YES | NO | — |

### dbo.ShareRide

Primary key: ShareRideId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| ShareRideId | int | NO | YES | PK |
| RideShareId | int | YES | NO | FK |
| SharedByUserId | int | YES | NO | FK |
| ShareTokenHash | binary(32) | YES | NO | — |
| ExpiresAt | datetime2(7) | YES | NO | — |
| RevokedAt | datetime2(7) | YES | NO | — |
| CreatedAt | datetime2(7) | YES | NO | — |
| BookingId | int | YES | NO | FK |
| IncludeOwnLocation | bit | NO | NO | — |

### dbo.Stopover

Primary key: StopoverId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| StopoverId | int | NO | YES | PK |
| RideShareId | int | YES | NO | FK |
| BookingId | int | YES | NO | FK |
| LocationName | nvarchar(200) | YES | NO | — |
| Latitude | decimal(9,6) | YES | NO | — |
| Longitude | decimal(9,6) | YES | NO | — |
| StopOrder | int | YES | NO | — |
| RouteKm | decimal(10,3) | YES | NO | — |
| StopType | varchar(20) | YES | NO | — |
| EstimatedArrivalTime | datetime2(7) | YES | NO | — |

### dbo.User

Primary key: UserId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| UserId | int | NO | YES | PK |
| FullName | nvarchar(100) | YES | NO | — |
| UserName | nvarchar(256) | YES | NO | — |
| Email | nvarchar(256) | YES | NO | — |
| PasswordHash | nvarchar(512) | YES | NO | — |
| PhoneNumber | nvarchar(30) | YES | NO | — |
| ProfileImageUrl | nvarchar(500) | YES | NO | — |
| CurrentMode | varchar(10) | YES | NO | — |
| DriverVerified | bit | YES | NO | — |
| CreatedAt | datetime2(7) | YES | NO | — |
| NormalizedEmail | nvarchar(256) | YES | NO | — |
| NormalizedUserName | nvarchar(256) | YES | NO | — |
| EmailConfirmed | bit | NO | NO | — |
| PhoneNumberConfirmed | bit | NO | NO | — |
| SecurityStamp | nvarchar(max) | YES | NO | — |
| ConcurrencyStamp | nvarchar(max) | YES | NO | — |
| LockoutEnabled | bit | NO | NO | — |
| LockoutEnd | datetimeoffset(7) | YES | NO | — |
| AccessFailedCount | int | NO | NO | — |
| Gender | nvarchar(20) | YES | NO | — |

### dbo.UserPreference

Primary key: UserId,PreferenceId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| UserId | int | NO | NO | PK, FK |
| PreferenceId | int | NO | NO | PK, FK |
| BooleanValue | bit | YES | NO | — |
| NumberValue | int | YES | NO | — |
| AllowCompromise | bit | NO | NO | — |

### dbo.Vehicle

Primary key: VehicleId.

| Column | SQL type | Nullable | Identity | Key membership |
| --- | --- | --- | --- | --- |
| VehicleId | int | NO | YES | PK |
| UserId | int | YES | NO | FK |
| Make | nvarchar(50) | YES | NO | — |
| Model | nvarchar(50) | YES | NO | — |
| ModelYear | smallint | YES | NO | — |
| Color | nvarchar(30) | YES | NO | — |
| RegistrationNumber | nvarchar(30) | YES | NO | — |
| PassengerCapacity | int | YES | NO | — |
| IsVerified | bit | YES | NO | — |
| RegistrationAuthority | nvarchar(40) | YES | NO | — |
| NormalizedRegistrationNumber | nvarchar(30) | YES | NO | — |
| VehicleType | varchar(10) | YES | NO | — |
| IsActive | bit | NO | NO | — |
| DeactivatedAt | datetime2(7) | YES | NO | — |
| DeletedAt | datetime2(7) | YES | NO | — |
| RowVersion | timestamp | NO | NO | — |

## Foreign-key constraints

| Constraint | Child columns | Referenced columns | Disabled |
| --- | --- | --- | --- |
| FK_AuthRefreshToken_PreviousSameSession | dbo.AuthRefreshToken (RotatedFromTokenId, SessionId) | dbo.AuthRefreshToken (RefreshTokenId, SessionId) | false |
| FK_AuthRefreshToken_Session | dbo.AuthRefreshToken (SessionId) | dbo.AuthSession (SessionId) | false |
| FK_AuthSession_User | dbo.AuthSession (UserId) | dbo.User (UserId) | false |
| FK_BookingPickupEstimate_BookingId_RideBooking | dbo.BookingPickupEstimate (BookingId) | dbo.RideBooking (BookingId) | false |
| FK_DriverDocument_UserId_User | dbo.DriverDocument (UserId) | dbo.User (UserId) | false |
| FK_DriverDocument_VehicleOwner | dbo.DriverDocument (VehicleId, UserId) | dbo.Vehicle (VehicleId, UserId) | false |
| FK_EmergencyContact_UserId_User | dbo.EmergencyContact (UserId) | dbo.User (UserId) | false |
| FK_GroupInvitation_GroupId_RideGroup | dbo.GroupInvitation (GroupId) | dbo.RideGroup (GroupId) | false |
| FK_GroupInvitation_ReceiverUserId_User | dbo.GroupInvitation (ReceiverUserId) | dbo.User (UserId) | false |
| FK_GroupInvitation_SenderUserId_User | dbo.GroupInvitation (SenderUserId) | dbo.User (UserId) | false |
| FK_GroupMembers_GroupId_RideGroup | dbo.GroupMembers (GroupId) | dbo.RideGroup (GroupId) | false |
| FK_GroupMembers_UserId_User | dbo.GroupMembers (UserId) | dbo.User (UserId) | false |
| FK_GroupRoute_GroupId_RideGroup | dbo.GroupRoute (GroupId) | dbo.RideGroup (GroupId) | false |
| FK_GroupRouteStop_GroupRouteId_GroupRoute | dbo.GroupRouteStop (GroupRouteId) | dbo.GroupRoute (GroupRouteId) | false |
| FK_GroupSchedule_GroupRouteId_GroupId_GroupRoute | dbo.GroupSchedule (GroupRouteId, GroupId) | dbo.GroupRoute (GroupRouteId, GroupId) | false |
| FK_IssueReport_BookingId_RideShareId_RideBooking | dbo.IssueReport (BookingId, RideShareId) | dbo.RideBooking (BookingId, RideShareId) | false |
| FK_IssueReport_ReportedByUserId_User | dbo.IssueReport (ReportedByUserId) | dbo.User (UserId) | false |
| FK_IssueReport_RideEventId_RideShareId_RideEvent | dbo.IssueReport (RideEventId, RideShareId) | dbo.RideEvent (EventId, RideShareId) | false |
| FK_IssueReport_RideShareId_RideShare | dbo.IssueReport (RideShareId) | dbo.RideShare (RideShareId) | false |
| FK_JourneyPreference_PreferenceId_Preference | dbo.JourneyPreference (PreferenceId) | dbo.Preference (PreferenceId) | false |
| FK_JourneyPreference_RiderTripPlanId_RiderTripPlan | dbo.JourneyPreference (RiderTripPlanId) | dbo.RiderTripPlan (TripPlanId) | false |
| FK_JourneyPreference_RideShareId_RideShare | dbo.JourneyPreference (RideShareId) | dbo.RideShare (RideShareId) | false |
| FK_Notification_BookingId_RideShareId_RideBooking | dbo.Notification (BookingId, RideShareId) | dbo.RideBooking (BookingId, RideShareId) | false |
| FK_Notification_RideEventId_RideShareId_RideEvent | dbo.Notification (RideEventId, RideShareId) | dbo.RideEvent (EventId, RideShareId) | false |
| FK_Notification_RideShareId_RideShare | dbo.Notification (RideShareId) | dbo.RideShare (RideShareId) | false |
| FK_Notification_UserId_User | dbo.Notification (UserId) | dbo.User (UserId) | false |
| FK_PasswordRecovery_User | dbo.PasswordRecovery (UserId) | dbo.User (UserId) | false |
| FK_Preference_CreatedByUserId_User | dbo.Preference (CreatedByUserId) | dbo.User (UserId) | false |
| FK_Rating_BookingId_RideBooking | dbo.Rating (BookingId) | dbo.RideBooking (BookingId) | false |
| FK_Rating_ReviewedUserId_User | dbo.Rating (ReviewedUserId) | dbo.User (UserId) | false |
| FK_Rating_ReviewerUserId_User | dbo.Rating (ReviewerUserId) | dbo.User (UserId) | false |
| FK_RideBooking_RequestId_RideShareId_RiderUserId_RideRequest | dbo.RideBooking (RequestId, RideShareId, RiderUserId) | dbo.RideRequest (RequestId, RideShareId, RiderUserId) | false |
| FK_RideCostCalculation_RequestId_RideRequest | dbo.RideCostCalculation (RequestId) | dbo.RideRequest (RequestId) | false |
| FK_RideEvent_BookingId_RideShareId_RideBooking | dbo.RideEvent (BookingId, RideShareId) | dbo.RideBooking (BookingId, RideShareId) | false |
| FK_RideEvent_RideShareId_RideShare | dbo.RideEvent (RideShareId) | dbo.RideShare (RideShareId) | false |
| FK_RideEvent_UserId_User | dbo.RideEvent (UserId) | dbo.User (UserId) | false |
| FK_RideGroup_CreatedByUserId_User | dbo.RideGroup (CreatedByUserId) | dbo.User (UserId) | false |
| FK_RideLiveStatus_BookingId_RideShareId_UserId_RideBooking | dbo.RideLiveStatus (BookingId, RideShareId, UserId) | dbo.RideBooking (BookingId, RideShareId, RiderUserId) | false |
| FK_RideLiveStatus_RideShareId_RideShare | dbo.RideLiveStatus (RideShareId) | dbo.RideShare (RideShareId) | false |
| FK_RideLiveStatus_UserId_User | dbo.RideLiveStatus (UserId) | dbo.User (UserId) | false |
| FK_RideMessage_BookingId_RideShareId_RideBooking | dbo.RideMessage (BookingId, RideShareId) | dbo.RideBooking (BookingId, RideShareId) | false |
| FK_RideMessage_RecipientUserId_User | dbo.RideMessage (RecipientUserId) | dbo.User (UserId) | false |
| FK_RideMessage_SenderUserId_User | dbo.RideMessage (SenderUserId) | dbo.User (UserId) | false |
| FK_RideNavigationState_RideShare | dbo.RideNavigationState (RideShareId) | dbo.RideShare (RideShareId) | false |
| FK_RideRequest_InitiatedByUserId_User | dbo.RideRequest (InitiatedByUserId) | dbo.User (UserId) | false |
| FK_RideRequest_RiderUserId_User | dbo.RideRequest (RiderUserId) | dbo.User (UserId) | false |
| FK_RideRequest_RideShareId_RideShare | dbo.RideRequest (RideShareId) | dbo.RideShare (RideShareId) | false |
| FK_RideRequest_TripPlanId_RiderUserId_RiderTripPlan | dbo.RideRequest (TripPlanId, RiderUserId) | dbo.RiderTripPlan (TripPlanId, UserId) | false |
| FK_RiderTripPlan_UserId_User | dbo.RiderTripPlan (UserId) | dbo.User (UserId) | false |
| FK_RideSeat_BookingId_RideShareId_RideBooking | dbo.RideSeat (BookingId, RideShareId) | dbo.RideBooking (BookingId, RideShareId) | false |
| FK_RideSeat_RideShareId_RideShare | dbo.RideSeat (RideShareId) | dbo.RideShare (RideShareId) | false |
| FK_RideShare_DriverUserId_User | dbo.RideShare (DriverUserId) | dbo.User (UserId) | false |
| FK_RideShare_GroupId_RideGroup | dbo.RideShare (GroupId) | dbo.RideGroup (GroupId) | false |
| FK_RideShare_GroupScheduleId_GroupId_GroupSchedule | dbo.RideShare (GroupScheduleId, GroupId) | dbo.GroupSchedule (GroupScheduleId, GroupId) | false |
| FK_RideShare_VehicleId_DriverUserId_Vehicle | dbo.RideShare (VehicleId, DriverUserId) | dbo.Vehicle (VehicleId, UserId) | false |
| FK_SavedLocation_User | dbo.SavedLocation (UserId) | dbo.User (UserId) | false |
| FK_SavedRoute_User | dbo.SavedRoute (UserId) | dbo.User (UserId) | false |
| FK_ShareRide_BookingRide | dbo.ShareRide (BookingId, RideShareId) | dbo.RideBooking (BookingId, RideShareId) | false |
| FK_ShareRide_RideShareId_RideShare | dbo.ShareRide (RideShareId) | dbo.RideShare (RideShareId) | false |
| FK_ShareRide_SharedByUserId_User | dbo.ShareRide (SharedByUserId) | dbo.User (UserId) | false |
| FK_Stopover_BookingId_RideShareId_RideBooking | dbo.Stopover (BookingId, RideShareId) | dbo.RideBooking (BookingId, RideShareId) | false |
| FK_Stopover_RideShareId_RideShare | dbo.Stopover (RideShareId) | dbo.RideShare (RideShareId) | false |
| FK_UserPreference_PreferenceId_Preference | dbo.UserPreference (PreferenceId) | dbo.Preference (PreferenceId) | false |
| FK_UserPreference_UserId_User | dbo.UserPreference (UserId) | dbo.User (UserId) | false |
| FK_Vehicle_UserId_User | dbo.Vehicle (UserId) | dbo.User (UserId) | false |

## Primary, unique and other indexes

| Table | Index | Columns | Primary | Unique | Filter |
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

## Check constraints

| Table | Constraint | Definition | Disabled |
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

## Concurrency and lifecycle invariants

SQL timestamp/rowversion is an eight-byte concurrency token, not a wall-clock timestamp. It is present on RideShare.RowVersion, RideCostCalculation.RowVersion, Vehicle.RowVersion and RideNavigationState.StateVersion. Preserve the existing JSON/base64 transport and endpoint-specific conflict handling. Keep owner/participant authorization, transactions, resource/account locks, duplicate constraints and accepted booking terms. Do not change fares, seats or original route-distance commitments during waypoint retirement.

Mandatory passenger actions follow RouteKm and the existing stable StopoverId tie-breaker, allowing interleaved pickups/drop-offs. Driver waypoints shape routes; they do not require a physical stop or manual confirmation. Existing GPS/passenger-action retirement removes them from remaining navigation/ETA without recording a false physical visit. Retain the unused manual endpoint only for compatibility.

## Mapping/startup caveats

Database First mappings are under Data and Models, with existing auth/optional-feature configuration. TestEnvironmentGuard is active. Main/message/vehicle/auth/share schema-guard invocation lines in Program.cs are already commented at62,70,76,91,98; a guard class existing is not proof of startup enforcement. Do not disable protections or apply proposed SQL to hide a difference. Review the test-only flexibility constraint separately before any authorized schema task.

The recovered metadata does not include every DEFAULT expression, FK delete/update action or trigger definition. Those properties are deliberately not invented. Before a future schema change, query them read-only and inspect existing mappings. This file is not a complete database restore script.

## Geospatial stores outside SQL Server

The34 application tables above are business data. Offline tiles are in D:/HumRah.Infrastructure/data/tiles/pakistan.mbtiles; search is in data/locations/locations.db (Locations plus FTS5 LocationSearch). OSRM reads processed .osrm.* files. See OFFLINE_MAP_IMPLEMENTATION_GUIDE.md for the complete map pipeline.
