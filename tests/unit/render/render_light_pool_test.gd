## Period rendering story 012 (ADR-0002 Decision 4, Key Interfaces and Guidelines; the amendment
## of 2026-12-14, "`LightPool`'s interface"): `LightPool` makes 8 shadowless `OmniLight3D` once,
## light 0 the party's and lights 1 to `fx_lights_max` the looks'. Look lights are counted by
## place held, so the newest ask past `look_max()` is refused and the party's light never is;
## strength or reach 0 hides a light at the next `present`; a stale handle is one fault; a reach
## above `room_light_reach_max` is one fault and drawn at that maximum; while that knob is null a
## lit light is one fault and stays hidden; `lend` and `end_lend` hide and restore the play
## lights; nothing is allocated after `_init` on the normal path. The bridge makes the pool in
## `setup`, adds `Lights` under `WorldViewport`, and its `present` writes the lights.
## `room_light_reach_max` is null in the shipped data (lead decision 12), so the tests set one.
extends "res://tests/support/test_case.gd"

## The reach maximum the tests set (the shipped value is null until 11 Spells and schools).
const REACH_MAX: float = 8.0
## ADR-0002 Decision 4: 7 look lights and the party's, 8 in all.
const LOOK_MAX: int = 7
## Criterion 2's look light.
const STRENGTH: float = 0.6
const REACH: float = 6.0
const COLOUR: Color = Color(1.0, 0.5, 0.2)
const AT: Vector3 = Vector3(2.0, 1.5, -3.0)
## The party's light in these tests.
const PARTY_AT: Vector3 = Vector3(0.0, 1.6, 0.0)
const PARTY_STRENGTH: float = 1.0
const PARTY_REACH: float = 5.0
const PARTY_COLOUR: Color = Color(1.0, 0.8, 0.6)
## A reach past REACH_MAX.
const TOO_FAR: float = 12.0
## Light values are held as 32-bit floats by the engine.
const TOLERANCE: float = 0.0001
## Every light layer, as a lent light's mask holds them.
const ALL_LAYERS: int = 0xFFFFFFFF
## Rounds of every hot call for the allocation check.
const ROUNDS: int = 200
## Functions of light_pool.gd allowed to allocate: made once, freeing, or building log text.
const ALLOWED_TO_ALLOCATE: Array[String] = ["_init", "teardown"]
const LOG_TEXT_PREFIX: String = "_log_"
## Constructs that allocate on the heap in GDScript (indexing a packed array does not).
const ALLOCATING: Array[String] = ["{", "\"", "'", "%", ".new(", "str(", "Array", "Dictionary",
		"Packed", "String", "load(", "duplicate(", "append(", "resize(", "range(", "get_children(",
		"func(", "get_node("]

var _sink: RecordingLogSink
var _pools: Array[LightPool] = []
var _rigs: Array[RenderRig] = []
var _nodes: Array[Node] = []


func before_each() -> void:
	_sink = RecordingLogSink.new()


func after_each() -> void:
	for pool: LightPool in _pools:
		pool.teardown()
	_pools.clear()
	for rig: RenderRig in _rigs:
		rig.free_all()
	_rigs.clear()
	for node: Node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()


func _pool(fx_lights_max: int = LOOK_MAX, reach_max: Variant = REACH_MAX) -> LightPool:
	var knobs: RenderKnobs = RenderDataFactory.record({"room_light_reach_max": reach_max})
	var pool: LightPool = LightPool.new(knobs, fx_lights_max, Log.new(_sink))
	_pools.append(pool)
	return pool


func _rig(fx_lights_max: int = LOOK_MAX) -> RenderRig:
	var rig: RenderRig = RenderRig.new({"room_light_reach_max": REACH_MAX},
			RecordingShaderGlobalWriter.new())
	rig.fx_lights_max = fx_lights_max
	_rigs.append(rig)
	rig.set_up()
	return rig


func _light(pool: LightPool, index: int) -> OmniLight3D:
	return pool.lights_node().get_child(index) as OmniLight3D


