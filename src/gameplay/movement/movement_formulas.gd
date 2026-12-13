## Movement's rules as pure static functions over plain values and sealed records (ADR-0018
## Decision 1, Guideline 1): no module, no `ClockView`, no `Log`, no engine call, nothing kept.
## Implements `design/gdd/party-movement-and-camera.md` rule 3 and formulas 1 and 2 (looking),
## rules 4, 6 and 7 and formulas 3 and 4 (walking), rule 15 and formula 6 (pushes), formula 7
## (footfalls).
##
## Conventions: yaw is radians in [0, 2 pi), 0 looks along -Z, positive turns left (ADR-0017
## Decision 2); pitch is radians, positive looks up. Input's `look` and `move` are screen-shaped
## (ADR-0009): x positive is right, y positive is down, so `move` forwards is y negative.
##
## Example:
## [codeblock]
## var facing: Vector2 = MovementFormulas.look_step(yaw, pitch, look, interface_dt, max_world_step,
## 		knobs, view_knobs.pitch_limit_deg)
## [/codeblock]
class_name MovementFormulas
extends RefCounted


# ---- looking (rule 3; formulas 1 and 2) -------------------------------------------------------

## This frame's look in degrees: x the turn to the right, y the tilt up. A stick's rate times the
## turn speed times the interface step, held to 0..`max_world_step` (formula 1), plus a mouse's
## distance times `mouse_degrees` (formula 2). Nothing smoothed, nothing carried.
static func look_change_deg(look: LookValue, interface_dt: float, max_world_step: float,
		knobs: MovementKnobs) -> Vector2:
	var look_dt: float = clampf(interface_dt, 0.0, max_world_step)
	var right: float = look.rate.x * knobs.turn_speed_yaw * look_dt + look.distance.x * knobs.mouse_degrees
	var up: float = -look.rate.y * knobs.turn_speed_pitch * look_dt - look.distance.y * knobs.mouse_degrees
	return Vector2(right, up)


## The facing after this frame's look: x the yaw, wrapped into [0, 2 pi); y the pitch, held to
## plus or minus `pitch_limit_deg`. `looked` (ADR-0017 Decision 4) is the result differing from the
## facing passed in.
static func look_step(yaw: float, pitch: float, look: LookValue, interface_dt: float,
		max_world_step: float, knobs: MovementKnobs, pitch_limit_deg: float) -> Vector2:
	var change: Vector2 = look_change_deg(look, interface_dt, max_world_step, knobs)
	var limit: float = deg_to_rad(pitch_limit_deg)
	return Vector2(wrap_yaw(yaw - deg_to_rad(change.x)), clampf(pitch + deg_to_rad(change.y), -limit, limit))


## `yaw` wrapped into [0, 2 pi); a value that rounds to 2 pi is 0.
static func wrap_yaw(yaw: float) -> float:
	var wrapped: float = fposmod(yaw, TAU)
	return 0.0 if wrapped >= TAU else wrapped


# ---- walking (rules 4, 6, 7; formulas 3 and 4) ------------------------------------------------

## Formula 3's `ground_factor`: 1 on plain ground; the lowest of `wade_factor` (shallow water) and
## `shove_factor` (pressing through a creature) that applies. They never multiply (AC-31).
static func ground_factor(wading: bool, shoving: bool, knobs: MovementKnobs) -> float:
	var factor: float = 1.0
	if wading:
		factor = minf(factor, knobs.wade_factor)
	if shoving:
		factor = minf(factor, knobs.shove_factor)
	return factor


## Formula 3: how fast the party means to walk, m/s. `walk_speed` is `party_walk_speed`'s final
## value; `move` is Input's `move` (its length held to 1); `careful` is `walk_slowly` held. The
## product of the factors is never below `speed_floor`, and the stick's length scales the result,
## floor and all (ruling R87).
static func target_speed(walk_speed: float, move: Vector2, careful: bool, ground: float,
		knobs: MovementKnobs) -> float:
	var move_length: float = minf(move.length(), 1.0)
	if move_length <= 0.0:
		return 0.0
	var forward_part: float = -move.y / move.length()
	var direction_factor: float = 1.0 - (1.0 - knobs.back_factor) * maxf(0.0, -forward_part)
	var careful_part: float = knobs.careful_factor if careful else 1.0
	return maxf(walk_speed * direction_factor * careful_part * ground, knobs.speed_floor) * move_length


## Formula 3's speed along the direction of `move` turned by `yaw`, flat (rule 4: the tilt never
## enters, so there is no upward part). Forwards at yaw 0 is -Z; right is +X.
static func target_velocity(walk_speed: float, move: Vector2, yaw: float, careful: bool,
		ground: float, knobs: MovementKnobs) -> Vector3:
	var speed: float = target_speed(walk_speed, move, careful, ground, knobs)
	if speed <= 0.0:
		return Vector3.ZERO
	var flat: Vector3 = Vector3(move.x, 0.0, move.y).normalized()
	return flat.rotated(Vector3.UP, yaw) * speed


