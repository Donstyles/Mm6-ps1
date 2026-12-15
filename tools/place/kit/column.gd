## The kit's column (place pipeline story 042): a round shaft of drums on a base and a square plinth,
## under a capital and a square abacus where arches spring.
##
## The column stands in `frame`: its origin on the ground at its axis, up along y. It is `height`
## metres from the ground to the abacus's top and `radius` metres round at its foot. From the
## ground up: the plinth, `plinth_share` of the radius half wide, sunk `sink` into the ground and
## `plinth_height` high; the base, flaring from `base_share` of the radius to the shaft over
## `base_height`; the shaft, narrowing by `entasis` of the radius to its top, in drums from
## `drum_min` to `drum_max` high (drawn from `seed_for` on `<piece_name>/drums`) with a groove at
## each joint; the capital, flaring to `capital_share` of the radius over `capital_height`; and the
## abacus, `abacus_share` of the radius half wide and `abacus_height` high. The round has `sides`
## sides, with corners on the plane z = 0, so every face lies on one side of it: between
## `room_front` and `room_back` each face is laid in the room on its side. Every figure is a row of
## `place_kit_arch_knobs.json` (`PlaceKitArchKnobs`); every face a builder `quad`, solid.
##
## `params`: `height`, `radius` (metres); `shader` (default `DEFAULT_SHADER`); `room_front` with
## `room_back`, both or neither. Refused, by a line in `builder.check()`: a column too short for its
## plinth, base, capital, abacus and one drum, or too thin for its grooves; one room named without
## the other.
class_name PlaceKitColumn
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"column"
## The tolerance on a figure, metres.
const EPS: float = 1e-6

var _knobs: PlaceKitArchKnobs = null
var _rows: PackedVector2Array = PackedVector2Array()
var _drums: PackedFloat64Array = PackedFloat64Array()


## Makes a column laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitArchKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the round's rows of the column last laid, from the base up, each (height, radius).
func last_rows() -> PackedVector2Array:
	return _rows


## Returns the shaft's drum heights of the column last laid, from the foot up.
func last_drums() -> PackedFloat64Array:
	return _drums


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitArchKnobs = _knobs
	var height: float = float(params.get("height", 0.0))
	var radius: float = float(params.get("radius", 0.0))
	var room_front: StringName = StringName(str(params.get("room_front", "")))
	var room_back: StringName = StringName(str(params.get("room_back", "")))
	var foot: float = k.plinth_height + k.base_height
	var head: float = k.capital_height + k.abacus_height
	if height < foot + head + k.drum_min or radius <= 2.0 * k.groove_depth / (1.0 - k.entasis):
		builder.add_problem("kit column '%s': %.2f m high and %.2f m round; the least is %.2f m high and over %.3f m round"
				% [piece_name, height, radius, foot + head + k.drum_min, 2.0 * k.groove_depth / (1.0 - k.entasis)])
		return 0
	if (room_front == &"") != (room_back == &""):
		builder.add_problem("kit column '%s': names one room of the two it stands between" % piece_name)
		return 0
	var draws: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(StringName("%s/drums" % piece_name)))
	var shaft_foot: float = foot
	var shaft_top: float = height - head
	_drums = _drum_heights(shaft_top - shaft_foot, draws)
	_rows = PackedVector2Array([Vector2(k.plinth_height, radius * k.base_share), Vector2(shaft_foot, radius)])
	var y: float = shaft_foot
	for i: int in _drums.size() - 1:
		y += _drums[i]
		var r: float = _shaft_radius(radius, y, shaft_foot, shaft_top)
		_rows.append(Vector2(y - k.groove_half, r))
		_rows.append(Vector2(y, r - k.groove_depth))
		_rows.append(Vector2(y + k.groove_half, r))
	_rows.append(Vector2(shaft_top, _shaft_radius(radius, shaft_top, shaft_foot, shaft_top)))
	_rows.append(Vector2(shaft_top + k.capital_height, radius * k.capital_share))
	var faces: Array[PackedVector3Array] = []
	_box(faces, radius * k.plinth_share, -k.sink, k.plinth_height, false)
	var sides: int = roundi(k.sides)
	for j: int in _rows.size() - 1:
		for s: int in sides:
			var a0: float = TAU * s / sides
			var a1: float = TAU * (s + 1) / sides
			var lo: Vector2 = _rows[j]
			var hi: Vector2 = _rows[j + 1]
			var middle: float = (a0 + a1) * 0.5
			faces.append(PackedVector3Array([_round(a0, lo), _round(a1, lo), _round(a1, hi), _round(a0, hi),
					Vector3(cos(middle), 0.0, sin(middle))]))
	_box(faces, radius * k.abacus_share, shaft_top + k.capital_height, height, true)
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var split: bool = room_front != &""
	var kept: StringName = builder.current_room()
	var made: int = 0
	for side: int in [1, -1]:
		if not split and side == -1:
			break
		if split:
			builder.room(room_front if side == 1 else room_back)
		for f: PackedVector3Array in faces:
			var z: float = (f[0].z + f[1].z + f[2].z + f[3].z) * 0.25
			if split and (z >= 0.0) != (side == 1):
				continue
			made += builder.quad(shader, frame * f[0], frame * f[1], frame * f[2], frame * f[3], frame.basis * f[4], true)
	if split and kept != &"":
		builder.room(kept)
	return made


