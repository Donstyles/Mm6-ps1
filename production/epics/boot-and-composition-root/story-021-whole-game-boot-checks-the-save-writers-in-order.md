# Story 021: The whole-game Boot test checks Save and load's writers: every module that registered a collected kind has its writer in Save and load's array, in the fixed order, and nothing else is there

> **Epic**: Boot, state and the composition root
> **Status**: Done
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

- [x] **AC-1 The writers, in order, and nothing else.** **GIVEN** App booted headless as story 018's suite boots it (a pre-filled `ManualClockSource` with its `clock_view` and `clock_writer`, a `RecordingLogSink`, a `MemoryDataSource` holding the shipped data and text, a throwaway `user://`), **WHEN** Title is on top, **THEN** Save and load's writers equal, element by element by `is_same`, the `save_writer()` of each owner in `BootStages.COLLECT_ORDER` whose `Services` field is set and has `save_writer()`, in that order: no writer missing, none extra, none twice. At this milestone that is Heroes and party's writer alone, and the test says so by name; **AND** `BootStages.COLLECT_ORDER` equals the test's own copy of ADR-0005 Decision 6's order as field names, `[game_flow, movement, hero_actions, conditions, creatures, roster, heroes]`; **AND** no fault is logged.
- [x] **AC-2 Every registration is decided.** **GIVEN** that boot, **THEN** every kind in `services.world_state.field_table()` is on the test's named kind map, each kind with its owner and its way into the store: `chance` (App, new-game writer only), `world` (`world`, written through, ADR-0008 Decision 9), `hero` (`heroes`, collected). A kind on no map fails, naming it; a map entry the store does not hold fails too (the map only matches). For each collected kind, its owner's `Services` field is set, is on `BootStages.COLLECT_ORDER`, and its `save_writer()` is in Save and load's array; **AND** every object field of `Services` that has `save_writer()` is on `BootStages.COLLECT_ORDER`, and every object field that has `register_fields()` owns at least one kind on the map. A field that saves but is on no list fails, naming it.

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

**Status**: [x] `tests/integration/app/app_whole_game_boot_test.gd`, extended from 8 to 13 tests, passing alone (exit 0, no leak at exit) and under `bash tests/run.sh integration/app`; `bash tools/ci/spine_check.sh .` exit 0 (2026-12-14; see Builder notes)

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


## Builder notes (2026-12-14, builder)

