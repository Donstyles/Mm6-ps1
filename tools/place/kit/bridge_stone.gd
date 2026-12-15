## The kit's stone bridge on piers (place pipeline story 045): round arches of squared voussoirs
## (`PlaceKitArch`'s ring, with the bridge's own voussoir width and ring depth) springing from piers
## of coursed squared stones, spandrels filling to the deck, a deck slab and parapets of squared
## stones (`PlaceKitStones`, lead ruling 3). Every stone is a closed prism, so the bridge welds with
## no crack.
##
## The deck's top runs straight from `from` to `to` (place space, its middle line), at most
## `bridge_grade_max` steep. The length is cut into the fewest equal spans no longer than
## `span_max`, pier middle to pier middle; each span is a round arch whose clear span is the span
## less a pier's width. Every arch springs at one height: under the deck's lower end by the deck,
## `spandrel_crown` and the ring. A pier stands at each span's end (half a pier, an abutment, at
## each end of the bridge), its foot sunk `pier_sink` under the lowest ground at its four corners
## (`ground`, lead ruling 2), its courses near `pier_course` high. A support whose lowest ground is
## at or above the springing is not built: the arch springs from the ground there.
##
## `params`: `from`, `to` (Vector3); `ground`, a Callable(x: float, z: float) -> float giving the
## ground's height in place space; `width` (the walk between the parapets, default `stone_width`);
## `broken` (a span's index, default -1): that span's ring, spandrel, deck and parapets are left
## out, so the deck has a gap from the middle of one pier to the middle of the next (`gap`), for a
## part to restore (story 050); `shader` (default `DEFAULT_SHADER`). `frame` moves the whole bridge
## and must keep up as up. Each ring's joints are drawn from `seed_for` on `<piece_name>/span_<i>`.
##
## Its budget row is `bridge_arch_span`, per span: a span is its ring, spandrel, deck, parapets and
## the support at its start (the last span the end abutment too), and each span is held to the
## row's figure. Refused, by a line in `builder.check()`: a deck steeper than `bridge_grade_max`, a
## span too short for its ring, no ground, a broken index that is no span.
##
## Example:
## ```
## var bridge := PlaceKitStoneBridge.new(bridge_knobs, arch_knobs, budgets)
## bridge.build(builder, Transform3D.IDENTITY, {"from": Vector3(0, 50, 0), "to": Vector3(120, 50, 0),
##		"ground": field.height}, PlaceKitPiece.Detail.NEAR, &"gorge_bridge")
## ```
class_name PlaceKitStoneBridge
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"bridge_arch_span"
## The tolerance on a figure, metres.
const EPS: float = 1e-4

var _knobs: PlaceKitBridgeKnobs = null
var _ring_knobs: PlaceKitArchKnobs = null
var _ring_problems: PackedStringArray = PackedStringArray()
var _span_counts: PackedInt32Array = PackedInt32Array()
var _piers: Array[PackedVector3Array] = []
var _gap: PackedVector3Array = PackedVector3Array()
var _spring: float = 0.0
var _grade: float = 0.0
var _span: float = 0.0


