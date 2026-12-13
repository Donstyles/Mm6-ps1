# ADR-0017: The party view: the camera, borrowing it, the view kick and staged views

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

**Numbering, for the coordinator.** The architecture document's § 15 (2026-12-13) still lists
ADR-0017 as "Store platform interface (44)". This record was given the number by its brief; § 15
needs the row changed and the store interface renumbered.

## Date

2026-12-13

## Last Verified

2026-12-13, Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf), agents' cloud container, Linux,
headless, no graphics card. Probes outside the repository, in the session scratchpad
(`arch/probe-0017/`): `--doctool` for the 4.7.2 class reference, and two scripts run with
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
or the eased way back) for the listener and Figures; the **drawn pose** (shown plus Combat
presentation's kick) for the camera only. One staged-mode owner at a time borrows through a
`ViewLease`; when its mode leaves the stack the view returns over `view_return_time` on the stage
clock. The camera node is made by the render bridge at Boot before World structure, which adds it
under `PlaceRoot`.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Rendering (camera); Core (the view's values) |
| **Layer** | Core (Movement's view) and Foundation (the render bridge's camera) |
| **Knowledge Risk** | HIGH (4.7 is past the model's knowledge; `VERSION.md`). The record leans on long-standing `Camera3D` members only, each read from the 4.7.2 class reference and probed |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/rendering.md` (no `Camera3D` change listed for 4.4 to 4.7 other than the `Compositor` note); the 4.7.2 `--doctool` output |
| **Post-Cutoff APIs Used** | None. Used and probed: `Camera3D.keep_aspect` (`KEEP_HEIGHT`), `fov`, `near`, `far`, `current`, `doppler_tracking`, `cull_mask`, `unproject_position`, `is_position_behind`, `project_ray_normal`; `Basis.from_euler` |
| **Avoided** | `Camera3D.attributes`, `environment`, `compositor` (null: ADR-0002's shaders draw haze and light); `h_offset`, `v_offset`, `frustum_offset` (a kick turns the view); no `Tween` or interpolation on the camera (§ 16 principle 3) |
| **Verification Required** | Validation Criteria 9 to 11: depth precision at `view_near` 0.1 m on a real card; the camera stays current across Loading on a real driver; the kick's look |

> **Note**: Knowledge Risk is HIGH. This record must be validated again if the project moves to
> another engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (render bridge, F6 step, perspective camera, cull mask), ADR-0004 (phases, clocks, `mode_changed`), ADR-0005 (bases, adapters, Boot stages, capabilities), ADR-0006 (recording listeners, `PartyBodyView`), ADR-0007 (data, `check_across`), ADR-0008 (`PlaceRoot`, `WorldStructure.setup`), ADR-0009 (`LookValue`, Watching), ADR-0010 (`WalkerState.facing`, rays). All Proposed |
| **Enables** | Movement's view story; Combat presentation's kick story; 39 Staged entrances; ADR-0012's `ListenerView` adapter; ADR-0014's "nearest the eye"; ADR-0011's chip placement |
| **Blocks** | Movement's view story, Combat presentation's kick story, the render bridge's camera story |
| **Ordering Note** | No record this one depends on depends on it. What it needs from them is under "Asks of other records", each with what this record stands on if refused. ADR-0015 (Settings) is being written now: the field-of-view option is an ask of it, not a dependency |

## Context

### Problem Statement

The review of 2026-12-13 found TR-feedback-023 (the kick, and aim without it) with no record and
TR-movement-014 (one borrower, the forced return, the near distance) partly covered. ADR-0002's
render bridge "sets the camera" in F6 but not from what; ADR-0012 reads "Movement's view, the
staged camera when system 39 exists"; ADR-0009 points here. Nobody has said which pose each reader
takes, who may move the view, or which object holds the camera.

### Current State

No code exists. ADR-0008's `WorldStructure.setup` already takes `party_view: Node3D`. The review
ruled that App builds and sets up the owners of `PlaceRoot`'s standing children before World
structure, without `add_child`, and that `WorldStructure.setup` adds them.

### Constraints

- Gameplay modules touch no engine API but through the bridges (§ 16 principle 9): Movement may
  not hold a `Camera3D`.
- Presentation decides nothing (principle 6): the kick changes no outcome.
- No engine time (principle 3): returns and kicks run on Game flow's clocks.
- One `Camera3D` draws the world (Movement rule 19, TR-movement-014).
- The view must be drawn from 0.1 m (Movement, Dependencies, row "4 Period rendering"; Edge Cases,
  "pressed into a corner"): `body_height - eye_height - bob_height` is 0.17 m and `body_radius`
  0.4 m at the starting values, both above it.

### Requirements

Movement rules 1, 3, 9 and 19 to 22 with the view's states and edge cases; Combat presentation
rule 32 and formula 6; Hero actions rule 14; Game flow rules 5 and 11b. Each is a row of "GDD
Requirements Addressed".

## Decision

### Decision 1: Movement owns the view's values; the render bridge owns the camera

- **Movement** (system 2) owns every value of the view (eye pose, borrow, return) through one
  pure object it builds, `PartyViewKeeper` (`extends PartyViewSource`): no node, no engine call.
- **The render bridge** (ADR-0002) owns the `PartyView` node and its one child `Camera3D`, and is
  the only code that makes or writes a camera.
- **Combat presentation** (system 31) owns the kick's values (rule 32, formula 6) and writes them
  into a `ViewKick` record the render bridge owns, as Figures writes ADR-0002's `MoverFeet`.

Why: the GDD gives the view to Movement and the kick to Combat presentation, and principle 9 keeps
both away from the engine. The render bridge already writes the camera in F6 (ADR-0002, ADR-0004
Decision 2), so it stays the one writer.

### Decision 2: three poses, and who reads which

A pose is a `ViewPose`: an origin, a yaw and a pitch. No roll, ever (Movement rule 3). Yaw is in
radians about world up; 0 looks along -Z; positive turns left (the probe's convention for
`Basis.from_euler`); it is the body's `WalkerState.facing` (ADR-0010). Pitch is in radians,
positive up, held by Movement to `pitch_limit` (rule 3).

| Pose | What it is | Read by |
|---|---|---|
| **Eye pose** | Origin: the body's feet + `eye_height` + the step-smoothing gap (rule 9) + the bob (formula 7) + the landing dip (formula 8). Yaw: the body's facing. Pitch: the tilt. Never borrowed, never kicked | The view line (rule 21): Hero actions' aim (rule 14), 5 Interaction, the roster's read (roster rule 18), creature sight when it aims at the party's eyes (ADR-0010 Decision 10); Combat presentation's bearing of a source (rule 32's direction, rule 31's sides) |
| **Shown pose** | At the eyes: the eye pose. Borrowed: the borrower's pose. Returning: the eased way between them (Decision 4) | The sound listener (ADR-0012's `ListenerView`); Figures' "nearest the eye" (ADR-0014); the render bridge |
| **Drawn pose** | The shown pose with the kick's two angles added (Decision 5) | Only the `Camera3D`, and through it `PictureView` for marks drawn over the picture (Decision 6) |

- **Bob, dip and smoothing are in the eye pose**: they are the view (rule 19) and run on the world
  clock, so aim stays deterministic. `view_bob` Off moves a shot's start by at most 0.12 m; accepted.
- **Aim reads the eye pose of the last frame's `w4_bodies`** (Hero actions runs in `w1_heroes`,
  before this frame's look is applied, ADR-0009): the pose of the picture the player last saw, less
  the kick. Never the shown pose: while the view returns the world runs, and a shot must leave
  from the party's eyes, not from where the picture still is.
- **The sound listener reads the shown pose, not the drawn one**: it hears an entrance from where
  the picture is (as ADR-0012 Decision 14 has it), and does not swing with a kick, which "moves the
  picture and nothing else" (rule 32).
- **Figures reads the shown pose** for its 16 nearest casters, so the patches follow what is drawn.

Why: a picture that moves for a blow and a staged moment, and an aim that does not, pull apart.
Handing each reader only its pose makes "nothing in play reads the kicked view" true by
construction: no play module is handed `ViewKick`, `PictureView` or the camera.

### Decision 3: one borrower, through a lease

- `ViewLending.borrow(mode_id, borrower)` gives a `ViewLease` or null. `ViewLending` is a
  capability (ADR-0005 Decision 4) App hands only to staged-mode owners (39; tests).
- **Refused** (null, one `warn`, the holder's name in `out_holder`) when another lease is held
  (Edge Cases: "refused and told who holds it") or the level in force is not Staged (rule 20). A
  borrow during a return is allowed: it starts from the shown pose and the return is dropped.
- The holder calls `lease.set_pose(origin, yaw, pitch)` from its `f4_stage` step; a fresh lease
  starts at the shown pose and an unset frame keeps the last pose.
- **Given back**: `lease.give_back()` starts the return (Decision 4) at once.
- **Forced back**: the keeper listens to `ModeRequests.mode_changed` (ADR-0004) and records it. When
  the lease's `mode_id` is in `mode_left` or in `closed` (`LEFT`, `REPLACED`, `BASE_REPLACED` or a
  close from outside), the keeper ends the lease in its next step and starts the return; as a net,
  it also ends any lease it finds with the level in force Running. A pause over the staged mode
  does not end the lease.
- An ended lease ignores `set_pose` with one `fault` log. Nothing of the borrow is saved (rule 23);
  a load, a new game and "Try again" start At the eyes (ADR-0005 Decision 5).

Why: rule 20 makes the return the view's own rule, not the borrower's courtesy; tying it to the
mode leaving the stack, which Game flow already announces, means a borrower that forgets, or a
mode closed from outside by Loading, still gives the view back.

### Decision 4: the return, on the stage clock

- Rule 20's formula, kept by the keeper: `s = clamp(t / view_return_time, 0, 1)`, share
  `w = 3s² - 2s³`, `t` counted on the **stage clock** from the frame the return starts.
- Origin: `from.origin.lerp(eye.origin, w)`. Yaw: `from.yaw + wrap(eye.yaw - from.yaw) x w`, with
  `wrap` into (-π, π], so it turns the short way. Pitch the same without the wrap. The target is
  the live eye pose of each frame (the body may walk while the view comes back).
- **The hand wins at once** (Edge Cases; AC-34): the first frame Movement turns or tilts the view
  from `look` during a return, the keeper drops the facing's return: from that frame the shown yaw
  and pitch are the eye pose's, so the facing changes by exactly the look's amount; the origin
  finishes its way back.
- **Placed during a return** (rule 18, `PartyBodyView.placed`): the return ends at once, At the
  eyes. A placing is behind Loading or after defeat; nothing should glide across it.
- Why the stage clock: it runs in Running and Staged and stops in Stopped (ADR-0004 Decision 5),
  so a pause holds the return; a slowed moment does not slow it; `max_world_step` caps a stalled
  frame (Alternative 4).

### Decision 5: the kick is two angles, laid on in F6 by the render bridge

- `ViewKick` holds `yaw_deg` and `pitch_deg`; the render bridge makes it and hands it to Combat
  presentation only.
- **Combat presentation** computes formula 6 in its F6 step on the **interface clock**, which
  always runs, so a kick finishes while the world is stopped (rule 32, Edge Cases). It writes the
  offset once with `set_kick`, before placing any mark, and 0 when `view_kick` is Off. Positive yaw
  turns left, positive pitch tips up; the source's side is taken from the **eye pose**.
- **The render bridge** reads it after Combat presentation in `f6_present` (ADR-0004 Decision 2
  already orders them so) and writes the drawn pose: yaw + `deg_to_rad(yaw_deg)`, pitch +
  `deg_to_rad(pitch_deg)`. Pitch is not clamped to `pitch_limit`: at most 78° at the starting
  values, short of 90°, where the turn would lose its meaning.
- During a borrow the kick still lays on top of the shown pose. A blow during a staged mode is
  rare (the world is held); if one is announced, it is shown.

Why: a record written by the kick's owner and read by the camera's owner, in an F6 order ADR-0004
already fixes, needs no new step and no signal; an angle cannot move the eye pose by accident.

### Decision 6: the camera, and where and when it is written

- **Made at Boot by the render bridge** (stage 10, before World structure, the review's ruling): a
  `Node3D` named `PartyView` with one child `Camera3D`, set before the tree: perspective,
  `keep_aspect = KEEP_HEIGHT` (`view_fov` spans the height, rule 19), `near = view_near`,
  `far = view_far`, doppler off, `cull_mask` per ADR-0002 Decision 12, `current = true`. No
  `add_child`: `WorldStructure.setup(..., party_view, ...)` adds it under `PlaceRoot`. Measured: it
  is then the viewport's camera, and a later camera does not take it.
- **Written once a frame**, in the render bridge's `present` in `f6_present`, after Combat
  presentation and after Sound: the camera's `transform` (its parent `PartyView` stays at identity)
  from the drawn pose, `Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), origin)`, and `fov`
  from `PartyViewSource.fov_deg()`. A changed `view_fov` shows from the next drawn frame (Movement
  Edge Cases). `near` and `far` are set once at Boot.
- **Only one `Camera3D` in `WorldViewport`.** Staged entrances borrow (Decision 3); a picture test
  moves the render bridge's own camera.
- **`PictureView`** (`render_bridge.picture_view()`) is the one way to ask where a world point falls
  in the drawn picture, for marks drawn over it (ADR-0011's chips, Combat presentation's marks).
  Before it answers it brings the camera up to this frame's drawn pose (an idempotent write through
  a `Callable` of the render bridge), so a mark placed in Combat presentation's step, after its
  `set_kick`, matches the picture drawn at the end of the frame. Marks over the picture follow the
  picture, kick included: they are presentation, not play.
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

```
F2  f2_input      Input records look (ADR-0009)
F3  w1_heroes     Hero actions reads eye_pose (last frame's) for aim
    w4_bodies     Movement: body, then turn and tilt from look(), then
                    keeper.set_eyes(...): this frame's eye pose
F4  f4_stage      count_stage; staged performers (39: lease.set_pose);
                    then keeper.step_view(clocks): ends a lease whose mode left, advances the
                    return on the stage clock, computes the shown pose     (new, last in f4_stage)
F6  f6_present    ... Figures (shown pose); Combat presentation (eye pose for sides;
                    ViewKick.set_kick; PictureView for marks); Sound (listener: shown pose);
                    RenderBridge.present: camera from shown pose + ViewKick, fov
```

`step_view` emits nothing and defers nothing. The keeper's `_on_mode_changed` only records
(ADR-0006 Decision 5).

### Decision 9: data and options

- **Movement's view knobs**, sealed `ViewKnobs`, in `assets/data/movement/movement_view.json`
  (ADR-0007's form): `eye_height` 1.6, `pitch_limit_deg` 75, `view_return_time` 0.3,
  `step_smooth_time` 0.08, `bob_height` 0.03, `step_length` 1.5, `land_dip_max` 0.12,
  `land_dip_time` 0.2, `dip_start_speed` 4, with the GDD's safe ranges; and two this record adds:
  `view_near` 0.1 m (range 0.05 to 0.15) and `view_far` 1000 m (range 300 to 4000; a first setting,
  to be checked against the largest place's haze, an ask of ADR-0002).
- **Checked across at Boot** (ADR-0007 `check_across`), refused if false: `view_near > 0` (near 0
  breaks the depth test, measured); `body_height - eye_height - bob_height >= view_near` and
  `body_radius > view_near` (Movement Tuning Knobs, "knobs that work on each other"); `view_far >
  view_near x 1000`.
- **Options** (stored by ADR-0015): `view_fov` (whole degrees, 50 to 75, 60 at the start),
  `view_bob` (On) and `view_kick` (On). Movement reads `view_fov` and `view_bob`; Combat
  presentation reads `view_kick`; each through the read view ADR-0015 gives, every frame, so a
  change shows from the next drawn frame. `fov_deg()` clamps to 50..75 so the engine's 1..179 guard
  is never reached.
- **Fixed in code**: no roll; the easing `3s² - 2s³`; `KEEP_HEIGHT`; one camera.

### Key Interfaces

```gdscript
# src/gameplay/movement/view_pose.gd
## One pose of the view: a point and a facing. No roll.
class_name ViewPose extends RefCounted
var origin: Vector3
## Radians about world up. 0 looks along -Z; positive turns left. The body's facing.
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
func copy_from(other: ViewPose) -> void

# src/gameplay/movement/party_view_source.gd
## Read view of the party view (Decision 2). Movement's PartyViewKeeper implements it;
## tests use FixedPartyView (tests/support/fakes/).
@abstract class_name PartyViewSource extends RefCounted
enum ViewState { AT_EYES = 0, BORROWED = 1, RETURNING = 2 }
## The eye pose: never borrowed, never kicked. Aim, Interaction, the read, sight.
@abstract func eye_pose(out: ViewPose) -> void
## The shown pose: eyes, borrower's pose, or the way back. Listener, Figures, RenderBridge.
@abstract func shown_pose(out: ViewPose) -> void
@abstract func view_state() -> PartyViewSource.ViewState
## The picture's height in degrees, from the view_fov option, clamped to 50..75.
@abstract func fov_deg() -> float

# src/gameplay/movement/view_lending.gd
## The capability to borrow the view (Decision 3). Handed by App only to staged-mode owners.
@abstract class_name ViewLending extends RefCounted
## A lease, or null when refused; on refusal out_holder gets the holder's name (or &"" when
## the level in force is not Staged).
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
func mode_id() -> StringName

# src/gameplay/movement/party_view_keeper.gd
## Movement's view (Decisions 1 to 4, 7). Built by Movement in _init; pure, no node.
class_name PartyViewKeeper extends PartyViewSource
func _init(knobs: ViewKnobs, options: ViewOptions, logger: Log) -> void
## Movement's adapter for the capability, made once.
func lending() -> ViewLending
## Movement, in w4_bodies, after the body and the look: this frame's eye pose.
## lift is smoothing gap + bob + dip; looked is true when look turned or tilted the view.
func set_eyes(feet: Vector3, yaw: float, pitch: float, lift: float, looked: bool) -> void
## Movement, when the party is placed (rule 18): a return ends at once.
func placed() -> void
## Step, last in f4_stage: forced return, the return on the stage clock, the shown pose.
func step_view(clocks: ClockView) -> void
## Recording handler for ModeRequests.mode_changed; App connects it at stage 11.
func _on_mode_changed(change: ModeChange) -> void
## New game, load, "Try again": At the eyes, no lease (ADR-0005 Decision 5).
func reset() -> void

# src/gameplay/movement/view_knobs.gd: ViewKnobs, sealed, one float field per knob of Decision 9.

# ViewOptions: ADR-0015's read view of view_fov and view_bob (an ask). Until it exists, a
# fixed stand-in with 60 and true.

# src/render/view_kick.gd
## The kick on the shown pose this frame (Decision 5). The render bridge owns it; Combat
## presentation writes it once in its F6 step; nothing else is handed it.
class_name ViewKick extends RefCounted
## Degrees; positive yaw turns left, positive pitch tips up.
var yaw_deg: float
var pitch_deg: float
func set_kick(yaw: float, pitch: float) -> void
func clear() -> void

# src/render/picture_view.gd
## Where a world point falls in the drawn picture, kick included. For marks drawn over the
## picture only. Holds Callables of the render bridge only.
class_name PictureView extends RefCounted
## World point to picture pixels of WorldViewport; first brings the camera to this frame's
## drawn pose.
func picture_point(point: Vector3) -> Vector2
func is_behind(point: Vector3) -> bool

# Additions to ADR-0002's RenderBridge (an ask of ADR-0002):
#   func setup(..., view: PartyViewSource, knobs: ViewKnobs, ...) -> void
#   func party_view_node() -> Node3D     # PartyView with its Camera3D; not in the tree yet
#   func view_kick() -> ViewKick          # made once; handed to Combat presentation only
#   func picture_view() -> PictureView    # made once
```

### Implementation Guidelines

1. CI grep: `Camera3D` and `get_camera_3d` appear in `src/` only under `src/render/`;
   `Camera3D.new()` only in `render_bridge.gd`.
2. CI grep: `ViewKick` and `PictureView` appear only under `src/render/`,
   `src/presentation/combat/` and `src/app/`; under `src/gameplay/`, `shown_pose` appears only in
   the keeper.
3. Movement calls `set_eyes` once every frame in `w4_bodies`, also with the world stopped (held
   values), so the eye pose is always this frame's.
4. Combat presentation calls `set_kick` before any `picture_point` in its `present`.
5. Yaw differences are wrapped into (-π, π] before easing; Movement keeps yaw in [0, 2π); pitch is
   never wrapped.
6. App's stage 10 builds the render bridge (with the keeper Movement built at stage 9), Figures and
   Effects' owners, each set up without `add_child`, then World structure with their nodes.

### Asks of other records

| Record | Ask | If refused |
|---|---|---|
| ADR-0002 | `RenderBridge.setup` takes `PartyViewSource` and `ViewKnobs`; add `party_view_node()`, `view_kick()`, `picture_view()`; "sets the camera" names this record. Confirm `view_far` against the largest place's haze | The render bridge story carries the additions as written here |
| ADR-0004 | Decision 2's `f4_stage` row: "then Movement's view step (`PartyViewKeeper.step_view`)", last | The return runs in `w4_bodies` instead and lags the borrower by one frame |
| ADR-0005 | Decision 9, stage 10: the render bridge, Figures and Effects' owners built before World structure, without `add_child`; `ViewLending` in Decision 4's capabilities; `FixedPartyView` in Decision 3's fakes | None: the review's ruling already requires the order |
| ADR-0006 | Wiring: `ModeRequests.mode_changed` to `PartyViewKeeper._on_mode_changed` (records) | The keeper polls `ModeRequests.top()` each step, which cannot see a mode under the top |
| ADR-0008 | `WorldStructure.setup`'s `party_view` is the render bridge's `party_view_node()` | None needed |
| ADR-0011 | A chip's place is `PictureView.picture_point`, not the camera read directly | Chips read the camera and lag one frame behind the kick |
| ADR-0012 | Decision 14: App's `ListenerView` adapter reads `PartyViewSource.shown_pose`, which already holds a borrowed view; "the staged camera when system 39 exists" is dropped | None |
| ADR-0014 | "Nearest the eye" is `shown_pose().origin`, handed through App's adapter | Figures reads the eye pose; patches may switch during an entrance |
| ADR-0015 | Store `view_fov` (whole degrees, 50 to 75, default 60), `view_bob` (On), `view_kick` (On); give Movement and Combat presentation a read view of them | A fixed stand-in (60, On, On) until Settings is designed |
| ADR-0010 | Name the facing convention: `WalkerState.facing` 0 looks along -Z, positive turns left | This record's convention binds Movement's story |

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

- "Nothing in play reads the kicked view" is enforced by what each module is handed, and checked
  by a grep.
- A borrower cannot strand the view: the return is the keeper's, tied to Game flow's own
  announcement.
- ADR-0012's listener and ADR-0014's nearest figures get one named pose instead of "Movement's view
  or the staged camera".

### Negative

- Three poses to learn; a reader that picks the wrong one is a bug the grep only partly catches.
- During a return the HUD's aim mark (the picture's middle) is off the view line for up to
  `view_return_time`; the GDD's aim rule holds, the mark does not show it. Asked of the coordinator.
- Formula 6's `kick_units = kick / view_fov x canvas_h` is a straight-line yardstick; the camera
  turns, so the picture moves by `tan`: measured 24.5 px for 3° at fov 60 and 540 lines, where the
  formula gives 27 (0.91 of it). The angle laid on is the GDD's angle; only the yardstick differs.

### Neutral

- Stage 10's order changes (the review's ruling).
- The kick's pitch may pass `pitch_limit` by up to `kick_max`.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| Depth shimmer at near 0.1 m on a real card under Compatibility | Validation 9: z-fighting between a floor and a figure lying on it at 30 m or 100 m | Raise `view_near` toward 0.15 (still under the 0.17 m roof margin), lower `view_far`; if still seen, ask ADR-0002 for a decal offset |
| `current` lost when `WorldDisplay` or `WorldViewport` is hidden or the place changes | Validation 10 on a real driver; a black picture after Loading | The render bridge calls `make_current()` on `place_loaded` |
| Aim feels off by a frame at high turn speeds | Playtest: shots land where the view was, not where it is | None planned: the eye pose of the last drawn frame is what the player saw |

## GDD Requirements Addressed

| TR id | GDD rule | How this record satisfies it |
|---|---|---|
| TR-movement-014 | `party-movement-and-camera.md` rules 19, 20 and Dependencies row "4 Period rendering" ("must draw from 0.1 m"); formulas 7, 8 | One camera, written only by the render bridge (Decisions 1, 6); `view_fov` spans the height through `KEEP_HEIGHT`, measured (Decision 6); bob and dip in the eye pose (Decision 2); one borrower, refusal naming the holder, forced eased return over `view_return_time` (Decisions 3, 4); `view_near` 0.1 m with its checks (Decision 9) |
| TR-feedback-023 | `combat-presentation-and-feedback.md` rule 32 and formula 6 (and rules 34, 36, 38's kicks) | The kick is two angles in `ViewKick`, laid only on the drawn pose; largest, replace-if-larger, `kick_max`, interface clock, `view_kick` Off writes 0; aim and Interaction read the eye pose (Decisions 2, 5) |
| TR-feedback-012 (kick half) | `combat-presentation-and-feedback.md` rule 32 | As TR-feedback-023 (Decision 5); the vibration half stays ADR-0009 Decision 8's |
| (Hero actions rule 14) | `hero-actions.md` rule 14 | A shot starts at `eye_pose().origin` along `forward()`, read at the release in `w1_heroes` (Decisions 2, 8) |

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
| 22 (others read the view line) | Here, `PartyViewSource`; the announcements are ADR-0006's `PartyBodyView` |
| 24 (look the same at any frame rate) | ADR-0004 Decision 1 and ADR-0009; bob, dip and smoothing on the world clock, the return on the stage clock, here |
| Edge Cases, "The view" | Here: `view_bob` Off (Decision 2), `view_fov` changed (Decision 6), corner and roof (Decision 9), second borrower (Decision 3), look while returning (Decision 4), borrowed while falling or riding (Decision 7) |

## Performance Implications

- Camera write: 0.16 µs a frame (measured, transform and `fov`, headless).
- `step_view`, `set_eyes` and the three pose reads: a few float operations; under 5 µs a frame
  together (guessed, not measured).
- `PictureView.picture_point`: one camera catch-up and one `unproject_position` a mark; not
  measured; at most rule 28's chips a frame.
- No allocation a frame: poses are caller-owned and reused.

## Migration Plan

None: no code exists yet. The first story builds `ViewPose`, `PartyViewSource`, `PartyViewKeeper`
with `set_eyes`, `step_view` and the lease, and `FixedPartyView`, with their unit tests. The second
builds the render bridge's `PartyView` node, its camera write, `ViewKick` and `PictureView`, with
the integration tests. The kick's formula is Combat presentation's story.

## Validation Criteria

Unit tests on the project's runner (`tests/unit/movement/`, `tests/unit/render/`), no tree:

1. **Eye pose** (AC-21 Logic part): feet (0, 0, 0), yaw 0, pitch 0, lift 0 gives origin (0, 1.6, 0)
   and `forward()` (0, 0, -1); pitch 30° gives (0, 0.5, -0.866); yaw 90° gives (-1, 0, 0) (AC-23).
2. **Return** (AC-22): a lease sets the pose 5 m away turned 90°; the mode leaves without
   `give_back`; with a `ManualClockSource` stepping the stage clock by 1/60, the share is 0.0 at the
   start, 0.5 at 0.15 s, 1.0 at 0.3 s, and the shown pose equals the eye pose from 0.3 s.
3. **One borrower**: a second `borrow` while one is held returns null and puts the first holder's
   name in `out_holder`; a `borrow` while the level is Running is refused.
4. **Hand wins** (AC-34): during a return, `set_eyes(..., looked = true)` with the yaw changed by
   10° gives a shown yaw equal to the eye yaw that frame, while the origin is still between.
5. **Pause holds**: a Stopped level (stage step 0) for 60 frames leaves the return's share where it
   was.
6. **Shortest turn**: from yaw 350° to 10°, the share 0.5 gives 0°, not 180°.
7. **Kick never reaches play**: with `ViewKick` set to 3°, `eye_pose` and `shown_pose` are unchanged
   (the keeper never sees `ViewKick`; the test pins it), and the CI greps of Implementation
   Guidelines 1 and 6 pass.

Integration tests under `scene_root` (`tests/integration/render/`):

8. The render bridge's `PartyView` added to a `SubViewport` 960 by 540: the camera is the viewport's
   camera; with fov 60 a point 30° above the line projects to y = 0 (AC-21's mark, measured in the
   probe); with `ViewKick` yaw 3°, a point straight ahead moves 24.5 ± 0.5 px, and `eye_pose` is
   unchanged; with `view_fov` changed to 75, the next `present` sets `fov` 75.
9. **On a real machine**: at `view_near` 0.1 m and `view_far` 1000 m under Compatibility, a lying
   figure on a floor and a wall's decal at 30 m and 100 m show no shimmer while the view turns.
10. **On a real machine**: Title, a load, a place change and back: the picture is drawn by the
   party's camera after each (no black frame after Loading's last).
11. **By the owner or the art director**: kicks of 0.6° and 3.0° read as a jolt, not a sway (Combat
   presentation's feel criteria).

## Related

- `docs/architecture/architecture.md` § 6.3 (the tree), § 6.5 (the frame order), § 13.4 (owners).
- ADR-0002 (render bridge), ADR-0004 (phases, clocks), ADR-0005 (Boot, capabilities), ADR-0006
  (signals), ADR-0008 (`PlaceRoot`), ADR-0009 (look), ADR-0010 (body, rays), ADR-0011 (chips),
  ADR-0012 (listener), ADR-0014 (Figures), ADR-0015 (options, being written).
- `design/gdd/party-movement-and-camera.md` rules 1, 3, 9, 19 to 22; `combat-presentation-and-feedback.md`
  rule 32, formula 6; `hero-actions.md` rule 14; `game-flow.md` rules 5, 11b.

## Review record

Written 2026-12-13; not yet reviewed.
