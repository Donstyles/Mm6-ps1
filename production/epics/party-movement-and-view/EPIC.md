# Epic: Party movement and the party view

> **Layer**: Core
> **GDD**: design/gdd/party-movement-and-camera.md
> **Architecture Module**: `src/gameplay/movement/` (the `w4_bodies` step, `step_view`, `push_sink()`, `place_at`, `PartyViewKeeper`, `EyePoseSource`, `ViewLending`)
> **Milestone**: 2 (The walk): walking, looking and falling
> **Status**: Ready (stories written 2026-12-14; saved fields Blocked: ADR-0003)
> **Unblocked 2026-12-13**: ADR-0002 Accepted (its parts lifted)
> **Unblocked 2026-12-14**: ADR-0001 Accepted (real-place stories and bake data lifted); ADR-0020 Accepted. ADR-0003 is still Proposed
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-14.1
> **Stories**: 17 stories (17 Ready, 0 Blocked; saved fields not written, Blocked on ADR-0003): see Stories below

## Overview

Party movement and camera is how the player's hands become walking and looking. The four heroes move as one body seen from its eyes; it climbs steps, falls off edges, wades, presses through creatures and rides lifts (GDD Overview).

ADR-0010 gives it the body: one upright cylinder moved by the shared `CylinderWalker`, one step per drawn frame of `world_step`, swept so it never tunnels, sliding on walls, with exact falls and a safe-ground trail. ADR-0017 gives it the view's values: the eye pose (for aim, Interaction, the read and sight), the shown pose (for the listener, Figures and the HUD), and the drawn pose (with Combat presentation's kick) that only the render bridge writes to the camera. Play modules are typed on `EyePoseSource`. ADR-0018 places it among the play modules; it reads `party_walk_speed` from Heroes and party and the `move` and `look` actions from Input.

Everything Milestone 2 asks of walking, looking and falling is buildable on hand-built test geometry now. The walk through a real place waits on ADR-0001. The picture no longer waits on a record: ADR-0002 was accepted on 2026-12-13, and the picture is built by the period-rendering epic.

