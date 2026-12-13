## Movement's view (ADR-0017 Decisions 1 to 4, 7, 8; GDD `design/gdd/party-movement-and-camera.md`
## rules 19 to 21; party movement stories 012 and 013). Built by Movement in `_init`; pure: no node,
## no engine call, no signal. Holds the eye pose Movement hands it each frame in `w4_bodies`
## (`set_eyes`: feet + `eye_height` + lift; yaw the facing, in [0, 2 pi); pitch the tilt; no roll),
## lends the view to one staged-mode owner at a time, and eases it back on the stage clock. Keeps
## the return fade (story 013b, ADR-0017 Revision 2026-12-14): `returned()` starts it at 1.0, it
## falls linearly on the stage clock in `step_view` and is cleared to 0.0 at its end; apart from the
## view states above (a fade runs in any of them).
## Not thread-safe: main thread only.
##
## States and transitions (the only ones):
## | From | To | On |
## |---|---|---|
## | AT_EYES | LENT | a borrow granted (level Staged, no lease held after settling) |
## | RETURNING | LENT | a borrow granted; it starts from the shown pose, the return is dropped |
## | LENT | RETURNING | `give_back`; the lease's mode left or closed (`_on_mode_changed`, settled by `borrow` or `step_view`); `step_view` finding the level Running |
## | RETURNING | AT_EYES | the return's share reaches 1 on the stage clock; `placed()`; `returned()` |
## | any | AT_EYES | `reset()` (no lease) |
##
## Example:
## [codeblock]
## var keeper: PartyViewKeeper = PartyViewKeeper.new(view_knobs, clocks, logger)
## keeper.set_eyes(feet, facing, tilt, lift, looked)   # w4_bodies
## keeper.step_view(clocks)                            # last in f4_stage
## [/codeblock]
class_name PartyViewKeeper
extends PartyViewSource

const _TAG: StringName = &"view"
## A return within this of `view_return_time` is done (a numerical floor for summed stage steps,
## seconds; fixed in code as Movement's `LOST_SPEED_MIN` is).
const RETURN_DONE_SLACK: float = 0.000001
## A return fade within this of its length is done (the same floor, seconds).
const FADE_DONE_SLACK: float = 0.000001

enum _State { AT_EYES, LENT, RETURNING }

var _knobs: ViewKnobs
var _clocks: ClockView
var _logger: Log
var _options: ViewOptions = null
var _fov_faulted: bool = false
var _state: _State = _State.AT_EYES
var _eye: ViewPose = ViewPose.new()
# LENT: the borrower's pose.
var _lent: ViewPose = ViewPose.new()
# RETURNING: where the return started, and the eased pose the last step_view made.
var _from: ViewPose = ViewPose.new()
var _shown: ViewPose = ViewPose.new()
var _return_time: float = 0.0
var _return_frame: int = -1
# RETURNING: a look arrived, so the shown yaw and pitch are the eye pose's (AC-34).
var _facing_dropped: bool = false
var _lease: ViewLease = null
var _holder: StringName = &""
# Modes recorded as left or closed since the last settling (ruling 31).
var _ended_modes: Array[StringName] = []
var _lending: PartyViewLending
# The return fade (story 013b): running, its length, its time on the stage clock, its frame.
var _fading: bool = false
var _fade_length: float = 0.0
var _fade_time: float = 0.0
var _fade_frame: int = -1


## `knobs` the sealed view knobs; `clocks` this frame's `ClockView`, read by `borrow` to settle
## (ruling 31); `logger` for refusals and faults.
func _init(knobs: ViewKnobs, clocks: ClockView, logger: Log) -> void:
	_knobs = knobs
	_clocks = clocks
	_logger = logger
	_lending = PartyViewLending.new(_borrow)


## Stores the options for the next step (ruling 24); records only.
func set_options(options: ViewOptions) -> void:
	_options = options


## Movement's adapter for the capability, made once.
func lending() -> ViewLending:
	return _lending


## Movement, in `w4_bodies`, after the body and the look, every frame (the world held too): this
## frame's eye pose. `lift` is the smoothing gap + bob - dip (`EyeLift`); `looked` is true when
## this frame's `look()` turn or tilt is non-zero after ADR-0009's shaping. During a return a look
## drops the facing's return at once (ADR-0017 D4, AC-34).
func set_eyes(feet: Vector3, yaw: float, pitch: float, lift: float, looked: bool) -> void:
	_eye.origin = feet + Vector3.UP * (_knobs.eye_height + lift)
	_eye.yaw = MovementFormulas.wrap_yaw(yaw)
	_eye.pitch = pitch
	if looked and _state == _State.RETURNING:
		_facing_dropped = true


## Movement, when the party is placed (rule 18): a return ends at once, At the eyes. Starts no
## fade (ADR-0017 Revision 2026-12-14).
func placed() -> void:
	if _state == _State.RETURNING:
		_state = _State.AT_EYES


## Movement, when the party is returned to safe ground (rule 17): a view return easing back ends
## at once, as `placed()` does, and the return fade starts at 1.0 in this frame
## (`return_fade_amount`), to fall to 0.0 over `fade_time` s (Movement's `return_fade` knob) on the
## stage clock. A second return while a fade runs starts it again.
func returned(fade_time: float) -> void:
	placed()
	_fading = true
	_fade_length = fade_time
	_fade_time = 0.0
	_fade_frame = _clocks.frame_index()


