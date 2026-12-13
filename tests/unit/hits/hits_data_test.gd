## Hits story 001 (TR-hits-023): Hits' knobs and kinds of harm are checked at load, a kind another
## system adds at start-up joins the list, and a kind added twice is refused and reported
## (GDD rule 18, Tuning Knobs, AC-29; ADR-0018 Decision 7; ADR-0007 Decision 2).
extends "res://tests/support/test_case.gd"


## A second owner adding a kind by ADR-0007 Decision 2's means (rule 18: "another system adds a
## kind at start-up by naming it").
class AddingSchema:
	extends Schema

	func _init(owner_slug: StringName) -> void:
		super(owner_slug)
		extra_rows_file(StringName("%s_harm_kinds" % owner_slug), 1, true, &"hits_kinds")


func _kinds(harness: DataHarness) -> Array[HarmKind]:
	var kinds: Array[HarmKind] = []
	kinds.assign(harness.catalog.records(&"hits_kinds"))
	return kinds


func _kind_ids(harness: DataHarness) -> Array[StringName]:
	var ids: Array[StringName] = []
	for kind: HarmKind in _kinds(harness):
		ids.append(kind.id)
	return ids


func _adding_files(owner_slug: String, rows: Array) -> Dictionary:
	return {"%s/%s/%s_harm_kinds.json" % [DataFixtures.ROOT.trim_suffix("/"), owner_slug, owner_slug]: DataHarness.rows_text(rows)}


func test_hits_own_files_load_clean_into_sealed_records() -> void:
	var harness: DataHarness = DataHarness.run(HitsData.files(), [HitsSchema.new()])

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var kinds: Array[HarmKind] = _kinds(harness)
	assert_eq(kinds.size(), 1)
	if kinds.size() != 1:
		return
	assert_eq(kinds[0].id, &"bodily")
	assert_true(kinds[0].armour_meets, "armour meets bodily harm (rule 18)")
	assert_eq(kinds[0].name_key, &"harm.bodily.name", "name_key is filled from the id")
	assert_true(harness.catalog.named_text_keys().has(&"harm.bodily.name"))
	var tuning: HitsTuning = harness.catalog.knobs(&"hits_tuning") as HitsTuning
	assert_not_null(tuning)
	if tuning == null:
		return
	assert_eq(tuning.glance_line, 20)
	assert_eq(tuning.telling_line, 95)
	assert_almost_eq(tuning.glance_mult, 0.5, 0.0001)
	assert_almost_eq(tuning.telling_mult, 1.5, 0.0001)
	assert_eq(tuning.lean_limit, 40)
	assert_eq(tuning.ward_min, -100)
	assert_eq(tuning.ward_max, 90)
	assert_almost_eq(tuning.bearing_dead_zone, 0.2, 0.0001)
	assert_almost_eq(tuning.stagger_rest, 1.5, 0.0001)
	assert_eq(tuning.max_targets_limit, 8)
	assert_almost_eq(tuning.fall_merge_time, 1.0, 0.0001)
	assert_eq(tuning.max_shots, 64)
	assert_eq(tuning.account_keep, 32)


func test_a_kind_added_at_start_up_joins_the_list_after_hits_own() -> void:
	var files: Dictionary = HitsData.files()
	files.merge(_adding_files("blaze", [{"id": "fire", "armour_meets": false}]))

	var harness: DataHarness = DataHarness.run(files, [HitsSchema.new(), AddingSchema.new(&"blaze")])

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	assert_eq(_kind_ids(harness), [&"bodily", &"fire"] as Array[StringName])
	if _kinds(harness).size() != 2:
		return
	var fire: HarmKind = _kinds(harness)[1]
	assert_false(fire.armour_meets)
	assert_eq(fire.name_key, &"harm.fire.name", "an added kind's name key is checked like Hits' own")
	assert_true(harness.catalog.named_text_keys().has(&"harm.fire.name"))