Risks: Knowledge risk HIGH. The depth precision at `view_near` 0.1 m needs a real graphics card (TR-movement-014, Known Gaps). The world's measure on a built place (TR-movement-017) has no Accepted record at all.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0010: Collision, bodies and navigation | The engine holds only static bodies; party and creature cylinders live in the `MoverRegistry`; every world question goes through `WorldQuery`; one `CylinderWalker`; one nav map per size class, 3 x 3 cells, first-in first-out `PathQueue` | HIGH |
| ADR-0017: The party view | Movement owns the view's values (eye, shown and drawn poses, `ViewLease`); the render bridge alone writes the one `Camera3D`, once a frame in `f6_present` | HIGH |
| ADR-0018: The play modules' contracts | The five play modules see each other only through narrow bases written whole; `HarmReceivers` for heroes and creatures; rules as pure static functions over records, one state store per module, the module class as glue | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0009: Input | Our own action layer over raw events: one `_input` buffers, `read_input` first in `f2_input` stamps on the interface clock; contexts from Game flow; bindings are data | HIGH |
| ADR-0008: Scene management and area loading | A whole place loads behind Loading; `PlaceRoot` swaps one `Place` node; `LeavePlaceTask` and `LoadPlaceTask`; every RID kept in one ledger and freed by hand | HIGH |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |
| ADR-0012: Sound | One Node behind `SoundRequests`; every rule kept on our clocks; a fixed pool of voice buses with panners; the limiter on Sound's own out bus; tests use a recording `VoiceOutput` | MEDIUM |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |
| ADR-0015: Settings and the options file | Options and bindings in two `user://` files, each versioned with migrations; owners' option rows as data; a lenient reader; App's `OptionsHandout` hands typed options to each owner | MEDIUM |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-movement-001 | The party is one upright cylinder, flat at both ends, r `body_radius` 0.4, h `body_height` 1.8 | ADR-0010 ✅; part rests on ADR-0001 (Proposed): Blocked |
| TR-movement-002 | One step per drawn frame of `world_step`; no fixed step; same ground at 30, 60, 144 fps | ADR-0004, ADR-0010 ✅ |
| TR-movement-003 | Look from stick (rate, interface clock, a frame counted no longer than `max_world_step`) and mouse (distance); pitch limit; nothing smoothed | ADR-0004, ADR-0009 ✅ |
| TR-movement-004 | Walking speed is H&P's `party_walk_speed` (floor 1.5 m/s), changed only by modifiers (a bow's draw is `act_feet`, R92); start, stop, slow walk | ADR-0005 ✅ |
| TR-movement-005 | Steps to `step_height` 0.4 m, slopes to `max_slope` 40°, ground tested on the middle line in pieces of `ground_probe_step`, gap under the middle narrower than `body_radius` is ground | ADR-0010 ✅ |
| TR-movement-006 | Falls, exact height and speed announced; landing charged at the end of the movement phase | ADR-0004, ADR-0010 ✅ |
| TR-movement-007 | Wall slides at any step length; never sticks; swept, no tunnelling | ADR-0010 ✅ |
| TR-movement-008 | Wading kinds; deep water's edge a wall to the party and creatures, walking, pushed or lunging; shots and sight pass over; a fall onto deep water is no landing | ADR-0010 ✅; part rests on ADR-0001 (Proposed): Blocked |
| TR-movement-009 | Creatures solid at first, pressed through after `shove_delay`; barring creatures always walls; a creature's top is not ground | ADR-0010 ✅ |
| TR-movement-010 | Pushes from other systems added to the walk and fading over `push_decay_time`; a weaker push ignored | ADR-0010 ✅ |
| TR-movement-011 | Riding movers exactly; never crushed; a mover moving up or down onto the body is blocked; a push aside only along the mover's flat movement; blocked reported to the owner; may stop one frame short | ADR-0004, ADR-0010 ✅ |
| TR-movement-012 | Safe ground trails one second on still ground; returns with `fell_out`, `cannot_stand`, `stuck` on the step the cause is met | ADR-0010 ✅ |
| TR-movement-013 | Placing the party at a point and facing; nearest free ground within `place_search`; a load restores safe ground | ADR-0008 ✅ |
| TR-movement-014 | The view: one camera, `view_fov` 50 to 75°, drawn from 0.1 m, step bob, landing dip, step smoothing, a borrowed view (one borrower, forced eased return), the view line | ADR-0015, ADR-0017 ✅ |
| TR-movement-015 | Queryable each frame: position, speed and direction, facing, on ground / in air / sliding / on a mover, the view line | ADR-0005, ADR-0006 ✅ |
| TR-movement-016 | Saved: position, facing, area, safe ground; permanent | ADR-0005 ✅; part rests on ADR-0003 (Proposed): Blocked |
| TR-movement-017 | The world's measure checked on a built place: passages 1.0 x 2.0 m, risers, slopes, platforms 1.6 m, gaps 3.5 / 4.5 m, arrival points on still ground, every walkable face named | ❌ No ADR (ADR-0001 Proposed) |
| TR-movement-018 | A step makes at most 2 world queries plus 3 a piece on open ground, never more than 419 plus 2 a pushing part, the same with 30 creatures as none, no new objects; 0.5 ms advisory | ADR-0010, ADR-0013 ✅ |
| TR-movement-019 | Announces footfall (ground kind), left ground, landed (height, speed), returned (cause), placed, pressed through (which creature), in the order they happened | ADR-0006, ADR-0010 ✅ |
| TR-movement-020 | Each footfall asks for the step of that ground kind, placed at the party; landings louder by speed; the sound listener is the view every frame | ADR-0010, ADR-0012 ✅ |
| TR-movement-021 | The lip carry: past an edge by its middle, the body is carried outward at `slide_speed` until clear of the lip, then falls, height from where the fall began | ADR-0010 ✅ |
| TR-movement-022 | Each area's data marks its lowest point and the places the party cannot stand (besides deep water) | ADR-0008, ADR-0010 ✅; part rests on ADR-0001 (Proposed): Blocked |

**Requirements covered by Accepted ADRs**: 21 / 22 (4 of them with a part resting on a Proposed record, listed under Blocked parts)

### Untraced Requirements

- TR-movement-017: its only decision is ADR-0001, still Proposed. Its story is Blocked on that record.

