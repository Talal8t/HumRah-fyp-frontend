# HumRah — Ride, trip and booking lifecycle audit

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

## Current lifecycle

Published (RideStatus Scheduled) → accepted booking Confirmed → journey InProgress → passenger Arrived → PickedUp → Completed → ride Completed. Cancelled/NoShow are terminal passenger outcomes; server controls action eligibility. A booking is read-only as agreed; cancellation remains conditional.

| Operation | State/authorization rule | Current evidence |
| --- | --- | --- |
| Publish/plan creation | Owner eligibility, UTC timing, trusted geometry/preferences and seat/capacity checks | Fresh HTTP publication/plans PASS; no edit UI |
| Request/invitation | Fresh matching, correct actor direction, version and agreement/maximum consent | Both directions201/accept200 + SQL locked amounts PASS |
| Acceptance/seats | Serializable shared User/Group/Ride/TripPlan coordination; atomic free-seat allocation | Both live workflows + provider locks; last-seat HTTP race NOT TESTED |
| Start | Driver owner; correct journey/departure window | Near-departure invitation and group journeys PASS |
| Arrive/pickup/drop-off | Driver participant and next mandatory geographic action; valid previous state | Live two-passenger and provider four-passenger interleave PASS |
| No-show/cancel | Eligibility/wait/order rules; release eligible seats; preserve history/ceilings | SQL provider tests PASS; full device/no-show timer NOT TESTED |
| Complete | All passenger bookings terminal; optional driver waypoints do not block | Live complete/repeat200; zero-passenger SQL provider PASS |
| Booking detail | Driver/rider only, consistent request linkage and current seat projection | Both participants200, outsider404, anonymous401; Flutter11 reader tests PASS |

## Optional waypoints

Planning/publication/matching preserve route-shaping driver waypoints. During the active journey the driver uses passenger arrival/pickup/drop-off, eligible no-show and final completion actions. GetNextPassengerStopAsync/EnsureNextPassengerStopAsync restrict mandatory sequencing to passenger actions and use RouteKm then stable StopoverId. A rider may be dropped off before a later rider pickup when geography requires it.

Reliable GPS reuses existing projection/route progress to retire passed optional points while protecting pending passenger actions; unreliable/stale/off-route fixes do not invent a visit. A later confirmed mandatory passenger action truthfully retires preceding optional points. Retirement is distinct from a physical stop visit and does not generate misleading DriverStopCompleted events. Navigation/ETA use remaining eligible points and avoid returning to retired points, including reset/reroute cooldown. Optional points have no added dwell; passenger boarding time remains. Zero-passenger and repeated completion are safe. The manual driver-stop endpoint remains optional compatibility only; active Flutter journey actions do not call it.

All24 currently selected OptionalDriverWaypointTests pass. This is the actual current class count, not a recycled historical29/37 label. The full selected SQL suite is29 tests including five other lock/provider/rollback checks. Deterministic router/GPS/realtime stubs in this provider suite do not prove a physical road drive; the separate live group test uses actual OSRM and synthetic GPS HTTP updates.

## Booking Details integration

New reader: BookingService.getBookingById(bookingId, expectedSessionId). It validates positive SQL int IDs, session before/after success/failure, returned booking/ride IDs, JSON object shape and bookingStatus. Page methods loadBooking/readText/readId/readTime/readMoney/readSeats/preferenceRows/buildDetails render only the actual DTO, discard stale generations and clear background data. DriverBookingsScreen.openBookingDetails and RiderMyTripsScreen.openBookingDetails preserve existing cancel and journey actions and refresh after navigation. The detail page itself does not edit/cancel/reprice.

Nullable amounts/times display Unavailable; empty allocation says no current seats. UTC is rendered as PKT without inventing timestamps. Preference IDs are shown honestly rather than guessed display names. The response lacks cancellation reason/time, ride status, lifecycle action permissions and rating eligibility; none is fabricated. Full device navigation/foreground/account-switch acceptance remains NOT TESTED. Separate AsNoTracking booking reads retain a proportionate unverified read-consistency risk (AUD-14).
