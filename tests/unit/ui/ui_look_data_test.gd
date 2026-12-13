## Interface kit story 003 (TR-ui-005, TR-ui-012): the kit's data files are checked at load, and a
## piece lettered in a pair rule 7 does not hold is refused (GDD rule 7, rule 38, AC-09; ADR-0011
## Decisions 2, 3 and 9).
extends "res://tests/support/test_case.gd"


func _entries(harness: DataHarness) -> Array[KitLookEntry]:
	var found: Array[KitLookEntry] = []
	found.assign(harness.catalog.records(&"ui_look"))
	return found


func _entry(harness: DataHarness, kind: StringName, state: StringName) -> KitLookEntry:
	for entry: KitLookEntry in _entries(harness):
		if entry.kind == kind and entry.state == state:
			return entry
	return null


func _refused_paths(harness: DataHarness) -> String:
	var paths: PackedStringArray = PackedStringArray()
	for entry: ReportEntry in harness.entries_of(ValidationReport.Outcome.REFUSED):
		paths.append(entry.key_path)
	return ",".join(paths)


func _look(harness: DataHarness, font_for: Callable = Callable()) -> KitLook:
	var entries: Array[KitLookEntry] = _entries(harness)
	var faces: Array[KitFace] = []
	faces.assign(harness.catalog.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(harness.catalog.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(harness.catalog.records(&"ui_grounds"))
	var knobs: KitKnobs = harness.catalog.knobs(&"ui_knobs") as KitKnobs
	return KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, harness.logger, font_for)


func test_good_rows_become_sealed_entries_and_a_sealed_knobs_record() -> void:
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files())

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	assert_eq(_entries(harness).size(), KitLookRows.look_rows().size(), "every factory row")
	var focused: KitLookEntry = _entry(harness, &"choice", &"focused")
	assert_not_null(focused)
	if focused == null:
		return
	assert_eq(focused.look, 1, "focused is KitPiece.Look 1")
	assert_eq(focused.ink, &"madder")
	assert_eq(focused.ground, &"vellum")
	assert_eq(focused.voice, &"hand")
	assert_eq(focused.margins_u, Vector4(2.0, 2.0, 2.0, 2.0))
	assert_eq(focused.margins_px, Vector4i(24, 24, 24, 24))
	assert_eq(focused.note, &"stand_in")
	assert_true(focused.is_sealed())
	var plate: KitLookEntry = _entry(harness, &"plate", &"rest")
	assert_not_null(plate)
	if plate == null:
		return
	assert_eq(plate.ink, &"", "a plate letters nothing")
	assert_eq(plate.texture_id, &"oak_board")
	assert_eq(KitLookEntry.texture_path(plate.texture_id), "res://assets/ui/materials/oak_board/oak_board.png")
	var knobs: KitKnobs = harness.catalog.knobs(&"ui_knobs") as KitKnobs
	assert_not_null(knobs)
	if knobs == null:
		return
	assert_true(knobs.is_sealed())
	assert_eq(knobs.min_window, Vector2i(1280, 720))
	assert_almost_eq(knobs.nav_side_weight, 2.0, 0.0001)
	assert_eq(knobs.notice_queue_max, 4)
	assert_almost_eq(knobs.arrive_time, 0.12, 0.0001)
	assert_almost_eq(knobs.device_swap_time, 0.1, 0.0001)
	assert_eq(knobs.picture_sizes, [16, 24, 32, 48, 64, 96] as Array[int])


func test_a_usable_line_in_faded_ink_is_refused_and_reported() -> void:
	var rows: Array = KitLookRows.look_rows()
	rows[1] = KitLookRows.look_row("choice", "focused", {"ink": "faded_ink"})
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files(rows))

	assert_null(_entry(harness, &"choice", &"focused"), "the row is not added")
	assert_true(_refused_paths(harness).contains("choice.focused.ink"), _refused_paths(harness))
	assert_eq(_entries(harness).size(), rows.size() - 1, "the other rows stand")


func test_lettering_cut_in_old_brass_is_refused_and_reported() -> void:
	var rows: Array = KitLookRows.look_rows()
	rows.append(KitLookRows.look_row("key", "focused", {"ground": "old_brass", "voice": "small_caps", "ink": "dark_cut"}))
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files(rows))

	assert_null(_entry(harness, &"key", &"focused"))
	assert_true(_refused_paths(harness).contains("key.focused.ground"), _refused_paths(harness))


