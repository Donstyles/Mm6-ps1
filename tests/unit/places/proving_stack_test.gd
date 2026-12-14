## Place pipeline story 090: `proving_stack`, the small layered test place whose visibility table
## hides pieces, so the culling check (story 077) proves something. Its committed sources
## (`assets/places/proving_stack/`, `tools/places/proving_stack/place.gd`) are baked by
## `tools/bake_place.gd` and the baked manifest and printed report are read: three layers and the
## three joins with their directions, one loop, at least a third of its unordered piece pairs hidden
## at least one way (lead ruling 21), the cellar and the loft never seeing each other, `test_only`
## written (lead ruling 3), and `PlaceCatalog.player_places()` leaving it out (lead ruling 17).
##
## The bake runs once a run, as `gate_court_walk_test.gd`'s does: the first test bakes to `ROOT` in a
## second engine process and keeps its printed report beside the output; later tests read that bake.
## `tests/run.sh` points `user://` at a throwaway folder, so nothing is written to `assets/baked/`.
## The Independence rule allows the file reads: the thing under test is the bake's output.
extends "res://tests/support/test_case.gd"

## The bake's root and the place's folder in it: the catalog names the place by its folder.
const ROOT: String = "user://proving_stack_test"
const PLACE: StringName = &"proving_stack"
## The place every player is offered today, standing beside the test place in the catalogue.
const PLAYER_PLACE: StringName = &"gate_court"
## The bake's printed report, kept beside the output.
const BAKE_OUTPUT: String = ROOT + "/bake_output.txt"
## The bake's own size classes (`world_nav_classes.json` is not shipped).
const NAV_KNOBS: String = "res://tools/place/data/place_nav_knobs.json"
## The bake's hang guard, in seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "180"
## The three layers the place script declares, lowest first.
const LAYERS: Array[StringName] = [&"cellar", &"yard", &"loft"]
## The two rooms that must never see each other (the story's second criterion).
const CELLAR: StringName = &"cellar"
const LOFT: StringName = &"loft"
## The drop's fall, metres (lead ruling 1), and the tolerance it is read to.
const DROP_FALL: float = 2.9
const NEAR: float = 0.01
## The report's layer line (`PlaceRouteGraph`): three declared.
const LAYERS_LINE: String = "Line: layers: 3 declared: cellar at -2.90 m, yard at 0.00 m, loft at 4.00 m"
## The report's loop line (`PlaceRouteGraph`): one loop.
const LOOP_LINE: String = "Line: loops: 1,"
## The share of unordered piece pairs that must be hidden: at least one in `HIDDEN_SHARE_OF`.
const HIDDEN_SHARE_OF: int = 3


# --- criterion 1: layers, joins and the loop --------------------------------------------------------

func test_the_baked_place_has_three_layers_joined_by_two_stairs_and_a_one_way_drop() -> void:
	var manifest: PlaceManifest = _manifest()
	if manifest == null:
		return
	var joined: Dictionary[StringName, bool] = {}
	for join: JoinInfo in manifest.joins:
		joined[join.layer_a] = true
		joined[join.layer_b] = true
	assert_eq(joined.keys(), LAYERS as Array, "the joins meet the three layers, lowest first")
	var text: String = _baked_output()
	assert_true(text.contains(LAYERS_LINE), "the report's layer line: %s" % _line_of(text, "Line: layers:"))
	assert_eq(manifest.joins.size(), 3, "three joins")
	if manifest.joins.size() != 3:
		return
	_assert_join(manifest.joins[0], &"stairs", &"cellar", &"yard", false, "join #1, the cellar stair")
	_assert_join(manifest.joins[1], &"stairs", &"yard", &"loft", false, "join #2, the loft stair")
	_assert_join(manifest.joins[2], &"drop", &"yard", &"cellar", true, "join #3, the drop")
	assert_almost_eq(manifest.joins[2].fall, DROP_FALL, NEAR, "the drop falls 2.9 m")


func test_the_bake_reports_one_loop_and_every_layer_reached_from_the_arrival() -> void:
	var text: String = _baked_output()
	if text == "":
		return
	assert_true(text.contains(LOOP_LINE), "the report's loop line: %s" % _line_of(text, "Line: loops:"))
	var reach: String = _line_of(text, "Line: reach:")
	for layer: StringName in LAYERS:
		assert_true(reach.contains("%s reached" % layer), "%s reached: %s" % [layer, reach])


# --- criterion 2: the table hides pieces ------------------------------------------------------------

func test_at_least_a_third_of_the_unordered_piece_pairs_are_hidden_at_least_one_way() -> void:
	var table: PieceTable = _table()
	if table == null:
		return
	var count: int = table.piece_count()
	var pairs: int = count * (count - 1) / 2
	var hidden: int = 0
	for a: int in count:
		for b: int in range(a + 1, count):
			if not table.sees(a, b) or not table.sees(b, a):
				hidden += 1
	assert_true(pairs > 0, "the place has pieces to pair: %d" % count)
	assert_true(hidden * HIDDEN_SHARE_OF >= pairs, "hidden pairs %d of %d, at least a third" % [hidden, pairs])


