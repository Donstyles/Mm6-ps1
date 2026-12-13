# ADR-0017: The party view: the camera, borrowing it, the view kick and staged views

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

**Numbering.** Ruling 17 (rulings by number: `docs/architecture/review-rulings-2026-12-13.md`)
fixes the number; the store platform interface becomes ADR-0019 in
architecture version 6.

## Date

2026-12-13 (written; amended the same day after the technical director's review, see Review
record)

## Last Verified

2026-12-13, Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf), agents' cloud container, Linux,
headless, no graphics card. Probes kept in `prototypes/adr-probes/adr-0017/`: `--doctool` for
the 4.7.2 class reference (not kept), and two scripts run with
`timeout 120 godot --headless --path proj -s <script>` in a project set to `gl_compatibility`.
All MEASURED:

| Probe | What it showed |
|---|---|
| doctool, `Camera3D.xml` | Defaults in 4.7.2: `far` 4000, `fov` 75, `near` 0.05, `keep_aspect` 1 (`KEEP_HEIGHT`), `doppler_tracking` 0 (disabled), `current` false. `make_current`, `unproject_position`, `project_ray_normal`, `is_position_behind` exist |
| `main.gd`, setup before the tree | A `Camera3D` set up under a `Node3D` before either is in the tree is the `SubViewport`'s camera once added (`get_camera_3d()`); a second camera added later does not take `current`; when the first leaves the tree, the second does |
| `main.gd`, height and turn | `keep_aspect` `KEEP_HEIGHT`, `fov` 60, a 960 by 540 `SubViewport`: a point 30° above the view line projects to y = 0.0, the picture's top edge (Movement AC-21's mark). `Basis.from_euler(Vector3(pitch, yaw, 0))`: yaw 0 looks along -Z, yaw +90° looks along -X (a turn to the left), pitch +30° looks 30° up; `project_ray_normal` at the centre equals `-basis.z` in all four cases; no roll |
| `main.gd`, a kick | Yaw 3°, fov 60, 540 lines: a point straight ahead moves 24.5 px, which is 270 x tan 3° / tan 30° |
| `main.gd`, limits | `fov` below 1 or above 179 prints an engine `ERROR` and keeps the old value. `near` takes 0.01, 0.001, 0.0 and -1.0 with no message |
| `near.gd`, near 0 | With `near` 0 the projection's fourth column is all 0: every depth comes out the same, so the depth test cannot work. At 0.1 the matrix is the ordinary one |
| `main.gd`, cost | 10,000 writes of the camera's transform and `fov`: 1.5 to 1.6 ms, 0.16 µs a write |

Not measured: anything drawn (no graphics card); depth precision at near 0.1 m on a real card;
`current` after a `WorldViewport` is hidden and shown again; the look of a kick. These are
Validation Criteria for a real machine.

## Decision Makers

The architecture coordinator and this record's author (lead programmer, with engine-programmer
and ux lenses). The owner has delegated these decisions and may overrule any. Reviews are listed
in the Review record.

## Summary