func _shown(pool: LightPool) -> int:
	var shown: int = 0
	for child: Node in pool.lights_node().get_children():
		if (child as OmniLight3D).visible:
			shown += 1
	return shown


func _lit_party(pool: LightPool) -> void:
	pool.set_party(PARTY_AT, PARTY_STRENGTH, PARTY_REACH, PARTY_COLOUR)


func _entries_at(level: int) -> int:
	var count: int = 0
	for entry: Array in _sink.entries:
		if entry[0] == level:
			count += 1
	return count


static func _refusal_level() -> int:
	return Log.Level.WARN if OS.is_debug_build() else Log.Level.INFO


func test_init_makes_eight_shadowless_lights_hidden_at_strength_0() -> void:
	# Arrange / Act
	var pool: LightPool = _pool()
	# Assert
	var lights: Node3D = pool.lights_node()
	assert_eq(lights.name, &"Lights")
	assert_eq(lights.position, Vector3.ZERO, "Lights stays at the origin")
	assert_eq(lights.rotation, Vector3.ZERO, "Lights has no rotation")
	assert_null(lights.get_parent(), "not in the tree until the bridge adds it")
	assert_eq(lights.get_child_count(), LightPool.LIGHTS_MADE)
	assert_eq(LightPool.LIGHTS_MADE, 8)
	for i: int in lights.get_child_count():
		var light: OmniLight3D = lights.get_child(i) as OmniLight3D
		if not assert_not_null(light, "child %d is an OmniLight3D" % i):
			continue
		assert_false(light.shadow_enabled, "light %d: shadow off" % i)
		assert_eq(light.omni_attenuation, 1.0, "light %d: attenuation 1" % i)
		assert_eq(light.light_energy, 0.0, "light %d: energy 0" % i)
		assert_false(light.visible, "light %d: hidden" % i)
	assert_eq(pool.look_max(), LOOK_MAX)
	assert_eq(pool.looks_held(), 0)
	assert_eq(pool.lit_count(), 0)
	assert_eq(_sink.entries.size(), 0, "nothing logged: %s" % [_sink.entries])


func test_ac1_nine_asks_at_seven_refuse_the_newest_two_and_keep_the_party_light() -> void:
	# Arrange
	var pool: LightPool = _pool(LOOK_MAX)
	_lit_party(pool)
	# Act
	var handles: Array[int] = []
	for i: int in LOOK_MAX + 2:
		handles.append(pool.ask())
	for i: int in LOOK_MAX:
		pool.set_look(handles[i], AT, STRENGTH, REACH, COLOUR)
	pool.present()
	# Assert
	for i: int in LOOK_MAX:
		assert_ne(handles[i], LightPool.NO_LIGHT, "ask %d is granted" % (i + 1))
		assert_eq(handles.count(handles[i]), 1, "ask %d has its own handle" % (i + 1))
	assert_eq(handles[LOOK_MAX], LightPool.NO_LIGHT, "the 8th ask is refused")
	assert_eq(handles[LOOK_MAX + 1], LightPool.NO_LIGHT, "the 9th ask is refused")
	assert_eq(_sink.entries.size(), 2, "one line for each refusal: %s" % [_sink.entries])
	assert_eq(_entries_at(_refusal_level()), 2, "refusals are warnings in a debug build")
	assert_eq(_sink.fault_count(), 0)
	assert_eq(pool.looks_held(), LOOK_MAX, "the 7 held lights stay held")
	assert_eq(pool.lights_node().get_child_count(), 8, "no more than 8 lights alive")
	assert_eq(pool.lit_count(), 8, "the party's and the 7 looks' are lit")
	assert_eq(_shown(pool), 8)
	assert_true(_light(pool, 0).visible, "the party's light is among them")
	assert_almost_eq(_light(pool, 0).light_energy, PARTY_STRENGTH, TOLERANCE)


