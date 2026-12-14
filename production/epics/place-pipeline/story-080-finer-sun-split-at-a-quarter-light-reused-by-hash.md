# Story 080: The finer sun split at a quarter of its cost, the light reused by hash, and seconds per step in the report, with gate court's seven stills unchanged

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (built; see Builder notes)

## Context

Follow-up to story 018 lead ruling 22, funded by ADR-0001 amendment 2026-12-14 (d), "Performance Implications, Bake Time". The finer sun split (`sun_share_step` 0.5, `sun_share_least` 0.0625 m, buried ends skipped) stays on: the art-director signed story 018 with it. It took gate court's bake from about 17 s to 64 s: the two split steps 40.6 s (`sun_split_walkable` 28.5 s, `sun_split_other` 12.1 s, about 3 ms a new vertex), the world-measure check about 10 s.

The technical director ruled (container figures, proposed; bake time is a working figure, never a player's):
- A place of gate court's size (about 50,000 drawn triangles) bakes within **60 s**.
- The bake grows no faster than its triangles. The report gives each step's seconds and its seconds per 10,000 output triangles. The target at ADR-0020's ceilings (1,000,000 collision triangles, about 19 gate courts) is 15 minutes, with the visibility bake's parallel processes.
- **Reuse.** The light and both splits are reused when a hash of their inputs (the welded builder triangles, the light knobs and the sun) is unchanged, as the visibility table is, so moving a placement mark does not relight the place.
- `bake_limit_seconds` (180, `tools/place/data/place_run_knobs.json`) stays the watchdog; a place that needs more sets its own limit (story 017 ruling 6).
- **The finer split's cost is the first to cut**: this story brings gate court's two split steps to **at most a quarter of 40.6 s** (10.15 s) with **the seven stills unchanged within 1 in 255**. Levers, the builder's to choose and record: only the sun's rays at a split vertex, its sky part and bounce taken from the edge's ends; a vertex's rays kept across split rounds; the split run in parallel processes.

Story 018 is signed (Done, ruling 29). Its stills are the reference this story must not move; a change that moves any still past 1 in 255 is not taken here, and story 018 is not reopened.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` (the owner's loop: "presses Bake this place, and sees the change in the next run").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made, Decision 6 steps 5 and 7 and Decision 7 (the report), amendment 2026-12-14 (d); ADR-0013 amendment 2026-12-14 (b) (bake time is ADR-0001's, not a frame budget)
**ADR Decision Summary**: Gate court's two split steps at most a quarter of 40.6 s, stills unchanged within 1 in 255; the light and both splits reused when the hash of their inputs is unchanged; the report gives each step's seconds and seconds per 10,000 output triangles; a gate-court-sized place within 60 s.
**ADR Version**: ADR-0001 2026-12-12, accepted 2026-12-14, amended 2026-12-14 (d); ADR-0013 amended 2026-12-14 (b)
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`. Parallel processes, if chosen, go through `OS.create_process` as `bake_all.gd` does (story 016); check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: baked output is build output in `assets/baked/` and never edited by hand; the bake is deterministic. (ADR-0001 D10, Guidelines)
- Required: chance comes from `seed_for` only. (ADR-0001 Guidelines)
- Required: bake-only data goes in `tools/place/data/`, never in `assets/data/`. (EPIC lead ruling 15)

---

## Acceptance Criteria

- [x] **GIVEN** gate court baked on the container, **THEN** `sun_split_walkable` plus `sun_split_other` take at most 10.15 s (a quarter of 40.6 s), recorded from the report over three bakes; the levers taken and the seconds each bought are recorded in the builder notes.
- [x] **GIVEN** the seven stills of story 018 retaken after the change (`places_gate_court_picture.gd -- --stills`), **THEN** each differs from the signed still by at most 1 in 255 in every channel of every pixel (a picture check compares them and names the still and the worst pixel); `bash tests/picture/run_picture.sh places_gate_court` passes all its checks.
- [x] **GIVEN** the same sources baked twice, **THEN** the data is identical (story 007's check); **GIVEN** the split run in parallel processes, if chosen, **THEN** the data is identical to a single-process bake.
- [x] **GIVEN** a bake whose welded builder triangles, light knobs and sun are unchanged from the last bake (only a placement mark moved), **THEN** the light and both splits are reused (the report says so and gives the hash), their steps take near nothing, and the baked data is byte-identical to a full bake of the same sources; **GIVEN** any one of the three inputs changed, **THEN** the light and both splits run again.
- [x] **GIVEN** any bake, **THEN** the report gives each step's seconds and its seconds per 10,000 output triangles, and the output triangle count it divides by.
- [x] **GIVEN** gate court baked whole on the container (no reuse), **THEN** the bake's total is recorded against 60 s (proposed, advisory: a figure over 60 s is recorded and goes to the technical director, not failed); `bake_limit_seconds` stays 180.

---

## Implementation Notes

- The light steps are `light`, `sun_split_walkable` and `sun_split_other` in `tools/place/bake/place_bake_steps.gd`; the split is `PlaceSunSplit.split` in `tools/place/bake/sun_split.gd`; `BakeReport` already records each step's microseconds (`step_usec`) and prints milliseconds.
- **Where the reused light lives**: not in `assets/baked/` data compared between two bakes. Producer default: a cache file per place beside the baked output (for example `assets/baked/<place>/light_cache.res`), ignored by the two-bakes comparison, written only by the bake, keyed by the hash. The lead may name another place. The visibility table's reuse (story 021, Ready, not built) should use the same mechanism; whichever lands first sets it and the other follows.
- The hash covers the welded builder triangles (positions, faces, rooms, shaders, ground kinds, tiles), every light knob in `place_light_knobs.json` and the sun (`sun_yaw`, `sun_pitch`). If the builder finds another input the light reads, it joins the hash and is named in the builder notes.
- The stills: compare against the copies kept in `production/qa/evidence/place-pipeline-story-018-gate-court-look/`; keep this story's retaken stills in its own evidence folder, never over story 018's.
- If the quarter cannot be reached without moving a still past 1 in 255, stop and record it as a lead ruling needed; `sun_share_step` 1.0 is not a lever (the split stays on).

---

## Out of Scope

- The 15-minute target at ADR-0020's ceilings (no place that size exists; the report's seconds per 10,000 triangles is what tracks it).
- The world-measure check's 10 s.
- The visibility bake's parallel processes (story 021).
- Changing the look of gate court (story 018 is signed).

---

## Files

- `tools/place/bake/sun_split.gd`, `tools/place/bake/light_bake.gd`, `tools/place/bake/place_bake_steps.gd`, `tools/place/bake/bake_report.gd`, `tools/place/bake/place_bake.gd`
- `tests/unit/places/place_light_test.gd`, `tests/integration/places/bake_process_test.gd`
- `tests/picture/places_gate_court_picture.gd` (the still comparison)
- `production/qa/evidence/place-pipeline-story-080-finer-split-at-a-quarter/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.) Edge cases to cover: a cache from an older bake format; a cache whose hash matches but whose file is missing or damaged (bake runs the light, never fails); a knob changed and changed back.

---

## Test Evidence

**Story Type**: Logic (with a picture check)
**Required evidence**: `tests/unit/places/place_light_test.gd` and `tests/integration/places/bake_process_test.gd` passing under `bash tests/run.sh place`; `bash tests/picture/run_picture.sh places_gate_court` passing with the seven-still comparison; the report's step seconds over three bakes recorded in the builder notes.
**Status**: [x] Created (2026-12-14): `place_light_test.gd` (6 new tests), `bake_process_test.gd` (4 new tests), `places_gate_court_picture.gd` check 10; see Builder notes

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-018-gate-court-look-signed-off.md` (Done; its stills are the reference), `production/epics/place-pipeline/story-079-shadow-tone-per-corner.md` (Complete), `production/epics/place-pipeline/story-007-the-bake-process.md`
- Unlocks: none

## Lead rulings (2026-12-14, before build)

1. The reused-light cache is a file beside the baked output, left out of the two-bakes comparison, as the story's default says.

## Builder notes (2026-12-14)

Machine: the agents' cloud container (`uname -n` vm), 4 cores of Intel Xeon @ 2.30 GHz, Godot 4.7.2 stable official, shared with other builders (load about 2).

**The lever taken: only what a split round changed is worked again** (`PlaceSunSplit.SplitWork`, `tools/place/bake/sun_split.gd`). A vertex's builder triangles never change once it exists, so an old vertex keeps its light across rounds (its rays kept), a new vertex is sampled once, a buried corner's fill is worked again only where a round changed the triangles at its vertex, and only new or relit triangles are marked again; the mesh is written once at the end. Its output is that of baking every corner again after each round (the old split). Not taken: the sun's rays alone at a split vertex (would move the look), parallel processes (not needed). Seconds it bought, gate court's two split steps: 43.06 s before (first builder's measure; the story's figure is 40.6 s) to about 2.4 s.

**Gate court, three full bakes (no cache), from the report:**

| Bake | light | sun_split_walkable | sun_split_other | the two splits | Steps in all | wall |
|---|---|---|---|---|---|---|
| 1 | 1.908 s | 1.835 s | 0.710 s | 2.545 s | 25.070 s | 26.2 s |
| 2 | 1.834 s | 1.805 s | 0.729 s | 2.534 s | 25.193 s | 26.3 s |
| 3 | 1.905 s | 1.821 s | 0.701 s | 2.522 s | 25.494 s | 26.7 s |

The two splits about 2.53 s against 10.15 s (criterion 1). The whole bake about 25 s of steps, 26 s wall, against 60 s (criterion 6; first builder: 66.6 s before, about 26 s after); `bake_limit_seconds` stays 180. Output triangles 53,270 (cells 52,906, parts 364); steps in all 4.71 to 4.79 s per 10,000 output triangles. The world-measure check is the largest step left (about 9 s, out of scope).

**Reuse bake** (bake 3's sources again into `assets/baked/gate_court/`): light 0.096 s, sun_split_walkable 0.034 s, sun_split_other 0.061 s (0.19 s against 4.43 s), steps in all 20.342 s, wall 21.5 s; the report says "reused from the light cache" with the inputs hash and each split's key; `bake_mesh.res`, `manifest.res` and `map.png` byte-identical to bake 3's. `light_cache.bin` is 35.8 MB (gitignored folder, as the lead accepted).

**The cache** (`tools/place/bake/light_cache.gd`, `PlaceLightCache`): `light_cache.bin` beside the baked output, opened by `tools/bake_place.gd` from the `--out` folder, saved by `PlaceBake.write_outputs` before the report (a fault is a warning). The file is a header (4-byte magic, format, body length, body SHA-256) then `var_to_bytes` of the entries, decoded with objects refused, written to `.tmp` and renamed over. The header is checked before decoding because `FileAccess.get_var` on a damaged file printed an engine `ERROR:` line (seen on 4.7.2 with random bytes); now a damaged, short or older-format file is a reason in the report and the light runs. The hash covers every builder triangle (corners, room, shader, ground kind, tile, part, corner offsets, solidity), the parts' styles, every light knob, `sun_yaw` and `sun_pitch`, and the welded and cut mesh; each split's key adds the mesh and corner light it starts from (so the haze cuts' change before the second split is in it). Inputs found beyond the story's list: parts' styles, solidity and corner offsets (lead accepted). Placement marks are not in it: a moved mark reuses (integration test).

**Found while testing:** `light.buried_corners` and `filled_corners` are not kept current by the new split (the old one rebaked them each round). Only the light step's report line reads them, before the splits, so no output changes; the equivalence test compares samples and rays instead.

**Tests.** `tests/unit/places/place_light_test.gd` (28 tests): the new split against a copy of the old one on a kerb, a buried block and a pillar shading the block's face (both splits add vertices), seen to fail with `_fill`'s neighbour requeue broken; a break of `_first`'s tie order was NOT caught by this fixture (no differing ties there), so `_first` is covered only by gate court's byte-identical output; the inputs hash with a knob, the sun, a triangle and a ground kind changed and back; the file's older format, flipped byte, short and garbage bytes refused; damaged data refused; damaged entries refused leaving mesh and light untouched, a whole one put back through the file's bytes; the step and total lines. `tests/integration/places/bake_process_test.gd` (14 tests): a second bake to the same `--out` reuses and writes the same bytes; a moved mark reuses and matches a full bake of the same sources byte for byte (same folder: `.res` files carry a path-derived local id, so bytes are compared within one folder); a garbage cache bakes OK, names the damage and is replaced; `--script place_cage_baked.gd` runs the light and both splits again. Both reuse tests were seen to fail with the split's reuse switched off.

**Runs:** `bash tests/run.sh place` 370 passed; `places` 255 passed; `world` 637 passed; `bash tests/picture/run_picture.sh places_gate_court` PASS, 54 checks, every still worst channel 0 in 255 against story 018's signed stills (check 10's measure was seen to find a planted 2-in-255 pixel); stills retaken with `--stills` into `production/qa/evidence/place-pipeline-story-080-finer-split-at-a-quarter/` (full bake, fresh `user://`); `tools/ci/spine_check.sh` and `tools/ci/render_check.sh` clean. The whole suite was not run (brief).

**For the lead:** an export preset made later should leave `assets/baked/*/light_cache.bin` out of the shipped build (no preset exists yet). Story 021's visibility reuse should follow this cache's file mechanism.

## Lead rulings (2026-12-14, lead programmer)

1. **Stale `buried_corners` and `filled_corners` after the split are accepted**, written down at the fields: they read as of the light step, and only the light step's report line reads them, before the splits. No output changes.
2. **Byte comparisons within one out folder are accepted.** A `.res` carries a local id from its path, so comparing across folders would test the path, not the bake.
3. **The cache stays out of any export.** `assets/baked/*/light_cache.bin` joins the export filter owed by boot story 019; noted in the session checkpoint.
4. **A 35.8 MB gitignored cache in `assets/baked/gate_court/` is accepted.** It is rebuilt from sources on a miss and refused quietly when damaged.
5. **`_first`'s tie order is covered only by gate court's byte-identical output.** Accepted for now; story 084's builder adds a fixture with differing ties if it touches the split.
6. The figures stand: the two split steps about 2.53 s against the 10.15 s target (43.06 s before), the whole bake about 25 s of steps against 60 s, a reuse bake's light and splits 0.19 s. ADR-0013's (b) bake line is met at gate court size.
