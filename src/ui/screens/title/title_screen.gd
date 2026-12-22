## The title screen (title-screen stories 002 and 003; ADR-0011 Decision 6): a sheet bound to the
## Title mode, with the game's name and three entries, "new game", "load" and "quit", in that order.
## "New game" and "load" start unavailable until the host supplies a chapter and save status.
## They keep their place and focus (Interface foundation rule 8). "Quit" ends the game through the
## `GameQuit` its owner hands it (story 005; ADR-0004 amendment 2026-12-13 (A)). When it opens it
## reads rule 18's message, `top().message_key`, once from the owner's `ModeRequests` and, when set,
## posts it as one kit notice with one "OK" (story 006; ADR-0004 amendment 2026-12-13 (B)). Its
## owner, `TitleOwner`, instantiates it once, calls `setup(parts, quit, modes, notices)` before
## `add_child` and lends it
## to the kit. A campaign host supplies a chapter callback to enable the illustrated title.
##
## Example:
## [codeblock]
## var root: TitleScreen = TitleOwner.SCENE.instantiate() as TitleScreen
## root.setup(parts, game_flow.game_quit(), game_flow, kit.notices())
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
## The entry whose act ends the game.
const QUIT_ENTRY: StringName = &"quit"
const _TABLE_PATH: NodePath = ^"Table"

var _chapter: Callable
var _quit: GameQuit = null
var _modes: ModeRequests = null
var _notices: Notices = null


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


## Before `add_child`: hands `parts` to the root and every piece of the scene, keeps `quit` (the
## owner's `GameQuit`), `modes` (the owner's `ModeRequests`, read in `_opened()` only) and
## `notices` (the kit's queue), each passed no further, then marks the entries with nothing behind
## them Unavailable with their reasons. Without `modes` or `notices` no message is ever shown.
func setup(parts: KitParts, quit: GameQuit, modes: ModeRequests = null,
		notices: Notices = null) -> void:
	setup_pieces(parts)
	_quit = quit
	_modes = modes
	_notices = notices
	for entry: StringName in UNAVAILABLE:
		var piece: KitPiece = Screens.find_piece(self, entry)
		if piece != null:
			piece.set_unavailable(true, UNAVAILABLE[entry])


## Called by the host before the first title frame.
func offer_chapter(open: Callable, can_load: bool) -> void:
	if not open.is_valid():
		return
	_chapter = open
	var sheet: KitPlate = get_node("Sheet")
	sheet.place_u = Rect2(0, 0, 320, 360)
	sheet.self_modulate = Color.TRANSPARENT
	get_node("Sheet/Name").self_modulate = Color.TRANSPARENT
	get_node("Sheet/ReasonLine").self_modulate = Color.TRANSPARENT
	get_node(_TABLE_PATH).decorated = true
	for i: int in ENTRIES.size():
		var choice: KitChoice = Screens.find_piece(self, ENTRIES[i]) as KitChoice
		choice.place_u = Rect2(56, 187 + 41 * i, 200, 33)
		choice.set(&"decorated", true)
	Screens.find_piece(self, &"new_game").set_unavailable(false)
	Screens.find_piece(self, &"load").set_unavailable(not can_load, &"" if can_load else UNAVAILABLE[&"load"])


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
	keys.append(&"title.chapter")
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


## Called by the kit in its step when the title comes on top: rule 18's message, read once from
## `top()` and not kept, is posted as one kit notice; an empty `message_key` shows nothing.
func _opened() -> void:
	if _modes == null or _notices == null:
		return
	var top: TopState = _modes.top()
	if top == null or top.message_key == &"":
		return
	_notices.post(NoticeRequest.ok(top.message_key))


## Called by the kit from its `f2_input` step only. `confirm` on "quit" ends the game through
## `GameQuit` (ADR-0004 Decision 8). `confirm` on an Unavailable entry never reaches here (the kit
## refuses it with the refusal cue, rule 8); were it to, it is used and nothing is asked. Everything
## else is the kit's.
func _act(action: StringName, piece: KitPiece, _event: ActionEvent) -> bool:
	if action != &"confirm" or piece == null:
		return false
	if piece.is_unavailable():
		return true
	if piece.piece_id in UNAVAILABLE and _chapter.is_valid():
		_chapter.call(piece.piece_id)
		return true
	if piece.piece_id == QUIT_ENTRY and _quit != null:
		_quit.quit_game()
		return true
	return false


func _keys_below(node: Node, out: Array[StringName]) -> void:
	for child: Node in node.get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null and piece.text_key != &"" and not out.has(piece.text_key):
			out.append(piece.text_key)
		_keys_below(child, out)
