# Technical Requirements Baseline: The Folded Kingdom

Date: 2026-12-12 (revised after the TD and LP reviews: six coverage cells corrected, A12). Source: the 13 approved GDDs as of commit 3a1929e (after ruling R91).
Every ID is PROVISIONAL: `docs/architecture/tr-registry.yaml` holds `requirements: []`.
IDs start at 001 for each system slug (checked with `registry.sh next-id tr <slug>`).
They become permanent only when `/architecture-review` writes them to the registry.

Columns: ID | GDD rule(s) | requirement (what the code must do) | domain | covered by.
Domains: LOOP (frame order, clocks, modes), INPUT, PHYS (collision and queries), NAV,
REND (rendering), UI, AUDIO, DATA (data files, validation), TEXT (text keys),
SAVE (persistence), SCENE (scenes, loading), RNG (chance), PERF, TEST.
"Covered by" names an existing ADR, a planned ADR (from ADR-0004, see architecture.md
§ Required ADRs), or "arch" where architecture.md itself settles it.

## 1 Input and bindings (`input-and-bindings.md`): slug `input`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-input-001 | 1 | Keyboard+mouse and one controller are read; device identity taken from the event type (4.7: `DEVICE_ID_KEYBOARD`/`DEVICE_ID_MOUSE`, not 0) | INPUT | ADR-0009 |
| TR-input-002 | 2, 4 | Systems read named actions, never keys; the action list is data | INPUT, DATA | ADR-0009 |
| TR-input-003 | 3, 17 | Input contexts; the live context is set by Game flow's top mode; a change takes effect at a frame boundary | INPUT, LOOP | ADR-0009, ADR-0004 |
| TR-input-004 | 5, 6 | Default bindings as data; two binding slots per action per device | INPUT, DATA | ADR-0009 |
| TR-input-005 | 7, 8 | Rebinding at run time, with a capture state and `capture_timeout` on the interface clock | INPUT | ADR-0009 |
| TR-input-006 | 9, F7 | Active device switching with `switch_stick_min`, `switch_mouse_min`, `switch_window` | INPUT | ADR-0009 |
| TR-input-007 | 10 | Pointer position in interface units; hidden or shown by active device | INPUT, UI | ADR-0009, ADR-0011 |
| TR-input-008 | 11, F1-F3 | Stick dead zone and response curve computed by our code from raw axes | INPUT | ADR-0009 |
| TR-input-009 | 12, F8 | Repeating navigation timed on the interface clock | INPUT | ADR-0009 |
| TR-input-010 | 13 | Hold or toggle per action (player option) | INPUT | ADR-0009 |
| TR-input-011 | 14 | Default keyboard bindings by physical key position; prompts show the letter the player's layout prints | INPUT, UI | ADR-0009 |
| TR-input-012 | 15, F6 | `move` normalised to length ≤ 1 (diagonal keys give 1); `look` from mouse and stick kept apart | INPUT | ADR-0009 |
| TR-input-013 | 16 | Read every drawn frame; a press and a release in one frame are both delivered; every press and release stamped on the interface clock; no delay added | INPUT, LOOP | ADR-0009, ADR-0004 |
| TR-input-014 | 18 | Window focus loss and controller loss are announced to Game flow | INPUT, LOOP | ADR-0009 |
| TR-input-015 | 19 | Adding an action is a data change plus a context entry | INPUT, DATA | ADR-0009 |
| TR-input-016 | 20 | Vibration requests by name, with a player option to turn off | INPUT | ADR-0009 |
| TR-input-017 | budget | ≤ 0.2 ms a frame (proposal) | PERF | ADR-0013 |
| TR-input-018 | ACs | Tests feed synthetic events and a fixed interface clock; no device needed | TEST | arch |