func test_ac1_fx_lights_max_8_is_one_fault_and_seven_are_taken() -> void:
	# Act
	var pool: LightPool = _pool(8)
	# Assert
	assert_eq(_sink.fault_count(), 1, str(_sink.entries))
	assert_eq(pool.look_max(), 7, "the nearest end is used")


func test_fx_lights_max_below_0_is_one_fault_and_0_is_taken() -> void:
	# Act
	var pool: LightPool = _pool(-1)
	# Assert
	assert_eq(_sink.fault_count(), 1, str(_sink.entries))
	assert_eq(pool.look_max(), 0)


func test_fx_lights_max_0_holds_the_party_light_only() -> void:
	# Arrange
	var pool: LightPool = _pool(0)
	_lit_party(pool)
	# Act
	var handle: int = pool.ask()
	pool.present()
	# Assert
	assert_eq(handle, LightPool.NO_LIGHT)
	assert_eq(_sink.entries.size(), 1, "one refusal line")
	assert_eq(_sink.fault_count(), 0)
	assert_eq(pool.lit_count(), 1)
	assert_true(_light(pool, 0).visible)


func test_the_party_light_is_lit_while_every_look_place_is_held() -> void:
	# Arrange
	var pool: LightPool = _pool(LOOK_MAX)
	for i: int in LOOK_MAX:
		pool.set_look(pool.ask(), AT, STRENGTH, REACH, COLOUR)
	# Act
	_lit_party(pool)
	pool.present()
	# Assert
	var party: OmniLight3D = _light(pool, 0)
	assert_true(party.visible, "never refused")
	assert_eq(party.position, PARTY_AT)
	assert_almost_eq(party.light_energy, PARTY_STRENGTH, TOLERANCE)
	assert_almost_eq(party.omni_range, PARTY_REACH, TOLERANCE)
	assert_eq(party.light_color, PARTY_COLOUR)
	assert_eq(pool.lit_count(), 8)
	assert_eq(_sink.entries.size(), 0)


func test_an_asked_light_is_hidden_until_set_look_gives_it_a_strength() -> void:
	# Arrange
	var pool: LightPool = _pool()
	# Act
	var handle: int = pool.ask()
	pool.present()
	# Assert
	assert_ne(handle, LightPool.NO_LIGHT)
	assert_eq(pool.lit_count(), 0)
	assert_eq(_shown(pool), 0)
	assert_eq(pool.looks_held(), 1)


func test_ac2_the_bridge_present_writes_a_look_light_shadowless_at_its_values() -> void:
	# Arrange
	var rig: RenderRig = _rig()
	var pool: LightPool = rig.bridge.light_pool()
	if not assert_not_null(pool, "the bridge makes the pool in setup"):
		return
	var handle: int = pool.ask()
	pool.set_look(handle, AT, STRENGTH, REACH, COLOUR)
	var before: int = _shown(pool)
	# Act
	rig.bridge.present(ClockView.new())
	# Assert
	assert_eq(before, 0, "nothing is written before present")
	var shown: Array[OmniLight3D] = []
	for child: Node in pool.lights_node().get_children():
		if (child as OmniLight3D).visible:
			shown.append(child as OmniLight3D)
	if not assert_eq(shown.size(), 1, "one light shown"):
		return
	var light: OmniLight3D = shown[0]
	assert_ne(light, _light(pool, 0), "not the party's light")
	assert_false(light.shadow_enabled, "shadow off")
	assert_eq(light.omni_attenuation, 1.0)
	assert_almost_eq(light.omni_range, REACH, TOLERANCE)
	assert_almost_eq(light.light_energy, STRENGTH, TOLERANCE)
	assert_eq(light.light_color, COLOUR)
	assert_eq(light.position, AT)
	assert_eq(pool.lit_count(), 1)
	assert_eq(rig.sink.entries.size(), 0, str(rig.sink.entries))


