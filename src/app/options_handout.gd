## App's `OptionsHandout` (ADR-0015 Decision 8): the one listener of `options_changed`. Owners never
## hold Settings or the view; this builds each owner's record from the view (queries only) and
## hands it through the owner's slot, a `Callable` of its `set_options` which only stores.
## An empty slot is an owner not built yet: it is skipped, not a fault.
class_name OptionsHandout
extends RefCounted

const _TAG: StringName = &"app"
const _OWNER_INPUT: StringName = &"input"
const _OWNER_UI: StringName = &"ui"
const _OWNER_HUD: StringName = &"hud"
const _OWNER_SOUND: StringName = &"sound"
const _OWNER_FEEDBACK: StringName = &"feedback"
const _OWNER_FLOW: StringName = &"flow"
const _OWNER_MOVEMENT: StringName = &"movement"

## Builds Combat presentation's record from the view: `FeedbackOptions.from_options` once that
## owner exists (its epic). Empty until then, and the slot is skipped.
var feedback_from_options: Callable
## Builds Movement's record from the view: `ViewOptions.from_options` once that owner exists.
var movement_from_options: Callable

var _view: OptionsView
var _input_set: Callable
var _kit_set: Callable
var _hud_set: Callable
var _sound_set: Callable
var _feedback_set: Callable
var _flow_set: Callable
var _movement_set: Callable
var _logger: Log
var _hand_all_count: int = 0


## Builds the handout over the view and one slot per owner (an empty `Callable` for an owner not
## built yet). Slots: `input_set(InputOptions)`, `kit_set(text_size, text_size_set, plain_lettering,
## motion_on)`, `hud_set(aim_mark)`, `sound_set(SoundOptions)`, `feedback_set(record)`,
## `flow_set(pause_on_focus_loss)`, `movement_set(record)`.
func _init(view: OptionsView, input_set: Callable, kit_set: Callable, hud_set: Callable,
		sound_set: Callable, feedback_set: Callable, flow_set: Callable, movement_set: Callable,
		logger: Log) -> void:
	_view = view
	_input_set = input_set
	_kit_set = kit_set
	_hud_set = hud_set
	_sound_set = sound_set
	_feedback_set = feedback_set
	_flow_set = flow_set
	_movement_set = movement_set
	_logger = logger


## Listens to the view's `options_changed`: Boot stage 11's wiring calls this once.
func listen() -> void:
	if not _view.options_changed.is_connected(_on_options_changed):
		_view.options_changed.connect(_on_options_changed)


## Hands every owner its options once, set or default: the end of Boot stage 10.
func hand_all() -> void:
	_hand_all_count += 1
	_hand_kit()  # the `ui` hand-over's other half, Combat presentation, is the feedback owner's
	for owner: StringName in [_OWNER_INPUT, _OWNER_HUD, _OWNER_SOUND, _OWNER_FEEDBACK, _OWNER_FLOW,
			_OWNER_MOVEMENT]:
		_hand(owner)


## How many times `hand_all` ran (a test seam).
func hand_all_count() -> int:
	return _hand_all_count


## The slot slugs that hold no `Callable` (an owner not built yet), in `hand_all`'s order.
func empty_slots() -> Array[StringName]:
	var out: Array[StringName] = []
	var slots: Dictionary[StringName, Callable] = {_OWNER_INPUT: _input_set, _OWNER_UI: _kit_set,
			_OWNER_HUD: _hud_set, _OWNER_SOUND: _sound_set, _OWNER_FEEDBACK: _feedback_set,
			_OWNER_FLOW: _flow_set, _OWNER_MOVEMENT: _movement_set}
	for slug: StringName in slots:
		if slots[slug].is_null():
			out.append(slug)
	return out


## Drops the view and every slot (closing; safe twice).
func teardown() -> void:
	if _view != null and _view.options_changed.is_connected(_on_options_changed):
		_view.options_changed.disconnect(_on_options_changed)
	_view = null
	_input_set = Callable()
	_kit_set = Callable()
	_hud_set = Callable()
	_sound_set = Callable()
	_feedback_set = Callable()
	_flow_set = Callable()
	_movement_set = Callable()


func _on_options_changed(owner: StringName) -> void:
	if not _hand(owner):
		_logger.fault(_TAG, "options_changed: no owner called %s" % owner)


# Hands one owner (the kit and Combat presentation both for `ui`). False for an unknown slug.
func _hand(owner: StringName) -> bool:
	match owner:
		_OWNER_INPUT:
			_call(_input_set, [InputOptions.from_options(_view)])
		_OWNER_UI:
			_hand_kit()
			_hand_built(_feedback_set, feedback_from_options)
		_OWNER_HUD:
			if not _hud_set.is_null():  # the row is the HUD epic's; not asked while the owner is absent
				_hud_set.call(_view.option_word(&"hud.aim_mark"))
		_OWNER_SOUND:
			_call(_sound_set, [SoundOptions.from_options(_view)])
		_OWNER_FEEDBACK:
			_hand_built(_feedback_set, feedback_from_options)
		_OWNER_FLOW:
			if not _flow_set.is_null():
				_flow_set.call(_view.option_flag(&"flow.pause_on_focus_loss"))
		_OWNER_MOVEMENT:
			_hand_built(_movement_set, movement_from_options)
		_:
			return false
	return true


func _hand_kit() -> void:
	if _kit_set.is_null():
		return
	var word: StringName = _view.option_word(&"ui.text_size")
	var size: UiUnits.TextSize = UiUnits.TextSize.get(String(word).to_upper(), UiUnits.TextSize.STANDARD)
	_kit_set.call(size, _view.option_is_set(&"ui.text_size"), _view.option_flag(&"ui.plain_lettering"),
			_view.option_flag(&"ui.motion"))


func _hand_built(slot: Callable, builder: Callable) -> void:
	if slot.is_null() or builder.is_null():
		return
	slot.call(builder.call(_view))


func _call(slot: Callable, args: Array) -> void:
	if not slot.is_null():
		slot.callv(args)
