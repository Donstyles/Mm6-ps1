## Place pipeline story 039 (lead rulings 2, 3, 4 and 7): the budgets' file holds ADR-0013's
## ceilings; a scene of 1,001 separate meshes and one of over 300,000 primitives, built here and
## never saved, each fail `PlaceBudgets` naming the eye and the count, and the same scenes within
## the ceilings pass; a far scene stood under a real `FarPicture` raises the count by its own
## figures, which are reported apart; and a real baked place (`gate_court`, baked in a second
## engine process to `user://`) has every file its manifest names sized and is within the memory
## ceilings.
##
## `bash tests/run.sh` is headless and the engine's counters read 0 there, so these cases count
## with `PlaceBudgets.tally` (a draw call a surface of each visible mesh). The engine's own
## counters judge the same fixtures under xvfb in `tests/picture/places/culling_same_picture.gd`
## (`bash tools/ci/culling_check.sh`).
##
## Nothing is written to `assets/baked/`; the `user://` root is removed in `after_each`.
extends "res://tests/support/test_case.gd"

const ROOT: String = "user://place_budgets"
const PLACE: StringName = &"gate_court"
const BAKE_SECONDS: String = "600"
## The fixtures' eye, as the check names one.
const EYE: String = "0 (fixture, at (0.00, 0.00, 0.00))"
## The layers of the far scene made here.
const FAR_LAYERS: int = 5
## The far picture's samples (none).
const MSAA: int = 0

var _budgets: PlaceBudgets = null
var _nodes: Array[Node] = []
var _far: FarPicture = null


