## A road laid on the ground (place pipeline story 025, lead rulings 1 and 5): a `PlaceTerrainShape`
## of kind `road`, a flattened strip `width` wide along its line, applied by `PlaceHeightField` after
## every other shape.
##
## **Along** the strip, its centre follows the ground under its line (the field with every other
## shape and the roads before it), sampled every `road_step` (spread evenly over the line's length)
## and smoothed by a moving mean across `road_smooth_length` (the window shortened at the ends).
## It is never regraded: a stretch steeper than `road_grade_max` is a bake problem
## (`grade_problems`) naming the road and the stretch's start and end along it.
##
## **Across** the strip, the ground is flat but for the cross-fall: `road_cross_fall` (rise over
## run), falling to the side `road_fall_side` names (1 the line's right-hand side walking from its
## first point to its last, +y up; -1 the left). The offset across is measured to the nearest
## segment's own straight line, so the fall runs on round the strip's rounded ends.
##
## **Beyond** the strip (its distance from the line over half the width), a shoulder of the road's
## `shoulder` metres blends from the strip's edge height back into the ground with a smoothstep, so
## the ground beside the strip meets it with no step. Past the shoulder the road adds nothing.
##
## **The sun** (period-rendering story 016, ruling 2): each straight segment whose plan direction
## lies within `sun_road_clear` of the sun's ground direction, either way along it, is a warning
## (`sun_warnings`) naming the road and the segment's index.
##
## Example:
## ```
## var road := PlaceTerrainRoad.new(shape, knobs)
## var raw := PackedFloat64Array()
## for at: Vector2 in road.sample_points():
##     raw.append(ground_height(at.x, at.y))
## road.set_ground(raw)
## var y := road.height(x, z, ground_height(x, z))
## ```
class_name PlaceTerrainRoad
extends RefCounted

## The ground kinds a road may name (lead ruling 3): rows of `world_ground_kinds.json`.
const ROAD_KINDS: Array[StringName] = PlaceTerrainShape.ROAD_KINDS
## The start of each line this class adds.
const HEAD: String = "road '%s':"

## The road's line and settings.
var shape: PlaceTerrainShape = null

var _half: float = 0.0
var _shoulder: float = 0.0
var _reach: float = 0.0
# The cross-fall's rise per metre toward the right-hand side: negative falls to the right.
var _tilt: float = 0.0
var _smooth_length: float = 0.0
var _grade_max: float = 0.0
var _clear: float = 0.0
# The profile's spacing along the line, and its height at each sample.
var _spacing: float = 0.0
var _count: int = 0
var _profile: PackedFloat64Array = PackedFloat64Array()


## Makes the road of `road_shape` (a shape of kind `road`) with the terrain `knobs`. Its profile is
## level at 0 until `set_ground` hands it the ground under its line.
func _init(road_shape: PlaceTerrainShape, knobs: PlaceTerrainKnobs) -> void:
	shape = road_shape
	_half = road_shape.width * 0.5
	_shoulder = road_shape.shoulder
	_reach = _half + _shoulder
	_tilt = -knobs.road_fall_side * knobs.road_cross_fall
	_smooth_length = knobs.road_smooth_length
	_grade_max = knobs.road_grade_max
	_clear = knobs.sun_road_clear
	_count = int(ceil(road_shape.length() / knobs.road_step)) + 1
	_spacing = road_shape.length() / float(_count - 1)
	_profile.resize(_count)


## Returns the points in plan, evenly spaced from the line's first point to its last, where the
## ground under the line is read for the profile.
func sample_points() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in _count:
		out.append(shape.point_along(i * _spacing))
	return out


