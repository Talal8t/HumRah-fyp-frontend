# HUMRAH — Lecture 83-A Implementation

Date: 7 December 2026, Asia/Karachi. FIN-01/FIN-02 only. No 83-B work.

## Problem and root cause

The old owner/status/history checks allowed full updates to an already-published no-request Scheduled ride or an active unrequested rider plan. Hiding Flutter Edit controls did not prevent direct HTTP mutation. The final rule is Cancel & Republish: once persisted/published, these resources are immutable through user editing APIs, regardless of current ownership/state/history. Confirmed booking editing remains absent.

There was no prior83-A branch/checkpoint; the owner clarified that this audited repository is the starting point and explicitly authorized implementation. The baseline DLL build before clarification was not counted as an updated implementation build.

## Files inspected

- [DriverRideController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs>)
- [DriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/DriverRideService.cs>)
- [IDriverRideService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/DriverRide/IDriverRideService.cs>)
- [RiderTripPlanController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs>)
- [RiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/RiderTripPlanService.cs>)
- [IRiderTripPlanService.cs](<D:/fyp_Humrah/fyp_Humrah/Services/RideManagement/RiderTripPlan/IRiderTripPlanService.cs>)

Also inspected reports01/11/12/14/15/17, all references to edit methods/routes, DTO validation, authentication/startup guards, existing regression scripts and current Flutter callers. The abandoned UpdateRideDetails DTO/service/interface/action remain absent.

## Exact files and methods modified

| File | Method/change |
| --- | --- |
| [DriverRideController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/DriverRideController.cs>) | DriverRideController.UpdateRide: synchronous403 result; no editing service invocation |
| [RiderTripPlanController.cs](<D:/fyp_Humrah/fyp_Humrah/Controllers/RiderTripPlanController.cs>) | RiderTripPlanController.UpdateTripPlan: synchronous403 result; no editing service invocation |
| [Batch04-CoreCarpooling.ps1](<D:/fyp_Humrah/tests/Api/Batch04-CoreCarpooling.ps1>) | Owner/foreign plan edit expectations403; verify luggage unchanged |
| [Batch05-ModeAndBooking.ps1](<D:/fyp_Humrah/tests/Api/Batch05-ModeAndBooking.ps1>) | Owner/repeat edit expectations403; verify origin/RowVersion unchanged; mismatching request RowVersion test no longer depends on a successful edit |
| [TripPlanCancellation.ps1](<D:/fyp_Humrah/tests/Api/TripPlanCancellation.ps1>) | Historical-plan edit expectation403 rather than old409 |
| [Lecture83A-CancelRepublish.ps1](<D:/fyp_Humrah/tests/Api/Lecture83A-CancelRepublish.ps1>) | New reproducible isolated API/SQL suite;34-table SHA256 snapshots, state/actor cases, cancellation/new-resource workflows and core regressions |

The two service implementations and interfaces were inspected and retained unchanged. Shared DTOs/helpers, including CancelRideRequestDto beside UpdateRideRequestDto, remain intact.

## Before and after — driver

Before:

```csharp
        [HttpPut("{rideId:int}")]
        public Task<IActionResult> UpdateRide(
            int rideId,
            [FromBody] UpdateRideRequestDto request)
        {
            return ExecuteAsync(async userId =>
            {
                var ride = await _rideService
                    .UpdateRideAsync(
                        userId,
                        rideId,
                        request,
                        request.RowVersion
                    );

                if (ride == null)
                {
                    return NotFound(new
                    {
                        message = "Ride not found."
                    });
                }

                return Ok(ride);
            });
        }
```

After:

```csharp
        [HttpPut("{rideId:int}")]
        public IActionResult UpdateRide(
            int rideId,
            [FromBody] UpdateRideRequestDto request)
        {
            // Published record edit nahi hoga; cancel karke naya record banao.
            // Purana route compatibility ke liye hai; mutation service call nahi karni.
            return StatusCode(403, new
            {
                message = "Published rides cannot be edited. Cancel the ride and publish a new one."
            });
        }
```

## Before and after — rider

Before:

```csharp
        [HttpPut("{tripPlanId:int}")]
        public Task<IActionResult> UpdateTripPlan(
            int tripPlanId,
            [FromBody] CreateTripPlanDto request)
        {
            return ExecuteAsync(async userId =>
            {
                var plan = await _tripPlanService
                    .UpdateTripPlanAsync(
                        userId,
                        tripPlanId,
                        request
                    );

                if (plan == null)
                {
                    return NotFound(new
                    {
                        message = "Trip plan not found."
                    });
                }

                return Ok(plan);
            });
        }
```

After:

```csharp
        [HttpPut("{tripPlanId:int}")]
        public IActionResult UpdateTripPlan(
            int tripPlanId,
            [FromBody] CreateTripPlanDto request)
        {
            // Published record edit nahi hoga; cancel karke naya record banao.
            // Purana route compatibility ke liye hai; mutation service call nahi karni.
            return StatusCode(403, new
            {
                message = "Existing trip plans cannot be edited. Cancel the trip plan and create a new one."
            });
        }
```

## Updated API contracts

PUT /api/driver/rides/{rideId}: authenticated, model-valid requests return403 with exactly {"message":"Published rides cannot be edited. Cancel the ride and publish a new one."}.

PUT /api/rider/trip-plans/{tripPlanId}: authenticated, model-valid requests return403 with exactly {"message":"Existing trip plans cannot be edited. Cancel the trip plan and create a new one."}.

Class-level JWT authorization remains. Unauthenticated requests return401. Existing [ApiController] binding/DataAnnotations validation is preserved: invalid DTOs/malformed byte-array binding can return400 before the action; unsupported media can be rejected by the framework. These failures also perform no business mutation. No global model-validation suppression or permissive untyped body was introduced merely to force every malformed request to403.

PATCH /api/driver/rides/{rideId}/details remains absent404; direct base PATCH is unsupported405 in actual tests. No current exposed controller invokes UpdateRideAsync/UpdateTripPlanAsync, and no alternate user-facing booking editor was found. Create POST operations still create distinct new identities; cancellation retains its eligibility checks.

## Preserved functionality

Publication, plan creation/cancellation, draft review, profile/vehicle/preferences/contact/group/saved-place/route editors, matching, seats, fares, geometry, lifecycle, history, group publication, authentication/authorization, transactions/resource locks and all Flutter source remain unchanged. No schema/migration/dependency/signing change, main API start, main-business mutation, commit, push or reset. TestEnvironmentGuard remains active; intentionally commented detailed schema guards/classes remain unchanged.

## Unreachable legacy implementation and limits

IDriverRideService.UpdateRideAsync / DriverRideService.UpdateRideAsync and IRiderTripPlanService.UpdateTripPlanAsync / RiderTripPlanService.UpdateTripPlanAsync remain callable internally but have no exposed user API caller. They were not deleted to avoid expanding scope or removing shared validation/helper logic. Future code must not reconnect them to an editing API; the permanent regression tests protect the public no-edit contract. This is an intentional compatibility choice, not permission to edit persisted records.

The retained action parameters preserve existing DTO/schema compatibility. New C# uses simple StatusCode403 and meaningful Roman Urdu comments. No new services, tables, middleware or architecture was introduced. Actual test acceptance and remaining platform/device limits are recorded separately in report19. FIN-03 through FIN-06 remain untouched.