## Movement's second step, last in `f4_stage`: settles, advances the return and the return fade on
## the stage clock (neither in the frame it started), and computes the shown pose. Emits and defers
## nothing.
func step_view(clocks: ClockView) -> void:
	_settle(clocks.level_in_force(), clocks.frame_index())
	_step_fade(clocks)
	if _state != _State.RETURNING:
		return
	if clocks.frame_index() != _return_frame:
		_return_time += clocks.stage_step()
	if _return_time >= _knobs.view_return_time - RETURN_DONE_SLACK:
		_state = _State.AT_EYES
		return
	var w: float = ViewFormulas.return_share(_return_time, _knobs.view_return_time)
	_shown.origin = _from.origin.lerp(_eye.origin, w)
	_shown.yaw = MovementFormulas.wrap_yaw(_from.yaw + ViewFormulas.wrap_turn(_eye.yaw - _from.yaw) * w)
	_shown.pitch = lerpf(_from.pitch, _eye.pitch, w)


## Recording handler for `ModeRequests.mode_changed`; App connects it at stage 11. Records each
## mode that left (`mode_left`) or was closed from outside (`closed`); a pause (`ENTERED`, the
## lease's mode in neither field) ends nothing. The ending is settled by `borrow` or `step_view`.
func _on_mode_changed(change: ModeChange) -> void:
	if change.mode_left != &"":
		_ended_modes.append(change.mode_left)
	_ended_modes.append_array(change.closed)


## New game, load, "Try again": At the eyes, no lease (ADR-0005 Decision 5).
func reset() -> void:
	_lease = null
	_holder = &""
	_ended_modes.clear()
	_facing_dropped = false
	_state = _State.AT_EYES
	_fading = false
	_fade_time = 0.0


## Writes the eye pose into `out`: never borrowed, never kicked. Allocates nothing.
func eye_pose(out: ViewPose) -> void:
	out.copy_from(_eye)


## Writes the shown pose into `out`: the eyes, the borrower's pose, or the way back.
func shown_pose(out: ViewPose) -> void:
	match _state:
		_State.AT_EYES:
			out.copy_from(_eye)
		_State.LENT:
			out.copy_from(_lent)
		_State.RETURNING:
			out.copy_from(_shown)
			if _facing_dropped:
				out.yaw = _eye.yaw
				out.pitch = _eye.pitch


## True when the shown pose is the eye pose (At the eyes, no lease, no return).
func at_eyes() -> bool:
	return _state == _State.AT_EYES


## The handed `view_fov`, degrees; -1.0 before any options, with one fault on the first call only.
func fov_deg() -> float:
	if _options == null:
		if not _fov_faulted:
			_fov_faulted = true
			_logger.fault(_TAG, "fov_deg read before any options were handed")
		return -1.0
	return float(_options.view_fov)


## AC-19: 1.0 in the frame of a return to safe ground, then `1 - t / return_fade` with `t` the
## stage time since that frame, 0.0 from `return_fade` on, after a placing only, or with no return.
func return_fade_amount() -> float:
	if not _fading:
		return 0.0
	if _fade_time <= 0.0:
		return 1.0
	return clampf(1.0 - _fade_time / _fade_length, 0.0, 1.0)


# ADR-0017 D3: settles, then judges. A lease starts at the shown pose.
func _borrow(mode_id: StringName, borrower: StringName, out_holder: Array[StringName]) -> ViewLease:
	out_holder.clear()
	var level: ClockView.Level = _clocks.level_in_force()
	_settle(level, _clocks.frame_index())
	if _lease != null:
		out_holder.append(_holder)
		_logger.warn(_TAG, "view borrow by %s for %s refused: held by %s" % [borrower, mode_id, _holder])
		return null
	if level != ClockView.Level.STAGED:
		out_holder.append(&"")
		_logger.warn(_TAG, "view borrow by %s for %s refused: the level is not Staged" % [borrower, mode_id])
		return null
	shown_pose(_lent)
	_lease = ViewLease.new(mode_id, _lease_set_pose, _lease_give_back, _lease_held)
	_holder = borrower
	_facing_dropped = false
	_state = _State.LENT
	return _lease


# Ends a lease whose mode was recorded as left or closed, or any lease with the level Running
# (Decision 3's net); clears the record.
func _settle(level: ClockView.Level, frame: int) -> void:
	if _lease != null and (_ended_modes.has(_lease.mode_id()) or level == ClockView.Level.RUNNING):
		_end_lease(frame)
	_ended_modes.clear()


# The fade's time on the stage clock, none in the frame of the return; cleared at its length (at
# a length of 0, in the first frame after the return, held or not).
func _step_fade(clocks: ClockView) -> void:
	if not _fading or clocks.frame_index() == _fade_frame:
		return
	_fade_time += clocks.stage_step()
	if _fade_time >= _fade_length - FADE_DONE_SLACK:
		_fading = false
		_fade_time = 0.0


func _end_lease(frame: int) -> void:
	_lease = null
	_holder = &""
	_from.copy_from(_lent)
	_shown.copy_from(_lent)
	_return_time = 0.0
	_return_frame = frame
	_facing_dropped = false
	_state = _State.RETURNING


func _lease_set_pose(lease: ViewLease, origin: Vector3, yaw: float, pitch: float) -> void:
	if lease != _lease:
		_logger.fault(_TAG, "set_pose on an ended view lease for %s ignored" % lease.mode_id())
		return
	_lent.origin = origin
	_lent.yaw = MovementFormulas.wrap_yaw(yaw)
	_lent.pitch = pitch


func _lease_give_back(lease: ViewLease) -> void:
	if lease == _lease:
		_end_lease(_clocks.frame_index())


func _lease_held(lease: ViewLease) -> bool:
	return lease == _lease
