# Lecture81 — Edit Rider Trip Plan pre-implementation audit

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

## Verdict

SAFE WITH REQUIRED CORRECTIONS as a design; current readiness BLOCKED by the stale-client update requirement and unverified edit/request races. The frontend update wrapper/form/navigation is not present. Do not restart the already implemented trip creation, saved routes or matching UI.

## Existing endpoint and transaction

PUT /api/rider/trip-plans/{tripPlanId:int}, authenticated owner. Task<TripPlanResponseDto?> UpdateTripPlanAsync(int userId,int tripPlanId,CreateTripPlanDto request). It uses the SAME full input DTO as creation, with no RowVersion/expected revision.

[RiderTripPlanController.cs:109](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:109>), [RiderTripPlanService.cs:171](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:171>), [CreateTripPlanDto.cs:9](<D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/CreateTripPlanDto.cs:9>). Flow: PrepareTripTiming/ValidateRequest → Serializable transaction → User(rider)+TripPlan keys → owner plan → ValidateActivePlan → EnsureNoRideRequestsAsync → validate preferences → remove preferences → SetTripPlanDetails → save deletions → add preferences → save → commit → response. Two saves are one atomic transaction; keep locks/security/Database First.

## Eligibility scenarios

| Scenario | Actual backend rule | Frontend requirement |
| --- | --- | --- |
| Active/unexpired/no requests | Eligible after owner, window/field/preference validation | Allow only after fresh GET; save via existing trip ID |
| Pending rider request | 409 any request history | Do not cancel/invalidate it automatically to edit |
| Received driver invitation | 409 same history relation | Driver invitation counts even before rider acceptance |
| Rejected/cancelled/expired request | 409 historical row remains | Do not delete history or recalculate its agreed quote |
| Confirmed booking or multiple booked seats | Normal accepted request history/plan status blocks | Never reallocate seats or mutate booking through trip update |
| Expired plan/window | 409 missing/expired ExpiresAt or WindowEnd | Offer a new plan only as a separate explicit action |
| Cancelled plan | 409 not Active | Do not reactivate |
| Completed journey | Nonactive/booked history blocks | Historical trip/financial data read-only |
| Two devices save no-request plan | Transactions serialize; no client expected revision | AUD-04 stale last writer risk; do not claim RowVersion protection exists |
| Edit versus accept/invitation/request | Shared User/TripPlan and related keys; fresh history/status/routes rechecked | Request-first blocks edit; edit-first requires fresh matching/terms |
| Edit while matching | Matching result is advisory; protected request/accept revalidates persisted input/routes | Clear old results and refetch; do not silently reuse old consent |

## Field-level assessment

| Field | Supported contract | Required safety |
| --- | --- | --- |
| Pickup/dropoff and labels | Full replacement supported | Coordinate/name validation;6-decimal storage; invalidate preview/matches |
| Departure start/end/expiry | Full replacement supported | UTC conversion, future window/order/expiry rules; Instant timing recalculated server-side |
| TripMode | Supported Scheduled/Instant | Do not silently convert mode or extend Instant availability on a trivial unrelated change |
| RiderLocationFlexibilityMeters | Optional supported when feature enabled | Finite0..server max; explicit0 valid; omitted preserves existing selection; disabled feature503 |
| RequiredSeats | Supported1..10 DTO plus service rules | Accepted bookings/history block edits; no seat release or resize side effect |
| LuggageBags | Nonnegative short | Matching eligibility changes require refetch |
| Preferences | Full list replacement | Validate IDs/types and retain unchanged choices; omitted default[] removes them |
| Maximum payable | NOT a CreateTripPlanDto field | Remains request/booking consent via MaximumAcceptedAmount; do not add unsupported JSON/UI |
| Route geometry/alternative | Not stored as trip update contract fields | Use existing coordinate preview for display; backend matching owns compatibility |
| Revision | Absent | Add agreed expected-original comparison in existing update path without schema change before stale-save sign-off |

## Requests/invitations are blocked, not rewritten

