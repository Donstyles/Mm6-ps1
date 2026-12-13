# Story 033: No shot survives a save and load, and leaving an area spends every shot with no whiff

> **Epic**: Hits, damage and defence
> **Status**: In Review
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rules 28 and 29: Hits saves nothing; stats are rebuilt by Heroes and party. When the party leaves an area every shot in flight is spent, with no whiff and no answer to an issuer whose place has unloaded.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 28, 29; AC-44)
**Requirement**: `TR-hits-018`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading; ADR-0005: State and dependency injection; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0008: a whole place loads behind Loading; `LeavePlaceTask`. ADR-0005: Hits' state is its one store, rebuilt, never saved. ADR-0010 Decision 11: a shot whose issuer's place has unloaded is spent with no call.
**ADR Version**: ADR-0008 2026-12-13; ADR-0005 2026-12-12; ADR-0010 2026-12-13
**ADR status check**: Accepted, all. Ready. The save half of the criterion runs only once Save and load exists, and that epic rests on ADR-0003 (Proposed).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none.

**Control Manifest Rules (Core, play module contracts)**:
- Save-touching parts are Blocked until ADR-0003 is accepted. (ADR-0018 D9) Hits has none: it registers no fields.

---

## Acceptance Criteria

*From Hits AC-44 (rules 28 and 29):*

- [x] **GIVEN** a shot in flight, **WHEN** the game is saved and that save loaded, **THEN** no shot exists. **WHEN** the party leaves the area, **THEN** the shot is spent and no whiff is announced.

---

## Implementation Notes

- Build the leaving half first; the save half is the same test file with one more case when Save and load can run it. Do not close the story until both pass.

---

## Out of Scope

- Anything about what a save holds.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/integration/hits/hits_leave_and_load_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_leave_and_load_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (18 tests, six of them lead ruling 2's `party_ready` cases; the save case against the load's seam)

---

## Dependencies

- Depends on: `production/epics/hits/story-012-shots-in-flight-keep-their-strike.md`
- Other epics: world-structure-and-loading (`production/epics/world-structure-and-loading/EPIC.md`, no stories yet): leaving an area. save-and-load (`production/epics/save-and-load/EPIC.md`, Blocked on ADR-0003, Milestone 4): the save half cannot run until it exists.
- Unlocks: none

---

## Completion Notes (2026-12-13)

