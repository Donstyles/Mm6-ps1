## World structure story 013: the world knobs' cell figures are the bake's own. `CellStates` and the
## class maps of `NavMaps` are made at Boot stage 7 from `world_knobs.json`; the bake cuts cells and
## builds navigation meshes from `tools/place/data/place_bake_knobs.json` and `place_nav_knobs.json`.
## A map whose cell size differs from its regions' meshes does not join them, and a cell side that
## differs puts every point in the wrong cell, so the two must stay equal (ADR-0008 Decision 5).
extends "res://tests/support/test_case.gd"

const _BAKE_KNOBS: String = "res://tools/place/data/place_bake_knobs.json"
const _NAV_KNOBS: String = "res://tools/place/data/place_nav_knobs.json"


func _world_tuning() -> WorldTuning:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	catalog.load_all(BootStages.DATA_ROOT, [WorldSchema.new()] as Array[Schema])
	return catalog.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning


func test_the_cell_side_is_the_bakes() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var bake: PlaceBakeKnobs = PlaceBakeKnobs.read_file(_BAKE_KNOBS, problems)
	# Act
	var tuning: WorldTuning = _world_tuning()
	# Assert
	assert_eq(problems, PackedStringArray())
	if bake != null and tuning != null:
		assert_eq(tuning.cell_size, bake.cell_size)


func test_the_navigation_cell_figures_are_the_bakes() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var nav: PlaceNavBake = PlaceNavBake.read_file(_NAV_KNOBS, problems)
	# Act
	var tuning: WorldTuning = _world_tuning()
	# Assert
	assert_eq(problems, PackedStringArray())
	if nav != null and tuning != null:
		assert_eq(tuning.nav_cell_size, nav.cell_size)
		assert_eq(tuning.nav_cell_height, nav.cell_height)
