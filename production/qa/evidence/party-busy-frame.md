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
| Figure (performance pass, 2026-12-14) | mean 1.557 ms over five runs on this machine (means 1.516, 1.541, 1.545, 1.585, 1.617 ms; medians 1.510 to 1.579 ms) |
| Figure (story 023 closed, second pass) | mean 2.209 ms, median 2.205 ms, worst 2.281 ms (five runs on this machine: means 2.073, 2.245, 2.085, 2.209, 2.228 ms) |
| Figure (story 023, first pass) | mean 2.475 ms, median 2.449 ms, worst 2.728 ms |
| Against 0.5 ms | OVER (advisory): about 3.1 times the proposal |
| Before story 023 (same harness on the old code) | mean 5.986 ms, median 5.975 ms, worst 6.157 ms (263 finals worked out per frame, not 36) |

Line printed by `tests/integration/party/party_busy_frame_test.gd` (performance pass, first of the five runs):

```
PERF party_busy_frame: frames 40, mean 1.516 ms, median 1.510 ms, worst 1.590 ms; mean against 0.5 ms: OVER (advisory); machine: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores (container); ADVISORY: awaiting the reference machine
```

Story 023 closed (second pass), for comparison:

```
PERF party_busy_frame: frames 40, mean 2.209 ms, median 2.205 ms, worst 2.281 ms; mean against 0.5 ms: OVER (advisory); machine: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores (container); ADVISORY: awaiting the reference machine
```

First pass, for comparison:

```
PERF party_busy_frame: frames 40, mean 2.475 ms, median 2.449 ms, worst 2.728 ms; mean against 0.5 ms: OVER (advisory); machine: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores (container); ADVISORY: awaiting the reference machine
```

Taken in the second pass (lead ruling 3): `ModifierBook.replace_entries` now updates the bearer's index in one walk, making a key string only for a changed entry (one per call here, not 40), and `PartyRules.mark_counted` makes no dictionary when no entry has a stack key.

Where the remaining time likely goes (not profiled yet): per `apply`, `PartyRules.check_list` copies the bearer's entry list into the scratch and scans it (`held_index`), `mark_counted` still walks every entry of the bearer, the stale-mark closure and `_settle` run per call, and the `stat_changed` emit. The recompute itself is one final per call. The remaining gap to 0.5 ms goes to the performance analyst with ADR-0013 Decision 4 row 3 (ruling 3).

## Performance pass (2026-12-14, performance analyst; ADR-0013 Decision 4 row 3, ruling 6)

Same machine (agents' cloud container: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores; shared with other builders' runs, so single runs vary by about 0.1 ms), same harness, same engine.

### How it was measured

A throwaway script outside the repo (never committed; nothing was added to `src/`) built `PartyBusyFrame`, ran 5 warm-up frames, then 40 timed frames of the 36 `apply` calls, replaying `apply`'s steps in order on the real module and reading `Time.get_ticks_usec` around each step. The replay's own clock reads add about 0.3 ms a frame, so the column totals sit above the `FrameTimer` figure; the ranking is what the table is for. H is the 4 hero calls (40 modifiers each), C the 32 creature calls (8 each).

### Per-function cost, microseconds per frame (36 calls), before and after

| Rank (before) | Step of `apply` | Before H + C | After H + C | Change |
|---|---|---|---|---|
| 1 | `_settle` (told stats collected, worked out, pools cut, burst) | 166 + 704 = 870 | 109 + 463 = 573 | -34% |
|   | of which `_final_steps` working out the 36 told finals | 426 | (inside the 573) | |
|   | of which the burst's tier loop and emit | 130 | (inside) | |
|   | of which collecting the told marks | 107 | (inside) | |
| 2 | `PartyRules.check_list` (scratch copy, judgement, the one new entry) | 86 + 632 = 718 | 54 + 373 = 427 | -40% |
|   | of which `make_change` (`held_index`, `copy_entry`, the count Callable) | 174 | (inside) | |
|   | of which `check_change` | 118 | (inside) | |
|   | of which `_bearer_refusal` (`has_bearer`, a key string) | 72 | removed (key made once) | |
|   | of which `_named_in` | 36 | removed (read only when the stat is not on the bearer) | |
| 3 | `ModifierBook.replace_entries` (index walk, one key string) | 66 + 240 = 306 | 8 + 40 = 48 | -84% |
| 4 | `_touch_change`, readying pass | 21 + 198 = 219 | 17 + 138 = 156 | -29% |
| 5 | `_touch_change`, marking pass | 14 + 148 = 163 | 13 + 101 = 113 | -30% |
| 6 | the named and told bearers (`_own_id`, `_holds`, sort) | 15 + 146 = 161 | 12 + 96 = 108 | -33% |
| 7 | `mark_counted` after the swap | 30 + 104 = 134 | 19 + 47 = 66 | -51% |
| 8 | `_take_bands` | 28 + 16 = 45 | 22 + 16 = 37 | -16% |
| 9 | the scratch's key for the swap | 4 + 30 = 34 | 4 + 29 = 33 | 0 |
| | Replay total (with clock reads) | 2792 | 1724 | -38% |
| | Same run, plain `apply` calls, no clock reads | 2180 | 1461 | -33% |