func test_ac2_strength_0_hides_the_light_at_the_next_present_and_it_keeps_its_place() -> void:
	# Arrange
	var rig: RenderRig = _rig()
	var pool: LightPool = rig.bridge.light_pool()
	var handle: int = pool.ask()
	pool.set_look(handle, AT, STRENGTH, REACH, COLOUR)
	rig.bridge.present(ClockView.new())
	# Act
	pool.set_look(handle, AT, 0.0, REACH, COLOUR)
	var before_present: int = _shown(pool)
	rig.bridge.present(ClockView.new())
	# Assert
	assert_eq(before_present, 1, "hidden at the next present, not at once")
	assert_eq(_shown(pool), 0, "hidden")
	assert_eq(pool.lit_count(), 0, "no longer counted")
	assert_eq(pool.looks_held(), 1, "it keeps its place until given back")
	assert_eq(rig.sink.entries.size(), 0)


func test_reach_0_hides_the_light_at_the_next_present() -> void:
	# Arrange
	var pool: LightPool = _pool()
	var handle: int = pool.ask()
	pool.set_look(handle, AT, STRENGTH, REACH, COLOUR)
	pool.present()
	# Act
	pool.set_look(handle, AT, STRENGTH, 0.0, COLOUR)
	pool.present()
	# Assert
	assert_eq(_shown(pool), 0)
	assert_eq(pool.lit_count(), 0)
	assert_eq(_sink.entries.size(), 0, "reach 0 is a hidden light, not a fault")


func test_values_are_held_until_handed_again() -> void:
	# Arrange
	var pool: LightPool = _pool()
	pool.set_look(pool.ask(), AT, STRENGTH, REACH, COLOUR)
	_lit_party(pool)
	# Act
	for i: int in 3:
		pool.present()
	# Assert
	assert_eq(pool.lit_count(), 2)
	assert_eq(_shown(pool), 2)
	assert_almost_eq(_light(pool, 0).light_energy, PARTY_STRENGTH, TOLERANCE)


func test_ac2_a_reach_above_the_maximum_is_one_fault_and_drawn_at_the_maximum() -> void:
	# Arrange
	var pool: LightPool = _pool()
	var handle: int = pool.ask()
	# Act
	for i: int in 3:
		pool.set_look(handle, AT, STRENGTH, TOO_FAR, COLOUR)
		pool.present()
	# Assert
	assert_eq(_sink.fault_count(), 1, "one fault, not one a frame: %s" % [_sink.entries])
	assert_eq(_sink.entries.size(), 1)
	assert_eq(pool.lit_count(), 1, "still drawn")
	var drawn: OmniLight3D = null
	for child: Node in pool.lights_node().get_children():
		if (child as OmniLight3D).visible:
			drawn = child as OmniLight3D
	if assert_not_null(drawn):
		assert_almost_eq(drawn.omni_range, REACH_MAX, TOLERANCE, "never past the maximum")


func test_a_good_reach_lets_a_later_reach_above_the_maximum_fault_again() -> void:
	# Arrange
	var pool: LightPool = _pool()
	pool.set_party(PARTY_AT, PARTY_STRENGTH, TOO_FAR, PARTY_COLOUR)
	pool.present()
	# Act
	pool.set_party(PARTY_AT, PARTY_STRENGTH, PARTY_REACH, PARTY_COLOUR)
	pool.present()
	var drawn_reach: float = _light(pool, 0).omni_range
	pool.set_party(PARTY_AT, PARTY_STRENGTH, TOO_FAR, PARTY_COLOUR)
	pool.present()
	# Assert
	assert_almost_eq(drawn_reach, PARTY_REACH, TOLERANCE)
	assert_eq(_sink.fault_count(), 2, str(_sink.entries))
	assert_almost_eq(_light(pool, 0).omni_range, REACH_MAX, TOLERANCE)


func test_a_null_reach_knob_is_one_fault_per_lit_light_and_they_stay_hidden() -> void:
	# Arrange
	var pool: LightPool = _pool(LOOK_MAX, null)
	var handle: int = pool.ask()
	# Act
	for i: int in 3:
		_lit_party(pool)
		pool.set_look(handle, AT, STRENGTH, REACH, COLOUR)
		pool.present()
	# Assert
	assert_eq(_sink.fault_count(), 2, "one for the party's light, one for the look's: %s" % [_sink.entries])
	for entry: Array in _sink.entries:
		assert_true(String(entry[2]).contains("room_light_reach_max"), "names the knob: %s" % entry[2])
	assert_eq(pool.lit_count(), 0)
	assert_eq(_shown(pool), 0)


