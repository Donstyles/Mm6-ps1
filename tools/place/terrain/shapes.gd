## One authored terrain shape (place pipeline story 023): a ridge, valley, pass, basin, cliff,
## crag or road (story 025), drawn as a `PlaceLine` (or a mark, one point) with its settings as
## node metadata (`shape`, `width`, `height`, `falloff`, and `overhang` for a cliff or crag;
## ADR-0001 amendment b). Only the plan matters: a point's x and z, its y left out. Every height
## is above the field's base. A shape is fixed once made, and answers a pure function of (x, z).
##
## The distance `d` is to the nearest point of the line; `half` is half the width, and the flat
## middle runs to `half * (1 - falloff)`, after which the shape falls to nothing at `half` with a
## smoothstep. Past `reach()` a shape adds exactly 0.
## - ridge: raises by `height`, crest on the line, to the base at `half`.
## - valley and basin: lower by `height` the same way; a basin's flat floor has radius
##   `half * (1 - falloff)` (a basin is usually a mark).
## - pass: no height of its own; a ceiling at `height` (the saddle) pressed onto the shapes added
##   before it, fully over its flat floor and fading out at `half`. Its floor, `width * (1 -
##   falloff)`, must be at least `pass_floor_min`.
## - cliff: a step on the line's right-hand side (walking from the first point to the last, +y
##   up): a face at `cliff_face_deg` from the line up to `height + cliff_lip`, a lip falling back to
##   `height` over `cliff_lip_width`, then top ground that falls to the base over the last
##   `falloff` share of `width` (measured from the line). It fades in over `cliff_end_taper` from
##   each end. At least two points.
## - crag: raises like a ridge, then terraced into seeded ledges with steep risers, the ledges'
##   edges pushed in and out by slow seeded noise so they read broken.
## - road (story 025): a flattened strip, applied after every other shape; its figures and its
##   height are the road class's (`road.gd`). Its settings differ: `shape`, `width` (the strip's, at
##   least twice `terrain_line_step`), `ground` (required, one of `ROAD_KINDS`) and
##   optionally `shoulder` (metres, else the knob `road_shoulder`); no `height` or `falloff`. At
##   least two points.
##
## A bad setting is refused: `from_settings` adds one line a fault naming the shape and returns
## null, so the bake fails by the line's name.
##
## Example: `var ridge := PlaceTerrainShape.from_settings(&"spine", points, {"shape": "ridge",
## "width": 40.0, "height": 30.0, "falloff": 1.0}, knobs, builder.seed_for, problems)`.
class_name PlaceTerrainShape
extends RefCounted

## What a shape does.
enum Kind { RIDGE, VALLEY, PASS, BASIN, CLIFF, CRAG, ROAD, POND, RIVER }

## The `shape` setting's words, in `Kind` order.
const KIND_NAMES: Array[StringName] = [&"ridge", &"valley", &"pass", &"basin", &"cliff", &"crag",
		&"road", &"pond", &"river"]
## The settings every shape must carry.
const REQUIRED: Array[StringName] = [&"shape", &"width", &"height", &"falloff"]
## The optional setting only a cliff or crag may carry.
const OVERHANG: StringName = &"overhang"
## The optional setting any shape may carry: the ground kind its gentle faces take (story 024), a
## row of `world_ground_kinds.json`, checked when the terrain is laid.
const GROUND: StringName = &"ground"
## The optional setting only a road may carry: its shoulder, metres (story 025).
const SHOULDER: StringName = &"shoulder"
## The settings a road must carry (story 025).
const ROAD_REQUIRED: Array[StringName] = [&"shape", &"width", &"ground"]
## The ground kinds a road may name (story 025, lead ruling 3): rows of `world_ground_kinds.json`.
const ROAD_KINDS: Array[StringName] = [&"dirt_road", &"flagstone_path"]
## The settings a pond must carry (story 027): its outline's points are the line's, closed.
const POND_REQUIRED: Array[StringName] = [&"shape", &"surface", &"depth"]
## The settings a river must carry (story 027): it flows from the line's first point to its last.
const RIVER_REQUIRED: Array[StringName] = [&"shape", &"width", &"depth"]
## Two points nearer than this in plan are one point, metres.
const SAME_POINT: float = 1e-6

