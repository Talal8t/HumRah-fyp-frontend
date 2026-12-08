# Lecture82 — Individual Booking Details audit

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

## Verdict

SAFE TO IMPLEMENT for a minimal read-only page; readiness READY WITH MINOR CORRECTIONS. No source/schema redesign is needed for that scope. Do not describe absent cancellation/rating/navigation fields as already in the booking response, or combine driver-only APIs into the rider path. Live driver/rider/outsider verification is still NOT TESTED.

## Existing endpoint and method

GET /api/bookings/{bookingId:int}; authenticated JWT. BookingController.GetBooking(int bookingId) calls Task<BookingResponseDto> GetByIdAsync(int userId,int bookingId). Evidence: [BookingController.cs:83](<D:/fyp_Humrah/fyp_Humrah/Controllers/BookingController.cs:83>), [BookingService.cs:268](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:268>).

GetByIdAsync reads booking, reads its ride, then rejects with404 unless the actor is the ride driver or the booking rider. That ownership test precedes associated request, cost and allocated-seat projection. A missing associated request matching booking.RequestId/ride/rider produces409 rather than an invented result. Parameters do not allow the client to replace the authenticated userId. Current code logically prevents unrelated access; no live authorization request was executed because API ports were unavailable.

## Response contract

| JSON fields | Type | Meaning/limitation |
| --- | --- | --- |
| bookingId,requestId,rideShareId,tripPlanId,driverUserId,riderUserId | int | Returned by BookingResponseDto |
| bookingStatus,pickupLocation,dropoffLocation | string | Backend mapping supplies strings; do not infer rideStatus from bookingStatus |
| confirmedAt,scheduledPickupAt,pickupTime,dropoffTime | nullable DateTimeOffset | AsUtc mapping; unavailable timestamps remain absent/null |
| seatNumbers | List<int> | CURRENT allocated seats, not guaranteed original history |
| preferenceAgreement | Dictionary<int,bool> in C#; string-keyed JSON object | Display agreed conditions using existing catalog; do not confuse with all current profile preferences |
| estimatedAmount,maximumAcceptedAmount,lockedAmount,currentAmount,finalAmount | nullable decimal | Display each label distinctly; final null is not zero |
| calculationStatus | nullable string | Do not present estimated amount as settled |
| currency | string, default PKR | Server contract value |
| canCancel | bool | Same ordinary cancellation rule as lifecycle; only server validates final action |
| rideStatus,cancellation reason/time,lifecycle flags,rating eligibility,turn guidance | NOT in this DTO | Compose authorized lifecycle/rating/navigation paths if requested; do not access nonexistent keys |

[BookingResponseDto.cs:3](<D:/fyp_Humrah/fyp_Humrah/DTOs/Booking/BookingResponseDto.cs:3>), [BookingService.cs:656](<D:/fyp_Humrah/fyp_Humrah/Services/Booking/BookingManagement/BookingService.cs:656>). Query sequence and field mapping are at BookingService597–735. Seat query specifically filters current RideSeat.BookingId, so canceled/released allocations may disappear (AUD-06). Read queries use AsNoTracking separately rather than one explicit read transaction (AUD-14); transient presentation consistency should be tested, not assumed to be corrupted.

## Role/state and failure matrix

| Case | Backend outcome/source rule | Safe presentation |
| --- | --- | --- |
| Driver owner | 200 when associated request exists | Show participant/fare projection; do not expose unrelated bookings |
| Booking rider | 200 | Use lifecycle API for ride context; driver-only ride GET is not an authorized rider shortcut |
| Third party | 404 before cost/seat projection | Clear private state; no fallback to cached record |
| Missing booking | 404 | Unavailable screen |
| Missing associated valid request | 409 | Display inconsistency/unavailable; no synthetic booking |
| Active/confirmed | Current fare/seat/time data; canCancel may be true | No duplicate lifecycle buttons in detail view |
| Cancelled/no-show | Status/history fields present; current seats may be empty | Label released/current seats; original allocation not inferred |
| Completed | Final may be available; use actual calculationStatus | Existing rating status endpoint controls eligibility |
| State changes during read/action | Several reads may overlap a state change | Refresh on return/hint; command revalidates; avoid claiming atomic snapshot |
| Lost/disconnected read | No write ambiguity | Retry safe GET with current session; do not show stale private data after access loss |

