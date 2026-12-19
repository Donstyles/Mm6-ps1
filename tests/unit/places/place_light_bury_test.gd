## Place pipeline story 093: the light bake's bury test reads a face hidden inside a solid as buried
## whatever the ray meets after it has left that solid (a rising bank, a wall across a street), and
## reads both of two faces lying in one plane; a point under the ground is buried on a slope too.
extends "res://tests/support/test_case.gd"


func test_faces_hidden_in_a_block_read_buried_and_open_faces_do_not_on_flat_ground_by_a_bank_and_by_a_wall() -> void:
	for setting: PlaceBuryFixtures.Setting in [PlaceBuryFixtures.Setting.FLAT, PlaceBuryFixtures.Setting.BANK,
			PlaceBuryFixtures.Setting.WALL]:
		var name: String = PlaceBuryFixtures.Setting.keys()[setting]
		var builder: PlaceBuilder = PlaceBuryFixtures.block_place(setting)
		assert_eq(builder.errors().size(), 0, "%s: the fixture builds: %s" % [name, builder.errors()])
		var light: PlaceLightBake = PlaceBuryFixtures.light(builder)
		var id: int = 0
		for sample: Array in PlaceBuryFixtures.hidden_samples():
			id -= 1
			assert_true(light.sample_at(id, sample[0], sample[1])[4], "%s: the hidden face at %s facing %s is buried"
					% [name, sample[0], sample[1]])
		for sample: Array in PlaceBuryFixtures.open_samples():
			id -= 1
			assert_false(light.sample_at(id, sample[0], sample[1])[4], "%s: the open face at %s facing %s is not buried"
					% [name, sample[0], sample[1]])


func test_a_point_under_sloping_ground_between_banks_is_buried_and_one_just_over_it_is_not() -> void:
	var builder: PlaceBuilder = PlaceBuryFixtures.ravine_place()
	assert_eq(builder.errors().size(), 0, "the fixture builds: %s" % [builder.errors()])
	var light: PlaceLightBake = PlaceBuryFixtures.light(builder)
	var facing: Vector3 = PlaceBuryFixtures.ravine_facing()
	var lift: float = PlaceBuryFixtures.knobs().ray_lift
	var floor_point: Vector3 = PlaceBuryFixtures.ravine_floor()

	assert_true(light.is_buried(floor_point - facing * lift), "the point under the floor is buried")
	assert_true(light.sample_at(-1, floor_point - facing * (2.0 * lift), facing)[4], "the sample started under the floor is buried")
	assert_false(light.is_buried(floor_point + facing * lift), "the point just over the floor is not buried")
	assert_false(light.sample_at(-2, floor_point, facing)[4], "the sample started just over the floor is not buried")