## The line's or mark's name.
var shape_name: StringName = &""
## A pond's surface height, metres (story 027); a river's is read from its banks.
var surface: float = 0.0
## A pond's or river's deepest bed under its surface, metres (story 027).
var depth: float = 0.0
## What it does.
var kind: Kind = Kind.RIDGE
## Its width, metres: across the line for most shapes, from the line for a cliff.
var width: float = 0.0
## Its height, metres; a pass's saddle height above the base.
var height: float = 0.0
## The share of the half-width (a cliff's width) over which it falls.
var falloff: float = 0.0
## How far a cliff or crag overhangs, metres: for the mesh step's wall; the field ignores it.
var overhang: float = 0.0
## The ground kind its gentle faces take (story 024), or "" for the terrain's default; a road's
## strip's kind.
var ground: StringName = &""
## A road's shoulder, metres: how far beyond its strip it blends back into the ground; 0 for others.
var shoulder: float = 0.0
## Its bounds in plan, its reach included: what the field reads to skip it.
var min_x: float = 0.0
var max_x: float = 0.0
var min_z: float = 0.0
var max_z: float = 0.0

var _xs: PackedFloat64Array = PackedFloat64Array()
var _zs: PackedFloat64Array = PackedFloat64Array()
var _dxs: PackedFloat64Array = PackedFloat64Array()
var _dzs: PackedFloat64Array = PackedFloat64Array()
var _inv_len2: PackedFloat64Array = PackedFloat64Array()
var _seg_len: PackedFloat64Array = PackedFloat64Array()
var _along: PackedFloat64Array = PackedFloat64Array()
var _length: float = 0.0
var _half: float = 0.0
var _inner: float = 0.0
var _reach: float = 0.0
# The cliff's figures.
var _top: float = 0.0
var _run: float = 0.0
var _lip: float = 0.0
var _lip_width: float = 0.0
var _taper: float = 0.0
var _shelf: float = 0.0
# The crag's figures.
var _ledges: PackedFloat64Array = PackedFloat64Array()
var _riser: float = 0.0
var _break: float = 0.0
var _break_inv: float = 0.0
var _break_seed: int = 0


