# Story 021: The whole-game Boot test checks Save and load's writers: every module that registered a collected kind has its writer in Save and load's array, in the fixed order, and nothing else is there

> **Epic**: Boot, state and the composition root
> **Status**: Ready
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: S (0.5 to 1 day)
> **Milestone**: 1 (Technical setup): the clause of Validation 13 that story 018 left out
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-14 (written by the technical director)

## Context

ADR-0005 Validation 13 has a clause story 018 could not build: "every module whose `register_fields` registered a collected kind has its writer in Save and load's array, in order". It rested on ADR-0003, so story 018 named it Out of Scope ("Blocked until ADR-0003 is accepted"). ADR-0003 was accepted on 2026-12-14 (control manifest 2026-12-14.2), and story 018's lead ruling 3 gives the clause its own story. This is that story.

The pieces now exist. Save-and-load story 001 built `SaveAndLoad` and App's stage 10 (a) line, which hands it the writers of the `Services` fields in the fixed order (Game flow, Movement, Hero actions, Conditions, Creature behaviour, Roster, Heroes and party), skipping a null field and a module with no `save_writer()`. Heroes-and-party stories 019 and 022 gave Heroes and party `register_fields` (kind `hero`) at stage 9 and a `save_writer()`. World-structure story 014 registers kind `world` at stage 10 (e), written through, not collected. App registers `chance` at stage 7 and keeps that writer for the new-game task only. So a booted game today holds three kinds, one of them collected, and one writer.

