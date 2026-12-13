# Epic: World state and object identity

> **Layer**: Foundation
> **GDD**: design/gdd/world-state-and-object-identity.md
> **Architecture Module**: `src/persistence/world_state/` (ADR-0003's field store; `FieldWriter` per owner)
> **Milestone**: 4 (The first loop): two regions joined, saving. Stories 001 to 005, 008 and 011 are pulled forward for world-structure story 014
> **Status**: Ready (stories written 2026-12-14)
> **Unblocked 2026-12-14**: ADR-0003 Accepted (control manifest 2026-12-14.2)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-14.3
> **Stories**: 11 (all Ready): see Stories below

## Overview

World state and object identity gives every lasting thing in the kingdom a name that is its own for good and keeps what has happened to it, in one store, whether or not its area is loaded: an opened gate stays open, an emptied chest stays empty, nothing is given twice, even after the world is changed by an update (GDD Summary and Overview).

**Status: Ready.** Its store is ADR-0003's, and ADR-0003 was accepted on 2026-12-14 on the owner's standing approval, with the technical director's amendments R1 to R6 (among them: a creature's tier, piece and every other run-time number is never saved, R4; the collect covers every creature whatever its tier, R5). The control manifest lifted every "Blocked until ADR-0003" at version 2026-12-14.2. The stories below build the store as ADR-0003's Decision and Key Interfaces describe it: the field table, the value checks, the ids, the writers, `make`, the three classes, `clear()` and `loaded`, the dump, and the store at Boot stage 7.

**Requirement gap.** The GDD was approved on 2026-12-13, after the architecture review registered requirement ids; `docs/architecture/tr-registry.yaml` still holds none for this system. The stories trace to ADR-0003's Decisions and Validation Criteria and to the GDD's rules by number. `/architecture-review` should register the GDD's requirements; the stories then gain their TR ids by a one-line edit each.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0003: What a save can identify | State keyed by written ids (placed, made with `#`, `game/`); one store of records `{kind, place, kept, rest, unload}`; every field registered with one of three classes and six types, checked on set; per-owner `FieldWriter`; `make()` from kept counts; lost-on-unload cleared when a place's last cell unloads; one instance from Boot to quit, cleared and filled in place; save code names only Decision 9's members; nothing ADR-0020 works out at run time is saved | HIGH |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0008: Scene management and area loading | A whole place loads behind Loading; `PlaceRoot` swaps one `Place` node; `LeavePlaceTask` and `LoadPlaceTask`; every RID kept in one ledger and freed by hand; the store hears of a cell only at `DONE` | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone yet (see Requirement gap); see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0 registered

### Untraced Requirements

The GDD's rules are not yet registered as TR ids (Requirement gap). Each story names the GDD rules it serves.

### Requirements served (stories live in the owning epic)

These cite ADR-0003, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-movement-016, TR-party-001, TR-party-015, TR-conditions-015

## Blocked Parts

None. ADR-0003 is Accepted (2026-12-14), and the control manifest (2026-12-14.2 on) lists `src/persistence/` among the parts unblocked that day. If the owner strikes the acceptance, ADR-0003 goes back to Proposed and every story here goes back to Blocked (ADR-0003 Status).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/world-state-and-object-identity.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- The Decision 9 check (story 002) passes over `src/persistence/` on every push
- The GDD's requirements are registered in `docs/architecture/tr-registry.yaml` and the stories carry them before the epic closes

## Stories

In dependency order. Manifest Version 2026-12-14.3 on every story.

