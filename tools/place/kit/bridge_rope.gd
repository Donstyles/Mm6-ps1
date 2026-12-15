## The kit's rope-and-plank bridge (place pipeline story 045): planks hung on a catenary from `from`
## to `to`, two deck ropes under them, a rail rope each side on hangers, and a post at each end of
## each rail. Planks are closed squared prisms (`PlaceKitStones`), ropes and posts closed tubes
## (`PlaceBuilder.tube_path` with both ends capped), so the bridge welds with no crack.
##
## The deck's top at its middle line hangs `sag` metres under the straight line from `from` to
## `to` at its middle: a catenary through both ends. Planks `plank_width` wide along the curve are
## laid end to end from `from` to `to`, an odd number of them so one lies at the middle, their gaps
## even and never over `plank_gap` (so never over `plank_gap_max`: lead ruling 4, a gap the body
## stands across). Each plank lies along the curve's tangent at its middle, its top there on the
## curve, `width` across.
##
## `params`: `from`, `to` (Vector3, the deck's ends on its middle line); `sag` (default
## `rope_sag_share` of the length); `width` (default `rope_width`, refused under `rope_width_min`);
## `broken`, `{"at": <metres along the curve from from>, "length": <metres>}`: every plank meeting
## that stretch is left out and the ropes are cut there (`gap`), for a part to restore (story
## 050); `shader` (default `DEFAULT_SHADER`). `frame` moves the whole bridge and must keep up as up.
##
## Its budget row is `rope_bridge`, per ten metres of its length in plan. Refused, by a line in
## `builder.check()`: a deck under `rope_width_min` wide, no sag, a bridge shorter than two planks,
## a broken stretch not inside the deck.
##
## Example:
## ```
## var bridge := PlaceKitRopeBridge.new(bridge_knobs, budgets)
## bridge.build(builder, Transform3D.IDENTITY, {"from": Vector3(0, 20, 0), "to": Vector3(40, 20, 0),
##		"sag": 3.0}, PlaceKitPiece.Detail.NEAR, &"gully_bridge")
## ```
class_name PlaceKitRopeBridge
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"rope_bridge"
## The metres in one unit of the rope bridge's budget.
const UNIT: float = 10.0
## The straight pieces the curve's length is measured over.
const SAMPLES: int = 1024
## The tolerance on a figure, metres.
const EPS: float = 1e-4

var _knobs: PlaceKitBridgeKnobs = null
var _tops: PackedVector3Array = PackedVector3Array()
var _gap: PackedVector3Array = PackedVector3Array()
var _width: float = 0.0
# The curve of the bridge being built: its plan length, ends, catenary figure and length table.
var _length: float = 0.0
var _y0: float = 0.0
var _y1: float = 0.0
var _a: float = 0.0
var _sag: float = 0.0
var _arc: PackedFloat64Array = PackedFloat64Array()


## Makes a rope bridge laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitBridgeKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the tens of metres of the bridge's length in plan.
func measure(params: Dictionary) -> float:
	var from: Vector3 = params.get("from", Vector3.ZERO)
	var to: Vector3 = params.get("to", Vector3.ZERO)
	return Vector2(to.x - from.x, to.z - from.z).length() / UNIT


## Returns each plank of the bridge last built, in order from `from`: its top's near and far edge
## on the middle line, in place space, two points a plank.
func plank_tops() -> PackedVector3Array:
	return _tops


## Returns the broken gap of the bridge last built: the top of the last plank's far edge before it
## and of the first plank's near edge after it; empty when none is broken.
func gap() -> PackedVector3Array:
	return _gap


