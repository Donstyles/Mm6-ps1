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
## Rule 41's confirm cue, asked for each `confirm` or `secondary` the kit delivers to a screen.
const CONFIRM_CUE: StringName = &"ui_confirm"
## Rule 41's back cue, asked for each `back` the kit delivers to a screen or a notice.
const BACK_CUE: StringName = &"ui_back"
## Rule 41's focus cue, asked when `navigate` moves focus, at most once in the smaller of
## `focus_cue_gap` and Input's `nav_repeat_interval`.
const FOCUS_CUE: StringName = &"ui_focus"
## Rule 41's step cue, asked when left or right changes a stepper's or slider's value.
const STEP_CUE: StringName = &"ui_step"
## Rule 41's arrival cue, asked when a screen arrives that no press on a screen opened (a press read
## on this frame or the one before, as a screen a press opens is shown in the next frame).
const ARRIVAL_CUE: StringName = &"ui_arrived"
# The recorders App wires at stage 11; `teardown` disconnects them. The engine's own
# connections to the Control (the window's size and visibility) are left to the engine.
# `_on_focus_lost` records Input's `focus_lost`; App wires it at stage 11 with the others
# (story 018).
const _RECORDERS: Array[StringName] = [&"_on_mode_changed", &"_on_top_changed", &"_on_asker_told",
	&"_on_focus_lost"]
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
var _last_focus_cue: float = -INF
# Formula 9: each shown screen's handle and the interface time its mode came into effect.
var _arrivals: Dictionary[ScreenHandle, float] = {}
# Each shown screen's working marks, found once when it is shown (ADR-0011 D6: `present` turns them).
var _marks: Dictionary[ScreenHandle, Array] = {}
# Rule 41: the frame index of the last press read on a screen or a notice; the frame now.
var _press_frame: int = -1000
var _frame_now: int = 0
var _messages: MessageLine = null
# Step 4 (rules 13 and 16; ADR-0011 Decision 5): the pointer read this frame, its window pixel last
# frame (unknown while it is not Free), whether `UiUnits` was refilled this step, this frame's
# pointer buttons, the piece the left button went down on, whether a focus loss dropped it, and the
# act a click hands a screen.
var _pointer: PointerState = PointerState.new()
var _last_pointer_px: Vector2 = Vector2.ZERO
var _pointer_known: bool = false
var _units_refilled: bool = false
var _buttons: Array[PointerButton] = []
var _held: KitPiece = null
var _drop_held: bool = false
var _click_event: ActionEvent = ActionEvent.new()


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
	_notices = Notices.new(knobs.notice_queue_max, parts, parts.logger, modes)
	_messages = MessageLine.new(knobs, parts.text)


## The kit's screens: `define` at Boot stage 10.
func screens() -> Screens:
	return _screens


## The kit's notice queue: `post` from a step (title story 006 builds its smallest part).
func notices() -> Notices:
	return _notices


## The message line (rule 25): `post` from a step or an answer; the HUD draws what it shows.
func messages() -> MessageLine:
	return _messages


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
## added, removed, covered; the message line dropped on a base change, held under a sheet). 3: focus
## repair. 4: the pointer (rule 13: movement past `pointer_wake` moves focus to the piece under it,
## `navigate` in the same frame wins). 5: this frame's `navigate` and its one act to the top
## screen, a `confirm`, `back` or `secondary` or a left click on release, by arrival order (rule
## 16), or to the notice showing. After step 2 the head of the notice queue is shown when none
## is (a notice posted by a screen's `_opened()` shows in the frame that screen opens), and a notice
## takes no answer in the frame it is first shown. Steps 6 and 7 come with their stories.
func step_interface(clocks: ClockView) -> void:
	_frame_now = clocks.frame_index() if clocks != null else _frame_now + 1
	_refresh_units()
	_apply_records()
	_note_arrivals(clocks)
	var fresh: bool = _show_notice()
	if _focus == null:
		return
	_focus.repair()
	if _input == null:
		return
	var before: KitPiece = _focus.focused()
	var before_value: int = _side_value(before)
	_focus.read_input(_input)
	_cue_navigation(before, before_value, clocks)
	_step_pointer()
	if _notices != null and _notices.showing() != null:
		_held = null
		_drop_held = false
		_answer_notice(fresh)
		return
	_deliver_act()


