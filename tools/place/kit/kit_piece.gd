## The contract every architecture kit piece is built through (place pipeline story 041):
## `build(builder, frame, params, detail, piece_name)`. A scale-giver (`scale_giver()`) handed a
## `scale`, `size`, `width`, `height` or `length` is refused by name and nothing of it is built
## (story 036 lead ruling 3). A piece is laid by the place builder's own
## shape calls (story 003), never by writing triangles round it (lead ruling 3); its chance comes
## from `builder.seed_for` on names under `piece_name`. After it is built, its triangles are held to
## its kind's budget (`PlaceKitBudgets`, `place_kit_budgets.json`) at NEAR detail; a piece over it adds a
## line naming the piece and its count to `builder.check()`, so the bake fails by it.
##
## `frame` places the piece: its origin and axes in the place's space. Scale-givers (the door, the
## stair, the fence, the cart and the well; art bible Section 6) are never scaled (story 036).
##
## `detail` is NEAR or FAR (story 038). A piece that can be a landmark (the tower and the keep) builds
## its far form at FAR (story 038, lead ruling 4: at most a tenth of the triangles, handed to
## `PlaceBuilder.far_form`); every other piece builds its NEAR form at FAR.
##
## Example:
## ```
## var wall := <a piece script>.new(wall_knobs, budgets)   # the ashlar wall, for one
## wall.build(builder, Transform3D(Basis(), corner), {"length": 12.0, "height": 3.0, "thick": 0.7},
##		PlaceKitPiece.Detail.NEAR, &"court_north")
## ```
class_name PlaceKitPiece
extends RefCounted

## How much of a piece is built: NEAR, the full form; FAR, the far form (story 038).
enum Detail { NEAR, FAR }

## The shader a piece draws with when `params` names none (ADR-0002's baked environment shader).
const DEFAULT_SHADER: StringName = &"spatial_env_baked"

## The scale-givers built by the kit (art bible Section 6; story 036 lead ruling 3), and the
## parameters none of them takes: each is built at the kingdom's one size.
const SCALE_GIVERS: Array[StringName] = [&"cart", &"well", &"crate", &"shrine", &"fence"]
const SCALE_PARAMS: Array[String] = ["scale", "size", "width", "height", "length"]
## What a refusal says of the piece.
const SCALE_REFUSAL: String = "a scale-giver is built at the kingdom's size"
## The growth states a piece may be asked for in `params["state"]` (story 048; art bible, growth
## states), and the one built when none is named.
const STATES: Array[StringName] = [&"kept", &"yielding", &"swallowed"]
const KEPT: StringName = &"kept"

var _budgets: PlaceKitBudgets = null
var _last_count: int = 0


## Makes a piece held to `budgets`.
func _init(budgets: PlaceKitBudgets) -> void:
	_budgets = budgets


## Builds the piece named `piece_name` with `builder`, placed by `frame`, sized by `params`, at
## `detail`; then holds it to its budget at NEAR. Returns how many triangles it made.
func build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, detail: Detail,
		piece_name: StringName) -> int:
	var refusal: String = scale_refusal(scale_giver(), piece_name, params)
	if refusal != "":
		builder.add_problem(refusal)
		_last_count = 0
		return 0
	var state_line: String = state_refusal(kind(), piece_name, params, takes_states())
	if state_line != "":
		builder.add_problem(state_line)
		_last_count = 0
		return 0
	var made: int = _build(builder, frame, params, detail, piece_name)
	_last_count = made
	if detail == Detail.NEAR and made > 0:
		var line: String = _budgets.over(kind(), piece_name, made, measure(params))
		if line != "":
			builder.add_problem(line)
	return made


## Returns "" when `params` may be handed to scale-giver `giver` (or `giver` is none of
## `SCALE_GIVERS`); otherwise the line that refuses piece `piece_name`, naming the giver and the
## first of `SCALE_PARAMS` it was handed. The fence, which is not built through `build`, is checked
## by the same call on its line's settings.
static func scale_refusal(giver: StringName, piece_name: StringName, params: Dictionary) -> String:
	if not SCALE_GIVERS.has(giver):
		return ""
	for key: String in SCALE_PARAMS:
		if params.has(key) or params.has(StringName(key)):
			return "kit %s '%s': it takes no '%s'; %s" % [giver, piece_name, key, SCALE_REFUSAL]
	return ""


## Returns the growth state `params` asks for: its `state`, or `KEPT` when it names none.
static func state_of(params: Dictionary) -> StringName:
	return StringName(str(params.get("state", params.get(&"state", KEPT))))


## Returns "" when piece `piece_name` of `kind_name` may be built in the state `params` asks for:
## `kept`, or any of `STATES` for a piece that takes them (`takes`). Otherwise the line that refuses
## it, naming the piece and the state (story 048 lead ruling 2), and nothing of it is built.
static func state_refusal(kind_name: StringName, piece_name: StringName, params: Dictionary, takes: bool) -> String:
	var state: StringName = state_of(params)
	if state == KEPT:
		return ""
	if not STATES.has(state):
		return "kit %s '%s': state '%s' is not one of %s" % [kind_name, piece_name, state, STATES]
	if takes:
		return ""
	return "kit %s '%s': state '%s' is not built for this piece yet; it is laid kept only" % [kind_name, piece_name, state]


## Returns true for a piece built in every one of `STATES`; the base, and every piece that does not
## say otherwise, is built `kept` only.
func takes_states() -> bool:
	return false


## Returns which of `SCALE_GIVERS` the piece is, or `&""` for a piece that is none. Each
## scale-giver says its own.
func scale_giver() -> StringName:
	return &""


## Returns the triangles the last `build` made.
func last_count() -> int:
	return _last_count


## Returns the piece's kind, a row of `place_kit_budgets.json`. Each piece says its own.
func kind() -> StringName:
	return &""


## Returns how many of its budget's units the piece sized by `params` measures. Each piece says its
## own; 1 for a kind budgeted per piece.
func measure(_params: Dictionary) -> float:
	return 1.0


## Builds the piece and returns how many triangles it made. Each piece says its own; the base
## builds nothing and says so in `builder.check()`.
func _build(builder: PlaceBuilder, _frame: Transform3D, _params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	builder.add_problem("kit '%s': the piece has no form" % piece_name)
	return 0
