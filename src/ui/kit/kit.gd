## The kit's root piece (ADR-0011 Decisions 1 and 6): the whole window under `InterfaceLayer`,
## holding rule 18's layers 1 to 3, `OverWorld`, `Screens` and `Notices`, bottom first. Each is a
## plain `KitPiece` anchored to `PARENT` that fills the canvas; the kit is the only writer of their
## `place_u` (amendment 2026-12-13 D2). The one `Focus` is the kit's; its brass hand is the kit's
## last child, at the canvas origin. App registers its two steps at Boot stage 12:
## `step_interface` in `f2_input` after `read_input`, `present` first in `f6_present`. Each step
## reads the window and the options last handed first, and refills `UiUnits` on a change. Game
## flow's announcements are only recorded (`_on_mode_changed`, `_on_top_changed`, `_on_asker_told`,
## wired by App at stage 11) and applied in the next `step_interface` (Decision 6).
##
## Example:
## [codeblock]
## var kit: Kit = Kit.new()
## kit.setup(parts, window, game_flow, input, sound.requests(), mode_ids)   # before add_child
## interface_layer.add_child(kit)
## loop.add_step(&"f2_input", kit.step_interface)
## loop.add_step(&"f6_present", kit.present)
## [/codeblock]
class_name Kit
extends KitPiece

## The node names of rule 18's layers 1 to 3, bottom first (Decision 1's tree).
const LAYER_NAMES: Array[StringName] = [&"OverWorld", &"Screens", &"Notices"]
## Their piece ids, in the same order.
const LAYER_IDS: Array[StringName] = [&"over_world", &"screens", &"notices"]
## The kit's own node name and piece id.
const KIT_NAME: StringName = &"Kit"
const KIT_ID: StringName = &"kit"
## The interface actions delivered to the top screen as its act (rule 16).
const ACTS: Array[StringName] = [&"confirm", &"back", &"secondary"]
## Rule 41's refusal cue, an Interface sound of Sound's definitions (ADR-0012 Decision 5).
const REFUSAL_CUE: StringName = &"ui_refusal"
## Rule 41's confirm cue, asked for each `confirm` the kit delivers to a screen.
const CONFIRM_CUE: StringName = &"ui_confirm"
const _NEVER_LAID: Vector2i = Vector2i(-1, -1)


## The view `layers()` hands out: the form of the shown screen on top and the last recorded
## `top_changed`, as applied in the kit's step.
class RecordedLayers:
	extends KitLayers

	var form: int = -1
	var base: StringName = &""
	var plates: bool = false

	func top_form() -> int:
		return form

	func base_mode() -> StringName:
		return base

	func plates_wanted() -> bool:
		return plates


var _window: WindowSize = null
var _layer_pieces: Array[KitPiece] = []
var _view: RecordedLayers = RecordedLayers.new()
var _text_size: UiUnits.TextSize = UiUnits.TextSize.STANDARD
var _text_size_set: bool = false
var _plain_lettering: bool = false
var _motion_on: bool = true
var _options_handed: bool = false
var _laid_window: Vector2i = _NEVER_LAID
var _input: InputActions = null
var _sounds: SoundRequests = null
var _cue: SoundRequest = SoundRequest.new()
var _focus: Focus = null
var _screens: Screens = null
var _notices: Notices = null
var _changes: Array[ModeChange] = []
var _told: Array[_Told] = []
var _top_record: TopState = null
var _events: Array[ActionEvent] = []


# One recorded `asker_told`.
class _Told:
	extends RefCounted

	var asker: ModeAsker = null
	var mode_id: StringName = &""
	var event: StringName = &""


## Before `add_child`: stores the parts, the window port, Game flow's requests (`modes`), the
## input port and Sound's requests (`sounds`, null for a silent kit); builds the three layers, the one `Focus` (its hand last) and `Screens` over
## `mode_ids`, the ids of Game flow's mode rows. Each other port of ADR-0011's signature is added by
## the story that first uses it (amendment D1).
func setup(parts: KitParts, window: WindowSize, modes: ModeRequests, input: InputActions,
		sounds: SoundRequests, mode_ids: Array[StringName]) -> void:
	if not _layer_pieces.is_empty():
		if parts != null and parts.logger != null:
			parts.logger.fault(&"kit", "setup called twice; ignored")
		return
	if parts == null or parts.units == null or parts.units.knobs() == null:
		push_error("Kit.setup: parts with units and knobs are required")
		return
	setup_piece(parts)
	_window = window
	_input = input
	_sounds = sounds
	name = KIT_NAME
	piece_id = KIT_ID
	anchor_to = AnchorTo.PARENT
	for index: int in LAYER_NAMES.size():
		var layer: KitPiece = KitPiece.new()
		layer.name = LAYER_NAMES[index]
		layer.piece_id = LAYER_IDS[index]
		layer.anchor_to = AnchorTo.PARENT
		layer.setup_piece(parts)
		add_child(layer)
		_layer_pieces.append(layer)
	var knobs: KitKnobs = parts.units.knobs()
	_focus = Focus.new(knobs.nav_side_weight, parts)
	add_child(_focus.hand())
	_screens = Screens.new(modes, mode_ids, knobs.min_target, parts.logger)
	_notices = Notices.new(knobs.notice_queue_max, parts, parts.logger)


