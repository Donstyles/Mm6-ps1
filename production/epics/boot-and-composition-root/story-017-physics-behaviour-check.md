# Story 017: The physics behaviour check passes on the pinned engine, frees every RID, and stops Boot on a difference

> **Epic**: Boot, state and the composition root
> **Status**: Complete
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

The game's movement and hits rest on measured Jolt behaviour: a server static body seen by a query in the same call, contact normals with enhanced edge removal, a ray carrying a face index. A settings check cannot see which physics engine really runs, so in every build Boot stage 1 runs a small behaviour check in a scratch space that is never activated, on the world-query spike's geometry. If the engine behaves differently (an upgrade, a wrong setting), the game stops before frame 1 on the start-up failure screen naming the check, rather than letting the party fall through a floor later.

**GDD**: `design/gdd/game-flow.md` (no criterion; the check stops on ADR-0007 Decision 8's screen, rule 18's offer)
**Requirement**: `TR-boot-014`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is architecture § 6.6 (the Boot behaviour check, owned by `src/app/` per § 4.1) with ADR-0010 Decision 15. It guards TR-movement requirements whose stories are in the movement epics.*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0005: State management and dependency injection; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0010 Decision 15: `project.godot` names Jolt and sets § 6.6's physics settings plus `enable_ray_cast_face_index` on and both navigation async iterations off; Boot's check adds that a ray at the floor carries a `face_index` of 0 or more. Architecture § 6.6: in every build Boot stage 1 runs the check in a scratch space never activated: a server static floor and a 0.3 m step added shape first and rayed in the same call (a hit); the cylinder 1 cm up cast along +x into the step, its contact read with `get_rest_info` at margin 0.02 (normal (-1, 0, 0)); a ray at the floor with `face_index` >= 0; the floor freed and rayed again (a miss); every RID freed before stage 9; on any difference Boot stops before frame 1 on ADR-0007 Decision 8's failure screen, naming the check. ADR-0005 Decision 9 places it last in stage 1.
**ADR Version**: ADR-0010 2026-12-13; ADR-0005 2026-12-12; ADR-0007 2026-12-12
**ADR status check**: all Accepted. ADR-0010's Depends On names ADR-0001 (cells, chunks, `backface_collision` on cell shapes) and ADR-0003 (Movement's `FieldWriter`), both Proposed; the check uses neither (its scratch shapes are server shapes made here, not baked cells). Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0010 HIGH: 4.6 made Jolt the default, 4.7 changed Jolt soft bodies and world boundaries. Unset, `physics/3d/physics_engine` reads `DEFAULT` (LP probe), so name Jolt explicitly. `use_enhanced_internal_edge_removal` and `enable_ray_cast_face_index` both default to false (P8). Physics stays on the main thread. Server RIDs are freed by hand: a freed node leaves its server body in the space (ADR-0008 P2). Run P1 to P13 again on every engine upgrade.

**Control Manifest Rules**:
- Required (Foundation): a step never awaits; the check runs synchronously inside stage 1, not as a frame step. (ADR-0004 D2)
- Required (Core, World queries): engine settings are part of the architecture: Jolt named, physics on the main thread, edge removal and face index on, navigation async iterations off. (ADR-0010 D15)
- Forbidden (Core): physics on its own thread; `queue_free` of any body. (ADR-0010 Avoided)
- Forbidden (Foundation): `_physics_process` anywhere in `src/`. (ADR-0004 D1)
- Guardrail: start-up 3 s target, 10 s ceiling. (ADR-0013 D6)

---

## Acceptance Criteria

*From architecture § 6.6 and ADR-0010 Decision 15:*

- [x] **GIVEN** `project.godot` with § 6.6's and Decision 15's physics settings, **WHEN** Boot stage 1 runs the behaviour check, **THEN** in a scratch space never activated the floor and 0.3 m step are hit by a ray in the same call they are added, the cylinder 1 cm up cast along +x reads a contact normal of (-1, 0, 0) from `get_rest_info` at margin 0.02, a ray at the floor carries a `face_index` of 0 or more, the freed floor is missed, every RID the check made is freed, and Boot goes on; and **GIVEN** the check is made to see one difference (edge removal turned off in a test project), **THEN** Boot stops before frame 1 on the start-up failure screen, which names the check.

---

## Implementation Notes

*Derived from architecture § 6.6 and ADR-0010 Decision 15:*

- `project.godot` settings to add if the world-queries epic has not: `physics/3d/physics_engine = "Jolt Physics"`, `physics/3d/run_on_separate_thread` off, `physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal` on, `enable_ray_cast_face_index` on, `navigation/world/map_use_async_iterations` and `region_use_async_iterations` off. Check each name against the 4.7.2 class reference (`godot --doctool`).
- The check is App's (`src/app/`), a small helper App calls at the end of stage 1; it uses `PhysicsServer3D` directly in its own space and frees every RID before returning, well before stage 9.
- The failure path uses story 015's screen with the check named in place of the first `STOP` entry. App's check runs before data (stage 2) and `Text` (stage 3), so its words on the screen are App's English last-resort lines unless `Text` is loaded first; the record does not say which: note the choice in the story when it is built.
- Geometry is the spike's Q7 (LP-V4): floor, 0.3 m step, cylinder 1 cm up, `get_rest_info` margin 0.02. Do not re-tune it.
- To prove the failure path, run Boot in a child engine process with a project override that turns edge removal off (the same child-process approach as story 012).

---

## Out of Scope

- `WorldQuery`, `PhysicsWorldQuery`, `MoverRegistry` and the cell probe ray: the world-queries-and-navigation epic.
- `backface_collision` on cell and part shapes: ADR-0001, Proposed.

