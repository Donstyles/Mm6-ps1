# Story 029: The size classes are read from `world_nav_classes.json` (every radius and height a whole number of 0.125 m, or the file is refused), and `class_for` picks the smallest class that fits

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Core (`src/core/nav_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Navigation's size classes as shipped design data. The bake (place pipeline story 013) bakes one mesh per class and reads its classes from a stand-in (`tools/place/data/place_nav_knobs.json`) until this story ships the real file; the manifest keeps a copy checked at Boot with `NavClass.same_list`. This story ships `assets/data/world/world_nav_classes.json`, its schema with the 0.125 m row check, and `class_for`. It reuses ADR-0001's `NavClass` record (`src/world/place_data/nav_class.gd`); it does not make another.

**GDD**: `docs/architecture/architecture.md` (§ 6.7). Platform module, no system GDD; creature-behaviour rule 23.
**Requirement**: none of this module's own. Serves `TR-behaviour-008` (paths per body size).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0007: Data, configuration and text; ADR-0001: How places are made
**ADR Decision Summary**: ADR-0010 Decision 12: classes in `assets/data/world/world_nav_classes.json` (ADR-0001's `NavClass`): `small` r 0.375 h 2.0; `medium` 0.625 / 2.5; `large` 1.0 / 3.5; `huge` 1.5 / 4.5; every class climb 0.375, slope 40. Radius and height are whole multiples of 0.125: a row check, `x / 0.125 == floor(x / 0.125)`, that refuses the file (ADR-0007). A creature paths with the smallest class at least its radius and height; one larger than every class is refused at data read unless it never paths. Key Interfaces: `NavQuery.class_for(radius, height) -> int`, -1 when none fits. Validation 13: `class_for` boundaries. ADR-0007: sealed rows, a file refused whole stops Boot. ADR-0001 Decision 15: `NavClass` fields `name`, `agent_radius`, `agent_height`, `agent_max_climb`, `agent_max_slope`.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14); ADR-0007 2026-12-12; ADR-0001 2026-12-12 (accepted 2026-12-14)
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0010's rating; this story names no engine API)
**Engine Notes**: none (data and arithmetic).

**Control Manifest Rules (Core, World queries; Data)**:
- Required: paths come from `NavQuery` within the 3x3 cell window. (ADR-0010 D12)
- Required: gameplay values are data-driven; a shipped-data fault refuses the file. (ADR-0007)

---

## Acceptance Criteria

*From ADR-0010 Decision 12 and Validation 13.*

- [ ] **GIVEN** the shipped `assets/data/world/world_nav_classes.json`, **WHEN** it is read through the world schema, **THEN** it holds exactly four rows in this order: `small` 0.375 / 2.0, `medium` 0.625 / 2.5, `large` 1.0 / 3.5, `huge` 1.5 / 4.5, each `agent_max_climb` 0.375 and `agent_max_slope` 40, as `NavClass` records, and `NavClass.same_list` of them and of the bake's stand-in list is true.
- [ ] **GIVEN** a test copy with one radius 0.3 (or one height 2.1, or one climb 0.4), **THEN** the file is refused whole with one fault naming the row and the field; **GIVEN** a row missing a field or with an unknown field, a repeated name, or no rows, **THEN** refused likewise; **GIVEN** a list not strictly increasing in both radius and height, **THEN** refused.
- [ ] **GIVEN** the four shipped classes, **WHEN** `NavClasses.class_for` is asked, **THEN** (0.375, 2.0) is 0; (0.4, 1.8), the party's size, is 1 (0.4 is over 0.375); (0.3, 2.01) is 1; (0.625, 2.5) is 1; (0.626, 2.5) is 2; (1.5, 4.5) is 3; (1.51, 1.0) is -1; (0.2, 4.6) is -1.

---

## Implementation Notes

- The file's rows use `NavClass`'s field names, as the bake's stand-in does, so place pipeline's switch is a path change: `{"schema": 1, "rows": [{"name", "agent_radius", "agent_height", "agent_max_climb", "agent_max_slope"}, ...]}` (the `rows` form of `world_ground_kinds.json`).
- Declared in `CollisionSchema` (the world folder's schema) as a second table beside the ground kinds, with the row check by `x / 0.125 == floor(x / 0.125)` on radius, height and climb (the climb too: the bake needs it on the same grid).
- **Producer decision (2026-12-14), technical director may revise**: the file's order is the class index, and the list must rise strictly in both radius and height, so "the smallest class that fits" is the first that fits.
- `NavClasses` (`src/core/nav_query/nav_classes.gd`) holds the sealed list and answers `class_for(radius, height) -> int` by `<=` on both; `ServerNavQuery.class_for` (story 031) and `FakeNavQuery` (story 030) answer through it.
- Coordination with place pipeline story 013 (in progress): that story keeps its stand-in until this one is Complete, then switches `tools/place/bake/nav_bake.gd` to read this file (its own follow-up, noted in its Lead ruling 1). This story does not edit `tools/`.

---

## Out of Scope

- A creature too large refused at data read (the roster's data check, using `class_for` -1). The Boot check of the manifest's copy against this file (ADR-0008 Decision 11; world structure). `NavQuery` and `PathQueue`: stories 030 to 032.

---

## Files

- `assets/data/world/world_nav_classes.json` (new)
- `src/core/world_query/collision_schema.gd` (the table)
- `src/core/nav_query/nav_classes.gd` (new)
- `tests/unit/nav_query/nav_query_classes_test.gd` (new)
- `tests/integration/data/world_nav_classes_shipped_test.gd` (new)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: exact class sizes (fit), just over (next class), larger than all (-1), a height alone too large, each refused-file form.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: both tests, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-001-collision-knobs-checked-at-load.md` (Complete)
- Unlocks: owed story 030 (`PathQueue`, `FakeNavQuery`); place pipeline story 013's switch from its stand-in