EnsureNoRideRequestsAsync checks p.RideRequests.Any(), including historical rows. Both incoming invitations and outgoing requests refer to the plan. Editing is not permitted merely because a request is rejected/cancelled or no longer pending. There is no update path that invalidates/reprices previous requests. Follow that rule; do not invent automatic cancellation, consent replacement or fare recalculation to make an editor easier. A normal accepted booking cannot be changed through this API.

## Concurrency assessment

Update, request creation and acceptance use cooperating User/TripPlan keys; accept/request additionally coordinate driver/group/ride keys and fresh route/state/consent. Read-after-route protections compare current stored plan scalars and compatible agreement or exact ordered route inputs.15 current selected backend tests include delayed-route input reuse tests, but no SQL edit/accept race was executed.

Two editors can sequentially save an active plan with no requests; serialization protects the database transaction but cannot tell that B edited a stale original. RiderTripPlan has no RowVersion column and CreateTripPlanDto has no expected state. A frontend GET immediately before PUT reduces visible staleness but cannot close this race. Do not claim it does.

Safest simple correction: agree an expected-original field snapshot/hash in a dedicated update request contract and compare the mapped mutable scalars PLUS preference list under existing locks before applying changes; return409 if different. This is a proposed no-schema safeguard, not implemented here. Reuse deterministic canonical fields/server comparison; do not add a migration/column or a new architecture simply for this task. If product owner intentionally accepts last-writer-wins, document that limitation rather than declaring stale updates prevented.

## Manual implementation plan

1. Read fresh TripPlanResponseDto, exact creation/update DTO, status and request-history rules. Show read-only refusal when ineligible; let backend decide final permission.
2. Resolve expected-original stale-save treatment and tests first. Then add a clearly named updateTripPlan method to existing RiderTripPlanService, preserving response/error status semantics and session checks.
3. Create D:/fyp/lib/Screens/Rider/edit_trip_plan_screen.dart using simple existing input/selection widgets and setState. Prefill all unchanged seats/luggage/preferences/window/flexibility fields. Distinguish omitted flexibility from0.
4. Link from MyTrips/details for eligible own plans. Preserve the same tripPlanId; never submit createTripPlan as an edit. Avoid carrying old match/request consent into the saved result.
5. After successful response clear stale matches and reload MyTrips/request context; retain query/session/generation guards. On409 refetch; on unconfirmed PUT reconcile server state before another save.
6. Preserve excluded admin/calling/session-UI scope; no fare algorithm change or invented max-pay trip field.

Files to inspect/modify later: [rider_trip_plan_service.dart:1](<D:/fyp/lib/services/rider_trip_plan_service.dart:1>), [ridermytrips.dart:1](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1>), [ridertripplan.dart:1](<D:/fyp/lib/Screens/Rider/ridertripplan.dart:1>), [riderfindingride.dart:1](<D:/fyp/lib/Screens/Rider/riderfindingride.dart:1>), [ridermatchingrides.dart:1](<D:/fyp/lib/Screens/Rider/ridermatchingrides.dart:1>), [protected_api_service.dart:1](<D:/fyp/lib/services/protected_api_service.dart:1>), [RiderTripPlanController.cs:1](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs:1>), [RiderTripPlanService.cs:1](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs:1>), [CreateTripPlanDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/CreateTripPlanDto.cs:1>), [TripPlanResponseDto.cs:1](<D:/fyp_Humrah/fyp_Humrah/DTOs/RiderTripPlan/TripPlanResponseDto.cs:1>). Any backend correction belongs to the existing update DTO/controller/service/tests; no new table or service is required.

## Required tests

Active/no-request update and persistence; pending/incoming/rejected/cancelled/history blocks; accepted multiple seats and fare unchanged; expired/cancelled/complete rejection; two-device stale save; edit-versus-request/invitation/acceptance/matching; preferences full replacement and0 flexibility; disabled feature gate; bad UTC window; form disposal/account switch/resume; lost response/rollback; MyTrips and matches refreshed. Current Flutter71 and selected backend15 passes do not execute this not-yet-built editor.
