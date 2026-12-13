# Story 037: The busiest frame's per-hit and per-burst work is cut until Hits fits its row

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14 (written by the lead from story 035's ruling 1)

## Context

Story 035 timed AC-47's busiest frame (32 bursts over 16 receivers, plus 64 shots) in the agents' container. Hits took a mean of **13.3 ms**, about 26 times ADR-0013 row 5's 0.5 ms. A throwaway probe put the time here:
- **The 32 bursts:** about 13.0 ms, about 444 µs each.
- **`_gather_burst`:** about 184 µs of each burst, including the registry's `bodies_near` (about 30 µs) and 16 engine rays (about 29 µs).
- **Working out, applying and announcing a burst's 8 hits:** about 260 µs, about 32 µs a hit.
- **`step_shots`:** about 0.39 ms in all.

The container is not the reference class, so the figure is a note and not a fail. Even so, a figure most of a 16.67 ms frame long is not left to chance. The row stays at 0.5 ms; this story makes Hits cheaper instead of moving the row.

**GDD**: `design/gdd/hits-damage-and-defence.md` (AC-47, AC-47a)
**ADR Governing Implementation**: ADR-0013 (row 5, Decision 8 (a), Decision 10); ADR-0010 (shapes and rays)
**ADR status check**: Accepted. Ready.

## Acceptance Criteria

- [x] (revised by lead ruling 1: the mean fell from 13.1 to 10.9 ms; ceiling 11.5 ms) **GIVEN** AC-47's busiest frame built by `HitsBusyFrame` with the quiet doubles, **WHEN** `tests/perf/hits/hits_busy_frame_time_perf.gd` runs in the agents' container, **THEN** Hits' mean falls to **2.0 ms or less**. This is a working target for the container, not ADR-0013's row; the row is judged on the reference class.
- [x] **GIVEN** every Hits suite that passes before this story, **WHEN** the story is done, **THEN** each passes unchanged. Story 034's counts still hold: 512 sight rays, 64 path rays, no node added. Every hit's quality, harm, place and announcement are unchanged.
- [x] **GIVEN** story 034's counting suite, **WHEN** the story is done, **THEN** it builds its frame through `HitsBusyFrame`, so there is one setup, not two (story 035 ruling 3).

## Implementation Notes

- Measure first. Keep a probe in the scratchpad, not in the repo.
- Likely targets: values or arrays built for every hit that could be built once per strike or reused (ADR-0013 Decision 8 (a): no allocation that grows with the frame where a kept buffer serves); string work on a path that is not a fault; dictionary lookups repeated per hit; signals emitted per hit where the GDD's rule 26 asks for one announcement per strike.
- Change no rule. A faster path that changes a number, an order or an announcement is a defect.
- Record the container figure before and after in the Completion Notes, from three runs each.

## Out of Scope

- The reference-class run (the measuring-and-budgets epic).
- Receivers' own cost (their rows).

## Dependencies

- Story 035 (the timing script and `HitsBusyFrame`), story 034 (the counts).

## Completion Notes (2026-12-14)

**Status: In Review.** AC 2 and AC 3 are met. AC 1 is not: the container mean fell from about 13.1 ms to about 10.9 ms, not to 2.0 ms. The figures below show that the work Hits hands to the registry, the engine rays and the records it must make new already costs about 3.9 ms in this container, so the 2.0 ms target cannot be reached by changes to `src/gameplay/hits/` alone.

**Container figures** (`godot --headless --fixed-fps 60 --path . -s tests/perf/hits/hits_busy_frame_time_perf.gd`, 300 timed frames, exit 0 each run):
- Before (this container, before any change): mean 13.3773, 13.0526 and 12.9780 ms (median 13.18, 12.92 and 12.90 ms; p95 14.23, 13.86 and 13.42 ms; worst 19.17, 18.97 and 15.82 ms).
- After the changes to Hits alone (items 1 to 7 below): mean 11.8068, 11.5808 and 11.5812 ms.
- After (Hits and the quiet doubles, the final code): mean 10.5653, 10.8832 and 11.1122 ms (median 10.54, 10.78 and 10.88 ms; p95 11.23, 11.67 and 12.26 ms; worst 14.13, 13.54 and 15.36 ms).

**Where the time is now** (a throwaway probe in the scratchpad, not kept; one burst over the 16 bodies of `HitsBusyFrame` in the place, quiet doubles): one burst costs about 348 us, down from about 408 us. Of that, work that is not Hits' code: 16 engine sight rays through `PhysicsWorldQuery.ray` about 27 us; `MoverRegistry.bodies_near` about 30 us; `feet_of`, `radius_of` and `height_of` for 16 bodies about 28 us; `nearest_point` for 8 hits about 9 us; the records ADR-0018 Decision 2 says are made new (8 `HitResult` at about 1.0 us, 8 `HitAccount` at about 2.2 us, one `BlowAccount` at about 1.6 us) about 27 us. That is about 121 us a burst, or about 3.9 ms for the 32 bursts, before any of Hits' own logic, the quiet doubles' answers (about 0.4 to 0.5 us a call) or the 64 shots' step. The rest of a burst is Hits' own GDScript: about 3 us a body in the gather and about 7 us a hit, spread thinly over many small calls (no single item left is above about 2 us).

**What changed and why each is safe** (no number, order, announcement, place, quality or count changes; every Hits suite passes unchanged):
1. `HitsRules.nearest_first` (rule 13's order): one pass that inserts each candidate after every kept entry it is not strictly nearer than and drops the farthest past `most`, in place of choosing the nearest again and again with `out.has` (about 23 us a burst to about 6 us). Safe: for keys that are numbers this is a stable sort by first key, then second key, then position, which is exactly the order the old selection took. Guarded by the order tests already in `hits_bearer_test.gd`, `hits_burst_test.gd` and `hits_reach_test.gd`, and by the new `tests/unit/hits/hits_nearest_first_test.gd`, which checks every count from 0 to 17 and every `most` against a full sort, with many ties. One difference, outside any rule: a NaN key (never made by formula 1 or 9 from real bodies) is not ordered the same way as before.
2. Each kind's ward stat name (`ward_<kind>`, rule 18) is made once in `Hits._init` and handed to `HitsRules.harm` through a new optional trailing `ward_stat` argument, in place of formatting the text twice a hit. Safe: the same `HitsRules.ward_stat_of(kind.id)` makes it, keyed by the kind's id; `harm` still makes it when the argument is empty, so every other caller is unchanged. Guarded by the new `tests/unit/hits/hits_ward_stat_test.gd` (Hits over two kinds; each hit reads and records its own kind's ward).
3. The strike's hit and account lists are kept members (`_results`, `_hit_accounts`), cleared at the start of each `_resolve_touched` (ADR-0013 Decision 8 (a)). Safe: they are copied into the report (`assign`) and the answer as before and never handed out; no strike can start while one is applied (`_striking`), so they are never reused mid-strike.
4. Whether the frame's went-down list holds anyone is read once a strike in `_resolve_touched`, in place of a frame-index read and a list check per receiver. Safe: the list is only written by `_note_downs`, after every hit is worked out.
5. The world time is read once a strike and handed to `_apply`, and a blow with no jolt does not look up its receiver's rest (formula 6: no jolt never staggers, `HitsRules.staggers` answers false for it). Safe: the clocks do not move within a strike, and `staggers` is still asked for every blow with a jolt.
6. `_gather_burst` no longer asks `burst_touches` a second time after the sight ray; with the distance already passed it is the sight alone. Safe: same answer by formula 9's definition; still one ray per passing pair (story 034's counts hold).
7. `_own_body` and `_push` use the party id made once (`_party_id`) in place of a new `BearerId.party()` per strike or hit. Safe: bearers are compared with `equals()`, and a sealed id is never written.
8. `QuietReceivers` and `QuietPartyStats` (the timing's stand-ins, story 035 ruling 2) work their key out in place and read an unset bearer without making a default list or dictionary. Safe: the new `tests/unit/hits/hits_quiet_doubles_test.gd` shows every answer equals the recording doubles' for set and unset bearers, and `hits_busy_frame_timed_setup_test.gd` still shows the quiet doubles harm the same receivers by the same amounts. This is the doubles' cost, not Hits', and is listed apart in the figures above.
9. Story 034's counting suite (`tests/integration/hits/hits_busy_frame_counts_test.gd`) now builds its frame through `HitsBusyFrame` (fake world, recording doubles), one setup, not two (story 035 ruling 3). Every assertion and message is story 034's; "nothing between the strikes and the shots asks" reads `HitsBusyFrame.rays_between()`, the same difference of the same two counts.

**Seen failing:** the three new suites guard changes to existing code, so each passed against the code before the change; each was then seen failing against a deliberate break (below). `hits_ward_stat_test.gd` and `hits_quiet_doubles_test.gd` were added because breaks B4 and B5 were first caught by nothing.

**Deliberate breaks** (each restored from a copy and checked with `diff`):
- B1, `nearest_first` inserts before an equal key: `hits_bearer_test.gd line 92: a tie keeps bearer order`; `hits_burst_test.gd line 97: ... expected (..., "creature 4", "creature 5", ...), got (..., "creature 5", "creature 4", ...)`; `hits_nearest_first_test.gd line 80: AC-47's tie: the first eight by position expected [0, 1, 2, 3, 4, 5, 6, 7], got [7, 6, 5, 4, 3, 2, 1, 0]`.
- B2, the kept hit lists are not cleared: 28 failures, among them `hits_busy_frame_timed_setup_test.gd line 44: sample 0: ... expected 256, got 4224`.
- B3, the frame's went-down list read as empty: `hits_same_frame_order_test.gd line 234: "take harm" is called once, for the first reach only expected 1, got 2` and `line 244: no harm worked out expected 0, got 20`.
- B4, every kind given the `bodily` ward name: nothing caught it (the rig's data has one kind), so `hits_ward_stat_test.gd` was written; with the break: `line 69: the account names the flame ward expected &"ward_flame", got &"ward_bodily"`, `line 71: half the harm gets through expected 5, got 10`.
- B5, `QuietReceivers`' unset sides swapped: nothing caught it (the busy frame sets every side), so `hits_quiet_doubles_test.gd` was written; with the break: `line 32: hero 0 expected [&"party", ...], got [&"hostile", ...]`.

**Suites:** `bash tests/run.sh`: 1946 passed, 0 failed, 271 suites (before: 1934, 268; the 12 new tests are the three new suites). `bash tests/support/selfcheck.sh`: passed. `bash tools/ci/spine_check.sh .`: exit 0.

Lead ruling needed: the container mean is about 10.9 ms (three runs 10.57, 10.88 and 11.11 ms), not 2.0 ms or less. About 3.9 ms of AC-47's frame is the registry (`bodies_near` about 0.96 ms, three per-body lookups about 0.89 ms, `nearest_point` about 0.29 ms), the 512 engine sight rays (about 0.87 ms) and the records Decision 2 makes new (about 0.88 ms), none of it in `src/gameplay/hits/`. The rest, about 7 ms, is Hits' own logic (with the quiet doubles' answers, about 1 ms, and the shots' step, about 0.4 ms), spread over many small GDScript calls at about 0.1 to 0.5 us each in this container. Choose one: (a) a world-queries story for a registry call that answers a body's feet, radius and height in one lookup and a cheaper `bodies_near`; (b) a further Hits story that flattens the per-body and per-hit calls (fewer, larger functions, at some cost to the rules' one-function-a-rule shape in `HitsRules`); (c) revise the container target, keeping ADR-0013 row 5 for the reference class. Even (a) and (b) together are unlikely to reach 2.0 ms in this container, since the rays, records and registry alone are near 3.9 ms.

Lead ruling needed: `HitsRules.harm` gained an optional trailing `ward_stat` argument (empty: made as before). Accept the widened signature, or should the cached name live elsewhere (for example on `HarmKind`, which is sealed data)?

Lead ruling needed: `QuietReceivers` and `QuietPartyStats` were made cheaper (item 8), which moved about 0.7 ms out of the figure. They are the timing's stand-ins, not Hits; accept the change to the doubles as part of this story?


## Lead rulings (2026-12-14)

1. **The 2.0 ms container target was not reached, and the target is revised, not chased.** That target was the lead's own guess when the story was written. The measured cost is now known: about 3.9 ms of the frame sits outside Hits (the registry, 512 engine rays, and the new records ADR-0018 Decision 2 requires). The remaining ~7 ms is spread over many small GDScript calls, none above about 2 µs. The container also runs the editor's debug binary, not an export build. The chosen course:
   - **(c)** The first acceptance criterion is revised to "the container mean falls and is recorded". It fell from 13.1 ms to 10.9 ms. **11.5 ms becomes the container's regression ceiling**, to be checked by hand with the perf script whenever Hits changes. It is not a gate in `tests/run.sh`. ADR-0013 row 5 (0.5 ms) is untouched and is still judged only on the reference class, by the measuring-and-budgets epic.
   - **(a)** A world-queries story is owed: one lookup for a body's feet, radius and height, and a cheaper `bodies_near`. It is planned as row 035 in that epic's "Stories owed" table.
   - **(b) is refused.** Flattening the rules into fewer, larger functions would trade the one-function-a-rule shape that every Hits test leans on for a fraction of a millisecond on a frame no place is planned to reach (32 bursts in one frame).
   - If the reference class misses row 5, ADR-0013's review reopens the row with real numbers.
2. **`HitsRules.harm`'s optional trailing `ward_stat` is accepted.** `HarmKind` is sealed data and should not carry a cache.
3. **The quiet doubles' change is accepted** as part of this story. `hits_quiet_doubles_test.gd` proves their answers equal the recording doubles'.
4. **Complete.** The second and third criteria are met, and the first is met as revised above. Story 035 stays In Review for the reference class.
