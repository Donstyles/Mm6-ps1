## World queries story 013: the shipped `world_ground_kinds.json` loads at stage 2 with the
## collision schema and no report entry for it, and holds the starting rows (ADR-0010 Decision 7:
## a `wade` kind and `deep_water` with `cannot_stand`). Here because this folder is the one allowed
## to read `res://assets/`.
extends "res://tests/support/test_case.gd"


func test_the_shipped_file_loads_clean_with_the_starting_rows() -> void:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	var report: ValidationReport = catalog.load_all("res://assets/data", RealSchemas.all())

	for entry: ReportEntry in report.entries():
		assert_false(entry.file.contains("world_ground_kinds"), entry.as_line())
	var found: Array[Dictionary] = []
	for kind: GroundKind in catalog.records(CollisionSchema.GROUND_KINDS):
		found.append({"id": String(kind.id), "footfall": null if not kind.footfall_set else String(kind.footfall),
				"wade": kind.wade, "cannot_stand": kind.cannot_stand})
	assert_eq(str(found), str(CollisionData.ground_kind_rows()))


# Place pipeline story 024, lead ruling 6: a kind the terrain lays on its own (`rock` on a steep
# face, `grass` where no shape names one) must have a shipped row; a missing row is a fault.
func test_every_kind_the_terrain_lays_on_its_own_has_a_shipped_row() -> void:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	catalog.load_all("res://assets/data", RealSchemas.all())
	var ids: Array[StringName] = []
	for kind: GroundKind in catalog.records(CollisionSchema.GROUND_KINDS):
		ids.append(kind.id)
	for wanted: StringName in [PlaceTerrainMesh.ROCK, PlaceTerrainMesh.DEFAULT_GROUND] as Array[StringName]:
		assert_true(ids.has(wanted), "'%s' has a row in world_ground_kinds.json: %s" % [wanted, ids])


# Place pipeline story 025, lead ruling 3: every kind a road may name has a shipped row, so a road's
# strip is never refused for its kind.
func test_every_kind_a_road_may_name_has_a_shipped_row() -> void:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	catalog.load_all("res://assets/data", RealSchemas.all())
	var ids: Array[StringName] = []
	for kind: GroundKind in catalog.records(CollisionSchema.GROUND_KINDS):
		ids.append(kind.id)
	assert_eq(PlaceTerrainRoad.ROAD_KINDS, [&"dirt_road", &"flagstone_path"] as Array[StringName], "the road kinds")
	for wanted: StringName in PlaceTerrainRoad.ROAD_KINDS:
		assert_true(ids.has(wanted), "'%s' has a row in world_ground_kinds.json: %s" % [wanted, ids])
