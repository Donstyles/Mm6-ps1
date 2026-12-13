# Story 005: `ids.txt` is checked for Decision 9's eight faults, a new placement id is made by rule, and a `part(` call with a built id fails CI

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

Ids are written once and kept by a list (ADR-0001 Decision 9). Saves depend on them (ADR-0003, Proposed: nothing here waits on it, the ids are this record's).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a fixture for each fault (a mark that must carry an id has none; two marks or parts share an id; an id not in the list; a retired id in use; a kind that differs; a live id with neither mark nor part; an id not starting with `<place>/`; an id containing `#`), **WHEN** the check runs, **THEN** each fixture fails naming the mark or id, and the clean fixture passes.
- [x] **GIVEN** place `gate_court`, kind `shrine`, note "Old Well, North!" and `ids.txt` holding `gate_court/shrine/old_well_north` live, **WHEN** `new_placement_id` is called, **THEN** it gives `gate_court/shrine/old_well_north_2`; an empty note gives `.../thing`; a place name with `/`, `#` or equal to `game` is refused.
- [x] **GIVEN** `part("gorge/lift/east", ...)` and `part(layout.mark_id(&"east_lift") + "/cage", ...)`, **THEN** the scan passes; a variable, a `%` format and a `str()` call in that position fail, naming file and line.

---

## Implementation Notes

- The scan reads text of `tools/places/**/*.gd`; a shell wrapper `tools/ci/part_id_check.sh` calls it, as the other CI checks do.

---

## Out of Scope

- The format step that rewrites ids on a rename (ADR-0003).

---

## Files

- `tools/place/ids/ids_list.gd, part_id_scan.gd`
- `tools/ci/part_id_check.sh`
- `tests/unit/places/place_ids_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_ids_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing, 2026-12-13: `tests/unit/places/place_ids_test.gd`, 21 tests; fixtures `tests/fixtures/places/fixture_court/ids.txt` and `tests/fixtures/places/part_ids/` (`good_place.gd`, `bad_place.gd`, read as text only).

- Code: `tools/place/ids/ids_list.gd` (`PlaceIdList`: `parse`, `read_file`, `check`, `new_placement_id`, `place_name_fault`, `line_for`), `place_id_use.gd` (`PlaceIdUse`: one present id with who carries it; `from_layout`, `from_parts`), `part_id_scan.gd` (`PartIdScan`), `part_id_check_run.gd` (the `-s` entry the wrapper starts); `tools/ci/part_id_check.sh`. `PlaceLayout` gained `marks()` and `asked_ids()` so an anchor asked through `mark_id()` must carry an id.
- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "PlaceIdUse" in the current scope.` and `Identifier "PlaceIdList" not declared` (`run.sh` exit 3).
- Deliberate break 1: the scan's mark-id form took any literal suffix, not one starting with `/`. Caught: `line 226: [...] expected 6, got 5` and `no line holds ["res://tools/places/gorge/place.gd:5:"]`. Restored.
- Deliberate break 2: `new_placement_id` skipped only live ids. Caught: `line 181: a retired id is never reused expected "gate_court/door/east_3", got "gate_court/door/east_2"`. Restored.
- Each of the eight faults has its own fixture and gives exactly one line naming the mark, part or id; the clean fixture and the committed fixture layout with its `ids.txt` pass. `ids.txt` faults (not three fields, a status other than live or retired, an id listed twice) name file and line.
- `bash tools/ci/part_id_check.sh .` exit 0 on the real tree (`tools/places/` has no place yet); `bash tools/ci/part_id_check.sh . res://tests/fixtures/places/part_ids` exit 1 naming `bad_place.gd:9`, `:11` and `:13`.
- Lead ruling needed: ADR-0001 Decision 4 says a new id's name is "the typed note's first words" without a count. Built with the first 4 words (`PlaceIdList.NAME_WORDS`), after each word is cleaned.
- Lead ruling needed: `tools/ci/part_id_check.sh` starts the engine, unlike the grep-only checks, so it is not called from `spine_check.sh` or the CI workflow yet. Which CI step runs it is for the devops-engineer.
- Checks on 2026-12-13: `bash tests/run.sh` 2056 passed, 0 failed (282 suites); `bash tests/support/selfcheck.sh` passed; `bash tools/ci/spine_check.sh .` exit 0.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Unlocks: `story-007-the-bake-process.md`, `story-015-snapping-manifest-and-report.md`, `story-017-gate-court-baked-and-walked.md`, `story-019-apply-marks-and-marking-mode.md`, `story-056-layout-generator-contract.md`

## Lead rulings (2026-12-14)

1. A new id is named from the note's first 4 words (`PlaceIdList.NAME_WORDS`). Accepted. The technical director records the figure in the next ADR-0001 revision.
2. `tools/ci/part_id_check.sh` starts the engine, so it is not part of `spine_check.sh`. It runs in CI beside the test runner, which already starts the engine. Wiring it into the CI workflow is a devops follow-up, logged in place-pipeline EPIC ruling 25.
