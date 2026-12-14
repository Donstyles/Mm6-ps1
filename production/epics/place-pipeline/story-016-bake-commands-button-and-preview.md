# Story 016: `bake_all.gd` bakes every place one process each and kills a stuck one, and the layout root's button bakes and reloads a preview that is never saved

> **Epic**: Place pipeline
> **Status**: Complete (automated half; the owner's-loop criterion stays open until the owner runs it)
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

Decision 4's first way in. `bake_all.gd` starts a process per place with `OS.create_process` and stops it with `OS.kill` past its limit (a failed headless script keeps running); the **Bake this place** `@export_tool_button` runs the same process and reloads the preview. Nothing the owner runs needs bash.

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

- [x] **GIVEN** two fixture places, one that sleeps past the limit, **WHEN** `bake_all.gd` runs, **THEN** the good place is baked, the stuck process is killed, and the run exits nonzero naming it.
- [x] **GIVEN** a `PlaceLayoutRoot` in a tree, **WHEN** its bake callable runs, **THEN** a bake process is started, and when it ends the baked cells are instanced under the root with no `owner`; packing the layout holds none.
- [ ] **GIVEN** the owner's loop (open layout, see preview, move a landmark, Bake this place, see it in the next run), **THEN** it is run on the owner's machine and written in `production/qa/evidence/place-pipeline-story-016-owners-loop/owner-loop.md`.

---

## Implementation Notes

- The editor cannot be driven by the agents: the owner's loop line stays open until the owner has run it; the story's automated half passes without it.

---

## Out of Scope

- Apply marks (019).

---

## Files

- `tools/bake_all.gd`
- `tools/place/layout/place_layout_root.gd`
- `tests/integration/places/place_bake_commands_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_bake_commands_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Created and passing, 2026-12-14, Godot 4.7.2 headless. `bash tests/run.sh place_bake_commands`: 13 passed, 0 failed, exit 0 (about 20 s: each bake is a real engine process). `bash tests/run.sh places`: 213 passed, 18 suites, exit 0. `bash tests/run.sh world`: 601 passed, 66 suites, exit 0. `bash tests/run.sh place_`: 294 passed, 0 failed, but exit 3 from objects leaked at exit (128 objects, 80 resources). The same run with this story's suite moved out also exits 3 (281 passed, 28 suites), so the leak was there before this story. `tools/ci/spine_check.sh .` and `render_check.sh .` exit 0; `part_id_check.sh` 0 refused. No bake process was left running after any run (checked with `pgrep`).

**Files**: new `tools/bake_all.gd` (the command); `tools/place/bake/bake_run.gd` (`PlaceBakeRun`: one bake as its own process, shared by the command and the button); `tools/place/data/place_run_knobs.json` (`bake_limit_seconds` 600, `poll_msec` 100; bake-only, ruling 15); `tools/place/layout/place_layout_root.gd` (the button, `reload_preview`, `is_baking`, `bake_pid`, `cancel_bake`, `last_bake`, the not-saved `bake_sources`, `bake_out` and `bake_limit_seconds`); `tests/integration/places/place_bake_commands_test.gd` (13 tests); fixtures `tests/fixtures/places/fixture_small/` (an 8 m walled square that bakes in about 2 s) and `fixture_stuck/` (its script sleeps 20 s, then fails by asking for a missing mark).

**Built**: `bake_all.gd` takes `--places-root`, `--places a,b`, `--out-root` and `--limit`; with none it bakes every folder of `assets/places/` holding a `layout.tscn`, in name order, one process at a time, each place's report printed through, then one line a place and `bake_all: N of M places baked` (exit 0) or `bake_all: N of M places failed: <names>` (exit 1). A named place with no layout, or a bad option, fails before anything is baked. The button starts the same process with the running engine (the editor's own binary), polls it in `_process` (no signal), kills it past its limit, pushes a warning naming the place on a failure or a kill, and on success frees the old preview and instances every cell's `cell.scn` and every part's scene at its `rest_transform`, read fresh from disk (`CACHE_MODE_REPLACE_DEEP`), as internal children with no owner. When the layout opens in the editor (`_ready` under `Engine.is_editor_hint()`) the preview is loaded from the last bake. A root freed while baking kills its process; a second press while baking starts nothing.

**Engine behaviour measured on 4.7.2 (Linux)**, since `docs/engine-reference/godot/` does not cover these calls: `OS.create_process` gives a pid and the child inherits standard output; `OS.get_process_exit_code` gives the child's own exit code (3 for `exit 3`) once `OS.is_process_running` is false, also without polling first; `OS.kill` returns OK and reaps the child, after which `is_process_running` and `get_process_exit_code` each print an engine `ERROR:` ("does not exist or is not a child of the calling process"), so `PlaceBakeRun` never asks after a kill; a missing executable still gives a pid, which ends nonzero; `ResourceLoader.CACHE_MODE_REPLACE_DEEP` exists (value 4). Not measured: Windows and macOS.

- Seen failing (tests first): the suite did not load (`Parse Error: Could not find type "PlaceBakeRun"`, exit 3) before any code existed.
- Deliberate break 1: `PlaceBakeRun.poll` never killed past the limit. `test_a_run_past_its_limit_is_killed_and_no_process_is_left` failed (`line 93: killed at its limit expected 4, got 1`), as did `test_bake_all_bakes_the_good_place_kills_the_stuck_one_and_exits_nonzero_naming_it` (`line 44: the stuck place is named as killed`) and `test_the_bake_button_on_a_stuck_bake_kills_it_past_its_limit_and_keeps_the_preview` (`line 193: named as killed: 'fixture_stuck' baked in 20.6 s`). Restored. (That run also showed the stuck fixture, once woken, baked an empty place without error; it now fails by asking for a missing mark.)
- Deliberate break 2: `reload_preview` set each cell node's `owner` to the root. `test_the_bake_button_starts_a_bake_and_instances_the_baked_cells_with_no_owner_and_packing_holds_none` failed (`line 174: with no owner`; `line 179: packing holds the root and its one mark, no preview expected 2, got 6`). Restored.
- Deliberate break 3: `bake_all.gd` exited 0 when a place failed. `test_bake_all_bakes_the_good_place_kills_the_stuck_one_and_exits_nonzero_naming_it` failed (`line 40: a nonzero exit`). Restored: 13 passed.
- Output seen: `bake_all: 'fixture_small' baked in 1.8 s`, `bake_all: 'fixture_stuck' killed after 4.0 s, past its limit of 4.0 s (process 3234)`, `bake_all: 1 of 2 places failed: fixture_stuck`, exit 1.

**Open**: criterion 3, the owner's loop on the owner's machine, written in `production/qa/evidence/place-pipeline-story-016-owners-loop/owner-loop.md`. It needs a real place (story 017's `gate_court`). The steps for the owner: open `assets/places/gate_court/layout.tscn` in Godot; the last bake is drawn under the marks; drag a landmark mark, save the scene (Ctrl+S); select the root and press **Bake this place** in the inspector; when the preview redraws, run the game and see the change; also run `godot --headless --path . -s res://tools/bake_all.gd` from a terminal.


Lead rulings needed:
- Lead ruling needed: `tools/bake_all.gd` is outside `tools/place/`. The story and ADR-0001 Decision 4 name that path, so it was written there, beside `tools/bake_place.gd`.
- Lead ruling needed: `bake_mesh.res` (story 007 ruling 2) still needs an export filter, and `assets/baked/` is not in `.gitignore` though ADR-0001 calls it build output that is not committed. Both files are outside this story's folders; the devops-engineer or the release checklist adds `assets/baked/*/bake_mesh.res` to the export's exclude filter and `assets/baked/` to `.gitignore`.
- Lead ruling needed: `bake_all.gd` bakes one place at a time, in name order. Parallel bakes would be quicker once there are many places; one at a time keeps each report readable and each place's Jolt run alone.
- Lead ruling needed: the button's feedback is the redrawn preview on success, and a pushed warning naming the place and `report.txt` on a failure or a kill. A success prints nothing, because tool code here does not print. The editor has no progress bar.
- Lead ruling needed: the button bakes the saved layout file. It does not save the open scene first, since `EditorInterface` is not reachable from a script the bake also loads. The owner saves (Ctrl+S) before pressing, as ADR-0001's "What the owner can do" already says.
- Lead ruling needed: the preview is read with `CACHE_MODE_REPLACE_DEEP`, so a rebake's new files are drawn. That also re-reads, in place, the project shaders the cells' materials name. The other way, `CACHE_MODE_IGNORE_DEEP`, would make a copy of each shader for each cell.
- Lead ruling needed: `bake_limit_seconds` defaults to 600 s, in `tools/place/data/place_run_knobs.json`. Tune it once `gate_court`'s bake time is known.
- Lead ruling needed: the killed-process check reads `/proc/<pid>`, so it runs on Linux only (CI). On another system the check is skipped and the rest of the test still runs.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-004-layout-nodes-and-reader.md`
- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Unlocks: `story-017-gate-court-baked-and-walked.md`, `story-019-apply-marks-and-marking-mode.md`

## Lead rulings (2026-12-14, after build)

1. `tools/bake_all.gd` sits beside `tools/bake_place.gd`, as ADR-0001 Decision 4 names. Accepted.
2. `assets/baked/` stays out of git and `bake_mesh.res` out of exports, as ADR-0001 says. Nothing is baked into `assets/baked/` yet, so the `.gitignore` line, the export exclude filter and the CI step that bakes before the tests land together with story 017, the first real baked place (story 017 carries this).
3. One place at a time in name order. Parallel bakes are a later tuning once there are several places.
4. No message on success (the preview redraws); a warning naming the place and `report.txt` on failure or kill. Accepted.
5. The button bakes the saved layout; the owner saves before pressing. Accepted; the owner's loop steps say so.
6. `CACHE_MODE_REPLACE_DEEP` for the preview. Accepted.
7. `bake_limit_seconds` 600 until gate court's bake time is known (story 017 retunes it).
8. The `/proc` killed-process check is Linux-only (CI); skipped elsewhere. Accepted.
9. `bash tests/run.sh place_` still exits 3 from a test-process leak at exit (the full run is clean). Logged with 029b ruling 3's place-bake cycle as one tech-debt item for the next story that touches `place_bake.gd`.

Status: Complete (the owner's loop, criterion 3, opens with story 017's gate court).