## Returns the deck width of the bridge last built, metres.
func width() -> float:
	return _width


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitBridgeKnobs = _knobs
	_tops = PackedVector3Array()
	_gap = PackedVector3Array()
	var from: Vector3 = params.get("from", Vector3.ZERO)
	var to: Vector3 = params.get("to", Vector3.ZERO)
	_length = Vector2(to.x - from.x, to.z - from.z).length()
	_y0 = from.y
	_y1 = to.y
	_sag = float(params.get("sag", k.rope_sag_share * _length))
	_width = float(params.get("width", k.rope_width))
	if _width < k.rope_width_min - EPS:
		builder.add_problem("kit rope bridge '%s': %.2f m wide, under %.2f m" % [piece_name, _width, k.rope_width_min])
		return 0
	if _sag <= 0.0 or _length < 2.0 * k.plank_width:
		builder.add_problem("kit rope bridge '%s': %.2f m long with %.2f m sag; it needs a sag and two planks"
				% [piece_name, _length, _sag])
		return 0
	_a = _catenary(_length * 0.5, _sag)
	_measure_arc()
	var total_arc: float = _arc[SAMPLES]
	var broken: Dictionary = params.get("broken", {})
	var cut0: float = INF
	var cut1: float = -INF
	if not broken.is_empty():
		var at: float = float(broken.get("at", 0.0))
		var half_cut: float = float(broken.get("length", 0.0)) * 0.5
		if half_cut <= 0.0 or at - half_cut <= 0.0 or at + half_cut >= total_arc:
			builder.add_problem("kit rope bridge '%s': its broken stretch %.2f m at %.2f m is not inside its %.2f m deck"
					% [piece_name, 2.0 * half_cut, at, total_arc])
			return 0
		cut0 = at - half_cut
		cut1 = at + half_cut
	var dir: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z).normalized()
	var axes: Basis = Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
	var origin: Vector3 = Vector3(from.x, 0.0, from.z)
	var place: Callable = func(p: Vector3) -> Vector3: return frame * (origin + axes * p)
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var stones: PlaceKitStones = PlaceKitStones.new(builder, shader, place, frame.basis * axes, k.plank_bevel)
	var pw: float = k.plank_width
	var count: int = ceili((total_arc + k.plank_gap) / (pw + k.plank_gap) - EPS)
	if count % 2 == 0:
		count += 1
	var gap: float = (total_arc - count * pw) / (count - 1)
	var half: float = _width * 0.5
	var made: int = 0
	var last_far: Vector3 = Vector3.ZERO
	var laid: int = 0
	for i: int in count:
		var t: float = pw * 0.5 + i * (pw + gap)
		if t + pw * 0.5 > cut0 and t - pw * 0.5 < cut1:
			continue
		var p: Vector2 = _point(t)
		var along: Vector2 = _tangent(p.x)
		var down: Vector2 = Vector2(along.y, -along.x) * k.plank_thick
		var near: Vector2 = p - along * pw * 0.5
		var far: Vector2 = p + along * pw * 0.5
		made += stones.prism(PackedVector2Array([near, far, far + down, near + down]), -half, half, 0)
		var near_at: Vector3 = place.call(Vector3(near.x, near.y, 0.0))
		if laid > 0 and t - pw * 0.5 > cut1 and _gap.is_empty():
			_gap = PackedVector3Array([last_far, near_at])
		last_far = place.call(Vector3(far.x, far.y, 0.0))
		_tops.append(near_at)
		_tops.append(last_far)
		laid += 1
		if laid % int(k.hanger_every) == 0:
			for side: float in [-1.0, 1.0]:
				var z: float = side * (half + k.rope_radius)
				made += _tube(builder, shader, place, [Vector3(p.x, p.y - k.plank_thick, z),
						Vector3(p.x, p.y + k.rail_height, z)] as Array[Vector3], k.rope_radius)
	var runs: Array[Vector2] = [Vector2(0.0, total_arc)]
	if cut1 > cut0:
		runs = [Vector2(0.0, cut0), Vector2(cut1, total_arc)]
	for run: Vector2 in runs:
		for side: float in [-1.0, 1.0]:
			var deck_rope: Array[Vector3] = []
			var rail: Array[Vector3] = []
			var steps: int = maxi(1, ceili((run.y - run.x) / k.rope_step))
			for j: int in steps + 1:
				var q: Vector2 = _point(lerpf(run.x, run.y, float(j) / steps))
				deck_rope.append(Vector3(q.x, q.y - k.plank_thick - k.rope_radius, side * (half - k.rope_inset)))
				rail.append(Vector3(q.x, q.y + k.rail_height, side * (half + k.rope_radius)))
			made += _tube(builder, shader, place, deck_rope, k.rope_radius)
			made += _tube(builder, shader, place, rail, k.rope_radius)
	for end: Vector2 in [Vector2(0.0, _y0), Vector2(_length, _y1)]:
		for side: float in [-1.0, 1.0]:
			var z: float = side * (half + k.rope_radius)
			made += _tube(builder, shader, place, [Vector3(end.x, end.y - k.post_sink, z),
					Vector3(end.x, end.y + k.rail_height + k.post_radius, z)] as Array[Vector3], k.post_radius)
	return made


# Lays a rope or post along `points` (the bridge's own space) of radius `radius`, both ends capped.
func _tube(builder: PlaceBuilder, shader: StringName, place: Callable, points: Array[Vector3],
		radius: float) -> int:
	var laid: PackedVector3Array = PackedVector3Array()
	var radii: PackedFloat32Array = PackedFloat32Array()
	for p: Vector3 in points:
		laid.append(place.call(p))
		radii.append(radius)
	return builder.tube_path(shader, laid, radii, int(_knobs.rope_sides), true, true)


# The catenary figure `a` that hangs `sag` under its ends at a half span of `h`.
static func _catenary(h: float, sag: float) -> float:
	var lo: float = h / 40.0
	var hi: float = h * 1e5
	for i: int in 200:
		var mid: float = sqrt(lo * hi)
		if mid * (cosh(h / mid) - 1.0) > sag:
			lo = mid
		else:
			hi = mid
	return sqrt(lo * hi)


# The deck's top over plan distance `u` from `from`, in the bridge's own space.
func _deck_y(u: float) -> float:
	var h: float = _length * 0.5
	return lerpf(_y0, _y1, u / _length) - _a * (cosh(h / _a) - cosh((u - h) / _a))


# The deck's direction along its curve at `u`, a unit vector in the bridge's elevation.
func _tangent(u: float) -> Vector2:
	var h: float = _length * 0.5
	return Vector2(1.0, (_y1 - _y0) / _length + sinh((u - h) / _a)).normalized()


# Fills `_arc` with the curve's length from `from` at each of `SAMPLES` + 1 even steps in plan.
func _measure_arc() -> void:
	_arc = PackedFloat64Array([0.0])
	var last: Vector2 = Vector2(0.0, _deck_y(0.0))
	for i: int in range(1, SAMPLES + 1):
		var u: float = _length * i / SAMPLES
		var p: Vector2 = Vector2(u, _deck_y(u))
		_arc.append(_arc[i - 1] + last.distance_to(p))
		last = p


# The point of the deck's top `t` metres along the curve from `from`, in the bridge's elevation.
func _point(t: float) -> Vector2:
	var i: int = clampi(_arc.bsearch(t), 1, SAMPLES)
	var share: float = (t - _arc[i - 1]) / maxf(_arc[i] - _arc[i - 1], EPS)
	var u: float = _length * (i - 1 + share) / SAMPLES
	return Vector2(u, _deck_y(u))
