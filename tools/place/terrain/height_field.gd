## A place's ground height as a pure function of (x, z) (place pipeline story 023): the base height,
## plus the authored shapes' influences, plus seeded slow noise of at most `noise_amp`
## (`place_terrain_knobs.json`; the art bible's "ground rolls"). So noise alone can never make a
## mountain: with no shapes the field's range is at most `noise_amp`.
##
## The order: every ridge, valley, basin, cliff and crag is added, in the list's order; then each
## pass presses its saddle ceiling on that sum, in order; then the base and the noise are added;
## then each road (story 025, `PlaceTerrainRoad`) lays its strip and shoulders on that, in order,
## its profile read from the ground the roads before it left; then each pond and river (story 027,
## `PlaceTerrainWater`) cuts its bed and lays its bank on that, in order, a river's surface read
## from the ground the roads and the waters before it left.
##
## **A pass grades its approaches** (story 023 ruling 3, story 024 ruling 1). Along its line the
## ground is the sum pressed by the saddle (the cut); where that profile climbs steeper than
## `pass_grade_deg` it is filled: the fill is the least that holds the profile to that grade,
## sampled every `pass_grade_step` along the line, and is added under the pass's floor weight. A
## pass whose approaches are already gentle gets no fill, so its ground is story 023's.
## A shape adds exactly 0 past its reach, so moving one changes the field only within its reach of
## where it was and where it went. The field holds no state that a query changes and draws its
## chance only from `seed_for` (`terrain/noise`, and `terrain/crag/<name>` for each crag), so it
## answers the same bits at any point in any order, on any thread.
##
## Example:
## ```
## var shapes := PlaceHeightField.shapes_from_layout(layout, knobs, builder.seed_for, problems)
## var field := PlaceHeightField.new(shapes, knobs, 0.0, builder.seed_for)
## var y := field.height(12.0, -40.0)
## var up := field.normal(12.0, -40.0)
## var rows := field.sample_grid(-500.0, -500.0, 1.0, 1001, 1001)
## ```
class_name PlaceHeightField
extends RefCounted

## The noise's seed name under `seed_for`.
const NOISE_SEED: StringName = &"terrain/noise"

var _base: float = 0.0
var _knobs: PlaceTerrainKnobs = null
var _shapes: Array[PlaceTerrainShape] = []
var _adds: Array[PlaceTerrainShape] = []
var _passes: Array[PlaceTerrainShape] = []
# Each pass's fill along its line, every `pass_grade_step`, in `_passes` order.
var _fills: Array[PackedFloat64Array] = []
var _all_passes: PackedInt32Array = PackedInt32Array()
var _roads: Array[PlaceTerrainRoad] = []
var _waters: Array[PlaceTerrainWater] = []
# The noise: its strength, each layer's frequency, weight (summing to 1) and 32-bit seed.
var _amp: float = 0.0
var _freqs: PackedFloat64Array = PackedFloat64Array()
var _weights: PackedFloat64Array = PackedFloat64Array()
var _seeds: PackedInt64Array = PackedInt64Array()


## Builds the field of `shapes` (in order) over `base_height`, with the terrain `knobs`, drawing the
## noise's seed from `seed_for` (a Callable(StringName) -> int, `PlaceBuilder.seed_for` in a bake).
func _init(shapes: Array[PlaceTerrainShape], knobs: PlaceTerrainKnobs, base_height: float,
		seed_for: Callable) -> void:
	_base = base_height
	_knobs = knobs
	_shapes = shapes.duplicate()
	for shape: PlaceTerrainShape in shapes:
		if shape.is_road() or shape.is_water():
			continue
		if shape.is_pass():
			_passes.append(shape)
		else:
			_adds.append(shape)
	_amp = knobs.noise_amp
	var start: int = int(seed_for.call(NOISE_SEED))
	var draws: PlaceKitDraws = PlaceKitDraws.new(start)
	var freq: float = 1.0 / knobs.noise_scale
	var weight: float = 1.0
	var total: float = 0.0
	for k: int in knobs.noise_octaves:
		_freqs.append(freq)
		_weights.append(weight)
		_seeds.append(PlaceTerrainNoise.seed32(int(draws.next() * 4294967296.0)))
		total += weight
		freq *= knobs.noise_lacunarity
		weight *= knobs.noise_gain
	for k: int in _weights.size():
		_weights[k] /= total
	for k: int in _passes.size():
		_fills.append(_grade(k))
		_all_passes.append(k)
	for shape: PlaceTerrainShape in shapes:
		if not shape.is_road():
			continue
		var road: PlaceTerrainRoad = PlaceTerrainRoad.new(shape, knobs)
		var ground: PackedFloat64Array = PackedFloat64Array()
		for at: Vector2 in road.sample_points():
			ground.append(_height_of(at.x, at.y, _adds, _all_passes, _roads, _waters))
		road.set_ground(ground)
		_roads.append(road)
	for shape: PlaceTerrainShape in shapes:
		if not shape.is_water():
			continue
		var water: PlaceTerrainWater = PlaceTerrainWater.new(shape, knobs)
		if water.is_river():
			var banks: PackedFloat64Array = PackedFloat64Array()
			for at: Vector2 in water.bank_points():
				banks.append(_height_of(at.x, at.y, _adds, _all_passes, _roads, _waters))
			water.set_banks(banks)
		_waters.append(water)


