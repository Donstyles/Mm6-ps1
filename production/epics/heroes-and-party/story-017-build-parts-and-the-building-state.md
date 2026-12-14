# Story 017: Build parts run in Decision 9's order inside the building step, modifiers added while Building take effect silently at the end, and every call the States table bars in No party and Building is refused

> **Epic**: Heroes and party
> **Status**: Complete
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 20 and the States table: while Building, records are filled and sources add modifiers (gear, conditions); nothing is announced about the heroes or the party and no pool is cut; "raise natural" is accepted silently; the three pool calls, "restore hero" and "restore party" are refused. In No party every call about heroes or the party but "begin building" is refused; creature-bearer calls are accepted in every state. ADR-0018 Decision 9: step 2 runs each bound `PartyBuildPart` in the order App binds them (modifier sources first: Hits' starting kit; then Conditions; then granting systems), each part's `rebuild_party(store, from_save)` may call `PartyStats.apply` and `ConditionLayer.grant_immunity`; Guideline 9 fixes where a new part goes.

**GDD**: `design/gdd/heroes-and-party.md`, rule 20; States and Transitions; Edge Cases ("a modifier added while Building"; "a modifier added while there is no party"); AC-28 (No-party and Building halves), AC-22 (the +2 Grit during building, new-game form).
**Requirement**: `TR-party-015`, `TR-party-005` (refused while Building or No party)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 9; Key Interfaces `bind_build_parts`, `PartyBuildPart`; Guideline 9; Validation 11); ADR-0005: State and dependency injection (Decision 5)
**ADR Decision Summary**: One task in a fixed order; parts are App's to order; `party_ready` is the last announcement of the build.
**ADR Version**: ADR-0018 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `bind_build_parts(parts: Array[PartyBuildPart])`: callers build a typed array (P1).

**Control Manifest Rules (Core, Heroes and party)**:
- Required: build parts are bound in order: modifier sources, Conditions, granting systems. (ADR-0018 D9, G9)
- Required: `bind_*` calls are made once, by App. (ADR-0005 D2)

---

## Acceptance Criteria

- [x] **GIVEN** three `RecordingBuildPart`s bound as [source, conditions, granter], **WHEN** `build_task(false)` runs, **THEN** each part's `rebuild_party(store, false)` ran once, in that order, after the records were filled and before step 3, and `party_ready` is the last announcement and the only one about heroes or the party. (Validation 11, new-game form)
- [x] **GIVEN** a part that adds +2 Grit to the Warden during the build, **WHEN** building ends, **THEN** the Warden's limit is 116 and health is 116 (an unset pool is filled to the limit at the end) and nothing but `party_ready` was announced. (AC-22, new-game form)
- [x] **GIVEN** No party, **WHEN** `change_health`, `change_mana`, `spend_mana`, a modifier on a hero or on the party, `raise_natural`, `restore_hero` or `restore_party` is called, **THEN** each is refused (`no_party`) with nothing changed or announced. (AC-28)
- [x] **GIVEN** Building (a part calling in from `rebuild_party`), **WHEN** `change_health`, `restore_hero` or `restore_party` is called, **THEN** each is refused (`building`); **WHEN** `raise_natural` with 2 is called on a natural value of 12, **THEN** it becomes 14 and nothing is announced. (AC-28)
- [x] **GIVEN** `bind_build_parts` called a second time, or with a null part, **THEN** one fault and the first binding is kept.

---

## Implementation Notes

- Step 2 runs one part per slice (ADR-0004: Loading runs a bounded slice a frame).
- During Building, `apply` changes the book but makes no burst; story 008's comparison of finals before and after is skipped; step 3 recomputes everything once.
- The store handed to parts is the `WorldState` (for reads); for a new game H&P passes the store App gave it (story 021) and `from_save` false.
- Hits' starting kit part and Conditions' part are their epics' (`hits.build_part()`, `conditions.build_part()`); this story tests with `RecordingBuildPart` only.

---

## Out of Scope

- Building from a save (story 020); App's `bind_build_parts` line (story 022).

---

## Files

- `src/party/party_build_task.gd` (step 2), `src/party/heroes_and_party.gd` (`bind_build_parts`, state refusals, silent apply while Building)
- `tests/unit/party/party_build_parts_test.gd`, `tests/unit/party/party_states_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a part whose `apply` is refused (a bad modifier) does not stop the build; the refusal is reported (rule 20's restored-condition case, ADR-0018 D9); a creature bearer's change during Building is announced as `stat_changed` (rule 12a; story 015 covers it).

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: both unit tests passing under `bash tests/run.sh`.
**Status**: [x] Created and passing (`party_build_parts_test.gd` 11 tests, `party_states_test.gd` 3 tests)

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-005-the-first-party-built-from-new.md`, `story-008-a-list-applied-whole-or-not-at-all.md`, `story-011-pools-change-and-spend.md`, `story-016-restore-hero-and-restore-party.md`
- Unlocks: `story-020-the-party-built-from-a-save.md`, `story-022-the-build-in-new-game-load-and-try-again.md`

