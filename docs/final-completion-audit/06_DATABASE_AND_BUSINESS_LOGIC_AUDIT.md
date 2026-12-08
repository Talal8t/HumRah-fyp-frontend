# HumRah — Database integrity and business logic

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

## Actual metadata and parity

| Catalog | Tables | Columns | Foreign keys | FK columns | Checks | Indexes |
| --- | --- | --- | --- | --- | --- | --- |
| Main | 35 | 360 | 65 | 84 | 19 | 76 |
| Testing | 34 | 355 | 65 | 84 | 20 | 74 |

Main-only dbo.sysdiagrams contributes five columns and two indexes for database-design tooling. Excluding that tooling table, application columns/types/nullability/precision, indexes/keys, defaults and foreign-key definitions/actions match. Testing alone has CK_RiderTripPlan_FlexibilityNonnegative (NULL or >=0). AUD-02 remains documented, without schema changes.

Metadata ultimately used existing local diagnostic credentials after restricted sys.columns inspection timed out on query3; all API/provider mutations remained on humrah_test_user/fyp_Humrah_Test. An initial PowerShell connection-builder key error was corrected only in the audit script. No permissions were granted and no guard bypassed.

## Isolation and safeguards

Fresh checks confirmed database fyp_Humrah_Test, original login humrah_test_user, and zero sysadmin/dbcreator/db_owner/db_ddladmin/db_securityadmin/CONTROL/ALTER/main-access/other user-database access. TestEnvironmentGuard opened both EF connections before writing the verified loopback listener marker. Independent fresh64-byte JWT key stayed in process memory/environment. Testing private storage differs from main and has no reparse-point escape. JWT/session authentication, participant/owner authorization, input validation, SQL constraints, Serializable transactions and resource coordination remain unchanged.

## Actual integrity checks

65 FK orphan anti-join checks per database returned0 before and after tests. Duplicate ride-seat numbers, duplicate booking/request relationship and negative costs returned0. Six lifecycle/window/relationship checks returned0: picked up without pickup time; completed without drop-off; wrong-ride seat allocation; cancelled/no-show still allocated; completed ride with active bookings; invalid trip windows. Two additional legacy booking-history aggregates also returned0. These snapshots are finite checks, not proof of every possible state/race.

Eight-byte rowversions exist on RideShare.RowVersion, Vehicle.RowVersion, RideCostCalculation.RowVersion and RideNavigationState.StateVersion. RiderTripPlan has no edit revision token; disable its excluded PUT rather than introducing revision/schema infrastructure.

## Preservation and test records

No SQL DDL, migration, database reset, or main-business mutation was issued. Main table counts and BINARY_CHECKSUM aggregates match before/after. These coarse checksums corroborate the SELECT-only command record; they are not cryptographic proof against external changes. Synthetic Testing fixtures were retained; existing test data was not cleaned.

| Testing table | Before | After | Net change |
| --- | --- | --- | --- |
| [dbo].[AuthRefreshToken] | 181 | 199 | 18 |
| [dbo].[AuthSession] | 164 | 182 | 18 |
| [dbo].[BookingPickupEstimate] | 5 | 8 | 3 |
| [dbo].[DriverDocument] | 524 | 573 | 49 |
| [dbo].[EmergencyContact] | 591 | 634 | 43 |
| [dbo].[GroupInvitation] | 48 | 54 | 6 |
| [dbo].[GroupMembers] | 48 | 54 | 6 |
| [dbo].[GroupRoute] | 10 | 14 | 4 |
| [dbo].[GroupRouteStop] | 6 | 10 | 4 |
| [dbo].[GroupSchedule] | 7 | 9 | 2 |
| [dbo].[IssueReport] | 3 | 5 | 2 |
| [dbo].[JourneyPreference] | 175 | 189 | 14 |
| [dbo].[Notification] | 1145 | 1421 | 276 |
| [dbo].[Rating] | 2 | 4 | 2 |
| [dbo].[RideBooking] | 158 | 209 | 51 |
| [dbo].[RideCostCalculation] | 185 | 236 | 51 |
| [dbo].[RideEvent] | 507 | 648 | 141 |
| [dbo].[RideGroup] | 25 | 27 | 2 |
| [dbo].[RideLiveStatus] | 27 | 39 | 12 |
| [dbo].[RideMessage] | 42 | 46 | 4 |
| [dbo].[RideNavigationState] | 8 | 14 | 6 |
| [dbo].[RideRequest] | 186 | 237 | 51 |
| [dbo].[RiderTripPlan] | 233 | 287 | 54 |
| [dbo].[RideSeat] | 199 | 252 | 53 |
| [dbo].[RideShare] | 136 | 166 | 30 |
| [dbo].[ShareRide] | 21 | 23 | 2 |
| [dbo].[Stopover] | 375 | 513 | 138 |
| [dbo].[User] | 665 | 753 | 88 |
| [dbo].[Vehicle] | 123 | 151 | 28 |