**Built.** `src/app/boot_stages.gd`: new `BootStages.COLLECT_ORDER` (`Array[StringName]`, ADR-0005 Decision 6's order as `Services` field names, with the doc comment the story gives); `_save_writers` now walks it, reading each owner with `services.get(field)` and keeping the two skips (null or undeclared field, no `save_writer()`). Its comment drops the per-field list. No behaviour change: the booted array is Heroes and party's one writer, as before.

`tests/integration/app/app_whole_game_boot_test.gd`: five new tests beside story 018's eight, and the named lists `_COLLECT_ORDER`, `_KINDS` (kind to `[owner, way]`, a one-line reason each as a comment) and `_EMPTY_SLOTS` (name to reason).
- `test_collect_order_equals_decision_six`: `BootStages.COLLECT_ORDER == _COLLECT_ORDER` (AC-1).
- `test_save_and_load_holds_each_collect_order_writer_in_order_and_nothing_else`: `get("_writers")` against the walk of `COLLECT_ORDER`, size and each pair by `is_same`, no writer twice, the expected array is Heroes and party's writer alone, no fault (AC-1, TC-1).
- `test_every_registered_kind_is_on_the_kind_map_with_its_way_into_the_store`: every `field_table()` kind on `_KINDS` and the reverse; each way is one of the three; for each collected kind the owner is set, on `COLLECT_ORDER`, has `save_writer()`, and that writer is in the array; no fault (AC-2, TC-2).
- `test_every_field_that_saves_or_registers_is_named`: the `Services` walk; an object with `save_writer()` must be on `COLLECT_ORDER`, one with `register_fields()` must own a kind on `_KINDS` (AC-2, TC-2).
- `test_each_empty_slot_has_no_writer_and_the_rest_are_heroes_alone`: each `_EMPTY_SLOTS` name is on the collect order and is null, undeclared or has no `save_writer()`; the collect order less the empty slots is exactly `[heroes]`, and it has a writer (TC-3).

**Seen to fail first.** Before the constant existed the suite would not load: `Parse Error: Cannot find member "COLLECT_ORDER" in base "BootStages"` (exit 3). After green, each break of TC-3's list was planted and restored. (c), (d), (e) in throwaway copies of the suite, deleted after; (a) and (b) in `src/app/boot_stages.gd`, with no verify run of the repo in progress, restored byte for byte (`cmp` against a kept copy):
- (a) `roster` and `heroes` swapped in `COLLECT_ORDER`: the order equality failed, printing both lists.
- (b) `heroes` skipped in `_save_writers`' walk: "Save and load holds 0 writers, the collect order gives 1" and "kind hero is collected but the writer of heroes is not in Save and load's array".
- (c) `hero` taken off `_KINDS`: "kind hero is on no map" and "heroes has register_fields() but owns no kind on the kind map".
- (d) `world` moved to collected: "kind world is collected but its owner world is not on COLLECT_ORDER" (and "has no save_writer()").
- (e) `heroes` added to `_EMPTY_SLOTS`: "heroes has a writer now: take it off the empty slots", and the rest list came out empty.

**Results.** `bash tests/run.sh app_whole_game_boot` 13 passed, exit 0 alone (no leak at exit). `bash tests/run.sh integration/app` 182 passed, 28 suites, exit 0. `bash tests/run.sh boot` 39 passed, 5 suites, exit 0. `bash tests/run.sh save` 102 passed, 9 suites, exit 0. `bash tools/ci/spine_check.sh .` exit 0. `bash tools/ci/render_check.sh .` exit 0. `bash tools/ci/persistence_call_check.sh .` exit 0. The whole suite was not run.

**Decisions.**
1. **Each new test boots through the suite's `_boot()`, not a `before_each`.** The Implementation Notes say "reuse the suite's boot in `before_each`", but story 018's suite has no `before_each`: each test that needs a booted App calls `_boot()`, and a `before_each` boot would boot twice in those tests and once needlessly in the two that boot nothing. The new tests call `_boot()` and `await frames(2)` as the field walk does. See question 1.
2. **App's kind `chance` has the owner `&"app"` (`_APP`).** It is no `Services` field, so the collected-kind and register checks never look it up; App's `stage_7` registers it directly through the store.
3. **The empty-slot test also holds the rest to `[heroes]`.** TC-3 asks only that each empty slot has no writer; checking that the collect order less the empty slots is exactly `[heroes]`, each with a writer, is what makes "Heroes and party's writer alone" read from the lists rather than inferred, as the Implementation Notes ask.
4. **The test relies on `save_writer()` returning the same object each call.** Heroes and party makes its writer once at construction and returns it, so the `is_same` checks hold. ADR-0005 does not say a writer must be stable. See question 2.
5. **The write guard warned** that a subagent edits an existing file (`app_whole_game_boot_test.gd`); the story and the brief name that file as the one to extend, so the edit went ahead.

**Questions for the lead.**
1. Is booting per test through `_boot()` acceptable in place of the Implementation Notes' `before_each` (decision 1)?
2. Should ADR-0005 Decision 6 or its Key Interfaces say `save_writer()` returns the same `SaveWriter` on every call (made once, as Heroes and party does), so the whole-game Boot test's `is_same` check is a rule and not a property of the one writer that exists?
3. TR-boot-015's registered text still names only the field walk, `built` and the askers; the story leaves its revision to the next `/architecture-review`. Nothing was changed in `docs/architecture/tr-registry.yaml`.

## Lead rulings (2026-12-14, at close)

1. **Each test boots itself,** as story 018's tests do. A shared `before_each` boot would boot twice in the existing tests; isolation is worth the time.
2. **`save_writer()` returns the same object on every call: that is the rule.** The `is_same` checks rest on it, and a module that built a new writer per call would hand Save and load a writer nobody else holds. The technical director adds it to ADR-0005 at its next amendment. Until then this ruling is the record, and the new tests enforce it for every writer that registers.
3. **TR-boot-015's text** waits for the next `/architecture-review`, as the story says.
