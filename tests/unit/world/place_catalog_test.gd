## World structure story 004: `PlaceCatalog` reads every baked manifest once and refuses a wrong
## class, a missing file, a duplicate cell id or stale navigation classes, one `REFUSED` each
## (ADR-0008 Decision 11, Key Interfaces `PlaceCatalog`; ADR-0001's manifest; ADR-0007's report).
##
## Criterion 3 writes a small bake to `user://` (`tests/run.sh` points it at a throwaway folder);
## the Independence rule allows it because the class under test is a file reader. Every file and
## folder written is removed in `after_each`.
extends "res://tests/support/test_case.gd"

const ROOT: String = "user://place_catalog_test"
const GOOD: StringName = &"good_court"
const BAD: StringName = &"bad_court"
const CLASS_NAMES: Array[StringName] = [&"small", &"party"]

var _sink: RecordingLogSink
var _report: ValidationReport
var _catalog: PlaceCatalog
var _written: Array[String] = []


func before_each() -> void:
	_sink = RecordingLogSink.new()
	_report = ValidationReport.new()
	_catalog = PlaceCatalog.new(_classes(), Log.new(_sink))


func after_each() -> void:
	_written.reverse()
	for path: String in _written:
		DirAccess.remove_absolute(path)
	_written.clear()


# The data file's class list: two classes, fixed figures.
func _classes() -> Array[NavClass]:
	var classes: Array[NavClass] = []
	for index: int in CLASS_NAMES.size():
		var nav_class: NavClass = NavClass.new()
		nav_class.name = CLASS_NAMES[index]
		nav_class.agent_radius = 0.25 + 0.25 * index
		nav_class.agent_height = 1.0 + index
		nav_class.agent_max_climb = 0.5
		nav_class.agent_max_slope = 45.0
		classes.append(nav_class)
	return classes


# A two-cell manifest whose paths sit under `folder`, one part, the matching class list.
func _manifest(folder: String) -> PlaceManifest:
	var manifest: PlaceManifest = PlaceManifest.new()
	for cell_id: String in ["0_0", "1_0"]:
		var cell: PlaceCell = PlaceCell.new()
		cell.cell_id = cell_id
		cell.square = Rect2(64.0 * int(cell_id.get_slice("_", 0)), 0.0, 64.0, 64.0)
		cell.scene_path = folder.path_join("cell_%s.scn" % cell_id)
		var chunk: CellChunk = CellChunk.new()
		chunk.path = folder.path_join("collision_%s_0.res" % cell_id)
		cell.chunks.append(chunk)
		for nav_class: StringName in CLASS_NAMES:
			cell.nav_paths.append(folder.path_join("nav_%s_%s.res" % [cell_id, nav_class]))
		manifest.cells.append(cell)
	var part: PlacePart = PlacePart.new()
	part.id = &"gate"
	part.scene_path = folder.path_join("part_gate.scn")
	part.shape_path = folder.path_join("part_gate_shape.res")
	manifest.parts.append(part)
	manifest.nav_classes = _classes()
	return manifest


# Writes every file `manifest` names (but `skip`) and the manifest itself into `<ROOT>/<place>/`.
func _bake(place: StringName, skip: String = "") -> String:
	var folder: String = ROOT.path_join(place)
	DirAccess.make_dir_recursive_absolute(folder)
	if not _written.has(ROOT):
		_written.append(ROOT)
	_written.append(folder)
	var manifest: PlaceManifest = _manifest(folder)
	var node: Node3D = Node3D.new()
	var scene: PackedScene = PackedScene.new()
	scene.pack(node)
	node.free()
	for cell: PlaceCell in manifest.cells:
		_save(scene, cell.scene_path, skip)
		for chunk: CellChunk in cell.chunks:
			_save(BoxShape3D.new(), chunk.path, skip)
		for path: String in cell.nav_paths:
			_save(NavigationMesh.new(), path, skip)
	for part: PlacePart in manifest.parts:
		_save(scene, part.scene_path, skip)
		_save(BoxShape3D.new(), part.shape_path, skip)
	_save(manifest, folder.path_join("manifest.res"), "")
	return folder


func _save(res: Resource, path: String, skip: String) -> void:
	if path == skip:
		return
	assert_eq(ResourceSaver.save(res, path), OK, "wrote %s" % path)
	_written.append(path)