func test_a_second_system_adding_the_same_kind_is_refused_and_reported() -> void:
	var files: Dictionary = HitsData.files()
	files.merge(_adding_files("blaze", [{"id": "fire", "armour_meets": false}]))
	files.merge(_adding_files("ember", [{"id": "fire", "armour_meets": true}]))

	var harness: DataHarness = DataHarness.run(files,
			[HitsSchema.new(), AddingSchema.new(&"blaze"), AddingSchema.new(&"ember")])

	assert_eq(_kind_ids(harness), [&"bodily", &"fire"] as Array[StringName], "fire is held once")
	if _kinds(harness).size() == 2:
			assert_false(_kinds(harness)[1].armour_meets, "the first owner's row stands")
	var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
	assert_eq(refused.size(), 1, str(harness.report.as_lines()))
	if refused.size() == 1:
		assert_true(refused[0].file.contains("ember_harm_kinds"), "the report names the second owner's file")
	assert_eq(harness.report.entries().size(), 1, "nothing else is reported")


func test_a_kind_named_by_hits_and_again_by_another_system_is_refused() -> void:
	var files: Dictionary = HitsData.files()
	files.merge(_adding_files("blaze", [{"id": "bodily", "armour_meets": false}]))

	var harness: DataHarness = DataHarness.run(files, [HitsSchema.new(), AddingSchema.new(&"blaze")])

	assert_eq(_kind_ids(harness), [&"bodily"] as Array[StringName])
	assert_true(_kinds(harness)[0].armour_meets)
	assert_eq(harness.entries_of(ValidationReport.Outcome.REFUSED).size(), 1)


func test_a_bad_kind_row_is_refused_alone() -> void:
	var rows: Array = HitsData.kind_rows()
	rows.append({"id": "Not An Ident", "armour_meets": true})
	rows.append({"id": "frost"})
	rows.append({"id": "shock", "armour_meets": false})

	var harness: DataHarness = DataHarness.run(HitsData.files(rows), [HitsSchema.new()])

	assert_eq(_kind_ids(harness), [&"bodily", &"shock"] as Array[StringName])
	assert_eq(harness.entries_of(ValidationReport.Outcome.REFUSED).size(), 2, str(harness.report.as_lines()))


func test_knobs_outside_their_safe_range_are_held_and_reported() -> void:
	var harness: DataHarness = DataHarness.run(HitsData.files(HitsData.kind_rows(),
			{"glance_line": 55, "telling_line": 70, "max_shots": 1000, "stagger_rest": 0.1}), [HitsSchema.new()])

	var tuning: HitsTuning = harness.catalog.knobs(&"hits_tuning") as HitsTuning
	assert_not_null(tuning)
	if tuning == null:
		return
	assert_eq(tuning.glance_line, 40, "held to the top of 0 to 40")
	assert_eq(tuning.telling_line, 80, "held to the bottom of 80 to 100")
	assert_eq(tuning.max_shots, 256)
	assert_almost_eq(tuning.stagger_rest, 0.5, 0.0001)
	assert_eq(harness.entries_of(ValidationReport.Outcome.CLAMPED).size(), 4, str(harness.report.as_lines()))
	assert_true(tuning.glance_line < tuning.telling_line)


func test_glance_line_at_or_above_telling_line_is_held_below_it() -> void:
	var report: ValidationReport = ValidationReport.new()
	var sink: CheckSink = CheckSink.new(report, Log.new(RecordingLogSink.new()), "hits_tuning.json",
			ValidationReport.Outcome.STOP, false)
	var values: Dictionary = HitsData.knobs({"glance_line": 90, "telling_line": 90})

	HitsSchema.hold_glance_below_telling(values, sink)

	assert_eq(values["glance_line"], 89)
	assert_eq(report.count_of(ValidationReport.Outcome.CLAMPED), 1)
	var fine: Dictionary = HitsData.knobs()
	HitsSchema.hold_glance_below_telling(fine, sink)
	assert_eq(fine["glance_line"], 20, "a sound pair is left alone")
	assert_eq(report.count_of(ValidationReport.Outcome.CLAMPED), 1)


func test_records_match_their_schema() -> void:
	var schema: HitsSchema = HitsSchema.new()
	var harness: DataHarness = DataHarness.run(HitsData.files(), [schema])
	var specs: Dictionary = {}
	for spec: FileSpec in schema.files:
		specs[spec.file_id] = spec.rows

	assert_eq(schema.faults(), PackedStringArray())
	assert_eq(DataAsserts.record_shape_problems(harness.catalog.knobs(&"hits_tuning"), specs[&"hits_tuning"]),
			PackedStringArray())
	assert_eq(DataAsserts.record_shape_problems(_kinds(harness)[0], specs[&"hits_kinds"]),
			PackedStringArray(["extra property name_key"]), "name_key is filled, not read (Decision 7)")
