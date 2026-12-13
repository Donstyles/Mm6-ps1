## The one maker and the one count of the world's dynamic lights (ADR-0002 Decision 4; the
## amendment of 2026-12-14, "`LightPool`'s interface"; period-rendering story 012). 8 shadowless
## OmniLight3D made once and reused: light 0 is the party's, lights 1 to fx_lights_max carry
## looks. Callers hold int handles and never touch a light node. Look lights are counted by place
## held, not by strength, so at most look_max() + 1 <= 8 lights can ever show and the engine never
## has to leave one out; the newest ask past the count is the one refused, never the party's light
## (lead ruling 11). The render bridge makes it in `setup`, adds `lights_node()` under
## `WorldViewport` and calls `present()` in its F6 present. Emits no signal and connects nothing.
## Not thread-safe: main thread only.
##
## Example (Combat presentation's look light; the party light's owner calls `set_party`):
## [codeblock]
## var pool: LightPool = bridge.light_pool()
## var handle: int = pool.ask()            # once, when the carrier starts
## if handle != LightPool.NO_LIGHT:        # refused: the carrier keeps no light for its life
##     pool.set_look(handle, where, light_now, light_reach, light_colour)   # each frame
## # When the fade ends or the carrier ends:
## pool.give_back(handle)
## [/codeblock]
class_name LightPool
extends RefCounted

## Lights made, once: the engine's max_lights_per_object, kept at its default (Key Interfaces).
const LIGHTS_MADE: int = 8
## What ask() returns when every look light is held.
const NO_LIGHT: int = -1
## The name of the node that holds the lights (ADR-0002 amendment 2026-12-14, point 2).
const LIGHTS_NAME: StringName = &"Lights"

const _TAG: StringName = &"render"
const _PARTY: int = 0
## A handle is (use count << _INDEX_BITS) | light index; the use count starts at 1, so no handle
## is a bare index and none is NO_LIGHT.
const _INDEX_BITS: int = 3
const _INDEX_MASK: int = 7
## A lent light's mask: every light layer.
const _ALL_LAYERS: int = 0xFFFFFFFF
const _LENT_STRENGTH: float = 1.0
const _SET_LOOK: StringName = &"set_look"
const _GIVE_BACK: StringName = &"give_back"

var _logger: Log
var _warn_refusals: bool
var _look_max: int
var _reach_set: bool
var _reach_max: float = 0.0
var _lights: Node3D
var _nodes: Array[OmniLight3D] = []
## Held values, one entry a light, made once in _init.
var _positions: PackedVector3Array
var _strengths: PackedFloat32Array
var _reaches: PackedFloat32Array
var _colours: PackedColorArray
## 1 while the light's place is held (light 0, the party's, always).
var _held: PackedByteArray
## 1 once the light has raised its reach fault, until it is handed a good reach or given back.
var _reach_faulted: PackedByteArray
var _uses: PackedInt64Array
var _looks_held: int = 0
var _lit: int = 0
var _lent: bool = false
## Each light's last room (story 030), -1 until it has stood in one.
var _rooms: PackedInt32Array
## `LightMasks`' search scratch, kept so a frame's masks allocate nothing.
var _mask_scratch: PackedByteArray = PackedByteArray()
var _lend_reach_faulted: bool = false
var _lend_noted: bool = false
## Story 032 (ADR-0020 Decision 3): the drawn pieces handed (`PieceCuller` in time), null for none.
var _drawn: DrawnPieces = null
## The row serial the last table test was made against.
var _cull_serial: int = 0
## Each light's last piece, -1 until it has stood in one; kept when `piece_at` gives -1.
var _pieces_of: PackedInt32Array
## 1 when the light's last table test still holds (its place, reach and the row unchanged).
var _cull_known: PackedByteArray
## 1 when the last table test left the light unlit.
var _cull_hidden: PackedByteArray
## The place and reach the last table test was made at.
var _cull_positions: PackedVector3Array
var _cull_reaches: PackedFloat32Array


