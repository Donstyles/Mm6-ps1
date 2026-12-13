## Period rendering story 039 (ADR-0002 Decision 4; ADR-0008 Decision 4; world-structure story 007
## ruling 1): a place loaded through `LoadPlaceTask` with the render bridge's `make_sun` as World
## structure's sun maker holds that light as its `Sun`, and the bridge's `place_loaded` handling (the
## real `LedgerRenderView`) finds it with no fault and gives it the look `shadow_look` names (d here).
##
## Kept apart from `render_bridge_make_sun_test.gd`, and the rig's knobs and the applied look are read through `get` and `call`: a
## suite naming both the place harness and `RenderKnobs`, `ViewKnobs` or `ShadowLook` members left
## those scripts in use at exit when run alone (seen 2026-12-14, the leak-trap family in tests/README.md).
extends "res://tests/support/test_case.gd"

## The harness with a handed sun maker. Loaded in the test, not preloaded.
const SUN_MAKER_HARNESS: String = "res://tests/integration/render/render_sun_maker_harness.gd"
const PLACE: StringName = &"test_place"
## Frames a load may take before the test gives up.
const FRAME_LIMIT: int = 240
## Look d's map size and filter in the rig's knobs (RenderDataFactory's start rows).
const LOOK_D_MAP_SIZE: int = 1024
const LOOK_D_FILTER: StringName = &"soft_low"

var _rig: RenderRig
var _harness: PlaceHarness


func before_each() -> void:
	frame_limit = 1200
	_rig = RenderRig.new({"shadow_look": "d"}, RecordingShaderGlobalWriter.new())


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null
	_rig.free_all()
	_rig = null


func test_place_loaded_with_make_sun_holds_that_light_as_its_sun() -> void:
	await _load_with_bridge_maker()
	assert_eq(_made_by_harness().size(), 1, "one sun made for one place")
	var suns: Array[DirectionalLight3D] = _harness.ledger.render_view().suns()
	assert_eq(suns.size(), 1, "the place holds one sun")
	if suns.size() == 1 and _made_by_harness().size() == 1:
		assert_eq(suns[0], _made_by_harness()[0], "the place's sun is the bridge's light")
		assert_eq(suns[0].name, &"Sun", "named Sun")
		assert_true(suns[0].is_inside_tree(), "in the tree with the Place")


func test_place_loaded_handling_finds_the_made_sun_without_a_fault() -> void:
	await _load_with_bridge_maker()
	_rig.bridge.present(ClockView.new())
	assert_eq(_rig.sink.fault_count(), 0, str(_rig.sink.entries))
	assert_eq(_rig.bridge.recorded_place(), PLACE)
	var look: Object = _rig.bridge.call(&"applied_shadow_look")
	assert_not_null(look, "the found sun took a shadow look")
	if look != null:
		assert_eq(look.get(&"map_size"), LOOK_D_MAP_SIZE, "look d's map, from the knobs")
		assert_eq(look.get(&"filter"), LOOK_D_FILTER, "look d's filter, from the knobs")
	if _made_by_harness().size() == 1:
		var sun: DirectionalLight3D = _made_by_harness()[0]
		var toward: Vector3 = _harness.place.manifest.sun_direction.normalized()
		assert_true(sun.global_basis.z.is_equal_approx(toward), "pointed the manifest's way: %s" % sun.global_basis.z)


# Builds the harness with the rig's bridge as the sun maker, the bridge set up over the harness's
# ledger view and hearing World structure's place_loaded, then loads the test place to Exploring.
func _load_with_bridge_maker() -> void:
	var harness_script: GDScript = load(SUN_MAKER_HARNESS) as GDScript
	_harness = harness_script.new(scene_root, TestPlaceMaker.make()) as PlaceHarness
	_rig.bridge.callv(&"setup", [_rig.get(&"knobs"), _rig.view, _rig.get(&"view_knobs"),
			_harness.ledger.render_view(), _rig.viewport, _rig.picture, 0, _rig.logger])
	_rig.set(&"_set_up", true)
	_harness.set(&"maker", _rig.bridge.make_sun)
	_harness.world().place_loaded.connect(_rig.bridge._on_place_loaded)
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	var arrived: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	assert_true(arrived, "the load ended into exploring")


# The lights the harness's maker made, in order.
func _made_by_harness() -> Array[DirectionalLight3D]:
	return _harness.get(&"made") as Array[DirectionalLight3D]
