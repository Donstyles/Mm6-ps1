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