New parent IDs: RideGroup: 26, 27; User: 691, 692, 693, 694, 695, 696, 697, 698, 699, 700, 701, 702, 703, 704, 705, 706, 707, 708, 709, 710, 711, 712, 713, 714, 715, 716, 717, 718, 719, 720, 721, 722, 723, 724, 725, 726, 727, 728, 729, 730, 731, 732, 733, 734, 735, 736, 737, 738, 739, 740, 741, 742, 743, 744, 745, 746, 747, 748, 749, 750, 751, 752, 753, 754, 755, 756, 757, 758, 759, 760, 761, 762, 763, 764, 765, 766, 767, 768, 769, 770, 771, 772, 773, 774, 775, 776, 777, 778; RideRequest: 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223, 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237; RideBooking: 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209; RiderTripPlan: 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255, 256, 257, 258, 259, 260, 261, 262, 263, 264, 265, 266, 267, 268, 269, 270, 271, 272, 273, 274, 275, 276, 277, 278, 279, 280, 281, 282, 283, 284, 285, 286, 287; ShareRide: 22, 23; RideShare: 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166; Notification: 1146, 1147, 1148, 1149, 1150, 1151, 1152, 1153, 1154, 1155, 1156, 1157, 1158, 1159, 1160, 1161, 1162, 1163, 1164, 1165, 1166, 1167, 1168, 1169, 1170, 1171, 1172, 1173, 1174, 1175, 1176, 1177, 1178, 1179, 1180, 1181, 1182, 1183, 1184, 1185, 1186, 1187, 1188, 1189, 1190, 1191, 1192, 1193, 1194, 1195, 1196, 1197, 1198, 1199, 1200, 1201, 1202, 1203, 1204, 1205, 1206, 1207, 1208, 1209, 1210, 1211, 1212, 1213, 1214, 1215, 1216, 1217, 1218, 1219, 1220, 1221, 1222, 1223, 1224, 1225, 1226, 1227, 1228, 1229, 1230, 1231, 1232, 1233, 1234, 1235, 1236, 1237, 1238, 1239, 1240, 1241, 1242, 1243, 1244, 1245, 1246, 1247, 1248, 1249, 1250, 1251, 1252, 1253, 1254, 1255, 1256, 1257, 1258, 1259, 1260, 1261, 1262, 1263, 1264, 1265, 1266, 1267, 1268, 1269, 1270, 1271, 1272, 1273, 1274, 1275, 1276, 1277, 1278, 1279, 1280, 1281, 1282, 1283, 1284, 1285, 1286, 1287, 1288, 1289, 1290, 1291, 1292, 1293, 1294, 1295, 1296, 1297, 1298, 1299, 1300, 1301, 1302, 1303, 1304, 1305, 1306, 1307, 1308, 1309, 1310, 1311, 1312, 1313, 1314, 1315, 1316, 1317, 1318, 1319, 1320, 1321, 1322, 1323, 1324, 1325, 1326, 1327, 1328, 1329, 1330, 1331, 1332, 1333, 1334, 1335, 1336, 1337, 1338, 1339, 1340, 1341, 1342, 1343, 1344, 1345, 1346, 1347, 1348, 1349, 1350, 1351, 1352, 1353, 1354, 1355, 1356, 1357, 1358, 1359, 1360, 1361, 1362, 1363, 1364, 1365, 1366, 1367, 1368, 1369, 1370, 1371, 1372, 1373, 1374, 1375, 1376, 1377, 1378, 1379, 1380, 1381, 1382, 1383, 1384, 1385, 1386, 1387, 1388, 1389, 1390, 1391, 1392, 1393, 1394, 1395, 1396, 1397, 1398, 1399, 1400, 1401, 1402, 1403, 1404, 1405, 1406, 1407, 1408, 1409, 1410, 1411, 1412, 1413, 1414, 1415, 1416, 1417, 1418, 1419, 1420, 1421; Vehicle: 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 153, 154, 155.

Full integer primary-key ledger, including dependent records: [fixture-row-ids.json](<C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/final-audit/fixture-row-ids.json>). Table deltas: [test-record-ledger.json](<C:/Users/UC/.codex/visualizations/2026/12/05/01a246e4-5b1d-7cc2-9dcb-8725e5396e42/final-audit/test-record-ledger.json>). Alternate-key FK components are excluded from attribution. Opaque session/refresh IDs and secrets are omitted; those tables grew by18 each. Successful synthetic driver document uploads remain only in isolated storage. Rollback cleanup performed by existing application/tests was not replaced with any audit deletion.

## Actual Testing columns

