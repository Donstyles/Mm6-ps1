## The kit's rampart (place pipeline story 044): a curtain wall with a walkway along its top behind a
## crenellated parapet, built of the house wall's coursed rubble (`PlaceKitRubbleWall`, lead ruling
## 2), since coursed ashlar cannot meet the rampart's 800 triangles per 10 m.
##
## The rampart follows `line`, the foot of its outer face: level points, its inside on the left of
## travel, each corner a right angle. Each straight run is two rubble walls: the outer wall, the
## parapet's thickness through, from the foot to the parapet's top; and the inner wall, the walkway's
## width through, from the foot to the walkway, its face looking inward and its top the walkway. At a
## corner one wall of each layer runs through and the other butts on it, so every face meets its
## neighbour's at the corner with no gap and no two faces on one another (a corner turning toward the
## inside lays dressed corner stones on the outer face, one turning away lays them on the inner face).
## Merlons stand on the parapet, flush with its leaning face (`PlaceKitRubbleWall.push`), alternating
## with crenels along each run from a merlon at its start to one at its end: `merlon_width` and
## `crenel_width` stretched alike by at most `crenel_fit`, or the run is refused. Every figure is a
## field of the `rampart` group of `place_kit_tower_knobs.json`; the rubble's are the `wall` group of
## `place_kit_house_knobs.json`. Its budget row is `rampart`, measured in tens of metres of `line`.
##
## `params`: `line` (a `PackedVector3Array` or an array of `Vector3`, at least two points); `height`,
## the walkway over the foot (metres); `walk_width` (default `walk_width` from data, refused under
## `walk_width_min`, lead ruling 8); `shader` (default `DEFAULT_SHADER`). Numbers drawn come from
## `seed_for` on `<piece_name>/outer_courses`, `<piece_name>/inner_courses` and each wall's own names.
##
## Example:
## ```
## var rampart := PlaceKitRampart.new(house_knobs, tower_knobs, budgets)
## rampart.build(builder, Transform3D.IDENTITY, {"line": PackedVector3Array([Vector3(0, 0, 10),
##		Vector3(8.4, 0, 10), Vector3(8.4, 0, 1)]), "height": 6.0}, PlaceKitPiece.Detail.NEAR, &"curtain")
## ```
class_name PlaceKitRampart
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"rampart"
## The metres in one unit of the rampart's budget.
const UNIT: float = 10.0
## The tolerance on a position, metres, and on a corner's right angle (as a cosine).
const EPS: float = 1e-4
## A corner turning toward the inside (convex outside) or away from it (concave outside), or none.
enum Turn { NONE, IN, AWAY }

## One straight run of the rampart last built, along its outer face's foot.
class Run:
	extends RefCounted
	## The run's start on `line`.
	var from: Vector3 = Vector3.ZERO
	## The run's unit direction along `line`.
	var along: Vector3 = Vector3.ZERO
	## The outward horizontal unit normal of its outer face.
	var out: Vector3 = Vector3.ZERO
	## The run's length on `line`, metres.
	var length: float = 0.0
	## Each merlon's start and end, metres along the run from `from`, in pairs.
	var merlons: PackedFloat64Array = PackedFloat64Array()
	## The stretch on `merlon_width` and `crenel_width` that fits the run.
	var stretch: float = 1.0

var _house: PlaceKitHouseKnobs = null
var _knobs: PlaceKitTowerKnobs = null
var _runs: Array[Run] = []
var _walk_y: float = 0.0
var _walk_width: float = 0.0


