<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0006 probes (event architecture)

Record: `docs/architecture/adr-0006-event-architecture.md`, "Last Verified" (P1 to P9; it says P7 and its
fixtures are to be kept under `adr-probes/adr-0006/`). Run
`godot --headless --path prototypes/adr-probes/adr-0006 --import` once (the fixtures use `class_name`), then
`timeout 60 godot --headless --path prototypes/adr-probes/adr-0006 -s <file>`.

| File | What it asks | Command (after `--path`) | Result the record cites |
|---|---|---|---|
| `p1_signals.gd` | Listener order, mutation during emission, abstract base signals, typed args, freed listeners, double connect | `-s p1_signals.gd` | "8 listeners connected in a scrambled order ran in that order"; mismatched handler "`connect` returns 0 ... at emit the engine prints `ERROR: Error calling from signal`" |
| `p1b_depth.gd` | Where re-entrant emission fails (one argument: the depth limit) | `-s p1b_depth.gd -- 1100 emit` | "From 1,024 ... `ERROR: Stack underflow! (Engine Bug)` ... runs on" |
| `p2_errors_cost.gd` | Does a failing handler stop later ones; cost of emit against a direct call | `-s p2_errors_cost.gd` | "0 listeners 0.13 us, 1: 0.31 us, 4: 0.75 us, 16: 2.6 us" |
| `p3_deferred.gd` | When `CONNECT_DEFERRED` and `call_deferred` run | `--fixed-fps 60 -s p3_deferred.gd` | "Both ran after that `_process` returned, before the next physics tick" |
| `p4_deferrer.gd`, `deferrer.gd` | The Decision 8 `Deferrer` prototype against its rules | `-s p4_deferrer.gd` | "Rules 2, 4, 5, 6, 7, 8 as stated pass" |
| `p5_connect_default.gd` | Does `CONNECT_DEFAULT` exist | `-s p5_connect_default.gd` | "Parse error: not declared" (a parse error is the expected output) |
| `p6_teardown.gd` | Disconnecting everything with `get_incoming_connections()` | `-s p6_teardown.gd` | "gives three (`signal`, `callable`, `flags`); disconnecting each leaves none" |
| `p7_wire_check.gd` + `fx/` | Decision 10's static wire check against a fixture | `-s p7_wire_check.gd` | "5 found, 5 planted" |
| `p8_misc.gd`, `hero_hands_view.gd` | A bound lambda's method name; Decision 11's view base parses | `-s p8_misc.gd` | "`<anonymous lambda>`: refused by `defer`" |
| `p9_enum_reflect.gd` | Reflection of enum-typed signal arguments and handlers | `-s p9_enum_reflect.gd` | "`TYPE_INT` with `class_name` `"FxEnumProbe.Kind"`" |
| `review/refl.gd`, `review/refl2.gd` (+ `rec.gd`, `rec2.gd`) | The technical director's probe: how record-typed signal arguments and inner classes reflect (own `project.godot`; run `--import` there first) | `--path .../adr-0006/review -s refl.gd` | "inner classes reflect as their native base" |

`p1b_depth.gd` takes two user arguments, the depth limit and the mode `emit`. With 1100 it printed 76 `Stack underflow` errors (one per level past 1,024) and ran on, as cited. `p3`'s `--fixed-fps 60` is a guess from the record's wording.

**Run from this copy:** `p1_signals` (order `ebhagcfd` x5, self-disconnect `ABC|BC`, later one still
runs `ABC|AC`, connect-during `AB|ABD`, mismatched handler returns 0 then the engine error),
`p5_connect_default` (parse error), `p6_teardown` (3 then 0), `p7_wire_check` (5 problems, same five
messages as the record), `p1b_depth`, `p9_enum_reflect`, `review/refl.gd` (a record argument reflects as
`RefCounted`) and `review/refl2.gd` (as `TdRec2` once imported). All matched. P2 to P4 and P8 not run.

## Not kept

`doctool/` (the engine class reference), `.godot/`, `*.uid`.

## Paths to fix before re-running

None.