## Builds the shape `shape_name` from its line's `points` (one for a mark) and `settings`, with
## the terrain `knobs`. A crag draws its ledges from `seed_for` (a Callable(StringName) -> int,
## `PlaceBuilder.seed_for` in a bake) under `terrain/crag/<shape_name>`. Appends one line to
## `problems` for each fault and returns null when there was any.
static func from_settings(name_of: StringName, points: PackedVector3Array, settings: Dictionary,
		knobs: PlaceTerrainKnobs, seed_for: Callable, problems: PackedStringArray) -> PlaceTerrainShape:
	var before: int = problems.size()
	var head: String = "terrain shape '%s':" % name_of
	var shape: PlaceTerrainShape = new()
	shape.shape_name = name_of
	var word: Variant = settings.get("shape")
	if typeof(word) != TYPE_STRING and typeof(word) != TYPE_STRING_NAME:
		problems.append("%s 'shape' is missing or not a word" % head)
	elif not KIND_NAMES.has(StringName(word)):
		problems.append("%s 'shape' '%s' is not one of %s" % [head, word, KIND_NAMES])
	else:
		shape.kind = KIND_NAMES.find(StringName(word)) as Kind
	if shape.kind == Kind.ROAD and problems.size() == before:
		return _road_from_settings(shape, points, settings, knobs, problems)
	if (shape.kind == Kind.POND or shape.kind == Kind.RIVER) and problems.size() == before:
		return _water_from_settings(shape, points, settings, problems)
	for field: StringName in [&"width", &"height", &"falloff"] as Array[StringName]:
		var value: Variant = settings.get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("%s '%s' is missing or not a number" % [head, field])
			continue
		shape.set(field, float(value))
	for key: Variant in settings:
		if not REQUIRED.has(StringName(str(key))) and StringName(str(key)) != OVERHANG \
				and StringName(str(key)) != GROUND:
			problems.append("%s '%s' is not a shape setting" % [head, key])
	if problems.size() != before:
		return null
	if shape.width <= 0.0:
		problems.append("%s 'width' is %s, not above 0" % [head, shape.width])
	if shape.height < 0.0 or (shape.height == 0.0 and shape.kind != Kind.PASS):
		problems.append("%s 'height' is %s, out of range" % [head, shape.height])
	if shape.falloff <= 0.0 or shape.falloff > 1.0:
		problems.append("%s 'falloff' is %s, not above 0 and at most 1" % [head, shape.falloff])
	if settings.has(String(OVERHANG)):
		var hang: Variant = settings[String(OVERHANG)]
		if shape.kind != Kind.CLIFF and shape.kind != Kind.CRAG:
			problems.append("%s 'overhang' is for a cliff or crag only" % head)
		elif (typeof(hang) != TYPE_FLOAT and typeof(hang) != TYPE_INT) or float(hang) < 0.0 \
				or float(hang) > knobs.overhang_max:
			problems.append("%s 'overhang' is %s, not from 0 to %s" % [head, hang, knobs.overhang_max])
		else:
			shape.overhang = float(hang)
	if settings.has(String(GROUND)):
		var tag: Variant = settings[String(GROUND)]
		if (typeof(tag) != TYPE_STRING and typeof(tag) != TYPE_STRING_NAME) or str(tag).is_empty():
			problems.append("%s 'ground' is not a ground kind's word" % head)
		else:
			shape.ground = StringName(str(tag))
	if problems.size() != before:
		return null
	shape._set_points(points)
	if shape._xs.is_empty():
		problems.append("%s it has no points" % head)
	elif shape.kind == Kind.CLIFF and shape._xs.size() < 2:
		problems.append("%s a cliff needs two points or more" % head)
	shape._half = shape.width * 0.5
	shape._inner = shape._half * (1.0 - shape.falloff)
	shape._reach = shape._half
	match shape.kind:
		Kind.PASS:
			if shape.width * (1.0 - shape.falloff) < knobs.pass_floor_min:
				problems.append("%s its floor, 'width' times 1 less 'falloff', is under %s m" % [head,
						knobs.pass_floor_min])
		Kind.CLIFF:
			shape._lip = knobs.cliff_lip
			shape._lip_width = knobs.cliff_lip_width
			shape._top = shape.height + shape._lip
			shape._run = shape._top / tan(deg_to_rad(knobs.cliff_face_deg))
			shape._shelf = shape.width * (1.0 - shape.falloff)
			shape._taper = minf(knobs.cliff_end_taper, shape._length * 0.5)
			shape._reach = shape.width
			if shape._run + shape._lip_width > shape._shelf:
				problems.append("%s its face and lip (%s m) do not fit its top ground (%s m)" % [head,
						snappedf(shape._run + shape._lip_width, 0.01), snappedf(shape._shelf, 0.01)])
		Kind.CRAG:
			shape._set_ledges(knobs, int(seed_for.call(StringName("terrain/crag/%s" % name_of))))
	if problems.size() != before:
		return null
	shape._set_bounds()
	return shape


## Returns the words a shape kind is written as.
static func kind_name(of_kind: Kind) -> StringName:
	return KIND_NAMES[of_kind]


## Returns the line's points in plan (x, z).
func plan_points() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in _xs.size():
		out.append(Vector2(_xs[i], _zs[i]))
	return out


## Returns how far from its line the shape reaches, metres: past it the shape adds exactly 0.
func reach() -> float:
	return _reach


## Returns true for a pass, which presses a ceiling on the shapes before it instead of adding.
func is_pass() -> bool:
	return kind == Kind.PASS


## Returns true for a cliff.
func is_cliff() -> bool:
	return kind == Kind.CLIFF


## Returns true for a road (story 025), which the field lays after every other shape.
func is_road() -> bool:
	return kind == Kind.ROAD


## Returns true for a pond or a river (story 027), which the field lays after the roads.
func is_water() -> bool:
	return kind == Kind.POND or kind == Kind.RIVER