## 2 Party movement and camera (`party-movement-and-camera.md`): slug `movement`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-movement-001 | 1 | The party is one upright cylinder body | PHYS | ADR-0010 |
| TR-movement-002 | 2, 24 | One step per drawn frame of `world_step`; no fixed physics step; the same ground covered at 30, 60 and 144 fps | LOOP, PHYS | ADR-0004, ADR-0010 |
| TR-movement-003 | 3, F1, F2 | Look from stick (interface clock) and mouse; view pitch limits | INPUT | ADR-0009 |
| TR-movement-004 | 4-7, F3, F4 | Walking speed read from the `walk_speed` stat of Heroes and party; start, stop, slow walk curves | PHYS, DATA | arch |
| TR-movement-005 | 9, 10 | Steps up to `step_height` 0.4 m; slopes up to `max_slope` 40° | PHYS | ADR-0010 |
| TR-movement-006 | 11, F5 | Falling with a fall height reported to Hits (landing charged at the end of the movement phase) | PHYS, LOOP | ADR-0010, ADR-0004 |
| TR-movement-007 | 12 | Wall slides against world collision at any step length | PHYS | ADR-0010 |
| TR-movement-008 | 13 | Water kinds (wading, deep water) from the world's ground kind | PHYS | ADR-0010, ADR-0001 |
| TR-movement-009 | 14 | Creatures never hold the party (creature bodies do not block it as solids) | PHYS | ADR-0010 |
| TR-movement-010 | 15, F6 | Pushes applied by Hits fade over time | PHYS | ADR-0010 |
| TR-movement-011 | 16 | Riding movers (parts that move) | PHYS | ADR-0010, ADR-0001 |
| TR-movement-012 | 17 | Safe ground remembered for returns (Hits rule 23) | PHYS | ADR-0010 |
| TR-movement-013 | 18 | Placing the party at an arrival point from the place | SCENE | ADR-0008, ADR-0001 |
| TR-movement-014 | 19-21, F7, F8 | The view: one Camera3D, `view_fov`, step bob, landing dip, borrowed view, view line | REND | arch, ADR-0002 |
| TR-movement-015 | 22 | Queryable state: position, facing, speed, on ground, in water | LOOP | arch |
| TR-movement-016 | 23 | Saved: position, facing, safe ground | SAVE | ADR-0003 |
| TR-movement-017 | 25 | The world's measure (passage 1.0 x 2.0 m, platforms 1.6 m) checked by the bake report | SCENE | ADR-0001 |
| TR-movement-018 | budget | ≤ 0.5 ms a frame (proposal) | PERF | ADR-0013 |

## 6 Game flow (`game-flow.md`): slug `flow`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-flow-001 | 1, 2, 2a, 12 | Modes and phases as data rows (7 fields); adding a mode is data plus an owner | LOOP, DATA | ADR-0004 |
| TR-flow-002 | 3 | A mode stack with a base mode at the bottom; `max_stack_depth` 6 | LOOP | ADR-0004 |
| TR-flow-003 | 4, F1 | Three pause levels; the level in force is the most stopped on the stack | LOOP | ADR-0004 |
| TR-flow-004 | 5 | Three clocks: world, stage, interface; reading machine time anywhere else is a fault | LOOP | ADR-0004 |
| TR-flow-005 | 6, F2 | `world_step = min(frame_time, max_world_step) × world_speed × world_running` | LOOP | ADR-0004 |
| TR-flow-006 | 7, F3 | Slow requests (slowest wins, cut at `slow_max_duration` on the interface clock); `resume_delay` | LOOP | ADR-0004 |
| TR-flow-007 | 8, 8a, 9 | A request is answered in the same frame; it takes effect at the start of the next frame; one change a frame; priority; Defeat is never lost | LOOP | ADR-0004 |
| TR-flow-008 | 10 | Only the owner leaves its mode; a base change closes overlays top down, "closed from outside" | LOOP | ADR-0004 |
| TR-flow-009 | 11, 11a | The modes of the combat room: Boot, Loading, Exploring, Pause, Defeat (stand-in), Notice; reasons | LOOP | ADR-0004 |
| TR-flow-010 | 11b | Party down → Defeat after `party_down_hold` 1.5 s on the stage clock | LOOP | ADR-0004 |
| TR-flow-011 | 13, 14 | No fight mode; nothing queued while the world is stopped | LOOP | ADR-0004 |
| TR-flow-012 | 15-17, 19 | Starting again, pause menu, fatal stop, closing the game | LOOP, SCENE | ADR-0004, ADR-0008 |
| TR-flow-013 | 18, F5 | Loading as a list of tasks that report progress and a result; stall after `loading_stall_time` 30 s → Notice | SCENE | ADR-0008 |
| TR-flow-014 | 20 | Announcement order: what changed, the level if changed, top mode + phase + context + reason | LOOP | ADR-0004, ADR-0006 |
| TR-flow-015 | 21, F4 | Play time on the `play_step` | LOOP | ADR-0004 |
| TR-flow-016 | 18 (focus) | Focus loss → Pause when `pause_on_focus_loss` (player setting) | LOOP | ADR-0004 |
| TR-flow-017 | data | `think_interval ≥ max_world_step` checked when data is read | DATA | ADR-0007 |
| TR-flow-018 | budget | ≤ 0.05 ms a frame (proposal) | PERF | ADR-0013 |

