## The eye's lift above `eye_height` (GDD `design/gdd/party-movement-and-camera.md` rules 9 and 19;
## formulas 7 and 8; ADR-0017 Decision 2; party movement story 012): the step-smoothing gap plus
## the bob less the landing dip, kept on the world clock, which Movement hands to
## `PartyViewKeeper.set_eyes` as `lift`. Movement owns one and steps it in `w4_bodies` after its
## move: first what happened along the move (`note_rise`, `note_landing`), then `advance`.
## `view_bob` off makes the bob 0 and ends a dip at once; the smoothing stays. A step of 0 (the
## world held) keeps bob, dip and gap where they are. Pure: no node, no engine call, no signal.
##
## Example:
## [codeblock]
## lift.note_rise(0.4)
## var up: float = lift.advance(world_step, step_phase, ground_speed, walk_speed_base, view_bob)
## keeper.set_eyes(feet, facing, tilt, up, looked)
## [/codeblock]
class_name EyeLift
extends RefCounted

var _view: ViewKnobs
var _step_height: float
var _fall_speed_max: float
# The smoothing gap as it was set, and the world time since (rule 9).
var _gap_start: float = 0.0
var _gap_elapsed: float = 0.0
# The dip's depth (formula 8) and the world time since its landing; depth 0 when none.
var _dip_depth: float = 0.0
var _dip_elapsed: float = 0.0
# What happened along this move, folded in by the next `advance`.
var _rise: float = 0.0
var _risen: bool = false
var _landing_speed: float = 0.0
var _landed: bool = false
var _bob: float = 0.0
var _lift: float = 0.0


## `view` gives the smoothing, bob and dip knobs; `body` the party's `step_height` and
## `fall_speed_max` (formula 8).
func _init(view: ViewKnobs, body: BodyKnobs) -> void:
	_view = view
	_step_height = body.step_height
	_fall_speed_max = body.fall_speed_max


## The body rose (positive) or dropped (negative) by `rise` as a step this move (rule 9). Several
## in one move add up.
func note_rise(rise: float) -> void:
	_rise += rise
	_risen = true


## The body landed this move at `speed`, m/s (formula 8; `PartyBodyView.landed`'s speed).
func note_landing(speed: float) -> void:
	_landing_speed = speed
	_landed = true


## Advances the gap and the dip by `world_step`, then folds in this move's rise and landing (a
## gap left adds to the new one; a new landing starts a fresh dip), and returns the lift.
## `step_phase` and `ground_speed` are formula 7's; `walk_speed_base` the walk stat's base.
func advance(world_step: float, step_phase: float, ground_speed: float, walk_speed_base: float,
		view_bob: bool) -> float:
	if world_step > 0.0:
		_gap_elapsed += world_step
		_dip_elapsed += world_step
		_bob = ViewFormulas.bob(step_phase, ground_speed, walk_speed_base, _view.bob_height)
	if _risen:
		var left: float = ViewFormulas.gap_at(_gap_start, _gap_elapsed, _view.step_smooth_time)
		_gap_start = ViewFormulas.gap_after_step(left, _rise, _step_height)
		_gap_elapsed = 0.0
	if _landed and view_bob:
		_dip_depth = ViewFormulas.land_dip(_landing_speed, _view.dip_start_speed, _fall_speed_max,
				_view.land_dip_max)
		_dip_elapsed = 0.0
	_rise = 0.0
	_risen = false
	_landed = false
	if not view_bob:
		_dip_depth = 0.0
		_bob = 0.0
	var gap: float = ViewFormulas.gap_at(_gap_start, _gap_elapsed, _view.step_smooth_time)
	var dip: float = ViewFormulas.dip_at(_dip_depth, _dip_elapsed, _view.land_dip_time)
	_lift = gap + _bob - dip
	return _lift


## The lift the last `advance` gave, m.
func lift() -> float:
	return _lift


## New game, load, "Try again", a placing: no gap, no dip, level.
func reset() -> void:
	_gap_start = 0.0
	_gap_elapsed = 0.0
	_dip_depth = 0.0
	_dip_elapsed = 0.0
	_rise = 0.0
	_risen = false
	_landed = false
	_bob = 0.0
	_lift = 0.0