## Returns true when (`x`, `z`) lies inside the line's points taken as a closed outline (a pond's).
func encloses(x: float, z: float) -> bool:
	if x < min_x or x > max_x or z < min_z or z > max_z:
		return false
	var inside: bool = false
	var count: int = _xs.size()
	var j: int = count - 1
	for i: int in count:
		if (_zs[i] > z) != (_zs[j] > z) \
				and x < (_xs[j] - _xs[i]) * (z - _zs[i]) / (_zs[j] - _zs[i]) + _xs[i]:
			inside = not inside
		j = i
	return inside


## Returns how far (`x`, `z`) is from the line, metres.
func distance_to(x: float, z: float) -> float:
	return _distance(x, z)


## Returns the line's segment count: one less than its points.
func segment_count() -> int:
	return _dxs.size()


## Returns segment `i`'s direction in plan, (dx, dz), not unit.
func segment_direction(i: int) -> Vector2:
	return Vector2(_dxs[i], _dzs[i])


## Returns how (`x`, `z`) stands to the line: `[u, along, distance]`. `distance` is to the nearest
## point of the line; `along` is that point's distance along the line from its first point; `u` is
## the offset across the nearest segment's own straight line (unclamped past its ends), positive on
## its right-hand side walking from the first point to the last (+y up). A mark answers `u` 0.
func line_frame(x: float, z: float) -> PackedFloat64Array:
	if _dxs.is_empty():
		return PackedFloat64Array([0.0, 0.0, Vector2(x - _xs[0], z - _zs[0]).length()])
	var best: float = INF
	var seg: int = 0
	var seg_t: float = 0.0
	for i: int in _dxs.size():
		var px: float = x - _xs[i]
		var pz: float = z - _zs[i]
		var t: float = clampf((px * _dxs[i] + pz * _dzs[i]) * _inv_len2[i], 0.0, 1.0)
		var ex: float = px - _dxs[i] * t
		var ez: float = pz - _dzs[i] * t
		var d2: float = ex * ex + ez * ez
		if d2 < best:
			best = d2
			seg = i
			seg_t = t
	# The right-hand normal of (dx, dz) with +y up is (-dz, dx).
	var u: float = ((x - _xs[seg]) * -_dzs[seg] + (z - _zs[seg]) * _dxs[seg]) / _seg_len[seg]
	return PackedFloat64Array([u, _along[seg] + seg_t * _seg_len[seg], sqrt(best)])


## Returns the line's length in plan, metres.
func length() -> float:
	return _length


## Returns the point in plan `along` metres along the line from its first point, clamped to it.
func point_along(along: float) -> Vector2:
	if _dxs.is_empty():
		return Vector2(_xs[0], _zs[0])
	for i: int in _dxs.size():
		if along <= _along[i + 1] or i == _dxs.size() - 1:
			var t: float = clampf((along - _along[i]) / _seg_len[i], 0.0, 1.0)
			return Vector2(_xs[i] + _dxs[i] * t, _zs[i] + _dzs[i] * t)
	return Vector2(_xs[0], _zs[0])


## Returns how far (`x`, `z`) is from the line, how far along the line its nearest point lies, and
## that point's x and z: `[distance, along, x, z]`.
func nearest(x: float, z: float) -> PackedFloat64Array:
	if _dxs.is_empty():
		return PackedFloat64Array([Vector2(x - _xs[0], z - _zs[0]).length(), 0.0, _xs[0], _zs[0]])
	var best: float = INF
	var out: PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0, 0.0])
	for i: int in _dxs.size():
		var px: float = x - _xs[i]
		var pz: float = z - _zs[i]
		var t: float = clampf((px * _dxs[i] + pz * _dzs[i]) * _inv_len2[i], 0.0, 1.0)
		var ex: float = px - _dxs[i] * t
		var ez: float = pz - _dzs[i] * t
		var d2: float = ex * ex + ez * ez
		if d2 < best:
			best = d2
			out = PackedFloat64Array([0.0, _along[i] + t * _seg_len[i], _xs[i] + _dxs[i] * t,
					_zs[i] + _dzs[i] * t])
	out[0] = sqrt(best)
	return out


