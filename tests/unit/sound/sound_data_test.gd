## Sound story 001 (TR-sound-001, TR-sound-011, TR-sound-021): Sound's data files are checked at
## load, and faulty definitions are not added (GDD rules 1, 2, 11; AC-02; AC-15's last clause;
## ADR-0012 Decisions 8 and 13).
extends "res://tests/support/test_case.gd"


func _defs(harness: DataHarness) -> Array[SoundDef]:
	var defs: Array[SoundDef] = []
	defs.assign(harness.catalog.records(&"sound_defs"))
	return defs


func _def_named(harness: DataHarness, id: StringName) -> SoundDef:
	for def: SoundDef in _defs(harness):
		if def.id == id:
			return def
	return null


func _refused_paths(harness: DataHarness) -> PackedStringArray:
	var paths: PackedStringArray = PackedStringArray()
	for entry: ReportEntry in harness.entries_of(ValidationReport.Outcome.REFUSED):
		paths.append(entry.key_path)
	return paths


func test_good_rows_become_sealed_defs_profiles_rooms_and_tuning() -> void:
	var rows: Array = [
		SoundDefs.def_row("test.a"),
		SoundDefs.def_row("creature.rat.windup", {
			"group": "effects", "importance": "tell", "placement": "placed", "profile": "medium",
			"visible_equivalent": "figures", "follows_world_speed": true, "takes_pitch": true,
			"takes_from": true, "pitch_spread": 0.5, "level_spread": 1.0, "level_db": -3.0,
			"takes": ["test.windup_1", "test.windup_2"], "max_instances": 2, "min_gap": 0.0,
			"caption_key": "caption.rat.windup", "clock": "world",
		}),
	]
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows))

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var plain: SoundDef = _def_named(harness, &"test.a")
	assert_not_null(plain)
	if plain == null:
		return
	assert_eq(plain.group, SoundKinds.Group.EFFECTS)
	assert_eq(plain.placement, SoundKinds.Placement.FLAT)
	assert_eq(plain.importance, SoundKinds.Importance.ACTION)
	assert_false(plain.has_clock)
	assert_false(plain.loop)
	assert_eq(plain.takes, ["res://assets/audio/test/test_a.wav"] as Array[String])
	assert_eq(plain.max_instances, 4, "default_max_instances stands")
	assert_almost_eq(plain.min_gap, 0.05, 0.0001, "default_min_gap stands")
	assert_eq(plain.profile, &"")
	assert_eq(plain.caption_key, &"")
	assert_false(plain.takes_pitch)
	var windup: SoundDef = _def_named(harness, &"creature.rat.windup")
	assert_not_null(windup)
	if windup == null:
		return
	assert_eq(windup.importance, SoundKinds.Importance.TELL)
	assert_eq(windup.placement, SoundKinds.Placement.PLACED)
	assert_true(windup.has_clock)
	assert_eq(windup.clock, SoundKinds.Clock.WORLD)
	assert_eq(windup.profile, &"medium")
	assert_eq(windup.max_instances, 2)
	assert_almost_eq(windup.min_gap, 0.0, 0.0001)
	assert_true(windup.follows_world_speed and windup.takes_pitch and windup.takes_from)
	assert_eq(windup.takes.size(), 2)
	assert_eq(windup.visible_equivalent, "figures")
	assert_eq(windup.caption_key, &"caption.rat.windup")
	var profiles: Array[SoundProfile] = []
	profiles.assign(harness.catalog.records(&"sound_profiles"))
	assert_eq(profiles.size(), 4)
	assert_eq(profiles[1].id, &"medium")
	assert_almost_eq(profiles[1].far, 30.0, 0.0001)
	var rooms: Array[SoundRoom] = []
	rooms.assign(harness.catalog.records(&"sound_rooms"))
	assert_eq(rooms.size(), 5)
	assert_false(rooms[0].wet_db_set, "Open air has no echo")
	assert_true(rooms[2].wet_db_set)
	assert_almost_eq(rooms[2].wet_db, -12.0, 0.0001)
	var tuning: SoundTuning = harness.catalog.knobs(&"sound_knobs") as SoundTuning
	assert_not_null(tuning)
	if tuning == null:
		return
	assert_eq(tuning.max_voices, 32)
	assert_almost_eq(tuning.slider_range_db, 40.0, 0.0001)
	assert_eq(tuning.no_world_modes, [&"boot", &"loading", &"title"] as Array[StringName])
	assert_false(tuning.keep_level_across_lean)


