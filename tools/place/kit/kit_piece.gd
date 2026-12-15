## The contract every architecture kit piece is built through (place pipeline story 041):
## `build(builder, frame, params, detail, piece_name)`. A piece is laid by the place builder's own
## shape calls (story 003), never by writing triangles round it (lead ruling 3); its chance comes
## from `builder.seed_for` on names under `piece_name`. After it is built, its triangles are held to
## its kind's budget (`PlaceKitBudgets`, `place_kit_budgets.json`) at NEAR detail; a piece over it adds a
## line naming the piece and its count to `builder.check()`, so the bake fails by it.
##
## `frame` places the piece: its origin and axes in the place's space. Scale-givers (the door, the
## stair, the fence, the cart and the well; art bible Section 6) are never scaled (story 036).
##
## `detail` is NEAR or FAR (story 038). Until story 038 defines far forms, FAR builds the NEAR form
## (lead ruling 2).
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

var _budgets: PlaceKitBudgets = null
var _last_count: int = 0


## Makes a piece held to `budgets`.
func _init(budgets: PlaceKitBudgets) -> void:
	_budgets = budgets


## Builds the piece named `piece_name` with `builder`, placed by `frame`, sized by `params`, at
## `detail`; then holds it to its budget at NEAR. Returns how many triangles it made.
func build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, detail: Detail,
		piece_name: StringName) -> int:
	var made: int = _build(builder, frame, params, detail, piece_name)
	_last_count = made
	if detail == Detail.NEAR and made > 0:
		var line: String = _budgets.over(kind(), piece_name, made, measure(params))
		if line != "":
			builder.add_problem(line)
	return made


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