## Existing UI and reuse

DriverBookings loads owned booking lists through BookingService.getRideBookings (server /api/bookings, then requested ride filter). RiderMyTrips uses activity/service data for own plans/requests/bookings. RequestDetails and invitation pages show related fare agreements; DriverJourney/RiderJourney show current lifecycle/passenger and rating controls; activity/history shows settled data. A new page should navigate to those existing destinations rather than reimplement start/arrive/pickup/dropoff/no-show/navigation/chat/rating logic.

Relevant files: [booking_service.dart:1](<D:/fyp/lib/services/booking_service.dart:1>), [driverbookings.dart:1](<D:/fyp/lib/Screens/Driver/driverbookings.dart:1>), [ridermytrips.dart:1](<D:/fyp/lib/Screens/Rider/ridermytrips.dart:1>), [driverriderequestdetails.dart:1](<D:/fyp/lib/Screens/Driver/driverriderequestdetails.dart:1>), [riderinvitationdetails.dart:1](<D:/fyp/lib/Screens/Rider/riderinvitationdetails.dart:1>), [driverjourney.dart:1](<D:/fyp/lib/Screens/Driver/driverjourney.dart:1>), [riderjourney.dart:1](<D:/fyp/lib/Screens/Rider/riderjourney.dart:1>), [rating_service.dart:1](<D:/fyp/lib/services/rating_service.dart:1>), [ride_lifecycle_service.dart:1](<D:/fyp/lib/services/ride_lifecycle_service.dart:1>), [ride_message_service.dart:1](<D:/fyp/lib/services/ride_message_service.dart:1>), [protected_api_service.dart:1](<D:/fyp/lib/services/protected_api_service.dart:1>).

## Safest beginner-friendly plan

1. Add BookingService.getBookingById(int bookingId) using protected GET; validate positive bounded ID,200/object/expected bookingId, retain typed ApiResponseException and no fabricated success. Keep decimal values for authoritative transport; display formatting can be separate.
2. Create D:/fyp/lib/Screens/Common/booking_details_screen.dart (simple StatefulWidget/setState) with bookingId and expectedSessionId; load from the endpoint, not a mutable list-map passed as truth. Track mounted/generation/session/foreground and clear private state on access loss.
3. Show status, pickup/dropoff, current seats, known times, agreed conditions and labelled estimated/locked/current/final amounts. Empty or nullable sections say unavailable/not finalized/released as appropriate. Do not label requested seats as historical allocated seats.
4. If additional context is wanted, use existing authorized lifecycle and rating-status endpoints by returned rideId/bookingId. Do not call driver-owned GET ride detail for a rider. Only lifecycle exposes authoritative permission flags; only rating status exposes canRate/alreadyRated. Navigation remains in existing journey screen.
5. Connect MyTrips and DriverBookings rows via Navigator/MaterialPageRoute; retain current Figma-inspired cards/styles and use shared simple widgets only where useful. Refresh the source list and details after returning from cancellation/journey/rating/chat.
6. A local canCancel flag is advisory; existing cancel API remains authoritative. Re-fetch after409; no automatic mutation retry. If kept entirely read-only initially, omit direct cancellation and link to the existing permitted action context.

No new backend service/table/endpoint/schema is necessary for this minimal scope. A richer cancellation-reason/original-seat-history requirement would need separately reviewed existing-data sourcing; it must not be invented in Flutter. Do not change accepted fare records to improve display.

## Required tests before acceptance

Driver/rider/outsider/missing ID; associated-request inconsistency; null money/time; canceled/no-show released seats; completed settlement labels; current lifecycle and rating permission refresh; session switch/logout; hidden/resume/dispose; GET failure/retry; two views open during cancel/complete; source list refresh on return. These cases are proposed acceptance criteria, not passed tests. Current71 Flutter tests cover existing screens/services, not this absent page.
