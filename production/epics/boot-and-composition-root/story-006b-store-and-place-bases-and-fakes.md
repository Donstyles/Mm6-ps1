# Story 006b: The save and place bases `CollectStep`, `SaveWriter` and `PlaceTasks` are abstract and stateless, with their fakes `RecordingCollectStep`, `RecordingSaveWriter` and `RecordingPlaceTasks`

> **Epic**: Boot, state and the composition root
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (built)

## Context

Story 006 wrote the narrow-bases check and left out the bases that rested on ADR-0003 (its ADR status check line, and Out of Scope: "`SaveWriter`, `CollectStep`, `PlaceTasks`: Blocked until ADR-0003 is accepted"). ADR-0003 was accepted on 2026-12-14 (control manifest 2026-12-14.2), so this story adds them. ADR-0005 Decision 3's table places them: `PlaceTasks`, implemented by World structure's adapter (ADR-0008), fake `RecordingPlaceTasks`, declared in ADR-0005; `SaveWriter`, implemented by each saving module's adapter, fake `RecordingSaveWriter`; `CollectStep`, implemented by Save and load, fake `RecordingCollectStep`. ADR-0005's Key Interfaces give the scripts: `src/persistence/save/save_writer.gd`, `src/persistence/save/collect_step.gd`, `src/world/place_tasks.gd`, and `RecordingSaveWriter._init(label, journal)`.

World-structure story 014 needs `CollectStep`, `PlaceTasks` and `RecordingCollectStep` (its harness counts collects); the save-and-load slice needs `CollectStep`, `SaveWriter` and `RecordingSaveWriter` (ADR-0005 Validation 9: `collect()` calls each writer once, in order); Title's owner and App's launch hold `PlaceTasks`, and their tests use `RecordingPlaceTasks`.

