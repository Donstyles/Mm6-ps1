# Epic: World queries, bodies and navigation

> **Layer**: Foundation (Platform `core/world_query` and `core/nav_query`)
> **GDD**: docs/architecture/architecture.md (§ 6.6 and § 6.7. Platform module, no system GDD; its requirements are Movement's, Creature behaviour's and Hits')
> **Architecture Module**: `src/core/world_query/` (`WorldQuery`, `CylinderWalker`, `MoverRegistry` and its narrow views, `PartMover`), `src/core/nav_query/` (`NavQuery`, `PathQueue`)
> **Milestone**: 2 (The walk) for `WorldQuery`, `CylinderWalker` and the `MoverRegistry`; navigation is first needed at Milestone 3
> **Status**: Ready (parts Blocked: ADR-0001)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 15 stories written, 19 owed (see Stories below)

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

- Real-place stories and bake data: **Blocked until ADR-0001 is accepted** (ADR-0010, Depends On and Guidelines). Every query is built and tested on hand-built test geometry now.

## Stories

Stories 001 to 007 deliver the `MoverRegistry` and its views first, so Hits can go on: **story 002 makes `MoverRegistry`** (the constructor Hits story 007 takes), story 004 its `bodies_along` (Hits stories 012 and 015). Stories 008 to 015 make `WorldQuery` whole and swap the `NoWorldQuery` stand-in for `PhysicsWorldQuery` at Boot stage 9. Each story depends only on earlier ones; cross-epic needs are named in each story's Dependencies.

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 001 | [The collision knobs are one sealed record read at Boot, and a value outside its range is refused](story-001-collision-knobs-checked-at-load.md) | Logic | Ready | 2 | ADR-0010, ADR-0007, ADR-0013 |
| 002 | [The `MoverRegistry` holds every body as an upright cylinder in a 4 m grid, and finds the bodies near a point or in a box](story-002-mover-registry-holds-bodies-in-a-grid.md) | Logic | Complete | 2 | ADR-0010, ADR-0005 |
| 003 | [`clip_move` stops a body's flat move at the first body it touches and slides it once along that body](story-003-clip-move-stops-a-body-at-another.md) | Logic | Complete | 2 | ADR-0010 |
| 004 | [`bodies_along` lists the bodies a padded line meets, nearest first, ties by bearer order, the shooter left out](story-004-bodies-along-a-line-in-order.md) | Logic | Complete | 2 | ADR-0010 |
| 005 | [A part is entered through `PartRegistrar`, moved only through the one `PartMover`, and its motion reads as moved only in the frame it moved](story-005-parts-moved-only-through-the-part-mover.md) | Logic | Complete | 2 | ADR-0010, ADR-0005 |
| 006 | [A blocked part is reported once and taken once, and each body's last ground hit is read through `BodyGroundView`](story-006-block-reports-and-the-ground-view.md) | Logic | Complete | 2 | ADR-0010, ADR-0005 |
| 007 | [App builds the `MoverRegistry` at Boot stage 9 from the collision knobs and takes its `PartMover`](story-007-app-builds-the-mover-registry-at-stage-9.md) | Integration | Complete | 2 | ADR-0005, ADR-0010, ADR-0007 |
| 008 | [`WorldQuery` is whole: its five questions, masks and records, and a `FakeWorldQuery` that answers from scripted shapes and counts each kind of call](story-008-world-query-base-records-and-fake.md) | Logic | Ready | 2 | ADR-0010, ADR-0005 |
| 009 | [`PhysicsWorldQuery.ray` keeps to its mask, tells a part from a chunk by its RID, and follows the start rule in every case](story-009-physics-ray-masks-kinds-and-start-rule.md) | Integration | Complete | 2 | ADR-0010 |
| 010 | [`sweep` stops an upright cylinder short of what it meets, leaving out one part if asked, and only `overlap` says what a cylinder stands inside](story-010-physics-sweep-and-overlap.md) | Integration | Complete | 2 | ADR-0010 |
| 011 | [`ground_at` finds ground on the middle line, and a gap narrower than the body counts as ground by the gap rule](story-011-physics-ground-and-the-gap-rule.md) | Integration | Complete | 2 | ADR-0010 |
| 012 | [A cell that is not queryable is a wall to every body and a blocking hit to every ray, and touching it logs a fault](story-012-not-loaded-is-a-wall.md) | Integration | Complete | 2 | ADR-0010, ADR-0008 |
| 013 | [A hit carries the ground kind of the face it struck, and the fall-out height comes from the held place](story-013-ground-kinds-and-the-fall-out-height.md) | Integration | Blocked (ADR-0001) | 2 | ADR-0010, ADR-0008, ADR-0001 |
| 014 | [App builds `PhysicsWorldQuery` at Boot stage 9, every owner is handed the real one, and the `NoWorldQuery` stand-in is deleted](story-014-app-hands-the-physics-world-query.md) | Integration | Ready | 2 | ADR-0005, ADR-0010, ADR-0008 |
| 015 | [No source file outside the world query, navigation and world folders names the physics or navigation servers](story-015-engine-servers-named-only-in-three-folders.md) | Integration | Complete | 2 | ADR-0010 |

### Stories owed (not yet written)

The run ran short of turns. These are planned in this order, each depending only on earlier ones; write them with `/create-stories world-queries-and-navigation` (it numbers on from 016 and never rewrites the stories above).

| # | Planned story | Type | Status when written | Milestone | Depends on | ADR |
|---|---------------|------|---------------------|-----------|------------|-----|
| 016 | `CylinderWalker` walks flat ground in pieces of at most `ground_probe_step` with an up-cast lift; the stuck test is a lifted overlap (D3 steps 2a, stuck) | Logic | Ready | 2 | 003, 008 | ADR-0010 |
| 017 | A lifted sweep slides at most 3 times, a seam retries once, and a piece with no progress is undone (D3 step 2b; Validation 10) | Logic | Ready | 2 | 016 | ADR-0010 |
| 018 | Each piece's ground: walkable sets the feet, `cannot_stand` and a steep rise are walls, steep and not above slides, none leaves the ground; gap widths; the Sliding motion (D3 step 2c, D5; Validation 10) | Logic | Ready | 2 | 017 | ADR-0010 |
| 019 | The air step falls exactly, `landed(height, speed)` is exact, `cannot_stand` ground is no landing, and feet below the fall-out height report `FELL_OUT` (D4, D9) | Logic | Ready | 2 | 018 | ADR-0010, ADR-0004 |
| 020 | A foot on a lip is carried clear before falling, a wall in the air is a step-up try, a creature's top is no landing (`stuck` with no room), and a step runs at most 4 rounds (D4; Validation 6) | Logic | Ready | 2 | 019 | ADR-0010 |
| 021 | Motion cut by `pieces_max` or a creature's ray cap is carried into the next step, so a lunge ends at the same place at every step (D3, D9, P13) | Logic | Ready | 2 | 020 | ADR-0010, ADR-0013 |
| 022 | The party rides a part (feet and facing), is pushed by parts in `part_id` order, and a blocked carry is reported (D6 step 2, D7's `MASK_WORLD` on a mover) | Logic | Ready | 2 | 006, 021 | ADR-0010 |
| 023 | Parts push creatures out (`push_by_part`), clipped against bodies, with no query in a frame where no part moved (D6 step 3) | Logic | Ready | 2 | 022 | ADR-0010 |
| 024 | The walker's queries a step are bounded: typically 3 a piece, at most 419 + 2 per pushing part a frame for the party (D3; ADR-0013 D10 counts) | Logic | Ready | 2 | 023 | ADR-0010, ADR-0013 |
| 025 | On a real space, P1 and P12 at step lengths 1/240 to 0.2 s end where expected and give identical logs twice (Validation 2) | Integration | Ready | 2 | 024, 011 | ADR-0010, ADR-0004 |
| 026 | On a real space, P3's seams give no blocked piece or fall, and P4's landing and gaps match (Validations 3, 4) | Integration | Ready | 2 | 025 | ADR-0010 |
| 027 | On a real space, P2's moving parts and a door or lift closing on a creature never leave a body inside a part, identically twice (Validations 5, 7) | Integration | Ready | 2 | 026 | ADR-0010 |
| 028 | Deep water: wading stops at the edge wall, a fall onto it is returned `cannot_stand`, a bridge deck and a carrying part are not blocked (Validation 8) | Integration | Blocked (ADR-0001) | 2 | 027, 013 | ADR-0010, ADR-0001 |
| 029 | The size classes are read from `world_nav_classes.json` (multiples of 0.125 or the file is refused), and `class_for` picks the smallest that fits (D12; Validation 13) | Logic | Ready | 3 | 001 | ADR-0010, ADR-0007 |
| 030 | `PathQueue` serves first in, first out, `paths_per_frame_max` a frame; a newer ask keeps its place; a forgotten creature is never served; 24 creatures all served within `ceil(24 / paths_per_frame_max)` frames (D13; Validation 11); `FakeNavQuery` | Logic | Ready | 3 | 029 | ADR-0010, ADR-0013 |
| 031 | `ServerNavQuery` searches only the 3 x 3 cells round the start and answers `REACHED`, `NEAREST` (also at the window's edge for a far goal), `NONE` or `NOT_READY` (D12; Validation 12, the query's parts) | Integration | Ready | 3 | 030, 012 | ADR-0010, ADR-0008 |
| 032 | App builds `nav_query` and `path_queue` at stage 9, `PathQueue.serve` runs first in `w2_creatures`, and `area_left` empties the queue (ADR-0005 D9, ADR-0004 D2, D13) | Integration | Ready | 3 | 031, 014 | ADR-0005, ADR-0004, ADR-0010 |
| 033 | On a real bake, P1 to P4 and P9 give 0 blocked pieces on walkable paths, and P10's path costs are measured (Validations 20, 21) | Integration | Blocked (ADR-0001) | 3 | 028, 032 | ADR-0010, ADR-0001, ADR-0013 |
| 034 | On the reference machine, async navigation iterations and the party's and parts' move costs are measured (advisory) (Validations 22, 23) | Integration | Ready (advisory) | 3 | 032 | ADR-0010, ADR-0013 |
| 035 | `MoverRegistry` answers a body's feet, radius and height in one lookup, and `bodies_near` gets cheaper, with the same answers and order (from Hits story 037: about 1.9 ms of the busiest Hits frame in the container is these calls) | Logic | Ready | 2 | none | ADR-0010, ADR-0013 |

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
