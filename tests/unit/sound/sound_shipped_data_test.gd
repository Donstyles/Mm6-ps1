## Sound story 002 (TR-sound-001, TR-sound-016): the shipped sound data loads clean, every knob
## is at the GDD's starting value, and every take exists and loads as an `AudioStream` (ADR-0012
## Decision 13; GDD Tuning Knobs, rule 25, Visual/Audio Requirements). Reads the real files under
## `assets/data/` through every Milestone 1 schema plus `SoundSchema`; Boot's own registration of
## `SoundSchema` comes with sound story 007.
extends "res://tests/support/test_case.gd"

## The options screen's five samples (GDD UI Requirements), each a definition in its option's group.
const SAMPLES: Dictionary = {
	&"options.sample_master": SoundKinds.Group.INTERFACE,
	&"options.sample_music": SoundKinds.Group.MUSIC,
	&"options.sample_effects": SoundKinds.Group.EFFECTS,
	&"options.sample_voices": SoundKinds.Group.VOICES,
	&"options.sample_interface": SoundKinds.Group.INTERFACE,
}
const DEFS_FILE: String = "res://assets/data/sound/sound_defs.json"
## Interface foundation rule 41's ten kit cues, rows of the kit's own file declared into
## `sound_defs` (ADR-0012 Decision 13; interface-kit story 015; title story 005).
const KIT_CUES: Array[StringName] = [&"ui_focus", &"ui_confirm", &"ui_back", &"ui_refusal", &"ui_page",
		&"ui_step", &"ui_typed", &"ui_arrived", &"ui_notice", &"ui_message"]
const KIT_CUES_FILE: String = "res://assets/data/ui/ui_sounds.json"

var _report: ValidationReport
var _catalog: DataCatalog


func before_each() -> void:
	_catalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	var schemas: Array[Schema] = [CoreSchema.new(), FlowSchema.new(), SettingsSchema.new(),
			InputSchema.new(), KitLookSchema.new(), SoundSchema.new()]
	_report = _catalog.load_all("res://assets/data", schemas)


func _defs() -> Array[SoundDef]:
	var defs: Array[SoundDef] = []
	defs.assign(_catalog.records(&"sound_defs"))
	return defs


func test_every_sound_file_loads_with_no_report() -> void:
	assert_eq(_report.entries().size(), 0, str(_report.as_lines()))
	assert_eq(_catalog.records(&"sound_profiles").size(), SoundDefs.profile_rows().size())
	assert_eq(_catalog.records(&"sound_rooms").size(), SoundDefs.room_rows().size())


func test_every_knob_is_at_the_gdds_starting_value() -> void:
	var tuning: SoundTuning = _catalog.knobs(&"sound_knobs") as SoundTuning
	assert_not_null(tuning)
	if tuning == null:
		return
	var want: Dictionary = SoundDefs.knobs()
	for key: String in want:
		if key == "no_world_modes":
			continue
		if want[key] is float:
			assert_almost_eq(float(tuning.get(key)), float(want[key]), 0.00001, key)
		else:
			assert_eq(tuning.get(key), want[key], key)
	assert_eq(tuning.no_world_modes, [&"boot", &"loading", &"title"] as Array[StringName])


func test_the_seven_options_are_rows_of_settings_options() -> void:
	var ids: Array[StringName] = []
	for row: Variant in _catalog.records(&"settings_options"):
		ids.append(row.get(&"id"))
	for want: Dictionary in SoundDefs.option_rows():
		assert_true(ids.has(StringName(want["id"])), str(want["id"]))


func test_the_five_samples_are_defined_in_their_groups_on_the_interface_clock() -> void:
	var found: int = 0
	for def: SoundDef in _defs():
		if not SAMPLES.has(def.id):
			continue
		found += 1
		assert_eq(def.group, SAMPLES[def.id], str(def.id))
		assert_true(def.has_clock and def.clock == SoundKinds.Clock.INTERFACE, str(def.id))
		assert_false(def.loop, str(def.id))
	assert_eq(found, SAMPLES.size())


func test_every_take_exists_and_loads_as_an_audio_stream() -> void:
	assert_false(_defs().is_empty())
	for def: SoundDef in _defs():
		for path: String in def.takes:
			assert_true(ResourceLoader.exists(path), "%s: %s" % [def.id, path])
			if ResourceLoader.exists(path):
				assert_true(load(path) is AudioStream, "%s: %s" % [def.id, path])


func test_every_stand_in_definition_says_so_in_its_note() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DEFS_FILE))
	assert_true(parsed is Dictionary, DEFS_FILE)
	if not parsed is Dictionary:
		return
	var rows: Array = parsed["rows"]
	var kit_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(KIT_CUES_FILE))
	if kit_parsed is Dictionary:
		rows.append_array(kit_parsed["rows"])
	assert_eq(rows.size(), _defs().size())
	for row: Dictionary in rows:
		var stand_in: bool = String(row["takes"][0]).begins_with("stand_in.")
		assert_true(not stand_in or row.get("note", "") == "stand_in", str(row["id"]))


func test_the_kits_ten_cues_are_interface_sounds_on_the_interface_clock_with_stand_in_takes() -> void:
	var found: Array[StringName] = []
	for def: SoundDef in _defs():
		if not KIT_CUES.has(def.id):
			continue
		found.append(def.id)
		assert_eq(def.group, SoundKinds.Group.INTERFACE, str(def.id))
		assert_true(def.has_clock and def.clock == SoundKinds.Clock.INTERFACE, str(def.id))
		assert_eq(def.placement, SoundKinds.Placement.FLAT, str(def.id))
		assert_false(def.loop, str(def.id))
		assert_eq(def.takes, ["res://assets/audio/stand_in/%s.wav" % def.id] as Array[String], str(def.id))
	assert_eq(found.size(), KIT_CUES.size(), "found %s" % str(found))
	assert_true(found.has(Kit.CONFIRM_CUE) and found.has(Kit.REFUSAL_CUE))
