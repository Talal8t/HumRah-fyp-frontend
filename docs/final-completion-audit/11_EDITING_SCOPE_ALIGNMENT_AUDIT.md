# HumRah — Editing scope alignment audit

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

## Final owner policy

Create/review/publish/manage, then permitted cancel and a separate new publication. Persisted rider plans and confirmed bookings are not editable. Saved place/route editing and unpublished review draft changes remain allowed. No accepted fare/seat/pickup/drop-off may be changed by an editor.

## Current paths

| Path/addition | Current source/runtime | Decision |
| --- | --- | --- |
| UpdateRideDetailsDto / UpdateRideDetailsAsync / interface / controller | Absent from current source; backend clean at audit baseline. Earlier interrupted snapshot had them, but it is not the current audit target. | No limited implementation to remove now |
| PATCH /api/driver/rides/{rideId}/details | Authenticated request for synthetic ride returned404 | Disabled/absent; no frontend caller |
| PUT /api/driver/rides/{rideId} | DriverRideController.UpdateRide → IDriverRideService.UpdateRideAsync → DriverRideService.UpdateRideAsync remains active | FIN-01: pending scope alignment |
| PUT /api/rider/trip-plans/{tripPlanId} | RiderTripPlanController.UpdateTripPlan → IRiderTripPlanService.UpdateTripPlanAsync → RiderTripPlanService.UpdateTripPlanAsync remains active | FIN-02: pending scope alignment |
| Confirmed booking direct edit | No confirmed-booking edit action found; conditional cancellation remains | Excluded edit feature not requested |
| Flutter update calls/UI | No full ride/trip update wrapper/editor found; Booking Details is read-only | Hiding a button does not disable backend PUT |

## Live reproduction and persistence

Owner PUT on a fresh no-request scheduled ride165 returned200 and changed luggage from1 to2. Later lifecycle completion retained luggage2 (read-back SQL). Owner PUT on active unrequested trip282 returned200 and persisted luggageBags1. The two scope assertions deliberately expected a disabled response; both failed against the current final requirement. Tests used only new isolated fixtures. Existing service guards still restrict ownership, status/history and booking eligibility; no accepted/allocated booking edit bypass was demonstrated.

## Minimum safe follow-up — not applied

1. Remove the driver PUT controller action, interface method and now-unused implementation/UpdateRideRequestDto only after checking all references; alternatively retain a compatibility action that consistently returns an explicit disabled response before route work or mutation. Keep PublishRideRequestDto, CancelRideRequestDto and all shared validators/helpers. CancelRideRequestDto is in the same source file as UpdateRideRequestDto and must not be deleted with the entire file.
2. Disable/remove rider PUT action/interface/update method. Keep CreateTripPlanDto for creation, validation and cancellation logic. No migration, RowVersion column or new revision algorithm is required.
3. Keep full cancellation locks/transactions/history checks, accepted prices, seats, route commitments, group publication and saved-route/template reuse unchanged. No editing frontend is required.
4. Convert legacy update-success acceptance tests to final no-mutation expectations only in a later authorized correction task. Test owner/outsider requests, every state/history condition, unchanged parent/child fields, publication/cancel/new-plan flows, groups, matching and acceptance. Never weaken history guards to make a test pass.

AUD-03/AUD-04 remain PENDING scope alignment; they are not NOT APPLICABLE while the full PUT paths remain enabled. Their older route-reconstruction/stale-edit design proposals are superseded by cancel/republish. No removal or code fix was implemented during this audit.

Sources: [DriverRideController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs>), [IDriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs>), [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>), [UpdateRideRequestDto.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/UpdateRideRequestDto.cs>), [RiderTripPlanController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs>), [IRiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs>), [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>).