| # | Story | Type | Estimate | Status | ADR |
|---|-------|------|----------|--------|-----|
| 001 | [`StateClass` and the field table: `register`, `FieldWriter.register`, `require`](story-001-state-class-and-field-registration.md) | Logic | M | Complete | ADR-0003, ADR-0005 |
| 002 | [Save code names only Decision 9's engine members: the CI check over `src/persistence/`](story-002-persistence-barred-call-check.md) | Integration | S | Complete | ADR-0003 |
| 003 | [`set_field` checks every value: exact type, whole numbers within 2^53 or the range, finite floats and vectors](story-003-set-field-checks-every-value.md) | Logic | M | Complete | ADR-0003 |
| 004 | [Ids and records: three id forms, kind and place, `get_field`, `ids_by_kind`, `ids_in_place`](story-004-ids-records-and-reads.md) | Logic | M | Complete | ADR-0003 |
| 005 | [A writer writes only its own kinds: stored kind, foreign writers, `remove`, `set_place`, `clear_field`](story-005-a-writer-writes-only-its-own-kinds.md) | Logic | M | Complete | ADR-0003, ADR-0005 |
| 006 | [`make()` hands out ids from the maker's kept count, never used again](story-006-make-hands-out-ids-never-used-again.md) | Logic | M | Complete | ADR-0003 |
| 007 | [`rest(kinds)` clears the reset-on-rest fields of the writer's own kinds](story-007-rest-clears-reset-on-rest-fields.md) | Logic | S | Complete | ADR-0003 |
| 008 | [Cells and `unload_place`: lost-on-unload cleared only when a place's last cell unloads](story-008-cells-and-unload-place.md) | Logic | M | Complete | ADR-0003, ADR-0008 |
| 009 | [`clear()` in place and `loaded` with an empty `LoadResult`](story-009-clear-and-loaded-with-load-result.md) | Logic | S | Complete | ADR-0003, ADR-0005, ADR-0006 |
| 010 | [The canonical dump: two stores holding the same things read the same](story-010-canonical-dump.md) | Logic | S | Complete | ADR-0003 |
| 011 | [App builds the one `WorldState` at stage 7 and registers `chance` first](story-011-app-builds-the-store-at-stage-7.md) | Integration | M | Complete | ADR-0005, ADR-0003 |

Critical path to world-structure story 014: 001, 002, 003, 004, 005, 008, 011 (with boot story 006b and save-and-load story 001). Stories 006, 007, 009 and 010 are off that path and may be built in parallel once 005 lands.

Owned elsewhere, cross-referenced and not duplicated here: `CollectStep`, `SaveWriter`, `PlaceTasks` and their fakes (boot `story-006b-store-and-place-bases-and-fakes.md`); `SaveAndLoad.collect()` and `bind_places` (save-and-load `story-001-collect-step-and-bind-places.md`); the store calls from World structure (world-structure `story-014-store-collect-and-place-tasks.md`); `SaveFile`, the set-aside table, reconciliation, migration and the field-table snapshot (system 27, after its GDD).

## Producer decisions (2026-12-14)

Made under the owner's standing instruction ("I approve everything that leads to these goals"; "i auto approve everything", on the decisions page), and the coordinator's brief to ask no questions; the recommended option is taken at each point and recorded here.

1. **Scope: the in-memory store only, 11 stories.** The aim is a store a module can register with, write through and read from, cleared and counted as ADR-0003 says, and built at Boot, so world-structure story 014 can be built. `SaveFile`, the set-aside table, reconciling a save with the manifests, migration steps and the field-table snapshot are left to the save-and-load epic, since they are the file and the load (ADR-0003 Decisions 6 to 10), and system 27 owns their player-facing rules.
2. **Sizes S or M; 3 to 5 GIVEN/THEN criteria a story.** No story is L. Each criterion is a fixed fixture and one observable result, most of them ADR-0003 Validation Criteria 4, 7, 13 and 14 cut to the part the store owns.
3. **The Decision 9 check is story 002**, before any value code, so every later file in `src/persistence/` (boot 006b's two save bases and the save-and-load slice included) is born under it. ADR-0003's Migration Plan puts it at step 4; moving it earlier costs nothing and catches a barred line on its first day.
4. **The GDD's knobs are deferred.** `id_length_max`, `saved_text_max`, `fields_per_kind_max`, `made_records_max`, `lasting_records_max`, `record_bytes_planned`, `place_records_warn` and `set_aside_warn` (GDD Tuning Knobs) are not in ADR-0003, need a data file and schema (ADR-0007), and only refuse or warn; none is needed for a usable store. They get one story, written when the GDD's requirements are registered (Requirement gap). The same holds for rule 31's mark of the player's kinds, which the GDD lists as an Open Question for ADR-0003.
5. **Where the GDD and ADR-0003 differ, the stories follow ADR-0003** (it binds code) and name the difference as a Lead ruling: field defaults (GDD rule 15), removal by id alone (rule 36), closing registration after Boot (rule 36).
6. **`LoadResult` lives in this module** (story 009), since the store's `loaded` signal carries it before `SaveFile` exists.
7. **QA review applied by the producer.** The qa-lead agent was not run, per the coordinator's brief; each story's QA Test Cases point at `/qa-plan`.
8. **`production/epics/index.md` is not updated**: the brief named only this epic's folder, the boot and save-and-load epics and world-structure story 014. Its row for this epic should read "11 stories, Ready".

## Lead rulings needed (defaults written in the stories)

1. `WorldState._init(logger: Log)`, a `RefCounted` with no `teardown()` (001, 011).
2. Field defaults from the caller, not the declaration (001).
3. Registration stays open after Boot (001).
4. `require` checks the field is registered and the id is game-wide; the record's kind is checked at read (001).
5. Decision 9's check allows `Variant.Type` as a type only; save code logs only through the `logger` instance (002).
6. Decision 9's check is its own script, `tools/ci/persistence_call_check.sh`, in the same CI step (002).
7. A refused set writes a report line and logs one fault (003).
8. No `saved_text_max` check yet (003).
9. The store checks id forms on every write, by the rules written in story 004 (004).
10. A made or game-wide record's place is `&""` until `set_place` (004).
11. "Is this id in the world now" belongs to the load's reconciliation, not the store (004).
12. Add `WorldState.is_removed(id) -> bool` (005).
13. Removal is by (id, kind), as ADR-0003, not by id alone as GDD rule 36 (005).
14. `set_place` on a placed id is refused (005).
15. `make` creates an empty record of the made kind (006).
16. `make` scans records for the highest `n` per make, no index until measured (006).
17. The set-aside part of `make`'s scan comes with the set-aside table (006).
18. A `rest` naming one foreign kind is refused whole (007).
19. A record emptied by `rest` stays (007).
20. "Only fields of this class" is read per kind (008).
21. `cell_unloaded` of an uncounted cell logs one fault and clears nothing (008).
22. `LoadResult` in `src/persistence/world_state/load_result.gd` (009).
23. `clear()`'s `LoadResult` has result `EMPTY` (009).
24. `WorldState.dump() -> String`, JSON with sorted keys and Decision 2's encodings (010).
25. The `chance` writer waits in a private App field with a test seam (011).
26. `Services.save_file` is added with `SaveFile`, not now (011).

## Lead rulings (2026-12-14, on the producer's story writing)

Every "Lead ruling needed:" line in these stories is ruled at the default the producer wrote in brackets (32 lines across world-state 001 to 011, boot 006b and save-and-load 001). Where a default asks the technical director to list a call in an ADR (`WorldState.is_removed`, `places_bound`), that listing is owed at the ADR's next revision and does not hold the build. The producer's own decisions (SaveWriter in 006b, an in-memory store only, the limit knobs deferred, ADR-0003 over the GDD where they differ) are accepted.
