# Story 056: A layout generator writes marks from a seed into a layout without ever moving or deleting what the owner has done

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

The generators (towns, the burg, room graphs) write a layout the owner then moves. The bake never writes a layout (ADR-0001); a generator is a separate tool that is the layout's first writer, then add-only: `tools/place/generate/layout_writer.gd`. Lead ruling needed (EPIC).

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

- [x] **GIVEN** no layout, **THEN** a valid layout is written with every mark named, its ids in `ids.txt` as `live`, and `PlaceLayout` reads it.
- [x] **GIVEN** a layout in which a generated mark was moved and another deleted (its id retired), **WHEN** the generator runs with the same seed, **THEN** the moved mark stays where it is, the retired one is not re-added, and marks the owner never had are added.
- [x] **GIVEN** the same seed twice on no layout, **THEN** identical bytes; generated marks carry the note `generated`.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `tools/place/generate/layout_writer.gd`
- `tests/integration/places/generator_contract_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/generator_contract_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Created and passing: `tests/integration/places/generator_contract_test.gd` (4 tests); full suite 4361 passed. No criterion asks for a frame.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-004-layout-nodes-and-reader.md`
- Depends on: `production/epics/place-pipeline/story-005-ids-list-and-part-id-check.md`
- Depends on: `production/epics/place-pipeline/story-019-apply-marks-and-marking-mode.md`
- Unlocks: `story-057-town-layout-generator.md`, `story-059-vertical-burg-route-generator.md`, `story-061-dungeon-and-temple-room-graph-generator.md`

## Lead rulings (2026-12-15, at start)

1. **Not waiting on story 019.** The writer needs only the layout nodes (story 004) and the ids list (story 005); Apply marks is a different writer and stays its own story.
2. **The contract.** `PlaceLayoutWriter` (`tools/place/generate/layout_writer.gd`) takes a place name, a layout path, an `ids.txt` path and a list of wanted items (marks, lines, knobs: name, role, kind, transform or points, value), made by a generator from a seed. It never runs inside the bake.
   - No layout: it builds a `PlaceLayoutRoot` scene with every item and saves it; every mark that needs an id gets one by `PlaceIdList.new_placement_id` and is listed `live`.
   - A layout exists: **add-only**. A node the layout already has by name is left exactly as it is (moved, turned, renamed fields, anything). An item whose id is `retired` in `ids.txt` is not added again. Everything else wanted and missing is added. Nothing is ever moved, changed or deleted, and a knob's value the owner changed stays.
3. **Generated marks carry a note `generated`** (the mark's note field, or a `PlaceNote` beside it if marks have none: the builder reads `place_mark.gd` and picks the existing field).
4. **A wanted item is matched by its name**, which the generator makes stable from the seed and the item's role (never from a count that shifts when an earlier item is deleted). A deleted mark is known by its retired id; the writer keeps the name-to-id pairing in `ids.txt`'s note column if it has one, else in a sidecar the builder proposes in the hand-back. Lines and knobs have no id: a deleted line or knob is added again, and the hand-back says so.
5. **Same bytes.** The same seed on no layout writes byte-identical `layout.tscn` and `ids.txt` twice: nodes in a fixed order, no time, no random uid (if the engine writes a scene uid or unique ids into the `.tscn`, set them from a hash of the place name; check `docs/engine-reference/godot/`).
6. **Proof** uses a small test generator (a handful of marks, a line, a knob) writing under `user://`; the real generators are stories 057, 059 and 061. A run entry `tools/generate_layout.gd` (`-s`, `-- --place <name> --seed <n>`) is added only if cheap; else it comes with 057.

## Lead rulings (2026-12-15, at close)

7. **The sidecar is `generated.txt` beside `ids.txt`** (yes to the builder's proposal): one line per generated mark with an id, `<mark name> <id>`, append-only. `ids.txt` stays three fields.
8. **A missing wanted mark:** its id retired, not added; its id carried by a mark of another name (renamed), not added; its id live with no mark carrying it, or gone from `ids.txt`, added again with the same id; no pairing, a new id listed live.
9. **`write(place_name, layout_path, ids_path, items, place_seed)`**: the seed is set on the root only when the layout is new. With nothing missing no file is touched. After an add the layout is read back, and if anything the owner had reads differently the old bytes go back and the write fails.
10. **Same bytes:** sub-resource ids by `Resource.set_scene_unique_id` from a hash of place and item name; `ext_resource` ids and node `unique_id=` rewritten in the saved text from a hash (no settable API in 4.7.2); an existing layout keeps every id and its header.
11. **Follow-ups:** `tools/generate_layout.gd` comes with story 057; the read-back guard has no test; an add re-saves the scene through the engine, so lines other than `[node` and `transform` could be re-formatted if the file came from another engine version; the scene `uid=` branch is unexercised.
