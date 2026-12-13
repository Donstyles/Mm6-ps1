## Period rendering story 021 (ADR-0002 Decision 10): the blended surfaces draw in one fixed order by
## `render_priority`, water, then falls, then mist, then a place's glows, then all fight cards, kept in
## one place (`RenderPriorities`). Every value sits above the opaque surfaces' 0 and inside the engine's
## range, mist has its own value though it is drawn by `spatial_env_fall`, and every fight card shares
## one value. The picture of the order is `tests/picture/render_plain_surfaces_picture.gd`'s.
extends "res://tests/support/test_case.gd"

## Decision 10's order, back to front: what draws first comes first.
const ORDER: Array[StringName] = [&"water", &"fall", &"mist", &"glow", &"fight_card"]


func test_the_order_is_water_falls_mist_glows_then_fight_cards() -> void:
	# Arrange
	var values: Array[int] = []
	# Act
	for kind: StringName in ORDER:
		values.append(RenderPriorities.of(kind))
	# Assert
	for i: int in range(1, values.size()):
		assert_true(values[i] > values[i - 1], "%s (%d) draws after %s (%d)" % [ORDER[i], values[i], ORDER[i - 1], values[i - 1]])


func test_the_constants_are_the_values_of_their_kinds() -> void:
	assert_eq(RenderPriorities.of(&"water"), RenderPriorities.WATER)
	assert_eq(RenderPriorities.of(&"fall"), RenderPriorities.FALL)
	assert_eq(RenderPriorities.of(&"mist"), RenderPriorities.MIST)
	assert_eq(RenderPriorities.of(&"glow"), RenderPriorities.GLOW)
	assert_eq(RenderPriorities.of(&"fight_card"), RenderPriorities.FIGHT_CARD)


func test_every_value_is_above_the_opaque_surfaces_and_inside_the_engine_range() -> void:
	for kind: StringName in ORDER:
		var value: int = RenderPriorities.of(kind)
		assert_true(value > RenderPriorities.OPAQUE, "%s (%d) above the opaque surfaces' %d" % [kind, value, RenderPriorities.OPAQUE])
		assert_le(value, Material.RENDER_PRIORITY_MAX, String(kind))


func test_mist_has_its_own_value_apart_from_falls() -> void:
	assert_ne(RenderPriorities.MIST, RenderPriorities.FALL)


func test_the_order_list_names_every_kind_once_in_order() -> void:
	assert_eq(RenderPriorities.ORDER, ORDER)


func test_an_unknown_kind_is_opaque() -> void:
	assert_eq(RenderPriorities.of(&"lava"), RenderPriorities.OPAQUE)