## Builder notes (2026-12-14, gameplay-programmer)

Built: `HeroesAndParty.bind_build_parts(parts)` (ADR-0018 Key Interfaces, `-> void`), the module's `_parts`, `_parts_bound` and `_store` (null until story 019's `register_fields`, epic lead ruling 3); `PartyBuildTask` gains step 2 (`_Step.PARTS`): `_init` takes the parts (its own copy) and the store as two trailing parameters with defaults, and runs one part's `rebuild_party(store, from_save)` a slice, in bind order, between step 1 and step 3. The refusals in No party and Building were already in place from stories 006, 008, 010, 011 and 016; this story tests them whole. New suites `tests/unit/party/party_build_parts_test.gd` (11) and `tests/unit/party/party_states_test.gd` (3).

Decisions made under the owner's standing approval (each may be struck):

1. **The store handed to parts** is the module's `_store`, null today: no `register_fields` exists until story 019, which sets it from the `WorldState` App hands (epic lead ruling 3). The first test asserts the null and says so; story 019 or 020 should change that line to the store it registered.
2. **The task keeps a copy** of the bound parts and the store, taken when `build_task` makes it, and the module keeps its own copy of the array handed to `bind_build_parts` (tested: appending to the caller's array afterwards binds nothing). No script cycle: the task names `PartyBuildPart` and `WorldState`, neither of which names the module.
3. **Binding**: a list holding a null part is refused whole with one fault and binds nothing, so a later good call may still bind (tested); once a binding is taken (an empty list included, App binding no parts) any further call is one fault and the first is kept. No announcing check on `bind_build_parts` (a Boot-stage call made before any burst can exist).
4. **Slices**: step 1, one slice per part, step 3; with no parts the build is two slices as before. `PartyRig.SLICE_LIMIT` (16) covers the tests' three parts.
5. **A part whose `apply` is refused** (QA edge case): the build goes on and the next part runs; the refusal is reported through the part's own `ChangeAnswer` (only `bearer_full` is also a fault at H&P, story 006 decision 6). Reporting a dropped restored condition is Conditions' (ADR-0018 D9).
6. **Abandoning between parts** goes back to No party, silent, and no later part runs (tested). A second build after a drop runs every part again.
7. **Refusal words in No party**: the pool calls answer `no_party` (no fault, story 011 decision 1); `apply` answers `no_party` for a hero and for the party bearer; `raise_natural` answers 0 with one fault ("no hero in slot N while there is no party"); the restores one fault naming `no_party` (story 016). Building: `change_health`/`change_mana` answer `building`, `spend_mana` false, the restores one fault naming `building`; `raise_natural` 12 to 14, silent.
8. Calls made "from a part" in the tests run from a `RecordingBuildPart.on_rebuild` that is a Callable to a method of the suite (held by object id), with the rig kept in a suite member: a lambda capturing the rig would make module, part and rig hold each other and leak at exit.

Deliberate breaks (each seen failing, then restored from a copy): parts run last first (4 fail); every part run inside step 1's slice instead of one a slice (2 fail: the slice test and the abandon test); `apply` announcing while Building (AC-22 fails); the pool calls open in No party (the No-party test fails); `raise_natural` announcing while Building (the Building test fails); a second bind replacing the first (1 fails); a null part bound (2 fail).

Test runs (2026-12-14): `bash tests/run.sh party` 376 passed, 0 failed, 23 suites; `movement` 251 passed; `hits` 359 passed; `app` 211 passed, 0 failed; `bash tools/ci/spine_check.sh .` exit 0. `godot --headless --path . --import --quit` run for the two suites' `.uid` files (no new `class_name`).

Lead ruling needed: none blocking. App's `bind_build_parts([hits.build_part(), conditions.build_part()])` line stays with story 022 (Out of Scope).

## Lead rulings (2026-12-14, after build)

1. The builder's decisions are accepted as recorded in Builder notes. (016) `restore_hero` takes a slot, so a creature is refused `bad_slot` and the `hero_call_refusal` routing lives in story 018's receiver. (018) A negative `take_harm` amount is refused in the adapter with one fault.
2. (017) Story 019 or 020 changes the build-parts test's null-store assertion once `register_fields` sets the store.

Status: Complete.