func test_a_null_reach_knob_raises_nothing_at_strength_0() -> void:
	# Arrange
	var pool: LightPool = _pool(LOOK_MAX, null)
	# Act
	pool.set_party(PARTY_AT, 0.0, PARTY_REACH, PARTY_COLOUR)
	pool.set_look(pool.ask(), AT, 0.0, REACH, COLOUR)
	pool.present()
	# Assert
	assert_eq(_sink.entries.size(), 0, str(_sink.entries))


func test_a_stale_handle_is_one_fault_and_changes_nothing() -> void:
	# Arrange
	var pool: LightPool = _pool()
	var old: int = pool.ask()
	pool.give_back(old)
	var fresh: int = pool.ask()
	pool.set_look(fresh, AT, STRENGTH, REACH, COLOUR)
	# Act
	pool.set_look(old, AT, 0.0, REACH, COLOUR)
	var after_set: int = _sink.fault_count()
	pool.give_back(old)
	var after_give_back: int = _sink.fault_count()
	pool.set_look(old + 1000, AT, 0.0, REACH, COLOUR)
	pool.present()
	# Assert
	assert_ne(fresh, old, "a light handed out again has a new handle")
	assert_eq(after_set, 1, "set_look on a stale handle: one fault")
	assert_eq(after_give_back, 2, "give_back on a stale handle: one fault")
	assert_eq(_sink.fault_count(), 3, "a never-asked handle: one fault")
	assert_eq(pool.looks_held(), 1, "the fresh light is still held")
	assert_eq(pool.lit_count(), 1, "and still lit at its own values")


func test_no_light_handed_to_set_look_or_give_back_does_nothing() -> void:
	# Arrange
	var pool: LightPool = _pool()
	pool.set_look(pool.ask(), AT, STRENGTH, REACH, COLOUR)
	# Act
	pool.set_look(LightPool.NO_LIGHT, AT, STRENGTH, REACH, COLOUR)
	pool.give_back(LightPool.NO_LIGHT)
	pool.present()
	# Assert
	assert_eq(_sink.entries.size(), 0, str(_sink.entries))
	assert_eq(pool.looks_held(), 1)
	assert_eq(pool.lit_count(), 1)


func test_give_back_hides_the_light_and_frees_a_place_for_the_next_ask() -> void:
	# Arrange
	var pool: LightPool = _pool()
	var handles: Array[int] = []
	for i: int in LOOK_MAX:
		handles.append(pool.ask())
		pool.set_look(handles[i], AT, STRENGTH, REACH, COLOUR)
	pool.present()
	# Act
	pool.give_back(handles[2])
	pool.present()
	var lit_after: int = pool.lit_count()
	var again: int = pool.ask()
	pool.present()
	# Assert
	assert_eq(lit_after, LOOK_MAX - 1, "the given-back light is hidden")
	assert_ne(again, LightPool.NO_LIGHT, "the place is free again")
	assert_eq(pool.looks_held(), LOOK_MAX)
	assert_eq(pool.lit_count(), LOOK_MAX - 1, "the re-asked light is hidden until set_look")
	assert_eq(_sink.entries.size(), 0, str(_sink.entries))


