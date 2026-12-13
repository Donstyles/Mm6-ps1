# Architecture Traceability Index

Last Updated: 2026-12-13
Engine: Godot 4.7.2 (GDScript)

Written by the architecture review of 2026-12-13 (`docs/architecture/architecture-review-2026-12-13.md`).
Every requirement id is from `docs/architecture/tr-registry.yaml`; the wording here is the registry's.
A row is ✅ only when every decision record it names is `Accepted`. A row that names a record
still `Proposed` is 🟡 and says which: the decision is written, but stories that rest on it stay
blocked until that record is accepted.

## Coverage Summary

- Total requirements: 286, from 13 design documents
- ✅ Covered by accepted records: 261 (91.3%)
- 🟡 Covered, resting on at least one record still Proposed: 25 (8.7%)
- ⚠️ Partial: 0
- ❌ Gaps: 0
- ❓ Not assessed: 0

Records accepted (13): ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0008, ADR-0009, ADR-0010, ADR-0011, ADR-0012, ADR-0013, ADR-0015, ADR-0017, ADR-0018.
Records still Proposed (4): ADR-0001, ADR-0002, ADR-0003, ADR-0014.

| Record still Proposed | Requirements that name it |
|---|---|
| ADR-0001, How places are made | 9 |
| ADR-0002, The rendering path | 7 |
| ADR-0003, What a save can identify | 4 |
| ADR-0014, Figures: baked light, shade, shadow and animation on our clocks | 8 |

How the grades were reached: four readers each took a share of the 270 requirements against the
records and graded them (232 covered, 20 partial, 18 not covered). The records were then amended and
three more were written (ADR-0015, ADR-0017, ADR-0018), and a fifth reader re-read those 38 rows
against the amended records with a line quoted for each: all 38 are now answered. The other 232 rows
keep their first grade; the three later records are added to a row where their own requirements table
names its id.

## Full Matrix