---

## Files

- `src/app/physics_behaviour_check.gd`
- `src/app/boot_stages.gd` (end of stage 1)
- `project.godot` (physics and navigation settings, if not already set)
- `tests/integration/app/app_physics_behaviour_check_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_physics_behaviour_check_test.gd`, must exist and pass under `bash tests/run.sh`. The failure screen's look is story 015's screenshot.

**Status**: [x] `tests/integration/app/app_physics_behaviour_check_test.gd`, 4 tests, passing (two in a child engine process on `app_physics_check_probe.tscn`)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-009-boot-stage-1-builds-the-core.md`, `production/epics/boot-and-composition-root/story-015-start-up-failure-screen.md`
- Unlocks: `production/epics/boot-and-composition-root/story-018-whole-game-boot-test.md`

---

## Completion Notes (2026-12-14)

Complete: `tests/integration/app/app_physics_behaviour_check_test.gd` (4 tests).

- `test_the_project_names_jolt_and_sets_the_settings_the_check_rests_on`: the six settings (Jolt named, physics on the main thread, edge removal and face index on, both navigation async iterations off) were already in `project.godot` (world queries story 009); the test reads each.
- `test_on_the_pinned_project_the_check_finds_no_difference`: `PhysicsBehaviourCheck.run()` returns "".
- `test_on_the_pinned_project_boot_runs_the_check_frees_its_rids_and_goes_on_to_title` (child process): no difference, no failure screen, FrameLoop built, Title on top, no fault, and no `leaked` or `ERROR:` line at the child's exit (every RID freed).
- `test_with_edge_removal_off_boot_stops_before_frame_one_on_the_screen_naming_the_check` (child process on a test project: the real project seen through one link per top-level entry under the runner's throwaway user folder, plus an `override.cfg` with `use_enhanced_internal_edge_removal=false`; links removed after): the check reads the step's contact normal as the floor's; Boot stops on the failure screen whose line begins `Physics behaviour check:`; no FrameLoop, no Game flow, no fault, no leak.
- Measured on 4.7.2: Jolt reads the edge removal setting once at start; a runtime `ProjectSettings.set_setting` before the first query made no difference, hence the `override.cfg` project. With the step and floor as single quads the normal was right even with edge removal off; with the spike's 0.5 m quads (Q7's geometry, as `prototypes/world-query-spike/lib.gd` `add_rect` builds it) edge removal off reads (0, 1, 0) at the safe transform with margin 0.02 and on reads (-1, 0, 0), as REPORT.md Q7 says. The check takes about 9 ms.
- Seen failing first (check class drafted, Boot not yet calling it): `FAIL ...test_with_edge_removal_off... line 64: Boot stopped on the start-up failure screen`, `line 65: the screen names the check`, `line 67: no FrameLoop`, `line 68: no Game flow`.
- Breaks, each restored: the cylinder shape not freed: `FAIL ...test_on_the_pinned_project_boot_runs_the_check... line 76: ERROR: 2 RID allocations of type 'P11JoltShape3D' were leaked at exit.` (both child tests, and the runner's own exit 3); App's stop condition reduced to `report.stops_boot()`: `FAIL ...test_with_edge_removal_off... line 64: Boot stopped on the start-up failure screen`, `line 65: the screen names the check`.
- Built: `src/app/physics_behaviour_check.gd` (`PhysicsBehaviourCheck.run() -> String`, static, no state): `space_create()` never activated; floor (one 20 m cell, 0.5 m quads) and step (x 5 to 9, z 5 to 15, 0.3 m, 0.5 m quads, no bottom) as server static concave bodies, shape added before the space; rays at the step and the floor in the same call; the r0.4 h1.8 cylinder 1 cm up cast 2 m along +x, `get_rest_info` at the safe transform, margin 0.02, normal within a 0.99 dot of (-1, 0, 0); the floor ray's `face_index` >= 0; the floor freed and the ray missing. Bodies, then shapes, then the space are freed before it returns, on every path. `BootStages.stage_1` runs it last and keeps a difference in `BootStages.physics_difference` (logged as a warning, like a data stop); `stage_3_failure` takes the line in place of the first `STOP` entry; App stops after stage 3 when the report stops Boot or the check saw a difference.
- **Choice noted (the record does not say which)**: on a difference Boot still runs stages 2 and 3 (data and `Text`, file reads only), then stops, so the screen's words come from `Text` like a data stop; App's English lines show only if the `sys` table fails too. Try again reruns the check with the rest of Boot.
- Engine APIs: `PhysicsServer3D` server shapes and bodies, `space_create`, `space_get_direct_state`, `cast_motion`, `get_rest_info`, `face_index`, `DirAccess.create_link` and `override.cfg` are not covered by `docs/engine-reference/godot/` (the physics module covers rays only); each was used as measured on the installed 4.7.2 here and by the world-query spike, and is marked unverified against the reference.

### For the lead

1. The failure screen's body line (`sys.boot.failed.body`) says the data is damaged; on a physics difference it shows that body with the check's line under it. A second body key for this case is an ask of the text owner.


## Lead rulings (2026-12-14, after build)

1. Stages 2 and 3 still run on a physics difference, so the screen's words come from `Text`. Accepted.
2. The server APIs used (`space_create`, `cast_motion`, `get_rest_info`, `face_index`, `DirAccess.create_link`, `override.cfg`) are not in `docs/engine-reference/godot/`. They were exercised on 4.7.2 by this story's tests; the next engine-reference refresh adds them.

Status: Complete.