## knobs: reads room_light_reach_max_set, and room_light_reach_max only when it is set, once
## here (the record is sealed). fx_lights_max: Combat presentation's knob, handed as a value.
## Outside 0 to LIGHTS_MADE - 1 it is one fault and the nearest end is used (8 becomes 7).
## logger: faults and refusals; whether a refusal is a warning (a debug build) is read once here.
## Makes the 8 lights under `Lights`: shadow off, omni_attenuation 1.0, light_energy 0, hidden.
##
## Example:
## [codeblock]
## var pool: LightPool = LightPool.new(render_knobs, 7, logger)   # the bridge's setup
## [/codeblock]
func _init(knobs: RenderKnobs, fx_lights_max: int, logger: Log) -> void:
	_logger = logger
	_warn_refusals = OS.is_debug_build()
	_look_max = clampi(fx_lights_max, 0, LIGHTS_MADE - 1)
	if _look_max != fx_lights_max:
		_log_look_max(fx_lights_max)
	_reach_set = knobs.room_light_reach_max_set
	if _reach_set:
		_reach_max = knobs.room_light_reach_max
	_positions.resize(LIGHTS_MADE)
	_strengths.resize(LIGHTS_MADE)
	_reaches.resize(LIGHTS_MADE)
	_colours.resize(LIGHTS_MADE)
	_held.resize(LIGHTS_MADE)
	_reach_faulted.resize(LIGHTS_MADE)
	_uses.resize(LIGHTS_MADE)
	_uses.fill(1)
	_rooms.resize(LIGHTS_MADE)
	_rooms.fill(-1)
	_pieces_of.resize(LIGHTS_MADE)
	_pieces_of.fill(-1)
	_cull_known.resize(LIGHTS_MADE)
	_cull_hidden.resize(LIGHTS_MADE)
	_cull_positions.resize(LIGHTS_MADE)
	_cull_reaches.resize(LIGHTS_MADE)
	_held[_PARTY] = 1
	_lights = Node3D.new()
	_lights.name = LIGHTS_NAME
	for i: int in LIGHTS_MADE:
		var light: OmniLight3D = OmniLight3D.new()
		light.name = "Light%d" % i
		light.shadow_enabled = false
		light.omni_attenuation = 1.0
		light.light_energy = 0.0
		light.visible = false
		_lights.add_child(light)
		_nodes.append(light)


## The Lights node with its 8 children (child i is light i, child 0 the party's), not in the tree.
## The bridge adds it under WorldViewport in setup. Null after teardown.
##
## Example:
## [codeblock]
## world_viewport.add_child(pool.lights_node())
## [/codeblock]
func lights_node() -> Node3D:
	return _lights


## The party's light. It has its own place from _init to teardown: never refused, never given
## back, never taken by a look. Strength 0 is the torch out. Drawn at the next present.
##
## Example:
## [codeblock]
## pool.set_party(eye_position, torch_now, torch_reach, torch_colour)
## [/codeblock]
func set_party(position: Vector3, strength: float, reach: float, colour: Color) -> void:
	_hold(_PARTY, position, strength, reach, colour)


## One look light for one carrier. A handle, or NO_LIGHT and one log line (a warning in a debug
## build, else a note) when look_max() are held: the newest ask is the one refused, and a held
## light is never taken back. Hidden until set_look gives it a strength. Allocates nothing when
## it answers a handle.
##
## Example:
## [codeblock]
## var handle: int = pool.ask()
## [/codeblock]
func ask() -> int:
	if _looks_held < _look_max:
		for i: int in _look_max:
			var index: int = i + 1
			if _held[index] == 0:
				_held[index] = 1
				_strengths[index] = 0.0
				_reach_faulted[index] = 0
				_rooms[index] = -1
				_forget_piece(index)
				_looks_held += 1
				return (_uses[index] << _INDEX_BITS) | index
	_log_refusal()
	return NO_LIGHT


## This frame's values for a held look light, drawn at the next present. NO_LIGHT: nothing
## happens. A stale handle (given back, or never asked): one fault, nothing changes.
##
## Example:
## [codeblock]
## pool.set_look(handle, stand_point, 0.6, 6.0, Color(1.0, 0.5, 0.2))
## [/codeblock]
func set_look(handle: int, position: Vector3, strength: float, reach: float,
		colour: Color) -> void:
	if handle == NO_LIGHT:
		return
	var index: int = _held_index(handle, _SET_LOOK)
	if index != NO_LIGHT:
		_hold(index, position, strength, reach, colour)


