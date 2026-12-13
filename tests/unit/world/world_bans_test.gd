## World structure story 008, criterion 4 (ADR-0008 Decision 6, Validation 15): nothing under
## `src/world/` frees a node by the queued call or changes the scene, and no script used by a cell
## or part scene defines a tree callback or a notification handler (the predelete one included).
## The cell and part scenes read are the in-memory test place's and any baked scene file under
## `res://assets/baked/` (none until a place is baked).
extends "res://tests/support/test_case.gd"

const WORLD_ROOT: String = "res://src/world"
const BAKED_ROOT: String = "res://assets/baked"
## Built from parts so this file's own text holds neither ban.
const BANNED_CALLS: Array[String] = ["queue" + "_free", "change_scene" + "_to"]
const BANNED_METHODS: Array[String] = ["_ready", "_enter_tree", "_exit_tree", "_notification"]


# Every file under `root` whose name ends with one of `endings`, depth first.
func _files_under(root: String, endings: Array[String], out: Array[String]) -> void:
	var dir: DirAccess = DirAccess.open(root)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_files_under(root.path_join(sub), endings, out)
	for file: String in dir.get_files():
		for ending: String in endings:
			if file.ends_with(ending):
				out.append(root.path_join(file))


# "<scene> <node> <method>" for every banned method a script of a node in `scene` defines.
func _callbacks_in(scene: PackedScene, label: String, out: Array[String]) -> void:
	var root: Node = scene.instantiate()
	var nodes: Array[Node] = [root]
	while not nodes.is_empty():
		var node: Node = nodes.pop_back()
		nodes.append_array(node.get_children())
		var script: Script = node.get_script() as Script
		if script == null:
			continue
		for method: Dictionary in script.get_script_method_list():
			if BANNED_METHODS.has(String(method["name"])):
				out.append("%s %s %s" % [label, node.name, method["name"]])
	root.free()


func test_src_world_has_no_queued_free_or_scene_change_found() -> void:
	# Arrange
	var files: Array[String] = []
	_files_under(WORLD_ROOT, [".gd"] as Array[String], files)
	var found: Array[String] = []
	# Act
	for path: String in files:
		var text: String = FileAccess.get_file_as_string(path)
		for banned: String in BANNED_CALLS:
			if text.contains(banned):
				found.append("%s: %s" % [path, banned])
	# Assert
	assert_true(files.size() > 10, "the world scripts were read: %d" % files.size())
	assert_eq(found, [] as Array[String], "banned calls under src/world/")


func test_cell_and_part_scenes_define_no_tree_callback() -> void:
	# Arrange
	var place: TestPlace = TestPlaceMaker.make()
	var scenes: Dictionary[String, PackedScene] = {}
	for cell: PlaceCell in place.manifest.cells:
		scenes[cell.scene_path] = place.resources[cell.scene_path] as PackedScene
	for part: PlacePart in place.manifest.parts:
		scenes[part.scene_path] = place.resources[part.scene_path] as PackedScene
	var baked: Array[String] = []
	_files_under(BAKED_ROOT, [".scn", ".tscn"] as Array[String], baked)
	for path: String in baked:
		scenes[path] = load(path) as PackedScene
	var found: Array[String] = []
	# Act
	for path: String in scenes:
		if assert_not_null(scenes[path], "a scene at %s" % path):
			_callbacks_in(scenes[path], path, found)
	# Assert
	assert_eq(scenes.size(), baked.size() + 3, "two cells and one part of the test place, and the baked scenes")
	assert_eq(found, [] as Array[String], "tree callbacks in cell or part scenes")
