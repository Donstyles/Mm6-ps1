## Interface kit story 004 (TR-ui-005, TR-ui-003): the shipped kit data loads clean at Boot stage 2,
## every face passes rule 38's letter check, every look row says whether it is a stand-in, and
## every material named is imported with mipmaps (ADR-0011 Decisions 2, 3 and 9).
extends "res://tests/support/test_case.gd"


func _boot_data() -> Services:
	var services: Services = Services.new()
	services.log_sink = RecordingLogSink.new()
	services.logger = Log.new(services.log_sink)
	BootStages.new().stage_2(services, false)
	return services


func _ui_lines(report: ValidationReport) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for entry: ReportEntry in report.entries():
		if entry.file.contains("/ui/") or entry.key_path.begins_with("ui"):
			found.append("%s %s %s" % [entry.file, entry.key_path, entry.expected])
	return found


func _look(services: Services) -> KitLook:
	var entries: Array[KitLookEntry] = []
	entries.assign(services.data.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(services.data.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(services.data.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(services.data.records(&"ui_grounds"))
	var knobs: KitKnobs = services.data.knobs(&"ui_knobs") as KitKnobs
	return KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, services.logger)


func test_the_shipped_kit_files_load_at_stage_2_with_no_report() -> void:
	var services: Services = Services.new()
	services.log_sink = RecordingLogSink.new()
	services.logger = Log.new(services.log_sink)
	var report: ValidationReport = BootStages.new().stage_2(services, false)

	assert_eq(_ui_lines(report).size(), 0, str(_ui_lines(report)))
	assert_not_null(services.data.knobs(&"ui_knobs"), "the kit's schema is registered at stage 2")
	var knobs: KitKnobs = services.data.knobs(&"ui_knobs") as KitKnobs
	if knobs == null:
		return
	assert_eq(knobs.min_window, Vector2i(1280, 720), "every knob at the GDD's starting value")
	assert_almost_eq(knobs.arrive_time, 0.12, 0.0001)
	assert_eq(knobs.picture_sizes, [16, 24, 32, 48, 64, 96] as Array[int])


func test_the_three_ui_options_ship_with_their_defaults() -> void:
	var services: Services = _boot_data()
	var defaults: Dictionary = {}
	for def: OptionDef in services.data.records(&"settings_options"):
		defaults[def.id] = def.default_value

	assert_eq(defaults.get(&"ui.text_size"), &"auto")
	assert_eq(defaults.get(&"ui.plain_lettering"), false)
	assert_eq(defaults.get(&"ui.motion"), true)


func test_every_voice_has_a_face_and_every_face_has_rule_38s_letters() -> void:
	var services: Services = _boot_data()
	var faces: Array[KitFace] = []
	faces.assign(services.data.records(&"ui_faces"))
	var look: KitLook = _look(services)

	assert_eq(faces.size(), KitLookSchema.VOICES.size())
	assert_eq(look.check_faces(), 0)
	assert_eq(services.logger.fault_count(), 0)
	for face: KitFace in faces:
		assert_eq(face.note, &"stand_in", "%s is the engine's fallback face" % face.voice)


func test_the_milestone_1_pieces_have_their_looks_and_say_they_are_stand_ins() -> void:
	var services: Services = _boot_data()
	var look: KitLook = _look(services)
	var entries: Array[KitLookEntry] = []
	entries.assign(services.data.records(&"ui_look"))

	for state: int in KitLookSchema.STATES.size():
		assert_not_null(look.entry(&"choice", state), "a choice in state %d" % state)
	for kind: StringName in [&"table_top", &"plate", &"label", &"reason_line", &"brass_hand"]:
		assert_not_null(look.entry(kind, 0), String(kind))
	for entry: KitLookEntry in entries:
		assert_eq(entry.note, &"stand_in", "%s.%s" % [entry.kind, entry.state])


func test_every_material_named_is_imported_with_mipmaps() -> void:
	var services: Services = _boot_data()
	var ids: Array[StringName] = []
	for entry: KitLookEntry in services.data.records(&"ui_look"):
		for id: StringName in [entry.texture_id, entry.shadow_id]:
			if id != &"" and not ids.has(id):
				ids.append(id)

	for id: StringName in ids:
		var config: ConfigFile = ConfigFile.new()
		var path: String = KitLookEntry.texture_path(id) + ".import"
		assert_eq(config.load(path), OK, path)
		assert_eq(config.get_value("params", "mipmaps/generate", false), true, path)


# Interface kit story 007 (AC-08): rule 7's shape signs are in the shipped rows, so the five states
# differ by shape in greyscale and not by ink alone.
func test_the_shipped_choice_rows_carry_rule_7s_shape_signs() -> void:
	var look: KitLook = _look(_boot_data())
	var signs: Dictionary = {
		KitPiece.Look.REST: [&"none", &"none"],
		KitPiece.Look.FOCUSED: [&"under", &"left"],
		KitPiece.Look.PRESSED: [&"under", &"left"],
		KitPiece.Look.UNAVAILABLE: [&"through", &"none"],
		KitPiece.Look.UNAVAILABLE_FOCUSED: [&"through", &"left"],
	}
	for state: int in signs:
		var row: KitLookEntry = look.entry(&"choice", state)
		assert_not_null(row, "a choice row for state %d" % state)
		if row == null:
			continue
		var want: Array = signs[state]
		assert_eq([row.stroke, row.hand], want, "the signs of state %d" % state)
		assert_eq(row.stroke_u > 0.0, want[0] != &"none", "a stroke has a width at state %d" % state)
	var focused: KitLookEntry = look.entry(&"choice", KitPiece.Look.FOCUSED)
	var pressed: KitLookEntry = look.entry(&"choice", KitPiece.Look.PRESSED)
	if focused != null and pressed != null:
		assert_true(pressed.stroke_u > focused.stroke_u, "the pressed stroke is heavy")
		assert_true(pressed.hand_gap_u < focused.hand_gap_u, "the pressed hand is driven against the words")
	var hand: KitLookEntry = look.entry(&"brass_hand", KitPiece.Look.REST)
	assert_true(hand != null and hand.size_u.x > 0.0 and hand.size_u.y > 0.0, "the brass hand has a size")