## The kit's step in `f6_present`, first (Decision 6): formula 9's arrival offset on each shown
## screen's content, from the interface clock (none with motion off); the working marks of the
## shown screens, turned on the interface clock (motion on or off); the message line's times
## (formula 6); then the one hand beside the focused piece, offset with its screen's content (the
## hand is content, lead ruling 2026-12-13); then the open top screen's reason line (rule 8).
## Pressed endings and the rest come with their stories.
func present(clocks: ClockView) -> void:
	var hand_u: float = _present_arrivals(clocks)
	_turn_marks(clocks)
	if _messages != null:
		_messages.present(clocks.interface_time() if clocks != null else 0.0)
	if _focus != null:
		_focus.place_hand()
		var scale: float = _parts.units.ui_scale() if _parts != null and _parts.units != null else 1.0
		place_arrival(_focus.hand(), hand_u, scale)
	_show_reason()


## Decision 6 step 4: draws `content` `settle_u` units above its place (formula 9's `settle`) with
## `offset_transform_position`, rounded to whole pixels at `scale` pixels a unit (Decision 2 rule
## 2); its laid-out rect, which hit-tests use, does not move. At 0 pixels the offset is off.
static func place_arrival(content: Control, settle_u: float, scale: float) -> void:
	if content == null:
		return
	var px: float = roundf(settle_u * scale)
	if px <= 0.0:
		content.offset_transform_enabled = false
		content.offset_transform_position = Vector2.ZERO
		return
	content.offset_transform_enabled = true
	content.offset_transform_position = Vector2(0.0, -px)


# Formula 9's `t`: a screen shown in this step arrives from now; a closed one is put in place and
# forgotten, so its next opening settles from the start.
func _note_arrivals(clocks: ClockView) -> void:
	if _screens == null:
		return
	var now: float = clocks.interface_time() if clocks != null else 0.0
	var shown: Array[ScreenHandle] = _screens.shown_handles()
	for handle: ScreenHandle in _arrivals.keys():
		if not shown.has(handle):
			place_arrival(handle.root().arrival_content(), 0.0, 1.0)
			_arrivals.erase(handle)
			_marks.erase(handle)
	for handle: ScreenHandle in shown:
		if not _arrivals.has(handle):
			_arrivals[handle] = now
			var marks: Array[KitWorkingMark] = []
			_collect_marks(handle.root(), marks)
			_marks[handle] = marks
			if _frame_now - _press_frame > 1:
				_ask_cue(ARRIVAL_CUE)


# The working marks under `node`, in tree order.
func _collect_marks(node: Node, out: Array[KitWorkingMark]) -> void:
	for child: Node in node.get_children():
		var mark: KitWorkingMark = child as KitWorkingMark
		if mark != null:
			out.append(mark)
		_collect_marks(child, out)


# Decision 6: each shown screen's working marks, one tick every `working_step` of interface time
# from the screen's showing (rule 43); they turn with motion off too (lead ruling 2026-12-13).
func _turn_marks(clocks: ClockView) -> void:
	if _marks.is_empty() or _parts == null or _parts.units == null:
		return
	var step: float = _parts.units.knobs().working_step
	var now: float = clocks.interface_time() if clocks != null else 0.0
	for handle: ScreenHandle in _marks:
		var at: int = UiFormulas.working_position(now - _arrivals.get(handle, now), step,
				KitWorkingMark.POSITIONS)
		for mark: KitWorkingMark in _marks[handle]:
			if is_instance_valid(mark):
				mark.turn_to(at)


