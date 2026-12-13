## Safe ground (GDD `design/gdd/party-movement-and-camera.md` rule 17; TR-movement-012; party
## movement story 011): one remembered point with a facing, and the count of how long the body has
## been On ground without a break. Part of Movement's one state store (ADR-0018 Decision 1),
## changed only by `Movement`. Pure arithmetic: no query, no engine call.
##
## Each step that ends On ground (`stand`) adds its length to the count and keeps the feet and
## facing in a ring; while the count is at least `safe_ground_time`, safe ground is the point the
## feet were `safe_ground_time` earlier, with the facing they had then. Between two kept points the
## point is interpolated when the two lie on one walkable stretch (no riser between them), else the
## nearer kept point is taken, so safe ground is always ground the body stood on. A break (any
## other state, a `cannot_stand` kind: `break_stretch`) sets the count to 0 and leaves safe ground
## where it was; a placing (`place`) sets the count to 0 and safe ground to the placed point.
##
## No allocation after `_init`: the ring is a `PackedVector3Array` of feet, a `PackedFloat32Array`
## of facings and a `PackedFloat64Array` of times, sized from `safe_ground_time` and
## `SHORTEST_STEP`. Kept points are at least `SHORTEST_STEP` apart: a step shorter than that
## overwrites the newest point, so the ring never overflows at any step rate.
##
## Example:
## [codeblock]
## var safe: SafeGround = SafeGround.new(knobs.safe_ground_time, knobs.body.max_slope_deg)
## safe.place(feet, facing)
## safe.stand(body.feet, body.facing, world_step)   # each step ending On ground
## safe.break_stretch()                               # each step ending anywhere else
## [/codeblock]
class_name SafeGround
extends RefCounted

## The shortest step the ring is sized for, s: ADR-0010 P1's shortest measured step (1/240 s).
## Steps shorter than this are merged into the newest kept point. A numerical floor of the ring's
## size, fixed in code (not a gameplay value).
const SHORTEST_STEP: float = 1.0 / 240.0
## Summed step lengths reach `safe_ground_time` within this, s (sixty steps of 1/60 s sum to just
## under 1.0 in floats). A numerical floor, fixed in code as Movement's `SHOVE_TIME_SLACK` is.
const TIME_SLACK: float = 0.000001
## Two kept points whose heights differ by no more than a walkable slope explains plus this, m,
## are on one stretch and interpolated (the walker's own "not a rise", `GROUND_BELOW_STEP`).
const LEVEL_SLACK: float = 0.01

var _time: float = 0.0
var _walkable_tan: float = 0.0
var _capacity: int = 0
var _feet: PackedVector3Array = PackedVector3Array()
var _facings: PackedFloat32Array = PackedFloat32Array()
var _stamps: PackedFloat64Array = PackedFloat64Array()
# The ring: the oldest kept point's slot and how many are kept.
var _first: int = 0
var _kept: int = 0
# The count at which the newest slot was first written (points within `SHORTEST_STEP` of it
# overwrite it).
var _newest_opened: float = 0.0
var _count: float = 0.0
var _safe_feet: Vector3 = Vector3.ZERO
var _safe_facing: float = 0.0


## `safe_ground_time` from Movement's knobs (s, above 0, checked at Boot); `max_slope_deg` the
## party's walkable slope, which tells one stretch from a riser between two kept points.
func _init(safe_ground_time: float, max_slope_deg: float) -> void:
	_time = safe_ground_time
	_walkable_tan = tan(deg_to_rad(max_slope_deg))
	_capacity = ceili(safe_ground_time / SHORTEST_STEP) + 3
	_feet.resize(_capacity)
	_facings.resize(_capacity)
	_stamps.resize(_capacity)


## Rule 18: safe ground is `feet` with `facing` (wrapped into [0, 2 pi)) at once; the count is 0
## and the point is the first of a new stretch.
func place(feet: Vector3, facing: float) -> void:
	_safe_feet = feet
	_safe_facing = MovementFormulas.wrap_yaw(facing)
	break_stretch()
	_keep(feet, _safe_facing)


## A step that ended anywhere but On ground, or On a `cannot_stand` kind: the count is 0 and the
## ring is emptied; safe ground does not change.
func break_stretch() -> void:
	_count = 0.0
	_first = 0
	_kept = 0


## A step of `dt` that ended On ground with the feet at `feet` facing `facing`. The first step of a
## stretch is kept at count 0; each later one adds `dt`. Safe ground follows once the count is at
## least `safe_ground_time`.
func stand(feet: Vector3, facing: float, dt: float) -> void:
	if _kept > 0:
		_count += dt
	else:
		_count = 0.0
	_keep(feet, MovementFormulas.wrap_yaw(facing))
	if _count >= _time - TIME_SLACK:
		_settle(maxf(_count - _time, 0.0))


## Safe ground's point.
func feet() -> Vector3:
	return _safe_feet


## Safe ground's facing, radians in [0, 2 pi).
func facing() -> float:
	return _safe_facing


## How long the body has been On ground without a break, s.
func count() -> float:
	return _count


## The ring's size, fixed at `_init`. Tests only.
func capacity() -> int:
	return _capacity


## The points kept now. Tests only.
func kept() -> int:
	return _kept


# Keeps a point at the current count: a new slot when the newest was opened at least
# `SHORTEST_STEP` ago (the oldest dropped when the ring is full), else over the newest.
func _keep(feet: Vector3, facing: float) -> void:
	var slot: int
	if _kept > 0 and _count - _newest_opened < SHORTEST_STEP - TIME_SLACK:
		slot = _slot(_kept - 1)
	else:
		if _kept == _capacity:
			_first = (_first + 1) % _capacity
			_kept -= 1
		_kept += 1
		slot = _slot(_kept - 1)
		_newest_opened = _count
	_feet[slot] = feet
	_facings[slot] = facing
	_stamps[slot] = _count


# Safe ground at `target` (a count): the points older than the last one at or before it are
# dropped; between that one and the next the point is interpolated on one stretch, else the nearer
# is taken (the older on a tie).
func _settle(target: float) -> void:
	while _kept >= 2 and _stamps[_slot(1)] <= target + TIME_SLACK:
		_first = (_first + 1) % _capacity
		_kept -= 1
	var a: int = _slot(0)
	if _kept == 1 or _stamps[a] >= target - TIME_SLACK:
		_set_safe(_feet[a], _facings[a])
		return
	var b: int = _slot(1)
	var share: float = (target - _stamps[a]) / (_stamps[b] - _stamps[a])
	var from: Vector3 = _feet[a]
	var to: Vector3 = _feet[b]
	var flat: float = Vector2(to.x - from.x, to.z - from.z).length()
	if absf(to.y - from.y) <= flat * _walkable_tan + LEVEL_SLACK:
		var turn: float = ViewFormulas.wrap_turn(_facings[b] - _facings[a])
		_set_safe(from.lerp(to, share), _facings[a] + turn * share)
	elif share > 0.5:
		_set_safe(to, _facings[b])
	else:
		_set_safe(from, _facings[a])


func _set_safe(feet: Vector3, facing: float) -> void:
	_safe_feet = feet
	_safe_facing = MovementFormulas.wrap_yaw(facing)


func _slot(index: int) -> int:
	return (_first + index) % _capacity
