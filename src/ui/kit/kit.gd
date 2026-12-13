## The kit's root piece (ADR-0011 Decisions 1 and 6): the whole window under `InterfaceLayer`,
## holding rule 18's layers 1 to 3, `OverWorld`, `Screens` and `Notices`, bottom first. Each is a
## plain `KitPiece` anchored to `PARENT` that fills the canvas; the kit is the only writer of their
## `place_u` (amendment 2026-12-13 D2). App registers its two steps at Boot stage 12:
## `step_interface` in `f2_input` after `read_input`, `present` first in `f6_present`. Each step
## reads the window and the options last handed first, and refills `UiUnits` on a change.
##
## Example:
## [codeblock]
## var kit: Kit = Kit.new()
## kit.setup(parts, window)          # before add_child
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
const _NEVER_LAID: Vector2i = Vector2i(-1, -1)


## The view `layers()` hands out. Nothing is recorded yet: `top_changed` recording comes with the
## screens (story 010), so it reads "no top".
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


## Before `add_child`: stores the parts and the window port and builds the three layers. Each other
## port of ADR-0011's signature is added by the story that first uses it (amendment D1).
func setup(parts: KitParts, window: WindowSize) -> void:
	if not _layer_pieces.is_empty():
		if parts != null and parts.logger != null:
			parts.logger.fault(&"kit", "setup called twice; ignored")
		return
	setup_piece(parts)
	_window = window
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


## The kit's step in `f2_input`, after `read_input` (Decision 6). Step 1: the window and the options,
## refilling `UiUnits` and laying out top down on a change. Steps 2 to 7 come with their stories.
func step_interface(_clocks: ClockView) -> void:
	_refresh_units()


## The kit's step in `f6_present`, first (Decision 6). Arrival offsets, Pressed endings, message
## times and the rest come with their stories; nothing is presented yet.
func present(_clocks: ClockView) -> void:
	pass


## Drops the ports. Safe to call twice; the nodes go with the tree.
func teardown() -> void:
	_window = null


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