func before_each() -> void:
	frame_limit = 9600
	var problems: PackedStringArray = PackedStringArray()
	_budgets = PlaceBudgets.read_file(PlaceBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the budgets' file reads")


func after_each() -> void:
	if _far != null:
		_far.teardown()
	_far = null
	for node: Node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()
	_remove(ROOT)


func test_the_budgets_file_holds_the_ceilings_of_adr_0013() -> void:
	if not assert_not_null(_budgets):
		return
	assert_eq(_budgets.draw_calls_max, 1000, "Decision 5")
	assert_eq(_budgets.primitives_max, 300000, "Decision 5")
	assert_eq(_budgets.held_mb_max, 512.0, "Decision 12")
	assert_eq(_budgets.texture_mb_max, 256.0, "Decision 12")
	assert_eq(_budgets.load_seconds_max, 5.0, "Decision 6")


func test_a_scene_of_one_mesh_more_than_the_draw_call_ceiling_fails_naming_the_eye_and_the_count() -> void:
	# Arrange
	var over: Node3D = _keep(BudgetFixtures.many_meshes(_budgets.draw_calls_max + 1))
	# Act
	var counts: Dictionary = PlaceBudgets.tally(over, null)
	var lines: PackedStringArray = _budgets.judge_counts("fixture", EYE, counts["calls"], EYE, counts["primitives"])
	# Assert
	assert_eq(counts["calls"], 1001)
	assert_eq(lines, PackedStringArray(["fixture: eye %s draws 1001 draw calls, over 1000" % EYE]))


func test_a_scene_of_as_many_meshes_as_the_draw_call_ceiling_passes() -> void:
	# Arrange
	var within: Node3D = _keep(BudgetFixtures.many_meshes(_budgets.draw_calls_max))
	# Act
	var counts: Dictionary = PlaceBudgets.tally(within, null)
	# Assert
	assert_eq(counts["calls"], 1000)
	assert_eq(_budgets.judge_counts("fixture", EYE, counts["calls"], EYE, counts["primitives"]), PackedStringArray())


func test_a_scene_over_the_primitive_ceiling_fails_naming_the_eye_and_the_count() -> void:
	# Arrange
	var over: Node3D = _keep(BudgetFixtures.dense_mesh(_budgets.primitives_max + 1))
	# Act
	var counts: Dictionary = PlaceBudgets.tally(over, null)
	var lines: PackedStringArray = _budgets.judge_counts("fixture", EYE, counts["calls"], EYE, counts["primitives"])
	# Assert
	assert_eq(counts["calls"], 1, "one mesh, one surface")
	assert_true(int(counts["primitives"]) > 300000, "over the ceiling: %d" % counts["primitives"])
	assert_eq(lines, PackedStringArray(["fixture: eye %s draws %d primitives, over 300000" % [EYE, counts["primitives"]]]))


func test_a_hidden_mesh_is_not_counted() -> void:
	# Arrange
	var scene: Node3D = _keep(BudgetFixtures.many_meshes(4))
	(scene.get_child(1) as MeshInstance3D).visible = false
	# Act and assert
	assert_eq(PlaceBudgets.tally(scene, null)["calls"], 3)


func test_the_far_scene_in_the_far_picture_raises_the_count_and_is_reported_as_its_own_figures() -> void:
	# Arrange: a world viewport of ten meshes with a real far picture under it (its sky dome only).
	var world: SubViewport = SubViewport.new()
	_keep(world)
	scene_root.add_child(world)
	world.add_child(BudgetFixtures.many_meshes(10))
	_far = FarPicture.new()
	_far.build(world, MSAA)
	var before: Dictionary = PlaceBudgets.tally(world, _far.viewport())
	# Act
	_far.show_layers(BudgetFixtures.far_scene(FAR_LAYERS))
	var with_far: Dictionary = PlaceBudgets.tally(world, _far.viewport())
	_far.show_layers(null)
	var after: Dictionary = PlaceBudgets.tally(world, _far.viewport())
	# Assert
	assert_eq(before["far_calls"], 1, "the far picture's sky dome alone")
	assert_eq(before["calls"], 11, "ten meshes and the dome")
	assert_eq(with_far["far_calls"], 1 + FAR_LAYERS, "the far scene's layers are counted in the far figure")
	assert_eq(with_far["calls"], 11 + FAR_LAYERS, "and in the whole")
	assert_eq(with_far["far_primitives"], int(before["far_primitives"]) + FAR_LAYERS, "a triangle a layer")
	assert_eq(with_far["primitives"], int(before["primitives"]) + FAR_LAYERS)
	assert_eq(after, before, "taking the far scene away takes its count away")


func test_a_real_baked_place_has_every_named_file_sized_and_is_within_the_memory_ceilings() -> void:
	# Arrange
	if not _bake(PLACE):
		return
	var dir: String = ROOT + "/" + String(PLACE)
	var manifest: PlaceManifest = ResourceLoader.load(dir + "/manifest.res") as PlaceManifest
	if not assert_not_null(manifest, "the baked manifest loads"):
		return
	# Act
	var problems: PackedStringArray = PackedStringArray()
	var paths: PackedStringArray = PlaceBudgets.manifest_paths(manifest, dir + "/manifest.res")
	var entries: Array[Dictionary] = PlaceBudgets.file_entries(paths, problems)
	var files_only: int = int(_budgets.estimate(entries)["held_bytes"])
	var cells: Node3D = _keep(Node3D.new())
	for cell: PlaceCell in manifest.cells:
		cells.add_child((ResourceLoader.load(cell.scene_path) as PackedScene).instantiate())
	entries.append_array(PlaceBudgets.texture_entries(cells))
	var sums: Dictionary = _budgets.estimate(entries)
	# Assert
	assert_eq(problems, PackedStringArray(), "every file the manifest names opens")
	assert_true(paths.size() >= 1 + manifest.cells.size(), "the manifest and a scene a cell at least: %s" % [paths])
	var on_disk: int = 0
	for item: Dictionary in entries:
		if not bool(item["texture"]):
			assert_true(int(item["bytes"]) > 0, "%s has a size" % item["path"])
			assert_true(String(item["path"]).begins_with(dir + "/"), "%s is the place's own file" % item["path"])
			on_disk += FileAccess.get_file_as_bytes(item["path"]).size()
	assert_eq(files_only, on_disk, "the files' share is their bytes on disk")
	assert_eq(int(sums["held_bytes"]), files_only + int(sums["texture_bytes"]), "held is the files and the textures")
	assert_eq(_budgets.judge_memory(String(PLACE), entries), PackedStringArray(), "gate_court is within both memory ceilings")
	assert_eq((sums["largest"] as Array).size(), _budgets.largest_files_named)


# --- helpers --------------------------------------------------------------------------------------

func _keep(node: Node) -> Node:
	_nodes.append(node)
	return node


## Bakes `place` from its own sources to `ROOT/<place>`; false, with the bake's lines as the
## failure, when it wrote no manifest.
func _bake(place: StringName) -> bool:
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", String(place), "--out", ROOT + "/" + String(place)]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(ROOT + "/" + String(place) + "/manifest.res"):
		fail("the bake of %s failed (%d):\n%s" % [place, code, "\n".join(out)])
		return false
	return true


## Removes the folder at `path` and everything under it, file by file.
func _remove(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_remove(path + "/" + sub)
	for file_name: String in dir.get_files():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + "/" + file_name))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