## Gives the light's place back and hides it at once (when not lent). NO_LIGHT: nothing happens.
## A stale handle: one fault, nothing changes. The handle is stale from here on.
##
## Example:
## [codeblock]
## pool.give_back(handle)
## handle = LightPool.NO_LIGHT
## [/codeblock]
func give_back(handle: int) -> void:
	if handle == NO_LIGHT:
		return
	var index: int = _held_index(handle, _GIVE_BACK)
	if index == NO_LIGHT:
		return
	_held[index] = 0
	_strengths[index] = 0.0
	_reach_faulted[index] = 0
	_uses[index] += 1
	_rooms[index] = -1
	_forget_piece(index)
	_looks_held -= 1
	if not _lent and _lights != null and _nodes[index].visible:
		_nodes[index].visible = false
		_lit -= 1


## Hands the pool what says which pieces are drawn (story 032; ADR-0020 Decision 3, the play-light
## row): `PieceCuller` once it exists, a `FakeDrawnPieces` in tests. From the next `present` a look
## light whose piece is not drawn and whose reach touches no drawn piece's box is left unlit for the
## frame; its place and handle stay held. The party's light is never left unlit by it. Null: no light
## is left unlit by the table. Handing another tests every light again.
##
## Example:
## [codeblock]
## bridge.light_pool().hand_drawn_pieces(culler)   # App, beside bridge.hand_far_row_source(culler)
## [/codeblock]
func hand_drawn_pieces(source: DrawnPieces) -> void:
	_drawn = source
	_cull_known.fill(0)
	_cull_hidden.fill(0)
	_pieces_of.fill(-1)
	if _drawn != null:
		_cull_serial = _drawn.row_serial()


## True when a ball of `radius` about `centre` touches `box` (its nearest point within `radius`).
## The box-against-sphere test of story 032.
##
## Example:
## [codeblock]
## LightPool.reach_touches(Vector3(12, 1, 0), 3.0, AABB(Vector3.ZERO, Vector3(10, 4, 10)))   # true
## [/codeblock]
static func reach_touches(centre: Vector3, radius: float, box: AABB) -> bool:
	var nearest: Vector3 = centre.clamp(box.position, box.end)
	return nearest.distance_squared_to(centre) <= radius * radius


## The render bridge's F6 present only: writes each light's visible, position, light_energy,
## omni_range and light_color from the values held. A light is shown when its place is held, its
## strength and reach are above 0 and room_light_reach_max is set, and (story 032) for a look light,
## when drawn pieces were handed, its piece (its last, when it stands in none) is drawn or its reach
## touches a drawn piece's box. That test is made again only in a frame the row's serial, the light's
## place or its reach changed. Writes nothing while lent. Allocates nothing.
##
## Example:
## [codeblock]
## _light_pool.present()   # in RenderBridge.present, after the sun, before the clocks
## [/codeblock]
func present() -> void:
	if _lent or _lights == null:
		return
	var lit: int = 0
	var row_changed: bool = false
	if _drawn != null:
		var serial: int = _drawn.row_serial()
		if serial != _cull_serial:
			_cull_serial = serial
			row_changed = true
	for i: int in LIGHTS_MADE:
		var light: OmniLight3D = _nodes[i]
		var shown: bool = _reach_set and _held[i] == 1 and _strengths[i] > 0.0 and _reaches[i] > 0.0
		if shown and i != _PARTY and _drawn != null and _left_unlit(i, row_changed):
			shown = false
		light.visible = shown
		if not shown:
			continue
		lit += 1
		light.position = _positions[i]
		light.light_energy = _strengths[i]
		light.omni_range = _reaches[i]
		light.light_color = _colours[i]
	_lit = lit