# Decision 6 step 4: every shown screen settles on the interface clock, Covered ones included
# (state 2: it goes on settling beneath); with motion off `settle` is 0 from the first frame.
# Returns the settle, in units, of the content holding the focused piece (0 when none does), which
# the brass hand takes.
func _present_arrivals(clocks: ClockView) -> float:
	if _arrivals.is_empty() or _parts == null or _parts.units == null:
		return 0.0
	var units: UiUnits = _parts.units
	var knobs: KitKnobs = units.knobs()
	var now: float = clocks.interface_time() if clocks != null else 0.0
	var focused: KitPiece = _focus.focused() if _focus != null else null
	var hand_u: float = 0.0
	for handle: ScreenHandle in _arrivals:
		var settle_u: float = UiFormulas.settle(now - _arrivals[handle], knobs.settle_dist,
				knobs.arrive_time, units.motion_on())
		var content: Control = handle.root().arrival_content()
		place_arrival(content, settle_u, units.ui_scale())
		if focused != null and (content == focused or content.is_ancestor_of(focused)):
			hand_u = settle_u
	return hand_u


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


## Records Input's `focus_lost` for the next step: a held left press gets no release, so it is
## dropped (input story 035, lead ruling 3). Wired by App at stage 11, as the other recorders.
func _on_focus_lost() -> void:
	_drop_held = true


## Disconnects every connection made to the kit (Input's `focus_lost`, App's `mode_changed`,
## `top_changed` and `asker_told` wires, events story 010), drops the ports and the records, frees
## the kept screen roots out of the tree and the hand. Safe to call twice; the other nodes go
## with the tree.
func teardown() -> void:
	for connection: Dictionary in get_incoming_connections():
		var announced: Signal = connection["signal"]
		var callable: Callable = connection["callable"]
		if _RECORDERS.has(callable.get_method()) and announced.is_connected(callable):
			announced.disconnect(callable)
	_window = null
	_input = null
	_sounds = null
	_held = null
	_changes.clear()
	_told.clear()
	_arrivals.clear()
	_marks.clear()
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
	for change: ModeChange in _changes:
		# Rule 25, ruling R88: a base mode change drops every message, showing or waiting.
		if change.kind == ModeChange.Kind.BASE_REPLACED and _messages != null:
			_messages.drop_all()
	_changes.clear()
	if _top_record != null:
		_view.base = _top_record.base_mode_id
		_view.plates = _top_record.plates_wanted
	var top: ScreenHandle = _screens.top()
	_view.form = top.def().form if top != null else -1
	# Decision 1's table: a sheet on top fills the canvas, so OverWorld is hidden beneath it.
	_layer_pieces[LAYER_NAMES.find(&"OverWorld")].visible = _view.form != ScreenDef.Form.SHEET
	# Rule 25: no message is drawn while a sheet is on top; a waiting one shows once it is gone.
	if _messages != null:
		_messages.set_held(_view.form == ScreenDef.Form.SHEET)