## The kit's screens: `define` at Boot stage 10.
func screens() -> Screens:
	return _screens


## The kit's notice queue: `post` from a step (title story 006 builds its smallest part).
func notices() -> Notices:
	return _notices


## The one focus.
func focus() -> Focus:
	return _focus


## The parts every piece is handed.
func parts() -> KitParts:
	return _parts


## The read-only view for the HUD.
func layers() -> KitLayers:
	return _view


## Called by App's OptionsHandout (ADR-0015): only stores for the next `step_interface`; no signal,
## no engine call, no layout. `text_size_set` false: the player never chose; formula 5's size applies.
func set_options(text_size: UiUnits.TextSize, text_size_set: bool, plain_lettering: bool,
		motion_on: bool) -> void:
	_text_size = text_size
	_text_size_set = text_size_set
	_plain_lettering = plain_lettering
	_motion_on = motion_on
	_options_handed = true


## The kit's step in `f2_input`, after `read_input` (Decision 6). 1: the window and the options,
## refilling `UiUnits` and laying out top down on a change. 2: the recorded mode changes (screens
## added, removed, covered). 3: focus repair. 5: this frame's `navigate` and its one act to the top
## screen, or to the notice showing. After step 2 the head of the notice queue is shown when none
## is (a notice posted by a screen's `_opened()` shows in the frame that screen opens), and a notice
## takes no answer in the frame it is first shown. Steps 4, 6 and 7 come with their stories.
func step_interface(_clocks: ClockView) -> void:
	_refresh_units()
	_apply_records()
	var fresh: bool = _show_notice()
	if _focus == null:
		return
	_focus.repair()
	if _input == null:
		return
	_focus.read_input(_input)
	if _notices != null and _notices.showing() != null:
		_answer_notice(fresh)
		return
	_deliver_act()


## The kit's step in `f6_present`, first (Decision 6): the one hand beside the focused piece, then
## the open top screen's reason line (rule 8). Arrival offsets, Pressed endings, message times and
## the rest come with their stories.
func present(_clocks: ClockView) -> void:
	if _focus != null:
		_focus.place_hand()
	_show_reason()


## Records Game flow's `mode_changed` for the next step (ADR-0006: handlers only record).
func _on_mode_changed(change: ModeChange) -> void:
	_changes.append(change)


## Records Game flow's `top_changed` for the next step.
func _on_top_changed(top: TopState) -> void:
	_top_record = top


## Records Game flow's `asker_told` for the next step.
func _on_asker_told(asker: ModeAsker, mode_id: StringName, event: StringName) -> void:
	var told: _Told = _Told.new()
	told.asker = asker
	told.mode_id = mode_id
	told.event = event
	_told.append(told)


## Drops the ports and the records, frees the kept screen roots out of the tree and the hand. Safe
## to call twice; the other nodes go with the tree.
func teardown() -> void:
	_window = null
	_input = null
	_sounds = null
	_changes.clear()
	_told.clear()
	if _notices != null:
		_notices.teardown()
	if _screens != null:
		_screens.teardown()
	if _focus != null:
		_focus.teardown()


# A kept screen root that was never shown, or is closed, is out of the tree: when the kit goes
# without `teardown` (App left the tree without `close_if_asked`) it is freed here, so no root leaks.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _screens != null:
		_screens.teardown()


# Decision 6 step 2: what Game flow told, then its changes in order, then the view.
func _apply_records() -> void:
	if _screens == null:
		return
	for told: _Told in _told:
		_screens.apply_told(told.asker, told.mode_id, told.event)
	_told.clear()
	if not _changes.is_empty() and _notices != null:
		# What was beneath the kit's notice changed: it goes unanswered (ADR-0011 D6).
		_notices.close_from_outside(_focus)
	if not _changes.is_empty() and _parts != null and _parts.units != null:
		var holder: KitPiece = _layer_pieces[LAYER_NAMES.find(&"Screens")]
		var canvas: Rect2 = Rect2(Vector2.ZERO, _parts.units.canvas())
		for change: ModeChange in _changes:
			_screens.apply_change(change, holder, _focus, canvas)
	_changes.clear()
	if _top_record != null:
		_view.base = _top_record.base_mode_id
		_view.plates = _top_record.plates_wanted
	var top: ScreenHandle = _screens.top()
	_view.form = top.def().form if top != null else -1
	# Decision 1's table: a sheet on top fills the canvas, so OverWorld is hidden beneath it.
	_layer_pieces[LAYER_NAMES.find(&"OverWorld")].visible = _view.form != ScreenDef.Form.SHEET


