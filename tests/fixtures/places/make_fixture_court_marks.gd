## Writes the two layout variants of place pipeline story 015 from the fixture court's layout,
## through the engine's own saver, with each one's `ids.txt`. Run once from the project folder;
## the output is committed and the tests only read it:
## `godot --headless --path . -s res://tests/fixtures/places/make_fixture_court_marks.gd`
##
## - `fixture_court_marks/`: the old well lifted 1.5 m above the court's floor (snapped down and
##   reported), and two `plodder` creatures, one with a `leash_range` of 80 m (over one 64 m cell:
##   a warning) and one of 30 m.
## - `fixture_court_crowd/`: 25 `plodder` creatures, one over `creatures_awake_max` (24).
##
## Both keep the court's place name, so the court's script bakes them (`--script`).
extends SceneTree

const SOURCE: String = "res://tests/fixtures/places/fixture_court"
const MARKS: String = "res://tests/fixtures/places/fixture_court_marks"
const CROWD: String = "res://tests/fixtures/places/fixture_court_crowd"
## The creature kind placed: one of the roster's first four kinds.
const CREATURE: StringName = &"plodder"
const CROWD_COUNT: int = 25


func _initialize() -> void:
	var ok: bool = _write_marks() and _write_crowd()
	quit(0 if ok else 1)


func _write_marks() -> bool:
	var root: Node = _court()
	var well: PlaceMark = root.get_node(^"shrines/old_well") as PlaceMark
	well.position = Vector3(1, 1.5, 2)
	_add(root, _creature(&"far_roamer", Vector3(20, 0, 4), 80.0))
	_add(root, _creature(&"near_roamer", Vector3(24, 0, 4), 30.0))
	var ids: String = FileAccess.get_file_as_string(SOURCE + "/ids.txt")
	ids += "fixture_court/plodder/far_roamer live plodder\nfixture_court/plodder/near_roamer live plodder\n"
	return _save(root, MARKS, ids)


func _write_crowd() -> bool:
	var root: Node = _court()
	var ids: String = FileAccess.get_file_as_string(SOURCE + "/ids.txt")
	for n: int in CROWD_COUNT:
		var name: StringName = StringName("p%02d" % (n + 1))
		_add(root, _creature(name, Vector3(2.0 + 2.0 * (n % 5), 0, 2.0 * floorf(n / 5.0) - 6.0), 0.0))
		ids += "fixture_court/plodder/%s live plodder\n" % name
	return _save(root, CROWD, ids)


func _court() -> Node:
	var pack: PackedScene = ResourceLoader.load(SOURCE + "/layout.tscn", "PackedScene",
			ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	return pack.instantiate()


func _creature(mark_name: StringName, at: Vector3, leash: float) -> PlaceMark:
	var mark: PlaceMark = PlaceMark.make(mark_name, PlaceMark.Role.PLACEMENT)
	mark.id = "fixture_court/plodder/%s" % mark_name
	mark.kind = CREATURE
	if leash > 0.0:
		mark.settings = {"leash_range": leash}
	mark.position = at
	return mark


func _add(root: Node, child: Node) -> void:
	root.add_child(child)
	child.owner = root


func _save(root: Node, folder: String, ids: String) -> bool:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var pack: PackedScene = PackedScene.new()
	var packed: Error = pack.pack(root)
	root.free()
	var saved: Error = ResourceSaver.save(pack, folder + "/layout.tscn")
	var file: FileAccess = FileAccess.open(folder + "/ids.txt", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(ids)
	file.close()
	return packed == OK and saved == OK