## Makes a stone bridge laid by `knobs`, its rings by `arch` with the bridge's voussoir width and
## ring depth, held to `budgets`.
func _init(knobs: PlaceKitBridgeKnobs, arch: PlaceKitArchKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs
	var row: Dictionary = {}
	for field: StringName in PlaceKitArchKnobs.fields():
		row[String(field)] = arch.get(field)
	row["voussoir_width"] = knobs.voussoir_width
	row["ring_depth"] = knobs.ring_depth
	_ring_knobs = PlaceKitArchKnobs.from_dict(row, &"bridge", _ring_problems)


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns how many spans the bridge from `params["from"]` to `params["to"]` is cut into.
func measure(params: Dictionary) -> float:
	return float(_spans_for(_length(params)))


## Returns each span's triangles in the bridge last built, in order from `from`.
func span_counts() -> PackedInt32Array:
	return _span_counts


## Returns each pier built last, in order from `from`: its four footprint corners in place space,
## at its foot's height.
func piers() -> Array[PackedVector3Array]:
	return _piers


## Returns the broken gap of the bridge last built: the deck's top at its middle line where the gap
## starts and where it ends; empty when none is broken.
func gap() -> PackedVector3Array:
	return _gap


## Returns the height in the bridge's own space every arch of the bridge last built springs at.
func spring() -> float:
	return _spring


## Returns the deck's grade of the bridge last built, degrees.
func grade_deg() -> float:
	return _grade


## Returns the span of the bridge last built, pier middle to pier middle, metres.
func span_length() -> float:
	return _span


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitBridgeKnobs = _knobs
	_span_counts = PackedInt32Array()
	_piers = []
	_gap = PackedVector3Array()
	var from: Vector3 = params.get("from", Vector3.ZERO)
	var to: Vector3 = params.get("to", Vector3.ZERO)
	var ground: Callable = params.get("ground", Callable())
	var width: float = float(params.get("width", k.stone_width))
	var broken: int = int(params.get("broken", -1))
	var length: float = _length(params)
	if _ring_knobs == null:
		builder.add_problem("kit bridge '%s': its ring figures are refused: %s" % [piece_name, _ring_problems])
		return 0
	if not ground.is_valid():
		builder.add_problem("kit bridge '%s': no ground is handed in" % piece_name)
		return 0
	_grade = rad_to_deg(atan2(absf(to.y - from.y), maxf(length, EPS)))
	if _grade > k.bridge_grade_max + EPS:
		builder.add_problem("kit bridge '%s': its deck is %.2f degrees steep, over %.2f"
				% [piece_name, _grade, k.bridge_grade_max])
		return 0
	var n: int = _spans_for(length)
	var s: float = length / n
	var pw: float = k.pier_width
	var r: float = (s - pw) * 0.5
	if width <= 0.0 or r <= 4.0 * _ring_knobs.bevel + k.ring_depth:
		builder.add_problem("kit bridge '%s': %.2f m long, %.2f m wide; a span of %.2f m is too short for its ring"
				% [piece_name, length, width, s])
		return 0
	if broken >= n:
		builder.add_problem("kit bridge '%s': span %d is broken, and it has %d" % [piece_name, broken, n])
		return 0
	_span = s
	var dir: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z).normalized()
	var axes: Basis = Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
	var origin: Vector3 = Vector3(from.x, 0.0, from.z)
	var place: Callable = func(p: Vector3) -> Vector3: return frame * (origin + axes * p)
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var stones: PlaceKitStones = PlaceKitStones.new(builder, shader, place, frame.basis * axes, k.bevel)
	var half: float = width * 0.5 + k.parapet_thick
	var depth: float = k.ring_depth
	var deck: Callable = func(u: float) -> float: return lerpf(from.y, to.y, u / length)
	_spring = minf(from.y, to.y) - k.deck_thick - k.spandrel_crown - (r + depth + _ring_knobs.keystone_rise_min)
	var key_top: float = _spring + r + depth + _ring_knobs.keystone_rise_min
	var arch: PlaceKitArch = PlaceKitArch.new(_ring_knobs, _budgets)
	var total: int = 0
	var supports: PackedInt32Array = PackedInt32Array()
	for i: int in n + 1:
		supports.append(_support(stones, place, ground, frame, i, n, s, half + k.pier_proud))
	for i: int in n:
		var made: int = supports[i] + (supports[n] if i == n - 1 else 0)
		if i != broken:
			var u0: float = i * s
			var u1: float = u0 + s
			var c: float = u0 + s * 0.5
			var ring: PlaceKitArch.Ring = arch.plan(2.0 * r, depth, _spring, key_top,
					PlaceKitDraws.new(builder.seed_for(StringName("%s/span_%d" % [piece_name, i]))))
			var at_c: Callable = func(p: Vector3) -> Vector3: return place.call(p + Vector3(c, 0.0, 0.0))
			var ring_stones: PlaceKitStones = PlaceKitStones.new(builder, shader, at_c, frame.basis * axes,
					_ring_knobs.bevel)
			made += PlaceKitArch.lay_ring(builder, ring_stones, ring, 2.0 * half, &"", &"")
			var spandrel: PackedVector2Array = PackedVector2Array([Vector2(u0, deck.call(u0) - k.deck_thick),
					Vector2(u0, _spring)])
			for p: Vector2 in ring.left_edge():
				spandrel.append(Vector2(c + p.x, p.y))
			var right: PackedVector2Array = ring.right_edge()
			for j: int in range(right.size() - 1, -1, -1):
				spandrel.append(Vector2(c + right[j].x, right[j].y))
			spandrel.append(Vector2(u1, _spring))
			spandrel.append(Vector2(u1, deck.call(u1) - k.deck_thick))
			made += stones.prism(spandrel, -half, half, 0)
			made += stones.prism(PackedVector2Array([Vector2(u0, deck.call(u0) - k.deck_thick),
					Vector2(u1, deck.call(u1) - k.deck_thick), Vector2(u1, deck.call(u1)), Vector2(u0, deck.call(u0))]),
					-half - k.deck_proud, half + k.deck_proud, 0)
			var count: int = maxi(1, ceili(s / k.parapet_stone - EPS))
			for j: int in count:
				var a: float = u0 + s * j / count
				var b: float = u0 + s * (j + 1) / count
				var outline: PackedVector2Array = PackedVector2Array([Vector2(a, deck.call(a)), Vector2(b, deck.call(b)),
						Vector2(b, deck.call(b) + k.parapet_height), Vector2(a, deck.call(a) + k.parapet_height)])
				made += stones.prism(outline, half - k.parapet_thick, half, 0)
				made += stones.prism(outline, -half, -half + k.parapet_thick, 0)
		else:
			_gap = PackedVector3Array([place.call(Vector3(i * s, deck.call(i * s), 0.0)),
					place.call(Vector3((i + 1) * s, deck.call((i + 1) * s), 0.0))])
		_span_counts.append(made)
		total += made
		var most: int = _budgets.limit(KIND, 1.0)
		if most >= 0 and made > most:
			builder.add_problem("kit %s '%s' span %d: %d triangles, over its budget of %d" % [KIND, piece_name,
					i, made, most])
	return total


