# HumRah — Cross-module regression matrix

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

This matrix separates actual reproduced defects from source-level risks and environment limitations. A passing subset does not certify every race or mobile UX path.

| Interaction | Current evidence | Result | Remaining checks |
| --- | --- | --- | --- |
| Group-aware publication → ordinary publication | Fresh ordinary publication201 and group occurrence publication201; accepted endpoint/vehicle/route/cost still consistent | PASS in executed paths | Duplicate ordinary publication and duplicate occurrence race not exhaustively tested |
| Group matching → public matching | Public matching both directions passed; GroupOnly member visible/nonmember hidden/direct404 | PASS subset | GroupFirst timed public release remains NOT VERIFIED |
| Saved routes → driver/rider planning | Saved forms/reuse paths/coordinates and immutable publication boundary source-traced; DTO bounds tests pass | SOURCE + unit subset | Fresh full CRUD/reuse Android flow not run |
| Booking Details → cancellation/journey navigation | Both new detail entry points preserve existing cancel/journey buttons; reader11 tests, full82 and APK builds pass | BUILD/TEST + live endpoint PASS | Actual parent/detail navigation and return on device not tested |
| Safety/account-security navigation | Profile→SafetySecurity and home→SafetyCentre remain distinct; secondary editor shortcut placeholder found | SOURCE; FIN-04 P2 | Manual navigation pending |
| Journey sharing → active journey | Create/read/owning role/terminal410 tested on new ride; Flutter sharing session tests pass | PASS subset | Viewer browser/clipboard/own-location/expiry/revoke happy path pending |
| Notifications → navigation/session | Fresh durable rows/list/count/read-all204 and client resource/unit tests; worker off | PASS durable subset | Actual worker delivery/push/navigation pending |
| GPS/progress → passenger lifecycle | 24 provider waypoint scenarios; live two-passenger synthetic GPS/ETA/lifecycle; four-passenger interleave provider | PASS tested paths | Physical drive/background and all reroute races pending |
| Financial display → settlement | Nullable detail parsing, current/final labels, accepted ceilings, live group independent final formula | PASS tested paths | All historical/null monetary UI cases on device pending |
| Edit backend → publication/cancel | Limited additions absent; ordinary publication still works; full PUTs violate no-edit policy | CONFIRMED FIN-01/FIN-02 | Disable update paths; then targeted publication/cancellation/group/booking regressions |
| Authentication → new screens | ProtectedApiService session-bound success/failure; Flutter session/refresh tests pass; live JWT/outsider restrictions pass | PASS subset | Legacy cached private screen cross-account foreground test pending |
| Concurrency → seats/messages/groups | Resource SQL locks/rollback tests; group invitation duplicate and concurrent private messages passed | PASS subset | Last-seat HTTP race and acceptance/cancel stress not rerun |

## Preservation

No application source/config/algorithm/constraint/authorization/transaction change was made. The existing frontend Booking Details work was already dirty/untracked at baseline and was preserved. Existing committed backend full PUT actions remain enabled; this audit reports them without fixing them. Empty legacy classes, compatibility endpoints and excluded UI are not automatically feature gaps.