## The render bridge's F6 present only, after `present()` (story 030, ADR-0002 Decision 12): sets
## each lit light's `light_cull_mask` to its room's layer plus every room reached over a chain of openings
## each within its reach (`LightMasks.mask_of`), the room found through `view.room_at` at the light's place. A
## light at a point in no room keeps its last room; one that has stood in none keeps the engine's
## default mask. Writes nothing while lent (the warm-up's lights hold every layer).
##
## Example:
## [codeblock]
## _light_pool.present()
## _light_pool.apply_masks(manifest, place_view)
## [/codeblock]
func apply_masks(manifest: PlaceManifest, view: PlaceRenderView) -> void:
	if _lent or _lights == null or manifest == null or view == null:
		return
	for i: int in LIGHTS_MADE:
		var light: OmniLight3D = _nodes[i]
		if not light.visible:
			continue
		var room: int = view.room_at(_positions[i])
		if room >= 0:
			_rooms[i] = room
		if _rooms[i] < 0:
			continue
		light.light_cull_mask = LightMasks.mask_of(_rooms[i], _positions[i], _reaches[i], manifest, view, _mask_scratch)


## The warm-up only (story 025). Lights count lights (clamped to 0 to LIGHTS_MADE) at once:
## white, strength 1, all at position, every light layer in their mask; hides every other light
## at once. Answers how many are lit. Called again, it replaces the last lend. A reach above
## room_light_reach_max is one fault (once until a good reach) and is lit at that maximum; a
## reach of 0 or less lights none. While room_light_reach_max is null it lights none and writes
## one note in the pool's life. The play lights' values and places are kept.
##
## Example:
## [codeblock]
## for count: int in LightPool.LIGHTS_MADE + 1:   # one a slice
##     pool.lend(count, batch_centre, 4.0)
## pool.end_lend()
## [/codeblock]
func lend(count: int, position: Vector3, reach: float) -> int:
	if _lights == null:
		return 0
	_lent = true
	var lit: int = clampi(count, 0, LIGHTS_MADE)
	var lent_reach: float = reach
	if not _reach_set:
		lit = 0
		if not _lend_noted:
			_lend_noted = true
			_log_lend_unset()
	elif reach <= 0.0:
		lit = 0
	elif reach > _reach_max:
		lent_reach = _reach_max
		if not _lend_reach_faulted:
			_lend_reach_faulted = true
			_log_lend_reach(reach)
	else:
		_lend_reach_faulted = false
	for i: int in LIGHTS_MADE:
		var light: OmniLight3D = _nodes[i]
		if i >= lit:
			light.visible = false
			continue
		light.position = position
		light.light_energy = _LENT_STRENGTH
		light.omni_range = lent_reach
		light.light_color = Color.WHITE
		light.light_cull_mask = _ALL_LAYERS
		light.visible = true
	_lit = lit
	return lit


## Hides the lent lights at once; the next present draws the play lights again. Not lent:
## nothing happens.
##
## Example:
## [codeblock]
## pool.end_lend()   # the WarmUpTask, when DONE or abandoned
## [/codeblock]
func end_lend() -> void:
	if not _lent:
		return
	_lent = false
	_lit = 0
	if _lights == null:
		return
	for i: int in LIGHTS_MADE:
		_nodes[i].visible = false


## Lights shown now: by the last present, or by the lend while lent. For tests and debug.
##
## Example:
## [codeblock]
## assert(pool.lit_count() <= pool.look_max() + 1)
## [/codeblock]
func lit_count() -> int:
	return _lit


## Look lights held now, 0 to look_max().
##
## Example:
## [codeblock]
## var free_places: int = pool.look_max() - pool.looks_held()
## [/codeblock]
func looks_held() -> int:
	return _looks_held


## The fx_lights_max this pool took, after the check in _init.
##
## Example:
## [codeblock]
## LightPool.new(knobs, 8, logger).look_max()   # 7, and one fault
## [/codeblock]
func look_max() -> int:
	return _look_max


## Ends any lend, takes Lights from its parent and frees it and its lights. Safe to call twice
## (ADR-0005 Decision 10). The bridge's teardown calls it.
##
## Example:
## [codeblock]
## pool.teardown()
## [/codeblock]
func teardown() -> void:
	end_lend()
	if _lights != null and is_instance_valid(_lights):
		var parent: Node = _lights.get_parent()
		if parent != null:
			parent.remove_child(_lights)
		_lights.free()
	_lights = null
	_nodes.clear()
	_drawn = null
	_lit = 0


