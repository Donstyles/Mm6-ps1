# Epic: World queries, bodies and navigation

> **Layer**: Foundation (Platform `core/world_query` and `core/nav_query`)
> **GDD**: docs/architecture/architecture.md (§ 6.6 and § 6.7. Platform module, no system GDD; its requirements are Movement's, Creature behaviour's and Hits')
> **Architecture Module**: `src/core/world_query/` (`WorldQuery`, `CylinderWalker`, `MoverRegistry` and its narrow views, `PartMover`), `src/core/nav_query/` (`NavQuery`, `PathQueue`)
> **Milestone**: 2 (The walk) for `WorldQuery`, `CylinderWalker` and the `MoverRegistry`; navigation is first needed at Milestone 3
> **Status**: Ready (ADR-0001 accepted 2026-12-14: no part Blocked)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-14.2
> **Stories**: 30 stories written, 5 owed (030 to 034; see Stories below)

## Overview

This epic builds the only way game code asks about the world. ADR-0010: the engine's space holds only static bodies: cell chunks, parts, and body-only walls at deep water's edge. Parts are moved only by their owner through one `PartMover` capability with `body_set_state`. Bodies (the party, creatures) and shots live in the `MoverRegistry`, tested by our own cylinder arithmetic over a 4 m grid. Every world question goes through `WorldQuery` (`ray`, `sweep`, `overlap`, `ground_at`, `cell_state`). One `CylinderWalker` moves the party and every pushed, lunging or falling creature. Navigation has one map per size class; a path is searched only in the 3 x 3 cells round the creature, from a first-in first-out queue served `paths_per_frame_max` a frame.

The record chose our own arithmetic over physics bodies because no body moves by simulation in play (architecture § 1, Physics row), which keeps the same ground at 30, 60 and 144 steps a second and keeps the HIGH-risk Jolt changes away from movement.

No registered requirement is this module's alone; it is the mechanism for the movement, behaviour and hits requirements listed below, whose stories live in their own epics.

Risks: Knowledge risk HIGH. The rays and shape casts from `_process` with Jolt on the main thread are measured safe (architecture § 6.6). Real-place behaviour waits on ADR-0001.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0010: Collision, bodies and navigation | The engine holds only static bodies; party and creature cylinders live in the `MoverRegistry`; every world question goes through `WorldQuery`; one `CylinderWalker`; one nav map per size class, 3 x 3 cells, first-in first-out `PathQueue` | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0010, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-movement-001, TR-movement-002, TR-movement-005, TR-movement-006, TR-movement-007, TR-movement-008, TR-movement-009, TR-movement-010, TR-movement-011, TR-movement-012, TR-movement-018, TR-movement-019, TR-movement-020, TR-movement-021, TR-movement-022, TR-behaviour-001, TR-behaviour-002, TR-behaviour-003, TR-behaviour-004, TR-behaviour-007, TR-behaviour-008, TR-behaviour-009, TR-behaviour-010, TR-behaviour-013, TR-behaviour-014, TR-behaviour-019, TR-behaviour-020, TR-behaviour-021, TR-roster-011, TR-actions-007, TR-actions-009, TR-hits-001, TR-hits-002, TR-hits-003, TR-hits-004, TR-hits-005, TR-hits-006, TR-hits-007, TR-hits-012, TR-hits-013, TR-hits-020, TR-hits-021, TR-hits-022, TR-conditions-019, TR-feedback-024, TR-sound-008

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- None since 2026-12-14: ADR-0001 was accepted, and the control manifest (2026-12-14.2) lifts the block on real-place stories and bake data. Story 028 is Ready; owed story 033 is Ready when written.

## Stories

Stories 001 to 007 deliver the `MoverRegistry` and its views first, so Hits can go on: **story 002 makes `MoverRegistry`** (the constructor Hits story 007 takes), story 004 its `bodies_along` (Hits stories 012 and 015). Stories 008 to 015 make `WorldQuery` whole and swap the `NoWorldQuery` stand-in for `PhysicsWorldQuery` at Boot stage 9. Each story depends only on earlier ones; cross-epic needs are named in each story's Dependencies.

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 001 | [The collision knobs are one sealed record read at Boot, and a value outside its range is refused](story-001-collision-knobs-checked-at-load.md) | Logic | Complete | 2 | ADR-0010, ADR-0007, ADR-0013 |
| 002 | [The `MoverRegistry` holds every body as an upright cylinder in a 4 m grid, and finds the bodies near a point or in a box](story-002-mover-registry-holds-bodies-in-a-grid.md) | Logic | Complete | 2 | ADR-0010, ADR-0005 |
| 003 | [`clip_move` stops a body's flat move at the first body it touches and slides it once along that body](story-003-clip-move-stops-a-body-at-another.md) | Logic | Complete | 2 | ADR-0010 |
| 004 | [`bodies_along` lists the bodies a padded line meets, nearest first, ties by bearer order, the shooter left out](story-004-bodies-along-a-line-in-order.md) | Logic | Complete | 2 | ADR-0010 |
| 005 | [A part is entered through `PartRegistrar`, moved only through the one `PartMover`, and its motion reads as moved only in the frame it moved](story-005-parts-moved-only-through-the-part-mover.md) | Logic | Complete | 2 | ADR-0010, ADR-0005 |
| 006 | [A blocked part is reported once and taken once, and each body's last ground hit is read through `BodyGroundView`](story-006-block-reports-and-the-ground-view.md) | Logic | Complete | 2 | ADR-0010, ADR-0005 |
| 007 | [App builds the `MoverRegistry` at Boot stage 9 from the collision knobs and takes its `PartMover`](story-007-app-builds-the-mover-registry-at-stage-9.md) | Integration | Complete | 2 | ADR-0005, ADR-0010, ADR-0007 |
| 008 | [`WorldQuery` is whole: its five questions, masks and records, and a `FakeWorldQuery` that answers from scripted shapes and counts each kind of call](story-008-world-query-base-records-and-fake.md) | Logic | Complete | 2 | ADR-0010, ADR-0005 |
| 009 | [`PhysicsWorldQuery.ray` keeps to its mask, tells a part from a chunk by its RID, and follows the start rule in every case](story-009-physics-ray-masks-kinds-and-start-rule.md) | Integration | Complete | 2 | ADR-0010 |
| 010 | [`sweep` stops an upright cylinder short of what it meets, leaving out one part if asked, and only `overlap` says what a cylinder stands inside](story-010-physics-sweep-and-overlap.md) | Integration | Complete | 2 | ADR-0010 |
| 011 | [`ground_at` finds ground on the middle line, and a gap narrower than the body counts as ground by the gap rule](story-011-physics-ground-and-the-gap-rule.md) | Integration | Complete | 2 | ADR-0010 |
| 012 | [A cell that is not queryable is a wall to every body and a blocking hit to every ray, and touching it logs a fault](story-012-not-loaded-is-a-wall.md) | Integration | Complete | 2 | ADR-0010, ADR-0008 |
| 013 | [A hit carries the ground kind of the face it struck, and the fall-out height comes from the held place](story-013-ground-kinds-and-the-fall-out-height.md) | Integration | Complete | 2 | ADR-0010, ADR-0008, ADR-0001 |
| 014 | [App builds `PhysicsWorldQuery` at Boot stage 9, every owner is handed the real one, and the `NoWorldQuery` stand-in is deleted](story-014-app-hands-the-physics-world-query.md) | Integration | Complete | 2 | ADR-0005, ADR-0010, ADR-0008 |
| 015 | [No source file outside the world query, navigation and world folders names the physics or navigation servers](story-015-engine-servers-named-only-in-three-folders.md) | Integration | Complete | 2 | ADR-0010 |
| 016 | [`CylinderWalker` walks flat ground in pieces of at most `ground_probe_step`, each lifted by an up cast, and the stuck test is a lifted overlap](story-016-walker-walks-flat-ground-in-pieces.md) | Logic | Complete | 2 | ADR-0010 |
| 017 | [A piece's lifted sweep slides at most 3 times, a ghost contact at a seam is retried once from 2 mm back, and a piece with no progress is undone](story-017-lifted-sweep-slides-and-seam-retry.md) | Logic | Complete | 2 | ADR-0010 |
| 018 | [Each piece's ground decides: walkable, `cannot_stand` and steep rises as walls, Sliding, leaving the ground; gaps by the gap rule](story-018-each-pieces-ground-and-sliding.md) | Logic | Complete | 2 | ADR-0010 |
| 019 | [The air step falls exactly, `landed(height, speed)` is exact, `cannot_stand` ground is no landing, and feet below the fall-out height report `FELL_OUT`](story-019-air-step-falls-exactly.md) | Logic | Complete | 2 | ADR-0010, ADR-0004 |
| 020 | [A foot on a lip is carried clear before falling, a wall in the air is a step-up try, a creature's top is no landing, and a step runs at most 4 rounds](story-020-lip-carry-step-up-and-creature-tops.md) | Logic | Complete | 2 | ADR-0010 |
| 021 | [Motion cut by `pieces_max` or a creature's ray cap is carried into the next step](story-021-cut-motion-carried-into-next-step.md) | Logic | Complete | 2 | ADR-0010, ADR-0013 |
| 022 | [The party rides a part, is pushed by parts in `part_id` order, a blocked carry is reported, and a body on a part moves with `MASK_WORLD`](story-022-riding-and-pushed-by-parts.md) | Logic | Complete | 2 | ADR-0010 |
| 022b | [The lip carry keeps a mover's speed, and its outward way comes from the motion on a part](story-022b-lip-carry-keeps-the-movers-speed.md) | Logic | Complete | 2 | ADR-0010 |
| 023 | [Parts push creatures out (`push_by_part`), clipped against bodies, with no query in a frame where no part moved](story-023-parts-push-creatures-out.md) | Logic | Complete | 2 | ADR-0010 |
| 024 | [The walker's queries a step are bounded: 2 plus typically 3 a piece, never more than 419 plus 2 a pushing part](story-024-walker-queries-are-bounded.md) | Logic | Complete | 2 | ADR-0010, ADR-0013 |
| 024b | [The walker's worst case is capped: one step-up try an air round, pieces counted across a step](story-024b-walker-worst-case-capped.md) | Logic | Complete | 1 | ADR-0010 |
| 025 | [On a real space, P1 and P12 end where expected at step lengths 1/240 to 0.2 s, identically twice](story-025-p1-and-p12-on-a-real-space.md) | Integration | Complete | 2 | ADR-0010, ADR-0004 |
| 026 | [On a real space, P3's chunk seams give no blocked piece or fall, and P4's landings and gaps match](story-026-p3-seams-and-p4-falls-on-a-real-space.md) | Integration | Complete | 2 | ADR-0010 |
| 026b | [The walker turns only on contacts that oppose the motion, and the up cast is motion only](story-026b-opposing-contacts-and-the-up-cast.md) | Logic | Complete | 2 | ADR-0010 |
| 027 | [On a real space, P2's moving parts and a door or lift on a creature never leave a body inside a part](story-027-p2-parts-and-doors-on-creatures.md) | Integration | Complete | 2 | ADR-0010 |
| 028 | [Deep water on a real space: wading stops at the edge wall, a fall onto it is no landing, a bridge deck or carrying part is not blocked](story-028-deep-water-edge-walls-on-a-real-space.md) | Integration | Complete | 2 | ADR-0010, ADR-0001 |
| 029 | [The size classes are read from `world_nav_classes.json` (0.125 m multiples or refused), and `class_for` picks the smallest that fits](story-029-nav-classes-read-and-class-for.md) | Logic | Complete | 3 | ADR-0010, ADR-0007, ADR-0001 |
| 029b | [A table whose order is its index refuses the whole file on any row fault, and `Resource` records go into a typed array](story-029b-whole-file-tables-and-typed-records.md) | Logic | Complete | 3 | ADR-0007, ADR-0010 |
| 035 | [`MoverRegistry` answers a body's feet, radius and height in one lookup, and `bodies_near` gets cheaper, with the same answers and order](story-035-a-bodys-shape-in-one-lookup.md) | Logic | Complete | 2 | ADR-0010, ADR-0013 |
| 036 | [The stop rule for walkable contacts in the lifted sweep, the air step's wall contacts, and the up cast that starts in a stair nose](story-036-the-stop-rule-for-slope-contacts-air-walls-and-the-stair-nose-up-cast.md) | Logic | Ready (case 3 needs a lead ruling) | 2 | ADR-0010 (amendment 2026-12-14 (seventh)) |

### Stories owed (not yet written)

Stories 016 to 029 were written on 2026-12-14 (Producer decisions below). These are still planned in this order, each depending only on earlier ones; write them with `/create-stories world-queries-and-navigation` (it numbers on from 016 and never rewrites the stories above).

| # | Planned story | Type | Status when written | Milestone | Depends on | ADR |
|---|---------------|------|---------------------|-----------|------------|-----|
| 030 | `PathQueue` serves first in, first out, `paths_per_frame_max` a frame; a newer ask keeps its place; a forgotten creature (killed, asleep, or moved to Still or Dormant, ADR-0010 sixth amendment) is never served; 24 creatures all served within `ceil(24 / paths_per_frame_max)` frames (D13; Validation 11); `FakeNavQuery` | Logic | Ready | 3 | 029 | ADR-0010, ADR-0013 |
| 031 | `ServerNavQuery` searches only the 3 x 3 cells round the start and answers `REACHED`, `NEAREST` (also at the window's edge for a far goal), `NONE` or `NOT_READY` (D12; Validation 12, the query's parts) | Integration | Ready | 3 | 030, 012 | ADR-0010, ADR-0008 |
| 032 | App builds `nav_query` and `path_queue` at stage 9, `PathQueue.serve` runs first in `w2_creatures`, and `area_left` empties the queue (ADR-0005 D9, ADR-0004 D2, D13) | Integration | Ready | 3 | 031, 014 | ADR-0005, ADR-0004, ADR-0010 |
| 033 | On a real bake, P1 to P4 and P9 give 0 blocked pieces on walkable paths, and P10's path costs are measured (Validations 20, 21) | Integration | Ready (ADR-0001 accepted 2026-12-14) | 3 | 028, 032 | ADR-0010, ADR-0001, ADR-0013 |
| 034 | On the reference machine, async navigation iterations and the party's and parts' move costs are measured (advisory) (Validations 22, 23) | Integration | Ready (advisory) | 3 | 032 | ADR-0010, ADR-0013 |

### Notes from story writing (2026-12-13)

Written by the producer under the owner's standing instruction: where `/create-stories` asks, the recommended option was taken and is recorded here.

- **QL-STORY-READY**: gate skipped: run by producer under the owner's standing instruction (`review_gate` resolves to run). Every story's QA Test Cases says so; run `/qa-plan world-queries-and-navigation` before the first `/story-readiness`.
- **Granularity**: `story_granularity` resolves to `fine`. Followed as the hits epic does: one behaviour a story, one or two criteria where they share code and test.
- **Phase 6 ask** ("May I write these stories"): taken as yes.
- **No requirement of its own**: each story's Requirement line names the TRs it serves (stories for those TRs live in their owning epics) and the ADR-0010 validation item it proves.
- **Priority**: `MoverRegistry` (story 002) and `WorldQuery` (stories 008 to 014) come first so Hits story 007 onward can proceed.
- **ADR-0001 (Proposed)**: stories 013, 028 and 033 are Blocked on it; every other story is built on hand-made test geometry and Accepted records only. The size classes (story 029) are read as ADR-0010 Decision 12 and ADR-0007's `NavClass` row fix them (both Accepted), so that story is Ready.
- **`BearerId`** may not exist when story 002 starts: it makes it as Hits story 002 describes, whichever lands first.
- **World structure's classes** (`CellStates`, `GroundKinds`, `NavMaps`, the `LoadedPlace` ledger, the place harness) belong to world-structure-and-loading, which has no stories yet; stories 012, 014, 031 and 032 wait on them and say so. They are not built here.
- **Not placed in this epic**: Validation 14 (one `StrikeIssuer.answered` per strike) is Hits'; Validation 15 (Boot's check fails with edge removal or face index off) is Boot story 017's; Validation 17 (Movement AC-26) is Movement's; Validation 12's "a leg that gains less than `path_goal_tolerance` counts as no path" and "the creature does not cross the border more than twice" need a walker of legs, which is Creature behaviour's (Decision 12), so they belong in that epic; Validation 13's "a creature too large refused at data read" is the creature data's check (the roster), and story 029 gives it `class_for` -1. A creature's path walk (Decision 9's first bullet) is not in `CylinderWalker`'s interface and is left to Creature behaviour.
- **Index**: `production/epics/index.md`'s row for this epic updated to `15 stories (19 owed)`.

### Contradictions and open questions found in the records

1. **Fault per body per cell** (ADR-0010 Decision 2): "Touching `NOT_LOADED` logs one fault per body per cell", but no `WorldQuery` call names a body. Story 012 logs once per cell per place visit; the technical director should confirm or add a body parameter.
2. **The up cast's query count** (Decision 3 vs Decision 2): Decision 3 counts the up cast as "a cast with no rest info", but `sweep` as specified in Decision 2 always adds a rest info on a hit and has no switch. Either the count or the interface needs a line.
3. **Which `World3D`** (ADR-0010 Key Interfaces vs the manifest): `PhysicsWorldQuery.setup` takes the world viewport's `World3D` (architecture § 13.3), and ADR-0005's stage 9 puts `WorldDisplay` and the viewport in the tree first, but `WorldDisplay` is listed Blocked on ADR-0002. Story 014 passes the `World3D` the loader enters chunks into and records it; a ruling is needed. **Answered 2026-12-13** by ADR-0010's amendment of that day, on ADR-0002's acceptance: App hands `PhysicsWorldQuery.setup` `WorldViewport.find_world_3d()`, read once at Boot stage 9 after `WorldDisplay` and `WorldViewport` are in the tree, and that `World3D`'s `space` is the one `WorldStructure.setup` takes at stage 10 (e).
4. **Layer**: this epic says Foundation; ADR-0010 and the control manifest put the module in the Core layer. Stories keep the epic's word and cite the manifest's Core rules.
5. **`BlockReporter`'s doc comment** ("cleared when the owner takes it") is ambiguous: read in story 006 as "a report is cleared by `take_blocked`".
6. **Boot story 017's check** names `PhysicsServer3D` in `src/app/`, which Guideline 7's grep forbids outside three folders. Story 015 allows that one file by name; a ruling may move the check instead.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Query counts per step are asserted in tests (ADR-0013 D10), never times

## Lead rulings on story writing (2026-12-13)

1. A not-loaded cell's fault is logged once per cell per place visit (no query names a body): accepted for story 012.
2. The up cast in ADR-0010 Decision 3 may use `sweep` and ignore its rest info; the count rule is about cost, and the walker counts it as Decision 3 says. No switch is added.
3. Story 014 hands `PhysicsWorldQuery.setup` the `World3D` the loader enters chunks into, until `WorldDisplay` (then Blocked on ADR-0002) exists; a technical director note is owed when ADR-0002 is accepted. **Superseded 2026-12-13**: ADR-0002 was accepted and the note is given as ADR-0010's amendment of that day: the query takes `WorldViewport.find_world_3d()` at Boot stage 9, the same object as the stand-in.
4. The module is Core, as ADR-0010 and the control manifest say; this epic's "Foundation" wording yields to them.
5. A blocked-part report is cleared by `take_blocked` (story 006's reading): accepted.
6. Story 015's server-name check allows Boot story 017's one behaviour-check file by name: accepted.
7. `BearerId`: whichever story is built first creates it where ADR-0006 places it; the builder checks `src/` first. Hits story 002 is being built now and may create it.

## Producer decisions (2026-12-14)

Stories 016 to 029 written by the producer under the owner's standing instruction ("i auto approve everything", `production/decisions-for-the-owner.md`; `automation: guided`). No agent was spawned; the QA lens was applied by the producer and each story's QA Test Cases says so (QL-STORY-READY: ADEQUATE, gaps named where accepted). Each decision below that touches code is marked in its story "technical director may revise".

1. **Scope**: rows 016 to 029 of "Stories owed" written (029 is the `world_nav_classes.json` row); 030 to 034 stay owed. The Stories line is now 30 written, 5 owed.
2. **Status changes since the table**: 028 is Ready (ADR-0001 Accepted 2026-12-14; manifest 2026-12-14.2 lifts the block); owed 033 marked Ready likewise; Blocked Parts emptied. Rows 001 and 008 corrected to Complete, as their story files say. Owed 030 names the sixth amendment's Still and Dormant creatures as forgotten.
3. **Layer**: the new stories say Core, per lead ruling 4.
4. **Records**: story 016 makes `CylinderWalker`, `WalkerState`, `BodyKnobs` and `WalkEvent` as ADR-0010 Key Interfaces names them, one file each in `src/core/world_query/`. `BodyKnobs` is filled by Movement (party movement story 001) and creature data; tests use the movement GDD's starting values.
5. **Stuck** (016): the walker reports `STUCK` and still walks the step; Movement owns the `stuck_return_time` timer. The stuck overlap reuses the first piece's up cast (no extra query).
6. **`FOOTFALL`** is Movement's to emit (party movement story 007); the walker keeps `state.ground` current.
7. **Counters**: `pieces_undone_last_step` (017) and `queries_last_step` (024) are read-only counters on `CylinderWalker` for tests and the perf watch; the query bound is asserted on the walker's own count by Decision 3's rule (lead ruling 2), the fake's tallies as cross-check. Open for the technical director: an up cast under a roof costs 2 engine queries on `PhysicsWorldQuery`, up to 20 above the counted bound; story 025 prints both.
8. **Fake**: `FakeWorldQuery` gains a scripted seam (017) and Decision 5's gap rule with a `ground_rays` tally (018), discharging story 011's owed item.
9. **Air flat motion** (019): a creature (`steer_in_air` false) keeps the velocity it left the ground with in `WalkerState.carried`; the party uses the handed velocity (Movement applies `air_control`); a mover's velocity adds to either (022).
10. **4 rounds** (020): time left after the fourth round is dropped; only 021's cuts carry.
11. **Creature cap** (021): `BodyKnobs.pieces_max` 0 means "capped by `probe_rays_max` ground rays a step"; no new field.
12. **Part box** (023): ADR-0010 names the part's bounding box but the registry keeps none. Reading owed to the technical director; default the builder takes: `PartRegistrar.add_part` gains an optional `local_box`, with an overlap per creature for a part entered without one.
13. **Shared scenes**: stories 025 to 028 build their geometry in one factory, `tests/support/factories/walker_scenes.gd`; 027 adds `tests/support/fakes/scripted_parts_owner.gd`.
14. **Nav classes** (029): the file uses `NavClass`'s field names in the `rows` form of `world_ground_kinds.json`, so place pipeline story 013's switch from its stand-in (`tools/place/data/place_nav_knobs.json`) is a path change made by that epic, not here; the existing `NavClass` record is reused. The climb is held to 0.125 too, and the list must rise strictly in radius and height (file order is the class index). `class_for` lives in a new `NavClasses` in `src/core/nav_query/`.
15. **Estimates** (proposals): 016 M, 017 M, 018 L, 019 M, 020 L, 021 S, 022 L, 023 M, 024 M, 025 M, 026 M, 027 L, 028 M, 029 S. Critical path for party movement: 016, 017 (unlocks its 005), then 018 to 020 (006, 009), 021 and 024 (014), 022 (010), 028 (008).

## Lead rulings (2026-12-14)

1. Story 023's part box: `PartRegistrar.add_part` takes an optional `local_box`. A part added without one falls back to an overlap test per creature. Accepted. The technical director may revise it in ADR-0010's next amendment.
2. Story 024's count under a roof: the up cast is a motion-only cast with no rest info, so it costs 1 engine query, as Decision 3 counts. `PhysicsWorldQuery` gains a motion-only up cast for this. The bound is asserted on the engine's own count, and story 025 prints both counts.
3. The two first measurements (the creature-top slide in 020, deep water's return time in 028) report a failure. They never work around it.
4. The producer's decisions 1 to 15 are accepted.

## Lead rulings (2026-12-14, stories 016 and 017)

1. Piece count `clampi(ceili(length / ground_probe_step - 0.000001), 1, pieces_max)`. Accepted.
2. The walker writes the body back (`MoverRegistry.set_body`, `set_last_ground`) at the end of `step`. Story 018 builds it, because it is the first story whose ground must last to the next step.
3. `CylinderWalker._init` takes `kinds: GroundKinds`, injected. Tests hand `StandInGroundKinds`, the game hands world structure's real view (world-structure story 005). Story 018 adds the argument.
4. "At most 3 slides" is at most 3 casts per lifted sweep, the first and up to 2 turns. That matches Decision 3's count and story 024's bound. Accepted.
5. Progress is measured along the piece's own flat direction. Accepted.
6. The wall turn removes the part along the contact's flat normal and drops y. Accepted. It agrees with the plane projection on an upright wall.
7. Criterion 3's 30 degrees is the ghost normal's tilt off the wall's, with motion parallel to the wall. Accepted.
8. The fake's ghost lets a sweep leave along its normal. Accepted.
9. Criterion 2's slope case uses a 0.02 m lift under a roof box. Accepted, because the full lift cannot meet the slope within one piece.