func _refused_lines() -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	for entry: ReportEntry in _report.entries():
		if entry.outcome == ValidationReport.Outcome.REFUSED:
			lines.append(entry.as_line())
	return lines


func test_valid_two_cell_manifest_is_held_with_no_entry() -> void:
	# Arrange
	var manifest: PlaceManifest = _manifest("res://assets/baked/good_court")
	# Act
	_catalog.add_manifest(manifest, _report, GOOD)
	# Assert
	assert_eq(_report.entries().size(), 0, "no entry: %s" % [_report.as_lines()])
	assert_true(_catalog.has_place(GOOD))
	assert_true(is_same(_catalog.manifest_of(GOOD), manifest), "the same manifest")
	assert_false(_catalog.is_refused(GOOD))
	assert_eq(_catalog.manifests().size(), 1)


func test_unknown_name_is_not_held() -> void:
	_catalog.add_manifest(_manifest("res://x"), _report, GOOD)
	assert_false(_catalog.has_place(&"nowhere"))
	assert_null(_catalog.manifest_of(&"nowhere"))
	assert_false(_catalog.is_refused(&"nowhere"))


func test_name_comes_from_the_manifest_folder_when_not_given() -> void:
	var manifest: PlaceManifest = _manifest("res://x")
	manifest.take_over_path("res://assets/baked/east_gate/manifest.res")
	_catalog.add_manifest(manifest, _report)
	assert_true(_catalog.has_place(&"east_gate"))


func test_null_manifest_is_one_refused_entry() -> void:
	_catalog.add_manifest(null, _report, BAD)
	var lines: PackedStringArray = _refused_lines()
	assert_eq(lines.size(), 1, "one REFUSED: %s" % [lines])
	if lines.size() == 1:
		assert_true(lines[0].contains(String(BAD)), "names the place: %s" % lines[0])
		assert_true(lines[0].contains("PlaceManifest"), "names the check: %s" % lines[0])
	assert_null(_catalog.manifest_of(BAD))
	assert_true(_catalog.is_refused(BAD))


func test_wrong_class_manifest_file_is_refused() -> void:
	# Arrange: a bake folder whose manifest.res holds a shape
	var folder: String = ROOT.path_join(BAD)
	DirAccess.make_dir_recursive_absolute(folder)
	_written.append(ROOT)
	_written.append(folder)
	_save(BoxShape3D.new(), folder.path_join("manifest.res"), "")
	# Act
	_catalog.load_all(ROOT, _report)
	# Assert
	var lines: PackedStringArray = _refused_lines()
	assert_eq(lines.size(), 1, "one REFUSED: %s" % [lines])
	if lines.size() == 1:
		assert_true(lines[0].contains(String(BAD)), "names the place: %s" % lines[0])
		assert_true(lines[0].contains("PlaceManifest"), "names the check: %s" % lines[0])
	assert_null(_catalog.manifest_of(BAD))
	assert_true(_catalog.is_refused(BAD))


func test_duplicate_cell_id_is_one_refused_entry() -> void:
	# Arrange
	var manifest: PlaceManifest = _manifest("res://x")
	manifest.cells[1].cell_id = "0_0"
	# Act
	_catalog.add_manifest(manifest, _report, BAD)
	# Assert
	var lines: PackedStringArray = _refused_lines()
	assert_eq(lines.size(), 1, "one REFUSED: %s" % [lines])
	if lines.size() == 1:
		assert_true(lines[0].contains(String(BAD)), "names the place: %s" % lines[0])
		assert_true(lines[0].contains("cell_id"), "names the check: %s" % lines[0])
		assert_true(lines[0].contains("0_0"), "names the id: %s" % lines[0])
	assert_null(_catalog.manifest_of(BAD))
	assert_false(_catalog.has_place(BAD))


func test_nav_classes_differing_in_one_figure_is_one_refused_entry() -> void:
	var manifest: PlaceManifest = _manifest("res://x")
	manifest.nav_classes[1].agent_radius += 0.125
	_catalog.add_manifest(manifest, _report, BAD)
	var lines: PackedStringArray = _refused_lines()
	assert_eq(lines.size(), 1, "one REFUSED: %s" % [lines])
	if lines.size() == 1:
		assert_true(lines[0].contains(String(BAD)), "names the place: %s" % lines[0])
		assert_true(lines[0].contains("nav_classes"), "names the check: %s" % lines[0])
	assert_null(_catalog.manifest_of(BAD))