## 7 Heroes and party (`heroes-and-party.md`): slug `party`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-party-001 | 1, 2 | Four heroes; a hero record of fixed fields | DATA | arch |
| TR-party-002 | 3, 22 | Callings and the first party as data | DATA | ADR-0007 |
| TR-party-003 | 4, 5 | Seven attributes; natural values only rise | DATA | arch |
| TR-party-004 | 6, F2 | Edge | DATA | arch |
| TR-party-005 | 7, 8, F6 | Pools in whole numbers; only this system writes a pool (change health, change mana, spend mana, with reasons) | LOOP | arch |
| TR-party-006 | 9, 10 | Standing/Down from health; "party down" counted at the end of every drawn frame, even with the world stopped, after every call finished | LOOP | ADR-0004 |
| TR-party-007 | 11, F5 | Health bands | DATA | arch |
| TR-party-008 | 12 | A stat catalogue (name, bearer kind, base, lo/hi, step, tier 0-3, owner) closed after start-up | DATA | arch, ADR-0007 |
| TR-party-009 | 12a | Creature bearers added and removed in any party state | LOOP | arch |
| TR-party-010 | 13-15, F1 | Modifiers flat/percent with source, stack key, label; combine by formula 1 | DATA | arch |
| TR-party-011 | 16 | A list of changes is taken whole, each judged against the state the changes before it leave (R91); recompute at once, lower tiers first; announce once per stat changed | LOOP | arch |
| TR-party-012 | 17 | Nothing hidden: every modifier and value queryable | LOOP | arch |
| TR-party-013 | 18 | No clock of its own | LOOP | arch |
| TR-party-014 | 19 | Announcements in fixed order; a listener's answering call waits until the change in hand is done, then runs FIFO | LOOP | ADR-0006 |
| TR-party-015 | 20, 21 | Building step (No party / Building / Live) from new or from a save; the save holds the rule-2 record only; restore without announcements | SAVE | ADR-0003, ADR-0005 |
| TR-party-016 | budget | ≤ 0.5 ms a frame (proposal) | PERF | ADR-0013 |

## 8 Hero actions (`hero-actions.md`): slug `actions`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-actions-001 | 1, 2 | Four hands with states (Ready, Winding up, Holding, Recovering, ...) as a state machine per hand | LOOP | arch |
| TR-actions-002 | 3-5, F3 | Ready and "who is up"; changes in slot order | LOOP | arch |
| TR-actions-003 | 6, 11, 25, 31 | Two acts per hero; act definitions as data rows | DATA | ADR-0007 |
| TR-actions-004 | 7, 8 | A press; an early press remembered for a short time (interface-clock stamp compared with world time rules) | INPUT, LOOP | ADR-0004, ADR-0009 |
| TR-actions-005 | 9, 10 | Stepping and picking heroes; one press, one act | INPUT | arch |
| TR-actions-006 | 12, 13, F5 | Wind-up and release timed on the world clock; haste stat | LOOP | ADR-0004 |
| TR-actions-007 | 14 | Aim from the view; a ray against world and bodies | PHYS | ADR-0010 |
| TR-actions-008 | 15, 16, F2 | Hold and recovery | LOOP | arch |
| TR-actions-009 | 17, 18 | Whiff; what a hit carries, handed to Hits as a strike | LOOP | arch |
| TR-actions-010 | 19, F4 | Slowing acts tell Movement what the feet do | LOOP | arch |
| TR-actions-011 | 20-22 | Broken acts, barred (`no_acts`), Down and raised | LOOP | arch |
| TR-actions-012 | 23 | Cover (shield) | LOOP | arch |
| TR-actions-013 | 24, 24a, F6, F7 | Uses from a menu; draughts in the combat room | LOOP | arch |
| TR-actions-014 | 26 | World stopped: hands stop with the world clock | LOOP | ADR-0004 |
| TR-actions-015 | 27 | Its stat (haste) registered in the catalogue | DATA | arch |
| TR-actions-016 | 28 | Announcements in fixed order (began/released/broken; hand changed; ready; up changed) | LOOP | ADR-0006 |
| TR-actions-017 | 29 | Frame order: clocks, releases due in slot order, holds end, recoveries end, then presses in Input's delivery order: first in the world phase | LOOP | ADR-0004 |
| TR-actions-018 | 30 | Saved: nothing beyond what rule 30 lists | SAVE | ADR-0003 |
| TR-actions-019 | budget | ≤ 0.1 ms a frame (proposal) | PERF | ADR-0013 |