# Decision 6 steps 5 and 6 and rule 16: this frame's first press of `confirm`, `back` or
# `secondary` goes to the open screen on top (one act a frame). `confirm` on an Unavailable piece
# (rule 8) asks for the refusal cue and goes no further: no screen sees it, so none can remove the
# cue (rule 41). Unused, `back` at the last level closes the screen when its definition says so.
func _deliver_act() -> void:
	var top: ScreenHandle = _screens.top()
	if top == null or top.shown() != ScreenHandle.Shown.OPEN:
		return
	_input.events(_events)
	for event: ActionEvent in _events:
		if event.kind != ActionEvent.Kind.PRESSED or not ACTS.has(event.action):
			continue
		var focused: KitPiece = _focus.focused()
		if event.action == &"confirm" and focused != null and focused.is_unavailable():
			_ask_cue(REFUSAL_CUE)
			return
		if event.action == &"confirm":
			_ask_cue(CONFIRM_CUE)
		var used: bool = top.root()._act(event.action, focused, event)
		if not used and event.action == &"back" and top.def().back_at_last == ScreenDef.BACK_CLOSES:
			top.close()
		return


# Decision 6 step 1: one refill per change of the window or of the options handed.
func _refresh_units() -> void:
	if _window == null or _parts == null or _parts.units == null:
		return
	var px: Vector2i = _window.pixels()
	if px == _laid_window and not _options_handed:
		return
	_laid_window = px
	_options_handed = false
	var units: UiUnits = _parts.units
	units.refill(px, _text_size, _text_size_set, _plain_lettering, _motion_on)
	var whole: Rect2 = Rect2(Vector2.ZERO, units.canvas())
	place_u = whole
	for layer: KitPiece in _layer_pieces:
		layer.place_u = whole
	lay_out(Vector2.ZERO)


# Decision 6 step 6: one Interface cue through `SoundRequests`, from the kit's step only (ADR-0012
# Decision 5). A silent kit (no `sounds`) asks for nothing.
func _ask_cue(cue: StringName) -> void:
	if _sounds == null:
		return
	_cue.reset()
	_sounds.play(cue, _cue)


# Rule 8: the open top screen's reason line shows the focused piece's reason while it is
# Unavailable, and nothing otherwise.
func _show_reason() -> void:
	if _screens == null:
		return
	var top: ScreenHandle = _screens.top()
	if top == null or top.shown() != ScreenHandle.Shown.OPEN or top.root() == null:
		return
	var line: KitReasonLine = top.root().reason_line()
	if line == null:
		return
	var focused: KitPiece = _focus.focused() if _focus != null else null
	line.show_reason(focused.reason_key() if focused != null and focused.is_unavailable() else &"")


# The head of the notice queue, shown over the screens when none is: the screen on top is Covered
# beneath it (ADR-0011 Decision 6 rule 7). True when one was shown in this step.
func _show_notice() -> bool:
	if _notices == null or _parts == null or _parts.units == null:
		return false
	var holder: KitPiece = _layer_pieces[LAYER_NAMES.find(&"Notices")]
	if not _notices.show_next(holder, _focus, Rect2(Vector2.ZERO, _parts.units.canvas())):
		return false
	var top: ScreenHandle = _screens.top() if _screens != null else null
	if top != null and top.shown() == ScreenHandle.Shown.OPEN:
		top.mark_shown(ScreenHandle.Shown.COVERED)
	return true


# Rule 24: this frame's first `confirm` answers the focused choice, `back` the safe one. None in the
# frame the notice is first shown (`fresh`). The screen beneath opens again with its focus.
func _answer_notice(fresh: bool) -> void:
	_input.events(_events)
	if fresh:
		return
	var notice: KitNotice = _notices.showing()
	for event: ActionEvent in _events:
		if event.kind != ActionEvent.Kind.PRESSED:
			continue
		if event.action != &"confirm" and event.action != &"back":
			continue
		var answer: StringName = notice.safe_choice()
		if event.action == &"confirm":
			answer = notice.choice_of(_focus.focused())
			_ask_cue(CONFIRM_CUE)
		_notices.answer(answer, _focus)
		var top: ScreenHandle = _screens.top() if _screens != null else null
		if top != null and top.shown() == ScreenHandle.Shown.COVERED:
			top.mark_shown(ScreenHandle.Shown.OPEN)
		return
