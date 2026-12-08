# HumRah — Financial and matching verification

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

## Financial conclusion and evidence boundary

No confirmed fare-calculation defect was found in reviewed/executed cases. The algorithm was unchanged. This is not exhaustive geographic/occupancy boundary certification.

Fuel estimate = round(distanceKm / configuredEfficiencyKmPerLitre × configuredFuelPricePerLitre,2,AwayFromZero). Defaults are260PKR/litre and12km/litre; effective backend configuration remains authoritative. Publication persists trusted routed distance and journey cost. No straight-line distance substitution or accepted commitment change was made.

CostAllocationService.Allocate partitions the route at all pickup/drop-off boundaries. Segment occupancy is1 driver plus rider seats actually active on the segment. Passenger share is segmentCost × riderSeats/occupancy. It accumulates decimal precision and rounds rider charges down; the driver covers residual cost/rounding. Eligible detour is distributed by shared seat-kilometres within eligibility limits. Accepted payable ceilings are respected and platform fee is0.

RideFareSettlementService.SettleAsync requires the parent transaction, accepted booking/request/rider linkage, frozen route positions and exact allocated seat count. Finalization rejects unfinished active passengers. It uses min(LockedAmount,MaximumAcceptedAmount). Actual additional/eligible detour is currently0 because reliable actual detour evidence is unavailable: no speculative detour charge is imposed. Cancel/no-show release/exclusion and recalculation preserve locked ceilings. There is no payment gateway or automatic money transfer.

| Executed case | Expected/actual |
| --- | --- |
| Driver alone;10km/1000 base +2km extra | Driver1200; no riders — unit PASS |
| One seat on half10km route /1000 cost | Rider250, driver750 — unit PASS |
| 15km/1500 +1km extra;2-seat and1-seat overlap;500.009 cap | Riders500.00 +408.33; driver691.67; reconciles1600.00 — unit PASS |
| Four reverse-created/interleaved bookings | Real booking/seat/fare services with deterministic geographic fixture — SQL PASS |
| Fresh invitation ride165 | Locked30.60, maximum73.94, final30.60 — LIVE SQL PASS |
| Fresh two-passenger group ride166 | Independent decimal segment formula matched both persisted final amounts and aggregate passenger amount <= cost — LIVE PASS |
| Cancelled/no-show/optional waypoints | Provider commitment, ceiling, seat-release and truthful retirement regressions PASS |

Source: [CostAllocationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostAllocation/CostAllocationService.cs>), [CostEstimationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostEstimation/CostEstimationService.cs>), [CostFinalizationService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/CostFinalizationService.cs>), [RideFareSettlementService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/CostSharing/CostFinalization/RideFareSettlementService.cs>).

## Matching review

Both directions use shared filtering/evaluation: driver/vehicle eligibility, current status, expiry, self-exclusion, free seats, luggage and preference agreement. GeoJSON longitude-first projections reject reversed pickup/drop-off. Explicit rider flexibility0 is preserved and both endpoints respect the server cap. Overlap/driver retention compare trusted stored geometry with bounded local OSRM proposals; proposed routes cannot shorten original commitments. Pickup windows and existing booked windows are checked on proposed legs.

RideRequestService and BookingService perform fresh evaluation with shared resource locks, RowVersion and consent before persisting request/estimate or atomic booking/seats/locked fare. DelayedPublicRouteTests prevents route reuse for changed ordered inputs.

Fresh real OSRM checks exercised both matching directions, zero-flexibility off-route exclusion,500m inclusion, detour-above10km rejection, both request directions and group inclusion/nonmember rejection. Unit/provider tests cover projections, strict/locked preferences, alternative baseline corridors and sequence/fare preservation. Exhaustive luggage/time/seat boundaries, concurrent last-seat HTTP acceptance, delayed OSRM failure and GroupFirst timed public release remain NOT VERIFIED. No redesign is recommended without a reproduced defect.