# Lays support `i` of `n` (an abutment at each end, a pier between), `across` metres either side of
# the middle line, from its foot under the ground to the springing; nothing when the ground there
# stands at the springing or above. Returns its triangles.
func _support(stones: PlaceKitStones, place: Callable, ground: Callable, frame: Transform3D, i: int,
		n: int, s: float, across: float) -> int:
	var k: PlaceKitBridgeKnobs = _knobs
	var half: float = k.pier_width * 0.5
	var u0: float = 0.0 if i == 0 else i * s - half
	var u1: float = n * s if i == n else i * s + half
	var corners: PackedVector3Array = PackedVector3Array()
	var lowest: float = INF
	for corner: Vector2 in [Vector2(u0, -across), Vector2(u1, -across), Vector2(u1, across), Vector2(u0, across)]:
		var at: Vector3 = place.call(Vector3(corner.x, 0.0, corner.y))
		lowest = minf(lowest, float(ground.call(at.x, at.z)) - frame.origin.y)
		corners.append(at)
	if lowest >= _spring - EPS:
		return 0
	var foot: float = lowest - k.pier_sink
	for j: int in corners.size():
		corners[j].y = foot + frame.origin.y
	_piers.append(corners)
	var courses: int = maxi(1, ceili((_spring - foot) / k.pier_course - EPS))
	var made: int = 0
	for j: int in courses:
		var y0: float = lerpf(foot, _spring, float(j) / courses)
		var y1: float = lerpf(foot, _spring, float(j + 1) / courses)
		made += stones.prism(PackedVector2Array([Vector2(u0, y0), Vector2(u1, y0), Vector2(u1, y1), Vector2(u0, y1)]),
				-across, across, 0)
	return made


# The bridge's length in plan, metres.
func _length(params: Dictionary) -> float:
	var from: Vector3 = params.get("from", Vector3.ZERO)
	var to: Vector3 = params.get("to", Vector3.ZERO)
	return Vector2(to.x - from.x, to.z - from.z).length()


# The fewest equal spans no longer than `span_max` over `length`.
func _spans_for(length: float) -> int:
	return maxi(1, ceili(length / _knobs.span_max - EPS))
