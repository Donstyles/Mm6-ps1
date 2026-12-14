## The Loading sheet (interface kit story 044; Game flow's stand-in for system 35's Loading screen;
## Interface foundation rules 10, 11, 19 and 20; ADR-0011 Decisions 1 and 6): a sheet bound to the
## Loading mode. Its ground is the kit's table top over the whole canvas, so the world is never seen
## while it is shown (rule 10); on it one status line, "Loading" (`loading.working`), in the middle
## of the sheet frame, which takes focus and cannot act (rule 11: a screen needs one piece that takes
## focus; it is also what a screen reader says while the game loads); and the kit's working mark at
## the sheet frame's lower right, `edge_margin` in (pattern library, Working Mark, P7). The kit turns
## the mark on the interface clock while the sheet is shown, with the world Stopped and with motion
## off. Only the line settles on arrival (`arrival_path`), so the ground and the mark are in place
## on the first frame. Its owner, `LoadingOwner`, instantiates it once, calls `setup(parts)` before
## `add_child` and lends it to the kit. A screen emits no signal and connects nothing.
##
## Example:
## [codeblock]
## var root: LoadingScreen = LoadingOwner.SCENE.instantiate() as LoadingScreen
## root.setup(parts)
## var handle: ScreenHandle = kit.screens().define(LoadingScreen.definition(), root, asker)
## [/codeblock]
@tool
class_name LoadingScreen
extends KitScreen

## The screen's id and the mode it is bound to.
const SCREEN_ID: StringName = &"loading"
## The one line, where focus starts (rule 14).
const LINE_ID: StringName = &"working_line"
## The working mark's piece id.
const MARK_ID: StringName = &"working_mark"
const _TABLE_PATH: NodePath = ^"Table"
const _MARK_PATH: NodePath = ^"Mark"
const _MARK_KIND: StringName = &"working_mark"


## Rule 19's definition of the Loading sheet: mode `loading`, a sheet, focus first on the line, and
## `back` does nothing at its last level (a base screen). Unsealed: `Screens.define` seals it.
static func definition() -> ScreenDef:
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = SCREEN_ID
	def.mode_id = &"loading"
	def.form = ScreenDef.Form.SHEET
	def.first_piece = LINE_ID
	def.back_at_last = ScreenDef.BACK_NOTHING
	def.secondary = &""
	def.remember_focus = false
	return def


## Before `add_child`: hands `parts` to the root and every piece of the scene.
func setup(parts: KitParts) -> void:
	setup_pieces(parts)


## Every text key the screen shows, in tree order.
func text_keys() -> Array[StringName]:
	var keys: Array[StringName] = []
	_keys_below(self, keys)
	return keys


## The table fills the whole canvas the kit gave the sheet; the mark sits in the sheet frame's lower
## right, `edge_margin` in from its right and bottom edges, at the size of its look row; the line is
## placed against the sheet frame by its `place_u`.
func lay_out(parent_origin_u: Vector2) -> void:
	var table: KitPiece = get_node_or_null(_TABLE_PATH) as KitPiece
	if table != null:
		table.place_u = Rect2(Vector2.ZERO, place_u.size)
	var mark: KitPiece = get_node_or_null(_MARK_PATH) as KitPiece
	if mark != null and _parts != null and _parts.units != null and _parts.look != null:
		var row: KitLookEntry = _parts.look.entry(_MARK_KIND, Look.REST)
		var mark_size: Vector2 = row.size_u if row != null and row.size_u.x > 0.0 else mark.place_u.size
		var margin: float = _parts.units.knobs().edge_margin
		var frame_size: Vector2 = Vector2(UiFormulas.FRAME_W, UiFormulas.FRAME_H)
		mark.place_u = Rect2(frame_size - Vector2(margin, margin) - mark_size, mark_size)
	super.lay_out(parent_origin_u)


func _keys_below(node: Node, out: Array[StringName]) -> void:
	for child: Node in node.get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null and piece.text_key != &"" and not out.has(piece.text_key):
			out.append(piece.text_key)
		_keys_below(child, out)