# Story 032: true when look light `index` is left unlit this frame by the table. Tested again only
# when the row, the light's place or its reach changed since its last test.
func _left_unlit(index: int, row_changed: bool) -> bool:
	if not row_changed and _cull_known[index] == 1 and _cull_positions[index] == _positions[index] \
			and _cull_reaches[index] == _reaches[index]:
		return _cull_hidden[index] == 1
	_cull_known[index] = 1
	_cull_positions[index] = _positions[index]
	_cull_reaches[index] = _reaches[index]
	var piece: int = _drawn.piece_at(_positions[index])
	if piece >= 0:
		_pieces_of[index] = piece
	var hidden: bool = _pieces_of[index] >= 0 and not _drawn.is_drawn(_pieces_of[index]) \
			and not _reach_touches_drawn(_positions[index], _reaches[index])
	_cull_hidden[index] = 1 if hidden else 0
	return hidden


# True when any drawn piece's box lies within `reach` of `centre`.
func _reach_touches_drawn(centre: Vector3, reach: float) -> bool:
	for b: int in _drawn.drawn_box_count():
		if reach_touches(centre, reach, _drawn.drawn_box(b)):
			return true
	return false


# A light taken or given back forgets its piece and its last table test.
func _forget_piece(index: int) -> void:
	_pieces_of[index] = -1
	_cull_known[index] = 0
	_cull_hidden[index] = 0


# The light index a handle names when it is held now, else one fault and NO_LIGHT.
func _held_index(handle: int, call: StringName) -> int:
	var index: int = handle & _INDEX_MASK
	if handle < 0 or index == _PARTY or index > _look_max or _held[index] == 0 \
			or (handle >> _INDEX_BITS) != _uses[index]:
		_log_stale(handle, call)
		return NO_LIGHT
	return index


# Holds a light's values with the reach rule (the amendment's point 5): a reach above the maximum
# is held at the maximum, and a lit light raises one fault until it is handed a good reach; while
# the knob is null a lit light raises one fault and present keeps it hidden.
func _hold(index: int, position: Vector3, strength: float, reach: float, colour: Color) -> void:
	_positions[index] = position
	_strengths[index] = strength
	_colours[index] = colour
	if not _reach_set:
		_reaches[index] = reach
		if strength > 0.0 and _reach_faulted[index] == 0:
			_reach_faulted[index] = 1
			_log_reach_unset(index)
		return
	if reach > _reach_max:
		_reaches[index] = _reach_max
		if strength > 0.0 and _reach_faulted[index] == 0:
			_reach_faulted[index] = 1
			_log_reach_over(index, reach)
		return
	_reaches[index] = reach
	_reach_faulted[index] = 0


func _log_look_max(fx_lights_max: int) -> void:
	_logger.fault(_TAG, "LightPool: fx_lights_max %d is outside 0 to %d; %d is used"
			% [fx_lights_max, LIGHTS_MADE - 1, _look_max])


func _log_refusal() -> void:
	var text: String = "LightPool: a look light was refused: all %d look lights are held" % _look_max
	if _warn_refusals:
		_logger.warn(_TAG, text)
	else:
		_logger.info(_TAG, text)


func _log_stale(handle: int, call: StringName) -> void:
	_logger.fault(_TAG, "LightPool: %s with a stale handle %d; nothing changes" % [call, handle])


func _log_reach_over(index: int, reach: float) -> void:
	_logger.fault(_TAG, "LightPool: light %d reach %.2f m is above room_light_reach_max %.2f m; drawn at the maximum"
			% [index, reach, _reach_max])


func _log_reach_unset(index: int) -> void:
	_logger.fault(_TAG, "LightPool: light %d handed a strength while room_light_reach_max is null; it stays hidden"
			% index)


func _log_lend_reach(reach: float) -> void:
	_logger.fault(_TAG, "LightPool: lend reach %.2f m is above room_light_reach_max %.2f m; lit at the maximum"
			% [reach, _reach_max])


func _log_lend_unset() -> void:
	_logger.info(_TAG, "LightPool: lend lights none: room_light_reach_max is null, so no light can be lit")