## Returns the pass's floor weight at (`x`, `z`): 1 over its flat floor, falling to 0 at half its
## width; 0 for other kinds.
func pass_weight(x: float, z: float) -> float:
	return _plateau(_distance(x, z)) if kind == Kind.PASS else 0.0


## Returns true when (`x`, `z`) lies within the shape's reach of its line: where its `ground` tag
## applies.
func covers(x: float, z: float) -> bool:
	if x < min_x or x > max_x or z < min_z or z > max_z:
		return false
	return _distance(x, z) < _reach


## Returns a cliff's face run in plan, metres: from its foot line to its top edge; 0 for others.
func face_run() -> float:
	return _run


## Returns a cliff's figures at (`x`, `z`): `[u, nearest x, nearest z, fade]`, `u` the distance
## from the line, negative on the left (low) side; empty for other kinds.
func cliff_frame(x: float, z: float) -> PackedFloat64Array:
	if kind != Kind.CLIFF:
		return PackedFloat64Array()
	var best: float = INF
	var seg: int = 0
	var seg_t: float = 0.0
	for i: int in _dxs.size():
		var px: float = x - _xs[i]
		var pz: float = z - _zs[i]
		var t: float = clampf((px * _dxs[i] + pz * _dzs[i]) * _inv_len2[i], 0.0, 1.0)
		var ex: float = px - _dxs[i] * t
		var ez: float = pz - _dzs[i] * t
		var d2: float = ex * ex + ez * ez
		if d2 < best:
			best = d2
			seg = i
			seg_t = t
	var u: float = sqrt(best)
	if _dxs[seg] * (z - _zs[seg]) - _dzs[seg] * (x - _xs[seg]) <= 0.0:
		u = -u
	var a: float = _along[seg] + seg_t * _seg_len[seg]
	var fade: float = _smooth(a / _taper) * _smooth((_length - a) / _taper)
	return PackedFloat64Array([u, _xs[seg] + _dxs[seg] * seg_t, _zs[seg] + _dzs[seg] * seg_t, fade])


## Returns the crag's ledge levels as shares of its height, from 0 to 1; empty for other kinds.
func ledges() -> PackedFloat64Array:
	return _ledges.duplicate()


## Returns what the shape adds to the height at (`x`, `z`), metres; 0 for a pass.
func lift(x: float, z: float) -> float:
	match kind:
		Kind.RIDGE:
			return height * _plateau(_distance(x, z))
		Kind.VALLEY, Kind.BASIN:
			return -height * _plateau(_distance(x, z))
		Kind.CLIFF:
			return _cliff(x, z)
		Kind.CRAG:
			return _crag(x, z)
	return 0.0


## Returns the height `under` (above the base) at (`x`, `z`) with this pass's ceiling pressed on
## it: unchanged where it is at or under the saddle or outside the pass.
func cut(x: float, z: float, under: float) -> float:
	if under <= height:
		return under
	var weight: float = _plateau(_distance(x, z))
	if weight <= 0.0:
		return under
	return under - weight * (under - height)


# The road's settings (story 025): `shape`, `width`, `ground` and optionally `shoulder`.
static func _road_from_settings(shape: PlaceTerrainShape, points: PackedVector3Array,
		settings: Dictionary, knobs: PlaceTerrainKnobs, problems: PackedStringArray) -> PlaceTerrainShape:
	var before: int = problems.size()
	var head: String = "terrain shape '%s':" % shape.shape_name
	var value: Variant = settings.get("width")
	if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
		problems.append("%s 'width' is missing or not a number" % head)
	elif float(value) < 2.0 * knobs.terrain_line_step:
		problems.append("%s 'width' is %s, under twice terrain_line_step (%s m)" % [head, value,
				2.0 * knobs.terrain_line_step])
	else:
		shape.width = float(value)
	var tag: Variant = settings.get(String(GROUND))
	if typeof(tag) != TYPE_STRING and typeof(tag) != TYPE_STRING_NAME:
		problems.append("%s 'ground' is missing or not a word: a road names its kind" % head)
	elif not ROAD_KINDS.has(StringName(str(tag))):
		problems.append("%s 'ground' '%s' is not a road's kind, one of %s" % [head, tag,
				ROAD_KINDS])
	else:
		shape.ground = StringName(str(tag))
	shape.shoulder = knobs.road_shoulder
	if settings.has(String(SHOULDER)):
		var wide: Variant = settings[String(SHOULDER)]
		if (typeof(wide) != TYPE_FLOAT and typeof(wide) != TYPE_INT) or float(wide) <= 0.0:
			problems.append("%s 'shoulder' is %s, not above 0" % [head, wide])
		else:
			shape.shoulder = float(wide)
	for key: Variant in settings:
		if not ROAD_REQUIRED.has(StringName(str(key))) and StringName(str(key)) != SHOULDER:
			problems.append("%s '%s' is not a road setting" % [head, key])
	shape._set_points(points)
	if shape._xs.size() < 2:
		problems.append("%s a road needs two points or more" % head)
	if problems.size() != before:
		return null
	shape._half = shape.width * 0.5
	shape._inner = shape._half
	shape._reach = shape._half + shape.shoulder
	shape._set_bounds()
	return shape