| Requirement ID | GDD | System | Requirement | ADR Coverage | Status |
|---|---|---|---|---|---|
| TR-input-001 | input-and-bindings.md | Input | Keyboard+mouse and controllers read, no touch; device kind taken from the event's class, never `device == 0` (4.7 device ids) | ADR-0009 Decision 4 | ✅ Covered |
| TR-input-002 | input-and-bindings.md | Input | Systems read named actions, never keys; the action list is data | ADR-0009 Decision 1, Decision 10 | ✅ Covered |
| TR-input-003 | input-and-bindings.md | Input | Contexts; live context from Game flow's top mode, applied at the next input step; held inputs go Waiting on a change, `navigate` included; only `move`, `look`, `scroll` read held inputs at once | ADR-0009 Decision 6; ADR-0004 Decision 1, Decision 3 | ✅ Covered |
| TR-input-004 | input-and-bindings.md | Input | Default bindings as data; two slots per action per device kind; reserved inputs outside the slots | ADR-0009 Decision 10 | ✅ Covered |
| TR-input-005 | input-and-bindings.md | Input | Run-time rebinding with rule 7's checks (clash swap, refused swap, essentials, no typing key on `delete`); Capture with `capture_timeout` on the interface clock, multi-direction capture applied whole | ADR-0009 Decision 9 | ✅ Covered |
| TR-input-006 | input-and-bindings.md | Input | Active device by formula 7 (`switch_stick_min`, `switch_mouse_min`, `switch_window`); unchanged during Capture | ADR-0009 Decision 4 | ✅ Covered |
| TR-input-007 | input-and-bindings.md | Input | Pointer position given to the interface in units; hidden or shown by active device and context | ADR-0009 Decision 12; ADR-0011 Decision 5 | ✅ Covered |
| TR-input-008 | input-and-bindings.md | Input | Stick dead zone and response curve computed by our code from raw axes; mouse raw | ADR-0009 Decision 5 | ✅ Covered |
| TR-input-009 | input-and-bindings.md | Input | Repeating `navigate` on the interface clock; four directions, vertical on a tie, `repeat` flag | ADR-0009 Decision 5, Decision 3 step 5 | ✅ Covered |
| TR-input-010 | input-and-bindings.md | Input | Hold or toggle per held action (player option) | ADR-0009 Decision 5 | ✅ Covered |
| TR-input-011 | input-and-bindings.md | Input | Default keyboard bindings by physical key position; prompts show the letter the player's layout prints | ADR-0009 Decision 4, Decision 9 | ✅ Covered |
| TR-input-012 | input-and-bindings.md | Input | `move` length at most 1, keys and stick compared never added; `look` rate and distance kept apart | ADR-0009 Decision 5 | ✅ Covered |
| TR-input-013 | input-and-bindings.md | Input | Read every drawn frame; press and release in one frame both delivered; every event stamped on the interface clock and delivered in arrival order; no delay added | ADR-0009 Decision 3; ADR-0004 Decision 5 | ✅ Covered |
| TR-input-014 | input-and-bindings.md | Input | Focus loss and active-controller loss release held actions as cancelled and are announced to Game flow; on return held keys and buttons are Waiting, sticks count at once; the X11 held-key limit accepted | ADR-0009 Decision 7, Decision 8; ADR-0004 Decision 8 | ✅ Covered |
| TR-input-015 | input-and-bindings.md | Input | Adding an action is a data row plus a context entry | ADR-0009 Decision 10 | ✅ Covered |
| TR-input-016 | input-and-bindings.md | Input | Vibration passed on for other systems, gated by pad ability and the player's on/off and strength | ADR-0009 Decision 8 | ✅ Covered |
| TR-input-017 | input-and-bindings.md | Input | At most 0.2 ms a frame (proposal) | ADR-0013 Decision 4 row 1 | ✅ Covered |
| TR-input-018 | input-and-bindings.md | Input | Tests feed synthetic events and a fixed interface clock; no device needed | ADR-0009 Key Interfaces (`FakeInputHost`, `ScriptedInputActions`) and Validation 1 to 21; ADR-0004 Decision 10 | ✅ Covered |
| TR-input-019 | input-and-bindings.md | Input | Bindings stored by Settings with the options, never in a save; a file that cannot be read, with no older copy that can, gives defaults and one notice; an entry naming a missing action is dropped, the rest kept | ADR-0009 Decision 11 | ✅ Covered |
| TR-input-020 | input-and-bindings.md | Input | In Text entry the field owns every key except those bound to `confirm`/`back` and Tab, Shift+Tab, Up, Down, Page Up, Page Down; `delete`'s keyboard slots fixed to Backspace and Delete and not offered for rebinding; on a pad `delete` is an action | ADR-0009 Decision 2, Decision 9; ADR-0011 Decision 9 | ✅ Covered |
| TR-input-021 | input-and-bindings.md | Input | Steady state: no new allocation after the first frame, each device read once a frame, no event when nothing changed | ADR-0009 Decision 8, Validation 31; ADR-0013 Decision 10 | ✅ Covered |
| TR-flow-001 | game-flow.md | Game flow | Modes and phases as data rows (seven fields); adding a mode is data plus an owner | ADR-0004 Decision 9 | ✅ Covered |
| TR-flow-002 | game-flow.md | Game flow | A mode stack with a base mode at the bottom; `max_stack_depth` | ADR-0004 Decision 9 | ✅ Covered |
| TR-flow-003 | game-flow.md | Game flow | Three pause levels; the level in force is the most stopped on the stack | ADR-0004 Decision 5, Decision 9 | ✅ Covered |
| TR-flow-004 | game-flow.md | Game flow | Three clocks: world, stage, interface; reading machine time anywhere else is a fault | ADR-0004 Decision 5 to Decision 7 | ✅ Covered |
| TR-flow-005 | game-flow.md | Game flow | `world_step = min(frame_time, max_world_step) x world_speed x world_running`; `frame_time` never more than `max_play_step` 1.0 s | ADR-0004 Decision 5, Decision 6 | ✅ Covered |
| TR-flow-006 | game-flow.md | Game flow | Slow requests (slowest wins, cut at `slow_max_duration` on the interface clock); `resume_delay` | ADR-0004 Decision 5 | ✅ Covered |
| TR-flow-007 | game-flow.md | Game flow | A request answered in its frame, applied at the start of the next; one change a frame; priority; Defeat never lost | ADR-0004 Decision 3, Decision 9 | ✅ Covered |
| TR-flow-008 | game-flow.md | Game flow | Only the owner leaves its mode; a base change closes overlays top down, "closed from outside" | ADR-0004 Decision 9; ADR-0005 Decision 4 | ✅ Covered |
| TR-flow-009 | game-flow.md | Game flow | The combat room's modes (Boot, Loading, Exploring, Pause, Defeat stand-in, Notice owned by Game flow) and their reasons | ADR-0004 Decision 9 | ✅ Covered |
| TR-flow-010 | game-flow.md | Game flow | Party down leads to Defeat; Watching lasts `party_down_hold` 1.5 s on the stage clock | ADR-0004 Decision 2, Decision 9 | ✅ Covered |
| TR-flow-011 | game-flow.md | Game flow | No fight mode; nothing queued while the world is stopped; a play press during the resume delay is dropped | ADR-0004 Decision 5 | ✅ Covered |
| TR-flow-012 | game-flow.md | Game flow | Starting again, pause menu, play-cannot-go-on cases (controller, focus, load, an internal fault handled as a failed leave), closing never refused | ADR-0004 Decision 2, Decision 4, Decision 5, Decision 8; ADR-0008 Decision 4, Decision 6, Decision 7; ADR-0006 Decision 8 | ✅ Covered |
| TR-flow-013 | game-flow.md | Game flow | Loading as tasks reporting progress and a result; stall after `loading_stall_time` raises a notice while tasks go on; retry re-runs the load from the first task, never the leave; a leave failure goes to Title or quit-only | ADR-0004 Decision 4; ADR-0008 Decision 4 | ✅ Covered |
| TR-flow-014 | game-flow.md | Game flow | Announcement order: what changed, level if changed, top mode + phase + context + reason | ADR-0004 Decision 9; ADR-0006 Decision 4, Decision 11 | ✅ Covered |
| TR-flow-015 | game-flow.md | Game flow | Play time on `play_step` | ADR-0004 Decision 5 | ✅ Covered |
| TR-flow-016 | game-flow.md | Game flow | Focus loss enters Pause when `pause_on_focus_loss` is on | ADR-0004 Decision 8 | ✅ Covered |
| TR-flow-017 | game-flow.md | Game flow | `think_interval >= max_world_step` checked when data is read | ADR-0007 Decision 5 | ✅ Covered |
| TR-flow-018 | game-flow.md | Game flow | At most 0.05 ms a frame (proposal) | ADR-0013 Decision 4 row 2, Decision 7 | ✅ Covered |
| TR-flow-019 | game-flow.md | Game flow | Notice mode owned by Game flow, each notice by its asker; a Game flow notice displaces a kit notice, which keeps its queue head; no notice takes an answer in its first shown frame | ADR-0004 Decision 9; ADR-0011 Decision 6 | ✅ Covered |
| TR-flow-020 | game-flow.md | Game flow | Data unreadable at start: no mode entered; a start-up failure screen offers try again or quit | ADR-0007 Decision 8; ADR-0004 Decision 4 (Launch); ADR-0011 Decision 1 (FailureLayer) | ✅ Covered |
| TR-flow-021 | game-flow.md | Game flow | Data report notice, non-release builds only, once over the first base mode after Boot | ADR-0007 Decision 8; ADR-0006 catalogue; ADR-0011 Decision 6 | ✅ Covered |
| TR-flow-022 | game-flow.md | Game flow | Announces only on a change and keeps nothing new per frame | ADR-0004 Decision 9 ("records per change, never per frame"); ADR-0013 Decision 10 (AC-30 a blocking count) | ✅ Covered |
| TR-ui-001 | interface-foundation.md | Interface | Two layers: the world picture (540 lines) and the interface at native resolution, each fitted its own way | ADR-0011 Decision 1; ADR-0002 Decision 8 | 🟡 Covered (Proposed: ADR-0002) |
| TR-ui-002 | interface-foundation.md | Interface | Interface units; the canvas (`canvas_h` 360 to 480) | ADR-0011 Decision 2 | ✅ Covered |
| TR-ui-003 | interface-foundation.md | Interface | Sheet frame and edge frame | ADR-0011 Decision 2, Decision 3 | ✅ Covered |
| TR-ui-004 | interface-foundation.md | Interface | Supported screens | ADR-0011 Decision 2 | ✅ Covered |
| TR-ui-005 | interface-foundation.md | Interface | Every piece from the kit; piece states; unavailable keeps place and focus; target size; plates, sheets, panels | ADR-0011 Decision 3, Decision 4 | ✅ Covered |
| TR-ui-006 | interface-foundation.md | Interface | One focus over the engine's split focus; `navigate` and pointer move it; never lost; on the HUD the pointer gets brighter metal, never the hand | ADR-0011 Decision 4, Decision 5 | ✅ Covered |
| TR-ui-007 | interface-foundation.md | Interface | Acting; nothing by pointer alone | ADR-0011 Decision 5, Decision 6 | ✅ Covered |
| TR-ui-008 | interface-foundation.md | Interface | Layers, one screen one mode, open/close/swap, display stacking | ADR-0011 Decision 1, Decision 6; ADR-0004 Decision 9 | ✅ Covered |
| TR-ui-009 | interface-foundation.md | Interface | Notices (safe choice, `notice_queue_max`, any-input, "just made" over a running world, two askers, no answer in the first frame); message line timed by formula 6, dropped on a base change | ADR-0011 Decision 6; ADR-0004 Decision 9 | ✅ Covered |
| TR-ui-010 | interface-foundation.md | Interface | Prompts name actions; picture families by device; "not bound"; widest width kept; follow the device within `device_swap_time`; prompt row | ADR-0011 Decision 6, Decision 9; ADR-0009 (`bound_inputs`, `printed_key`, `device_changed`) | ✅ Covered |
| TR-ui-011 | interface-foundation.md | Interface | Every word from a keyed table; keys by group; fallback then `[key]`; missing key logged once; the start-up failure screen the one exception (engine font, code English) | ADR-0007 Decision 9, Decision 8 | ✅ Covered |
| TR-ui-012 | interface-foundation.md | Interface | Three voices; text size; fitting words; Latin letters left to right | ADR-0011 Decision 2, Decision 9 | ✅ Covered |
| TR-ui-013 | interface-foundation.md | Interface | Fields, drafts, the letter board | ADR-0011 Decision 9; ADR-0009 Decision 2 | ✅ Covered |
| TR-ui-014 | interface-foundation.md | Interface | The kit's cues asked of Sound, one press one cue, on the frame read | ADR-0011 Decision 6 (step calls `SoundRequests.play`); ADR-0012 Decision 5 (started in the same frame's F6) | ✅ Covered |
| TR-ui-015 | interface-foundation.md | Interface | Motion on the interface clock; interface motion option off stops it | ADR-0004 Decision 7; ADR-0011 Decision 6 | ✅ Covered |
| TR-ui-016 | interface-foundation.md | Interface | Every press answers in the frame it is read | ADR-0011 Decision 6; ADR-0012 Decision 5 | ✅ Covered |
| TR-ui-017 | interface-foundation.md | Interface | The game's own pointer | ADR-0011 Decision 5; ADR-0009 Decision 12 | ✅ Covered |
| TR-ui-018 | interface-foundation.md | Interface | Keeping the focused row in view | ADR-0011 Decision 9 | ✅ Covered |
| TR-hud-001 | hud.md | HUD | One layer, kit pieces only | ADR-0011 Decision 7 | ✅ Covered |
| TR-hud-002 | hud.md | HUD | Keeps no figure of its own; reads owners at draw time; never shows what rule 35 forbids | ADR-0005 Decision 5; ADR-0011 Decision 7 | ✅ Covered |
| TR-hud-003 | hud.md | HUD | A change shows in the frame it is announced: the HUD draws after all announcements | ADR-0004 Decision 1; ADR-0006 (F6 after drains) | ✅ Covered |
| TR-hud-004 | hud.md | HUD | Pieces anchored to the edge frame; clear middle; rule 7's table of what shows in which mode | ADR-0011 Decision 7 | ✅ Covered |
| TR-hud-005 | hud.md | HUD | Four plates in slot order, never moved | ADR-0011 Decision 3, Decision 7 | ✅ Covered |
| TR-hud-006 | hud.md | HUD | Portraits | ADR-0011 Decision 3, Decision 7 | ✅ Covered |
| TR-hud-007 | hud.md | HUD | Idle faces; generators seeded by slot | ADR-0005 Decision 7 | ✅ Covered |
| TR-hud-008 | hud.md | HUD | Tubes in whole pixels, tide mark, band | ADR-0011 Decision 7 | ✅ Covered |
| TR-hud-009 | hud.md | HUD | A blow, a stagger, Down and raised shown from announcements, with short timers on the interface clock | ADR-0006 catalogue (`health_changed`, `staggered`, `hero_down`, `hero_raised`: HUD R); ADR-0011 Decision 7; ADR-0004 Decision 7 | ✅ Covered |
| TR-hud-010 | hud.md | HUD | Action shape; exact fill; stepped clocks; barred | ADR-0004 Decision 1; ADR-0011 Decision 7 | ✅ Covered |
| TR-hud-011 | hud.md | HUD | The yoke, glyphs, shield sign, pick keys | ADR-0011 Decision 5, Decision 7, Decision 9 | ✅ Covered |
| TR-hud-012 | hud.md | HUD | Condition marks, at most `marks_shown`, appearing in the frame Conditions announces | ADR-0006 catalogue (`ConditionsView`: HUD R); ADR-0011 Decision 7 | ✅ Covered |
| TR-hud-013 | hud.md | HUD | Say line, messages | ADR-0011 Decision 6, Decision 7 | ✅ Covered |
| TR-hud-014 | hud.md | HUD | The read from Roster's announcements; fitting words; the aim mark when a press in the up hero's slot would not be refused now, and never while the view is lent or returning | ADR-0018 Decision 10; ADR-0011 Decision 7; ADR-0017 Decision 2 | ✅ Covered |
| TR-hud-015 | hud.md | HUD | Map corner (slot), corner keys | ADR-0011 Decision 5, Decision 7 | ✅ Covered |
| TR-hud-016 | hud.md | HUD | A new piece must ask; lasting pieces cover at most `lasting_cover_max` 15% (formula 9) | ADR-0011 Decision 10, Validation 9 | ✅ Covered |
| TR-hud-017 | hud.md | HUD | HUD's own timers on the interface clock; dropped when put away | ADR-0004 Decision 5, Decision 7 | ✅ Covered |
| TR-hud-018 | hud.md | HUD | Interface sounds through the kit; the up tick at the new slot's pitch, at most one a frame | ADR-0011 Decision 7; ADR-0012 Decision 5, Decision 7 | ✅ Covered |
| TR-hud-019 | hud.md | HUD | Names for pieces, so a test can ask what was drawn | ADR-0011 Decision 8 | ✅ Covered |
| TR-hud-020 | hud.md | HUD | At most 0.5 ms a frame (proposal) | ADR-0013 Decision 4 row 10 | ✅ Covered |
| TR-hud-021 | hud.md | HUD | Saved: nothing beyond options | ADR-0005 Decision 5; ADR-0015 (its requirements table) | ✅ Covered |
| TR-hud-022 | hud.md | HUD | Nothing worked out twice in a frame; an unchanged plate is not drawn again | ADR-0011 Decision 3 (`queue_redraw()` only on a changed value), Guideline 5 | ✅ Covered |
| TR-hud-023 | hud.md | HUD | A mode's owner may ask for the four plates in a staged mode (stand-in Defeat's Watching), without the HUD naming the mode | ADR-0004 Decision 9; ADR-0011 Decision 7 | ✅ Covered |
| TR-movement-001 | party-movement-and-camera.md | movement | The party is one upright cylinder, flat at both ends, r `body_radius` 0.4, h `body_height` 1.8 | ADR-0010 Decision 3; ADR-0001 requirements row (rule 1) | 🟡 Covered (Proposed: ADR-0001) |
| TR-movement-002 | party-movement-and-camera.md | movement | One step per drawn frame of `world_step`; no fixed step; same ground at 30, 60, 144 fps | ADR-0004 Decision 1, Decision 6; ADR-0010 Decision 3 (`pieces_max` carry-over keeps the distance) | ✅ Covered |
| TR-movement-003 | party-movement-and-camera.md | movement | Look from stick (rate, interface clock, a frame counted no longer than `max_world_step`) and mouse (distance); pitch limit; nothing smoothed | ADR-0009 Decision 5 (`LookValue` rate and distance apart); ADR-0004 `advance` step 6 (`interface_step` = frame time) | ✅ Covered |
| TR-movement-004 | party-movement-and-camera.md | movement | Walking speed is H&P's `party_walk_speed` (floor 1.5 m/s), changed only by modifiers (a bow's draw is `act_feet`, R92); start, stop, slow walk | ADR-0005 Decision 3 (`PartyStats` handed to Movement) | ✅ Covered |
| TR-movement-005 | party-movement-and-camera.md | movement | Steps to `step_height` 0.4 m, slopes to `max_slope` 40°, ground tested on the middle line in pieces of `ground_probe_step`, gap under the middle narrower than `body_radius` is ground | ADR-0010 Decision 3, Decision 5 | ✅ Covered |
| TR-movement-006 | party-movement-and-camera.md | movement | Falls, exact height and speed announced; landing charged at the end of the movement phase | ADR-0010 Decision 4; ADR-0004 Decision 2 (`w4_landings`) | ✅ Covered |
| TR-movement-007 | party-movement-and-camera.md | movement | Wall slides at any step length; never sticks; swept, no tunnelling | ADR-0010 Decision 3 (swept pieces, 3 slides, one seam retry) | ✅ Covered |
| TR-movement-008 | party-movement-and-camera.md | movement | Wading kinds; deep water's edge a wall to the party and creatures, walking, pushed or lunging; shots and sight pass over; a fall onto deep water is no landing | ADR-0010 Decision 7, Decision 4; ADR-0001 (edge walls, `body_only` chunks) | 🟡 Covered (Proposed: ADR-0001) |
| TR-movement-009 | party-movement-and-camera.md | movement | Creatures solid at first, pressed through after `shove_delay`; barring creatures always walls; a creature's top is not ground | ADR-0010 Decision 8 (`clip_move`, `ignore`), Decision 4 (creature top) | ✅ Covered |
| TR-movement-010 | party-movement-and-camera.md | movement | Pushes from other systems added to the walk and fading over `push_decay_time`; a weaker push ignored | ADR-0010 Decision 11 (`PushSink.push`, applied at `w4_bodies`) | ✅ Covered |
| TR-movement-011 | party-movement-and-camera.md | movement | Riding movers exactly; never crushed; a mover moving up or down onto the body is blocked; a push aside only along the mover's flat movement; blocked reported to the owner; may stop one frame short | ADR-0010 Decision 6; ADR-0004 Decision 2 (`w4_bodies` order) | ✅ Covered |
| TR-movement-012 | party-movement-and-camera.md | movement | Safe ground trails one second on still ground; returns with `fell_out`, `cannot_stand`, `stuck` on the step the cause is met | ADR-0010 Decision 3 (stuck test), Decision 4, Decision 7 (`cannot_stand`) | ✅ Covered |
| TR-movement-013 | party-movement-and-camera.md | movement | Placing the party at a point and facing; nearest free ground within `place_search`; a load restores safe ground | ADR-0008 Decision 4, Decision 5 (`place_at` after `LoadPlaceTask`) | ✅ Covered |
| TR-movement-014 | party-movement-and-camera.md | movement | The view: one camera, `view_fov` 50 to 75°, drawn from 0.1 m, step bob, landing dip, step smoothing, a borrowed view (one borrower, forced eased return), the view line | ADR-0017 Decision 1 to Decision 6, Decision 9; ADR-0015 Decision 8, Decision 10 | ✅ Covered |
| TR-movement-015 | party-movement-and-camera.md | movement | Queryable each frame: position, speed and direction, facing, on ground / in air / sliding / on a mover, the view line | ADR-0006 Key Interfaces (`PartyBodyView`); ADR-0005 Decision 3 (narrow views) | ✅ Covered |
| TR-movement-016 | party-movement-and-camera.md | movement | Saved: position, facing, area, safe ground; permanent | ADR-0003 (kept-for-good fields, its movement row); ADR-0005 Decision 6 | 🟡 Covered (Proposed: ADR-0003) |
| TR-movement-017 | party-movement-and-camera.md | movement | The world's measure checked on a built place: passages 1.0 x 2.0 m, risers, slopes, platforms 1.6 m, gaps 3.5 / 4.5 m, arrival points on still ground, every walkable face named | ADR-0001 Decision 15, Decision 14 | 🟡 Covered (Proposed: ADR-0001) |
| TR-movement-018 | party-movement-and-camera.md | movement | A step makes at most 2 world queries plus 3 a piece on open ground, never more than 419 plus 2 a pushing part, the same with 30 creatures as none, no new objects; 0.5 ms advisory | ADR-0010 Decision 3 (the count); ADR-0013 Decision 3 (counts block, times proposed), Decision 4 row 7, Decision 10 | ✅ Covered |
| TR-movement-019 | party-movement-and-camera.md | movement | Announces footfall (ground kind), left ground, landed (height, speed), returned (cause), placed, pressed through (which creature), in the order they happened | ADR-0006 Decision 11 and Appendix (`PartyBodyView`, six signals); ADR-0010 Decision 3 step 5 (one burst, in move order) | ✅ Covered |
| TR-movement-020 | party-movement-and-camera.md | movement | Each footfall asks for the step of that ground kind, placed at the party; landings louder by speed; the sound listener is the view every frame | ADR-0010 Decision 7 (`GroundKind.footfall`); ADR-0012 Decision 14 (`ListenerView` reads Movement's view) | ✅ Covered |
| TR-movement-021 | party-movement-and-camera.md | movement | The lip carry: past an edge by its middle, the body is carried outward at `slide_speed` until clear of the lip, then falls, height from where the fall began | ADR-0010 Decision 4 | ✅ Covered |
| TR-movement-022 | party-movement-and-camera.md | movement | Each area's data marks its lowest point and the places the party cannot stand (besides deep water) | ADR-0001 Decision 14, Key Interfaces; ADR-0008; ADR-0010 Decision 7, Decision 9 | 🟡 Covered (Proposed: ADR-0001) |
| TR-behaviour-001 | creature-behaviour.md | behaviour | One cylinder per creature, solid to world and creatures, never walks into the party; a creature bearer in H&P added and removed with the body | ADR-0010 Decision 8, Decision 9; ADR-0005 Decision 3 (`PartyStats`) | ✅ Covered |
| TR-behaviour-002 | creature-behaviour.md | behaviour | World clock; a think every `think_interval`, spread over frames; timing every frame, timing before thinking; `max_world_step` at or under `think_interval`, a lower value held | ADR-0004 Decision 2, Decision 5, Decision 11; ADR-0010 Decision 13 (the spread); ADR-0007 Decision 5 (the held value, under TR-flow-017) | ✅ Covered |
| TR-behaviour-003 | creature-behaviour.md | behaviour | No chance; ties by nearness to the party, then placement number | ADR-0005 Decision 7 (no stream handed); ADR-0010 Decision 13 (deterministic order) | ✅ Covered |
| TR-behaviour-004 | creature-behaviour.md | behaviour | Senses: sight (one world ray a think, eye to view point), hearing, nearness, harm, the cry; notice meter | ADR-0010 Decision 10, Decision 8 (`bodies_near`) | ✅ Covered |
| TR-behaviour-005 | creature-behaviour.md | behaviour | Six minds as a state machine per creature | ADR-0004 Decision 2 (W2); ADR-0006 Decision 11 (`mind_changed`) | ✅ Covered |
| TR-behaviour-006 | creature-behaviour.md | behaviour | `move_speed` a creature stat (0.5 to 12 m/s), changed only by modifiers | ADR-0005 Decision 3 (`PartyStats` creature bearers) | ✅ Covered |
| TR-behaviour-007 | creature-behaviour.md | behaviour | Keep band; slots round the party; making room | ADR-0010 Decision 8 | ✅ Covered |
| TR-behaviour-008 | creature-behaviour.md | behaviour | Paths per body size, at most one request a think; a queued request or a loading place is a wait, not "no path"; far goals walked in legs; a leg that gains nothing is no path | ADR-0010 Decision 12, Decision 13; ADR-0013 Decision 8 (`paths_per_frame_max`); ADR-0001 (`leash_range` warning) | 🟡 Covered (Proposed: ADR-0001) |
| TR-behaviour-009 | creature-behaviour.md | behaviour | Barring creatures keep `bar_gap` from the party, are not pushed, do not chase | ADR-0010 Decision 8 (`grow_party_by` = `bar_gap`) | ✅ Covered |
| TR-behaviour-010 | creature-behaviour.md | behaviour | One hand; act rows; choosing; turn book (`tells_at_once`, `release_gap`); tell, lock, lunge, release, recovery, open | ADR-0004 Decision 2 (W2 timing); ADR-0007 (act rows, TR-behaviour-018's decision); ADR-0010 Decision 9 (the lunge's walk) | ✅ Covered |
| TR-behaviour-011 | creature-behaviour.md | behaviour | A tell ending this frame releases even if broken or killed earlier in the frame | ADR-0004 Decision 2 (W2 steps the roster as at the frame's start) | ✅ Covered |
| TR-behaviour-012 | creature-behaviour.md | behaviour | Broken tells; staggers; the flinch laid over the act, its size the blow's quality | ADR-0006 Decision 11 (Hits' `staggered`, `tell_broken`); ADR-0014 Decision 1 (flinch as an additive clip) | 🟡 Covered (Proposed: ADR-0014) |
| TR-behaviour-013 | creature-behaviour.md | behaviour | Pushes from Hits slide the creature, `push_share`, fading over `creature_push_time`; walls stop, edges do not | ADR-0010 Decision 9 (`CylinderWalker`, `MASK_BODY`), Decision 11 | ✅ Covered |
| TR-behaviour-014 | creature-behaviour.md | behaviour | Every move tested for ground in pieces of `ground_probe_step`; falls as the party's; a creature fallen out of the area's bottom, or at rest on deep water, dies | ADR-0010 Decision 9, Decision 7; ADR-0001 Key Interfaces (`fall_out_height`); ADR-0008; ADR-0013 Decision 8 | 🟡 Covered (Proposed: ADR-0001) |
| TR-behaviour-015 | creature-behaviour.md | behaviour | The five marks read at each think, mark gained and lost heard in their frame | ADR-0006 Decision 11 (Conditions' `mark_gained`, `mark_lost`) | ✅ Covered |
| TR-behaviour-016 | creature-behaviour.md | behaviour | Ten announcements in table order; a release: strike and Hits' reply first, then the creature's own | ADR-0006 Decision 11 and Appendix (`CreaturesView`, ten signals) | ✅ Covered |
| TR-behaviour-017 | creature-behaviour.md | behaviour | Nothing saved; a loaded place's creatures at home and fresh; leaving an area stops their thinking | ADR-0005 Decision 6; ADR-0008 Decision 4, Decision 8 | ✅ Covered |
| TR-behaviour-018 | creature-behaviour.md | behaviour | Profiles as data rows; a bad act row refused, a bad profile field clamped | ADR-0007 (`CLAMP`, `rows_of`, `REFUSE_ROW`) | ✅ Covered |
| TR-behaviour-019 | creature-behaviour.md | behaviour | Where a shot is aimed (lead), fixed at the lock | ADR-0010 Decision 11 (shot shape fields), Decision 10 | ✅ Covered |
| TR-behaviour-020 | creature-behaviour.md | behaviour | How many creatures may be awake in a place (closed by reference: a proposed limit, a place with more refused at bake) | ADR-0013 Decision 8; ADR-0010 Decision 13; ADR-0001 placement checks | 🟡 Covered (Proposed: ADR-0001) |
| TR-behaviour-021 | creature-behaviour.md | behaviour | A moving part pushes a creature as it pushes the party; a creature that cannot be pushed blocks the part and the owner puts it back | ADR-0010 Decision 6 step 3; ADR-0004 Decision 2 | ✅ Covered |
| TR-behaviour-022 | creature-behaviour.md | behaviour | Creature behaviour's view gives presentation, per creature, the act's clip and elapsed time, walking, and the flinch's size and elapsed time | ADR-0018 Decision 11; ADR-0014 Key Interfaces | 🟡 Covered (Proposed: ADR-0014) |
| TR-roster-001 | creature-roster-and-threat-reading.md | roster | A kind is a data row; a creature is one of a kind; the first four kinds; bad rows refused or clamped | ADR-0007 (roster row: `REFUSE_ROW`, `CLAMP`, `ident` exclusions) | ✅ Covered |
| TR-roster-002 | creature-roster-and-threat-reading.md | roster | A creature's stats in H&P's catalogue as a creature bearer; `max_health` added by the roster | ADR-0005 Decision 3 (`PartyStats`) | ✅ Covered |
| TR-roster-003 | creature-roster-and-threat-reading.md | roster | Taking harm; three hurt states | ADR-0006 Decision 11 (roster order) | ✅ Covered |
| TR-roster-004 | creature-roster-and-threat-reading.md | roster | No number is the player's; the read never says one | ADR-0006 Appendix (`read_*` carry keys and states only) | ✅ Covered |
| TR-roster-005 | creature-roster-and-threat-reading.md | roster | Dying in the frame health reaches 0; behaviour and Conditions act on it | ADR-0006 Decision 11, Appendix (`creature_died`, D listeners) | ✅ Covered |
| TR-roster-006 | creature-roster-and-threat-reading.md | roster | Immunities; rank 5 immune to the `mind` family and Blinded | ADR-0007 (the row's immunity names) | ✅ Covered |
| TR-roster-007 | creature-roster-and-threat-reading.md | roster | Rank rules checked when the data is read | ADR-0007 (cross-file checks, `REPORT`) | ✅ Covered |
| TR-roster-008 | creature-roster-and-threat-reading.md | roster | Failed checks reported by name with figure and limit, still loaded; no report in a build made to ship | ADR-0007 (`REPORT`, `ship_build`) | ✅ Covered |
| TR-roster-009 | creature-roster-and-threat-reading.md | roster | Villains off the ladder: not checked, no standing | ADR-0007 (field, checks skipped) | ✅ Covered |
| TR-roster-010 | creature-roster-and-threat-reading.md | roster | Standing worked against the party now, again whenever a figure changes, never rolled | ADR-0006 Appendix (`standing_changed`); ADR-0005 Decision 3 | ✅ Covered |
| TR-roster-011 | creature-roster-and-threat-reading.md | roster | The read: candidates within `read_range`, one world ray each in order, the view line or `read_cone`; `read_time`, `read_linger` on the world clock | ADR-0018 Decision 13; ADR-0004 Decision 2; ADR-0013 Decision 8; ADR-0010 Decision 10; ADR-0006 | ✅ Covered |
| TR-roster-012 | creature-roster-and-threat-reading.md | roster | The body says it first (size by rank, the striking part, hurt states shown); seen before it sees (senses checked against `read_range`) | ADR-0014 Decision 2, Decision 3, Decision 4; ADR-0007 (rule 15's senses check) | 🟡 Covered (Proposed: ADR-0014) |
| TR-roster-013 | creature-roster-and-threat-reading.md | roster | Seven announcements in order; queries for kinds, creatures, and the living in placement order (Conditions rule 24) | ADR-0006 Decision 11, Appendix (`RosterView`) | ✅ Covered |
| TR-roster-014 | creature-roster-and-threat-reading.md | roster | Nothing saved; a loaded place's creatures alive and whole | ADR-0005 Decision 6 | ✅ Covered |
| TR-roster-015 | creature-roster-and-threat-reading.md | roster | A place holds at most the proposed creature limit, all may wake; a place with more refused at bake | ADR-0001 placement checks; ADR-0013 Decision 8 | 🟡 Covered (Proposed: ADR-0001) |
| TR-roster-016 | creature-roster-and-threat-reading.md | roster | Placement checks: a barring kind only where the clear way is its width to under its width plus `bar_way_slack`; a rank 4 or 5 kind seen clearly from `read_range` on every approach | ADR-0001 Decision 7 (placement checks) | 🟡 Covered (Proposed: ADR-0001) |
| TR-party-001 | heroes-and-party.md | Heroes and party | Four heroes in fixed slots 1 to 4; a hero is a record of fixed fields and nothing more | ADR-0003 (heroes as records `game/party/hero/<slot>`, Decision 11 keeps final values out); ADR-0005 Decision 5 | 🟡 Covered (Proposed: ADR-0003) |
| TR-party-002 | heroes-and-party.md | Heroes and party | Callings and the first party are data; a spread not summing to `start_attr_total` refuses the calling; a first party of fewer than four heroes refuses its file and the game does not start | ADR-0007 requirement row TR-party-002 (tables, row check, `REFUSE_FILE`) | ✅ Covered |
| TR-party-003 | heroes-and-party.md | Heroes and party | Seven attributes; a natural value only rises | ADR-0018 Decision 1, Decision 3 | ✅ Covered |
| TR-party-004 | heroes-and-party.md | Heroes and party | Edge from a final attribute (formula 2) | ADR-0018 Decision 1, Decision 3 | ✅ Covered |
| TR-party-005 | heroes-and-party.md | Heroes and party | Pools are whole numbers; only this system writes a pool (change health, change mana, spend mana, each with a reason); all three refused while Building or No party | ADR-0005 Decisions 3 (`PartyPools` base) and 5 (one owner) | ✅ Covered |
| TR-party-006 | heroes-and-party.md | Heroes and party | Standing/Down read from health; "party down" counted at the end of every drawn frame, even with the world stopped, after every call of the frame | ADR-0004 Decisions 1, 2 (`f5_end_frame` every frame); ADR-0006 Decision 11 (`party_down` own burst at F5) | ✅ Covered |
| TR-party-007 | heroes-and-party.md | Heroes and party | Four health bands (formula 5); a change of band announced | ADR-0018 Decision 1, Decision 3; ADR-0006 Decision 11 | ✅ Covered |
| TR-party-008 | heroes-and-party.md | Heroes and party | One stat catalogue keyed by name and bearer kind (base, lo/hi, step, tier 0 to 3, owner); a repeat refused; closed after start-up | ADR-0007 requirement row TR-party-008 (`<slug>_stats.json` keyed by name and bearer) | ✅ Covered |
| TR-party-009 | heroes-and-party.md | Heroes and party | Creature bearers made and dropped by two calls, accepted in every party state; only "stat changed" announced for them | ADR-0018 Decision 3, Decision 12 | ✅ Covered |
| TR-party-010 | heroes-and-party.md | Heroes and party | Modifiers flat or percent with source, stack key, label; percentages add (formula 1); strongest per stack key; `max_modifiers_per_bearer` | ADR-0018 Decision 1, Decision 3, Key Interfaces | ✅ Covered |
| TR-party-011 | heroes-and-party.md | Heroes and party | A list of changes taken whole or refused whole, each judged against the state the earlier ones leave (R91); recomputed once, lower tiers first; one announcement per stat that ended different | ADR-0018 Decision 3 | ✅ Covered |
| TR-party-012 | heroes-and-party.md | Heroes and party | Nothing hidden: base, every modifier with label, value, source, counted or ignored, and the final value can be listed | ADR-0018 Decision 3 | ✅ Covered |
| TR-party-013 | heroes-and-party.md | Heroes and party | No clock of its own; pools may change while the world is stopped | ADR-0005 Decision 5 (clocks are Game flow's, read through `ClockView`) | ✅ Covered |
| TR-party-014 | heroes-and-party.md | Heroes and party | Announcements in rule 19's fixed order; a listener's answering call runs after the change in hand, FIFO | ADR-0006 Decisions 6, 7, 8, 11 | ✅ Covered |
| TR-party-015 | heroes-and-party.md | Heroes and party | Building step (No party, Building, Live) from new, from a save, on "Try again"; the save holds the rule-2 record only; a missing calling refuses the build; nothing announced while building | ADR-0003 (H&P row); ADR-0005 Decisions 5, 6 | 🟡 Covered (Proposed: ADR-0003) |
| TR-party-016 | heroes-and-party.md | Heroes and party | At most 0.5 ms a frame (proposal) | ADR-0013 Decision 4 row 3 | ✅ Covered |
| TR-actions-001 | hero-actions.md | Hero actions | Four hands, five states each, as a state machine per hand | ADR-0018 Decision 1, Decision 10 | ✅ Covered |
| TR-actions-002 | hero-actions.md | Hero actions | Ready, and who is up; changes for five causes, next in slot order | ADR-0018 Decision 10, Key Interfaces | ✅ Covered |
| TR-actions-003 | hero-actions.md | Hero actions | Two act slots per hero; act definitions are data rows (`id` a letter first, at most 32 characters); a row Hits would refuse or carrying an unknown kind is refused, its slot left empty; at most 512 rows | ADR-0007 requirement row TR-actions-003 and its identifier rule | ✅ Covered |
| TR-actions-004 | hero-actions.md | Hero actions | An early press is kept `press_memory` (0.15 s) on the world clock as it stands in the frame of receipt; Input's interface-clock stamp is not used | ADR-0009 Decision 3 (presses in arrival order); ADR-0004 Decision 5 | ✅ Covered |
| TR-actions-005 | hero-actions.md | Hero actions | Stepping and picking heroes; one press, one act | ADR-0018 Decision 10; ADR-0011 Decision 7 | ✅ Covered |
| TR-actions-006 | hero-actions.md | Hero actions | Wind-up fixed length and release timed on the world clock; `haste` shortens recovery only | ADR-0004 Decisions 1, 5 | ✅ Covered |
| TR-actions-007 | hero-actions.md | Hero actions | Aim read at the release from the view: one ray against the world and bodies | ADR-0010 Decision 10 | ✅ Covered |
| TR-actions-008 | hero-actions.md | Hero actions | Hold and recovery timed on the world clock | ADR-0004 Decision 5 | ✅ Covered |
| TR-actions-009 | hero-actions.md | Hero actions | A whiff decided by Hits' answer to a reach or burst; what a hit carries is laid from the answer's hits, a shot's when it arrives | ADR-0010 Decision 11; ADR-0006 Decision 11 (release order) | ✅ Covered |
| TR-actions-010 | hero-actions.md | Hero actions | A slowing act puts one `act_feet` modifier (formula 4) on `party_walk_speed` from press to release or break; `loose` and `hamstring` 0.75; percentages add | ADR-0018 Decision 10, Decision 3; ADR-0005 Decision 3 | ✅ Covered |
| TR-actions-011 | hero-actions.md | Hero actions | Broken acts, barred (`no_acts`), Down and raised, acted on when announced | ADR-0006 Decisions 7 and 11 (answers at the phase's drain; worked example `_down_hand`) | ✅ Covered |
| TR-actions-012 | hero-actions.md | Hero actions | Cover: a held act's effect read by Hits' rule 14 | ADR-0018 Decision 6 | ✅ Covered |
| TR-actions-013 | hero-actions.md | Hero actions | Uses from a menu while the world is stopped; draughts in the combat room | ADR-0018 Decision 10 | ✅ Covered |
| TR-actions-014 | hero-actions.md | Hero actions | World stopped: every hand's clock stops; the press memory emptied | ADR-0004 Decision 5 | ✅ Covered |
| TR-actions-015 | hero-actions.md | Hero actions | Its stat `haste` registered in the catalogue | ADR-0007 (`<slug>_stats.json`, TR-party-008 row) | ✅ Covered |
| TR-actions-016 | hero-actions.md | Hero actions | Announcements in fixed order (began, released, broken; hand changed; ready; up changed) | ADR-0006 Decision 11 | ✅ Covered |
| TR-actions-017 | hero-actions.md | Hero actions | Frame order: clocks, releases due in slot order, holds end, recoveries end, presses in delivery order; first in the world phase | ADR-0004 Decision 2 (`w1_heroes` first) | ✅ Covered |
| TR-actions-018 | hero-actions.md | Hero actions | Nothing saved; hands rebuilt in the building step | ADR-0005 Decisions 5, 6 | ✅ Covered |
| TR-actions-019 | hero-actions.md | Hero actions | At most 0.1 ms a frame (proposal) | ADR-0013 Decision 4 row 4 | ✅ Covered |
| TR-actions-020 | hero-actions.md | Hero actions | A clock keeps what is left over; an act takes the same world time at any frame rate, to within one frame at the release | ADR-0004 Decisions 5, 6 | ✅ Covered |
| TR-hits-001 | hits-damage-and-defence.md | Hits | Receivers (heroes, creatures) with side, body, "can be harmed", "untouchable", "take harm"; the party is one body holding four receivers | ADR-0018 Decision 4, Decision 5; ADR-0010 Decision 8 | ✅ Covered |
| TR-hits-002 | hits-damage-and-defence.md | Hits | Strikes with fixed fields and limits, four shapes; one outside its limits refused and reported | ADR-0010 Decision 11 (shape fields; harm fields Hits') | ✅ Covered |
| TR-hits-003 | hits-damage-and-defence.md | Hits | Reach tested by our own arithmetic on upright cylinder bodies | ADR-0010 Decision 8 | ✅ Covered |
| TR-hits-004 | hits-damage-and-defence.md | Hits | Shots swept each step; at most `max_shots` 64 in flight, more refused | ADR-0010 Decision 10 (partly); ADR-0013 Decision 8 (the figure) | ✅ Covered |
| TR-hits-005 | hits-damage-and-defence.md | Hits | Bursts to the nearest point of a body, full harm | ADR-0010 Decision 8 | ✅ Covered |
| TR-hits-006 | hits-damage-and-defence.md | Hits | Direct strikes name receivers; no distance, angle or sight test | ADR-0010 Decision 11 (the four shapes) | ✅ Covered |
| TR-hits-007 | hits-damage-and-defence.md | Hits | Sight: world-only rays; bodies never block | ADR-0010 Decisions 1, 8, 10 | ✅ Covered |
| TR-hits-008 | hits-damage-and-defence.md | Hits | No roll to hit; nearest receivers first (by angle then gap, or by distance) | ADR-0018 Decision 1, Decision 5 | ✅ Covered |
| TR-hits-009 | hits-damage-and-defence.md | Hits | Which hero takes a blow, and the lean, drawn from Hits' chance source; one number drawn for the choice whenever at least one hero can be chosen, none when none can (R99 pt 14) | ADR-0005 Decision 7 (`hits` play stream) | ✅ Covered |
| TR-hits-010 | hits-damage-and-defence.md | Hits | Quality glancing, solid, telling; open from Creature behaviour | ADR-0005 Decision 7; ADR-0006 Decision 11 (`open_began`, `open_ended`) | ✅ Covered |
| TR-hits-011 | hits-damage-and-defence.md | Hits | Harm, kinds, armour, wards; every hit worked out, then applied in order through H&P's "change health" or the roster's call; no other system subtracts health | ADR-0006 Decision 11 (receiver's harm call first); ADR-0005 Decision 5 | ✅ Covered |
| TR-hits-012 | hits-damage-and-defence.md | Hits | Jolt and footing; staggers (never for a receiver that went down or died, R97 pt 9); `stagger_rest`; pushes as directed tells | ADR-0010 Decision 11; ADR-0006 Decision 11 | ✅ Covered |
| TR-hits-013 | hits-damage-and-defence.md | Hits | Falls and returns charged in the landings step; `fall_merge_time` | ADR-0004 Decision 2 (`w4_landings`); ADR-0010 Decision 4 | ✅ Covered |
| TR-hits-014 | hits-damage-and-defence.md | Hits | Six stats registered for heroes and creatures; the starting kit's modifiers | ADR-0007 (`<slug>_stats.json`) | ✅ Covered |
| TR-hits-015 | hits-damage-and-defence.md | Hits | One chance source, injectable; the last `account_keep` (32) accounts readable | ADR-0005 Decisions 7, 5 | ✅ Covered |
| TR-hits-016 | hits-damage-and-defence.md | Hits | Announcements: strike resolved (with places, reason), whiff, staggered | ADR-0006 Decisions 1, 11 | ✅ Covered |
| TR-hits-017 | hits-damage-and-defence.md | Hits | World clock only; strikes refused while the world is stopped; a frame's strikes resolve in issue order against that frame's bodies; down earlier gives 0; a striker down earlier in the frame still strikes | ADR-0004 Decisions 2, 5 | ✅ Covered |
| TR-hits-018 | hits-damage-and-defence.md | Hits | Nothing saved; leaving an area spends every shot | ADR-0005 Decision 6; ADR-0008 Decision 8 | ✅ Covered |
| TR-hits-019 | hits-damage-and-defence.md | Hits | At most 0.5 ms a frame (proposal) | ADR-0013 Decision 4 row 5 | ✅ Covered |
| TR-hits-020 | hits-damage-and-defence.md | Hits | Hits' answer to the issuer is only recorded; a reach, burst or direct strike's lay comes in the frame of the hit, a shot's one frame later; the lay comes whether the striker stands or not, never on a dead creature | ADR-0010 Decision 11; ADR-0006 Decision 11 | ✅ Covered |
| TR-hits-021 | hits-damage-and-defence.md | Hits | In the AC-47 frame: at most 512 sight rays, 64 shot path tests, and no node added to the tree | ADR-0013 Decision 8 (named worst frame); ADR-0010 Decisions 8, 10 (no body in the engine) | ✅ Covered |
| TR-hits-022 | hits-damage-and-defence.md | Hits | With supplied rolls, the same hits and harm at 30, 60 and 144 steps a second | ADR-0004 Decisions 5, 6; ADR-0010 Decision 10; ADR-0005 Decision 7 (`FixedChance`) | ✅ Covered |
| TR-hits-023 | hits-damage-and-defence.md | Hits | The kinds of harm are a list another system adds to at start-up with a ward stat (Conditions adds `venom`, `ward_venom`); a strike of an unknown kind is refused | ADR-0018 Decision 7, Decision 5; ADR-0007 Decision 2 | ✅ Covered |
| TR-conditions-001 | conditions.md | Conditions | A kind is a data row of its fields, validated at start-up; a refused row leaves the kind absent | ADR-0007 requirement row TR-conditions-001 | ✅ Covered |
| TR-conditions-002 | conditions.md | Conditions | Three ranks; families; passing and lasting | ADR-0007 (row checks on `conditions_kinds.json`) | ✅ Covered |
| TR-conditions-003 | conditions.md | Conditions | Laying: nine ordered checks; a glancing blow carries nothing unless the kind sticks; immunity told as "shrugged off" | ADR-0005 Decision 3 and Key Interfaces (`ConditionLayer.lay`); ADR-0006 Decision 11 | ✅ Covered |
| TR-conditions-004 | conditions.md | Conditions | `hold_body`, `hold_mind` in the catalogue; time worked out once at laying, floor `min_condition_time` | ADR-0007 (`<slug>_stats.json`) | ✅ Covered |
| TR-conditions-005 | conditions.md | Conditions | One of each kind per bearer; the stronger wins; the clock only runs down; at most 12 a bearer | ADR-0018 Decision 1, Decision 8 | ✅ Covered |
| TR-conditions-006 | conditions.md | Conditions | Modifiers put on through Heroes and party; a refusal means not laid | ADR-0006 Decision 11 (a lay calls `PartyStats.apply` first); ADR-0005 Decision 3 | ✅ Covered |
| TR-conditions-007 | conditions.md | Conditions | Ticks of harm on the world clock, 1 ms allowance, two ticks in a long frame both issued | ADR-0004 Decisions 2, 5 | ✅ Covered |
| TR-conditions-008 | conditions.md | Conditions | Marks; barring short, capped, never twice running (steadied) | ADR-0018 Decision 1, Decision 8 | ✅ Covered |
| TR-conditions-009 | conditions.md | Conditions | Ends, cures, going down (passing ends; nothing laid on a Down hero or dead creature), rest | ADR-0018 Decision 8, Decision 4; ADR-0006 Decision 11 | ✅ Covered |
| TR-conditions-010 | conditions.md | Conditions | Nothing hidden: every condition on a bearer listed by weight, with hold, steadied and immunities | ADR-0005 Decision 3 (`ConditionsView.list`) | ✅ Covered |
| TR-conditions-011 | conditions.md | Conditions | Announcements with rule 21's fields; nothing while building; answering calls deferred FIFO | ADR-0006 Decisions 7, 8, 11 | ✅ Covered |
| TR-conditions-012 | conditions.md | Conditions | Faces ailing and addled for the HUD, heavier first | ADR-0006 Decision 11 (`face_changed`, its place a proposal) | ✅ Covered |
| TR-conditions-013 | conditions.md | Conditions | Its two stats; the harm kind `venom` and the ward `ward_venom` added for heroes and creatures | ADR-0018 Decision 7 | ✅ Covered |
| TR-conditions-014 | conditions.md | Conditions | Stepped bearer by bearer (heroes in slot order, then creatures in roster order), each in the order laid; laid this frame does not count down; after releases and creature strikes, before movement | ADR-0004 Decisions 2, 5 | ✅ Covered |
| TR-conditions-015 | conditions.md | Conditions | Saved per hero with order; rebuilt in the building step silently; an unknown kind, or a condition whose modifiers are refused when put back, dropped and reported (R99 pt 14) | ADR-0003 (conditions row, `order` field); ADR-0005 Decisions 5, 6 | 🟡 Covered (Proposed: ADR-0003) |
| TR-conditions-016 | conditions.md | Conditions | Ten starting kinds as data; a hero's conditions travel with the party; a creature's go when it is unloaded | ADR-0008 Decision 8 (`area_left` before the unload) | ✅ Covered |
| TR-conditions-017 | conditions.md | Conditions | Text keys `cond.<id>.name`, `.what`, `.ends` | ADR-0007 requirement row TR-conditions-017 | ✅ Covered |
| TR-conditions-018 | conditions.md | Conditions | At most 0.2 ms a frame (proposal; rule 24's 1 ms the ceiling) | ADR-0013 Decision 4 row 6 | ✅ Covered |
| TR-conditions-019 | conditions.md | Conditions | A reach's or burst's condition laid in the frame of the hit, a shot's one frame later; nothing told for a dead or Down bearer | ADR-0006 Decision 11; ADR-0010 Decision 11 | ✅ Covered |
| TR-conditions-020 | conditions.md | Conditions | Another system grants and withdraws an immunity by source; a grant ends what it covers; grants are not saved and are granted again in the building step | ADR-0018 Decision 9, Decision 12 | ✅ Covered |
| TR-feedback-001 | combat-presentation-and-feedback.md | Combat presentation | A pure listener: acts only on announcements, decides nothing, changes no state but Game flow slows; with `slowed_moments` Off a fight is the same blow for blow with or without it | ADR-0006 Decision 5 (presentation only records; calls only `slow`, `SoundRequests`, `vibrate`), Validation 14; catalogue rows | ✅ Covered |
| TR-feedback-002 | combat-presentation-and-feedback.md | Combat presentation | Every picture begins whole, and every sound is asked for, in the frame of the announcement | ADR-0004 Decision 1, Decision 2 (F6 order: Figures, Combat presentation before Sound); ADR-0006 Decision 5 | ✅ Covered |
| TR-feedback-003 | combat-presentation-and-feedback.md | Combat presentation | Two ways for everything that matters: every Tell-or-above sound has a named visible equal; nothing by colour, sound or movement alone | ADR-0012 Decision 13 (`visible_equivalent` required at Tell and above, refused row), Decision 5 (announcement) | ✅ Covered |
| TR-feedback-004 | combat-presentation-and-feedback.md | Combat presentation | Nothing of the party drawn; nothing on or over a creature; effects are pieces with thickness and soft cards; a soft card lives `soft_card_life` 0.3 s, covers at most `soft_card_cover` 0.5 of what lies behind it, and counts as one piece of its blow, cut last (ruling R100) | ADR-0002 Decision 5, Decision 10 (two card shaders), Decision 6 (`shadow_min`) | 🟡 Covered (Proposed: ADR-0002) |
| TR-feedback-005 | combat-presentation-and-feedback.md | Combat presentation | Order of weight; heroes' and creatures' looks by `look` word; a pose never dropped; the flinch is Creature behaviour's, laid over the act | ADR-0014 Decision 1 (flinch in `FigureState`, additive), Decision 3 (pose never dropped, snap) | 🟡 Covered (Proposed: ADR-0014) |
| TR-feedback-006 | combat-presentation-and-feedback.md | Combat presentation | Moving lights: at most `fx_lights_max` (0 to 7, +1 never above 8) shadowless OmniLight3D; rise and fall per formula 9a, whole in the first frame (`light_start_share`) only beside a carrier drawn at full; one light a carrier, standing `light_stand_off` toward the eye and inside no body, wall or floor (ruling R100) | ADR-0002 Decision 4, Decision 5, Decision 12 and Key Interfaces (rule-keyed row) | 🟡 Covered (Proposed: ADR-0002) |
| TR-feedback-007 | combat-presentation-and-feedback.md | Combat presentation | A wind-up sound built to its length from parts, entered late with `from`, cut by stop, crest on the release | ADR-0012 Decision 5 (`from`, `stop`), Decision 7 (pitch x world speed) | ✅ Covered |
| TR-feedback-008 | combat-presentation-and-feedback.md | Combat presentation | Act began, arc, arrow, ring and burst, whiff, fizzle, broken act, shield, ready | ADR-0002 Decision 5, Decision 10 (cards), Decision 6 (thin shots cast no shadow) | 🟡 Covered (Proposed: ADR-0002) |
| TR-feedback-009 | combat-presentation-and-feedback.md | Combat presentation | Hit effect by quality, stuff not blood, direction, one hit sound a frame for many blows, reeling and dying | ADR-0002 Decision 5, Decision 10; ADR-0014 Decision 1 (flinch) | 🟡 Covered (Proposed: ADR-0002, ADR-0014) |
| TR-feedback-010 | combat-presentation-and-feedback.md | Combat presentation | Harm chips (reading face, bracketed for glancing and ticks, title face for telling, summed per creature per frame) and edge marks (in the edge frame, over a tall message) | ADR-0011 Decision 7 (kit pieces under `Marks`, `world_to_window`) | ✅ Covered |
| TR-feedback-011 | combat-presentation-and-feedback.md | Combat presentation | Sound of the blow, cries, creature sounds, rank by pitch | ADR-0012 Decision 5, Decision 8, Decision 9 | ✅ Covered |
| TR-feedback-012 | combat-presentation-and-feedback.md | Combat presentation | Vibration: one at a time, stronger replaces weaker, length on the interface clock, through Input | ADR-0009 Decision 8 | ✅ Covered |
| TR-feedback-013 | combat-presentation-and-feedback.md | Combat presentation | Hero staggered, bands (once per entry, `band_cue_gap`), falls (one `hero.fall` for two), rising, hard landings | ADR-0006 catalogue (`staggered`, `band_changed`, `hero_down`, `hero_raised`, `strike_resolved` with reason); ADR-0012 Decision 5, Decision 8 (Critical never refused, interface share) | ✅ Covered |
| TR-feedback-014 | combat-presentation-and-feedback.md | Combat presentation | What a creature's release leaves (fan, shot, stamp ring); conditions on a creature's body, on the read tag and by ear | ADR-0002 Decision 5, Decision 10; ADR-0014 Decision 1 (Hobbled limp offset, dazed pose from state; drip is 31's pieces) | 🟡 Covered (Proposed: ADR-0002, ADR-0014) |
| TR-feedback-015 | combat-presentation-and-feedback.md | Combat presentation | The list of sounds as data: 142 definitions, caption keys `sound.<name>`, per-hero and cross-name limits kept by the asker, `min_gap` 0 on per-hero cues | ADR-0012 Decision 13 (`feedback_sounds.json` as extra rows), Decision 5 | ✅ Covered |
| TR-feedback-016 | combat-presentation-and-feedback.md | Combat presentation | Budgets: 96 pieces, 12 hit effects, drawing at most 1.0 ms; press to wind-up sound leaving the game within 50 ms | ADR-0013 Decision 4 row 11, Decision 5, Decision 13 | ✅ Covered |
| TR-feedback-017 | combat-presentation-and-feedback.md | Combat presentation | Slowed moments only through Game flow's `slow`, three cases, `slow_gap`, under the option | ADR-0004 Decision 5 (`slow` from F6, counts from N+1); ADR-0006 Decision 5 | ✅ Covered |
| TR-feedback-018 | combat-presentation-and-feedback.md | Combat presentation | Bright effects: no whole-picture flash; `flash_max` a second; dim over `bright_cover_max` of the picture; dim while over a creature's tell as seen from the eye, judged each frame; light follows | ADR-0002 Decision 9, Key Interfaces; ADR-0014 Key Interfaces (`extent_of`); ADR-0017 Decision 6 (`PictureView`) | 🟡 Covered (Proposed: ADR-0002, ADR-0014) |
| TR-feedback-019 | combat-presentation-and-feedback.md | Combat presentation | Four options, stored by Settings | ADR-0015 Decision 1, Decision 2, Decision 8, Decision 10; ADR-0007; ADR-0017 Decision 9 | ✅ Covered |
| TR-feedback-020 | combat-presentation-and-feedback.md | Combat presentation | Clocks: world-clock pieces and lights, interface-clock marks, chips, kick, vibration; still under a panel, marks and chips removed; nothing under a sheet or staged; cleared on area change | ADR-0004 Decision 5, Decision 9; ADR-0011 Decision 1; ADR-0008 Decision 8 `area_left` with ADR-0012 Decision 14 for its sounds | ✅ Covered |
| TR-feedback-021 | combat-presentation-and-feedback.md | Combat presentation | The account of a blow (words; read on a plain panel off the system menu); developer overlays in non-release builds only | ADR-0011 Decision 10; ADR-0013 Decision 7, Decision 9; ADR-0007 | ✅ Covered |
| TR-feedback-022 | combat-presentation-and-feedback.md | Combat presentation | Nothing saved | ADR-0005 Decision 5 | ✅ Covered |
| TR-feedback-023 | combat-presentation-and-feedback.md | Combat presentation | View kick: moves the picture only; acts and Interaction aim from the unkicked view; largest of a frame, capped `kick_max`, on the interface clock, under `view_kick` | ADR-0017 Decision 2, Decision 5 | ✅ Covered |
| TR-feedback-024 | combat-presentation-and-feedback.md | Combat presentation | Creature footsteps: from Figures' footfalls of the frame, 31 asks Sound for the step of the ground kind under the creature, placed at it; no new name | ADR-0014 Decision 3, Key Interfaces; ADR-0010 Decision 9 (`BodyGroundView`); ADR-0012 Decision 5 | 🟡 Covered (Proposed: ADR-0014) |
| TR-sound-001 | sound-playback-and-mix.md | Sound | Sounds asked for by name; a request carries placement, optional `pitch` and `from` where the definition takes them; definitions are data | ADR-0012 Decision 5, Decision 13 | ✅ Covered |
| TR-sound-002 | sound-playback-and-mix.md | Sound | Five groups, each a gain applied per voice; five player volumes on formula 1 | ADR-0012 Decision 3, Decision 9 | ✅ Covered |
| TR-sound-003 | sound-playback-and-mix.md | Sound | Importance; the voice budget with `critical_reserve`; Critical never refused | ADR-0012 Decision 5, Decision 8 | ✅ Covered |
| TR-sound-004 | sound-playback-and-mix.md | Sound | Every sound on one of three clocks; held (fade out, keep place) and resumed, nothing restarted; refused while its clock is stopped | ADR-0012 Decision 6; ADR-0004 Decision 5, Decision 7 | ✅ Covered |
| TR-sound-005 | sound-playback-and-mix.md | Sound | Sound ignores world speed except definitions with `follows_world_speed`; those stand still at 0 | ADR-0012 Decision 7 | ✅ Covered |
| TR-sound-006 | sound-playback-and-mix.md | Sound | Music cut under a Stopped level, not in the "no world" modes (a data list) | ADR-0012 Decision 9 (`TopState.base_mode_id`, `no_world_modes`) | ✅ Covered |
| TR-sound-007 | sound-playback-and-mix.md | Sound | Placement, distance profiles, left/right lean computed by our code; loops sleep beyond `far` | ADR-0012 Decision 9, Decision 14 (`ListenerView`) | ✅ Covered |
| TR-sound-008 | sound-playback-and-mix.md | Sound | Walls: a world ray at start and every `recheck_time`; closed doors solid, creatures not | ADR-0012 Decision 10; ADR-0010 Decision 1, Decision 2, Decision 10 (mask, `NOT_LOADED` a wall) | ✅ Covered |
| TR-sound-009 | sound-playback-and-mix.md | Sound | One room sound per place, three values, moved over `room_change_time`; tail dropped while Stopped | ADR-0012 Decision 11 | ✅ Covered |
| TR-sound-010 | sound-playback-and-mix.md | Sound | Takes and spreads from a chance source a test can fix | ADR-0012 Decision 8; ADR-0005 Decision 7 (`sound.takes` stream) | ✅ Covered |
| TR-sound-011 | sound-playback-and-mix.md | Sound | Limits per sound by name (`max_instances`, `min_gap`, defaults); one Voices line per speaker | ADR-0012 Decision 5, Decision 8 | ✅ Covered |
| TR-sound-012 | sound-playback-and-mix.md | Sound | Lowering by importance with `duck_gain_floor`, worked out once a frame | ADR-0012 Decision 9 | ✅ Covered |
| TR-sound-013 | sound-playback-and-mix.md | Sound | No warning loops; nothing by sound alone (visible equal, announcement); nothing waits on a sound | ADR-0012 Decision 5, Decision 8, Decision 13 | ✅ Covered |
| TR-sound-014 | sound-playback-and-mix.md | Sound | Stereo/Mono; mute in background; with no device accept and play nothing; a device that appears brings sound back without a restart | ADR-0012 Decision 4, Decision 9, Decision 12 | ✅ Covered |
| TR-sound-015 | sound-playback-and-mix.md | Sound | A limiter on the whole mix at `output_ceiling` | ADR-0012 Decision 12 | ✅ Covered |
| TR-sound-016 | sound-playback-and-mix.md | Sound | Period limits: mono for placed takes, `period_rate`, one echo, walls change loudness only, no Doppler | ADR-0012 Decision 13 (importer guards), Decision 10, Decision 11; Validation 12 | ✅ Covered |
| TR-sound-017 | sound-playback-and-mix.md | Sound | Sources that go away: loops stop over `unload_fade`; a replaced world stops all world and stage sounds at once; nothing saved | ADR-0012 Decision 14 | ✅ Covered |
| TR-sound-018 | sound-playback-and-mix.md | Sound | A sound asked in a frame starts with that frame; 50 ms to leaving the machine (advisory) | ADR-0004 Decision 2; ADR-0012 Decision 5, Validation 24; ADR-0013 Decision 13 | ✅ Covered |
| TR-sound-019 | sound-playback-and-mix.md | Sound | Levels readable in tests; runs with no audio device | ADR-0012 Decision 4, Decision 16 | ✅ Covered |
| TR-sound-020 | sound-playback-and-mix.md | Sound | Sound's own work at most 0.5 ms a frame (proposal) | ADR-0013 Decision 4 row 12 | ✅ Covered |
| TR-sound-021 | sound-playback-and-mix.md | Sound | The device's pool: `max_voices` (32, with `critical_reserve`) + `interface_voices` (6) + `music_voices` (2, outside rule 18) + fading sounds held to `fade_spare_voices` (4) | ADR-0012 Decision 8 (pool shares) | ✅ Covered |
| TR-sound-022 | sound-playback-and-mix.md | Sound | Rule 21's announcement made in the frame a Tell-or-above request passes rules 1, 7, 11, 16, heard or not; a caption from it is drawn the frame after the sound starts | ADR-0012 Decision 5 (one burst in Sound's step; `sound_requested`); ADR-0006 catalogue | ✅ Covered |
| TR-sound-023 | sound-playback-and-mix.md | Sound | Work per frame bounded: each playing Placed sound's wall line at most once per `recheck_time`, none for sleeping loops; each sleeping loop's distance at most once per `recheck_time` | ADR-0012 Decision 8 (sleeping loops, no ray), Decision 10 (`wall_rays_max`) | ✅ Covered |
| TR-boot-001 | game-flow.md | Boot (Platform) | Log is injected, never global; each level recorded in order; faults counted, and a fault fails any test (ADR-0005 D8) | ADR-0005 Decision 8 | ✅ Covered |
| TR-boot-002 | game-flow.md | Boot (Platform) | Stream seeds come from a stable FNV-1a 64 hash of the master seed and the stream name, the same on every machine and run (ADR-0005 D7) | ADR-0005 Decision 7 | ✅ Covered |
| TR-boot-003 | game-flow.md | Boot (Platform) | Chance draws stay in range (next_float in [0, 1), next_int inclusive); a master seed in 0..MASTER_SEED_MAX is built from two 32-bit words (ADR-0005 D7) | ADR-0005 Decision 7 | ✅ Covered |
| TR-boot-004 | game-flow.md | Boot (Platform) | Named chance streams: one instance per name, reseeded in place; a seed out of range is refused with one fault (ADR-0005 D7) | ADR-0005 Decision 7 | ✅ Covered |
| TR-boot-005 | game-flow.md | Boot (Platform) | A stream's draws never depend on draws from another stream (ADR-0005 D7) | ADR-0005 Decision 7 | ✅ Covered |
| TR-boot-006 | game-flow.md | Boot (Platform) | Every faked dependency is held as a narrow @abstract base with no state and no _init parameters (ADR-0005 D3) | ADR-0005 Decision 3 | ✅ Covered |
| TR-boot-007 | game-flow.md | Boot (Platform) | No autoload, global lookup or banned construction in src/; a CI ban check holds it (ADR-0005 D1, G1) | ADR-0005 Decision 1, G1 | ✅ Covered |
| TR-boot-008 | game-flow.md | Boot (Platform) | App is the only node of the main scene and the one composition root; a pre-filled narrow-base field is kept, never rebuilt (ADR-0005 D1, D9) | ADR-0005 Decision 1, Decision 9 | ✅ Covered |
| TR-boot-009 | game-flow.md | Boot (Platform) | Boot stage 1 builds the log, the exit adapter, the clocks and the chance streams; the engine never quits by itself on a close request (ADR-0005 D9; ADR-0004 D8) | ADR-0005 Decision 9; ADR-0004 Decision 8 | ✅ Covered |
| TR-boot-010 | game-flow.md | Boot (Platform) | Boot stages 2 to 6 build data, the Deferrer, text, Settings, Game flow and input in dependency order; nothing is handed before the stage line that makes it (ADR-0005 D9) | ADR-0005 Decision 9 | ✅ Covered |
| TR-boot-011 | game-flow.md | Boot (Platform) | Boot ends with the wiring, FrameLoop.setup with close_if_asked last in f7_between, and GameFlow.start as App._ready's last statement; Boot is left for Title (ADR-0005 D9; ADR-0004 D4) | ADR-0005 Decision 9; ADR-0004 Decision 4 | ✅ Covered |
| TR-boot-012 | game-flow.md | Boot (Platform) | A closed game leaves nothing behind: every built object freed, the orphan node count and AudioServer.bus_count as before, no leaked ObjectDB instances (ADR-0005 D10) | ADR-0005 Decision 10 | ✅ Covered |
| TR-boot-013 | game-flow.md | Boot (Platform) | Boot stage 10 builds Sound and the kit and hands every built owner its options before frame 1; the windowed game shows the title (ADR-0005 D9; ADR-0015 D8) | ADR-0005 Decision 9; ADR-0015 Decision 8 | ✅ Covered |
| TR-boot-014 | game-flow.md | Boot (Platform) | The physics behaviour check at Boot stage 1 passes on the pinned engine, frees every RID it makes, and stops Boot on the failure screen on a difference (architecture § 6.6; ADR-0010 D15) | architecture § 6.6; ADR-0010 Decision 15 | ✅ Covered |
| TR-boot-015 | game-flow.md | Boot (Platform) | The whole game boots headless to Title with every Services field built or named as Blocked or not yet built, every built object held for teardown, every ModeAsker distinct (ADR-0005 V13) | ADR-0005 V13 | ✅ Covered |
| TR-boot-016 | game-flow.md | Boot (Platform) | An exported desktop build carries every data and text file and starts to the title (ADR-0007 G, V16; ADR-0013 D9) | ADR-0007 G, V16; ADR-0013 Decision 9 | ✅ Covered |

## Known Gaps

No requirement is without a decision. Two kinds of remainder are tracked here so they are not lost.

**Answered on paper, with a check still owed** (the decision is written; the proof needs something that does not exist yet):

| Requirement | What is still owed |
|---|---|
| TR-input-021 | No test can see a temporary made and freed inside one frame (measured, probe G); that part is held by a code rule at code review (ADR-0009 Validation 31) |
| TR-movement-014 | Depth precision at `view_near` 0.1 m, measured on a real graphics card (ADR-0017 Validation 16) |
| TR-movement-017 | The bake's report of the world's measure, run on a built place (first the combat room, Movement AC-27). Which passages and gaps are meant is a person's to say (ADR-0001 Decision 15) |
| TR-roster-016 | The bake's placement checks, run on a built place with creature placements (ADR-0001 Decision 7) |
| TR-conditions-009 | The rest announcement's own name and its wire, from the record for system 15 (Rest shrines, defeat and return; its design is not started). The rule and the handler are in ADR-0018 Decision 8 and tested with a stand-in |
| TR-sound-014 | Losing or gaining a sound device during play, tried on real hardware (ADR-0012 Validation 23). The design marks it an open question |

**Resting on a record still Proposed** (per record, the requirements that name it):

- ADR-0001 (How places are made): TR-movement-001, TR-movement-008, TR-movement-017, TR-movement-022, TR-behaviour-008, TR-behaviour-014, TR-behaviour-020, TR-roster-015, TR-roster-016
- ADR-0002 (The rendering path): TR-ui-001, TR-feedback-004, TR-feedback-006, TR-feedback-008, TR-feedback-009, TR-feedback-014, TR-feedback-018
- ADR-0003 (What a save can identify): TR-movement-016, TR-party-001, TR-party-015, TR-conditions-015
- ADR-0014 (Figures: baked light, shade, shadow and animation on our clocks): TR-behaviour-012, TR-behaviour-022, TR-roster-012, TR-feedback-005, TR-feedback-009, TR-feedback-014, TR-feedback-018, TR-feedback-024

## Superseded Requirements

None. All 270 registry entries are `active`. Two were reworded on 2026-12-13 with the same intent
(their `revised` date is set): TR-conditions-015, TR-feedback-004, TR-feedback-006, TR-hits-009.