# The shaft's radius at height `y`, narrowing evenly from `radius` at `foot` by `entasis` at `top`.
func _shaft_radius(radius: float, y: float, foot: float, top: float) -> float:
	return radius * (1.0 - _knobs.entasis * clampf((y - foot) / (top - foot), 0.0, 1.0))


# A point of the round at angle `angle` on row `row` (height, radius).
static func _round(angle: float, row: Vector2) -> Vector3:
	return Vector3(cos(angle) * row.y, row.x, sin(angle) * row.y)


# Appends a square box `half` wide each way of the axis, from `y0` to `y1`: its top, its sides (the
# two that cross z = 0 cut there), and its bottom when `under` (an abacus's, seen from below). Each
# face is four corners and its outward direction.
static func _box(faces: Array[PackedVector3Array], half: float, y0: float, y1: float, under: bool) -> void:
	for s: float in [1.0, -1.0]:
		faces.append(PackedVector3Array([Vector3(-half, y1, 0.0), Vector3(half, y1, 0.0), Vector3(half, y1, s * half),
				Vector3(-half, y1, s * half), Vector3.UP]))
		if under:
			faces.append(PackedVector3Array([Vector3(-half, y0, 0.0), Vector3(half, y0, 0.0),
					Vector3(half, y0, s * half), Vector3(-half, y0, s * half), Vector3.DOWN]))
		faces.append(PackedVector3Array([Vector3(-half, y0, s * half), Vector3(half, y0, s * half),
				Vector3(half, y1, s * half), Vector3(-half, y1, s * half), Vector3(0.0, 0.0, s)]))
		for x: float in [1.0, -1.0]:
			faces.append(PackedVector3Array([Vector3(x * half, y0, 0.0), Vector3(x * half, y0, s * half),
					Vector3(x * half, y1, s * half), Vector3(x * half, y1, 0.0), Vector3(x, 0.0, 0.0)]))


# The drum heights of a shaft `length` long: as few as fill it from `drum_min` to `drum_max` (each
# groove costs triangles), summing to it, drawn in range and each moved by its share of the room left to its bound (as the wall's courses are); a
# length no whole number of drums can fill in range is cut into equal drums.
func _drum_heights(length: float, draws: PlaceKitDraws) -> PackedFloat64Array:
	var k: PlaceKitArchKnobs = _knobs
	var fewest: int = maxi(1, ceili(length / k.drum_max - EPS))
	var most: int = floori(length / k.drum_min + EPS)
	var out: PackedFloat64Array = PackedFloat64Array()
	if fewest > most:
		for i: int in fewest:
			out.append(length / fewest)
		return out
	var count: int = fewest
	var total: float = 0.0
	for i: int in count:
		out.append(draws.between(k.drum_min, k.drum_max))
		total += out[i]
	var short: float = length - total
	var room: float = 0.0
	for h: float in out:
		room += (k.drum_max - h) if short > 0.0 else (h - k.drum_min)
	for i: int in count:
		if room > 0.0:
			var own: float = (k.drum_max - out[i]) if short > 0.0 else (out[i] - k.drum_min)
			out[i] += short * own / room
	return out