| Table | Column | SQL type | Length | Precision/scale | Nullable | Identity |
| --- | --- | --- | --- | --- | --- | --- |
| AuthRefreshToken | RefreshTokenId | bigint | 8 | 19/0 | false | true |
| AuthRefreshToken | SessionId | uniqueidentifier | 16 | 0/0 | false | false |
| AuthRefreshToken | TokenHash | binary | 32 | 0/0 | false | false |
| AuthRefreshToken | CreatedAt | datetime2 | 8 | 27/7 | false | false |
| AuthRefreshToken | ExpiresAt | datetime2 | 8 | 27/7 | false | false |
| AuthRefreshToken | ConsumedAt | datetime2 | 8 | 27/7 | true | false |
| AuthRefreshToken | RevokedAt | datetime2 | 8 | 27/7 | true | false |
| AuthRefreshToken | RotatedFromTokenId | bigint | 8 | 19/0 | true | false |
| AuthSession | SessionId | uniqueidentifier | 16 | 0/0 | false | false |
| AuthSession | UserId | int | 4 | 10/0 | false | false |
| AuthSession | CreatedAt | datetime2 | 8 | 27/7 | false | false |
| AuthSession | ExpiresAt | datetime2 | 8 | 27/7 | false | false |
| AuthSession | DeviceLabel | nvarchar | 200 | 0/0 | true | false |
| AuthSession | LastUsedAt | datetime2 | 8 | 27/7 | true | false |
| AuthSession | RevokedAt | datetime2 | 8 | 27/7 | true | false |
| AuthSession | RevocationReason | varchar | 32 | 0/0 | true | false |
| BookingPickupEstimate | BookingId | int | 4 | 10/0 | false | false |
| BookingPickupEstimate | DriverDistanceToPickupKm | decimal | 9 | 10/3 | true | false |
| BookingPickupEstimate | DriverEtaToPickupMinutes | smallint | 2 | 5/0 | true | false |
| BookingPickupEstimate | DriverEstimatedArrivalAt | datetime2 | 8 | 27/7 | true | false |
| BookingPickupEstimate | RiderDistanceToPickupKm | decimal | 9 | 10/3 | true | false |
| BookingPickupEstimate | RiderEtaToPickupMinutes | smallint | 2 | 5/0 | true | false |
| BookingPickupEstimate | EstimateMethod | varchar | 20 | 0/0 | true | false |
| BookingPickupEstimate | DriverLocationCapturedAt | datetime2 | 8 | 27/7 | true | false |
| BookingPickupEstimate | RiderLocationCapturedAt | datetime2 | 8 | 27/7 | true | false |
| BookingPickupEstimate | CalculatedAt | datetime2 | 8 | 27/7 | true | false |
| DriverDocument | DocumentId | int | 4 | 10/0 | false | true |
| DriverDocument | UserId | int | 4 | 10/0 | true | false |
| DriverDocument | DocumentType | varchar | 30 | 0/0 | true | false |
| DriverDocument | DocumentNumber | nvarchar | 200 | 0/0 | true | false |
| DriverDocument | DocumentPath | nvarchar | 1000 | 0/0 | true | false |
| DriverDocument | ExpiryDate | date | 3 | 10/0 | true | false |
| DriverDocument | VerificationStatus | varchar | 20 | 0/0 | true | false |
| DriverDocument | UploadedAt | datetime2 | 8 | 27/7 | true | false |
| DriverDocument | VehicleId | int | 4 | 10/0 | true | false |
| EmergencyContact | ContactId | int | 4 | 10/0 | false | true |
| EmergencyContact | UserId | int | 4 | 10/0 | true | false |
| EmergencyContact | ContactName | nvarchar | 200 | 0/0 | true | false |
| EmergencyContact | PhoneNumber | nvarchar | 60 | 0/0 | true | false |
| EmergencyContact | Relationship | nvarchar | 100 | 0/0 | true | false |
| EmergencyContact | IsPrimary | bit | 1 | 1/0 | true | false |
| EmergencyContact | IsActive | bit | 1 | 1/0 | true | false |
| GroupInvitation | InvitationId | int | 4 | 10/0 | false | true |
| GroupInvitation | GroupId | int | 4 | 10/0 | true | false |
| GroupInvitation | SenderUserId | int | 4 | 10/0 | true | false |
| GroupInvitation | ReceiverUserId | int | 4 | 10/0 | true | false |
| GroupInvitation | InvitationStatus | varchar | 20 | 0/0 | true | false |
| GroupInvitation | SentAt | datetime2 | 8 | 27/7 | true | false |
| GroupInvitation | ExpiresAt | datetime2 | 8 | 27/7 | true | false |
| GroupMembers | GroupMemberId | int | 4 | 10/0 | false | true |
| GroupMembers | GroupId | int | 4 | 10/0 | true | false |
| GroupMembers | UserId | int | 4 | 10/0 | true | false |
| GroupMembers | MembershipStatus | varchar | 20 | 0/0 | true | false |
| GroupMembers | JoinedAt | datetime2 | 8 | 27/7 | true | false |
| GroupRoute | GroupRouteId | int | 4 | 10/0 | false | true |
| GroupRoute | GroupId | int | 4 | 10/0 | true | false |
| GroupRoute | RouteName | nvarchar | 200 | 0/0 | true | false |
| GroupRoute | Origin | nvarchar | 400 | 0/0 | true | false |
| GroupRoute | Destination | nvarchar | 400 | 0/0 | true | false |
| GroupRoute | OriginLatitude | decimal | 5 | 9/6 | true | false |
| GroupRoute | OriginLongitude | decimal | 5 | 9/6 | true | false |
| GroupRoute | DestinationLatitude | decimal | 5 | 9/6 | true | false |
| GroupRoute | DestinationLongitude | decimal | 5 | 9/6 | true | false |
| GroupRoute | IsActive | bit | 1 | 1/0 | true | false |
| GroupRouteStop | GroupRouteStopId | int | 4 | 10/0 | false | true |
| GroupRouteStop | GroupRouteId | int | 4 | 10/0 | true | false |
| GroupRouteStop | StopOrder | int | 4 | 10/0 | true | false |
| GroupRouteStop | LocationName | nvarchar | 400 | 0/0 | true | false |
| GroupRouteStop | Latitude | decimal | 5 | 9/6 | true | false |
| GroupRouteStop | Longitude | decimal | 5 | 9/6 | true | false |
| GroupSchedule | GroupScheduleId | int | 4 | 10/0 | false | true |
| GroupSchedule | GroupRouteId | int | 4 | 10/0 | true | false |
| GroupSchedule | GroupId | int | 4 | 10/0 | true | false |
| GroupSchedule | DaysOfWeekMask | tinyint | 1 | 3/0 | true | false |
| GroupSchedule | DepartureTime | time | 5 | 16/7 | true | false |
| GroupSchedule | WindowStartTime | time | 5 | 16/7 | true | false |
| GroupSchedule | WindowEndTime | time | 5 | 16/7 | true | false |
| GroupSchedule | EffectiveFrom | date | 3 | 10/0 | true | false |
| GroupSchedule | EffectiveUntil | date | 3 | 10/0 | true | false |
| GroupSchedule | IsActive | bit | 1 | 1/0 | true | false |
| IssueReport | ReportId | int | 4 | 10/0 | false | true |
| IssueReport | ReportedByUserId | int | 4 | 10/0 | true | false |
| IssueReport | RideShareId | int | 4 | 10/0 | true | false |
| IssueReport | BookingId | int | 4 | 10/0 | true | false |
| IssueReport | RideEventId | int | 4 | 10/0 | true | false |
| IssueReport | Title | nvarchar | 300 | 0/0 | true | false |
| IssueReport | Description | nvarchar | 4000 | 0/0 | true | false |
| IssueReport | ReportStatus | varchar | 20 | 0/0 | true | false |
| IssueReport | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| IssueReport | ResolvedAt | datetime2 | 8 | 27/7 | true | false |
| JourneyPreference | JourneyPreferenceId | int | 4 | 10/0 | false | true |
| JourneyPreference | PreferenceId | int | 4 | 10/0 | true | false |
| JourneyPreference | RiderTripPlanId | int | 4 | 10/0 | true | false |
| JourneyPreference | RideShareId | int | 4 | 10/0 | true | false |
| JourneyPreference | BooleanValue | bit | 1 | 1/0 | true | false |
| JourneyPreference | NumberValue | int | 4 | 10/0 | true | false |
| JourneyPreference | AllowCompromise | bit | 1 | 1/0 | false | false |
| Notification | NotificationId | int | 4 | 10/0 | false | true |
| Notification | UserId | int | 4 | 10/0 | true | false |
| Notification | Title | nvarchar | 300 | 0/0 | true | false |
| Notification | Message | nvarchar | 2000 | 0/0 | true | false |
| Notification | NotificationType | varchar | 50 | 0/0 | true | false |
| Notification | RideShareId | int | 4 | 10/0 | true | false |
| Notification | BookingId | int | 4 | 10/0 | true | false |
| Notification | RideEventId | int | 4 | 10/0 | true | false |
| Notification | DedupKey | nvarchar | 320 | 0/0 | true | false |
| Notification | IsRead | bit | 1 | 1/0 | true | false |
| Notification | DeliveryStatus | varchar | 20 | 0/0 | true | false |
| Notification | AttemptCount | int | 4 | 10/0 | true | false |
| Notification | LastAttemptAt | datetime2 | 8 | 27/7 | true | false |
| Notification | NextAttemptAt | datetime2 | 8 | 27/7 | true | false |
| Notification | AcknowledgedAt | datetime2 | 8 | 27/7 | true | false |
| Notification | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| PasswordRecovery | RecoveryId | bigint | 8 | 19/0 | false | true |
| PasswordRecovery | UserId | int | 4 | 10/0 | false | false |
| PasswordRecovery | CodeHash | binary | 32 | 0/0 | false | false |
| PasswordRecovery | CreatedAt | datetime2 | 8 | 27/7 | false | false |
| PasswordRecovery | ConsumedAt | datetime2 | 8 | 27/7 | true | false |
| PasswordRecovery | RevokedAt | datetime2 | 8 | 27/7 | true | false |
| Preference | PreferenceId | int | 4 | 10/0 | false | true |
| Preference | PreferenceCode | varchar | 60 | 0/0 | true | false |
| Preference | PreferenceName | nvarchar | 200 | 0/0 | true | false |
| Preference | ValueType | varchar | 10 | 0/0 | true | false |
| Preference | CreatedByUserId | int | 4 | 10/0 | true | false |
| Rating | RatingId | int | 4 | 10/0 | false | true |
| Rating | BookingId | int | 4 | 10/0 | true | false |
| Rating | ReviewerUserId | int | 4 | 10/0 | true | false |
| Rating | ReviewedUserId | int | 4 | 10/0 | true | false |
| Rating | Score | int | 4 | 10/0 | true | false |
| Rating | ReviewText | nvarchar | 2000 | 0/0 | true | false |
| Rating | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| Rating | FeedbackTagsJson | nvarchar | 800 | 0/0 | true | false |
| RideBooking | BookingId | int | 4 | 10/0 | false | true |
| RideBooking | RequestId | int | 4 | 10/0 | true | false |
| RideBooking | RideShareId | int | 4 | 10/0 | true | false |
| RideBooking | RiderUserId | int | 4 | 10/0 | true | false |
| RideBooking | BookingStatus | varchar | 20 | 0/0 | true | false |
| RideBooking | ConfirmedAt | datetime2 | 8 | 27/7 | true | false |
| RideBooking | ScheduledPickupAt | datetime2 | 8 | 27/7 | true | false |
| RideBooking | PickupTime | datetime2 | 8 | 27/7 | true | false |
| RideBooking | DropoffTime | datetime2 | 8 | 27/7 | true | false |
| RideCostCalculation | CostCalculationId | int | 4 | 10/0 | false | true |
| RideCostCalculation | RequestId | int | 4 | 10/0 | true | false |
| RideCostCalculation | CalculationStatus | varchar | 20 | 0/0 | true | false |
| RideCostCalculation | JourneyCostSnapshot | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | EstimatedAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | LockedAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | MaximumAcceptedAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | CurrentAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | FinalAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | SharedDistanceKm | decimal | 9 | 10/3 | true | false |
| RideCostCalculation | EligibleDetourAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | PlatformFeeAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | CapAdjustmentAmount | decimal | 9 | 12/2 | true | false |
| RideCostCalculation | SegmentBreakdownJson | nvarchar | -1 | 0/0 | true | false |
| RideCostCalculation | LastCalculatedAt | datetime2 | 8 | 27/7 | true | false |
| RideCostCalculation | FinalizedAt | datetime2 | 8 | 27/7 | true | false |
| RideCostCalculation | RowVersion | timestamp | 8 | 0/0 | false | false |
| RideEvent | EventId | int | 4 | 10/0 | false | true |
| RideEvent | RideShareId | int | 4 | 10/0 | true | false |
| RideEvent | BookingId | int | 4 | 10/0 | true | false |
| RideEvent | UserId | int | 4 | 10/0 | true | false |
| RideEvent | EventType | varchar | 50 | 0/0 | true | false |
| RideEvent | EventDataJson | nvarchar | -1 | 0/0 | true | false |
| RideEvent | OccurredAt | datetime2 | 8 | 27/7 | true | false |
| RideGroup | GroupId | int | 4 | 10/0 | false | true |
| RideGroup | CreatedByUserId | int | 4 | 10/0 | true | false |
| RideGroup | GroupName | nvarchar | 200 | 0/0 | true | false |
| RideGroup | Description | nvarchar | 1000 | 0/0 | true | false |
| RideGroup | IsActive | bit | 1 | 1/0 | true | false |
| RideGroup | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | LiveStatusId | int | 4 | 10/0 | false | true |
| RideLiveStatus | RideShareId | int | 4 | 10/0 | true | false |
| RideLiveStatus | UserId | int | 4 | 10/0 | true | false |
| RideLiveStatus | BookingId | int | 4 | 10/0 | true | false |
| RideLiveStatus | ParticipantRole | varchar | 10 | 0/0 | true | false |
| RideLiveStatus | TravelStatus | varchar | 30 | 0/0 | true | false |
| RideLiveStatus | Latitude | decimal | 5 | 9/6 | true | false |
| RideLiveStatus | Longitude | decimal | 5 | 9/6 | true | false |
| RideLiveStatus | LocationAccuracyMeters | decimal | 5 | 8/2 | true | false |
| RideLiveStatus | HeadingDegrees | smallint | 2 | 5/0 | true | false |
| RideLiveStatus | SpeedKmh | decimal | 5 | 6/2 | true | false |
| RideLiveStatus | RouteProgressKm | decimal | 9 | 10/3 | true | false |
| RideLiveStatus | ExpectedReadyAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | LocationSharingEnabled | bit | 1 | 1/0 | true | false |
| RideLiveStatus | LocationCapturedAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | LocationReceivedAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | StatusChangedAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | LastUpdatedAt | datetime2 | 8 | 27/7 | true | false |
| RideLiveStatus | TrackingEndedAt | datetime2 | 8 | 27/7 | true | false |
| RideMessage | MessageId | int | 4 | 10/0 | false | true |
| RideMessage | BookingId | int | 4 | 10/0 | true | false |
| RideMessage | RideShareId | int | 4 | 10/0 | true | false |
| RideMessage | SenderUserId | int | 4 | 10/0 | true | false |
| RideMessage | RecipientUserId | int | 4 | 10/0 | true | false |
| RideMessage | MessageText | nvarchar | 4000 | 0/0 | true | false |
| RideMessage | SentAt | datetime2 | 8 | 27/7 | true | false |
| RideMessage | ReadAt | datetime2 | 8 | 27/7 | true | false |
| RideMessage | ClientMessageId | uniqueidentifier | 16 | 0/0 | true | false |
| RideNavigationState | RideShareId | int | 4 | 10/0 | false | false |
| RideNavigationState | RouteId | uniqueidentifier | 16 | 0/0 | true | false |
| RideNavigationState | RideVersion | binary | 8 | 0/0 | true | false |
| RideNavigationState | RouteJson | nvarchar | -1 | 0/0 | true | false |
| RideNavigationState | Status | varchar | 32 | 0/0 | false | false |
| RideNavigationState | GeometryProgressMeters | float | 8 | 53/0 | false | false |
| RideNavigationState | GeometryLengthMeters | float | 8 | 53/0 | false | false |
| RideNavigationState | DistanceFromRouteMeters | float | 8 | 53/0 | true | false |
| RideNavigationState | ConsecutiveOffRoute | int | 4 | 10/0 | false | false |
| RideNavigationState | LastProcessedCapturedAt | datetime2 | 8 | 27/7 | true | false |
| RideNavigationState | LastOnRouteCapturedAt | datetime2 | 8 | 27/7 | true | false |
| RideNavigationState | LastOffRouteCapturedAt | datetime2 | 8 | 27/7 | true | false |
| RideNavigationState | LastAttemptAt | datetime2 | 8 | 27/7 | true | false |
| RideNavigationState | CalculatedAt | datetime2 | 8 | 27/7 | true | false |
| RideNavigationState | StateVersion | timestamp | 8 | 0/0 | false | false |
| RideRequest | RequestId | int | 4 | 10/0 | false | true |
| RideRequest | RideShareId | int | 4 | 10/0 | true | false |
| RideRequest | RiderUserId | int | 4 | 10/0 | true | false |
| RideRequest | InitiatedByUserId | int | 4 | 10/0 | true | false |
| RideRequest | TripPlanId | int | 4 | 10/0 | true | false |
| RideRequest | PickupLocation | nvarchar | 400 | 0/0 | true | false |
| RideRequest | DropoffLocation | nvarchar | 400 | 0/0 | true | false |
| RideRequest | PickupLatitude | decimal | 5 | 9/6 | true | false |
| RideRequest | PickupLongitude | decimal | 5 | 9/6 | true | false |
| RideRequest | DropoffLatitude | decimal | 5 | 9/6 | true | false |
| RideRequest | DropoffLongitude | decimal | 5 | 9/6 | true | false |
| RideRequest | PickupRouteKm | decimal | 9 | 10/3 | true | false |
| RideRequest | DropoffRouteKm | decimal | 9 | 10/3 | true | false |
| RideRequest | RequestedSeats | int | 4 | 10/0 | true | false |
| RideRequest | LuggageBags | smallint | 2 | 5/0 | true | false |
| RideRequest | PreferenceAgreementJson | nvarchar | -1 | 0/0 | true | false |
| RideRequest | RequestStatus | varchar | 20 | 0/0 | true | false |
| RideRequest | RequestedAt | datetime2 | 8 | 27/7 | true | false |
| RiderTripPlan | TripPlanId | int | 4 | 10/0 | false | true |
| RiderTripPlan | UserId | int | 4 | 10/0 | true | false |
| RiderTripPlan | Origin | nvarchar | 400 | 0/0 | true | false |
| RiderTripPlan | Destination | nvarchar | 400 | 0/0 | true | false |
| RiderTripPlan | OriginLatitude | decimal | 5 | 9/6 | true | false |
| RiderTripPlan | OriginLongitude | decimal | 5 | 9/6 | true | false |
| RiderTripPlan | DestinationLatitude | decimal | 5 | 9/6 | true | false |
| RiderTripPlan | DestinationLongitude | decimal | 5 | 9/6 | true | false |
| RiderTripPlan | DepartureWindowStart | datetime2 | 8 | 27/7 | true | false |
| RiderTripPlan | DepartureWindowEnd | datetime2 | 8 | 27/7 | true | false |
| RiderTripPlan | ExpiresAt | datetime2 | 8 | 27/7 | true | false |
| RiderTripPlan | RequiredSeats | int | 4 | 10/0 | true | false |
| RiderTripPlan | LuggageBags | smallint | 2 | 5/0 | true | false |
| RiderTripPlan | PlanStatus | varchar | 20 | 0/0 | true | false |
| RiderTripPlan | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| RiderTripPlan | TripMode | varchar | 10 | 0/0 | false | false |
| RiderTripPlan | RiderLocationFlexibilityMeters | float | 8 | 53/0 | true | false |
| RideSeat | RideSeatId | int | 4 | 10/0 | false | true |
| RideSeat | RideShareId | int | 4 | 10/0 | true | false |
| RideSeat | SeatNumber | int | 4 | 10/0 | true | false |
| RideSeat | BookingId | int | 4 | 10/0 | true | false |
| RideShare | RideShareId | int | 4 | 10/0 | false | true |
| RideShare | DriverUserId | int | 4 | 10/0 | true | false |
| RideShare | VehicleId | int | 4 | 10/0 | true | false |
| RideShare | GroupId | int | 4 | 10/0 | true | false |
| RideShare | GroupScheduleId | int | 4 | 10/0 | true | false |
| RideShare | Visibility | varchar | 20 | 0/0 | true | false |
| RideShare | Origin | nvarchar | 400 | 0/0 | true | false |
| RideShare | Destination | nvarchar | 400 | 0/0 | true | false |
| RideShare | OriginLatitude | decimal | 5 | 9/6 | true | false |
| RideShare | OriginLongitude | decimal | 5 | 9/6 | true | false |
| RideShare | DestinationLatitude | decimal | 5 | 9/6 | true | false |
| RideShare | DestinationLongitude | decimal | 5 | 9/6 | true | false |
| RideShare | RouteDistanceKm | decimal | 9 | 10/3 | true | false |
| RideShare | RouteGeometryJson | nvarchar | -1 | 0/0 | true | false |
| RideShare | DepartureTime | datetime2 | 8 | 27/7 | true | false |
| RideShare | JourneyCost | decimal | 9 | 12/2 | true | false |
| RideShare | RideStatus | varchar | 20 | 0/0 | true | false |
| RideShare | RowVersion | timestamp | 8 | 0/0 | false | false |
| RideShare | LuggageCapacity | smallint | 2 | 5/0 | true | false |
| RideShare | DetourToleranceKm | decimal | 5 | 6/2 | true | false |
| RideShare | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| RideShare | RideMode | varchar | 10 | 0/0 | false | false |
| SavedLocation | SavedLocationId | int | 4 | 10/0 | false | true |
| SavedLocation | UserId | int | 4 | 10/0 | false | false |
| SavedLocation | Label | nvarchar | 200 | 0/0 | false | false |
| SavedLocation | Address | nvarchar | 600 | 0/0 | false | false |
| SavedLocation | Latitude | decimal | 5 | 9/6 | false | false |
| SavedLocation | Longitude | decimal | 5 | 9/6 | false | false |
| SavedLocation | CreatedAt | datetime2 | 8 | 27/7 | false | false |
| SavedLocation | UpdatedAt | datetime2 | 8 | 27/7 | true | false |
| SavedRoute | SavedRouteId | int | 4 | 10/0 | false | true |
| SavedRoute | UserId | int | 4 | 10/0 | false | false |
| SavedRoute | RouteName | nvarchar | 200 | 0/0 | false | false |
| SavedRoute | Origin | nvarchar | 400 | 0/0 | false | false |
| SavedRoute | Destination | nvarchar | 400 | 0/0 | false | false |
| SavedRoute | OriginLatitude | decimal | 5 | 9/6 | false | false |
| SavedRoute | OriginLongitude | decimal | 5 | 9/6 | false | false |
| SavedRoute | DestinationLatitude | decimal | 5 | 9/6 | false | false |
| SavedRoute | DestinationLongitude | decimal | 5 | 9/6 | false | false |
| SavedRoute | StopoversJson | nvarchar | -1 | 0/0 | false | false |
| SavedRoute | CreatedAt | datetime2 | 8 | 27/7 | false | false |
| SavedRoute | UpdatedAt | datetime2 | 8 | 27/7 | true | false |
| ShareRide | ShareRideId | int | 4 | 10/0 | false | true |
| ShareRide | RideShareId | int | 4 | 10/0 | true | false |
| ShareRide | SharedByUserId | int | 4 | 10/0 | true | false |
| ShareRide | ShareTokenHash | binary | 32 | 0/0 | true | false |
| ShareRide | ExpiresAt | datetime2 | 8 | 27/7 | true | false |
| ShareRide | RevokedAt | datetime2 | 8 | 27/7 | true | false |
| ShareRide | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| ShareRide | BookingId | int | 4 | 10/0 | true | false |
| ShareRide | IncludeOwnLocation | bit | 1 | 1/0 | false | false |
| Stopover | StopoverId | int | 4 | 10/0 | false | true |
| Stopover | RideShareId | int | 4 | 10/0 | true | false |
| Stopover | BookingId | int | 4 | 10/0 | true | false |
| Stopover | LocationName | nvarchar | 400 | 0/0 | true | false |
| Stopover | Latitude | decimal | 5 | 9/6 | true | false |
| Stopover | Longitude | decimal | 5 | 9/6 | true | false |
| Stopover | StopOrder | int | 4 | 10/0 | true | false |
| Stopover | RouteKm | decimal | 9 | 10/3 | true | false |
| Stopover | StopType | varchar | 20 | 0/0 | true | false |
| Stopover | EstimatedArrivalTime | datetime2 | 8 | 27/7 | true | false |
| User | UserId | int | 4 | 10/0 | false | true |
| User | FullName | nvarchar | 200 | 0/0 | true | false |
| User | UserName | nvarchar | 512 | 0/0 | true | false |
| User | Email | nvarchar | 512 | 0/0 | true | false |
| User | PasswordHash | nvarchar | 1024 | 0/0 | true | false |
| User | PhoneNumber | nvarchar | 60 | 0/0 | true | false |
| User | ProfileImageUrl | nvarchar | 1000 | 0/0 | true | false |
| User | CurrentMode | varchar | 10 | 0/0 | true | false |
| User | DriverVerified | bit | 1 | 1/0 | true | false |
| User | CreatedAt | datetime2 | 8 | 27/7 | true | false |
| User | NormalizedEmail | nvarchar | 512 | 0/0 | true | false |
| User | NormalizedUserName | nvarchar | 512 | 0/0 | true | false |
| User | EmailConfirmed | bit | 1 | 1/0 | false | false |
| User | PhoneNumberConfirmed | bit | 1 | 1/0 | false | false |
| User | SecurityStamp | nvarchar | -1 | 0/0 | true | false |
| User | ConcurrencyStamp | nvarchar | -1 | 0/0 | true | false |
| User | LockoutEnabled | bit | 1 | 1/0 | false | false |
| User | LockoutEnd | datetimeoffset | 10 | 34/7 | true | false |
| User | AccessFailedCount | int | 4 | 10/0 | false | false |
| User | Gender | nvarchar | 40 | 0/0 | true | false |
| UserPreference | UserId | int | 4 | 10/0 | false | false |
| UserPreference | PreferenceId | int | 4 | 10/0 | false | false |
| UserPreference | BooleanValue | bit | 1 | 1/0 | true | false |
| UserPreference | NumberValue | int | 4 | 10/0 | true | false |
| UserPreference | AllowCompromise | bit | 1 | 1/0 | false | false |
| Vehicle | VehicleId | int | 4 | 10/0 | false | true |
| Vehicle | UserId | int | 4 | 10/0 | true | false |
| Vehicle | Make | nvarchar | 100 | 0/0 | true | false |
| Vehicle | Model | nvarchar | 100 | 0/0 | true | false |
| Vehicle | ModelYear | smallint | 2 | 5/0 | true | false |
| Vehicle | Color | nvarchar | 60 | 0/0 | true | false |
| Vehicle | RegistrationNumber | nvarchar | 60 | 0/0 | true | false |
| Vehicle | PassengerCapacity | int | 4 | 10/0 | true | false |
| Vehicle | IsVerified | bit | 1 | 1/0 | true | false |
| Vehicle | RegistrationAuthority | nvarchar | 80 | 0/0 | true | false |
| Vehicle | NormalizedRegistrationNumber | nvarchar | 60 | 0/0 | true | false |
| Vehicle | VehicleType | varchar | 10 | 0/0 | true | false |
| Vehicle | IsActive | bit | 1 | 1/0 | false | false |
| Vehicle | DeactivatedAt | datetime2 | 8 | 27/7 | true | false |
| Vehicle | DeletedAt | datetime2 | 8 | 27/7 | true | false |
| Vehicle | RowVersion | timestamp | 8 | 0/0 | false | false |

