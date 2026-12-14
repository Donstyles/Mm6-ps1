## A place's layers and joins as its script declares them (ADR-0001 Amendment 2026-12-14 (b),
## "Layers and joins"; place pipeline story 020): `builder.layer(name, floor_y)` and
## `builder.join(kind, mark_a, mark_b)`. Data only: `PlaceBuilder` records into it and draws a
## ladder from `ladder_pieces`; `PlaceRouteGraph` reads it at the bake. It names neither, so no
## class-name loop forms (tests/README.md).
##
## **A layer** is a name and a floor height. A polygon of walkable floor belongs to the highest
## layer whose `floor_y` is at most `LAYER_SLACK` above it (the lowest layer when it is under them
## all). A layer with `opens_from` (a part id) is **sealed**: it need not be reached from the arrival
## until that part is open.
##
## **A join** is one of `KINDS` between two layout marks; see `JoinInfo` for what each kind means.
## A `lift` or `far_side_gate` names its part; no other kind may. A `far_side_gate`'s `mark_a` is
## the far side (it opens from there), its `mark_b` the near side.
##
## Example:
## [codeblock]
## var layers := PlaceLayers.new()
## layers.add_layer(&"crypt", -6.0, &"")
## layers.add_join(&"stairs", &"crypt_foot", &"crypt_head", foot, head, &"")
## [/codeblock]
class_name PlaceLayers
extends RefCounted

## Every join kind.
const KINDS: Array[StringName] = [&"stairs", &"shaft", &"lift", &"drop", &"ladder", &"far_side_gate", &"shortcut"]
## The kinds that are a part, named by the join.
const PART_KINDS: Array[StringName] = [&"lift", &"far_side_gate"]
## The kinds walked on the navigation itself: both ends on one stretch of walkable floor.
const WALKED_KINDS: Array[StringName] = [&"stairs", &"shortcut"]
## The kinds fallen down, one way, within the safe fall.
const FALL_KINDS: Array[StringName] = [&"drop", &"shaft"]
## How far below a layer's floor a polygon may lie and still be on it, in metres (the rule-25
## mesh stands up to 0.25 m over the floor; a worn floor dips).
const LAYER_SLACK: float = 0.5
## A ladder's look until the architecture kit has one (stand-in figures, not tuning): its width
## between rail centres, each rail's half-size across, the rungs' spacing and half-thickness, and
## the shader. It is drawn only (`LADDER_SOLID` false): nothing climbs it until Party movement has a
## climb rule (lead ruling 1), so the walker never catches on its rungs.
const LADDER_WIDTH: float = 0.5
const LADDER_RAIL: float = 0.035
const LADDER_RUNG_STEP: float = 0.3
const LADDER_RUNG: float = 0.02
const LADDER_SHADER: StringName = &"spatial_env_baked"
const LADDER_SOLID: bool = false
## The kind of the placement a ladder leaves for a later climb rule.
const CLIMB_KIND: StringName = &"climb"

## The layers' names, floors and the part each sealed one opens from (`&""` when not sealed), in
## the script's order.
var names: Array[StringName] = []
var floors: PackedFloat64Array = PackedFloat64Array()
var opens_from: Array[StringName] = []
## The joins, in the script's order; the bake fills their layers, way and fall.
var joins: Array[JoinInfo] = []


## Adds layer `layer_name` with floor height `floor_y`, sealed until part `opens` is open when it
## is not empty. Returns the fault, or "" when it is accepted.
func add_layer(layer_name: StringName, floor_y: float, opens: StringName) -> String:
	if layer_name == &"":
		return "a layer with no name"
	if names.has(layer_name):
		return "layer '%s' is declared twice" % layer_name
	if not is_finite(floor_y):
		return "layer '%s' has no floor height" % layer_name
	for i: int in floors.size():
		if absf(floors[i] - floor_y) < LAYER_SLACK:
			return "layer '%s' at %.2f m is within %s m of layer '%s' at %.2f m" % [layer_name, floor_y, LAYER_SLACK,
					names[i], floors[i]]
	names.append(layer_name)
	floors.append(floor_y)
	opens_from.append(opens)
	return ""


