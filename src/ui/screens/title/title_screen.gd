## The title screen (title-screen stories 002 and 003; ADR-0011 Decision 6): a sheet bound to the
## Title mode, with the game's name and three entries, "new game", "load" and "quit", in that order.
## "New game" and "load" have nothing behind them yet, so they are Unavailable with a reason key and
## keep their place and focus (Interface foundation rule 8). Its owner, `TitleOwner`, instantiates
## it once, calls `setup(parts)` before `add_child` and lends it to the kit. The look is the kit's
## stand-in look (story 004 brings the art bible's). A screen emits no signal and connects nothing.
##
## Example:
## [codeblock]
## var root: TitleScreen = TitleOwner.SCENE.instantiate() as TitleScreen
## root.setup(parts)
## var handle: ScreenHandle = kit.screens().define(TitleScreen.definition(), root, asker)
## [/codeblock]
@tool
class_name TitleScreen
extends KitScreen

## The entry focus starts on (rule 14).
const FIRST_ENTRY: StringName = &"new_game"
## The entries, top to bottom.
const ENTRIES: Array[StringName] = [&"new_game", &"load", &"quit"]
## The entries with nothing behind them yet, and the `title.*` key of each one's reason.
const UNAVAILABLE: Dictionary[StringName, StringName] = {
	&"new_game": &"title.new_game.unavailable",
	&"load": &"title.load.unavailable",
}
const _TABLE_PATH: NodePath = ^"Table"


## Rule 19's definition of the title: mode `title`, a sheet, focus first on "new game", and `back`
## does nothing at its last level (a base screen). Unsealed: `Screens.define` seals it.
static func definition() -> ScreenDef:
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = &"title"
	def.mode_id = &"title"
	def.form = ScreenDef.Form.SHEET
	def.first_piece = FIRST_ENTRY
	def.back_at_last = ScreenDef.BACK_NOTHING
	def.secondary = &""
	def.remember_focus = false
	return def


## Before `add_child`: hands `parts` to the root and every piece of the scene, then marks the
## entries with nothing behind them Unavailable with their reasons.
func setup(parts: KitParts) -> void:
	setup_pieces(parts)
	for entry: StringName in UNAVAILABLE:
		var piece: KitPiece = Screens.find_piece(self, entry)
		if piece != null:
			piece.set_unavailable(true, UNAVAILABLE[entry])


## The reason key of `entry` while it is Unavailable, else `&""`.
func reason_key_of(entry: StringName) -> StringName:
	var piece: KitPiece = Screens.find_piece(self, entry)
	if piece == null or not piece.is_unavailable():
		return &""
	return UNAVAILABLE.get(entry, &"")


## Every text key the screen shows: each piece's words and each reason, in tree order.
func text_keys() -> Array[StringName]:
	var keys: Array[StringName] = []
	_keys_below(self, keys)
	for entry: StringName in UNAVAILABLE:
		if not keys.has(UNAVAILABLE[entry]):
			keys.append(UNAVAILABLE[entry])
	return keys


## The table fills the whole canvas the kit gave the sheet; the rest is placed against the sheet
## frame by its `place_u`.
func lay_out(parent_origin_u: Vector2) -> void:
	var table: KitPiece = get_node_or_null(_TABLE_PATH) as KitPiece
	if table != null:
		table.place_u = Rect2(Vector2.ZERO, place_u.size)
	super.lay_out(parent_origin_u)


## `confirm` on an Unavailable entry is the screen's: refused, nothing is asked of Game flow and no
## mode changes. The refusal cue is the kit's (kit story 015). Everything else is the kit's.
func _act(action: StringName, piece: KitPiece, _event: ActionEvent) -> bool:
	return action == &"confirm" and piece != null and piece.is_unavailable()


func _keys_below(node: Node, out: Array[StringName]) -> void:
	for child: Node in node.get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null and piece.text_key != &"" and not out.has(piece.text_key):
			out.append(piece.text_key)
		_keys_below(child, out)