func test_the_cellar_and_the_loft_do_not_see_each_other() -> void:
	var manifest: PlaceManifest = _manifest()
	var table: PieceTable = _table()
	if manifest == null or table == null:
		return
	var cellar: int = _piece_of_room(manifest, table, CELLAR)
	var loft: int = _piece_of_room(manifest, table, LOFT)
	assert_true(cellar >= 0 and loft >= 0, "a cellar piece %d and a loft piece %d" % [cellar, loft])
	assert_false(table.sees(cellar, loft), "the cellar does not see the loft")
	assert_false(table.sees(loft, cellar), "the loft does not see the cellar")


# --- criterion 6: a test place, never offered to the player -----------------------------------------

func test_the_baked_manifest_reads_as_a_test_place() -> void:
	var manifest: PlaceManifest = _manifest()
	if manifest == null:
		return
	assert_true(manifest.test_only, "the bake writes the script's test_only()")


func test_the_player_facing_list_leaves_out_proving_stack_and_lists_gate_court() -> void:
	var manifest: PlaceManifest = _manifest()
	if manifest == null:
		return
	var report: ValidationReport = ValidationReport.new()
	var catalog: PlaceCatalog = PlaceCatalog.new(_nav_classes(), Log.new(RecordingLogSink.new()))
	catalog.load_all(ROOT, report)
	# gate_court's own bake takes some 30 s; its stand-in is this bake with gate_court's flag, false
	# (its script declares no `test_only()`), held under its name.
	var court: PlaceManifest = manifest.duplicate() as PlaceManifest
	court.test_only = false
	catalog.add_manifest(court, report, PLAYER_PLACE)
	assert_eq(report.count_of(ValidationReport.Outcome.REFUSED), 0, "no REFUSED: %s" % [report.as_lines()])
	assert_true(catalog.has_place(PLACE), "the test place is held and loadable by name")
	var listed: Array[StringName] = catalog.player_places()
	assert_false(listed.has(PLACE), "proving_stack is not offered: %s" % [listed])
	assert_true(listed.has(PLAYER_PLACE), "gate_court is offered: %s" % [listed])


# --- helpers ----------------------------------------------------------------------------------------

func _assert_join(join: JoinInfo, kind: StringName, from_layer: StringName, to_layer: StringName,
		one_way: bool, what: String) -> void:
	assert_eq(join.kind, kind, what + ": kind")
	assert_eq(join.layer_a, from_layer, what + ": from")
	assert_eq(join.layer_b, to_layer, what + ": to")
	assert_eq(join.one_way, one_way, what + ": one way")


func _dir() -> String:
	return ROOT + "/" + String(PLACE)


## The baked manifest, baking first when no bake is held yet; null (with the failure) when none.
func _manifest() -> PlaceManifest:
	if _baked_output() == "":
		return null
	var manifest: PlaceManifest = ResourceLoader.load(_dir() + "/manifest.res", "",
			ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest
	if manifest == null:
		fail("no manifest at %s" % _dir())
	return manifest


## The baked manifest's pieces and table, as the game reads them; null when there is no manifest.
func _table() -> PieceTable:
	var manifest: PlaceManifest = _manifest()
	if manifest == null:
		return null
	var table: PieceTable = PieceTable.new()
	table.refill(manifest)
	return table


## The first piece of the room named `room_name`, or -1.
func _piece_of_room(manifest: PlaceManifest, table: PieceTable, room_name: StringName) -> int:
	for piece: int in table.piece_count():
		var room: int = table.room_of_piece(piece)
		if room >= 0 and room < manifest.rooms.size() and manifest.rooms[room].name == room_name:
			return piece
	return -1


## The bake's printed report, baking first when no bake is held yet; "" (with the bake's lines as
## the failure) when it failed.
func _baked_output() -> String:
	if FileAccess.file_exists(BAKE_OUTPUT) and FileAccess.file_exists(_dir() + "/manifest.res"):
		return FileAccess.get_file_as_string(BAKE_OUTPUT)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", String(PLACE), "--out", _dir()]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var text: String = "\n".join(out)
	if code != 0 or not FileAccess.file_exists(_dir() + "/manifest.res"):
		fail("the bake failed (%d):\n%s" % [code, text])
		return ""
	var file: FileAccess = FileAccess.open(BAKE_OUTPUT, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	return text


## The first line of `text` that starts with `start`, or "".
func _line_of(text: String, start: String) -> String:
	for line: String in text.split("\n"):
		if line.begins_with(start):
			return line
	return ""


func _nav_classes() -> Array[NavClass]:
	var problems: PackedStringArray = PackedStringArray()
	var nav: PlaceNavBake = PlaceNavBake.read_file(NAV_KNOBS, problems)
	assert_eq(problems, PackedStringArray(), "the nav knobs read")
	return nav.classes if nav != null else ([] as Array[NavClass])