What can go wrong is silent until a save: a saving module whose writer App never hands over (its values never reach the store), a writer handed out of order (ADR-0005 Decision 6's order is the collect order), or a new kind registered without anyone deciding whether it is collected. This story makes each of those fail the whole-game Boot test.

**GDD**: `design/gdd/game-flow.md` (Boot mode). System 27 (Save and load) has no GDD yet; ADR-0005 Decision 6 and ADR-0003 Decision 12 stand in for it here.
**Requirement**: `TR-boot-015` (ADR-0005 Validation 13). Its registered text names the field walk, `built` and the askers, not the writer clause; the text is to be revised to add it at the next `/architecture-review` (noted here, not done by this story).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection; ADR-0003: What a save can identify
**ADR Decision Summary**: ADR-0005 Decision 6: a continuous value reaches the store only through its owner's `SaveWriter`; App hands `SaveAndLoad` the writers as an `Array[SaveWriter]` in the fixed order Game flow, Movement, Hero actions, Conditions, Creature behaviour, Roster, Heroes and party, passing only those that exist; a one-off fact is written through with the owner's own `FieldWriter`. Decision 9, stage 10 (a): `save_and_load = SaveAndLoad(world_state, ..., writers in order, ...)`. Validation 13: every module whose `register_fields` registered a collected kind has its writer in Save and load's array, in order. ADR-0003 Decision 12: the collect step runs before a save and before a place unloads.
**ADR Version**: ADR-0005 2026-12-12 (amended 2026-12-13 and 2026-12-14, the last "Amendment 2026-12-14 (second)", the clock pair); ADR-0003 accepted 2026-12-14
**ADR status check**: both Accepted. The clause rests on nothing Proposed. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (no engine API beyond what story 018's suite already uses)
**Engine Notes**: Read every service untyped through `get` (tests/README.md, the typed `services.world` trap). `Object.get` of a name `Services` does not declare returns null with no error, which the fixed-order walk relies on for owners whose field does not exist yet.

**Control Manifest Rules (Foundation: Composition root; Save store and save file (ADR-0003))**:
- Required: adding a module: a `Services` field, its stage line, append to `built`, `wire_<module>`, and its writer and ModeAsker where it has them. (ADR-0005 G13)
- Required: each saving module registers in `register_fields(store)`, keeps the `FieldWriter` it returns, and writes continuous values only in its `SaveWriter.write_to` at the collect step. (ADR-0005 D6; ADR-0003 D12)
- Required: the whole-game Boot test runs Validation 13 in its staged form; the lists only shrink. (ADR-0005 V13; boot rulings)
- Required: tests that boot App run headless in the throwaway `user://` of `tests/run.sh`. (boot rulings)
- Forbidden: reading `res://assets/` outside `tests/integration/data/`; story 018's lead ruling 4 keeps the whole-game Boot tests on the shipped JSON, and this story follows it. (ADR-0007 D12; boot story 018 ruling 4)

---

## Acceptance Criteria

*From ADR-0005 Validation 13 (its writer clause), Decision 6 and Decision 9 stage 10 (a); boot story 018 lead ruling 3:*

- [ ] **AC-1 The writers, in order, and nothing else.** **GIVEN** App booted headless as story 018's suite boots it (a pre-filled `ManualClockSource` with its `clock_view` and `clock_writer`, a `RecordingLogSink`, a `MemoryDataSource` holding the shipped data and text, a throwaway `user://`), **WHEN** Title is on top, **THEN** Save and load's writers equal, element by element by `is_same`, the `save_writer()` of each owner in `BootStages.COLLECT_ORDER` whose `Services` field is set and has `save_writer()`, in that order: no writer missing, none extra, none twice. At this milestone that is Heroes and party's writer alone, and the test says so by name; **AND** `BootStages.COLLECT_ORDER` equals the test's own copy of ADR-0005 Decision 6's order as field names, `[game_flow, movement, hero_actions, conditions, creatures, roster, heroes]`; **AND** no fault is logged.
- [ ] **AC-2 Every registration is decided.** **GIVEN** that boot, **THEN** every kind in `services.world_state.field_table()` is on the test's named kind map, each kind with its owner and its way into the store: `chance` (App, new-game writer only), `world` (`world`, written through, ADR-0008 Decision 9), `hero` (`heroes`, collected). A kind on no map fails, naming it; a map entry the store does not hold fails too (the map only matches). For each collected kind, its owner's `Services` field is set, is on `BootStages.COLLECT_ORDER`, and its `save_writer()` is in Save and load's array; **AND** every object field of `Services` that has `save_writer()` is on `BootStages.COLLECT_ORDER`, and every object field that has `register_fields()` owns at least one kind on the map. A field that saves but is on no list fails, naming it.

---

## Implementation Notes

*Derived from ADR-0005 Decision 6, Decision 9 stage 10 (a) and Validation 13; save-and-load story 001 (App's `_save_writers`, its default ruling on who applies the order):*

Order of work: the tests first, in story 018's suite; then the one App change below; then the breaks under Test Evidence.

**`src/app/boot_stages.gd`: the order as one named constant.** Today `_save_writers` holds the order as a literal list of three fields, `[services.game_flow, services.movement, services.heroes]`, so each saving module's story must remember to insert its field there in the right place, and the test cannot check the order while only one writer exists. Name the order once and walk it:
```gdscript
## The collect order of ADR-0005 Decision 6, as `Services` field names. `_save_writers` walks it,
## skipping a field that is null, not declared yet, or has no `save_writer()`. A saving module's
## story adds its `Services` field; it does not edit this list.
const COLLECT_ORDER: Array[StringName] = [&"game_flow", &"movement", &"hero_actions",
		&"conditions", &"creatures", &"roster", &"heroes"]
```
`_save_writers(services)` then reads each owner with `services.get(name)`, keeps the existing skips, and its doc comment drops the per-field list. No behaviour change: the booted array is the same one writer. The field names are ADR-0005 Key Interfaces' (`creatures: CreatureBehaviour`, `roster: Roster`, `conditions: Conditions`, `hero_actions: HeroActions`).

**Reading Save and load's array.** `SaveAndLoad` has no read for its writers, and save-and-load story 001 ruled none is added for a test alone: its suite reads `get("_writers")`. Do the same. If the lead would rather have a read, it is a Key Interfaces listing in ADR-0005 (as `places_bound()` was in the 2026-12-14 Revision), not this story's to add.

**In `tests/integration/app/app_whole_game_boot_test.gd`** (story 018's suite, kept as one whole-game Boot suite):
- `_COLLECT_ORDER`, the test's own copy of Decision 6's order; asserted equal to `BootStages.COLLECT_ORDER`.
- `_KINDS: Dictionary[StringName, Array]`, kind to `[owner, way]`, `way` one of `"collected"`, `"written through"`, `"new game only"`, with a one-line reason each. Like story 018's lists it only grows by decision: a new registration fails until someone adds it here and says how it reaches the store.
- `_EMPTY_SLOTS`: the `_COLLECT_ORDER` names whose owner exists but has no writer yet (`game_flow`, `movement`) or whose field is not declared yet (`hero_actions`, `conditions`, `creatures`, `roster`), with the reason each, so the "Heroes and party's writer alone" expectation is read, not inferred. An entry that gains a writer fails until it is taken off: the list only shrinks, as story 018's do.
- Detecting `register_fields()` and `save_writer()` is `has_method` on the field's object, as App's `_save_writers` does.

**Keep apart from story 018's lists.** The writer checks walk the same booted `Services`, so reuse the suite's boot in `before_each`; add tests, do not fold them into the field walk.

**Tests that change with the App line**: none other. `app_stage_ten_save_and_load_test.gd` asserts the same one writer and stays as it is.

---

## Out of Scope

- `collect()` calling each writer once in the order given (Validation 9): save-and-load story 001's unit suite.
- What a writer writes, and that it writes only its own kinds (Validation 8): each saving module's own story (Heroes and party: story 019).
- The field table against the committed snapshot: save-and-load story 002.
- The closing-frame clauses of Validation 13: stories 012 and 013.
- `SaveFile`, slots, the pending save and the new-game and load tasks: system 27, once its GDD exists.

---

## Files

- `src/app/boot_stages.gd` (`COLLECT_ORDER`; `_save_writers` walks it)
- `tests/integration/app/app_whole_game_boot_test.gd` (AC-1 and AC-2 tests, `_COLLECT_ORDER`, `_KINDS`, `_EMPTY_SLOTS`)

---

## QA Test Cases

QL-STORY-READY: the technical director applied the QA lens at writing (2026-12-14). The qa-lead agent was not run. Run `/qa-plan` before `/story-readiness` if a fuller set is wanted.

- **TC-1 (AC-1)**: boot as story 018's `before_each` does. Build the expected array by walking `BootStages.COLLECT_ORDER` over `services.get(name)`; assert its size equals `get("_writers").size()` and each pair `is_same`. Assert the expected array is exactly `[heroes.save_writer()]` today. Assert `BootStages.COLLECT_ORDER == _COLLECT_ORDER`. Assert the sink's fault count is 0.
- **TC-2 (AC-2)**: read `field_table().keys()`; assert each is a key of `_KINDS` and each `_KINDS` key is in the table. For each `"collected"` entry, assert its owner field is set, on `COLLECT_ORDER`, and its writer is in the array. Walk `Services.get_property_list()`: every object with `save_writer()` is named on `COLLECT_ORDER`; every object with `register_fields()` is the owner of some `_KINDS` entry.
- **TC-3 (empty slots)**: for each `_EMPTY_SLOTS` name, assert its field is null, undeclared, or has no `save_writer()`.
- **Seen failing first**: the `COLLECT_ORDER` test fails on a script error before the constant exists. After green, break each on purpose and restore it (in a throwaway copy of the suite where the break is in the test, as story 018 did; in `src/` only when no verify run is in progress): (a) two entries of `BootStages.COLLECT_ORDER` swapped: AC-1's order equality fails; (b) `heroes` left out of `_save_writers`' walk: AC-1 fails on a missing writer, and AC-2 fails on the collected kind `hero`; (c) `hero` taken off `_KINDS`: AC-2 fails naming `hero`; (d) `world` moved to `"collected"` in `_KINDS`: AC-2 fails, `world` is not on `COLLECT_ORDER`; (e) `heroes` added to `_EMPTY_SLOTS`: TC-3 fails, `heroes` has a writer.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_whole_game_boot_test.gd`, extended, passing under `bash tests/run.sh app_whole_game_boot` alone (exit 0, no leak at exit) and under `bash tests/run.sh integration/app`; `bash tools/ci/spine_check.sh .` exit 0. Nothing player-observable changes, so no screenshot is owed.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on (this epic): `production/epics/boot-and-composition-root/story-018-whole-game-boot-test.md` (Done: the suite this extends)
- Depends on (other epics): `production/epics/save-and-load/story-001-collect-step-and-bind-places.md` (Complete: `SaveAndLoad`, stage 10 (a), `_save_writers`); `production/epics/heroes-and-party/story-019-saved-hero-records.md` (Complete: `register_fields`, `save_writer`) and `story-022-the-build-in-new-game-load-and-try-again.md` (Done: `hero` registered at Boot); `production/epics/world-structure-and-loading/story-014-store-collect-and-place-tasks.md` (Complete: kind `world`, written through)
- Unlocks: every later saving module's App story (Game flow's play time, Movement, Conditions, and the three empty slots when they save): each adds its `Services` field, takes its name off `_EMPTY_SLOTS` and its kind onto `_KINDS`, and this suite then checks its writer's place with no edit to `_save_writers`

---

## Technical director decisions (2026-12-14, at writing)

1. **One story, both halves of the clause.** "Has its writer in the array" (AC-2, from the store's side) and "in order" (AC-1, from App's side) fail for different mistakes, so both are tested, but they are one Validation 13 clause and one suite change.
2. **The order becomes `BootStages.COLLECT_ORDER`.** With one writer, the booted array cannot show an order mistake. Naming the order once in App, and checking that constant against Decision 6, makes the order testable now and removes the per-story edit of `_save_writers` that save-and-load story 001's default ruling relied on. The array App hands is unchanged.
3. **No read on `SaveAndLoad`.** Save-and-load story 001 settled reading `_writers` through `get` for tests; adding a read is ADR-0005's to list, not this story's.
4. **The kind map is the "collected kind" test.** Validation 13 does not say how a test tells a collected kind from a written-through one, and the store does not record it (ADR-0003's state classes are KEPT, REST and UNLOAD, not collect or write-through). A named map, which only changes by decision, is the same device story 018 uses for its null lists.
