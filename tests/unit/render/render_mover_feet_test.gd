## Period rendering story 004 (ADR-0002 Key Interfaces, "The shade patch and the skirt";
## `MoverFeet`): `write(patches, skirts)` puts at most 16 patches and skirts into the 16 by 4
## `mover_feet` image in the record's row layout (row 0: feet x, y, z, half along; row 1: facing
## x, z, half across, strength; row 2: the skirt's centre x, y, z, strength; row 3: its axis x, z,
## half along, half across), leaves every other texel at zero strength, updates the one texture
## and sets `mover_count` to the larger count written. The image is read from `MoverFeet.image()`:
## the headless renderer keeps no texture data (probed on 4.7.2: `get_image` on the updated
## texture answers zeros headless, the written values under windowed Compatibility), so the update
## is seen through the texture's `changed` signal, its RID and its identity. `mover_count` is read
## from a recording writer (the headless renderer keeps no global values).
extends "res://tests/support/test_case.gd"

## Each value passes through 32-bit floats both in the record and in the texel, so they compare equal.
const FEET_A: Vector3 = Vector3(1.5, -2.25, 30.5)
const FACING_A: Vector2 = Vector2(0.6, -0.8)
const FEET_B: Vector3 = Vector3(-40.75, 0.5, 2.0)
const FACING_B: Vector2 = Vector2(-1.0, 0.0)
const SKIRT_AT: Vector3 = Vector3(1.75, -2.0, 31.0)
const SKIRT_AXIS: Vector2 = Vector2(0.0, 1.0)
const NONE: Color = Color(0.0, 0.0, 0.0, 0.0)
## One more than `MoverFeet.WIDTH`'s 16 (ADR-0002: 16 entries at most).
const ONE_TOO_MANY: int = 17

var _globals: RecordingShaderGlobalWriter
var _sink: RecordingLogSink
var _changes: int = 0


func before_each() -> void:
	_globals = RecordingShaderGlobalWriter.new()
	_sink = RecordingLogSink.new()
	_changes = 0


func _feet(knob_overrides: Dictionary = {}) -> MoverFeet:
	var knobs: RenderKnobs = RenderDataFactory.record(knob_overrides)
	return MoverFeet.new(knobs, _globals, Log.new(_sink))


static func _patch(centre: Vector3, facing: Vector2, half_along: float, half_across: float,
		strength: float) -> FeetPatch:
	var patch: FeetPatch = FeetPatch.new()
	patch.centre = centre
	patch.facing = facing
	patch.half_along = half_along
	patch.half_across = half_across
	patch.strength = strength
	return patch


static func _skirt(centre: Vector3, axis: Vector2, half_along: float, half_across: float,
		strength: float) -> FeetSkirt:
	var skirt: FeetSkirt = FeetSkirt.new()
	skirt.centre = centre
	skirt.axis = axis
	skirt.half_along = half_along
	skirt.half_across = half_across
	skirt.strength = strength
	return skirt


static func _patches(count: int) -> Array[FeetPatch]:
	var out: Array[FeetPatch] = []
	for i: int in count:
		out.append(_patch(Vector3(float(i), 0.0, 0.0), FACING_B, 0.5, 0.25, 0.75))
	return out


func _count_change() -> void:
	_changes += 1


func _assert_column_empty(image: Image, column: int, first_row: int) -> void:
	for row: int in range(first_row, MoverFeet.HEIGHT):
		assert_eq(image.get_pixel(column, row), NONE, "texel (%d, %d) is empty" % [column, row])


func test_two_patches_and_one_skirt_fill_their_rows_and_nothing_else() -> void:
	# Arrange
	var feet: MoverFeet = _feet()
	var texture: ImageTexture = feet.texture()
	var image: Image = feet.image()
	var rid: RID = texture.get_rid()
	texture.changed.connect(_count_change)
	var patches: Array[FeetPatch] = [
		_patch(FEET_A, FACING_A, 0.5, 0.375, 0.85),
		_patch(FEET_B, FACING_B, 0.75, 0.25, 0.5),
	]
	var skirts: Array[FeetSkirt] = [_skirt(SKIRT_AT, SKIRT_AXIS, 1.25, 0.5, 0.5)]
	# Act
	feet.write(patches, skirts)
	# Assert: column 0, all four rows.
	assert_eq(image.get_pixel(0, 0), Color(1.5, -2.25, 30.5, 0.5), "row 0: feet and half along")
	assert_eq(image.get_pixel(0, 1), Color(0.6, -0.8, 0.375, 0.85), "row 1: facing, half across, strength")
	assert_eq(image.get_pixel(0, 2), Color(1.75, -2.0, 31.0, 0.5), "row 2: skirt centre and strength")
	assert_eq(image.get_pixel(0, 3), Color(0.0, 1.0, 1.25, 0.5), "row 3: axis, half along, half across")
	# Column 1: the second patch, no skirt.
	assert_eq(image.get_pixel(1, 0), Color(-40.75, 0.5, 2.0, 0.75), "column 1 row 0")
	assert_eq(image.get_pixel(1, 1), Color(-1.0, 0.0, 0.25, 0.5), "column 1 row 1")
	_assert_column_empty(image, 1, 2)
	for column: int in range(2, MoverFeet.WIDTH):
		_assert_column_empty(image, column, 0)
	assert_eq(_globals.int_values_of(RenderBridge.MOVER_COUNT), [2] as Array[int], "mover_count 2")
	# The same image and texture, updated once.
	assert_true(feet.image() == image, "no new image made by write")
	assert_true(feet.texture() == texture, "no new texture made by write")
	assert_eq(texture.get_rid(), rid, "the texture's RID is unchanged")
	assert_eq(_changes, 1, "the texture was updated once")
	assert_eq(_sink.entries.size(), 0, "nothing logged")


