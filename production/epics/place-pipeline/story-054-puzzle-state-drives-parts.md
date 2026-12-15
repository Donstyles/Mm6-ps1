# Story 054: At run time a puzzle's state moves its parts through their poses, a lever opens `gate_court`'s gate, and the solver's solution reaches the goal

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

A pure evaluator `PuzzleState` over `PuzzleInfo` (no node, no singleton) and a stand-in owner that calls `PartMover.move_part` toward a pose at the part's speed each frame; blocked parts go back to their frame-start transform (ADR-0010 Decision 6 step 4). System 14 (Shortcuts and mechanisms) has no GDD and is provisional owner of parts: this story builds only what the pipeline needs to prove its data, and system 14's design replaces the stand-in. `gate_court` gains a lever on its walkway that opens its gate from inside (a far-side gate: barred from the road).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13; ADR-0004 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** `gate_court` with its puzzle, **WHEN** the scripted walker throws the lever, **THEN** the gate part moves to `open` over the data's time, the walker passes it, and the bake's solver and this run agree on the solution.
- [ ] **GIVEN** a rider on a lift and a rotating bridge, **THEN** they are carried and turned, and a part blocked by a body returns to its frame-start transform and reports the block.
- [ ] **GIVEN** a plate with `hold`, **THEN** the part returns to rest the frame after the load leaves.
- [ ] **GIVEN** the evaluator, **THEN** it allocates nothing per frame in a frame with no change.

---

## Implementation Notes

- Waits on world-queries' `PartMover` and riding stories (005 is written; riding in `CylinderWalker` is owed 016 onward).

---

## Out of Scope

- Interaction input (the lever's use key): Interaction system, not designed.

---

## Files

- `src/gameplay/mechanisms/puzzle_state.gd, puzzle_runner.gd`
- `tools/places/gate_court/place.gd, assets/places/gate_court/layout.tscn`
- `tests/integration/places/puzzle_runtime_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/puzzle_runtime_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-050-lifts-doors-rotating-bridges.md`
- Depends on: `production/epics/place-pipeline/story-051-plates-levers-counterweights.md`
- Depends on: `production/epics/place-pipeline/story-052-puzzle-declaration-in-the-place-script.md`
- Depends on: `production/epics/place-pipeline/story-053-puzzle-solvable-and-never-stuck.md`
- Unlocks: `story-055-puzzle-state-in-the-save.md`, `story-060-high-burg-baked-and-walked.md`, `story-062-sunken-temple-baked-and-walked.md`

## Lead rulings (2026-12-15, at start)

1. **Names.** Story 052 took `PuzzleState` for a declared variable, so the evaluator is `PuzzleEval` (`src/gameplay/mechanisms/puzzle_eval.gd`) and the stand-in owner `PuzzleRunner` (`puzzle_runner.gd` beside it). Both are plain objects handed what they need (dependency injection): no node, no singleton, no autoload.
2. **One set of rules, so the bake and the run agree.** `PuzzleEval` owns firing: `arrive(element, pose)` reads conditions against the variables as they stood when the trigger arrived, applies matching rules in call order, makes followers follow their partners and stops at `EVENTS_MAX` (story 053 ruling 11). `PlacePuzzleSolve` fires through `PuzzleEval` instead of its own copy (`tools/` may use `src/`, never the reverse); story 053's tests stay green and unchanged. Values and targets are kept as indices in packed arrays made once, so a frame with no change allocates nothing (criterion 4, counted with `Performance.OBJECT_COUNT` as `place_drawing_follows_table_test` does).
3. **Time is data.** `PlacePart` gains `move_seconds: float` (the time for a full move between two poses), set by the kit piece from its knobs at bake and saved in the manifest; the runner moves a part along `pose_between` by `delta / move_seconds` each frame through `PartMover.move_part`, in step 1 of `w4_bodies`, and in step 4 puts a part whose `take_blocked` answers true back to `frame_start_xform` and reports the block (a list the test reads; no print).
4. **Triggers at run time.** A lever is thrown by `runner.use(trigger_id)` (interaction input is out of scope; the test calls it). A plate is loaded while a body stands on its part (read from what the walker stands on, as riding reads it); `hold` goes `down` while loaded and starts back to `rest` the frame after the load leaves (criterion 3).
5. **`gate_court`.** The portcullis part gains poses `rest` (shut) and `open` (raised to clear the passage's height plus the body's), `open_poses` `[open]` and its `move_seconds`; a lever on the inside walkway; a puzzle `gate_court/puzzle/gate` (gate `shut`/`open`; lever `on` opens it, `off` shuts it; goal gate `open`); every new id listed live in `ids.txt`. The bake's solver must pass it. If the `start` mark is outside the gate (on the road), the lever cannot be reached and the bake will say so: then move `start` inside the court only if story 017's walk tests still hold, else hand back and I rule.
6. **The walk (criterion 1).** A scripted walker reaches the lever's `use_spot`, calls `use`, waits while the gate rises over `move_seconds`, and walks through the passage. The test compares the run's steps with the solver's reported solution.
7. **Riders (criterion 2)** are proved in-process with kit lift and rotating bridge parts and the real `CylinderWalker`, plus one part blocked by a body.
8. **Evidence.** Story type Integration, and the gate is player-observable: retain a screenshot of `gate_court` with the lever thrown and the gate open in `production/qa/evidence/` (`.claude/docs/run-and-observe.md`), and look at it before handing back.