Unit costs on this machine (20,000-call loops): a GDScript call 0.15 to 0.3 us; `ModifierBook.key_of` 0.56 us (a format string); a book lookup by bearer (`entries_of`, `finals_of`, `has_bearer`) 0.8 to 0.9 us; `copy_entry` 1.8 us; `counted_total` 1.3 us over 8 entries, 5.5 us over 40; `_work_out_steps` 6.0 us for a creature stat, 11.5 us for a hero stat; `mark_counted` 0.9 us over 8, 3.8 us over 40; one `stat_changed` emit to the harness 0.36 us.

### Changes taken (behaviour unchanged; `src/party/` only)

1. `ModifierBook`: the entry index is no longer kept up to date on every swap. `replace_entries` (and the new `replace_at(key, entries)`) drops the bearer's index; `find_entry`, `add_entry`, `remove_entry` and `remove_source` remake it from the list when they next read it (`_index_at`). Heroes and party's own calls never read it, so a swap makes no key string and walks no list. New key accessors for a caller that has the key already: `has_key`, `entries_at`, `finals_at`.
2. `PartyRules.check_list`: the bearer's key is made once per change (the old `_bearer_refusal` made it twice more through `has_bearer` and `entries_of`; it is removed, its order of refusals kept inline); a bearer the scratch already holds is not looked up in the book again (the book is not written during the judgement); `_named_in` is run only when the bearer's kind has no such stat, the one case `check_change` reads it. `counted_total` tests the stat name first (same result, fewer reads).
3. `HeroesAndParty.apply`: each change's own id is found once (`_owns`) and handed to both `_touch_change` passes; the named bearers are sorted only when there are two or more; the swap uses one key and `mark_counted` runs on the list just swapped in (the `_mark_counted` wrapper that looked it up again is removed).
4. `_final_steps` takes the stat's index and the bearer's finals when the caller has them (`_ready_closure`, `_settle`, `_attribute_final`), so they are not looked up again. `_limit_of`, `_attribute_final` and a `per_edge` base find their stat by the kept catalogue index (`_index_of`, `_defs_by_kind`) in place of `catalogue_entry`.
5. `_settle` walks the told stats with `BearerFinals.next_told` (one native search of the marks) and works each bearer's out right after collecting that bearer's values before (a bearer's finals read only its own stats); each told stat's tier is kept in `_t_tier`, so the burst's tier loop reads no record.
6. `_creature_ids` is keyed by creature number, not a key string.

AC-27's counts hold: 36 finals worked out, 36 `stat_changed`, 36 `ModifierEntry` made, no object left (`party_busy_frame_test.gd`, 10 passed). The recompute's functions still make no Array (the source search passes).

### Is 0.5 ms reachable in GDScript on this machine? No.

After this pass a call costs about 43 us (creature) to 70 us (hero). 0.5 ms for 36 calls is 14 us a call. The work rule 16 and R91 require per call (a scratch dictionary and list copy, the judgement, one new entry, the swap, rule 15's pass over the bearer's entries, one formula 1 over its entries, one announcement) is already about 15 to 20 us in the unit costs above before any lookup or call overhead, so GDScript's floor for this frame on this machine is roughly 0.7 to 0.9 ms even with every remaining lookup removed. Handing the 36 changes in as one list does not close it either: measured at 1.33 ms against 1.48 ms for 36 calls in the same run (the cost is per change, not per call).

What 0.5 ms would take, in the order this analyst would try it:
1. Measure on the reference machine first (ADR-0013 names none yet). This container's Xeon at 2.30 GHz is slow single-threaded; a desktop core at 4.5 to 5 GHz is commonly about twice as fast on GDScript, which would put this frame near 0.75 ms. That is still over.
2. Remaining GDScript reductions, each small (about 2 to 4% each, together perhaps to about 1.3 ms here): one pass for the flat and percent totals in `_work_out_steps`; passing the `held_index` that `check_change` found to `make_change`; an integer bearer key in `ModifierBook` in place of the format string (needs care: `key_of` is public and keys `check_list`'s scratch in tests).
3. The modifier store and formula 1 as a GDExtension (C++): the store, `check_list`, `mark_counted` and the recompute are tight loops over small records, the case where native code is 10 to 50 times faster. This is the only route this analyst expects to reach 0.5 ms; it is an architecture decision (ADR-0018) for the technical director, not a tuning change.

Recommendation on the proposal: keep row 3 advisory and unchanged until the reference machine is named and this harness is run on it. If it is still over there, the technical director chooses between raising row 3 to about 1.0 ms for this worst case (36 bearers changed in one frame is AC-27's stress case, not a typical frame) and funding the native store. This file does not change the ADR.


## Story 024 (2026-12-14): the analyst's three GDScript steps; the frame is named worst frame (h)

**Verdict**: ADVISORY, against ADR-0013 amendment 2026-12-14 (b), named worst frame (h): 2.0 ms at the reference class. The container's mean x 1.5 (the amendment's container-to-class factor) is compared with it. Row 3's 0.5 ms stays the scene mean and is not this frame's line.

| Field | Value |
|---|---|
| Machine | Agents' cloud container: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores (`OS.get_processor_name()`), shared with other builders' runs (load average 1.2 to 1.9 during these runs). This is not the reference machine. |
| Engine, clock, frame, samples | As above: Godot 4.7.2 headless, `--fixed-fps 60`; `FrameTimer`; `PartyBusyFrame`; 5 warm-up frames, 40 timed |
| Figure (story 024 closed) | **mean 1.309 ms** over five runs (means 1.285, 1.300, 1.275, 1.269, 1.416 ms; medians 1.268 to 1.411 ms) |
| Mean x 1.5 | 1.963 ms |
| Against (h) 2.0 ms | UNDER (advisory), by about 0.04 ms. One run of the five (1.416 ms, 2.124 ms at x 1.5) was over on its own. |
| Against the analyst's worked figure | About 1.3 ms container, 1.95 ms at x 1.5: met (1.309 ms, 1.963 ms) |

Line printed by `tests/integration/party/party_busy_frame_test.gd` (first of the five runs):

```
PERF party_busy_frame: frames 40, mean 1.285 ms, median 1.281 ms, worst 1.382 ms; mean x 1.5 = 1.928 ms against named worst frame (h) 2.0 ms: UNDER (advisory); machine: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores (container); ADVISORY: awaiting the reference machine
```

### Step by step (five runs each, same machine, same day)

| After | Means of the five runs (ms) | Mean (ms) | Change from the line above |
|---|---|---|---|
| Nothing yet (the performance pass's code, re-run today) | 1.485, 1.565, 1.512, 1.549, 1.493 | 1.521 | |
| Step 1: one pass for the flat and percent totals in `_work_out_steps` | 1.434, 1.533, 1.520, 1.466, 1.466 | 1.484 | -0.037 (-2%) |
| Step 2: the held index found once, handed to `check_change` and `make_change` | 1.453, 1.513, 1.489, 1.585, 1.684; again 1.514, 1.439, 1.508, 2.361, 1.561 | 1.545; 1.677 | not measurable: within the machine's noise (medians of those runs 1.43 to 1.55) |
| Step 3: an integer bearer key in `ModifierBook` | 1.228, 1.290, 1.239, 1.322, 1.293 | 1.274 | about -0.21 from step 1 (-14%) |
| Story closed (step 3's code, the PERF line's new wording) | 1.285, 1.300, 1.275, 1.269, 1.416 | 1.309 | same code as step 3; the ten runs together average 1.292 |

Step 3 bought most of the time: the bearer key is made in every book lookup on the frame's path (`entries_of` in each final worked out, `finals_of`, `has_bearer`, `check_list`'s scratch, the swap), and a format string cost about 0.56 us against an integer's few arithmetic operations. Step 2 saves one search of the scratch list per change (8 entries on a creature, 40 on a hero), smaller than this machine's run-to-run spread; it is taken as the story asks.

### Changes taken (behaviour unchanged; `src/party/` only)

1. `HeroesAndParty._work_out_steps`: the flat and percent totals of formula 1 are taken in one loop over the bearer's entries, each as `PartyRules.counted_total` took it (stat first, then counted; a flat in the stat's steps, a percent whole). `counted_total` stays (its stack-key tests use it).
2. `PartyRules.change_index(held, change)` finds the held entry's index once (`held_index` for an ADD or a REMOVE; -1 for a REMOVE_ALL_OF_SOURCE, which neither reads). `check_list` hands it to `check_change` and `make_change`, which take it as a new last parameter `held_at` (default `FIND_INDEX`, -2: the callee searches itself, so any other caller is unchanged).
3. `ModifierBook.key_of` returns an integer: the bearer's number (a hero's slot, a creature's number, the party's `NO_SLOT`) times `KEY_KINDS` (4) plus its kind. Every book dictionary, `has_key`, `entries_at`, `replace_at`, `finals_at` and `check_list`'s scratch (`Dictionary[int, Array]`) follow it. `key_of` stays public under the same name; the two tests that read the scratch by it are unchanged in their reads (their scratch's type moved to `Dictionary[int, Array]`).

AC-27's counts hold: 36 finals worked out, 36 `stat_changed`, 36 `ModifierEntry` made, no object left; the recompute's functions make no Array (`party_busy_frame_test.gd`, 10 passed). Party suites: 489 passed. Whole suite: 3767 passed.

Not met here, and not judged here: whether (h) holds on the reference class. The margin at x 1.5 is about 0.04 ms, and one run in five was over on its own. That goes to the technical director with ADR-0013 amendment 2026-12-14 (b): the benchmark on the class (Decision 9) decides it. If that shows (h) over 2.0 ms, the native store is reopened.
