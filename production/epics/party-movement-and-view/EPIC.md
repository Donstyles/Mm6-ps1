# Epic: Party movement and the party view

> **Layer**: Core
> **GDD**: design/gdd/party-movement-and-camera.md
> **Architecture Module**: `src/gameplay/movement/` (the `w4_bodies` step, `step_view`, `push_sink()`, `place_at`, `PartyViewKeeper`, `EyePoseSource`, `ViewLending`)
> **Milestone**: 2 (The walk): walking, looking and falling
> **Status**: Ready (parts Blocked: ADR-0001, ADR-0003)
> **Unblocked 2026-12-13**: ADR-0002 Accepted (its parts lifted; ADR-0001 and ADR-0003 are still Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories party-movement-and-view`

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
- Real-place stories and bake data: **Blocked until ADR-0001 is accepted** (ADR-0010); the parts of TR-movement-001, -008, -022 that rest on the bake, and TR-movement-017 whole.
- The camera write, `ViewKick` and `PictureView` are the render bridge's (period-rendering epic): **Unblocked 2026-12-13: ADR-0002 Accepted** (ADR-0017 D5, D6; manifest 2026-12-13.2, Blocked Until Accepted). Movement's own view values were never blocked.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/party-movement-and-camera.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- The same ground and the same falls at 30, 60 and 144 steps a second, proved by test