## Foreign keys

| Table | Constraint | Delete | Update | Disabled | Not trusted |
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

## Indexes and uniqueness

| Table | Index | Columns | Unique | PK | Filter |
| --- | --- | --- | --- | --- | --- |
| AuthRefreshToken | IX_AuthRefreshToken_Session | SessionId | false | false |  |
| AuthRefreshToken | PK_AuthRefreshToken | RefreshTokenId | true | true |  |
| AuthRefreshToken | UQ_AuthRefreshToken_Hash | TokenHash | true | false |  |
| AuthRefreshToken | UQ_AuthRefreshToken_Id_Session | RefreshTokenId,SessionId | true | false |  |
| AuthRefreshToken | UX_AuthRefreshToken_Rotation | RotatedFromTokenId | true | false | ([RotatedFromTokenId] IS NOT NULL) |
| AuthSession | IX_AuthSession_User | UserId,ExpiresAt | false | false |  |
| AuthSession | PK_AuthSession | SessionId | true | true |  |
| BookingPickupEstimate | PK_BookingPickupEstimate | BookingId | true | true |  |
| DriverDocument | IX_DriverDocument_UserId_Status | UserId,VerificationStatus | false | false |  |
| DriverDocument | IX_DriverDocument_VehicleOwner | VehicleId,UserId | false | false | ([VehicleId] IS NOT NULL) |
| DriverDocument | PK_DriverDocument | DocumentId | true | true |  |
| DriverDocument | UX_DriverDocument_Vehicle_Type_Pending | UserId,DocumentType,VehicleId | true | false | ([UserId] IS NOT NULL AND [DocumentType] IS NOT NULL AND [VerificationStatus]='Pending') |
| EmergencyContact | PK_EmergencyContact | ContactId | true | true |  |
| GroupInvitation | PK_GroupInvitation | InvitationId | true | true |  |
| GroupInvitation | UX_GroupInvitation_Pending | GroupId,ReceiverUserId | true | false | ([GroupId] IS NOT NULL AND [ReceiverUserId] IS NOT NULL AND [InvitationStatus]='Pending') |
| GroupMembers | PK_GroupMembers | GroupMemberId | true | true |  |
| GroupMembers | UX_GroupMembers_Group_User | GroupId,UserId | true | false | ([GroupId] IS NOT NULL AND [UserId] IS NOT NULL) |
| GroupRoute | PK_GroupRoute | GroupRouteId | true | true |  |
| GroupRoute | UQ_GroupRoute_GroupRouteId_GroupId | GroupRouteId,GroupId | true | false |  |
| GroupRouteStop | PK_GroupRouteStop | GroupRouteStopId | true | true |  |
| GroupRouteStop | UX_GroupRouteStop_Route_Order | GroupRouteId,StopOrder | true | false | ([GroupRouteId] IS NOT NULL AND [StopOrder] IS NOT NULL) |
| GroupSchedule | PK_GroupSchedule | GroupScheduleId | true | true |  |
| GroupSchedule | UQ_GroupSchedule_GroupScheduleId_GroupId | GroupScheduleId,GroupId | true | false |  |
| IssueReport | PK_IssueReport | ReportId | true | true |  |
| JourneyPreference | PK_JourneyPreference | JourneyPreferenceId | true | true |  |
| Notification | IX_Notification_DeliveryDue | UserId,AttemptCount,AcknowledgedAt,DeliveryStatus,NextAttemptAt,NotificationId | false | false |  |
| Notification | IX_Notification_User_Inbox | IsRead,UserId,NotificationId | false | false |  |
| Notification | PK_Notification | NotificationId | true | true |  |
| Notification | UX_Notification_User_Dedup | UserId,DedupKey | true | false | ([DedupKey] IS NOT NULL) |
| PasswordRecovery | PK_PasswordRecovery | RecoveryId | true | true |  |
| PasswordRecovery | UQ_PasswordRecovery_Hash | CodeHash | true | false |  |
| PasswordRecovery | UX_PasswordRecovery_ActiveUser | UserId | true | false | ([ConsumedAt] IS NULL AND [RevokedAt] IS NULL) |
| Preference | PK_Preference | PreferenceId | true | true |  |
| Preference | UX_Preference_Code | PreferenceCode | true | false | ([PreferenceCode] IS NOT NULL) |
| Rating | PK_Rating | RatingId | true | true |  |
| Rating | UX_Rating_Booking_Reviewer | BookingId,ReviewerUserId | true | false |  |
| RideBooking | PK_RideBooking | BookingId | true | true |  |
| RideBooking | UQ_RideBooking_BookingId_RideShareId | BookingId,RideShareId | true | false |  |
| RideBooking | UQ_RideBooking_BookingId_RideShareId_RiderUserId | BookingId,RideShareId,RiderUserId | true | false |  |
| RideBooking | UX_RideBooking_Request | RequestId | true | false | ([RequestId] IS NOT NULL) |
| RideCostCalculation | PK_RideCostCalculation | CostCalculationId | true | true |  |
| RideEvent | PK_RideEvent | EventId | true | true |  |
| RideEvent | UQ_RideEvent_EventId_RideShareId | EventId,RideShareId | true | false |  |
| RideGroup | PK_RideGroup | GroupId | true | true |  |
| RideLiveStatus | PK_RideLiveStatus | LiveStatusId | true | true |  |
| RideMessage | IX_RideMessage_Booking_Message | RideShareId,SenderUserId,RecipientUserId,ReadAt,BookingId,MessageId | false | false |  |
| RideMessage | IX_RideMessage_Recipient_Booking_Unread | RideShareId,SenderUserId,ReadAt,RecipientUserId,BookingId,MessageId | false | false | ([ReadAt] IS NULL) |
| RideMessage | PK_RideMessage | MessageId | true | true |  |
| RideMessage | UX_RideMessage_Sender_ClientId | SenderUserId,ClientMessageId | true | false | ([SenderUserId] IS NOT NULL AND [ClientMessageId] IS NOT NULL) |
| RideNavigationState | PK__RideNavi__65B352F42209017F | RideShareId | true | true |  |
| RideRequest | PK_RideRequest | RequestId | true | true |  |
| RideRequest | UQ_RideRequest_RequestId_RideShareId_RiderUserId | RequestId,RideShareId,RiderUserId | true | false |  |
| RideRequest | UX_RideRequest_Active_Ride_Rider | RideShareId,RiderUserId | true | false | ([RideShareId] IS NOT NULL AND [RiderUserId] IS NOT NULL AND ([RequestStatus] IN ('Pending', 'Accepted'))) |
| RiderTripPlan | PK_RiderTripPlan | TripPlanId | true | true |  |
| RiderTripPlan | UQ_RiderTripPlan_TripPlanId_UserId | TripPlanId,UserId | true | false |  |
| RideSeat | PK_RideSeat | RideSeatId | true | true |  |
| RideSeat | UX_RideSeat_Ride_SeatNumber | RideShareId,SeatNumber | true | false | ([RideShareId] IS NOT NULL AND [SeatNumber] IS NOT NULL) |
| RideShare | PK_RideShare | RideShareId | true | true |  |
| SavedLocation | IX_SavedLocation_User | UserId,SavedLocationId | false | false |  |
| SavedLocation | PK_SavedLocation | SavedLocationId | true | true |  |
| SavedRoute | IX_SavedRoute_User | UserId,SavedRouteId | false | false |  |
| SavedRoute | PK_SavedRoute | SavedRouteId | true | true |  |
| ShareRide | IX_ShareRide_Owner | SharedByUserId,RideShareId,ExpiresAt | false | false |  |
| ShareRide | PK_ShareRide | ShareRideId | true | true |  |
| ShareRide | UX_ShareRide_TokenHash | ShareTokenHash | true | false | ([ShareTokenHash] IS NOT NULL) |
| Stopover | PK_Stopover | StopoverId | true | true |  |
| User | PK_User | UserId | true | true |  |
| User | UX_User_NormalizedEmail | NormalizedEmail | true | false | ([NormalizedEmail] IS NOT NULL) |
| User | UX_User_PhoneNumber | PhoneNumber | true | false | ([PhoneNumber] IS NOT NULL) |
| UserPreference | PK_UserPreference | UserId,PreferenceId | true | true |  |
| Vehicle | IX_Vehicle_UserId | UserId | false | false |  |
| Vehicle | PK_Vehicle | VehicleId | true | true |  |
| Vehicle | UQ_Vehicle_VehicleId_UserId | VehicleId,UserId | true | false |  |
| Vehicle | UX_Vehicle_Authority_Registration | RegistrationAuthority,NormalizedRegistrationNumber | true | false | ([RegistrationAuthority] IS NOT NULL AND [RegistrationNumber] IS NOT NULL) |