## Makes a rampart of the house wall's rubble (`house`), sized by `knobs` and held to `budgets`.
func _init(house: PlaceKitHouseKnobs, knobs: PlaceKitTowerKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_house = house
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the tens of metres of `line` in `params`.
func measure(params: Dictionary) -> float:
	var points: PackedVector3Array = _points(params.get("line", []))
	var total: float = 0.0
	for i: int in range(1, points.size()):
		total += points[i].distance_to(points[i - 1])
	return total / UNIT


## Returns the runs of the rampart last built, in order along its line.
func runs() -> Array[Run]:
	return _runs.duplicate()


## Returns the height of the walkway of the rampart last built, in the place's space.
func walk_y() -> float:
	return _walk_y


## Returns the walkway width the rampart last built was asked for (each inner face's lean only
## widens it).
func walk_width() -> float:
	return _walk_width


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, detail: Detail,
		piece_name: StringName) -> int:
	_runs.clear()
	var head: String = "kit rampart '%s':" % piece_name
	var points: PackedVector3Array = _points(params.get("line", []))
	var height: float = float(params.get("height", 0.0))
	var walk: float = float(params.get("walk_width", _r(&"walk_width")))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	if points.size() < 2 or height <= 0.0:
		builder.add_problem("%s a rampart needs a line of two points or more and a height over 0" % head)
		return 0
	if walk < _r(&"walk_width_min") - EPS:
		builder.add_problem("%s its walkway is %.2f m wide, under 'walk_width_min' %.2f m" % [head, walk,
				_r(&"walk_width_min")])
		return 0
	for i: int in points.size():
		points[i] = frame * points[i]
	var turns: Array[int] = [Turn.NONE]
	var refusal: String = _plan(points, turns)
	if refusal != "":
		builder.add_problem("%s %s" % [head, refusal])
		return 0
	var pt: float = _r(&"parapet_thick")
	var through: float = pt + walk
	var top: float = height + _r(&"parapet_height")
	var spans: Array[PackedFloat64Array] = []
	for i: int in points.size() - 1:
		var length: float = points[i].distance_to(points[i + 1])
		var o0: float = pt if turns[i] == Turn.IN else 0.0
		var o1: float = length + (pt if turns[i + 1] == Turn.AWAY else 0.0)
		var i0: float = _shift(turns[i], pt, -pt)
		var i1: float = length + _shift(turns[i + 1], -through, through)
		if i1 - i0 <= EPS:
			builder.add_problem("%s run %d is %.2f m, too short for its corners" % [head, i, length])
			return 0
		var run: Run = Run.new()
		run.from = points[i]
		run.along = (points[i + 1] - points[i]).normalized()
		run.out = run.along.cross(Vector3.UP)
		run.length = length
		refusal = _crenels(run, o0, o1)
		if refusal != "":
			builder.add_problem("%s run %d: %s" % [head, i, refusal])
			_runs.clear()
			return 0
		_runs.append(run)
		spans.append(PackedFloat64Array([o0, o1, i0, i1]))
	_walk_y = points[0].y + height
	_walk_width = walk
	var outer_courses: PackedFloat64Array = PlaceKitRubbleWall.courses(top, _w(&"course_min"), _w(&"course_max"),
			PlaceKitDraws.new(builder.seed_for(StringName("%s/outer_courses" % piece_name))))
	var inner_courses: PackedFloat64Array = PlaceKitRubbleWall.courses(height, _w(&"course_min"), _w(&"course_max"),
			PlaceKitDraws.new(builder.seed_for(StringName("%s/inner_courses" % piece_name))))
	var made: int = 0
	for i: int in _runs.size():
		var run: Run = _runs[i]
		var s: PackedFloat64Array = spans[i]
		var outer: PlaceKitRubbleWall = PlaceKitRubbleWall.new(_house, _budgets)
		var outer_frame: Transform3D = Transform3D(Basis(run.along, Vector3.UP, run.out),
				run.from + run.along * s[0] - run.out * (pt * 0.5))
		var back_to: float = (run.length - pt if turns[i + 1] == Turn.IN else s[1]) - s[0]
		made += outer.build(builder, outer_frame, {"length": s[1] - s[0], "height": top, "thick": pt,
				"courses": outer_courses, "back_to": back_to, "quoin_end": turns[i + 1] == Turn.IN, "shader": shader},
				detail, StringName("%s/run%d/outer" % [piece_name, i]))
		for m: int in range(0, run.merlons.size(), 2):
			var a: float = run.merlons[m] - s[0]
			var b: float = run.merlons[m + 1] - s[0]
			var front: float = 0.0
			for k: int in 5:
				front = maxf(front, outer.push(lerpf(a, b, k * 0.25), top))
			made += PlaceKitIron.block(builder, shader, outer_frame, Vector3(a, top, -pt * 0.5),
					Vector3(b, top + _r(&"merlon_height"), pt * 0.5 + front), PlaceKitRubbleWall.WHOLE)
		var inner: PlaceKitRubbleWall = PlaceKitRubbleWall.new(_house, _budgets)
		var inner_frame: Transform3D = Transform3D(Basis(-run.along, Vector3.UP, -run.out),
				run.from + run.along * s[3] - run.out * (pt + walk * 0.5))
		made += inner.build(builder, inner_frame, {"length": s[3] - s[2], "height": height, "thick": walk,
				"courses": inner_courses, "back": false, "quoin_start": turns[i + 1] == Turn.AWAY, "shader": shader},
				detail, StringName("%s/run%d/inner" % [piece_name, i]))
	return made


