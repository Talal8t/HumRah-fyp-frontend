# HumRah — Cross-module regression matrix

Audit: 6 December 2026 (Asia/Karachi). AUDIT ONLY. Evidence labels: SOURCE = static inspection; BUILD = compilation; TEST = executed automated tests; LIVE = actual HTTP/SQL; DEVICE = physical-device execution. SOURCE does not establish LIVE correctness.

## Interpretation

Rows are the changed producer/module; columns are affected consumers/state views. D = direct workflow/data dependency, I = indirect downstream effect, — = same module. This is a conservative impact-analysis graph, not a claim that every module directly calls every other or that a listed defect exists. Source-specific safeguards and tests below narrow the change scope. Abbreviations follow the numbered module key; the many transitive links show why editing must remain narrow.

| # | Module |
| --- | --- |
| 1 | Ride publication |
| 2 | Ride editing |
| 3 | Rider trip planning |
| 4 | Rider trip editing |
| 5 | Matching |
| 6 | Requests |
| 7 | Invitations |
| 8 | Bookings |
| 9 | Seat allocation |
| 10 | Journey lifecycle |
| 11 | Financial calculations |
| 12 | Groups |
| 13 | Safety |
| 14 | Journey sharing |
| 15 | Notifications |
| 16 | Messaging |
| 17 | Ratings |
| 18 | History |

| Change ↓ / affected → | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Ride publication | — | I |  |  | D | D | D | I | D | I | D | D | I | I | D | I | I | D |
| Ride editing | D | — |  |  | D | D | D | I | D | I | D | D | I | I | I | I | I | D |
| Rider trip planning | I | I | — |  | D | D | D | D | I | I | I | I | I | I | I | I | I | D |
| Rider trip editing | I | I | D | — | D | D | D | D | I | I | D | I | I | I | I | I | I | D |
| Matching | I | I |  |  | — | D | D | D | I | I | D | D | I | I | I | I | I | I |
| Requests | I | I |  |  | I | — | D | D | D | D | D | I | I | I | D | I | I | D |
| Invitations | I | I |  |  | I | D | — | D | D | I | D | I | I | I | D | I | I | D |
| Bookings | I | I |  |  | I | I | I | — | D | D | D | I | D | D | D | D | D | D |
| Seat allocation | I | I |  |  | D | I | I | D | — | D | D | I | I | I | I | I | I | D |
| Journey lifecycle | I | I |  |  | D | I | I | D | D | — | D | I | D | D | D | D | D | D |
| Financial calculations | I | I |  |  | D | D | D | D | I | D | — | I | I | I | I | I | I | D |
| Groups | D | D |  |  | D | D | D | D | I | I | I | — | I | I | D | I | I | D |
| Safety | I | I |  |  | I | I | I | I | I | D | I | I | — | I | D | I | I | D |
| Journey sharing | I | I |  |  | I | I | I | I | I | D | I | I | D | — | I | I | I | D |
| Notifications | I | I |  |  | I | D | D | D | I | D | I | I | D | I | — | D | I | D |
| Messaging | I | I |  |  | I | I | I | D | I | D | I | I | I | I | D | — | I | D |
| Ratings | I | I |  |  | I | I | I | D | I | D | I | I | I | I | I | I | — | D |
| History | I | I |  |  | I | I | I | D | I | D | D | I | I | I | I | I | D | — |

## Proposed change impact and safeguards

| Proposed work | Direct/indirect effects | Existing protection to retain | Required regression proof |
| --- | --- | --- | --- |
| Lecture80 limited editor | Departure/seats/luggage/detour affect matching, quote and group occurrence eligibility; full PUT also rebuilds route/children | Owner, RowVersion, ANY request history, User/Group/Ride locks, template and visibility identity | No duplicate/new ride ID; route/vehicle/preferences/group unchanged; request/edit race; accepted booking/fare immutable |
| Lecture81 trip editor | Coordinates/window/seats/luggage/flexibility/preferences affect both matching directions, consent and request validity | Active/unexpired + ANY request history; shared User/TripPlan locks; fresh route/terms rechecks | No duplicate plan ID; no auto-cancel or consent rewrite; stale-device comparison; invitation/accept races |
| Lecture82 read-only details | Additional reads/navigation/refresh can reveal inconsistent labels or stale state; no business mutation needed | Driver/rider404 ownership; null-aware DTO projection; existing action endpoints | Correct role data; released seats and final fare labels; session clear; MyTrips/MyRides/history agree after refetch |
| Group publication/visibility | Existing personal flow now carries optional GroupRidePlan and real group choice | Null personal plan remainsPublic; active group/template/date validation; filter beforeTake | Normal publication still works; nonmemberGroupOnly denied; GroupFirst release and membership changes; no broken occurrences |
| Safety/sharing | Consumes lifecycle/participant/live location; creates durable events/report/share only | SOS stableUUID/payload, recordkeeping notice, hashed fragment secret, owner-only fresh location | No police/SMS/admin claim; duplicateSOS; one lost report/share not blindly replayed; no other passenger location |
| Financial display/rounding cleanup | Can mislabel or recompute old estimates without changing schema | Existing min(locked,max) protective ceiling; original cost/segment functions | No accepted/final record rewritten; decimal/floor/rounding invariant; driver+passenger totals and cap |
| Session/lifecycle cleanup | May stop subscriptions/timers or expose cached data across accounts | Existing expectedSessionId, generation, foreground and access-loss clearing | Outstanding responseA cannot populate accountB; no setStateafterdispose; all71 existing tests remain passing |
| Schema guard/parity review | May block startup if assumptions differ; must not be bypassed for a UI feature | TestEnvironmentGuard, existing constraint/model feature gates | Wrong identity/catalog denied; intended approvedmain metadata; no automatic migration or changed records |

## Race/outcome matrix

| Race | Expected protected outcome | Evidence level |
| --- | --- | --- |
| Ride edit vs new request/invitation | One coordinated order; existing history blocks edit or new RowVersion rejects stale requester | SOURCE; live not run |
| Trip edit vs request/invitation/accept | One sharedUser/TripPlan order; history/status/route/terms rechecked | SOURCE; live not run |
| Trip edit vs trip edit | Serialized but missing expected-client revision allows stale last-writer risk | SOURCE gap AUD-04; live not run |
| Booking accept vs last seat | Locked ride/seat and fresh available seats; no duplicate allocation | SOURCE; current aggregate duplicate0, not a concurrency test |
| Cancel/no-show vs financial settlement | Existing lifecycle/settlement transaction and ceiling/history rules | SOURCE; checked aggregate states0, not live |
| Group membership vs request/booking | Shared group keys and fresh audience/member checks; accepted retry/history preserved | SOURCE; live not run |
| Share read vs revoke/completion | Ride-scoped current-state recheck;410/404, no stale private location after end | SOURCE; live not run |
| SOS retry vs response loss | Same actorUUID and exact frozen payload returns same logical event | SOURCE + service unit tests, not liveSQL |
| Publication response loss | Uncertain UI blocks repeat and reads MyRides; no automaticPOST replay | SOURCE; no injected live fault |

## Non-regression rules

Never edit completed journey records, replace accepted bookings/agreements, release occupied seats to permit editing, turn a private group ride Public by defaulting fields, reset GroupFirst CreatedAt priority, duplicate scheduled occurrences, bypass authorization, or reprice an old booking from a new quote. Clear stale match lists after edits and require fresh server consent/version; do not route old screens into create endpoints as an edit substitute. Keep independent SafetySecurityScreen/SafetyCentreScreen. Excluded admin/calling/device-session UI remains excluded.