⚠️ 1 requirements in Party movement and the party view have no Accepted ADR. Their stories will be written with no governing ADR, or Blocked on a Proposed one. Run `/architecture-decision` first if they need a decision, or go on and accept the gap. (Decision for this run: the gap is accepted; each is Blocked on its named record, which the roadmap's Milestone 1 exit requires accepted.)

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Movement's saved fields: **Blocked until ADR-0003 is accepted** (ADR-0010 G5); TR-movement-016.
- Real-place stories and bake data: **Unblocked 2026-12-14: ADR-0001 Accepted** (manifest 2026-12-14.1). TR-movement-001, -008, -022's bake parts and TR-movement-017 are in stories 008, 011, 016 and 017.
- The camera write, `ViewKick` and `PictureView` are the render bridge's (period-rendering epic): **Unblocked 2026-12-13: ADR-0002 Accepted** (ADR-0017 D5, D6; manifest 2026-12-13.2, Blocked Until Accepted). Movement's own view values were never blocked.

## Stories

Written 2026-12-14 by the producer (`/create-stories`, `workflow: full`, `story_granularity: fine`, `qa.level: full`). Ready means the story's records are Accepted; "starts when" names unbuilt work in other epics it waits on.

| # | Story | Type | Estimate | Status | Depends on | ADR |
|---|-------|------|----------|--------|------------|-----|
| 001 | [Movement's knobs, view knobs, stat rows and option rows are data, checked at Boot](story-001-movement-knobs-checked-at-load.md) | Logic | M | Complete | none | ADR-0017, ADR-0010, ADR-0007, ADR-0015 |
| 002 | [`look` turns and tilts by exactly this frame's value](story-002-look-turns-and-tilts.md) | Logic | S | Complete | 001 | ADR-0009, ADR-0004, ADR-0017, ADR-0018 |
| 003 | [Target speed by formula 3 with its floor, eased by formula 4](story-003-target-speed-and-easing.md) | Logic | M | Complete | 001 | ADR-0018, ADR-0010 |
| 004 | [Pushes fade; a weaker push is ignored; `push_sink()` records](story-004-pushes-fade-and-the-weaker-is-ignored.md) | Logic | S | Complete | 001 | ADR-0010, ADR-0018, ADR-0006 |
| 005 | [The `w4_bodies` step walks the cylinder through `CylinderWalker`, held when the world is held](story-005-movement-step-walks-the-body.md) | Integration | L | Complete | 001-004 | ADR-0010, ADR-0004, ADR-0009, ADR-0018, ADR-0005 |
| 006 | [Steps, slopes, falls and gaps at any speed and step length](story-006-steps-slopes-falls-and-gaps.md) | Integration | L | Complete | 005 | ADR-0010, ADR-0004 |
| 007 | [Six announcements in one burst, in the order they happened](story-007-announcements-in-the-order-they-happened.md) | Integration | M | Complete | 006 | ADR-0006, ADR-0010 |
| 008 | [Wading, deep water's edge, and no landing on deep water](story-008-wading-and-deep-water.md) | Integration | M | Ready (starts after WQ 028) | 006 | ADR-0010, ADR-0001 |
| 009 | [Creatures pressed through; barring creatures walls; a creature's top no landing](story-009-creatures-are-pressed-through.md) | Integration | M | Complete | 007 | ADR-0010, ADR-0018 |
| 010 | [Riding movers; pushed aside or the mover reported blocked](story-010-riding-movers.md) | Integration | M | Complete | 006 | ADR-0010, ADR-0004 |
| 011 | [Safe ground, the three returns, and `place_at`](story-011-safe-ground-returns-and-placing.md) | Integration | L | Complete | 007, 008 | ADR-0010, ADR-0008, ADR-0017 |
| 012 | [`PartyViewKeeper`'s eye pose: smoothing, bob, dip, the view line](story-012-eye-pose-bob-dip-and-smoothing.md) | Logic | M | Complete | 001, 002 | ADR-0017, ADR-0015 |
| 013 | [Borrowing through a lease and the eased return](story-013-borrowing-and-the-eased-return.md) | Logic | M | Complete | 012 | ADR-0017, ADR-0004, ADR-0006 |
| 012b | [Movement drives the eye: the keeper and the eye lift are fed every step, held or not](story-012b-movement-drives-the-eye.md) | Integration | S | Complete | 012, 013 | ADR-0017, ADR-0010 |
| 013b | [The keeper answers the return fade: 1 on a return, easing to 0 over `return_fade`](story-013b-the-return-fade-amount.md) | Logic | S | Complete | 011, 013 | ADR-0017 |
| 014 | [The same at 30, 60 and 144 steps a second; bounded queries, no new objects](story-014-same-at-any-step-rate-and-bounded-work.md) | Integration | M | Complete | 006, 009-012 | ADR-0010, ADR-0004, ADR-0013 |
| 015 | [App builds Movement, hands the keeper and push sink, wires announcements and sounds](story-015-app-builds-movement-and-hands-the-view.md) | Integration | M | Complete (landing loudness to 015b; bridge, Hits lines to their stories) | 005, 007, 011, 013 | ADR-0005, ADR-0017, ADR-0006, ADR-0004, ADR-0012, ADR-0018 |
| 016 | [The world's measure checked on a built place; the gate court lists nothing](story-016-the-worlds-measure-checked-on-a-built-place.md) | Integration | M | Done 2026-12-14 (check fails the bake; gate court lists nothing; 7 tests) | 001 | ADR-0001, ADR-0010, ADR-0020 |
| 017 | [First-person walk through the baked gate court, drawn by the render bridge](story-017-first-person-walk-through-a-baked-place.md) | Visual/Feel | M | In Review 2026-12-14 (frames and log retained; game-designer and art-director sign-offs awaiting) | 014, 015, 016 | ADR-0017, ADR-0010, ADR-0008, ADR-0001 |
| 018 | [Footfalls count ground walked in plan, so a stair's risers neither jolt the bob nor quicken the steps](story-018-footfalls-count-ground-walked-in-plan.md) | Logic | S | Done 2026-12-14 (risers not counted as walked ground; 2 tests, seen failing first) | 017 | GDD formula 7 |

17 stories: 5 Logic, 11 Integration, 1 Visual/Feel; 0 Blocked. Critical path: 001, 002 to 004, 005, 006, then 007/009/010/011 in parallel with 012, 013, then 014, 015, 017. The longest wait is outside this epic: world-queries stories 016 to 024 and 028 (`CylinderWalker`), owed and not yet written.

Not written (Blocked until ADR-0003 is accepted): Movement's saved fields (TR-movement-016; AC-25; `register_fields`, `FieldWriter`, a placing from a load restoring saved safe ground). Write it with `/create-stories party-movement-and-view` once ADR-0003 is accepted; it numbers on from 018.

QL-STORY-READY: the QA lens was applied by the producer (no agent spawned, by the coordinator's instruction): 15 ADEQUATE, 2 GAPS accepted (009: rests on ADR-0010 Validation 6, NOT MEASURED; 015: rests on the open footfall-sound ruling). Each story's QA Test Cases names its edge cases; full Given/When/Then specs can still be generated with `/qa-plan party-movement-and-view`.

## Producer decisions (2026-12-14)

Made by the producer without asking, under the owner's standing approval ("i auto approve everything") and `automation: guided`, by the coordinator's instruction.

1. **No duplication of existing code.** The 4 scripts in `src/gameplay/movement/` (`ViewPose`, `EyePoseSource`, `PartyViewSource`, `ViewKnobs`, with their `.uid` files) were made by period-rendering story 005 under its lead ruling 14 (commit 7ffe6bc). No story re-makes them: story 001 adds `ViewKnobs`' schema, file and cross checks; story 012 builds `PartyViewKeeper` on the existing bases.
2. **`CylinderWalker` is not built here.** It does not exist yet (`src/core/world_query/` has `WorldQuery`, `PhysicsWorldQuery`, `MoverRegistry` and the records, no walker). It is world-queries-and-navigation's, planned there as owed stories 016 to 028. Movement's stories use it and say which owed story each waits on; they are Ready (their records are Accepted), not Blocked, since Blocked is kept for a record's status. Escalation: those owed stories are now this epic's critical path; the world-queries epic should write them next.
3. **ADR-0003 in Depends On.** ADR-0010, ADR-0005 and ADR-0018 list ADR-0003 (Proposed) among their dependencies, for saving only. As the control manifest does, only the save parts are treated as blocked; every other story is Ready.
4. **ADR-0001 accepted.** Its blocks are lifted: deep water (008) and the cannot-stand kinds (008, 011), the world's measure (016) and the first walk on a baked place (017) are Ready. TR-movement-017 has its governing record now.
5. **Saved fields not written** (the epic's own rule, "no story is written for these parts until the record is accepted").
6. **No jump.** The aim named "jump"; GDD rule 8 says the party cannot jump, crouch, swim or climb (AC-10). No jump story is written; the aim's "fall and jump" is met by falls off ledges and down drops (006). ADR-0020 compares `pvs_jump_rise` with "Movement's largest jump rise": that figure is 0 and lives in no file; the place pipeline's bake check should read it as 0. Rule 8 is the GDD's first open question for the owner; a jump would need a GDD change, an ADR-0010 amendment and new bake figures.
7. **ADR-0020 adds no Movement work** beyond what the stories already give: the party's feet each frame (005, read by `CreatureActivity` to find the party's piece) and `eye_height` from data (001) for the bake's eye samples. `floor_gap` (2.5 m) governs hearing across floors, which is Creature behaviour's rule, and is checked in story 016 only as data the report may cite.
8. **The camera is the render bridge's.** The camera write, `ViewKick` and `PictureView` are period-rendering stories 007 and 008; `src/render/render_bridge.gd` was read only (another builder is editing it). Movement hands the keeper to `RenderBridge.setup` (015); the first picture of the walk is story 017, which waits on period-rendering story 007.
9. **The return fade picture** (AC-19's far-haze frame clearing over `return_fade`) has no owner in the records: Movement exposes the return frame and `return_fade`, and no story here draws it. Flagged for the technical director: the render bridge or the HUD.
10. **Footfall sounds.** ADR-0012 lets only the kit step and F6 steps before Sound's ask for sound, so Movement cannot ask from `w4_bodies`. Story 015 defaults to a small Movement `f6_present` step and records the lead ruling needed.
11. **The world's measure check** (TR-movement-017) has no owner in any other epic (searched 2026-12-14), so story 016 builds it as a bake step reading Movement's figures from data. Its first run is the gate court, not the GDD's combat room, which is not built.
12. **Barring creatures.** If the roster's narrow view has no barring query when story 009 starts, the story uses a small base of its own with a fake and records a lead ruling needed.
13. **Granularity.** `story_granularity` resolves to `fine` (one criterion a story); followed as the other epics do, one behaviour a story with the criteria that share its code and test (2 to 5). 17 stories, one over the aimed 16: the world's measure check (016) had no other home.
14. **Phase 6 ask** ("May I write these stories"): taken as yes. `production/epics/index.md` was not updated: this run writes only inside this epic's folder; its row should read `17 stories`.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/party-movement-and-camera.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- The same ground and the same falls at 30, 60 and 144 steps a second, proved by test

## Lead rulings (2026-12-14)

1. ADR-0003 was accepted on 2026-12-14 (manifest 2026-12-14.2). The saved-fields story (TR-movement-016, AC-25) is now owed as story 018, written with the next batch.
2. No jump. The GDD's rule 8 stands: the party cannot jump, and ADR-0020's `pvs_jump_rise` reads 0. Falls are story 006.
3. Footfall and landing sounds: a small Movement `f6_present` step asks for them, because ADR-0012 takes sound requests only from F6 steps. Accepted.
4. The return-fade picture (AC-19) is drawn by the render bridge, which owns every write to the picture (ADR-0017 D5). Movement hands the fade amount through `PartyViewSource`. The technical director names it in ADR-0017's next revision.
5. Barring creatures (story 009): if the roster's view has no barring query, story 009 uses its own small base with a fake. Accepted.
6. Passage and platform marks (story 016): the fallback to every opening and every carrying part stands until place-pipeline story 019's marks exist.
7. The critical path is world-queries stories 016 to 028 (`CylinderWalker`). They are written next.

## Lead rulings (2026-12-14, stories 001 to 004)

1. `MovementSchema` is registered in `BootStages.shipped_schemas()`.
2. `BodyKnobs` moved to `src/core/world_query/body_knobs.gd`, where ADR-0010 puts it. Its class name is unchanged.
3. `MovementStatRow` stands until Heroes and party's `StatDef` exists. Then `MovementSchema` makes `StatDef` rows and `MovementStatRow` goes.
4. Look signs: Input's `look` is screen-shaped (x right, y down), and yaw grows to the left (ADR-0017), so a turn to the right lowers the yaw. AC-03 counts the turn to the right. Story 005 and the GDD's AC-03 use these words.
5. A push with an upward part is flattened and made unit length again, so it keeps its full speed. Accepted. The GDD's push rule is read this way.
6. The builder's other choices (row checks for checks the ranges already enforce, the field-of-view top read from the option row, `pieces_max` held to 20, `PUSH_SPENT_SHARE`) are accepted.