## 9 Hits, damage and defence (`hits-damage-and-defence.md`): slug `hits`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-hits-001 | 1-4 | Receivers (heroes, creatures); sides; the party is one body holding four receivers | LOOP | arch |
| TR-hits-002 | 5, 6 | Strikes with four shapes | PHYS | ADR-0010 |
| TR-hits-003 | 7, F1 | Reach tested against logical cylinder bodies by our own arithmetic | PHYS | ADR-0010 |
| TR-hits-004 | 8 | Shots swept each frame, at most `max_shots` 64 in flight | PHYS, PERF | ADR-0010, ADR-0013 |
| TR-hits-005 | 9, F9 | Bursts | PHYS | ADR-0010 |
| TR-hits-006 | 10 | Direct strikes | LOOP | arch |
| TR-hits-007 | 11 | Sight: world-only rays (bodies never block sight) | PHYS | ADR-0010 |
| TR-hits-008 | 12, 13 | No roll to hit; which receivers a strike takes | LOOP | arch |
| TR-hits-009 | 14, F2, F3 | Which hero takes a blow; the lean | LOOP | arch |
| TR-hits-010 | 15, 16, F4 | Quality glancing/solid/telling; open | RNG | arch |
| TR-hits-011 | 17-20, F5 | Harm, kinds, armour, wards; applied through Heroes and party or the roster | LOOP | arch |
| TR-hits-012 | 21, 22, F6 | Jolt, footing, staggers, pushes | PHYS | ADR-0010 |
| TR-hits-013 | 23, F7, F8 | Falls and returns to safe ground charged in the landings step | LOOP | ADR-0004 |
| TR-hits-014 | 24, F10 | Its stats registered in the catalogue | DATA | arch |
| TR-hits-015 | 25 | One chance source with injectable numbers; the account of a blow kept (`account_keep` 32) | RNG, TEST | ADR-0005 |
| TR-hits-016 | 26 | Announcements | LOOP | ADR-0006 |
| TR-hits-017 | 27 | Strikes in one frame resolve in issue order against that frame's bodies; receiver down earlier → 0; striker down earlier still strikes | LOOP | ADR-0004 |
| TR-hits-018 | 28, 29 | Saved; leaving an area clears shots | SAVE, SCENE | ADR-0003, ADR-0008 |
| TR-hits-019 | budget | ≤ 0.5 ms a frame (proposal) | PERF | ADR-0013 |

