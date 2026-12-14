## The Loading sheet (interface kit story 044; Game flow's stand-in for system 35's Loading screen;
## Interface foundation rules 10, 11, 19 and 20; ADR-0011 Decisions 1 and 6): a sheet bound to the
## Loading mode. Its ground is the kit's table top over the whole canvas, so the world is never seen
## while it is shown (rule 10); on it a slip of vellum (`Slip`, a `KitPlate` of look kind `plate`)
## in the middle of the sheet frame, because read lettering sits on vellum and never on the oak
## (rule 7, amended 2026-12-14; story 046); on the slip one status line, "Loading"
## (`loading.working`), which takes focus, cannot act and is drawn as at Rest, with no brass hand
## (rules 6, 7 and 11: a screen needs one piece that takes focus; it is also what a screen reader
## says while the game loads); and the kit's working mark at the sheet frame's lower right,
## `edge_margin` in (pattern library, Working Mark, P7). The slip is as wide as the scene sets it,
## grown to fit the words of the language shown, and never wider than `slip_cap_w_u`. The kit turns
## the mark on the interface clock while the sheet is shown, with the world Stopped and with motion
## off. Only the slip and its line settle on arrival (`arrival_path`), so the ground and the mark
## are in place on the first frame. Its owner, `LoadingOwner`, instantiates it once, calls `setup(parts)` before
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
## The vellum slip the line lies on.
const SLIP_ID: StringName = &"slip"
const _TABLE_PATH: NodePath = ^"Table"
const _SLIP_PATH: NodePath = ^"Slip"
const _LINE_PATH: NodePath = ^"Slip/WorkingLine"
const _MARK_PATH: NodePath = ^"Mark"
const _MARK_KIND: StringName = &"working_mark"

## The widest the slip grows to fit its words, in units (story 044's line width); longer words end
## in an ellipsis (rule 37).
@export var slip_cap_w_u: float = 280.0

# The slip's and the line's rects as the scene sets them, taken at the first lay out: the least
# size, and the middle the slip stays centred on.
var _slip_base_u: Rect2 = Rect2()
var _line_base_u: Rect2 = Rect2()
var _bases_taken: bool = false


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
## right, `edge_margin` in from its right and bottom edges, at the size of its look row; the slip
## and its line are placed against the sheet frame by their `place_u`, then widened about the
## slip's middle to fit the line's words (`fit_slip`).
func lay_out(parent_origin_u: Vector2) -> void:
	_lay_out_once(parent_origin_u)
	if fit_slip():
		super.lay_out(parent_origin_u)


## Widens the slip and its line about the slip's middle so the line's words fit in full at the
## last lay out, never narrower than the scene sets them and the slip never wider than
## `slip_cap_w_u`. True when a rect changed (the caller lays out again).
func fit_slip() -> bool:
	var slip: KitPiece = get_node_or_null(_SLIP_PATH) as KitPiece
	var line: KitLettered = get_node_or_null(_LINE_PATH) as KitLettered
	if slip == null or line == null or not _bases_taken or _parts == null or _parts.units == null:
		return false
	var ui_scale: float = _parts.units.ui_scale()
	var row: KitLookEntry = line.entry_now()
	if ui_scale <= 0.0 or row == null:
		return false
	# One unit over the words' own width, so the edge rounding of Decision 2 never trims them.
	var words_u: float = ceilf(line.full_width_px() / ui_scale) + 1.0 + row.margins_u.x + row.margins_u.z
	var inset_w: float = _slip_base_u.size.x - _line_base_u.size.x
	var slip_w: float = minf(slip_cap_w_u, maxf(_slip_base_u.size.x, words_u + inset_w))
	var line_w: float = maxf(0.0, slip_w - inset_w)
	var slip_x: float = _slip_base_u.get_center().x - slip_w * 0.5
	var slip_rect: Rect2 = Rect2(slip_x, _slip_base_u.position.y, slip_w, _slip_base_u.size.y)
	var line_rect: Rect2 = Rect2(slip_x + (_line_base_u.position.x - _slip_base_u.position.x),
			_line_base_u.position.y, line_w, _line_base_u.size.y)
	if slip_rect == slip.place_u and line_rect == line.place_u:
		return false
	slip.place_u = slip_rect
	line.place_u = line_rect
	return true


# One lay out with the slip and its line at the scene's rects.
func _lay_out_once(parent_origin_u: Vector2) -> void:
	var slip: KitPiece = get_node_or_null(_SLIP_PATH) as KitPiece
	var line: KitPiece = get_node_or_null(_LINE_PATH) as KitPiece
	if slip != null and line != null:
		if not _bases_taken:
			_slip_base_u = slip.place_u
			_line_base_u = line.place_u
			_bases_taken = true
		slip.place_u = _slip_base_u
		line.place_u = _line_base_u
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