# Decision 6 steps 5 and 6 and rule 16: one act a frame goes to the open screen on top, the first
# of this frame's `confirm`, `back` or `secondary` presses or a left click, released over the piece
# its press went down on, whichever arrived first by `order` (R62 read by order, lead ruling 2,
# 2026-12-13). The other is dropped whole: no cue, and a dropped click's press of this frame moves
# no focus. A left press takes focus at once and is held; a right click acts nothing (`back` is its
# action). A press held over a focus loss is dropped (no release will come).
func _deliver_act() -> void:
	var top: ScreenHandle = _screens.top()
	_input.events(_events)
	_input.pointer_buttons(_buttons)
	if _drop_held or not _valid_piece(_held):
		_held = null
	if top == null or top.shown() != ScreenHandle.Shown.OPEN:
		_held = null
		_drop_held = false
		return
	var act: ActionEvent = null
	for event: ActionEvent in _events:
		if event.kind == ActionEvent.Kind.PRESSED and ACTS.has(event.action):
			act = event
			break
	# The first click this frame completes, and its press when that came this frame too.
	var click: PointerButton = null
	var click_press: PointerButton = null
	var held: KitPiece = _held
	var held_press: PointerButton = null
	for button: PointerButton in _buttons:
		if button.button != MOUSE_BUTTON_LEFT:
			continue
		var under: KitPiece = _piece_under(button.position)
		if button.kind == PointerButton.Kind.PRESSED:
			held = under
			held_press = button
		elif held != null and under == held:
			click = button
			click_press = held_press
			break
		else:
			held = null
			held_press = null
	var click_wins: bool = click != null and (act == null or click.order < act.order)
	var act_pending: bool = act != null and not click_wins
	for button: PointerButton in _buttons:
		if button.button != MOUSE_BUTTON_LEFT:
			continue
		if act_pending and act.order < button.order:
			act_pending = false
			_act_on(top, act)
		if not click_wins and click != null and (button == click or button == click_press):
			continue
		var under: KitPiece = _piece_under(button.position)
		if button.kind == PointerButton.Kind.PRESSED:
			_held = under
			if under != null:
				_focus.move_to(under, true)
			continue
		if click_wins and button == click:
			_click_on(top, under, button)
		_held = null
	if act_pending:
		_act_on(top, act)
	if _drop_held:
		_held = null
		_drop_held = false


# One interface action to the open top screen: `confirm` on a piece that takes no act (a list's
# "nothing here" row) does nothing; on an Unavailable piece (rule 8) it asks for the refusal cue
# and goes no further, so no screen can remove the cue (rule 41). Unused, `back` at the last level
# closes the screen when its definition says so.
func _act_on(top: ScreenHandle, event: ActionEvent) -> void:
	var focused: KitPiece = _focus.focused()
	_press_frame = _frame_now
	if event.action == &"confirm" and focused != null and not focused.can_act():
		return
	if event.action == &"confirm" and focused != null and focused.is_unavailable():
		_ask_cue(REFUSAL_CUE)
		return
	_ask_cue(BACK_CUE if event.action == &"back" else CONFIRM_CUE)
	var used: bool = top.root()._act(event.action, focused, event)
	if not used and event.action == &"back" and top.def().back_at_last == ScreenDef.BACK_CLOSES:
		top.close()


# Rule 16: a click acts on `piece` as `confirm` does, on its release (`button`); a piece that
# takes no act does nothing; an Unavailable piece asks for the refusal cue only.
func _click_on(top: ScreenHandle, piece: KitPiece, button: PointerButton) -> void:
	_press_frame = _frame_now
	if not piece.can_act():
		return
	if piece.is_unavailable():
		_ask_cue(REFUSAL_CUE)
		return
	_ask_cue(CONFIRM_CUE)
	_click_event.action = &"confirm"
	_click_event.kind = ActionEvent.Kind.PRESSED
	_click_event.stamp = button.stamp
	_click_event.order = button.order
	_click_event.device = InputCode.DeviceKind.KEYS_MOUSE
	_click_event.pad = -1
	_click_event.dir = ActionEvent.Dir.NONE
	_click_event.repeat = false
	top.root()._act(&"confirm", piece, _click_event)


# Decision 6 step 4 and rule 13: while the pointer is Free, its movement this frame (the pixel delta
# over the current `ui_scale`) goes to `Focus`, which moves focus to the piece under it once the
# sum passes `pointer_wake`. Not in a frame `navigate` fired (it wins); not in a frame `UiUnits` was
# refilled (the sum starts again, so a resize is no movement); not while Looking, Hidden or Let go.
func _step_pointer() -> void:
	var refilled: bool = _units_refilled
	_units_refilled = false
	_input.pointer(_pointer)
	if _pointer.mode != PointerState.Mode.FREE or _parts == null or _parts.units == null:
		_pointer_known = false
		return
	var px: Vector2 = _pointer.position
	var was_known: bool = _pointer_known
	var from_px: Vector2 = _last_pointer_px
	_last_pointer_px = px
	_pointer_known = true
	if refilled:
		_focus.reset_wake()
	var scale: float = _parts.units.ui_scale()
	if not was_known or refilled or scale <= 0.0 or _focus.navigated():
		return
	var moved_u: float = (px - from_px).length() / scale
	if moved_u <= 0.0:
		return
	_focus.pointer_moved(moved_u, _parts.units.knobs().pointer_wake, _piece_under(px))


