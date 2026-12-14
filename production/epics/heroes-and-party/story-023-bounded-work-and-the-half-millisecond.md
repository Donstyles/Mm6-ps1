# Story 023: Bounded work: one changed modifier on each of 36 bearers works out exactly 36 finals and at most 36 `stat_changed`, and the frame's time in Heroes and party is recorded against the 0.5 ms proposal

> **Epic**: Heroes and party
> **Status**: Done
> **Layer**: Core (`src/party/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer; closed by the second builder)

## Context

AC-27: four heroes with 40 modifiers each and 32 creature bearers with 8 each; one modifier on every bearer changes in one frame, each on a stat no other stat reads; exactly 36 finals are worked out, no other stat, and `stat_changed` is announced at most 36 times; the time half is advisory until the reference machine is named. ADR-0013 Decision 4 row 3: Heroes and party 0.5 ms, a proposal until the benchmark runs; counts block now; `FrameTimer` is the one machine clock (Alternative 4: not the editor's profiler).

**GDD**: `design/gdd/heroes-and-party.md`, rules 12, 16; AC-27.
**Requirement**: `TR-party-016`, `TR-party-011` (recompute once)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine (Decision 4 row 3; Decision 7 `FrameTimer`); ADR-0018 (Performance Implications)
**ADR Decision Summary**: Counts are checked now and block; the time is recorded with `FrameTimer` and is advisory until the reference machine's benchmark exists.
**ADR Version**: ADR-0013 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `FrameTimer` is built (`src/core/frame/frame_timer.gd`); follow Hits story 035/037's timed busy-frame harness (`tests/harness/hits_busy_frame.gd`, `QuietPartyStats`).

**Control Manifest Rules (Global, Performance Budgets)**:
- Guardrail: Heroes and party: 0.5 ms. (ADR-0013 D4 row 3)
- Required: `FrameTimer` is the one machine clock. (ADR-0013 D7)

---

## Acceptance Criteria

- [x] **GIVEN** a Live first party with 40 modifiers on each hero and 32 creature bearers (story 015) with 8 each, every changed modifier on a stat no other stat reads, **WHEN** one modifier on every bearer changes in one frame (36 `apply` calls), **THEN** exactly 36 final values are worked out (a recompute counter in the store), no other stat is worked out, and `stat_changed` is announced at most 36 times. (AC-27, counts: blocking)
- [x] **GIVEN** the same frame timed with `FrameTimer` over the calls into H&P, **THEN** the time is recorded in the test's output and in `production/qa/evidence/party-busy-frame.md` with the machine named; it is compared with 0.5 ms and the result written as ADVISORY (no pass or fail until ADR-0013's reference machine benchmark runs). (AC-27, time: advisory)
- [x] **GIVEN** the same frame, **THEN** H&P makes no new `ModifierEntry` beyond the one each ADD needs and no `Array` per call in the recompute (an allocation count the harness reads, as Hits story 037 did).

---

## Implementation Notes

- The recompute counter is a test seam on the store (`recompute_count`), as `CreatureActivity.recompute_count` is.
- "A stat no other stat reads": a tier-2 test stat per bearer kind, registered at the test's start-up.

---

## Out of Scope

- The reference machine and its benchmark (measuring-and-budgets epic).

---

## Files

- `tests/integration/party/party_busy_frame_test.gd`, `tests/harness/party_busy_frame.gd`
- `production/qa/evidence/party-busy-frame.md` (the recorded figure)

---

## QA Test Cases

QL-STORY-READY: GAPS accepted (QA lens applied by the producer, 2026-12-14): the time half rests on ADR-0013's reference machine, not yet benchmarked; it is recorded, not judged. The counts are deterministic and block.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/party/party_busy_frame_test.gd` passing (counts), and the timed figure recorded in `production/qa/evidence/party-busy-frame.md`.
**Status**: [x] Created: `tests/integration/party/party_busy_frame_test.gd` (10 tests, passing), and two story 023 tests in `tests/unit/party/party_apply_test.gd` (the made count at the rules, the kept index); figure in `production/qa/evidence/party-busy-frame.md`

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-008-a-list-applied-whole-or-not-at-all.md`, `story-015-creature-bearers.md`
- Unlocks: None

---

## Builder notes (2026-12-14)

**Status In Review, not Done**: AC-27's counts and the recorded time hold; the third criterion's `ModifierEntry` count is weaker than it should be (see "Left").

**What was built**
- Finals are now kept in the store, per bearer (`src/party/bearer_finals.gd`, held by `ModifierBook` with the bearer), each marked stale, fresh or told. `_final_steps` answers the kept value while fresh and works it out (`_work_out_steps`, counted by `ModifierBook.count_recompute`) only when stale. Readers still never see a stale number (rule 16): every write marks what it touches.
- At `register_stats`, `_build_tables` keeps each kind's stats in catalogue order, the index of each, and each stat's readers taken through every step: a `per_edge` base reads its attribute, `max_health` reads Grit, `max_mana` reads every calling's casting attribute (conservative: it may work out a limit that does not move, but never miss one that does). Every bearer's finals are marked stale when the catalogue grows.
- `apply` and `raise_natural` work out only the stats the change names, plus their readers (a REMOVE_ALL_OF_SOURCE: the stats of the source's entries before the swap). Each one is made fresh first, so its kept value is the value before. Each is then marked told (stale while silent in Building), and `_settle` works out each told stat once and announces in the old order (tier, then bearer, then catalogue). The old `_finals_of` worked out every stat of each bearer twice. `_settle`, `_take_bands`, `_touch_change`, `_ready_closure` and `_mark_closure` use kept buffers and make no Array. `raise_natural`'s announcement arguments are plain parameters now.
- Building's end works out every hero and party final (rule 16), and `add_creature_bearer` works out the new bearer's, so the cache is warm.
- `PartyRules.check_list` copies on write: the scratch is a new list of the book's own entries, and an ADD that replaces puts a copy in place. So one new `ModifierEntry` per ADD; it used to make 40 per hero call.
- Test seams: `HeroesAndParty.recompute_count()` and `entries_made()`, both delegating to `ModifierBook`.

**Seen failing** (the harness on the code before the change): 263 finals worked out per frame (expected 36); after the frame, reading every stat worked out 117 more; 416 `ModifierEntry` made; 6 ms; the Array search found 7 lines in `_settle`. All pass now.

**Suites**: `bash tests/run.sh party`: 481 passed, 33 suites (471 and 32 before; the 10 new tests are `party_busy_frame_test.gd`). Full `bash tests/run.sh`: 3715 passed, 0 failed, 433 suites. `bash tools/ci/spine_check.sh .`: exit 0.

**Time**: mean 2.475 ms against the proposed 0.5 ms (container; ADVISORY), down from 5.986 ms. Recorded in `production/qa/evidence/party-busy-frame.md`.

**Decisions**
1. The time is printed by the integration test itself, as the AC asks, and is never asserted. The budget is the test's constant `BUDGET_MS` (0.5, citing ADR-0013 D4 row 3). There is no JSON for it, unlike Hits.
2. Godot has no count of Arrays made, so "no Array per call in the recompute" is a source search over the recompute's functions and `bearer_finals.gd`. The search's own failure path is tested (`test_the_array_search_finds_...`).
3. Objects: `Performance.OBJECT_COUNT` is read before and after the 36 calls, and it must not change (each new entry takes an old one's place).
4. The first try at the `ModifierEntry` count put a static counter on `ModifierEntry`, but `party_bases_test` holds records to one method, `clear()`. So the count moved to `ModifierBook.count_entry_made`, which `check_list` calls once per ADD it judges.

**Left (for the next builder)**
- AC 3 gap: `entries_made` counts ADDs judged, not entries constructed. It would not catch a return to deep-copying the scratch, and `OBJECT_COUNT` would not either, since the deep copies replace the old entries one for one. Fix: count where entries are constructed (`PartyRules.copy_entry`, plus the new-entry branch of `make_change`, through the book), or have the harness hold the pre-frame entries. Then watch the test fail against a deep-copy `check_list`, and set Status to Done.
- Optional, time only: incremental index update in `replace_entries`, and no dictionaries in `mark_counted` when no entry has a stack key.


## Lead rulings (2026-12-14, after the first build pass)

1. The first pass is accepted: kept finals with stale marks, recompute only what a change names and what reads it, `_settle` on kept buffers, `check_list` copying only what it changes. AC-27's counts (36 finals, 36 `stat_changed`) are blocking and hold.
2. The `entries_made` counter moves to where entries are actually made (`PartyRules.copy_entry` and the new-entry branch of `make_change`), so a deep-copying `check_list` fails the test. Watch it fail against a deep copy before trusting it. `check_list` then writes nothing to the book beyond what it did before this story; the test seam lives with the rules or reports through a Callable, the builder records which.
3. The time stays advisory and printed, never asserted (2.475 ms mean in the cloud container against the 0.5 ms proposal, down from 5.986 ms). The two named costs (`replace_entries` rebuilding the whole index, `mark_counted` making two dictionaries per call) are taken in this story if they fit; the remaining gap to 0.5 ms goes to the performance analyst with ADR-0013 Decision 4 row 3.
4. Noted: the first builder ran `git checkout -- src/party/modifier_entry.gd` to undo its own edit. Builders run no git command that changes the tree; undo by editing.

## Builder notes, second pass (2026-12-14, after the lead rulings)

**Status Done**: rulings 2 and 3 are taken; AC 3's count is now made where entries are made and has been seen failing against a deep copy.

**Ruling 2: the made count, and where the seam lives**
- The seam reports through a Callable. `PartyRules.copy_entry(entry, made)`, `copy_entries(entries, made)` and `make_change(entries, change, made)` take a `made: Callable` (required, so a new caller has to choose) and call it once for each `ModifierEntry` they construct: the copy in `copy_entry`, and the new-entry branch of `make_change`. `check_list` takes `made` as its last parameter (default `Callable()`, so story 008's pure unit test is unchanged) and only threads it to `make_change`.
- The counter lives on `HeroesAndParty` (`_entries_made`, bumped by `_count_entry_made`, read by `entries_made()`), which passes `_count_entry_made` to `check_list` in `apply` and to `copy_entry` in `list_stat`. `ModifierBook` no longer has `count_entry_made` or `entries_made`: `check_list` writes nothing to the book, as before this story.
- Seen failing: with `check_list` set to `scratch[key] = copy_entries(book.entries_of(change.bearer), made)`, `test_the_frame_makes_one_modifier_entry_per_add_and_leaves_no_other_object` failed with 452 made (416 deep copies plus 36 ADDs; expected 36). Restored by editing. A new unit test, `test_check_list_reports_one_entry_made_per_add_and_none_for_a_remove`, was seen failing (1, expected 2) with `copy_entry`'s report removed.

**Ruling 3: the two named costs, both taken**
- `ModifierBook.replace_entries` updates the index instead of rebuilding it: one walk down the old and new lists (the same entry is kept; same stat, kind and source is a replacement; any other old entry was taken off; the rest of the new list was added), so only a changed entry's key string is made (one per call in the busy frame, not 40). If the index then does not hold one key per entry, it is rebuilt whole. New test `test_replace_entries_keeps_the_index_for_kept_replaced_removed_and_added_entries` (remove, replace, remove then re-add, add), seen failing with the replacement branch's index write removed.
- `PartyRules.mark_counted` marks every unkeyed entry in one pass and returns before making its two dictionaries when no entry has a stack key.
- Time: mean 2.209 ms (five runs: 2.073 to 2.245 ms) against the 0.5 ms proposal, ADVISORY, in the agents' cloud container (Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores; not the reference machine), down from 2.475 ms after the first pass. Recorded in `production/qa/evidence/party-busy-frame.md`. The remaining gap goes to the performance analyst with ADR-0013 Decision 4 row 3 (ruling 3).

**Suites**: `bash tests/run.sh party`: 483 passed, 0 failed, 33 suites (481 before; the 2 new tests are in `party_apply_test.gd`). `bash tools/ci/spine_check.sh .`: exit 0. `bash tools/ci/party_call_check.sh .`: exit 0.

**Files (second pass)**: `src/party/party_rules.gd`, `src/party/modifier_book.gd`, `src/party/heroes_and_party.gd`, `tests/unit/party/party_apply_test.gd`, `production/qa/evidence/party-busy-frame.md`, this story, `EPIC.md` row 023.

## Lead rulings (2026-12-14, after the second pass)

5. Story 023 is Done. `entries_made()` counting `list_stat`'s copies too is accepted: H&P makes them.
6. The gap from about 2.2 ms (cloud container) to the 0.5 ms proposal goes to the performance analyst with ADR-0013 Decision 4 row 3 and `production/qa/evidence/party-busy-frame.md`.

## Lead rulings (2026-12-14, after the performance pass)

7. Accepted: the lazy entry index (a swap drops it, the next read rebuilds it) replaces ruling 3's incremental update; the replace-entries test now covers the rebuild-on-read path. `_final_steps`' two optional parameters keep the recompute source search whole.
8. The busy frame is 1.557 ms mean on the cloud container (was about 2.2). ADR-0013 Decision 4 row 3 (0.5 ms) stays advisory; the technical director decides between waiting for the reference machine, raising row 3 to about 1.0 ms for this stress case, or a native modifier store (ADR-0018), with the creature recompute and the bake cost.