## Sets the profile from `ground`, the ground's height at each of `sample_points()`: each sample
## becomes the mean of the samples within half `road_smooth_length` of it along the line.
func set_ground(ground: PackedFloat64Array) -> void:
	var sums: PackedFloat64Array = PackedFloat64Array()
	sums.resize(_count + 1)
	sums[0] = 0.0
	for i: int in _count:
		sums[i + 1] = sums[i] + ground[i]
	var window: int = int(roundf(_smooth_length * 0.5 / _spacing))
	for i: int in _count:
		var lo: int = maxi(i - window, 0)
		var hi: int = mini(i + window, _count - 1)
		_profile[i] = (sums[hi + 1] - sums[lo]) / float(hi - lo + 1)


## Returns the strip's centre height `along` metres along the line, metres.
func profile_at(along: float) -> float:
	var at: float = clampf(along / _spacing, 0.0, float(_count - 1))
	var i: int = mini(int(at), _count - 2)
	return lerpf(_profile[i], _profile[i + 1], at - i)


## Returns half the strip's width, metres.
func half_width() -> float:
	return _half


## Returns how far from its line the road reaches, the shoulder included, metres.
func reach() -> float:
	return _reach


## Returns true when (`x`, `z`) lies inside the strip: nearer the line than half its width.
func inside(x: float, z: float) -> bool:
	if x < shape.min_x or x > shape.max_x or z < shape.min_z or z > shape.max_z:
		return false
	return shape.line_frame(x, z)[2] < _half


## Returns the ground's height at (`x`, `z`) with the road laid on `under`, the height there
## without it, metres: the strip, the shoulder's blend, or `under` past the shoulder.
func height(x: float, z: float, under: float) -> float:
	if x < shape.min_x or x > shape.max_x or z < shape.min_z or z > shape.max_z:
		return under
	var frame: PackedFloat64Array = shape.line_frame(x, z)
	var d: float = frame[2]
	if d >= _reach:
		return under
	var strip: float = profile_at(frame[1]) + _tilt * clampf(frame[0], -_half, _half)
	if d <= _half:
		return strip
	var t: float = clampf((d - _half) / _shoulder, 0.0, 1.0)
	return lerpf(strip, under, t * t * (3.0 - 2.0 * t))


## Returns the steepest grade along the strip's centre, degrees.
func steepest() -> float:
	var most: float = 0.0
	for i: int in _count - 1:
		most = maxf(most, _grade(i))
	return most


## Returns one line for each stretch of the strip's centre steeper than `road_grade_max`, naming
## the road and where the stretch starts and ends along it, with its steepest grade.
func grade_problems() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var start: int = -1
	var most: float = 0.0
	for i: int in _count:
		var steep: bool = i < _count - 1 and _grade(i) > _grade_max
		if steep:
			if start < 0:
				start = i
				most = 0.0
			most = maxf(most, _grade(i))
		elif start >= 0:
			out.append("%s from %.1f m to %.1f m along it the grade reaches %.1f degrees, over road_grade_max %s"
					% [HEAD % shape.shape_name, start * _spacing, i * _spacing, most, _grade_max])
			start = -1
	return out


## Returns one line for each segment whose plan direction lies within `sun_road_clear` of the sun's
## ground direction at `sun_yaw` degrees (`PlaceLightBake.sun_direction`), either way along it,
## naming the road and the segment's index (0 the first).
func sun_warnings(sun_yaw: float) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var sun: Vector3 = PlaceLightBake.sun_direction(sun_yaw, 0.0)
	var ground: Vector2 = Vector2(sun.x, sun.z).normalized()
	for i: int in shape.segment_count():
		var along: Vector2 = shape.segment_direction(i).normalized()
		var off: float = rad_to_deg(acos(clampf(absf(along.dot(ground)), 0.0, 1.0)))
		if off < _clear:
			out.append("%s segment %d lies %.1f degrees off the sun's ground direction (sun_yaw %s), within sun_road_clear %s"
					% [HEAD % shape.shape_name, i, off, sun_yaw, _clear])
	return out


# The grade from sample `i` to the next, degrees.
func _grade(i: int) -> float:
	return rad_to_deg(atan(absf(_profile[i + 1] - _profile[i]) / _spacing))