# The hit-test at a window pixel: the top layer's piece there, or null.
func _piece_under(px: Vector2) -> KitPiece:
	if _parts == null or _parts.units == null:
		return null
	return _focus.piece_at(_parts.units.to_units(px))


# Takes a Variant: a freed piece passed to a typed argument is a script error.
func _valid_piece(piece: Variant) -> bool:
	return piece != null and is_instance_valid(piece)


# Decision 6 step 1: one refill per change of the window or of the options handed; the kit, its
# layers and every shown sheet root are set to the new canvas, then all is laid out top down.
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
	_units_refilled = true
	var whole: Rect2 = Rect2(Vector2.ZERO, units.canvas())
	place_u = whole
	for layer: KitPiece in _layer_pieces:
		layer.place_u = whole
	# Rule 10: a shown sheet follows the canvas, by the rule `Screens._show` uses (story 045).
	if _screens != null:
		_screens.fit_sheets(whole)
	lay_out(Vector2.ZERO)


# Decision 6 step 6: one Interface cue through `SoundRequests`, from the kit's step only (ADR-0012
# Decision 5). A silent kit (no `sounds`) asks for nothing.
func _ask_cue(cue: StringName) -> void:
	if _sounds == null:
		return
	_cue.reset()
	_sounds.play(cue, _cue)


# Rule 41: a focus moved by this frame's `navigate` asks the focus cue, at most once in the gap in
# force, the smaller of `focus_cue_gap` and Input's `nav_repeat_interval` (story 015 ruling 5); focus unmoved with the focused stepper's or slider's value
# changed asks the step cue. Focus set any other way (a screen opening or closing, repair, a
# notice) asks for nothing here.
func _cue_navigation(before: KitPiece, before_value: int, clocks: ClockView) -> void:
	var after: KitPiece = _focus.focused()
	if after != before:
		var now: float = clocks.interface_time() if clocks != null else 0.0
		var gap: float = _parts.units.knobs().focus_cue_gap if _parts != null and _parts.units != null else 0.0
		if _input != null:
			gap = minf(gap, _input.nav_repeat_interval())
		if clocks == null or now - _last_focus_cue >= gap:
			_last_focus_cue = now
			_ask_cue(FOCUS_CUE)
	elif after != null and _side_value(after) != before_value:
		_ask_cue(STEP_CUE)


# The value a side step changes: a stepper's index, a slider's step, else -1.
func _side_value(piece: KitPiece) -> int:
	if piece is KitStepper:
		return (piece as KitStepper).value_index()
	if piece is KitSlider:
		return (piece as KitSlider).step()
	return -1


# Rule 8: the open top screen's reason line shows the focused piece's reason while it is
# Unavailable; rule 37: else its full words while they end in an ellipsis; else nothing. An
# Unavailable piece shows its reason even when its words are shortened (story 014).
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
	if focused != null and focused.is_unavailable():
		line.show_reason(focused.reason_key())
		return
	var lettered: KitLettered = focused as KitLettered
	if lettered != null and lettered.is_shortened():
		line.show_full_words(lettered.full_words())
		return
	line.show_reason(&"")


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
		_press_frame = _frame_now
		var answer: StringName = notice.safe_choice()
		if event.action == &"confirm":
			answer = notice.choice_of(_focus.focused())
			_ask_cue(CONFIRM_CUE)
		else:
			_ask_cue(BACK_CUE)
		_notices.answer(answer, _focus)
		var top: ScreenHandle = _screens.top() if _screens != null else null
		if top != null and top.shown() == ScreenHandle.Shown.COVERED:
			top.mark_shown(ScreenHandle.Shown.OPEN)
		return