func test_a_shorter_write_empties_the_columns_the_last_one_used() -> void:
	# Arrange
	var feet: MoverFeet = _feet()
	feet.write(_patches(5), [_skirt(SKIRT_AT, SKIRT_AXIS, 1.25, 0.5, 0.5)] as Array[FeetSkirt])
	feet.texture().changed.connect(_count_change)
	# Act
	feet.write(_patches(1), [] as Array[FeetSkirt])
	# Assert
	var image: Image = feet.image()
	assert_eq(image.get_pixel(0, 1).a, 0.75, "column 0 still holds the one patch")
	_assert_column_empty(image, 0, 2)
	for column: int in range(1, MoverFeet.WIDTH):
		_assert_column_empty(image, column, 0)
	assert_eq(_globals.int_values_of(RenderBridge.MOVER_COUNT), [5, 1] as Array[int])
	assert_eq(_changes, 1, "the texture was updated once more")


func test_seventeen_patches_write_the_first_sixteen_and_log_one_fault() -> void:
	# Arrange
	var feet: MoverFeet = _feet()
	var patches: Array[FeetPatch] = _patches(ONE_TOO_MANY)
	# Act
	feet.write(patches, [] as Array[FeetSkirt])
	# Assert
	var image: Image = feet.image()
	for column: int in MoverFeet.WIDTH:
		assert_eq(image.get_pixel(column, 0).r, float(column), "column %d holds patch %d" % [column, column])
		assert_eq(image.get_pixel(column, 1).a, 0.75, "column %d at the patch's strength" % column)
	assert_eq(_globals.int_values_of(RenderBridge.MOVER_COUNT), [MoverFeet.WIDTH] as Array[int], "mover_count 16")
	assert_eq(_sink.fault_count(), 1, "one fault")
	assert_eq(_sink.entries.size(), 1, "one log line")


func test_both_switches_off_set_mover_count_zero_and_write_nothing() -> void:
	# Arrange
	var feet: MoverFeet = _feet({"shade_patch": false, "shadow_skirt": false})
	feet.texture().changed.connect(_count_change)
	var skirts: Array[FeetSkirt] = [_skirt(SKIRT_AT, SKIRT_AXIS, 1.25, 0.5, 0.5)]
	# Act
	feet.write(_patches(3), skirts)
	# Assert
	assert_eq(_globals.int_values_of(RenderBridge.MOVER_COUNT), [0] as Array[int], "mover_count 0")
	for column: int in MoverFeet.WIDTH:
		_assert_column_empty(feet.image(), column, 0)
	assert_eq(_changes, 0, "the texture is left as it was")


func test_one_switch_off_writes_only_the_other_and_counts_it() -> void:
	# Arrange: the patch off, the skirt on.
	var feet: MoverFeet = _feet({"shade_patch": false})
	var skirts: Array[FeetSkirt] = [_skirt(SKIRT_AT, SKIRT_AXIS, 1.25, 0.5, 0.5)]
	# Act
	feet.write(_patches(3), skirts)
	# Assert
	var image: Image = feet.image()
	assert_eq(image.get_pixel(0, 0), NONE, "no patch written while shade_patch is off")
	assert_eq(image.get_pixel(0, 1), NONE, "no patch strength while shade_patch is off")
	assert_eq(image.get_pixel(0, 2), Color(1.75, -2.0, 31.0, 0.5), "the skirt is written")
	for column: int in range(1, MoverFeet.WIDTH):
		_assert_column_empty(image, column, 0)
	assert_eq(_globals.int_values_of(RenderBridge.MOVER_COUNT), [1] as Array[int], "mover_count is the skirts'")


func test_the_bridge_hands_its_writer_to_the_mover_feet_it_makes() -> void:
	# Arrange
	var rig: RenderRig = RenderRig.new({}, _globals)
	var bridge: RenderBridge = rig.set_up()
	# Act
	bridge.mover_feet().write(_patches(2), [] as Array[FeetSkirt])
	# Assert
	assert_eq(_globals.int_values_of(RenderBridge.MOVER_COUNT), [2] as Array[int],
			"the bridge's MoverFeet sets mover_count through the bridge's writer")
	rig.free_all()