func test_nav_classes_in_another_order_is_one_refused_entry() -> void:
	var manifest: PlaceManifest = _manifest("res://x")
	manifest.nav_classes.reverse()
	_catalog.add_manifest(manifest, _report, BAD)
	var lines: PackedStringArray = _refused_lines()
	assert_eq(lines.size(), 1, "one REFUSED: %s" % [lines])
	if lines.size() == 1:
		assert_true(lines[0].contains("nav_classes"), "names the check: %s" % lines[0])
	assert_null(_catalog.manifest_of(BAD))


func test_the_same_place_added_twice_keeps_the_first_and_refuses_the_second() -> void:
	var first: PlaceManifest = _manifest("res://x")
	_catalog.add_manifest(first, _report, GOOD)
	_catalog.add_manifest(_manifest("res://y"), _report, GOOD)
	assert_eq(_refused_lines().size(), 1)
	assert_true(is_same(_catalog.manifest_of(GOOD), first), "the first is kept")


func test_add_manifest_does_not_check_that_paths_exist() -> void:
	_catalog.add_manifest(_manifest("res://not/a/real/folder"), _report, GOOD)
	assert_eq(_report.entries().size(), 0)
	assert_true(_catalog.has_place(GOOD))


func test_load_all_holds_the_good_bake_and_refuses_the_missing_chunk() -> void:
	# Arrange
	_bake(GOOD)
	var bad_folder: String = ROOT.path_join(BAD)
	var missing: String = bad_folder.path_join("collision_1_0_0.res")
	_bake(BAD, missing)
	# Act
	_catalog.load_all(ROOT, _report)
	# Assert
	assert_true(_catalog.has_place(GOOD), "good held")
	assert_not_null(_catalog.manifest_of(GOOD))
	assert_eq(_catalog.manifest_of(GOOD).cells.size(), 2 if _catalog.manifest_of(GOOD) != null else -1)
	var lines: PackedStringArray = _refused_lines()
	assert_eq(lines.size(), 1, "one REFUSED: %s" % [lines])
	assert_eq(_report.entries().size(), 1, "no other entry")
	if lines.size() == 1:
		assert_true(lines[0].contains(missing), "names the missing path: %s" % lines[0])
		assert_true(lines[0].contains(String(BAD)), "names the place: %s" % lines[0])
	assert_null(_catalog.manifest_of(BAD))
	assert_true(_catalog.is_refused(BAD), "bad refused")
	assert_false(_catalog.is_refused(GOOD), "good not refused")
	assert_false(_catalog.is_refused(&"never_seen"), "never seen not refused")
	assert_eq(_catalog.manifests().size(), 1, "only the good one listed")


func test_load_all_over_a_folder_that_does_not_exist_holds_nothing_and_reports_nothing() -> void:
	_catalog.load_all("user://place_catalog_test_none", _report)
	assert_eq(_report.entries().size(), 0)
	assert_eq(_catalog.manifests().size(), 0)


# --- the player-facing list (place pipeline story 090 lead ruling 17) ---------------------------

func test_player_places_skips_a_test_only_place_and_keeps_the_order_held() -> void:
	var test_place: PlaceManifest = _manifest("res://t")
	test_place.test_only = true
	_catalog.add_manifest(_manifest("res://y"), _report, BAD)
	_catalog.add_manifest(test_place, _report, &"proving_stack")
	_catalog.add_manifest(_manifest("res://x"), _report, GOOD)
	assert_eq(_catalog.player_places(), [BAD, GOOD] as Array[StringName])
	assert_true(_catalog.has_place(&"proving_stack"), "a test place is still held and loadable")


func test_player_places_leaves_out_a_refused_place() -> void:
	var stale: PlaceManifest = _manifest("res://y")
	stale.nav_classes = []
	_catalog.add_manifest(stale, _report, BAD)
	_catalog.add_manifest(_manifest("res://x"), _report, GOOD)
	assert_eq(_catalog.player_places(), [GOOD] as Array[StringName])