# A pond's or river's settings (story 027): a pond `shape`, `surface` and `depth`, its outline closed
# back to its first point; a river `shape`, `width` and `depth`. The reach is set by
# `PlaceTerrainWater`, which knows the bank.
static func _water_from_settings(shape: PlaceTerrainShape, points: PackedVector3Array,
		settings: Dictionary, problems: PackedStringArray) -> PlaceTerrainShape:
	var before: int = problems.size()
	var head: String = "terrain shape '%s':" % shape.shape_name
	var pond: bool = shape.kind == Kind.POND
	var wanted: Array[StringName] = POND_REQUIRED if pond else RIVER_REQUIRED
	for field: StringName in wanted:
		if field == &"shape":
			continue
		var value: Variant = settings.get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("%s '%s' is missing or not a number" % [head, field])
		elif field != &"surface" and float(value) <= 0.0:
			problems.append("%s '%s' is %s, not above 0" % [head, field, value])
		else:
			shape.set(field, float(value))
	for key: Variant in settings:
		if not wanted.has(StringName(str(key))):
			problems.append("%s '%s' is not a %s setting" % [head, key, "pond" if pond else "river"])
	var line: PackedVector3Array = points.duplicate()
	if pond and line.size() > 0:
		line.append(line[0])
	shape._set_points(line)
	if pond and shape._xs.size() < 4:
		problems.append("%s a pond needs three points or more" % head)
	elif not pond and shape._xs.size() < 2:
		problems.append("%s a river needs two points or more" % head)
	if problems.size() != before:
		return null
	shape._half = shape.width * 0.5
	shape._inner = shape._half
	shape._reach = shape._half
	shape._set_bounds()
	return shape


## Sets how far past its line the water reaches, its bank included, and its bounds from it.
func set_water_reach(reach_metres: float) -> void:
	_reach = reach_metres
	_set_bounds()


# 1 within the flat middle, a smoothstep down to 0 at `_half`, 0 beyond.
func _plateau(d: float) -> float:
	if d >= _half:
		return 0.0
	if d <= _inner:
		return 1.0
	var t: float = (_half - d) / (_half - _inner)
	return t * t * (3.0 - 2.0 * t)


func _distance(x: float, z: float) -> float:
	var best: float = INF
	var count: int = _dxs.size()
	if count == 0:
		var ex: float = x - _xs[0]
		var ez: float = z - _zs[0]
		return sqrt(ex * ex + ez * ez)
	for i: int in count:
		var px: float = x - _xs[i]
		var pz: float = z - _zs[i]
		var t: float = clampf((px * _dxs[i] + pz * _dzs[i]) * _inv_len2[i], 0.0, 1.0)
		var ex: float = px - _dxs[i] * t
		var ez: float = pz - _dzs[i] * t
		var d2: float = ex * ex + ez * ez
		if d2 < best:
			best = d2
	return sqrt(best)