func test_four_faulty_definitions_are_each_refused_with_their_fault() -> void:
	var rows: Array = [
		SoundDefs.def_row("test.good"),
		SoundDefs.def_row("test.no_takes", {"takes": []}),
		SoundDefs.def_row("test.too_loud", {"level_db": 7.0}),
		SoundDefs.def_row("test.noise", {"group": "Noise"}),
		SoundDefs.def_row("test.blind_tell", {"importance": "tell"}),
	]
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows))

	var names: Array[StringName] = []
	for def: SoundDef in _defs(harness):
		names.append(def.id)
	assert_eq(names, [&"test.good"] as Array[StringName])
	var paths: PackedStringArray = _refused_paths(harness)
	assert_eq(paths.size(), 4, str(harness.report.as_lines()))
	assert_true(paths.has("row 2.takes"), str(paths))
	assert_true(paths.has("row 3.level_db"), str(paths))
	assert_true(paths.has("row 4.group"), str(paths))
	assert_true(paths.has("test.blind_tell.visible_equivalent"), str(paths))


func test_a_placed_definition_with_no_profile_is_refused() -> void:
	var rows: Array = [SoundDefs.def_row("test.lost", {"placement": "placed"})]
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows))

	assert_eq(_defs(harness).size(), 0)
	assert_true(_refused_paths(harness).has("test.lost.profile"), str(harness.report.as_lines()))


func test_a_profile_with_far_under_near_plus_one_is_refused_and_its_users_too() -> void:
	var profiles: Array = SoundDefs.profile_rows()
	profiles.append({"id": "tight", "near": 5.0, "far": 5.5})
	var rows: Array = [SoundDefs.def_row("test.tight", {"placement": "placed", "profile": "tight"})]
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows, {}, profiles))

	var kept: Array[SoundProfile] = []
	kept.assign(harness.catalog.records(&"sound_profiles"))
	assert_eq(kept.size(), 4)
	assert_true(_refused_paths(harness).has("tight.far"), str(harness.report.as_lines()))
	assert_eq(_defs(harness).size(), 0, "a definition naming a refused profile is not added")


func test_critical_reserve_at_max_voices_is_held_one_below_with_one_report() -> void:
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files([SoundDefs.def_row("test.a")],
		{"critical_reserve": 32, "max_voices": 32}))
	var tuning: SoundTuning = harness.catalog.knobs(&"sound_knobs") as SoundTuning

	assert_eq(tuning.critical_reserve, 31)
	assert_eq(harness.report.entries().size(), 1, str(harness.report.as_lines()))
	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 1)


func test_a_knob_outside_its_safe_range_is_held_to_it() -> void:
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files([SoundDefs.def_row("test.a")],
		{"hold_fade": 0.5, "volume_steps": 12}))
	var tuning: SoundTuning = harness.catalog.knobs(&"sound_knobs") as SoundTuning

	assert_almost_eq(tuning.hold_fade, 0.10, 0.0001)
	assert_eq(tuning.volume_steps, 10, "volume_steps is held to 10")
	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 2)


func test_a_volume_row_whose_hi_is_not_volume_steps_refuses_the_options_file() -> void:
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files([SoundDefs.def_row("test.a")], {},
		SoundDefs.profile_rows(), SoundDefs.option_rows(8)))

	assert_ge(harness.report.count_of(ValidationReport.Outcome.STOP), 1, str(harness.report.as_lines()))
	var named: bool = false
	for entry: ReportEntry in harness.entries_of(ValidationReport.Outcome.STOP):
		named = named or entry.key_path.contains("sound.master_volume")
	assert_true(named, str(harness.report.as_lines()))


func test_the_shipped_shape_options_load_with_no_report() -> void:
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files([SoundDefs.def_row("test.a")]))
	var options: Array[OptionDef] = []
	options.assign(harness.catalog.records(&"settings_options"))

	assert_eq(options.size(), 7)
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))


func test_a_quiet_tell_and_a_tell_loop_outside_music_and_ambience_are_reported_and_kept() -> void:
	var rows: Array = [
		SoundDefs.def_row("test.faint_tell", {"importance": "tell", "visible_equivalent": "hud",
			"level_db": -24.0, "level_spread": 3.0}),
		SoundDefs.def_row("test.tell_loop", {"importance": "tell", "visible_equivalent": "hud", "loop": true}),
		SoundDefs.def_row("test.music_loop", {"group": "music", "importance": "signature",
			"visible_equivalent": "hud", "loop": true}),
	]
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows))

	assert_eq(_defs(harness).size(), 3)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.REPORTED), 2, str(harness.report.as_lines()))