## Adds a join of `kind` from mark `mark_a` (standing at `a`) to mark `mark_b` (at `b`), with
## `part` for a lift or a far-side gate. Returns the fault, or "" when it is accepted.
func add_join(kind: StringName, mark_a: StringName, mark_b: StringName, a: Transform3D, b: Transform3D,
		part: StringName) -> String:
	if not KINDS.has(kind):
		return "join kind '%s' is not one of %s" % [kind, ", ".join(PackedStringArray(KINDS))]
	if mark_a == mark_b:
		return "a %s joins mark '%s' to itself" % [kind, mark_a]
	if PART_KINDS.has(kind) and part == &"":
		return "a %s names no part" % kind
	if not PART_KINDS.has(kind) and part != &"":
		return "a %s is not a part, yet names part '%s'" % [kind, part]
	var join: JoinInfo = JoinInfo.new()
	join.kind = kind
	join.mark_a = mark_a
	join.mark_b = mark_b
	join.part = part
	join.a = a.origin
	join.b = b.origin
	joins.append(join)
	return ""


## Returns the number of layers.
func count() -> int:
	return names.size()


## Returns the index of the layer a floor at height `y` belongs to: the highest whose floor is at
## most `LAYER_SLACK` above it, else the lowest; -1 when no layer is declared.
func layer_at(y: float) -> int:
	var best: int = -1
	var lowest: int = -1
	for i: int in floors.size():
		if lowest < 0 or floors[i] < floors[lowest]:
			lowest = i
		if floors[i] <= y + LAYER_SLACK and (best < 0 or floors[i] > floors[best]):
			best = i
	return best if best >= 0 else lowest


## Returns each part id a join or a sealed layer names, with what named it, for the builder's
## check: `[[part, "join #n kind" or "layer 'name'"], ...]`, in the script's order.
func parts_named() -> Array:
	var out: Array = []
	for i: int in joins.size():
		if joins[i].part != &"":
			out.append([joins[i].part, "join #%d %s" % [i + 1, joins[i].kind]])
	for i: int in names.size():
		if opens_from[i] != &"":
			out.append([opens_from[i], "layer '%s'" % names[i]])
	return out


## Fills `frames` and `halves` with a ladder's pieces from `foot` up to `head`: two rails and a rung
## every `LADDER_RUNG_STEP`, each a box of half-size `halves[i]` under `frames[i]`. The rails stand
## either side along `foot`'s x axis (made square to the ladder's line). Nothing for a ladder of
## no length.
static func ladder_pieces(foot: Transform3D, head: Vector3, frames: Array[Transform3D], halves: PackedVector3Array) -> void:
	frames.clear()
	halves.clear()
	var line: Vector3 = head - foot.origin
	var length: float = line.length()
	if length < LADDER_RUNG_STEP:
		return
	var up: Vector3 = line / length
	var side: Vector3 = foot.basis.x - up * foot.basis.x.dot(up)
	if side.length_squared() < 1e-6:
		side = Vector3.RIGHT - up * up.x
	side = side.normalized()
	var out: Vector3 = side.cross(up).normalized()
	var basis: Basis = Basis(side, up, out)
	for sign: float in [-1.0, 1.0]:
		frames.append(Transform3D(basis, foot.origin + line * 0.5 + side * (sign * LADDER_WIDTH * 0.5)))
		halves.append(Vector3(LADDER_RAIL, length * 0.5, LADDER_RAIL))
	var rungs: int = int(floorf(length / LADDER_RUNG_STEP))
	for n: int in range(1, rungs + 1):
		var along: float = n * LADDER_RUNG_STEP
		if along > length - LADDER_RUNG:
			break
		frames.append(Transform3D(basis, foot.origin + up * along))
		halves.append(Vector3(LADDER_WIDTH * 0.5, LADDER_RUNG, LADDER_RUNG))
