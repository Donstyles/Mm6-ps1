# Heroes and party busy frame: the recorded time (story 023; GDD AC-27, time half; ADR-0013 Decision 4 row 3)

**Verdict**: ADVISORY. ADR-0013's reference machine is not named or benchmarked yet, so this figure is recorded, not judged.

| Field | Value |
|---|---|
| Date | 2026-12-14 |
| Machine | Agents' cloud container: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores (`OS.get_processor_name()`). This is not the reference machine. |
| Engine | Godot 4.7.2.stable.official, headless, `--fixed-fps 60` (`bash tests/run.sh party`) |
| Clock | `FrameTimer` (ADR-0013 Decision 7): the time of the one `w3_conditions` step that holds the 36 `apply` calls |
| Frame | `PartyBusyFrame`: a Live first party, 40 modifiers on each hero, 32 creature bearers with 8 each; one ADD per bearer on a tier-2 stat no other stat reads |
| Samples | 5 warm-up frames not kept, then 40 timed frames |
| Figure (story 023 closed, second pass) | mean 2.209 ms, median 2.205 ms, worst 2.281 ms (five runs on this machine: means 2.073, 2.245, 2.085, 2.209, 2.228 ms) |
| Figure (story 023, first pass) | mean 2.475 ms, median 2.449 ms, worst 2.728 ms |
| Against 0.5 ms | OVER (advisory) |
| Before story 023 (same harness on the old code) | mean 5.986 ms, median 5.975 ms, worst 6.157 ms (263 finals worked out per frame, not 36) |

Line printed by `tests/integration/party/party_busy_frame_test.gd`:

```
PERF party_busy_frame: frames 40, mean 2.209 ms, median 2.205 ms, worst 2.281 ms; mean against 0.5 ms: OVER (advisory); machine: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores (container); ADVISORY: awaiting the reference machine
```

First pass, for comparison:

```
PERF party_busy_frame: frames 40, mean 2.475 ms, median 2.449 ms, worst 2.728 ms; mean against 0.5 ms: OVER (advisory); machine: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores (container); ADVISORY: awaiting the reference machine
```

Taken in the second pass (lead ruling 3): `ModifierBook.replace_entries` now updates the bearer's index in one walk, making a key string only for a changed entry (one per call here, not 40), and `PartyRules.mark_counted` makes no dictionary when no entry has a stack key.

Where the remaining time likely goes (not profiled yet): per `apply`, `PartyRules.check_list` copies the bearer's entry list into the scratch and scans it (`held_index`), `mark_counted` still walks every entry of the bearer, the stale-mark closure and `_settle` run per call, and the `stat_changed` emit. The recompute itself is one final per call. The remaining gap to 0.5 ms goes to the performance analyst with ADR-0013 Decision 4 row 3 (ruling 3).