## Formulas 3 and 4 are measured along the ground underfoot (the Formulas preamble: a slope neither
## speeds nor slows the party). `CylinderWalker` keeps a piece's flat length up a walkable slope, so
## the flat walk it is handed is `velocity` shortened until its motion along the plane of
## `ground_normal` is `velocity`'s length. Level ground, a normal with no upward part, or no
## velocity changes nothing.
static func along_ground(velocity: Vector3, ground_normal: Vector3) -> Vector3:
	var flat: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var speed: float = flat.length()
	if speed <= 0.0 or ground_normal.y <= 0.0:
		return flat
	var rise: float = -(ground_normal.x * flat.x + ground_normal.z * flat.z) / ground_normal.y
	return flat * (speed / sqrt(speed * speed + rise * rise))


## Formula 4: `velocity` moved toward `target` by at most `rate x dt`, never past it. The rate is
## `walk_speed / accel_time` while `moving` (move's length above 0), else `walk_speed / stop_time`,
## times `air_control` when `in_air`. A step of 0 or less changes nothing.
static func ease_velocity(velocity: Vector3, target: Vector3, moving: bool, in_air: bool,
		walk_speed: float, dt: float, knobs: MovementKnobs) -> Vector3:
	if dt <= 0.0:
		return velocity
	var rate: float = walk_speed / (knobs.accel_time if moving else knobs.stop_time)
	if in_air:
		rate *= knobs.body.air_control
	var change: Vector3 = target - velocity
	var most: float = rate * dt
	if change.length() <= most:
		return target
	return velocity + change.normalized() * most


# ---- pushes (rule 15; formula 6) --------------------------------------------------------------

## A push whose remainder falls under this share of its start is spent (a numerical floor, so a
## fade summed in steps ends at exactly 0; fixed in code).
const PUSH_SPENT_SHARE: float = 0.000001


## Offers a push for the next step: `direction` flattened (an upward part never lifts the feet)
## and made unit, `speed` held to `speed_max`. Of the pushes offered before a step the faster is
## kept, and of two equal the later (ruling R52). False, and nothing kept, when the flat
## direction has no length or the speed is not above 0.
static func push_offer(push: PartyPush, direction: Vector3, speed: float, speed_max: float) -> bool:
	var flat: Vector3 = Vector3(direction.x, 0.0, direction.z)
	if flat.is_zero_approx() or speed <= 0.0:
		return false
	var held: float = minf(speed, speed_max)
	if push.has_pending and held < push.pending_speed:
		return true
	push.has_pending = true
	push.pending_direction = flat.normalized()
	push.pending_speed = held
	return true


## One step of the push: the offered push replaces what is left when at least as fast (rule 15),
## then the push fades by `start / decay_time` a second (formula 6). Returns the motion over the
## step, m, the exact integral of the linear fade, so the same at any step length (rule 24).
static func push_step(push: PartyPush, dt: float, decay_time: float) -> Vector3:
	if push.has_pending:
		if push.pending_speed >= push.left:
			push.direction = push.pending_direction
			push.start = push.pending_speed
			push.left = push.pending_speed
		push.has_pending = false
	if push.left <= 0.0 or dt <= 0.0:
		return Vector3.ZERO
	var rate: float = push.start / decay_time
	var time_left: float = push.left / rate
	var moved: float
	if dt >= time_left:
		moved = push.left * time_left * 0.5
		push.left = 0.0
	else:
		moved = push.left * dt - rate * dt * dt * 0.5
		push.left -= rate * dt
		if push.left <= push.start * PUSH_SPENT_SHARE:
			push.left = 0.0
	return push.direction * moved


# ---- footfalls (formula 7) ----------------------------------------------------------------------

## Formula 7's footfalls over `ground_distance` m of ground walked from `step_phase` (0 to 1): one
## each time the phase wraps past 1, so one each `step_length` m. 0 when nothing was walked.
static func footfalls_due(step_phase: float, ground_distance: float, step_length: float) -> int:
	if ground_distance <= 0.0 or step_length <= 0.0:
		return 0
	return floori(step_phase + ground_distance / step_length)


## Formula 7's `step_phase_next = (step_phase + ground_distance / step_length) mod 1`, where
## `ground_distance` is `ground_speed x world_step`. Unchanged when nothing was walked.
static func step_phase_next(step_phase: float, ground_distance: float, step_length: float) -> float:
	if ground_distance <= 0.0 or step_length <= 0.0:
		return step_phase
	return fposmod(step_phase + ground_distance / step_length, 1.0)