func _cliff(x: float, z: float) -> float:
	var best: float = INF
	var seg: int = 0
	var seg_t: float = 0.0
	for i: int in _dxs.size():
		var px: float = x - _xs[i]
		var pz: float = z - _zs[i]
		var t: float = clampf((px * _dxs[i] + pz * _dzs[i]) * _inv_len2[i], 0.0, 1.0)
		var ex: float = px - _dxs[i] * t
		var ez: float = pz - _dzs[i] * t
		var d2: float = ex * ex + ez * ez
		if d2 < best:
			best = d2
			seg = i
			seg_t = t
	var u: float = sqrt(best)
	if u >= width:
		return 0.0
	# Right-hand side walking along the segment, +y up: the segment's direction crossed into the point.
	if _dxs[seg] * (z - _zs[seg]) - _dzs[seg] * (x - _xs[seg]) <= 0.0:
		return 0.0
	var a: float = _along[seg] + seg_t * _seg_len[seg]
	var fade: float = _smooth(a / _taper) * _smooth((_length - a) / _taper)
	if fade <= 0.0:
		return 0.0
	var profile: float = 0.0
	if u < _run:
		profile = _top * (u / _run)
	elif u < _run + _lip_width:
		profile = height + _lip * (1.0 - _smooth((u - _run) / _lip_width))
	elif u <= _shelf:
		profile = height
	else:
		profile = height * _smooth((width - u) / (width - _shelf))
	return fade * profile


func _crag(x: float, z: float) -> float:
	var p: float = _plateau(_distance(x, z))
	if p <= 0.0:
		return 0.0
	var broken: float = PlaceTerrainNoise.value(x * _break_inv, z * _break_inv, _break_seed)
	p = clampf(p * (1.0 + _break * (2.0 * broken - 1.0)), 0.0, 1.0)
	var last: int = _ledges.size() - 2
	var i: int = 0
	while i < last and p >= _ledges[i + 1]:
		i += 1
	var low: float = _ledges[i]
	var high: float = _ledges[i + 1]
	var r: float = clampf(((p - low) / (high - low) - (1.0 - _riser)) / _riser, 0.0, 1.0)
	return height * (low + (high - low) * r * r * (3.0 - 2.0 * r))


# A smoothstep of `t` clamped to 0 to 1.
static func _smooth(t: float) -> float:
	var c: float = clampf(t, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)


func _set_points(points: PackedVector3Array) -> void:
	for point: Vector3 in points:
		var count: int = _xs.size()
		if count > 0 and absf(point.x - _xs[count - 1]) < SAME_POINT \
				and absf(point.z - _zs[count - 1]) < SAME_POINT:
			continue
		_xs.append(point.x)
		_zs.append(point.z)
	_along.append(0.0)
	for i: int in maxi(_xs.size() - 1, 0):
		var dx: float = _xs[i + 1] - _xs[i]
		var dz: float = _zs[i + 1] - _zs[i]
		var len2: float = dx * dx + dz * dz
		_dxs.append(dx)
		_dzs.append(dz)
		_inv_len2.append(1.0 / len2)
		_seg_len.append(sqrt(len2))
		_length += sqrt(len2)
		_along.append(_length)


func _set_bounds() -> void:
	min_x = INF
	max_x = -INF
	min_z = INF
	max_z = -INF
	for i: int in _xs.size():
		min_x = minf(min_x, _xs[i] - _reach)
		max_x = maxf(max_x, _xs[i] + _reach)
		min_z = minf(min_z, _zs[i] - _reach)
		max_z = maxf(max_z, _zs[i] + _reach)


func _set_ledges(knobs: PlaceTerrainKnobs, start: int) -> void:
	var draws: PlaceKitDraws = PlaceKitDraws.new(start)
	var spread: int = knobs.crag_ledges_max - knobs.crag_ledges_min + 1
	var steps: int = mini(knobs.crag_ledges_min + int(draws.next() * spread), knobs.crag_ledges_max)
	_ledges.append(0.0)
	for i: int in range(1, steps):
		_ledges.append((float(i) + knobs.crag_ledge_jitter * (2.0 * draws.next() - 1.0)) / steps)
	_ledges.append(1.0)
	_riser = knobs.crag_riser_share
	_break = knobs.crag_break
	_break_inv = 1.0 / knobs.crag_break_scale
	_break_seed = PlaceTerrainNoise.seed32(int(draws.next() * 4294967296.0))