## Checks

| Table | Constraint | Definition | Disabled |
| --- | --- | --- | --- |
| AuthRefreshToken | CK_AuthRefreshToken_Expiry | ([ExpiresAt]>[CreatedAt]) | false |
| AuthRefreshToken | CK_AuthRefreshToken_NotSelf | ([RotatedFromTokenId] IS NULL OR [RotatedFromTokenId]<>[RefreshTokenId]) | false |
| AuthSession | CK_AuthSession_Expiry | ([ExpiresAt]>[CreatedAt]) | false |
| DriverDocument | CK_DriverDocument_DocumentType | ([DocumentType]='VEHICLE_SIDE' OR [DocumentType]='VEHICLE_REAR' OR [DocumentType]='VEHICLE_FRONT' OR [DocumentType]='VEHICLE_REGISTRATION' OR [DocumentType]='LICENSE' OR [DocumentType]='IDENTITY_PHOTO' OR [DocumentType]='CNIC_BACK' OR [DocumentType]='CNIC_FRONT') | false |
| DriverDocument | CK_DriverDocument_VehicleType | ([VehicleId] IS NULL OR [UserId] IS NOT NULL AND [DocumentType] IS NOT NULL AND ([DocumentType]='VEHICLE_SIDE' OR [DocumentType]='VEHICLE_REAR' OR [DocumentType]='VEHICLE_FRONT' OR [DocumentType]='VEHICLE_REGISTRATION')) | false |
| DriverDocument | CK_DriverDocument_VerificationStatus | ([VerificationStatus]='Rejected' OR [VerificationStatus]='Approved' OR [VerificationStatus]='Pending') | false |
| Rating | CK_Rating_ValidSubmission | ([BookingId] IS NOT NULL AND [ReviewerUserId] IS NOT NULL AND [ReviewedUserId] IS NOT NULL AND ([Score]>=(1) AND [Score]<=(5)) AND [ReviewerUserId]<>[ReviewedUserId]) | false |
| RiderTripPlan | CK_RiderTripPlan_FlexibilityNonnegative | ([RiderLocationFlexibilityMeters] IS NULL OR [RiderLocationFlexibilityMeters]>=(0)) | false |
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