## Reads every terrain shape of `layout`: each line whose node metadata carries `shape`, then
## each mark (not a note) whose metadata does, in the scene's order. A line or mark with no `shape`
## is not terrain. A bad setting adds a line to `problems` naming the line or mark, and that shape
## is left out.
static func shapes_from_layout(layout: PlaceLayout, knobs: PlaceTerrainKnobs, seed_for: Callable,
		problems: PackedStringArray) -> Array[PlaceTerrainShape]:
	var out: Array[PlaceTerrainShape] = []
	for line_name: StringName in layout.line_names():
		var meta: Dictionary = layout.line_meta(line_name)
		if not meta.has("shape"):
			continue
		var shape: PlaceTerrainShape = PlaceTerrainShape.from_settings(line_name,
				layout.line(line_name), meta, knobs, seed_for, problems)
		if shape != null:
			out.append(shape)
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.role == PlaceMark.Role.NOTE or not row.meta.has("shape"):
			continue
		var at: PackedVector3Array = PackedVector3Array([row.transform.origin])
		var mark_shape: PlaceTerrainShape = PlaceTerrainShape.from_settings(row.name, at, row.meta,
				knobs, seed_for, problems)
		if mark_shape != null:
			out.append(mark_shape)
	return out


## Returns the ground's height at (`x`, `z`), metres.
func height(x: float, z: float) -> float:
	return _height_of(x, z, _adds, _all_passes, _roads, _waters)


## Returns the height's rise per metre along x and z at (`x`, `z`), measured across
## `normal_step` each way.
func gradient(x: float, z: float) -> Vector2:
	var e: float = _knobs.normal_step
	return Vector2((height(x + e, z) - height(x - e, z)) / (2.0 * e),
			(height(x, z + e) - height(x, z - e)) / (2.0 * e))


## Returns the ground's unit up normal at (`x`, `z`).
func normal(x: float, z: float) -> Vector3:
	var g: Vector2 = gradient(x, z)
	return Vector3(-g.x, 1.0, -g.y).normalized()


## Returns the ground's slope at (`x`, `z`), degrees from level.
func slope_deg(x: float, z: float) -> float:
	return rad_to_deg(atan(gradient(x, z).length()))


## Returns the heights of a grid of `count_x` by `count_z` points `step` apart from
## (`origin_x`, `origin_z`), row by row along x: index `j * count_x + i` holds
## `height(origin_x + i * step, origin_z + j * step)`, the same bits. Faster than asking each point:
## a row only looks at the shapes whose bounds it crosses.
func sample_grid(origin_x: float, origin_z: float, step: float, count_x: int,
		count_z: int) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	out.resize(count_x * count_z)
	var at: int = 0
	for j: int in count_z:
		var z: float = origin_z + j * step
		var adds: Array[PlaceTerrainShape] = []
		for shape: PlaceTerrainShape in _adds:
			if z >= shape.min_z and z <= shape.max_z:
				adds.append(shape)
		var passes: PackedInt32Array = PackedInt32Array()
		for k: int in _passes.size():
			if z >= _passes[k].min_z and z <= _passes[k].max_z:
				passes.append(k)
		var roads: Array[PlaceTerrainRoad] = []
		for road: PlaceTerrainRoad in _roads:
			if z >= road.shape.min_z and z <= road.shape.max_z:
				roads.append(road)
		var waters: Array[PlaceTerrainWater] = []
		for water: PlaceTerrainWater in _waters:
			if z >= water.shape.min_z and z <= water.shape.max_z:
				waters.append(water)
		for i: int in count_x:
			out[at] = _height_of(origin_x + i * step, z, adds, passes, roads, waters)
			at += 1
	return out


## Returns the shapes, in order.
func shapes() -> Array[PlaceTerrainShape]:
	return _shapes.duplicate()