func test_every_pair_outside_rule_7s_table_is_refused() -> void:
	for pair: Array in [["madder", "oak"], ["ink", "bright_brass"], ["dark_cut", "vellum"], ["note_ink", "leather"]]:
		var rows: Array = [KitLookRows.look_row("label", "rest", {"ink": pair[0], "ground": pair[1]})]
		var harness: DataHarness = KitLookRows.load_files(KitLookRows.files(rows))
		assert_null(_entry(harness, &"label", &"rest"), "%s on %s" % pair)
	for state: String in ["rest", "focused", "pressed"]:
		assert_false(KitLookSchema.pair_allowed(StringName(state), &"faded_ink", &"vellum"), state)
	assert_true(KitLookSchema.pair_allowed(&"unavailable_focused", &"faded_ink", &"vellum"))
	assert_true(KitLookSchema.pair_allowed(&"rest", &"dark_cut", &"bright_brass"))


func test_lettering_names_its_voice_and_ink_together() -> void:
	var rows: Array = [KitLookRows.look_row("label", "rest", {"voice": null})]
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files(rows))

	assert_null(_entry(harness, &"label", &"rest"))
	assert_true(_refused_paths(harness).contains("label.rest.voice"), _refused_paths(harness))


func test_a_knob_outside_its_safe_range_is_held_and_reported() -> void:
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files(KitLookRows.look_rows(), {"arrive_time": 0.5, "block_w_min": 300.0}))
	var knobs: KitKnobs = harness.catalog.knobs(&"ui_knobs") as KitKnobs

	assert_not_null(knobs)
	if knobs == null:
		return
	assert_almost_eq(knobs.arrive_time, 0.15, 0.0001, "held to the art bible's limit")
	assert_le(knobs.block_w_min, knobs.block_w_max, "block_w_min held to block_w_max")
	assert_eq(harness.entries_of(ValidationReport.Outcome.CLAMPED).size(), 2, str(harness.report.as_lines()))


func test_the_three_ui_options_reach_settings_options_with_their_defaults() -> void:
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files())
	var defaults: Dictionary = {}
	for def: OptionDef in harness.catalog.records(&"settings_options"):
		defaults[def.id] = def.default_value

	assert_eq(defaults.get(&"ui.text_size"), &"auto")
	assert_eq(defaults.get(&"ui.plain_lettering"), false)
	assert_eq(defaults.get(&"ui.motion"), true)


func test_rule_38s_letters_are_printable_ascii_latin_1_and_latin_extended_a() -> void:
	var letters: PackedInt32Array = KitLook.letters()

	assert_eq(letters.size(), 352 - 33, "U+0020 to U+017F less U+007F to U+009F")
	assert_eq(letters[0], 0x20)
	assert_eq(letters[letters.size() - 1], 0x17F)
	assert_false(letters.has(0x7F) or letters.has(0x85) or letters.has(0x9F))


func test_the_fallback_face_has_every_letter_and_passes_the_boot_check() -> void:
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files())
	var look: KitLook = _look(harness)

	assert_eq(KitLook.missing_letters(ThemeDB.fallback_font).size(), 0)
	assert_eq(look.check_faces(), 0)
	assert_eq(harness.logger.fault_count(), 0)
	assert_eq(look.face(&"reading"), ThemeDB.fallback_font)
	assert_eq(look.ink(&"madder"), Color8(128, 30, 24))
	assert_eq(look.ground(&"oak"), Color8(92, 62, 36))
	assert_eq(look.entry(&"choice", 3).ink, &"faded_ink")
	assert_almost_eq(look.pointer_size(), 12.0, 0.0001)


func test_a_face_that_lacks_a_letter_is_reported_by_the_boot_check() -> void:
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files())
	var bare: FontFile = FontFile.new()
	var font_for: Callable = func(face_id: StringName, voice: StringName) -> Font:
		return bare if voice == &"title" else ThemeDB.fallback_font
	var look: KitLook = _look(harness, font_for)

	assert_eq(look.check_faces(), 1, "one face fails")
	assert_eq(harness.logger.fault_count(), 1)
	var said: String = str(harness.sink.entries)
	assert_true(said.contains("title"), said)
