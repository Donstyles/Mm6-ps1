# Story 024: The busy frame inside named worst frame (h): the analyst's three GDScript steps taken, behaviour unchanged, and the harness's `BUDGET_MS` naming (h), not row 3

> **Epic**: Heroes and party
> **Status**: Done
> **Layer**: Core (`src/party/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer from the technical director's rulings; closed by the builder)

## Context

Follow-up to story 023, funded by ADR-0013 amendment 2026-12-14 (b), row 3. AC-27's frame (one modifier changed on each of 36 bearers in one frame) measured 1.557 ms mean on the agents' cloud container after the performance pass (`production/qa/evidence/party-busy-frame.md`, "Performance pass"); 2.209 ms before it and 5.986 ms before story 023. The analyst puts GDScript's floor for that frame on this machine at about 0.7 to 0.9 ms, so no GDScript change reaches row 3's 0.5 ms.

The technical director ruled:
- Row 3 stays **0.5 ms as a mean over a scene** (Decision 4). A typical frame changes a handful of bearers, not 36.
- AC-27's frame is **named worst frame (h)**: all 36 bearers changed in one frame, allowed up to 4 times row 3, **2.0 ms at the class**. Container 1.557 ms is 2.34 ms at x 1.5, over (h) by about 0.34 ms.
- The analyst's three remaining GDScript steps are worked out at about 1.3 ms container, 1.95 ms at x 1.5, inside (h). This story takes them: (1) one pass for the flat and percent totals in `_work_out_steps`; (2) the `held_index` that `check_change` found handed to `make_change`; (3) an integer bearer key in `ModifierBook` in place of the format string.
- Native code is not funded now. A GDExtension modifier store is reopened, as a new record, only if the benchmark on the class (ADR-0013 Decision 9) shows (h) over 2.0 ms after this story, or row 3's mean over 0.5 ms in S2.
- The GDD owner is told (Decision 3): AC-27's time half compares the frame with (h)'s 2.0 ms; the harness's `BUDGET_MS` names (h), not row 3.

**GDD**: `design/gdd/heroes-and-party.md`, rules 12, 15, 16; AC-27.
**Requirement**: `TR-party-016`, `TR-party-011` (recompute once)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine (Decision 4 row 3; Decision 7 `FrameTimer`; Decision 8, named worst frames; amendment 2026-12-14 (b)); ADR-0018: The play modules' contracts (Key Interfaces stay the contract)
**ADR Decision Summary**: Row 3 is 0.5 ms as a scene mean; AC-27's 36-bearer frame is named worst frame (h), up to 2.0 ms at the class; times stay proposed and advise, counts block; `FrameTimer` is the one machine clock.
**ADR Version**: ADR-0013 amended 2026-12-14 (b); ADR-0018 2026-12-13, amended 2026-12-14
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over the existing records; no new engine API. The harness and `FrameTimer` are built (`tests/harness/party_busy_frame.gd`, `src/core/frame/frame_timer.gd`).

**Control Manifest Rules (Global, Performance Budgets)**:
- Guardrail: Heroes and party: 0.5 ms. (ADR-0013 D4 row 3)
- Required: `FrameTimer` is the one machine clock. (ADR-0013 D7)
- Required: counts block now; times are proposals until the benchmark runs. (ADR-0013 D3)

---

## Acceptance Criteria

- [x] **GIVEN** `_work_out_steps` (`src/party/heroes_and_party.gd`), **WHEN** a final is worked out, **THEN** the flat and percent totals of formula 1 are taken in one pass over the bearer's counted entries, and every existing party test of formula 1 and the combining rule passes unchanged (stories 002, 007).
- [x] **GIVEN** `PartyRules.check_change` finding the held entry's index, **WHEN** `make_change` applies the same change, **THEN** it uses that index and does not call `held_index` again for it; a unit test shows the index handed over is the one `held_index` would have found, for an ADD that replaces, an ADD that is new, a REMOVE and a REMOVE_ALL_OF_SOURCE.
- [x] **GIVEN** `ModifierBook`, **WHEN** a bearer is looked up, **THEN** it is keyed by an integer made from the bearer's kind and number, not the format string of `key_of`; `key_of` stays public (or its callers in tests are moved to the new key in this story, the builder records which), and `check_list`'s scratch keys follow it.
- [x] **GIVEN** the busy frame of story 023 (`PartyBusyFrame`), **WHEN** run after the three steps, **THEN** AC-27's counts still hold and block: exactly 36 finals worked out, at most 36 `stat_changed`, 36 `ModifierEntry` made, `OBJECT_COUNT` unchanged, the recompute's source search finds no Array.
- [x] **GIVEN** `tests/integration/party/party_busy_frame_test.gd`, **THEN** its `BUDGET_MS` is 2.0, citing ADR-0013 amendment 2026-12-14 (b), named worst frame (h), not row 3; the PERF line prints the mean, the mean x 1.5 (the container-to-class factor the amendment uses) and the verdict against (h) as ADVISORY; nothing about time is asserted.
- [x] **GIVEN** five runs of the harness on the container, **THEN** the means are recorded in `production/qa/evidence/party-busy-frame.md` under a new section for this story with the machine named, against the analyst's worked figure (about 1.3 ms container, 1.95 ms at x 1.5) and (h)'s 2.0 ms. ADVISORY: a figure over (h) is recorded and goes to the technical director (it is one of the two conditions that reopen the native store), never failed here.

---

## Implementation Notes

- The three steps are the analyst's list in `production/qa/evidence/party-busy-frame.md` ("Is 0.5 ms reachable in GDScript on this machine? No.", item 2), each about 2 to 4 percent. Take them one at a time and record the mean after each in the evidence file, so the next reader knows which step bought what.
- The integer key: the analyst flagged "needs care: `key_of` is public and keys `check_list`'s scratch in tests". Search the tests for `key_of(` before changing it. Creature bearers already key `_creature_ids` by number (performance pass change 6).
- Behaviour is unchanged: no rule, formula, announcement or order moves. Run `bash tests/run.sh party` after each step, not only at the end.
- Builders run no git command that changes the tree (story 023 ruling 4).

**Note for the GDD owner (game-designer), from ADR-0013 amendment 2026-12-14 (b), Decision 3**: AC-27's time half reads "at most 0.5 ms (3% of a 16.6 ms frame), measured by the engine's profiler". The technical director ruled that AC-27's frame is named worst frame (h): its time half compares the frame with (h)'s **2.0 ms at the class**, measured with `FrameTimer` (ADR-0013 Decision 7, not the engine's profiler), and stays advisory until the benchmark on the class runs. Row 3's 0.5 ms stays the scene mean. The GDD's AC-27 is owed that revision; this story does not edit the GDD.

---

## Out of Scope

- A GDExtension modifier store (not funded; reopened only on the two conditions above, as a new record).
- The reference machine and its benchmark (measuring-and-budgets epic).
- Revising the GDD's AC-27 (the game-designer's; see the note above).

---

## Files

- `src/party/heroes_and_party.gd` (`_work_out_steps`)
- `src/party/party_rules.gd` (`check_change`, `make_change`, `check_list`)
- `src/party/modifier_book.gd` (the bearer key)
- `tests/unit/party/party_apply_test.gd`, `tests/unit/party/` tests of the book and rules as touched
- `tests/integration/party/party_busy_frame_test.gd` (`BUDGET_MS`, the PERF line)
- `production/qa/evidence/party-busy-frame.md` (a new section)

---

## QA Test Cases

QL-STORY-READY: GAPS accepted (QA lens applied by the producer, 2026-12-14): the time half rests on the unbenchmarked class and is recorded, not judged. The counts and the unchanged behaviour are deterministic and block. Edge cases to cover: the handed index for an entry not held (a new ADD, a REMOVE of nothing), a creature bearer and a hero bearer with the same number under the integer key, a bearer dropped and re-added.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/party/party_busy_frame_test.gd` passing (counts) with `BUDGET_MS` naming (h); the party unit suites passing; the five-run figure recorded in `production/qa/evidence/party-busy-frame.md`.
**Status**: [x] Created: `tests/integration/party/party_busy_frame_test.gd` (10 tests, passing; `BUDGET_MS` 2.0 naming (h)), six story 024 tests in `tests/unit/party/party_apply_test.gd` (passing), party suites 489 passed; five-run figure in `production/qa/evidence/party-busy-frame.md`, section "Story 024"

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-023-bounded-work-and-the-half-millisecond.md` (Done)
- Unlocks: None (the native-store question, only if (h) is still over on the class)

---

## Builder notes (2026-12-14)

**Status Done**: every criterion holds. The time is advisory and recorded, not judged.

**What was built** (each step was measured with five runs before the next, and `bash tests/run.sh party` was run after each)
1. `HeroesAndParty._work_out_steps` (`src/party/heroes_and_party.gd`): one loop takes the flat and percent totals over the bearer's entries. Each entry is taken as `PartyRules.counted_total` takes it: stat first, then counted; a flat is `roundi(value x steps_per_unit)`, a percent is `roundi(value)`. `counted_total` stays because the stack-key tests read it. The formula 1 and combining-rule tests (stories 002 and 007) pass unchanged.
2. `PartyRules` (`src/party/party_rules.gd`): the new `change_index(held, change)` is the held entry's index for one change. For an ADD or a REMOVE it is `held_index`, which gives -1 for a new ADD or a REMOVE of nothing. For a REMOVE_ALL_OF_SOURCE it is -1, because neither callee reads an index for it. `check_list` finds it once per change and hands it to `check_change` and `make_change`. Each takes it as a new last parameter, `held_at`. Its default is `FIND_INDEX` (-2), and then the callee searches itself, so any other caller is unchanged.
3. `ModifierBook` (`src/party/modifier_book.gd`): `key_of` returns an integer: the bearer's number times `KEY_KINDS` (4), plus its kind. The number is a hero's slot, a creature's number, or the party's `NO_SLOT`. So hero 1 is 5, creature 1 is 6 and the party is -4. All five of the book's dictionaries are keyed by it, as are `has_key`, `entries_at`, `replace_at`, `finals_at` and `check_list`'s scratch (`Dictionary[int, Array]`, also in `HeroesAndParty.apply`).
4. `tests/integration/party/party_busy_frame_test.gd`: `BUDGET_MS` is 2.0 and cites ADR-0013 amendment 2026-12-14 (b), named worst frame (h), not row 3. The new `CLASS_FACTOR` is 1.5. The PERF line prints the mean, the mean x 1.5 and that figure's verdict against (h), marked advisory. The time test is renamed `..._recorded_against_named_worst_frame_h_as_advisory`. Nothing about time is asserted.

**Tests added** (`tests/unit/party/party_apply_test.gd`, six)
- The handed index equals `held_index`'s for an ADD that replaces (0), an ADD that is new (-1), a REMOVE of a held entry (2), a REMOVE of nothing (-1) and a REMOVE_ALL_OF_SOURCE, sent as its callers send it, naming no stat (-1).
- A change judged and made with the handed index gives the same refusal word and the same list as one that searches again, for all five changes. The REMOVE of nothing is `NOT_HELD` either way.
- `make_change` works at the index handed to it, not at the one a search finds. The ADD and REMOVE name entry 0 but are handed 1, and entry 1 is the one replaced or removed. This test cannot pass on the old code, which searched.
- Integer key: hero 1 and creature 1 have different keys and separate lists and finals in one book. `check_list`'s scratch holds both under their keys. A bearer dropped and added again comes back under the same key with nothing held and new finals.

**`key_of`** stays public under the same name and now returns an integer. Its two callers in tests (`test_check_list_judges_on_copies_...`, `test_replace_entries_keeps_the_index_...`) still read the scratch by it unchanged. Only their scratch's declared type moved from `Dictionary[String, Array]` to `Dictionary[int, Array]`. No caller outside `src/party/` and that test file used it or the scratch.

**Counts** (AC-27, blocking): 36 finals, 36 `stat_changed`, 36 `ModifierEntry` made, no object left, and the source search finds no Array (`party_busy_frame_test.gd`, 10 passed).

**Suites**: `bash tests/run.sh party`: 489 passed, 33 suites (483 before; the 6 new tests). The whole `bash tests/run.sh`: 3767 passed, 0 failed, 437 suites. An earlier whole run, while other builders were mid-edit in `src/gameplay/creatures/`, showed 2 creature failures and a script error. Those were theirs; the same suite passed 16 of 16 minutes later, and the whole run then passed. `bash tools/ci/spine_check.sh .` and `bash tools/ci/party_call_check.sh .` both exit 0.

**Time** (container, Linux, Xeon 2.30 GHz, 4 shared cores): **mean 1.309 ms** over five runs (1.285, 1.300, 1.275, 1.269, 1.416). x 1.5 that is 1.963 ms against (h)'s 2.0 ms: UNDER (advisory), by about 0.04 ms. The analyst worked the figure out at about 1.3 ms (1.95 at x 1.5), so it is met. Means after each step: 1.521 before (re-run today), 1.484 after step 1, step 2 within noise, 1.274 after step 3. The table is in the evidence file.

**Decisions**
1. The AC reads "check_change finding the held entry's index". In the build, `check_list` finds it once (`change_index`) and hands it to both `check_change` and `make_change`. `check_change` returns only a refusal word and the records keep one method, so a record or an out-parameter for the index would have made an object per call on the frame's path. Either way the search is done once per change.
2. For a REMOVE_ALL_OF_SOURCE the handed index is -1 with no search, since it names a source, not one entry. The test sends it as callers do, naming no stat, where `held_index` also finds -1. A REMOVE_ALL_OF_SOURCE that also named a held stat would get -1 here, where `held_index` would find that stat's entry. Neither callee reads the index for this op, so behaviour is the same.
3. The integer key is injective for every `BearerId` made by its makers: a hero carries only a slot and a creature only a number. A hand-built, unsealed `BearerId` giving a hero a creature number is not distinguished by it. The old string key would have distinguished one.

**For the leads**
- (h)'s margin is thin. 1.963 ms at x 1.5 is about 0.04 ms under 2.0 ms. One run of the five was over on its own (1.416 ms, 2.124 ms at x 1.5), and runs on this shared container vary by 0.1 ms or more. Under ADR-0013 amendment 2026-12-14 (b), the benchmark on the class (Decision 9) decides whether the native store is reopened. This story judges nothing.
- The GDD owner still owes AC-27's time-half revision (see the note above). This story does not edit the GDD.

## Lead rulings (2026-12-14, lead programmer)

1. **The margin under (h) is thin, and that is recorded, not fixed here.** 1.309 ms mean, 1.963 ms at x 1.5, against 2.0 ms; one run of five was over alone. The time stays advisory. The benchmark on the reference class decides whether the native store reopens (ADR-0013 amendment 2026-12-14 (b)). The technical director is told through the open items list in the session checkpoint.
2. **The index found once in `check_list` meets the criterion.** The search runs once per change, which is what the criterion is for. Finding it inside `check_change` would make one more object per change in the busy frame. Accepted as built.
3. **REMOVE_ALL_OF_SOURCE handed -1 is right.** It names a source, not one entry, and neither callee reads an index for it. Accepted.
4. **The integer key is accepted.** Every bearer that reaches the book is made by `BearerId.party`, `hero` or `for_creature` and is sealed, and those give distinct keys because the kind is part of the key. A hand-built record with both a slot and a creature number is not a bearer the game makes. No guard is added.
5. **The GDD's AC-27 time-half revision stays owed** by the game designer. It is listed in the session checkpoint's open items.