**GDD**: `design/gdd/game-flow.md` (no criterion for code structure)
**Requirement**: `TR-boot-006`
*Registered 2026-12-13; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Validation 7.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection (Decision 3, the table rows for `PlaceTasks`, `SaveWriter`, `CollectStep`, and Rules 1 to 3; Decision 6, Collect; Key Interfaces `save_writer.gd`, `collect_step.gd`, `place_tasks.gd`, `recording_save_writer.gd`; Validation 7); ADR-0003: What a save can identify (Decision 12, the collect step; Key Interfaces "`SaveWriter.write_to(store)` keeps its signature"); ADR-0008: Scene management and area loading (the harness's `collect_calls()` from the `RecordingCollectStep`)
**ADR Decision Summary**: Decision 3: what a test fakes is held as a narrow `@abstract` base with no state, no `_init` parameters, and every method a holder calls. `CollectStep.collect()`; `SaveWriter.write_to(store: WorldState)` (store for reads only); `PlaceTasks.leave_place_task(to_place: StringName) -> LoadingTask` and `load_place_task(place_name: StringName) -> LoadingTask` (`&""` means the place named by the store's `game/world` record, read at `begin()`).
**ADR Version**: ADR-0005 2026-12-12 (amended 2026-12-13); ADR-0003 2026-12-12 (accepted 2026-12-14); ADR-0008 2026-12-13 (amended 2026-12-14)
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5), as story 006: `Base.new()` in code is a parse error, but `load("base.gd").new()` makes an abstract instance with no error, so never load a script by path; reach each base through a witness fake's `get_base_script()`.

**Control Manifest Rules (Foundation)**:
- Required: a base is a narrow `@abstract` class: no state, no `_init` parameters, declares its signals and all its methods. (ADR-0005 D3)
- Required: an adapter holds Callables, never its owner; fakes live in `tests/support/fakes/`. (ADR-0005 D3)
- Forbidden: in `src/persistence/`, only the engine members of D9's table. (ADR-0003 D9)
- Forbidden: `load`/`preload` of a `.gd` by path. (ADR-0005 D1)

---

## Acceptance Criteria

*From ADR-0005 Validation Criteria item 7:*

- [x] **GIVEN** the narrow-bases list in `tests/unit/app/app_narrow_bases_test.gd` with witnesses `RecordingCollectStep.new()` (`CollectStep`), `RecordingSaveWriter.new(&"w", journal)` (`SaveWriter`) and `RecordingPlaceTasks.new()` (`PlaceTasks`) appended, **WHEN** each base's script is inspected, **THEN** its `is_abstract()` is true, it declares no `_init` with parameters, and it declares no `var`; every earlier base still passes.
- [x] **GIVEN** `RecordingCollectStep.new(journal)` with a shared `Array[StringName]`, **WHEN** `collect()` is called twice, **THEN** `collect_calls()` is 2 and the journal holds `&"collect"` twice, in call order; **GIVEN** two `RecordingSaveWriter`s labelled `a` and `b` sharing a journal, **WHEN** `write_to(store)` is called on `b` then `a`, **THEN** the journal is `[&"b", &"a"]` and the store is unchanged.
- [x] **GIVEN** `RecordingPlaceTasks.new()`, **WHEN** `leave_place_task(&"vale")` and `load_place_task(&"")` are called, **THEN** each returns a `LoadingTask` (a `RecordingLoadingTask` that runs to `DONE`), and the fake records `leave_calls == [&"vale"]` and `load_calls == [&""]`.

---

## Implementation Notes

- `CollectStep` and `SaveWriter` go in `src/persistence/save/` and so fall under the Decision 9 check (world-state story 002); they name no engine member.
- `PlaceTasks` goes in `src/world/place_tasks.gd` (ADR-0005 Key Interfaces: "this record's seam; World structure implements it, ADR-0008"). World structure's adapter `WorldPlaceTasks` is world-structure story 014's, not this story's.
- Scope note (producer decision, 2026-12-14): `SaveWriter` and `RecordingSaveWriter` are added here although the brief named only `CollectStep` and `PlaceTasks`, because story 006 left all three out together and the save-and-load slice cannot test `collect()`'s order (ADR-0005 Validation 9) without them.
- Lead ruling needed: ADR-0005 names `RecordingCollectStep` and `RecordingPlaceTasks` but gives no shape for either. Default: `RecordingCollectStep._init(journal: Array[StringName] = [])` with `collect_calls() -> int` (ADR-0008's harness reads that name) and `&"collect"` appended to the shared journal, so story 014 can check that the collect comes before `area_left` in one journal; `RecordingPlaceTasks._init()` with public `leave_calls` and `load_calls` arrays and each method returning a new `RecordingLoadingTask` on a log the fake owns.

---

## Out of Scope

- `SaveAndLoad` (save-and-load `story-001-collect-step-and-bind-places.md`); `WorldPlaceTasks` (world-structure story 014); each module's `save_writer()` adapter (their epics).

---

## Files

- `src/persistence/save/collect_step.gd` (`CollectStep`)
- `src/persistence/save/save_writer.gd` (`SaveWriter`)
- `src/world/place_tasks.gd` (`PlaceTasks`)
- `tests/support/fakes/recording_collect_step.gd`, `tests/support/fakes/recording_save_writer.gd`, `tests/support/fakes/recording_place_tasks.gd`
- `tests/unit/app/app_narrow_bases_test.gd` (three witnesses appended)
- `tests/unit/app/app_save_and_place_fakes_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 1 reuses story 006's proven check, criteria 2 and 3 are journal and list equality. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/app/app_narrow_bases_test.gd` and `tests/unit/app/app_save_and_place_fakes_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Both created and passing: `app_narrow_bases_test.gd` 6 of 6 (three witnesses appended, plus `test_the_save_and_place_witnesses_reach_their_bases_at_the_named_paths`), `app_save_and_place_fakes_test.gd` 8 of 8. `bash tests/run.sh app` 147 of 147, `bash tests/run.sh persistence` 114 of 114, all exit 0; `persistence_call_check.sh`, `spine_check.sh` and `render_check.sh` pass.

---

## Build notes (2026-12-14)

- Built as the ruled defaults: `RecordingCollectStep._init(journal: Array[StringName] = [])` with `collect_calls()` and `&"collect"` (its const `ENTRY`) in the journal; `RecordingPlaceTasks._init()` with public `leave_calls`, `load_calls` and `task_log`, each call returning a new `RecordingLoadingTask` (ids `leave_place`, `load_place`) on `task_log`. `RecordingSaveWriter` also keeps `stores_handed: Array[WorldState]`, so save-and-load 001 can check each writer was handed the same store.
- Seen failing first: both suites did not load (exit 3), the six classes missing.
- Breaks, each restored: a `var` in `CollectStep` failed `test_every_base_declares_no_var`; `_init(_x: int = 0)` in `PlaceTasks` failed `test_every_base_declares_no_init_with_parameters`; `RecordingCollectStep.collect` not journalling failed `test_a_collect_step_counts_two_collects_and_journals_each_in_order` and `test_a_collect_step_shares_its_journal_with_others_in_call_order`; `leave_place_task` recording into `load_calls` failed `test_place_tasks_records_one_leave_and_one_load_call`.

## Dependencies

- Depends on: `story-006-narrow-bases-are-abstract-and-stateless.md`; world-state `story-001-state-class-and-field-registration.md` (`SaveWriter.write_to` names `WorldState`); world-state `story-002-persistence-barred-call-check.md` (the check the two save bases are born under)
- Unlocks: save-and-load `story-001-collect-step-and-bind-places.md`; world-structure `story-014-store-collect-and-place-tasks.md`

## Lead rulings (2026-12-14, on the producer's story writing)

Every "Lead ruling needed:" line in these stories is ruled at the default the producer wrote in brackets (32 lines across world-state 001 to 011, boot 006b and save-and-load 001). Where a default asks the technical director to list a call in an ADR (`WorldState.is_removed`, `places_bound`), that listing is owed at the ADR's next revision and does not hold the build. The producer's own decisions (SaveWriter in 006b, an in-memory store only, the limit knobs deferred, ADR-0003 over the GDD where they differ) are accepted.
