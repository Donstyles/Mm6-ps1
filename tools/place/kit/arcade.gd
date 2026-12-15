## The kit's arcade (place pipeline story 042): a row of round arches on columns along a line.
##
## `params["line"]` is two points in `frame`'s space, the ground at the arcade's two ends; the
## arcade runs between them in `bays` bays, a column at each end and between every two bays. Each
## bay is the even width moved by up to `bay_spread` of it, drawn from `seed_for` on
## `<piece_name>/bays`, and the bays fill the line exactly. Each column (`PlaceKitColumn`, `radius`
## round) stands on the ground where it is, the line's height there; the abacuses are level,
## `height` over the line's higher end. Each arch (`PlaceKitArch`) springs from the two abacuses of
## its bay, its ring as deep as the abacus is half wide, so the rings of two bays meet over the
## column's axis and its soffit springs from the abacus's edge; its springing is the abacuses' top,
## and its clear height that over the ground under its crown. The arch is `thick` through (default
## the abacus's width). Columns and arches are named `<piece_name>/column_<n>` and
## `<piece_name>/bay_<n>` from 0, each held to its own budget as well as the arcade to its own.
##
## `params`: `line`, `bays`, `height`, `radius`, `thick`; `shader`; `room_front` with `room_back`,
## passed to every column and arch. Refused, by a line in `builder.check()`: no bays, a line with
## no length across the ground, or a bay too narrow for its arch.
class_name PlaceKitArcade
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"arcade"

var _knobs: PlaceKitArchKnobs = null
var _budgets_held: PlaceKitBudgets = null
var _arches: Array[PlaceKitArch] = []
var _columns: PackedVector3Array = PackedVector3Array()
var _widths: PackedFloat64Array = PackedFloat64Array()


## Makes an arcade laid by `knobs` and held, with its arches and columns, to `budgets`.
func _init(knobs: PlaceKitArchKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs
	_budgets_held = budgets


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the bays: what an arcade's budget is counted in.
func measure(params: Dictionary) -> float:
	return float(params.get("bays", 0))


## Returns where the columns of the arcade last laid stand, on the ground at their axes, in the
## place's space, from the line's start.
func last_columns() -> PackedVector3Array:
	return _columns


## Returns the bay widths of the arcade last laid, axis to axis, from the line's start.
func last_widths() -> PackedFloat64Array:
	return _widths


## Returns the arches of the arcade last laid, from the line's start.
func last_arches() -> Array[PlaceKitArch]:
	return _arches


## Declares the opening through each arch of the arcade last laid, from `room_a` on its front to
## `room_b` behind, and returns their rectangles (`PlaceKitArch.arch_opening`).
func arch_openings(room_a: StringName, room_b: StringName) -> Array[OpeningRect]:
	var out: Array[OpeningRect] = []
	for arch: PlaceKitArch in _arches:
		out.append(arch.arch_opening(room_a, room_b))
	return out


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitArchKnobs = _knobs
	var line: Array = Array(params.get("line", []))
	var bays: int = int(params.get("bays", 0))
	var height: float = float(params.get("height", 0.0))
	var radius: float = float(params.get("radius", 0.0))
	var ring: float = radius * k.abacus_share
	var thick: float = float(params.get("thick", 2.0 * ring))
	if line.size() != 2 or bays < 1:
		builder.add_problem("kit arcade '%s': needs a line of two points and at least one bay" % piece_name)
		return 0
	var start: Vector3 = line[0]
	var finish: Vector3 = line[1]
	var across: Vector3 = Vector3(finish.x - start.x, 0.0, finish.z - start.z)
	var length: float = across.length()
	if length <= 0.0 or length / bays * (1.0 - k.bay_spread) <= 2.0 * ring:
		builder.add_problem("kit arcade '%s': %.2f m in %d bays leaves no span between abacuses %.2f m wide"
				% [piece_name, length, bays, 2.0 * ring])
		return 0
	var x: Vector3 = across / length
	var axes: Basis = Basis(x, Vector3.UP, x.cross(Vector3.UP))
	var draws: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(StringName("%s/bays" % piece_name)))
	_widths = PackedFloat64Array()
	var total: float = 0.0
	for i: int in bays:
		_widths.append(length / bays * (1.0 + draws.between(-1.0, 1.0) * k.bay_spread))
		total += _widths[i]
	for i: int in bays:
		_widths[i] *= length / total
	var spring_level: float = maxf(start.y, finish.y) + height
	var shared: Dictionary = {}
	for key: String in ["shader", "room_front", "room_back"]:
		if params.has(key):
			shared[key] = params[key]
	_columns = PackedVector3Array()
	_arches = []
	var made: int = 0
	var u: float = 0.0
	for i: int in bays + 1:
		var foot: Vector3 = _ground(start, finish, x, length, u)
		_columns.append(frame * foot)
		var column_params: Dictionary = shared.duplicate()
		column_params["height"] = spring_level - foot.y
		column_params["radius"] = radius
		made += PlaceKitColumn.new(k, _budgets_held).build(builder, frame * Transform3D(axes, foot), column_params,
				detail, StringName("%s/column_%d" % [piece_name, i]))
		if i < bays:
			var middle: Vector3 = _ground(start, finish, x, length, u + _widths[i] * 0.5)
			var arch_params: Dictionary = shared.duplicate()
			arch_params["span"] = _widths[i] - 2.0 * ring
			arch_params["thick"] = thick
			arch_params["ring"] = ring
			arch_params["spring"] = spring_level - middle.y
			var arch: PlaceKitArch = PlaceKitArch.new(k, _budgets_held)
			made += arch.build(builder, frame * Transform3D(axes, middle), arch_params, detail,
					StringName("%s/bay_%d" % [piece_name, i]))
			_arches.append(arch)
			u += _widths[i]
	return made


# The ground `u` metres along the line from `start` toward `finish` (`x` the way across the ground,
# `length` its length there): the line's height at that point.
static func _ground(start: Vector3, finish: Vector3, x: Vector3, length: float, u: float) -> Vector3:
	var p: Vector3 = start + x * u
	p.y = lerpf(start.y, finish.y, clampf(u / length, 0.0, 1.0))
	return p