## 10 Conditions (`conditions.md`): slug `conditions`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-conditions-001 | 1, 2 | A kind of condition is a data row of 11 fields, validated at start-up; a refused row leaves the kind absent | DATA | ADR-0007 |
| TR-conditions-002 | 3, 4 | Three ranks; families | DATA | arch |
| TR-conditions-003 | 5-7 | Laying: an ordered list of checks with nine answers; glancing carries nothing; immunity | LOOP | arch |
| TR-conditions-004 | 8, F1, F2 | Hold stats `hold_body`/`hold_mind` in the catalogue; duration | DATA | arch |
| TR-conditions-005 | 9, 10, F4, F6 | One of each kind per bearer; the stronger wins; the clock only runs down | LOOP | arch |
| TR-conditions-006 | 11 | Modifiers through Heroes and party | LOOP | arch |
| TR-conditions-007 | 12, F3 | Ticks of harm on the world clock | LOOP | ADR-0004 |
| TR-conditions-008 | 13-15 | Marks; barring short, capped and never twice running | LOOP | arch |
| TR-conditions-009 | 16-19, F5 | Ends, cures, going down, rest | LOOP | arch |
| TR-conditions-010 | 20 | Nothing hidden: list queryable | LOOP | arch |
| TR-conditions-011 | 21 | Announcements; listener answering calls deferred FIFO | LOOP | ADR-0006 |
| TR-conditions-012 | 22 | Faces (ailing, addled) for the HUD | UI | arch |
| TR-conditions-013 | 23 | Its stats and venom harm (`ward_venom`) | DATA | arch |
| TR-conditions-014 | 24 | Stepped bearer by bearer: heroes in slot order then creatures in roster order; each bearer's conditions in the order laid; laid this frame does not count down | LOOP | ADR-0004 |
| TR-conditions-015 | 25 | Saved per hero; rebuilt in the building step without announcements | SAVE | ADR-0003, ADR-0005 |
| TR-conditions-016 | 26, 27 | Roster bearers; leaving an area | SCENE | ADR-0008 |
| TR-conditions-017 | 31-34 (Interface) | Text keys `cond.<id>.name/what/ends` | TEXT | ADR-0007 |
| TR-conditions-018 | budget | ≤ 0.2 ms a frame (proposal; the rule's 1 ms allowance is the ceiling) | PERF | ADR-0013 |

## 12 Creature behaviour (`creature-behaviour.md`): slug `behaviour`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-behaviour-001 | 1 | One cylinder body per creature; a bearer in Heroes and party | PHYS | ADR-0010 |
| TR-behaviour-002 | 2, 3 | World clock; thinks every `think_interval` 0.2 s spread over frames; timing (tells) stepped every frame | LOOP | ADR-0004 |
| TR-behaviour-003 | 4 | No chance; ties: nearer to the party, then lower placement number | LOOP, TEST | arch |
| TR-behaviour-004 | 5-11, F1, F2 | Senses: sight (one world ray per think), hearing, nearness, harm, the cry; notice meter | PHYS | ADR-0010 |
| TR-behaviour-005 | 12-20 | Six states as a state machine per creature | LOOP | arch |
| TR-behaviour-006 | 21 | Speed is a stat | DATA | arch |
| TR-behaviour-007 | 22, 24, F4 | Standing places (slots ring); making room | NAV | ADR-0010 |
| TR-behaviour-008 | 23 | Paths over walkable ground per body size; at most one path query per think | NAV | ADR-0010 |
| TR-behaviour-009 | 25 | Barring the way | NAV | ADR-0010 |
| TR-behaviour-010 | 26-33, F5, F6 | One hand; act rows; choosing; turn book (`tells_at_once` 2, `release_gap` 0.5); tell, release, recovery, open | LOOP, DATA | arch |
| TR-behaviour-011 | 30, 31 | A tell ending this frame releases even if broken or killed earlier in the frame: second in the world phase | LOOP | ADR-0004 |
| TR-behaviour-012 | 34, 35 | Broken tells; staggers | LOOP | arch |
| TR-behaviour-013 | 36, F7 | Pushes | PHYS | ADR-0010 |
| TR-behaviour-014 | 37 | Falls with `ground_probe_step` 0.1 m ground probing | PHYS | ADR-0010 |
| TR-behaviour-015 | 38 | Five marks from Conditions | LOOP | arch |
| TR-behaviour-016 | 39 | Announcements | LOOP | ADR-0006 |
| TR-behaviour-017 | 40 | Nothing saved this pass; leaving an area | SAVE, SCENE | ADR-0003, ADR-0008 |
| TR-behaviour-018 | 41, 42 | Profiles as data rows; a bad act row refused, a bad profile field clamped | DATA | ADR-0007 |
| TR-behaviour-019 | F3 | Where a shot is aimed | PHYS | arch |
| TR-behaviour-020 | OQ | How many creatures may think in one place (cost unknown) | PERF | ADR-0013 |

## 13 Creature roster and threat reading (`creature-roster-and-threat-reading.md`): slug `roster`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-roster-001 | 1, 2, 25 | A kind is a data row; a creature is one of a kind; the first four kinds | DATA | ADR-0007 |
| TR-roster-002 | 3 | A creature's stats in the catalogue (creature bearer) | DATA | arch |
| TR-roster-003 | 4, 6, F4 | Taking harm; three hurt states | LOOP | arch |
| TR-roster-004 | 5, 19 | No number is the player's; what the read never says | UI | arch |
| TR-roster-005 | 7 | Dying | LOOP | arch |
| TR-roster-006 | 8 | Immunities | DATA | arch |
| TR-roster-007 | 9-14, F1, F2, F5, F6 | Rank rules checked when the data is read | DATA | ADR-0007 |
| TR-roster-008 | 15 | Checked when the data is read (refuse or clamp) | DATA | ADR-0007 |
| TR-roster-009 | 16 | Villains off the ladder | DATA | arch |
| TR-roster-010 | 17, 22, F3 | Standing, moving with the party | LOOP | arch |
| TR-roster-011 | 18, F7 | The read (what is looked at); a view ray | PHYS, UI | ADR-0010 |
| TR-roster-012 | 20, 21 | The body says it first; seen before it sees | REND | ADR-0002, ADR-0014 |
| TR-roster-013 | 23 | Announcements; the roster order is the order used by Conditions rule 24 | LOOP | ADR-0006 |
| TR-roster-014 | 24 | Saved (with ADR-0003's ids) | SAVE | ADR-0003 |

## 29 Interface foundation (`interface-foundation.md`): slug `ui`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-ui-001 | 1 | Two layers: the world picture (540 lines, ADR-0002) and the interface at native resolution, each fitted to the screen in its own way | REND, UI | ADR-0002, ADR-0011 |
| TR-ui-002 | 2, 3, F1, F2 | Interface units; the canvas (`canvas_h` 360 to 480) | UI | ADR-0011 |
| TR-ui-003 | 4, F3 | Two frames: sheet frame (`frame_h` 360) and edge frame (height `canvas_h`, R91) | UI | ADR-0011 |
| TR-ui-004 | 5 | Supported screens | UI | ADR-0011 |
| TR-ui-005 | 6-10 | Everything is a kit piece; piece states; unavailable keeps place and focus; target size; plates, sheets, panels | UI | ADR-0011 |
| TR-ui-006 | 11-15, F4 | One focus over the engine's split mouse/keyboard focus (4.6); moving focus by `navigate` and by pointer; focus never lost | UI | ADR-0011 |
| TR-ui-007 | 16, 17 | Acting; nothing by pointer alone | UI | ADR-0011 |
| TR-ui-008 | 18-23, F9 | Layers, one screen one mode, open/close/swap, display stacking | UI, LOOP | ADR-0011, ADR-0004 |
| TR-ui-009 | 24, 25, F6 | Notices; the message line | UI | ADR-0011 |
| TR-ui-010 | 26-30 | Prompts name actions; picture families by device; "not bound"; the prompt row | UI, INPUT | ADR-0011, ADR-0009 |
| TR-ui-011 | 31-34 | Every word from a keyed table; keys by group owner; English fallback then `[key]`; each missing key logged once | TEXT | ADR-0007 |
| TR-ui-012 | 35-38, F5, F8 | Three voices; text size; fitting words; languages and letters | UI, TEXT | ADR-0011 |
| TR-ui-013 | 39, 40, F3 | Fields, drafts, the letter board | UI | ADR-0011 |
| TR-ui-014 | 41 | The kit's cues through Sound | AUDIO | arch |
| TR-ui-015 | 42, 43 | Motion on the interface clock | UI, LOOP | ADR-0004 |
| TR-ui-016 | 44 | Every press answers within the frame | UI, PERF | ADR-0011 |
| TR-ui-017 | 45 | The game's own pointer | UI | ADR-0011 |
| TR-ui-018 | F7 | Keeping the focused row in view | UI | ADR-0011 |

## 30 HUD (`hud.md`): slug `hud`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-hud-001 | 1 | One layer, kit pieces only | UI | ADR-0011 |
| TR-hud-002 | 2, 35 | Keeps no figure of its own; never shows what rule 35 forbids | UI | arch |
| TR-hud-003 | 3 | A change shows in the frame it is announced: the HUD is drawn after all announcements of the frame | LOOP, UI | ADR-0004 |
| TR-hud-004 | 4-7, F1, F9 | Pieces and places; clear middle; what shows in which mode | UI | ADR-0011 |
| TR-hud-005 | 8-10, F7 (frame `canvas_h`) | Four plates in slot order | UI | ADR-0011 |
| TR-hud-006 | 11 | Portraits | UI | ADR-0011 |
| TR-hud-007 | 11a, F10 | Idle faces; generators seeded by slot | RNG, UI | ADR-0005 |
| TR-hud-008 | 12-15, F2 | Tubes, tide mark, band | UI | ADR-0011 |
| TR-hud-009 | 16-18 | A blow, a stagger, Down and raised | UI | arch |
| TR-hud-010 | 19-22, F3, F4 | Action shape; exact fill; stepped clocks; barred | UI, LOOP | ADR-0004 |
| TR-hud-011 | 23-26 | The yoke, glyphs, shield sign, pick keys | UI | ADR-0011 |
| TR-hud-012 | 27, F5 | Marks | UI | arch |
| TR-hud-013 | 28, 29, F6-F8 | Say line, messages | UI | ADR-0011 |
| TR-hud-014 | 30-32 | The read, fitting words, aim mark | UI | arch |
| TR-hud-015 | 33, 34 | Map corner (slot), corner keys | UI | ADR-0011 |
| TR-hud-016 | 36 | A new piece must ask | UI | arch |
| TR-hud-017 | 37 | Motion and time on the interface clock | LOOP | ADR-0004 |
| TR-hud-018 | 38, 39 | Sound; options | AUDIO | arch |
| TR-hud-019 | 40 | Names for pieces, so a test can ask what was drawn | TEST, UI | ADR-0011 |
| TR-hud-020 | 41 | What it costs: ≤ 0.5 ms (proposal) | PERF | ADR-0013 |
| TR-hud-021 | 42 | Saved: nothing beyond options | SAVE | arch |

## 31 Combat presentation and feedback (`combat-presentation-and-feedback.md`): slug `feedback`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-feedback-001 | 1, 2 | A pure listener; decides nothing; turning `slowed_moments` Off gives the same outcome blow for blow | LOOP | ADR-0006 |
| TR-feedback-002 | 3 | Shows in the frame of the event | LOOP | ADR-0004 |
| TR-feedback-003 | 4 | Two ways (sight and sound) for everything that matters | AUDIO, REND | arch |
| TR-feedback-004 | 5-7 | No hands, no weapon, nothing on a creature; made of the world's stuff | REND | ADR-0002 |
| TR-feedback-005 | 8-10 | Order of weight; heroes' and creatures' looks | REND | ADR-0002, ADR-0014 |
| TR-feedback-006 | 10a, F9a | Lights that move: at most `fx_lights_max` (0 to 7, `fx_lights_max` + 1 ≤ 8) OmniLight3D; fall by at most `light_from` × min(dt/`light_fade`, 0.5) a frame (R91) | REND | ADR-0002 |
| TR-feedback-007 | 11, F1 | A wind-up sound built to its length | AUDIO | ADR-0012 |
| TR-feedback-008 | 12-21, F2 | Act began, arc, arrow, ring and burst, whiff, fizzle, broken act, shield, ready | REND | ADR-0002 |
| TR-feedback-009 | 23-27 | Hit effect, stuff not blood, direction, many blows a frame, reeling and dying | REND | ADR-0002 |
| TR-feedback-010 | 28, 29, F3, F4 | Numbers for harm; the edge mark (in the edge frame, `canvas_h`) | UI | ADR-0011 |
| TR-feedback-011 | 30, 31, 39, 41, F5, F7 | The sound of the blow, cries, creature sounds, rank in the ear | AUDIO | ADR-0012 |
| TR-feedback-012 | 32, 33, F6 | View kick; vibration | REND, INPUT | ADR-0009 |
| TR-feedback-013 | 34-38 | Hero staggered, bands, falls, rising, landings | REND, UI | arch |
| TR-feedback-014 | 40, 42-45 | What a release leaves; conditions shown | REND | ADR-0002 |
| TR-feedback-015 | 46 | The list of sounds (data) | AUDIO, DATA | ADR-0012 |
| TR-feedback-016 | 47, F10 | Budgets: 96 pieces, ≤ 1.0 ms (proposal) | PERF | ADR-0013 |
| TR-feedback-017 | 48, F8 | Slowed moments through Game flow's slow requests | LOOP | ADR-0004 |
| TR-feedback-018 | 49, F9 | Bright effects limit | REND | ADR-0002 |
| TR-feedback-019 | 50 | Options | DATA | ADR-0007 |
| TR-feedback-020 | 51 | Clocks, stopping and modes | LOOP | ADR-0004 |
| TR-feedback-021 | 52, 53 | The account of a blow; developer overlays (non-release builds only) | TEST | arch |
| TR-feedback-022 | 54 | Nothing saved | SAVE | arch |

## 36 Sound playback and mix (`sound-playback-and-mix.md`): slug `sound`

| ID | Rule | Requirement | Domain | Covered by |
|---|---|---|---|---|
| TR-sound-001 | 1, 1a, 2 | Sounds asked for by name; definitions are data | AUDIO, DATA | ADR-0012 |
| TR-sound-002 | 3, 4, F1 | Groups as buses; player volumes | AUDIO | ADR-0012 |
| TR-sound-003 | 5, 18 | Importance; the voice budget | AUDIO, PERF | ADR-0012 |
| TR-sound-004 | 6, 7 | Every sound on one of the three clocks; held (fade out, keep place) and resumed, nothing restarted | AUDIO, LOOP | ADR-0012, ADR-0004 |
| TR-sound-005 | 8 | Sound does not follow world speed, except definitions with `follows_world_speed` | AUDIO | ADR-0012 |
| TR-sound-006 | 9 | Music under a held world | AUDIO | ADR-0012 |
| TR-sound-007 | 10, 11, 13, F2-F4 | Placement, distance, left/right lean computed by our code | AUDIO | ADR-0012 |
| TR-sound-008 | 12 | Walls: a world ray | AUDIO, PHYS | ADR-0012, ADR-0010 |
| TR-sound-009 | 14 | Room sound per place, change over `room_change_time` | AUDIO | ADR-0012 |
| TR-sound-010 | 15 | Takes and pitch spread from a chance source a test can fix | RNG | ADR-0005 |
| TR-sound-011 | 16, 17 | Limits per sound; one line per speaker | AUDIO | ADR-0012 |
| TR-sound-012 | 19, F5 | Turning down for what matters | AUDIO | ADR-0012 |
| TR-sound-013 | 20-22 | No warning loops; nothing by sound alone; nothing waits on a sound | AUDIO | arch |
| TR-sound-014 | 23 | Stereo/Mono; mute in background | AUDIO | ADR-0012 |
| TR-sound-015 | 24 | A limiter on the whole mix at `output_ceiling` | AUDIO | ADR-0012 |
| TR-sound-016 | 25 | Period limits for a single sound | AUDIO | arch |
| TR-sound-017 | 26 | Sources that go away | AUDIO | ADR-0012 |
| TR-sound-018 | 27 | Timing | AUDIO, LOOP | ADR-0004 |
| TR-sound-019 | OQ | Levels readable in tests; runs with no audio device | TEST | ADR-0012 |
| TR-sound-020 | budget | ≤ 0.5 ms a frame (proposal) | PERF | ADR-0013 |

## Counts

| System | Slug | TRs |
|---|---|---|
| 1 Input and bindings | input | 18 |
| 2 Party movement and camera | movement | 18 |
| 6 Game flow | flow | 18 |
| 7 Heroes and party | party | 16 |
| 8 Hero actions | actions | 19 |
| 9 Hits, damage and defence | hits | 19 |
| 10 Conditions | conditions | 18 |
| 12 Creature behaviour | behaviour | 20 |
| 13 Creature roster | roster | 14 |
| 29 Interface foundation | ui | 18 |
| 30 HUD | hud | 21 |
| 31 Combat presentation | feedback | 22 |
| 36 Sound playback and mix | sound | 20 |
| **Total** | | **241** |

Grouping note: one TR may cover several GDD rules where they need the same piece of code.
Every numbered rule of the 13 GDDs is cited by at least one TR, except purely
player-facing rules with no technical consequence beyond "arch" listener code.