## Returns the roads (story 025), in order.
func roads() -> Array[PlaceTerrainRoad]:
	return _roads.duplicate()


## Returns the ponds and rivers (story 027), in order.
func waters() -> Array[PlaceTerrainWater]:
	return _waters.duplicate()


## Returns how deep water stands over a point at height `y` at (`x`, `z`): the surface's height
## less `y`, for the last water whose surface is drawn there; -INF where none is.
func water_depth(x: float, z: float, y: float) -> float:
	var out: float = -INF
	for water: PlaceTerrainWater in _waters:
		if water.drawn_over(x, z):
			out = water.level(x, z) - y
	return out


## Returns the terrain knobs the field was made with.
func knobs() -> PlaceTerrainKnobs:
	return _knobs


## Returns how much pass `pass_name`'s grade fills its line at `along` metres from its first point,
## metres; 0 for no such pass.
func fill_at(pass_name: StringName, along: float) -> float:
	for k: int in _passes.size():
		if _passes[k].shape_name == pass_name:
			return _fill_of(k, along)
	return 0.0


## Returns the base height, metres.
func base_height() -> float:
	return _base


## Returns the noise alone at (`x`, `z`): from `-noise_amp / 2` to `noise_amp / 2`.
func noise(x: float, z: float) -> float:
	var total: float = 0.0
	for k: int in _freqs.size():
		total += _weights[k] * PlaceTerrainNoise.value(x * _freqs[k], z * _freqs[k], _seeds[k])
	return _amp * (clampf(total, 0.0, 1.0) - 0.5)


func _height_of(x: float, z: float, adds: Array[PlaceTerrainShape], passes: PackedInt32Array,
		roads: Array[PlaceTerrainRoad], waters: Array[PlaceTerrainWater]) -> float:
	var y: float = _base + _shaped(x, z, adds, passes) + noise(x, z)
	for road: PlaceTerrainRoad in roads:
		y = road.height(x, z, y)
	for water: PlaceTerrainWater in waters:
		y = water.height(x, z, y)
	return y


# The shapes' sum at (x, z), the passes `passes` (indices into `_passes`) pressed and filled on it.
func _shaped(x: float, z: float, adds: Array[PlaceTerrainShape], passes: PackedInt32Array) -> float:
	var sum: float = 0.0
	for shape: PlaceTerrainShape in adds:
		if x >= shape.min_x and x <= shape.max_x and z >= shape.min_z and z <= shape.max_z:
			sum += shape.lift(x, z)
	for k: int in passes:
		var shape: PlaceTerrainShape = _passes[k]
		if x >= shape.min_x and x <= shape.max_x and z >= shape.min_z and z <= shape.max_z:
			sum = shape.cut(x, z, sum)
			if k < _fills.size():
				var weight: float = shape.pass_weight(x, z)
				if weight > 0.0:
					sum += weight * _fill_of(k, shape.nearest(x, z)[1])
	return sum


# Pass `k`'s fill along its line: the profile under it (the sum with the passes before it, pressed by
# its saddle) raised to the least profile no steeper than `pass_grade_deg`, less the profile.
func _grade(k: int) -> PackedFloat64Array:
	var shape: PlaceTerrainShape = _passes[k]
	var step: float = _knobs.pass_grade_step
	var count: int = int(ceil(shape.length() / step)) + 1
	var before: PackedInt32Array = PackedInt32Array()
	for i: int in k:
		before.append(i)
	var under: PackedFloat64Array = PackedFloat64Array()
	for i: int in count:
		var at: Vector2 = shape.point_along(minf(i * step, shape.length()))
		under.append(minf(_shaped(at.x, at.y, _adds, before), shape.height))
	var rise: float = tan(deg_to_rad(_knobs.pass_grade_deg)) * step
	var graded: PackedFloat64Array = under.duplicate()
	for i: int in range(1, count):
		graded[i] = maxf(graded[i], graded[i - 1] - rise)
	for i: int in range(count - 2, -1, -1):
		graded[i] = maxf(graded[i], graded[i + 1] - rise)
	for i: int in count:
		graded[i] -= under[i]
	return graded


func _fill_of(k: int, along: float) -> float:
	var fill: PackedFloat64Array = _fills[k]
	var at: float = clampf(along / _knobs.pass_grade_step, 0.0, float(fill.size() - 1))
	var i: int = mini(int(at), fill.size() - 2)
	if i < 0:
		return fill[0] if fill.size() > 0 else 0.0
	return lerpf(fill[i], fill[i + 1], at - i)