func test_lend_lights_at_once_and_hides_the_play_lights() -> void:
	# Arrange
	var pool: LightPool = _pool()
	_lit_party(pool)
	pool.set_look(pool.ask(), AT, STRENGTH, REACH, COLOUR)
	pool.set_look(pool.ask(), AT, STRENGTH, REACH, COLOUR)
	pool.present()
	# Act
	var lit: int = pool.lend(5, AT, REACH)
	# Assert
	assert_eq(lit, 5)
	assert_eq(pool.lit_count(), 5)
	assert_eq(_shown(pool), 5)
	for i: int in LightPool.LIGHTS_MADE:
		var light: OmniLight3D = _light(pool, i)
		if i >= 5:
			assert_false(light.visible, "light %d hidden" % i)
			continue
		assert_true(light.visible, "light %d lent" % i)
		assert_eq(light.position, AT)
		assert_almost_eq(light.light_energy, 1.0, TOLERANCE)
		assert_almost_eq(light.omni_range, REACH, TOLERANCE)
		assert_eq(light.light_color, Color.WHITE)
		assert_eq(light.light_cull_mask, ALL_LAYERS, "every light layer")
	assert_eq(_sink.entries.size(), 0, str(_sink.entries))


func test_present_writes_nothing_while_lent_and_the_play_calls_still_work() -> void:
	# Arrange
	var pool: LightPool = _pool()
	_lit_party(pool)
	pool.lend(3, AT, REACH)
	# Act
	var handle: int = pool.ask()
	pool.set_look(handle, PARTY_AT, STRENGTH, REACH, COLOUR)
	pool.present()
	# Assert
	assert_ne(handle, LightPool.NO_LIGHT, "ask works while lent")
	assert_eq(pool.lit_count(), 3)
	assert_eq(_light(pool, 0).position, AT, "the lent light is not overwritten")
	assert_almost_eq(_light(pool, 0).light_energy, 1.0, TOLERANCE)
	assert_eq(_sink.entries.size(), 0, str(_sink.entries))


func test_end_lend_hides_the_lent_lights_and_the_next_present_draws_the_play_lights() -> void:
	# Arrange
	var pool: LightPool = _pool()
	_lit_party(pool)
	pool.set_look(pool.ask(), AT, STRENGTH, REACH, COLOUR)
	pool.present()
	pool.lend(LightPool.LIGHTS_MADE, AT, REACH)
	# Act
	pool.end_lend()
	var shown_after_end: int = _shown(pool)
	var lit_after_end: int = pool.lit_count()
	pool.present()
	# Assert
	assert_eq(shown_after_end, 0, "hidden at once")
	assert_eq(lit_after_end, 0)
	assert_eq(pool.lit_count(), 2, "the play lights are back")
	assert_eq(_light(pool, 0).position, PARTY_AT)
	assert_almost_eq(_light(pool, 0).light_energy, PARTY_STRENGTH, TOLERANCE)
	assert_eq(_light(pool, 0).light_color, PARTY_COLOUR)


func test_lend_again_replaces_the_last_and_clamps_its_count() -> void:
	# Arrange
	var pool: LightPool = _pool()
	# Act
	var many: int = pool.lend(LightPool.LIGHTS_MADE + 1, AT, REACH)
	var shown_many: int = _shown(pool)
	var few: int = pool.lend(2, AT, REACH)
	var shown_few: int = _shown(pool)
	var none: int = pool.lend(-1, AT, REACH)
	# Assert
	assert_eq(many, LightPool.LIGHTS_MADE)
	assert_eq(shown_many, LightPool.LIGHTS_MADE)
	assert_eq(few, 2)
	assert_eq(shown_few, 2, "the second lend replaces the first")
	assert_eq(none, 0)
	assert_eq(_shown(pool), 0)


func test_lend_with_a_null_reach_knob_lights_none_with_one_note() -> void:
	# Arrange
	var pool: LightPool = _pool(LOOK_MAX, null)
	# Act
	var lit: int = pool.lend(4, AT, REACH)
	# Assert
	assert_eq(lit, 0)
	assert_eq(_shown(pool), 0)
	assert_eq(_sink.entries.size(), 1, str(_sink.entries))
	assert_eq(_entries_at(Log.Level.INFO), 1, "a note, not a fault")


func test_end_lend_when_not_lent_does_nothing() -> void:
	# Arrange
	var pool: LightPool = _pool()
	_lit_party(pool)
	pool.present()
	# Act
	pool.end_lend()
	# Assert
	assert_eq(pool.lit_count(), 1)
	assert_true(_light(pool, 0).visible)
	assert_eq(_sink.entries.size(), 0)