# Reads `points`' corners into `turns` (after its first NONE, one a corner, then a NONE for the
# end). Returns "" when the line is level and every corner a right angle, else why not.
func _plan(points: PackedVector3Array, turns: Array[int]) -> String:
	for i: int in range(1, points.size()):
		var step: Vector3 = points[i] - points[i - 1]
		if absf(step.y) > EPS or step.length() <= EPS:
			return "run %d from %s is not level or has no length" % [i - 1, PlaceBuilder.point_text(points[i - 1])]
	for i: int in range(1, points.size() - 1):
		var d0: Vector3 = (points[i] - points[i - 1]).normalized()
		var d1: Vector3 = (points[i + 1] - points[i]).normalized()
		if absf(d0.dot(d1)) > EPS:
			return "the corner at %s turns by %.1f degrees; a rampart turns by right angles" % [
					PlaceBuilder.point_text(points[i]), rad_to_deg(acos(clampf(d0.dot(d1), -1.0, 1.0)))]
		turns.append(Turn.IN if d0.cross(d1).y > 0.0 else Turn.AWAY)
	turns.append(Turn.NONE)
	return ""


# Lays `run`'s merlons along its parapet from `o0` to `o1`: as many as keep the stretch nearest 1,
# from a merlon at the start to one at the end. Returns "" when the stretch is within `crenel_fit`.
func _crenels(run: Run, o0: float, o1: float) -> String:
	var merlon: float = _r(&"merlon_width")
	var crenel: float = _r(&"crenel_width")
	var span: float = o1 - o0
	var count: int = maxi(1, roundi((span + crenel) / (merlon + crenel)))
	var stretch: float = span / (count * merlon + (count - 1) * crenel)
	if absf(stretch - 1.0) > _r(&"crenel_fit") + EPS:
		return ("its parapet is %.2f m; no count of %.2f m merlons and %.2f m crenels fits it within %.0f percent"
				+ " (%d would stretch them by %.3f)") % [span, merlon, crenel, _r(&"crenel_fit") * 100.0, count, stretch]
	run.stretch = stretch
	for k: int in count:
		var a: float = o0 + k * (merlon + crenel) * stretch
		run.merlons.append(a)
		run.merlons.append(a + merlon * stretch)
	return ""


# `if_in` at a corner turning toward the inside, `if_away` at one turning away, 0 at a free end.
func _shift(turn: int, if_in: float, if_away: float) -> float:
	if turn == Turn.IN:
		return if_in
	return if_away if turn == Turn.AWAY else 0.0


# `given` as points: a `PackedVector3Array` or an array of `Vector3`.
func _points(given: Variant) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	if typeof(given) == TYPE_PACKED_VECTOR3_ARRAY:
		return (given as PackedVector3Array).duplicate()
	if typeof(given) == TYPE_ARRAY:
		for p: Variant in given:
			if typeof(p) == TYPE_VECTOR3:
				out.append(p)
	return out


func _r(field: StringName) -> float:
	return _knobs.figure(&"rampart", field)


func _w(field: StringName) -> float:
	return _house.figure(&"wall", field)