Movement owns the view's values; the render bridge owns the one `Camera3D` and alone writes it,
once a frame in `f6_present`. Three poses: the **eye pose** (eyes, facing, tilt, bob, dip,
smoothing) for aim, Interaction, the read and sight; the **shown pose** (eyes, a borrower's pose,
or the eased way back) for the listener, Figures and the HUD; the **drawn pose** (shown plus
Combat presentation's kick) for the camera only. Play modules are typed on `EyePoseSource`, which
has the eye pose alone (ruling 26). One staged-mode owner at a time borrows through a `ViewLease`;
when its mode leaves the stack the view returns over `view_return_time` on the stage clock. The
camera node is made by the render bridge at Boot stage 10 before World structure, which adds it
under `PlaceRoot` (ruling 21).

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Rendering (camera); Core (the view's values) |
| **Layer** | Core (Movement's view) and Foundation (the render bridge's camera) |
| **Knowledge Risk** | HIGH (4.7 is past the model's knowledge; `VERSION.md`). The record leans on long-standing `Camera3D` members only, each read from the 4.7.2 class reference and probed |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/rendering.md` (no `Camera3D` change listed for 4.4 to 4.7 other than the `Compositor` note); the 4.7.2 `--doctool` output |
| **Post-Cutoff APIs Used** | `@abstract` classes and methods (4.5), as the other records use them; no post-cutoff `Camera3D` member. Used and probed: `Camera3D.keep_aspect` (`KEEP_HEIGHT`), `fov`, `near`, `far`, `current`, `doppler_tracking`, `cull_mask`, `unproject_position`, `is_position_behind`, `project_ray_normal`; `Basis.from_euler`. `Basis`, `Transform3D` and `Vector3` in `ViewPose` are Variant math types, not engine API: principle 9 and ADR-0005 bar engine lookups and global state, not math, so a pure Movement class may use them |
| **Avoided** | `Camera3D.attributes`, `environment`, `compositor` (null: ADR-0002's shaders draw haze and light); `h_offset`, `v_offset`, `frustum_offset` (a kick turns the view); no `Tween` or interpolation on the camera (§ 16 principle 3) |
| **Verification Required** | Validation Criteria 16 to 18: depth precision at `view_near` 0.1 m on a real card; the camera stays current across Loading on a real driver; the kick's look |

> **Note**: Knowledge Risk is HIGH. This record must be validated again if the project moves to
> another engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (render bridge, F6 step, perspective camera, cull mask), ADR-0004 (phases, clocks, `mode_changed`), ADR-0005 (bases, adapters, Boot stages, capabilities), ADR-0006 (recording listeners, `PartyBodyView`), ADR-0007 (data, `check_across`), ADR-0008 (`PlaceRoot`, `WorldStructure.setup`), ADR-0009 (`LookValue`, Watching), ADR-0010 (`WalkerState.facing`, rays), ADR-0015 (`OptionsHandout`, `OptionsView`, the `movement` rows). ADR-0002 is Proposed; The others named are Accepted (2026-12-13). The parts resting on a record still Proposed stay blocked until that record is accepted. |
| **Enables** | ADR-0018 (`bind_view` at stage 9, its Decision 13); Movement's view story; Combat presentation's kick story; 39 Staged entrances; ADR-0011's chip placement and the HUD's aim mark; ADR-0012's `ListenerView` adapter; ADR-0014's "nearest the eye" |
| **Blocks** | Movement's view story, Combat presentation's kick story, the render bridge's camera story |
| **Ordering Note** | No record this one depends on depends on it (ADR-0015 does not depend on this one); ADR-0018 depends on this one. What it needs from others is under "Asks of other records", each with what this record stands on if refused |

## Context

### Problem Statement

The review of 2026-12-13 found the kick and aim without it (TR-feedback-023, new in that review)
with no record and TR-movement-014 (one borrower, the forced return, the near distance) partly
covered. ADR-0002's render bridge "sets the camera" in F6 but not from what; ADR-0012 reads
"Movement's view, the staged camera when system 39 exists"; ADR-0009 points here. Nobody has said
which pose each reader takes, who may move the view, or which object holds the camera.

### Current State

No code exists. ADR-0008's `WorldStructure.setup` already takes `party_view: Node3D`. Ruling 21
orders Boot stage 10: the owners of `PlaceRoot`'s standing children are built and set up before
World structure, without `add_child`, and `WorldStructure.setup` adds them.

### Constraints

- Gameplay modules touch no engine API but through the bridges (§ 16 principle 9): Movement may
  not hold a `Camera3D`.
- Presentation decides nothing (principle 6): the kick changes no outcome.
- No engine time (principle 3): returns and kicks run on Game flow's clocks.
- One `Camera3D` draws the world (Movement rule 19).
- The view is drawn from 0.1 m in front of it (Movement, Dependencies row "4 Period rendering";
  Edge Cases, "pressed into a corner"; wording by R99 point 13). The near plane's edges and corners
  reach further than 0.1 m from the eye; Decision 9 checks them.

### Requirements

Movement rules 1, 3, 9 and 19 to 22 with the view's states and edge cases; Combat presentation
rules 32 and 50 and formula 6; Hero actions rule 14; HUD rule 32 (AC-79); Game flow rules 5 and
11b. Each is a row of "GDD Requirements Addressed".

## Decision

### Decision 1: Movement owns the view's values; the render bridge owns the camera

- **Movement** (system 2) owns every value of the view (eye pose, borrow, return) through one
  pure object it builds, `PartyViewKeeper` (`extends PartyViewSource`): no node, no engine call.
- **The render bridge** (ADR-0002) owns the `PartyView` node and its one child `Camera3D`, and its
  code alone makes or writes a camera.
- **Combat presentation** (system 31) owns the kick's values (rule 32, formula 6) and writes them
  into a `ViewKick` record the render bridge owns, as Figures writes ADR-0002's `MoverFeet`.

Why: the GDD gives the view to Movement and the kick to Combat presentation, and principle 9 keeps
both away from the engine. The render bridge already writes the camera in F6 (ADR-0002, ADR-0004
Decision 2), so it stays the one writer.

### Decision 2: three poses, two bases, and who reads which

A pose is a `ViewPose`: an origin, a yaw and a pitch. No roll, ever (Movement rule 3). Yaw is in
radians about world up; 0 looks along -Z; positive turns left (the probe's convention for
`Basis.from_euler`); it is the body's `WalkerState.facing` (ADR-0010). Pitch is in radians,
positive up, held by Movement to `pitch_limit` (rule 3).

| Pose | What it is | Read by | Typed on, handed how |
|---|---|---|---|
| **Eye pose** | Origin: the body's feet + `eye_height` + the step-smoothing gap (rule 9) + the bob (formula 7) + the landing dip (formula 8). Yaw: the body's facing. Pitch: the tilt. Never borrowed, never kicked | The view line (rule 21): Hero actions' aim (rule 14), the roster's read (roster rule 18), creature sight when it aims at the party's eyes (ADR-0010 Decision 10), 5 Interaction; Combat presentation's bearing of a source (rule 32's direction, rule 31's sides) | `EyePoseSource` (ruling 26). Hero actions and the roster by ADR-0018's `bind_view` at stage 9, after Movement; Creature behaviour and Interaction the same way; Combat presentation at stage 10 (d) |
| **Shown pose** | At the eyes: the eye pose. Borrowed: the borrower's pose. Returning: the eased way between them (Decision 4) | The sound listener (ADR-0012's `ListenerView`); Figures' "nearest the eye" (ADR-0014); the render bridge; the HUD, through `at_eyes()` only | `PartyViewSource`. App's `ListenerView` and Figures adapters and the render bridge at stage 10; the HUD's read view (ruling 18) |
| **Drawn pose** | The shown pose with the kick's two angles added (Decision 5) | Only the `Camera3D`, and through it `PictureView` for marks drawn over the picture (Decision 6) | Never handed: the render bridge computes it |

`ViewLending` is handed only to staged-mode owners (Decision 3).

- **Play is typed on the eyes only** (ruling 26). `PartyViewSource extends EyePoseSource`; a play
  module holds an `EyePoseSource` and cannot call `shown_pose`. So "nothing in play reads the shown
  or kicked view" holds by type; Guideline 2's grep is a second guard.
- **Bob, dip and smoothing are in the eye pose**: they are the view (rule 19) and run on the world
  clock, so aim stays deterministic. `view_bob` Off moves a shot's start by at most 0.12 m; accepted.
- **Which frame each reader sees.** Aim (`w1_heroes`) reads the eye pose of the last frame's
  `w4_bodies`, before this frame's look is applied (ADR-0009): the pose of the picture the player
  last saw, less the kick. The roster's read (last in `w4_bodies`) reads this frame's eye pose.
  Creature sight and Interaction read whichever their phase gives, named in ADR-0018.
- **During a lend or a return the view line is the eye pose's, not the picture's middle.** The
  world runs during a return, and a shot must leave from the party's eyes, not from where the
  picture still is. The HUD's aim mark does not stand meanwhile (ruling 18; HUD rule 32, AC-79),
  so no mark claims otherwise. Movement rule 21 says the same (R99 point 13).
- **The sound listener reads the shown pose, not the drawn one**: it hears an entrance from where
  the picture is (as ADR-0012 Decision 14 has it), and does not swing with a kick, which "moves the
  picture and nothing else" (rule 32).
- **Figures reads the shown pose** for its 16 nearest casters, so the patches follow what is drawn.

Why: a picture that moves for a blow and a staged moment, and an aim that does not, pull apart.
Two bases and three named poses make each reader's view a matter of type.

### Decision 3: one borrower, through a lease

- `ViewLending.borrow(mode_id, borrower, out_holder)` gives a `ViewLease` or null. `ViewLending` is
  a capability (ADR-0005 Decision 4) App hands only to staged-mode owners (39; tests).
- **A borrow settles first** (ruling 31): before judging, `borrow` ends any lease whose mode the
  keeper has recorded as left or closed, and reads the level from this frame's
  `ClockView.level_in_force()` (F2 to F7 see this frame's values, ADR-0004). The keeper is handed
  the `ClockView` at `_init`. So a staged mode entered in this frame's F0 can borrow in its first
  `f4_stage` step, and a staged mode that REPLACED another can borrow at once. `step_view` does
  the same settling for a lease nobody replaces.
- **Refused** (null, one `warn`, the holder's name in `out_holder`) when another lease is still
  held after settling (Edge Cases: "refused and told who holds it"), or the level in force is not
  Staged (rule 20; `out_holder` gets `&""`). A borrow during a return is allowed: it starts from
  the shown pose and the return is dropped.
- The holder calls `lease.set_pose(origin, yaw, pitch)` from its `f4_stage` step; a fresh lease
  starts at the shown pose and an unset frame keeps the last pose.
- **Given back**: `lease.give_back()` starts the return (Decision 4) at once.
- **Forced back**: the keeper's `_on_mode_changed` records each `ModeChange` (ADR-0004). The test
  is by field: the lease ends when its `mode_id` equals `mode_left` (kinds `LEFT`, `REPLACED`,
  `BASE_REPLACED`) or is in `closed` (a close from outside: Loading, a load, "Try again", defeat,
  quit to Title). A pause over the staged mode arrives as `ENTERED` with the lease's mode in
  neither field, and does not end it. As a net, `step_view` also ends any lease it finds with the
  level in force Running.
- A lease outlives its mode from F0 to the end of F4 of the same frame; nothing is drawn in
  between, so it does not matter.
- An ended lease ignores `set_pose` with one `fault` log. Nothing of the borrow is saved (rule 23);
  a load, a new game and "Try again" start At the eyes (`reset()`, ADR-0005 Decision 5).

Why: rule 20 makes the return the view's own rule, not the borrower's courtesy; tying it to the
mode leaving the stack, which Game flow already announces, means a borrower that forgets, or a
mode closed from outside by Loading, still gives the view back.

### Decision 4: the return, on the stage clock

- Rule 20's formula, kept by the keeper: `s = clamp(t / view_return_time, 0, 1)`, share
  `w = 3s² - 2s³`, `t` counted on the **stage clock** from the frame the return starts.
  `view_return_time > 0` is checked at Boot (Decision 9).
- Origin: `from.origin.lerp(eye.origin, w)`. Yaw: `from.yaw + wrap(eye.yaw - from.yaw) x w`, with
  `wrap` into (-π, π], so it turns the short way, and the result wrapped back into [0, 2π). Pitch
  the same without the wraps. The target is the live eye pose of each frame (the body may walk
  while the view comes back). `w` rises monotonically from 0 to 1 and is 1 at `s = 1`, so with a
  moving target there is no overshoot and no jump at the end.
- **The hand wins at once** (Edge Cases; AC-34): `looked` is true when this frame's `look()` turn
  or tilt is non-zero after ADR-0009's shaping. The first frame Movement passes `looked` during a
  return, the keeper drops the facing's return: from that frame the shown yaw and pitch are the eye
  pose's, and the origin finishes its way back. The picture jumps by the remaining turn; the facing
  changes by exactly the look's amount (AC-34). A feel question for the game designer (Risks).
- **Placed during a return** (rule 18, `PartyBodyView.placed`): the return ends at once, At the
  eyes. A placing is behind Loading or after defeat; nothing should glide across it.
- Why the stage clock: it runs in Running and Staged and stops in Stopped (ADR-0004 Decision 5),
  so a pause holds the return; a slowed moment does not slow it; `max_world_step` caps a stalled
  frame (Alternative 4).

### Decision 5: the kick is two angles, laid on in F6 by the render bridge

- `ViewKick` holds `yaw_deg`, `pitch_deg` and the frame they were written for; the render bridge
  makes it and hands it to Combat presentation only (stage 10 (d)).
- **Combat presentation** computes formula 6 in its F6 step on the **interface clock**, which
  always runs, so a kick finishes while the world is stopped (rule 32, Edge Cases). It calls
  `set_kick` once **every** frame (0 and 0 when no kick, and when `feedback.view_kick` is Off),
  before placing any mark. Positive yaw turns left, positive pitch tips up; the source's side is
  taken from the **eye pose**. The render bridge clears nothing.
- **The render bridge** reads it after Combat presentation in `f6_present` (ADR-0004 Decision 2
  already orders them so) and writes the drawn pose: yaw + `deg_to_rad(yaw_deg)`, pitch +
  `deg_to_rad(pitch_deg)`. Pitch is not clamped to `pitch_limit`: at most 78° at the starting
  values, short of 90°, where the turn would lose its meaning.
- During a borrow the kick still lays on top of the shown pose. A blow during a staged mode is
  rare (the world is held); if one is announced, it is shown.
- Formula 6's yardstick (ruling 19, R99 point 12) is `kick_units = tan(kick) / tan(view_fov / 2) x
  canvas_h / 2`, which the probe measures: 24.5 px for 3° at fov 60 and 540 lines.

Why: a record written by the kick's owner and read by the camera's owner, in an F6 order ADR-0004
already fixes, needs no new step and no signal; an angle cannot move the eye pose by accident.

### Decision 6: the camera, and where and when it is written

- **Made at Boot by the render bridge** (stage 10 (b), ruling 21): a `Node3D` named `PartyView`
  with one child `Camera3D`, set before the tree: perspective, `keep_aspect = KEEP_HEIGHT`
  (`view_fov` spans the height, rule 19), `near = view_near`, `far = view_far`, doppler off,
  `cull_mask` per ADR-0002 Decision 12, `current = true`; `fov` is first written by the first
  `present`. No `add_child`: `WorldStructure.setup(..., party_view, ...)` adds it under `PlaceRoot`
  at stage 10 (e). `Services.party_view` is this node. Measured: it is then the viewport's camera,
  and a later camera does not take it.
- **Written once a frame**, in the render bridge's `present` in `f6_present`, after Combat
  presentation and after Sound: the camera's `transform` (its parent `PartyView` stays at identity)
  from the drawn pose, `Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), origin)`, and `fov`
  from `PartyViewSource.fov_deg()`. A changed `view_fov` shows from the next drawn frame (Movement
  Edge Cases). `near` and `far` are set once at Boot.
- **One writing function.** Both `present` and `PictureView` write through one private function of
  the render bridge, `_write_camera()`, which computes the drawn pose from the shown pose and
  `ViewKick`. Both writes in a frame give the same values, so "the render bridge alone writes the
  camera" holds: the code is the bridge's.
- **Only one `Camera3D` in `WorldViewport`.** Staged entrances borrow (Decision 3); a picture test
  moves the render bridge's own camera.
- **`PictureView`** (`render_bridge.picture_view()`, handed to Combat presentation at stage 10 (d))
  is the one way to ask where a world point falls in the drawn picture, for marks drawn over it
  (ADR-0011's chips under Combat presentation's Marks, its edge marks). Before it answers it calls
  `_write_camera()` through a `Callable`, so a mark placed after this frame's `set_kick` matches
  the picture drawn at the end of the frame. A `picture_point` before this frame's `set_kick` (the
  kit and the HUD run first in `f6_present`) logs one fault and uses last frame's kick. Marks over
  the picture follow the picture, kick included: they are presentation, not play.
- **At Title and while Loading** the camera is written as in any frame; what `WorldDisplay` shows
  then is ADR-0002's and ADR-0011's.

### Decision 7: what the view is while the world is Staged

| Level in force, mode | The view |
|---|---|
| Running (Exploring) | At the eyes, or Returning. Turned by `look` (ADR-0009) in `w4_bodies` |
| Staged, no borrower (the stand-in Defeat's Watching phase; any staged mode whose owner does not borrow) | At the eyes, held: the body is Held (rule 2), and bob, dip and smoothing stop where they are, being on the world clock. `look` does not fire (Watching context). A kick under way finishes on the interface clock: the stand-in's fall kick (3.0°, tipped forward) plays out over the Down plates |
| Staged, with a borrower (39 Staged entrances) | Borrowed: the borrower's pose, set in `f4_stage`. The body is Held where it is, speed and all |
| Stopped over Staged (a pause over an entrance) | Where it was. The stage clock is stopped, so the borrower does not move it and a return does not advance |
| Staged ends | The lease ends (Decision 3) and the view returns over `view_return_time` |

When system 15 replaces the stand-in Defeat, any camera move it wants is a borrow under
Decision 3.

### Decision 8: order in the frame

Movement has two steps, each in its own phase (ruling 23): its `w4_bodies` step and `step_view`.

```
F0  f0_modes      mode_changed: the keeper records
F2  f2_input      Input records look (ADR-0009)
F3  w1_heroes     Hero actions reads eye_pose (last frame's) for aim
    w4_bodies     Movement: body, then turn and tilt from look(), then
                    keeper.set_eyes(...): this frame's eye pose; the roster's read, last
F4  f4_stage      count_stage; staged performers (39: borrow settles, then lease.set_pose);
                    then keeper.step_view(clocks): settles, advances the return on the stage
                    clock, computes the shown pose                   (Movement's second step)
F6  f6_present    Kit, HUD (at_eyes); Figures (shown pose); Combat presentation (eye pose for
                    sides; ViewKick.set_kick; PictureView for marks); Sound (listener: shown
                    pose); RenderBridge.present: _write_camera()
```

`step_view` emits nothing and defers nothing. `_on_mode_changed` and `set_options` only record
(ADR-0006 Decision 5; ruling 24).

### Decision 9: data and options

- **Movement's view knobs**, sealed `ViewKnobs`, in `assets/data/movement/movement_view.json`
  (ADR-0007's form): `eye_height` 1.6, `pitch_limit_deg` 75, `view_return_time` 0.3,
  `step_smooth_time` 0.08, `bob_height` 0.03, `step_length` 1.5, `land_dip_max` 0.12,
  `land_dip_time` 0.2, `dip_start_speed` 4, with the GDD's safe ranges; and three this record adds:
  `view_near` 0.1 m (range 0.05 to 0.12: at the starting values of the other knobs every value in
  it passes both checks below; the corner check refuses above 0.120 m, the top-edge check above
  0.135 m), `view_far` 1000 m (range 300 to 4000; a first setting, to be checked against the
  largest place's haze, an ask of ADR-0002) and `view_aspect_max` 4.0 (range 3.56 to 5.0: the
  widest picture, width over height, that the corner check below is promised for; 4.0 covers a
  32:9 window, the widest shape Interface foundation rule 5 supports; ruling 33).
- **Checked across at Boot** (ADR-0007 `check_across`), refused if false, with `h =
  deg_to_rad(75) / 2` (the top of `view_fov`'s range):
  - `view_near > 0` (near 0 breaks the depth test, measured);
  - `view_return_time > 0`;
  - `body_height - eye_height - bob_height >= view_near / cos(h)` (the near plane's top edge:
    `0.1 / cos(37.5°)` = 0.126 m at the starting values, under 0.17 m);
  - `body_radius > view_near x sqrt(1 + (1 + view_aspect_max²) x tan²(h))` (its corners:
    `0.1 x sqrt(1 + (1 + 4.0²) x tan²(37.5°))` = 0.332 m at the starting values, under 0.4 m;
    at the top of `view_aspect_max`'s range, above about 4.95, this check refuses `view_near` 0.1);
  - `view_far > view_near x 1000`.
- **`view_aspect_max` is a promise, not a cap** (ruling 33). The world picture always fills the
  whole window and there are never bars (Interface foundation rules 3 and 5), so the render
  bridge does not hold the picture to it. Up to `view_aspect_max` the corner check above holds
  for every `view_fov` in range. On a wider window the game still runs and the check is not
  promised: at `view_fov` 75 the near plane's corners pass the body's radius from about 4.95
  to 1, so a wall hugged at an angle could be cut at the picture's far corners. Rule 5 promises
  and tests nothing outside 4:3 to 32:9, and this is inside that allowance.
- **Options** (ruling 24): `movement.view_fov` (whole degrees, 50 to 75, default 60) and
  `movement.view_bob` (flag, default on), rows of `movement_options.json`, reach Movement only
  through App's `OptionsHandout` calling `Movement.set_options(options: ViewOptions)`, which stores
  them for Movement's next step and hands them to the keeper (`PartyViewKeeper.set_options(options)`,
  recording only: no signal, no engine call). `ViewOptions` is Movement's typed record, built by its
  static `from_options(view: OptionsView)` (ADR-0015 Decision 8). `OptionsHandout.hand_all()` runs
  at the end of stage 10, before frame 1 (ruling 31); tests call `set_options` with a hand-built
  record. The defaults' one home is the rows (ruling 25): no value is coded. `view_kick` is
  `feedback.view_kick`, read by Combat presentation from its `FeedbackOptions` (ADR-0015). A change
  shows from the next drawn frame.
- `fov_deg()` returns the handed `view_fov`; Settings holds it in the row's range (ruling 28), so
  the engine's 1 to 179 guard is never reached. Before any `set_options` it logs one fault and
  returns -1.0 (one fault, on the first call only), and the render bridge writes `fov` only when
  the value is above 0.
- **Fixed in code**: no roll; the easing `3s² - 2s³`; `KEEP_HEIGHT`; one camera.

### Key Interfaces

```gdscript
# src/gameplay/movement/view_pose.gd
## One pose of the view: a point and a facing. No roll.
class_name ViewPose extends RefCounted
var origin: Vector3
## Radians about world up, in [0, 2π). 0 looks along -Z; positive turns left. The body's facing.
var yaw: float
## Radians, positive looks up.
var pitch: float

## The unit vector the pose looks along (the view line's direction).
func forward() -> Vector3:
	return Basis.from_euler(Vector3(pitch, yaw, 0.0)) * Vector3.FORWARD

## The pose as a transform, for the render bridge and the listener.
func to_transform() -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), origin)

## Copies another pose's fields into this one.
func copy_from(other: ViewPose) -> void:
	origin = other.origin
	yaw = other.yaw
	pitch = other.pitch

# src/gameplay/movement/eye_pose_source.gd
## The eyes only (ruling 26). What every play module is handed and typed on.
## Fake: FixedPartyView (tests/support/fakes/), which serves both bases.
@abstract class_name EyePoseSource extends RefCounted
## The eye pose: never borrowed, never kicked. Aim, Interaction, the read, sight, the kick's side.
@abstract func eye_pose(out: ViewPose) -> void

# src/gameplay/movement/party_view_source.gd
## The whole read view (Decision 2): for the render bridge, App's listener and Figures adapters,
## and the HUD's read view. Never handed to a play module.
@abstract class_name PartyViewSource extends EyePoseSource
## The shown pose: eyes, borrower's pose, or the way back.
@abstract func shown_pose(out: ViewPose) -> void
## True when the shown pose is the eye pose (At the eyes, no lease, no return); the HUD hides
## its aim mark otherwise (ruling 18, HUD rule 32, AC-79).
@abstract func at_eyes() -> bool
## The picture's height in degrees: the handed view_fov. Before any options: -1.0, with one
## fault, on the first call only.
@abstract func fov_deg() -> float
## AC-19, rule 17: how far the picture is still the region's far-haze colour after a return to
## safe ground: 1.0 on the frame of the return, falling linearly to 0.0 over `return_fade` (s) on
## the stage clock (as the view return, Decision 4), then cleared to 0.0; 0.0 when there was no
## return; at `return_fade` 0, 1.0 for that one frame only. Movement hands it; the render bridge
## draws it (Decision 5: every write to the picture is the bridge's). A placing gives no fade.
@abstract func return_fade_amount() -> float

# src/gameplay/movement/view_lending.gd
## The capability to borrow the view (Decision 3). Handed by App only to staged-mode owners.
@abstract class_name ViewLending extends RefCounted
## Settles first (ruling 31), then a lease, or null when refused; on refusal out_holder gets
## the holder's name, or &"" when the level in force is not Staged.
@abstract func borrow(mode_id: StringName, borrower: StringName,
		out_holder: Array[StringName]) -> ViewLease

# src/gameplay/movement/view_lease.gd
## One borrow of the view. Holds Callables of the keeper only (ADR-0005 Decision 3, rule 4).
class_name ViewLease extends RefCounted
## Sets the borrowed pose. After the lease has ended: ignored, one fault log.
func set_pose(origin: Vector3, yaw: float, pitch: float) -> void
## Ends the lease; the return starts at once.
func give_back() -> void
## False once given back or forced back.
func is_held() -> bool
## The staged mode the lease was taken for.
func mode_id() -> StringName

# src/gameplay/movement/view_options.gd
## Movement's options (ruling 24), handed by App's OptionsHandout.
class_name ViewOptions extends RefCounted
var view_fov: int      ## movement.view_fov, whole degrees
var view_bob: bool     ## movement.view_bob
## Builds the record from Settings' view; the only code that spells the ids (ADR-0015 D8).
static func from_options(view: OptionsView) -> ViewOptions

# Movement (its story's class) gains:
## func _init(..., view_knobs: ViewKnobs, clocks: ClockView, logger: Log): Movement's story fixes
## the rest of the list; it makes the keeper with PartyViewKeeper.new(view_knobs, clocks, logger)
## and takes no options (ruling 31).
## Stores the options for the next step and hands them to the keeper (ruling 24); records only.
## func set_options(options: ViewOptions) -> void
## The keeper Movement made in its _init. App reads it at Boot stages 9 and 10 and hands it on
## as EyePoseSource (play modules) or as PartyViewSource (the render bridge, the HUD, App's
## listener and figure adapters), and takes lending() from it (ADR-0005 Decision 9).
## func view_keeper() -> PartyViewKeeper
## Movement's adapter for pushes on the party (ADR-0010 Decision 11's PushSink), handed to
## Hits.bind_actors beside Creature behaviour's push_sink() (ADR-0018).
## func push_sink() -> PushSink

# src/gameplay/movement/party_view_keeper.gd
## Movement's view (Decisions 1 to 4, 7). Built by Movement in _init; pure, no node.
class_name PartyViewKeeper extends PartyViewSource
## clocks: this frame's ClockView, read by borrow() to settle (ruling 31).
func _init(knobs: ViewKnobs, clocks: ClockView, logger: Log) -> void
## Stores the options for the next step (ruling 24); records only.
func set_options(options: ViewOptions) -> void
## Movement's adapter for the capability, made once.
func lending() -> ViewLending
## Movement, in w4_bodies, after the body and the look: this frame's eye pose.
## lift is smoothing gap + bob + dip; looked is true when this frame's look() turn or tilt is
## non-zero after ADR-0009's shaping.
func set_eyes(feet: Vector3, yaw: float, pitch: float, lift: float, looked: bool) -> void
## Movement, when the party is placed (rule 18): a return ends at once. Starts no fade.
func placed() -> void
## Movement, when the party is returned to safe ground (rule 17): a view return ends at once, as
## placed() does, and the return fade starts at 1.0 (return_fade_amount), lasting fade_time (s):
## Movement passes its return_fade knob, which the keeper does not hold (story 013b ruling 1).
func returned(fade_time: float) -> void
## Movement's second step, last in f4_stage: settles, the return on the stage clock, the shown pose.
func step_view(clocks: ClockView) -> void
## Recording handler for ModeRequests.mode_changed; App connects it at stage 11.
func _on_mode_changed(change: ModeChange) -> void
## New game, load, "Try again": At the eyes, no lease (ADR-0005 Decision 5).
func reset() -> void

# src/gameplay/movement/view_knobs.gd: ViewKnobs, sealed, one float field per knob of Decision 9.

# src/render/view_kick.gd
## The kick on the shown pose this frame (Decision 5). The render bridge owns it; Combat
## presentation writes it every frame in its F6 step; nothing else is handed it.
class_name ViewKick extends RefCounted
## Degrees; positive yaw turns left, positive pitch tips up.
var yaw_deg: float
var pitch_deg: float
## The ClockView frame_index() the values were written for; -1 before the first write.
var written_frame: int = -1
## Called once every frame, 0 and 0 when there is no kick; frame is ClockView.frame_index().
func set_kick(yaw: float, pitch: float, frame: int) -> void

# src/render/picture_view.gd
## Where a world point falls in the drawn picture, kick included. For marks drawn over the
## picture only. Holds Callables of the render bridge only.
class_name PictureView extends RefCounted
## World point to picture pixels of WorldViewport; first calls the bridge's _write_camera().
## This frame is the render bridge's ClockView.frame_index(); a written_frame that differs is
## "before this frame's set_kick": one fault, last frame's kick.
func picture_point(point: Vector3) -> Vector2
## True when the point is behind the camera.
func is_behind(point: Vector3) -> bool

# Additions to ADR-0002's RenderBridge (an ask of ADR-0002):
#   func setup(..., view: PartyViewSource, knobs: ViewKnobs, ...) -> void
#   func party_view_node() -> Node3D     # PartyView with its Camera3D; not in the tree yet
#   func view_kick() -> ViewKick          # made once; handed to Combat presentation only
#   func picture_view() -> PictureView    # made once; handed to Combat presentation only
#   func _write_camera() -> void          # private; the one camera write (Decision 6)
```

### Implementation Guidelines

1. CI grep: `Camera3D` and `get_camera_3d` appear in `src/` only under `src/render/`;
   `Camera3D.new()` only in `render_bridge.gd`.
2. CI grep: `ViewKick` and `PictureView` appear only under `src/render/`,
   `src/presentation/combat/` and `src/app/`; `PartyViewSource` appears under `src/gameplay/` only
   in `src/gameplay/movement/`.
3. Movement calls `set_eyes` once every frame in `w4_bodies`, also with the world stopped (held
   values), so the eye pose is always this frame's.
4. Combat presentation calls `set_kick` once every frame, before any `picture_point`.
5. Yaw differences are wrapped into (-π, π] before easing; every stored yaw, the shown one
   included, is wrapped into [0, 2π); pitch is never wrapped.
6. App's Boot stage 10 follows ruling 21: (a) file source, mode askers, Save and load;
   (b) `render_bridge` built and set up, making `PartyView` with its camera, `MoverFeet`,
   `ViewKick`, `PictureView`; (c) the voice pool, voice output, take loader, `ListenerView`
   adapter, `sound`; (d) `figures` (App's adapters, the eye one over the keeper as
   `PartyViewSource`; `instance_slots`; `render_bridge.mover_feet()`) and `combat_presentation`
   (the keeper as `EyePoseSource`, `render_bridge.view_kick()` and `picture_view()`), both
   without `add_child`; (e) `world` set up with
   `render_bridge.party_view_node()`; (f) `add_child(render_bridge)`, `kit`, `hud`; then
   `OptionsHandout.hand_all()`. `Services.party_view` is the render bridge's node. The keeper,
   made by Movement at stage 9, is handed to the render bridge at (b).

### Asks of other records

| Record | Ask | If refused |
|---|---|---|
| ADR-0002 | `RenderBridge.setup(..., view: PartyViewSource, knobs: ViewKnobs, ...)`; add `party_view_node()`, `view_kick()`, `picture_view()` and the private `_write_camera()` (Decision 6); "sets the camera" cites ADR-0017; confirm `view_far` against the largest place's haze; no cap on `WorldViewport`'s shape (the picture always fills the window; ruling 33) | The render bridge's story carries these additions as written here; `view_far` 1000 stands until measured; without the cap the corner check holds at the starting values for any window up to about 4.95 to 1 (0.4 m at 4.95), so only a wider window could clip a wall |
| ADR-0004 | Decision 2's `f4_stage` row ends with "then Movement's `step_view`" (ruling 23) | None: ruling 23 grants a module a second step |
| ADR-0005 | Decision 9's stage 10 as ruling 21 (Guideline 6), `Services.party_view` is `render_bridge.party_view_node()`; `ViewLending` in Decision 4's capabilities; `EyePoseSource` and `PartyViewSource` in Decision 3's bases, fake `FixedPartyView` | None: rulings 21 and 26 bind it |
| ADR-0006 | Wiring: `ModeRequests.mode_changed` to `PartyViewKeeper._on_mode_changed` (R) | `step_view` ends a lease when the level in force is Running (Decision 3's net); a staged mode closed while another staged mode stays is then missed until the level runs |
| ADR-0008 | `WorldStructure.setup`'s `party_view` is `render_bridge.party_view_node()` (ruling 21 (e)) | None: ruling 21 binds it |
| ADR-0010 | Name the facing convention: `WalkerState.facing` in [0, 2π), 0 looks along -Z, positive turns left | This record's convention binds Movement's story |
| ADR-0011 | `Hud.setup` takes the party view's read view (`PartyViewSource`); the aim mark stands only while `at_eyes()` (ruling 18, AC-79); a chip's place is `PictureView.picture_point` | None for the aim mark: ruling 18 binds it. For chips: `PictureView` is this record's and stands; ADR-0011 only names it |
| ADR-0012 | Decision 14: App's `ListenerView` adapter reads `PartyViewSource.shown_pose`; "the staged camera when system 39 exists" is dropped | None: the adapter is App's and already reads Movement's view |
| ADR-0014 | "Nearest the eye" is `PartyViewSource.shown_pose().origin`, through App's adapter | Figures reads the eye pose; patches may switch during an entrance |
| ADR-0015 | Rows `movement.view_fov` (whole, 50 to 75, default 60) and `movement.view_bob` (flag, default on) in `movement_options.json`; a `movement` row in Decision 8's hand-over table, `Movement.set_options(ViewOptions.from_options(view))`, heard at Movement's next step; `OptionsHandout._init` gains a `movement_set` Callable (ruling 24) | None: ruling 24 binds it |
| ADR-0018 | `bind_view` (Hero actions and the roster, stage 9) takes `EyePoseSource`, not `PartyViewSource` (ruling 26) | None: ruling 26 binds it; until amended, Guideline 2's grep guards `shown_pose` |

## Alternatives Considered

### Alternative 1: Movement holds the `Camera3D` and writes it in `w4_bodies`

One object, and the GDD gives Movement the view. Lost: it puts an engine node in a play module
(principle 9), so Movement's tests need a tree; and the kick (F6) would be written into the node
aim reads, so "aim without the kick" becomes a discipline every reader must keep, not a fact.

### Alternative 2: the kick as a pivot `Node3D` between `PartyView` and the camera

The common engine pattern; the camera's local transform stays unkicked. Lost: two writers of one
picture in F6, the camera's global transform still kicked for any reader that takes it, and
Combat presentation holding a node, which ADR-0014's pattern (it reads views and writes records)
avoids.

### Alternative 3: a second camera for staged entrances, switched with `make_current`

The borrower moves its own camera freely. Lost: rule 19 says one camera; the return must blend
two poses anyway; `current` is engine state outside our frame order (the probe saw it pass to
another camera when the first left the tree); the listener, Figures and marks would have to learn
which camera is live.

### Alternative 4: the return on the interface clock, or the world clock

Lost: the interface clock runs under a pause, so a pause over an ending entrance would finish the
glide unseen; the world clock is slowed by a slowed moment and held during `resume_delay`.

## Consequences

### Positive

- "Nothing in play reads the shown or kicked view" holds by type (`EyePoseSource`), with a grep
  behind it.
- A borrower cannot strand the view: the return is the keeper's, tied to Game flow's own
  announcement, and a borrow is judged on this frame's state.
- ADR-0012's listener and ADR-0014's nearest figures get one named pose instead of "Movement's view
  or the staged camera".

### Negative

- Three poses and two bases to learn.
- While the view is lent or returning the HUD's aim mark does not stand (ruling 18): the aim stays
  on the eye pose's line and no mark claims otherwise.
- A look during a return makes the picture jump by the remaining turn (Decision 4).

### Neutral

- Stage 10's order changes (ruling 21).
- The kick's pitch may pass `pitch_limit` by up to `kick_max`.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| Depth shimmer at near 0.1 m on a real card under Compatibility | Validation 16: z-fighting between a floor and a figure lying on it at 30 m or 100 m | Raise `view_near` toward 0.12 (the top of its range, where the corner check stops it), lower `view_far`; if still seen, ask ADR-0002 for a decal offset |
| `current` lost when `WorldDisplay` or `WorldViewport` is hidden or the place changes | Validation 17 on a real driver; a black picture after Loading | The render bridge calls `make_current()` on `place_loaded` |
| Aim feels off by a frame at high turn speeds | Playtest: shots land where the view was, not where it is | None planned: the eye pose of the last drawn frame is what the player saw |
| The picture jumps by the remaining turn when the player looks during a return | Playtest: players report a snap after a staged entrance | The keeper keeps easing the remaining turn while the look is added on top; the facing still changes by exactly the look's amount (AC-34) |

## GDD Requirements Addressed

| TR id | GDD rule | How this record satisfies it |
|---|---|---|
| TR-movement-014 | `party-movement-and-camera.md` rules 19, 20 and Dependencies row "4 Period rendering" (drawn from 0.1 m in front of the view, R99 point 13); formulas 7, 8 | One camera, written only by the render bridge (Decisions 1, 6); `view_fov` spans the height through `KEEP_HEIGHT`, measured (Decision 6); bob and dip in the eye pose (Decision 2); one borrower, refusal naming the holder, forced eased return over `view_return_time` (Decisions 3, 4); `view_near` 0.1 m with its edge and corner checks (Decision 9) |
| TR-feedback-012 (the kick half) | `combat-presentation-and-feedback.md` rules 32, 33 and formula 6 | The kick is two angles in `ViewKick`, laid only on the drawn pose; largest, replace-if-larger, `kick_max`, interface clock, written 0 when `view_kick` is Off (Decision 5); the vibration half stays ADR-0009 Decision 8's |
| TR-feedback-023 (new in the 2026-12-13 review) | `combat-presentation-and-feedback.md` rule 32 and formula 6 (and rules 34, 36, 38's kicks) | The kick moves the picture only; aim and Interaction read the eye pose through `EyePoseSource` (Decisions 2, 5) |
| TR-feedback-019 (in part) | `combat-presentation-and-feedback.md` rule 50 | `view_kick` only: `feedback.view_kick` read by Combat presentation from `FeedbackOptions` (ruling 24), stored by ADR-0015 (Decisions 5, 9) |
| (Hero actions rule 14) | `hero-actions.md` rule 14 | A shot starts at `eye_pose().origin` along `forward()`, read at the release in `w1_heroes` (Decisions 2, 8). During a return the view line is the eye pose's, not the picture's middle (ruling 18); Movement rule 21 says so (R99 point 13) |
| (HUD rule 32) | `hud.md` rule 32, AC-79 | `PartyViewSource.at_eyes()`; the HUD hides the aim mark while it is false (Decision 2) |

Every other rule of Movement's that speaks of the view, the look or the camera:

| Movement rule | Covered by |
|---|---|
| 1 (the view at `eye_height`) | Here, Decision 2 (eye pose); the body is ADR-0010 Decision 3 |
| 2 (looks only in Exploring; Held) | ADR-0009 (contexts), ADR-0004 (clocks); the held view here, Decision 7 |
| 3 (looking: turn, tilt, `pitch_limit`, no roll, stick on the interface clock) | ADR-0009 (`LookValue`, shaping); applying it is Movement's story; no roll and the pose's convention here, Decision 2 |
| 4 (walking along the view's turn) | ADR-0010 (the body); the turn is `WalkerState.facing`, Decision 2 |
| 9 (step smoothing of the view's height) | Here, Decision 2 (in the eye pose); the walk's pieces are ADR-0010 Decision 5 |
| 19, 20 | Here (TR-movement-014) |
| 21 (the view line) | Here, Decision 2 (eye pose, `forward()`); its ray is ADR-0010 Decision 10 |
| 22 (others read the view line) | Here, `EyePoseSource`; the announcements are ADR-0006's `PartyBodyView` |
| 24 (look the same at any frame rate) | ADR-0004 Decision 1 and ADR-0009; bob, dip and smoothing on the world clock, the return on the stage clock, here |
| Edge Cases, "The view" | Here: `view_bob` Off (Decision 2), `view_fov` changed (Decision 6), corner and roof (Decision 9), second borrower (Decision 3), look while returning (Decision 4), borrowed while falling or riding (Decision 7) |

## Performance Implications

- Camera write: 0.16 µs a frame (measured, transform and `fov`, headless).
- `step_view`, `set_eyes` and the pose reads: a few float operations; under 5 µs a frame
  together (guessed, not measured).
- `PictureView.picture_point`: one camera catch-up and one `unproject_position` a mark; not
  measured; at most rule 28's chips a frame.
- No allocation a frame: poses are caller-owned and reused.

## Migration Plan

None: no code exists yet. The first story builds `ViewPose`, `EyePoseSource`, `PartyViewSource`,
`ViewOptions`, `PartyViewKeeper` with `set_eyes`, `step_view` and the lease, and `FixedPartyView`,
with their unit tests. The second builds the render bridge's `PartyView` node, `_write_camera`,
`ViewKick` and `PictureView`, with the integration tests. The kick's formula is Combat
presentation's story.

## Validation Criteria

Unit tests on the project's runner (`tests/unit/movement/`, `tests/unit/render/`), no tree; the
keeper is built by hand with a `ClockView` driven by a `ManualClockSource` and options set with a
hand-built `ViewOptions`:

1. **Eye pose** (AC-21 Logic part): feet (0, 0, 0), yaw 0, pitch 0, lift 0 gives origin (0, 1.6, 0)
   and `forward()` (0, 0, -1); pitch 30° gives (0, 0.5, -0.866); yaw 90° gives (-1, 0, 0) (AC-23).
2. **Return** (AC-22): a lease sets the pose 5 m away turned 90°; the mode leaves without
   `give_back`; stepping the stage clock by 1/60, the share is 0.0 at the start, 0.5 at 0.15 s,
   1.0 at 0.3 s, and the shown pose equals the eye pose from 0.3 s.
3. **One borrower**: a second `borrow` while one is held returns null and puts the first holder's
   name in `out_holder`; a `borrow` with the `ManualClockSource` at level Running is refused with
   `&""`.
4. **A borrow settles first**: a staged mode entered this frame borrows in its first `f4_stage`
   step: granted. Staged mode A, holding a lease, is REPLACED by staged mode B; B's borrow in that
   frame's `f4_stage`: granted, A's lease `is_held()` false.
5. **Forced back by field**: a lease ends on a `ModeChange` with its mode as `mode_left` of kind
   `LEFT`, `REPLACED` and `BASE_REPLACED`, and when its mode is in `closed`; an `ENTERED` change
   (a pause on top) with its mode in neither field leaves it held.
6. **Hand wins** (AC-34): during a return, `set_eyes(..., looked = true)` with the yaw changed by
   10° gives a shown yaw equal to the eye yaw that frame, while the origin is still between.
7. **Pause holds**: a Stopped level (stage step 0) for 60 frames leaves the return's share where it
   was.
8. **Shortest turn**: from yaw 350° to 10°, the share 0.5 gives 0°, not 180°, and every shown yaw
   is in [0, 2π).
9. **`placed()` during a return** ends it at once: the next shown pose is the eye pose.
10. **`reset()`** drops a held lease (`is_held()` false) and the view is At the eyes.
11. **`at_eyes()`** is false from the frame a lease is taken until the frame the shown pose equals
    the eye pose, true otherwise.
12. **Options**: `fov_deg()` before any `set_options` returns -1.0 and logs one fault; after
    `set_options` with `view_fov` 75 it returns 75.
13. **Kick never reaches play**: with `ViewKick` set to 3°, `eye_pose` and `shown_pose` are
    unchanged (the keeper never sees `ViewKick`), and the CI greps of Implementation Guidelines 1
    and 2 pass.
14. **Boot checks**: `view_near` 0, `view_return_time` 0, and a `view_near` whose top-edge reach
    passes the roof margin are each refused by `check_across`.

Integration test under `scene_root` (`tests/integration/render/`), headless (the probe ran it):

15. The render bridge's `PartyView` added to a `SubViewport` 960 by 540: the camera is the
    viewport's camera; with fov 60 a point 30° above the line projects to y = 0 (AC-21's mark);
    with `ViewKick` yaw 3°, a point straight ahead moves 24.5 ± 0.5 px, and `eye_pose` is
    unchanged; with `view_fov` changed to 75, the next `present` sets `fov` 75; a
    `picture_point` before `set_kick` logs one fault; with a `FixedPartyView` whose `fov_deg()` is
    -1.0, `present` leaves the camera's `fov` unchanged and the bridge logs nothing further (the
    keeper's one fault is the record).

On a real machine, or by eye:

16. At `view_near` 0.1 m and `view_far` 1000 m under Compatibility, a lying figure on a floor and
    a wall's decal at 30 m and 100 m show no shimmer while the view turns.
17. Title, a load, a place change and back: the picture is drawn by the party's camera after each
    (no black frame after Loading's last).
18. By the owner or the art director: kicks of 0.6° and 3.0° read as a jolt, not a sway (Combat
    presentation's feel criteria).

## Related

- `docs/architecture/architecture.md` § 6.3 (the tree), § 6.5 (the frame order), § 13.4 (owners).
- ADR-0002 (render bridge), ADR-0004 (phases, clocks), ADR-0005 (Boot, capabilities), ADR-0006
  (signals), ADR-0008 (`PlaceRoot`), ADR-0009 (look), ADR-0010 (body, rays), ADR-0011 (chips, the
  HUD), ADR-0012 (listener), ADR-0014 (Figures), ADR-0015 (options), ADR-0018 (`bind_view`).
- `design/gdd/party-movement-and-camera.md` rules 1, 3, 9, 19 to 22; `combat-presentation-and-feedback.md`
  rules 32, 50, formula 6; `hero-actions.md` rule 14; `hud.md` rule 32, AC-79; `game-flow.md`
  rules 5, 11b. R99 points 11 to 13.
- The rulings cited by number (17 to 19, 21, 23 to 26, 28, 29, 31, 33) are in
  `docs/architecture/review-rulings-2026-12-13.md`.

## Review record

Written 2026-12-13. Reviewed 2026-12-13 by the technical director (gate TD-ADR, verdict CONCERNS,
3 blocking and 15 advisory). Amended the same day; every finding taken:

- B1 (options against ruling 24): taken with rulings 24, 25 and 31: `Movement.set_options` and
  `PartyViewKeeper.set_options(ViewOptions)`, recording; `ViewOptions.from_options`; the keeper's
  `_init` takes no options; no coded stand-in (Decision 9, Key Interfaces, ADR-0015 ask).
- B2 (ruling 18): taken: `at_eyes()` on `PartyViewSource`, the HUD in Decision 2's table, the
  Negative bullet replaced, Validation 11, ADR-0011 ask citing AC-79.
- B3 (borrow on stale state): taken with ruling 31: a borrow settles first and reads this frame's
  `ClockView`, handed at `_init` (Decision 3, Key Interfaces, Validation 4).
- A1 (stage 10): taken: Guideline 6 as ruling 21; Summary and Decision 6 cite it.
- A2 (formula 6): taken: the corrected yardstick in Decision 5 (ruling 19); the Negative bullet
  removed.
- A3 (numbering): taken: Status note cites ruling 17.
- A4 (dependencies): taken: ADR-0015 in Depends On, ADR-0018 in Enables.
- A5 (who is handed what): taken as ruling 26's split: `EyePoseSource`, a column in Decision 2's
  table, `FixedPartyView` for both; an ask of ADR-0018.
- A6 (the frame each reader sees): taken in Decision 2.
- A7 (rule 21's wording): taken: the Hero actions row and Decision 2 cite R99 point 13.
- A8 (the jump): taken: the sentence, `looked` defined, a Risks row with the coordinator's fallback.
- A9 (edge values): taken: `view_return_time > 0`, the no-overshoot line, the shown yaw wrapped.
- A10 (near plane): taken: edge and corner checks with `view_aspect_max`; the GDD sentence by R99
  point 13.
- A11 (`PictureView` timing): taken: one `_write_camera()`, `set_kick` every frame, `clear()`
  removed, the fault before `set_kick`.
- A12 (post-cutoff): taken: `@abstract` (4.5) named; the math types line.
- A13 (ids): taken with ruling 29: TR-feedback-012 (kick half) first, TR-feedback-023 marked new,
  TR-feedback-019 in part.
- A14 (validation): taken: greps cited as 1 and 2, the fake named, Validation 5, 9, 10 and 12 to 14
  added, 15 marked headless.
- A15 (`mode_changed`): taken: the test by field, the F0 to F4 window stated, the ADR-0004 ask's
  fallback under ruling 23.

Confirming look, 2026-12-13, by the technical director: APPROVE (B1 to B3 closed). Its seven
advisory faults N1 to N7 were taken: N1 and N2 with ruling 33 (`view_aspect_max` 4.0, `view_near`
range 0.05 to 0.12), N3 to N7 as written. Ruling 33 first had the render bridge pillarbox a
window wider than `view_aspect_max`; that contradicted Interface foundation rules 3 and 5 (never
bars) and the coordinator withdrew it the same day, so Decision 9 now calls the knob a promise,
not a cap.

2026-12-13, integration look by the technical director over the seventeen records (APPROVE, eight
advisory faults, all taken by the coordinator in the reviewer's words): F2 Movement's `_init` is said to take the view knobs, the clocks and the logger for its keeper; F8 Guideline 6 (d) says which of Figures and Combat presentation is handed what.

## Amendment 2026-12-14: the far per place, and the far camera (ADR-0020)

In effect from 2026-12-14, when ADR-0020 was Accepted on the owner's confirmation; where the
lines above differ, this amendment governs.

- **`view_far`** stays the knob and its range (300 to 4,000 m), and is now the default only: the
  render bridge sets the world camera's `far` from the held place's baked `view_far` at
  `place_loaded`, and back to the knob when no place is held. "`near` and `far` are set once at
  Boot" becomes: `near` once at Boot, `far` per place. The check `view_far > view_near x 1000`
  holds for every baked figure in the range.
- **The far camera.** The render bridge writes a second camera, in the far picture's viewport
  (ADR-0020 Decision 4), in the same `_write_camera` call: the same shown pose and `fov`, its
  `near` and `far` from the manifest (`far_near`, `far_far`). It is the render bridge's alone, like
  the world camera; no play module reads it. Decision 1's "one camera" still holds for the world.

## Revision (2026-12-14)

- `PartyViewSource` gains `return_fade_amount() -> float`, the return fade of party-movement AC-19
  and rule 17 (`return_fade`, 0.15 s), named here as the party-movement EPIC's lead ruling 4 asked
  (Movement hands the amount through `PartyViewSource`; the render bridge draws it). Story 013 lead
  ruling 2 waited on this name. By the lead's ruling of 2026-12-14: the amount falls linearly over
  `return_fade` on the stage clock, as the view return, and is cleared to 0.0 after it; Movement
  tells the keeper of a return through a new `PartyViewKeeper.returned()`, which also ends a view
  return as `placed()` does; `placed()` starts no fade (so a return calls `returned()`, not
  `placed()`, from then on). Built by party-movement story 013b (written by the lead).