**Built**: `Hits._on_area_left(place_name)`, ADR-0006's `area_left` row for Hits (D), defers `_leave_area`, which calls `HitsStore.clear()`: every shot in flight is spent with no hit, no harm, no whiff, no answer and no fault (rule 29; ADR-0010 Decision 11), and the same clear empties `last_staggered` (story 017 ruling 5) and the per-hero ground merge window (story 026 ruling 4). World structure is not built, so `tests/support/fakes/scripted_area_leaving.gd` (`ScriptedAreaLeaving`) announces `area_left` and wires it as App's `wire_hits` would. Test: `tests/integration/hits/hits_leave_and_load_test.gd` (12 tests: two shot controls, four leaving cases, the save half against the load's seam, two stagger-rest cases, three merge-window cases).

**Seen failing** (before `_on_area_left` existed; `wire` raised a SCRIPT ERROR in `before_each`):
- `test_ac44_after_a_load_no_shot_exists`: `line 125: after the load: the issuer is not answered expected 0, got 1`
- `test_ac44_leaving_frees_every_shot_slot`: `line 186: after leaving, a new shot is taken expected 1, got 2`
- `test_ac44_leaving_spends_a_shot_bound_for_a_receiver_with_no_call`: `line 125: ... expected 0, got 1`
- `test_ac44_leaving_spends_a_shot_bound_for_nothing_with_no_whiff`: `line 125: ... expected 0, got 1`
- `test_ac44_the_answer_waits_for_the_drain`: `line 174: after the drain it is spent expected 0, got 1`
- `test_r17_5_after_leaving_a_creature_of_the_same_number_is_not_resting`: `line 234: the next place's creature number 1 staggers`
- `test_r26_4_after_leaving_a_return_is_charged_in_full`: `line 280: ... expected Array[int]([11, 17]), got Array[int]([11, 6])`

**Deliberate breaks** (each restored, restore checked with `diff`):
- B1, `_leave_area` does nothing: all seven tests above fail.
- B2, `_leave_area` spends shots only: the stagger-rest and merge-window tests fail.
- B3, the answer run at once, not deferred: `line 171: before the drain the shot still flies: handing it again is refused expected 1, got 0`.
- B4, `HitsStore.clear()` keeps `last_staggered`: `test_r17_5...` fails.
- B5, `HitsStore.clear()` keeps `ground_last_kind`: at first NOT caught (the cleared cost of 0 made a stale merge charge in full). Added `test_r26_4_after_leaving_the_window_opens_afresh_from_the_next_charge`; B5 now fails it: `line 301: ... expected Array[int]([11, 17]), got Array[int]([11, 17, 11])`.

**Lead ruling needed**:
1. **The save half runs against a seam only.** The story says "Do not close the story until both pass"; the real Save and load cannot run (ADR-0003 Proposed). `test_ac44_after_a_load_no_shot_exists` drives the path a load takes (ADR-0008 Decision 4: `leave_place_task(&"")` announces `area_left` for the played place, then `party_ready`). Status is set Complete under the coordinator's instruction; the Save and load epic must re-run this case against a real save and load. Overrule to In Progress if the story text governs.
2. **A load from Title may not pass `area_left`.** ADR-0008 says no place is held at Title, so a load from Title reports `DONE` in the leave's first slice with no `area_left`. If any route reaches Title from play without a told leave (a silent free at teardown, or a failed load), a shot left in Hits' store would fly in the loaded world. Options: ADR-0008 confirms every route to Title leaves through `LeavePlaceTask` slice 2, or Hits also spends shots on `party_ready` (which story 026 ruling 4 keeps from clearing the merge window, so this would be shots only).
3. **`HitsStore.clear()` also empties the kept accounts** (rule 25) on leaving. ADR-0005's row names only `party_ready` for that. The rulings named `HitsStore.clear()`, so it was followed; if accounts must survive a crossing, `_leave_area` should clear all but `kept`.
4. **App wiring**: `wire_hits` must connect `WorldStructure.area_left` to `hits._on_area_left` (the catalogue row already lists Hits as D; no catalogue change). Lands with the story that wires Hits into App: `world_structure.area_left.connect(hits._on_area_left)`.

## Lead rulings (2026-12-14)

1. **The story's own rule governs:** "Do not close the story until both pass." The leaving half is proved; the save half runs only against a stand-in for loading. Status is **In Review** until the Save and load epic re-runs `test_ac44_after_a_load_no_shot_exists` with a real save and load. That epic's first load story owns the re-run.
2. **Belt and braces for Title:** Hits also spends every shot in flight (shots only, nothing else cleared) on `party_ready`, so no route that reaches a load without `area_left` can carry a shot into the new world. A small fix, owed to the next Hits builder with a test that fails first.
3. **`HitsStore.clear()` empties the kept accounts on leaving** as well as on `party_ready`. Accepted: an account of a fight in a place left behind has no use, and one clear is simpler than two.
4. **App wiring:** `world_structure.area_left.connect(hits._on_area_left)` in `wire_hits`, with the story that wires Hits into App.

## Ruling 2 built (2026-12-14)

**Built**: `Hits._on_party_ready()` now defers `_spend_shots` beside `_empty_accounts`. `_spend_shots` empties `HitsStore.shots` and `HitsStore.flying` only: every shot in flight is spent with no hit, no harm, no whiff, no answer and no fault, at the drain (ADR-0006's `party_ready` row, Hits D). `last_staggered`, the ground merge window and the frame's `handed` and went-down lists are left alone. Status stays **In Review** under ruling 1.

**Tests** (added to `tests/integration/hits/hits_leave_and_load_test.gd`, now 18 tests; `party_ready` with no `area_left` before it):
- `test_ruling2_party_ready_spends_a_shot_bound_for_a_receiver_with_no_call`
- `test_ruling2_party_ready_spends_a_shot_bound_for_nothing_with_no_whiff`
- `test_ruling2_party_ready_spends_at_the_drain`
- `test_ruling2_party_ready_frees_every_shot_slot`
- `test_ruling2_party_ready_keeps_a_creature_numbers_rest` (control on "shots only")
- `test_ruling2_party_ready_keeps_the_ground_merge_window` (control on "shots only")

**Seen failing** (before `_spend_shots` existed; line numbers from that run):
- `..._bound_for_a_receiver_with_no_call`: `line 125: after party_ready: the issuer is not answered expected 0, got 1`
- `..._bound_for_nothing_with_no_whiff`: `line 125: after party_ready: the issuer is not answered expected 0, got 1`, `line 127: after party_ready: no whiff expected 0, got 1`
- `..._spends_at_the_drain`: `line 339: after the drain it is spent expected 0, got 1`
- `..._frees_every_shot_slot`: `line 349: after party_ready, a new shot is taken expected 0, got 1`
- The two "keeps" tests passed before the fix, as controls should.

**Deliberate breaks** (each restored from a copy, restore checked with `diff`):
- R2-B1, `_spend_shots` also clears `last_staggered`: `test_ruling2_party_ready_keeps_a_creature_numbers_rest` fails, `line 362: inside stagger_rest the second blow still does not stagger expected 1, got 2`.
- R2-B2, `_spend_shots` called at once, not deferred: at first NOT caught (re-handing the shot in the same frame is refused by the frame's `handed` list whether it flies or not). The drain test now re-hands it in a new frame before the drain; R2-B2 fails it: `line 338: before the drain the shot still flies: handing it again is refused expected 1, got 0`.

## Lead rulings (2026-12-14, second)

1. **Ruling 2 is met.** `_on_party_ready` defers `_spend_shots()`, which empties only the shots and what is flying, with no hit, no whiff and no answer. Four tests were seen failing first, and two show that nothing else is cleared. The drain test was strengthened after break R2-B2 slipped through, and it now catches that break. Status stays In Review for the save half (ruling 1).