func test_no_call_after_init_makes_an_object_or_allocates() -> void:
	# Arrange
	var pool: LightPool = _pool()
	_hot_round(pool)
	var memory_before: int = OS.get_static_memory_usage()
	var objects_before: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	# Act
	for i: int in ROUNDS:
		_hot_round(pool)
	# Assert
	assert_eq(Performance.get_monitor(Performance.OBJECT_COUNT) - objects_before, 0.0, "objects made")
	assert_eq(OS.get_static_memory_usage() - memory_before, 0, "bytes allocated")
	assert_eq(_sink.entries.size(), 0, "the normal path logs nothing")


## A short-lived allocation is freed before any memory reading, so the source is checked too:
## every function of the script but `_init`, `teardown` and the `_log_` helpers that build log
## text, read from the loaded script (no file access), comment text dropped.
func test_no_function_on_the_normal_path_holds_an_allocating_construct() -> void:
	var source: String = (LightPool as Script).source_code
	var lines: PackedStringArray = source.split("\n")
	var checked: int = 0
	var name: String = ""
	for line: String in lines:
		if line.begins_with("func ") or line.begins_with("static func "):
			name = line.substr(line.find("func ") + 5).get_slice("(", 0)
			if name in ALLOWED_TO_ALLOCATE or name.begins_with(LOG_TEXT_PREFIX):
				name = ""
			else:
				checked += 1
			continue
		if not line.begins_with("\t") and not line.strip_edges().is_empty():
			name = ""
			continue
		if name.is_empty():
			continue
		var code: String = line.get_slice("#", 0)
		for construct: String in ALLOCATING:
			assert_false(code.contains(construct), "%s holds %s: %s" % [name, construct, line.strip_edges()])
	assert_ge(checked, 10, "the hot calls and their helpers were found")


func _hot_round(pool: LightPool) -> void:
	pool.set_party(PARTY_AT, PARTY_STRENGTH, PARTY_REACH, PARTY_COLOUR)
	var first: int = pool.ask()
	var second: int = pool.ask()
	pool.set_look(first, AT, STRENGTH, REACH, COLOUR)
	pool.set_look(second, AT, 0.0, REACH, COLOUR)
	pool.present()
	pool.give_back(first)
	pool.lend(3, AT, REACH)
	pool.present()
	pool.end_lend()
	pool.present()
	pool.give_back(second)


func test_teardown_frees_lights_from_its_parent_and_is_safe_twice() -> void:
	# Arrange
	var pool: LightPool = _pool()
	var parent: Node3D = Node3D.new()
	_nodes.append(parent)
	var lights: Node3D = pool.lights_node()
	parent.add_child(lights)
	pool.lend(2, AT, REACH)
	# Act
	pool.teardown()
	pool.teardown()
	# Assert
	assert_eq(parent.get_child_count(), 0, "Lights is taken from its parent")
	assert_false(is_instance_valid(lights), "Lights and its lights are freed")
	assert_eq(_sink.entries.size(), 0)


func test_the_bridge_adds_lights_under_world_viewport_and_its_teardown_frees_it() -> void:
	# Arrange
	var rig: RenderRig = _rig(8)
	var pool: LightPool = rig.bridge.light_pool()
	if not assert_not_null(pool):
		return
	var lights: Node3D = pool.lights_node()
	# Assert (setup)
	assert_eq(lights.get_parent(), rig.viewport, "Lights sits under WorldViewport")
	assert_eq(pool.look_max(), 7, "the bridge hands fx_lights_max on")
	assert_eq(rig.sink.fault_count(), 1, "fx_lights_max 8 refused at setup: %s" % [rig.sink.entries])
	# Act
	rig.bridge.teardown()
	# Assert (teardown)
	assert_null(rig.bridge.light_pool())
	assert_false(is_instance_valid(lights))
	assert_eq(rig.viewport.get_child_count(), 0)
