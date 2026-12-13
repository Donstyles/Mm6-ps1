## Place pipeline story 004: a layout scene's marks, lines and knobs are read by name through
## `PlaceLayout`, a missing one fails by name, reading never changes the file, a note in
## `editor_description` survives a pack, and the preview is never packed (ADR-0001 Decision 2 and
## Key Interfaces).
extends "res://tests/support/test_case.gd"

## The committed fixture layout (made by `tests/fixtures/places/make_fixture_court.gd`).
const FIXTURE: String = "res://tests/fixtures/places/fixture_court/layout.tscn"
const SAVE_DIR: String = "user://layout_test"
const SAVE_PATH: String = "user://layout_test/layout.tscn"
const CLOSE: float = 1e-5


func after_each() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	if DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR)


# --- reading the fixture ------------------------------------------------------------------------

func test_a_read_layout_gives_its_anchor_line_knobs_id_placements_and_notes() -> void:
	var layout: PlaceLayout = PlaceLayout.read(FIXTURE)

	assert_eq(layout.errors(), PackedStringArray(), "the fixture reads clean")
	assert_eq(layout.place_name(), &"fixture_court", "place name")
	assert_eq(layout.place_seed(), 11, "place seed")

	var gate: Transform3D = layout.anchor(&"gate_foot")
	assert_true(gate.origin.is_equal_approx(Vector3(10, 0, 4)), "gate_foot at " + str(gate.origin))
	assert_true(gate.basis.z.is_equal_approx(Vector3(1, 0, 0)),
			"gate_foot turned a quarter about y: " + str(gate.basis.z))
	var well: Transform3D = layout.anchor(&"old_well")
	assert_true(well.origin.is_equal_approx(Vector3(101, 0, 2)),
			"a mark under a folder is in the place's space: " + str(well.origin))

	var road: PackedVector3Array = layout.line(&"road")
	var want: PackedVector3Array = PackedVector3Array([Vector3(0, 0, 10), Vector3(10, 0, 10),
			Vector3(20, 1, 15)])
	assert_eq(road.size(), want.size(), "road points")
	for i: int in mini(road.size(), want.size()):
		assert_true(road[i].is_equal_approx(want[i]), "road point %d: %s" % [i, road[i]])

	assert_almost_eq(layout.knob(&"wall_height"), 4.0, CLOSE, "wall_height")
	assert_almost_eq(layout.knob(&"ruin"), 0.25, CLOSE, "ruin")
	assert_eq(layout.mark_id(&"east_lift"), "fixture_court/lift/east", "east_lift's id")

	var placed: Array[PlacementInfo] = layout.placements()
	assert_eq(placed.size(), 2, "two placements")
	if placed.size() == 2:
		assert_eq(placed[0].id, "fixture_court/shrine/old_well", "first in tree order")
		assert_eq(placed[0].kind, &"shrine", "its kind")
		assert_eq(placed[0].data, {"blessing": "sight", "uses": 3}, "its settings")
		assert_true(placed[0].transform.origin.is_equal_approx(Vector3(101, 0, 2)), "where it was left")
		assert_false(placed[0].arrival, "a shrine is not an arrival")
		assert_eq(placed[1].id, "fixture_court/arrival/main", "the arrival")
		assert_true(placed[1].arrival, "kind arrival sets arrival")

	var notes: Array[PlaceNote] = layout.notes()
	assert_eq(notes.size(), 1, "one note")
	if notes.size() == 1:
		assert_eq(notes[0].name, &"bird_here", "the note's mark")
		assert_eq(notes[0].text, "Something should fly over the wall here.", "the note's words")
		assert_true(notes[0].transform.origin.is_equal_approx(Vector3(5, 6, 7)), "where it is")

	assert_eq(layout.errors(), PackedStringArray(), "no question above failed")


func test_a_placements_settings_are_a_copy_the_script_cannot_write_back() -> void:
	var layout: PlaceLayout = PlaceLayout.read(FIXTURE)

	layout.placements()[0].data["uses"] = 99

	assert_eq(layout.placements()[0].data["uses"], 3, "a second ask is untouched")


# --- failing by name ----------------------------------------------------------------------------

func test_a_missing_anchor_an_id_from_a_mark_with_none_and_a_knob_out_of_range_fail_by_name() -> void:
	var root: PlaceLayoutRoot = _memory_root()
	var layout: PlaceLayout = PlaceLayout.from_root(root, "memory")
	root.free()

	var missing: Transform3D = layout.anchor(&"no_such_anchor")
	var no_id: String = layout.mark_id(&"gate_foot")
	var high: float = layout.knob(&"ruin")
	layout.knob(&"no_such_knob")
	layout.line(&"no_such_line")
	layout.anchor(&"bird_here")

	var problems: PackedStringArray = layout.errors()
	assert_eq(missing, Transform3D.IDENTITY, "a missing anchor answers the identity")
	assert_eq(no_id, "", "a mark with no id answers an empty id")
	assert_almost_eq(high, 1.5, CLOSE, "an out-of-range knob still answers its value")
	assert_eq(problems.size(), 6, "one line each: " + str(problems))
	_has(problems, ["anchor", "'no_such_anchor'", "no mark"])
	_has(problems, ["mark_id", "'gate_foot'", "no id"])
	_has(problems, ["knob", "'ruin'", "1.5", "outside 0 to 1"])
	_has(problems, ["knob", "'no_such_knob'"])
	_has(problems, ["line", "'no_such_line'"])
	_has(problems, ["anchor", "'bird_here'", "a note"])


func test_the_same_fault_asked_twice_is_listed_once() -> void:
	var root: PlaceLayoutRoot = _memory_root()
	var layout: PlaceLayout = PlaceLayout.from_root(root, "memory")
	root.free()

	layout.anchor(&"no_such_anchor")
	layout.anchor(&"no_such_anchor")

	assert_eq(layout.errors().size(), 1, str(layout.errors()))


func test_two_marks_with_one_name_fail_by_name_and_path() -> void:
	var root: PlaceLayoutRoot = _memory_root()
	var folder: Node3D = Node3D.new()
	folder.name = &"towers"
	_add(root, root, folder)
	_add(root, folder, PlaceMark.make(&"gate_foot", PlaceMark.Role.ANCHOR))

	var layout: PlaceLayout = PlaceLayout.from_root(root, "memory")
	root.free()

	assert_eq(layout.errors().size(), 1, str(layout.errors()))
	_has(layout.errors(), ["two marks named 'gate_foot'", "towers/gate_foot"])


func test_a_missing_file_and_a_root_of_another_class_fail_by_path() -> void:
	var none: PlaceLayout = PlaceLayout.read("res://tests/fixtures/places/no_place/layout.tscn")
	var plain: Node3D = Node3D.new()
	var wrong: PlaceLayout = PlaceLayout.from_root(plain, "plain.tscn")
	plain.free()

	_has(none.errors(), ["no layout at", "no_place/layout.tscn"])
	_has(wrong.errors(), ["plain.tscn", "PlaceLayoutRoot"])


# --- the file is never changed -------------------------------------------------------------------

func test_reading_leaves_the_file_byte_for_byte() -> void:
	var before: String = FileAccess.get_sha256(FIXTURE)

	var layout: PlaceLayout = PlaceLayout.read(FIXTURE)
	layout.anchor(&"no_such_anchor")
	layout.placements()
	PlaceLayout.read(FIXTURE)

	assert_eq(before.length(), 64, "a SHA-256 was taken")
	assert_eq(FileAccess.get_sha256(FIXTURE), before, "the same SHA-256 after two reads")


func test_a_note_in_editor_description_survives_a_pack_and_a_save() -> void:
	var root: PlaceLayoutRoot = _memory_root()
	var gate: Node = root.get_node(^"gate_foot")
	gate.editor_description = "Keep the foot clear of the road."
	var pack: PackedScene = PackedScene.new()
	var packed: Error = pack.pack(root)
	root.free()
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var saved: Error = ResourceSaver.save(pack, SAVE_PATH)

	var loaded: PackedScene = ResourceLoader.load(SAVE_PATH, "",
			ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	var copy: Node = loaded.instantiate() if loaded != null else null

	assert_eq(packed, OK, "packed")
	assert_eq(saved, OK, "saved")
	assert_not_null(copy, "loaded and made")
	if copy != null:
		assert_eq(copy.get_node(^"gate_foot").editor_description, "Keep the foot clear of the road.",
				"the note came back")
		copy.free()
	var fixture: Node = (load(FIXTURE) as PackedScene).instantiate()
	assert_eq(fixture.get_node(^"gate_foot").editor_description, "Keep the foot clear of the road.",
			"and the committed fixture keeps its own")
	fixture.free()


# --- the preview is never packed ---------------------------------------------------------------

func test_a_packed_root_with_its_preview_showing_holds_no_preview_node() -> void:
	var root: PlaceLayoutRoot = _memory_root()
	root.show_preview = true
	var marks: int = _owned_count(root)
	for cell: String in ["cell_0_0", "cell_1_0"]:
		var stand_in: MeshInstance3D = MeshInstance3D.new()
		stand_in.name = cell
		root.add_preview(stand_in)

	var previews: Array[Node] = root.preview_nodes()
	var owned: int = 0
	for node: Node in previews:
		if node.owner != null:
			owned += 1
	var pack: PackedScene = PackedScene.new()
	var packed: Error = pack.pack(root)
	var state: SceneState = pack.get_state()
	var names: PackedStringArray = PackedStringArray()
	for i: int in state.get_node_count():
		names.append(String(state.get_node_name(i)))
	root.free()

	assert_eq(previews.size(), 2, "two preview nodes were added")
	assert_eq(owned, 0, "a preview node has no owner")
	assert_eq(packed, OK, "packed")
	assert_eq(state.get_node_count(), marks + 1, "the root and its owned nodes only: " + str(names))
	assert_false(names.has("cell_0_0") or names.has("cell_1_0"), "no preview node: " + str(names))


func test_clearing_the_preview_frees_its_nodes_and_hiding_it_clears_it() -> void:
	var root: PlaceLayoutRoot = _memory_root()
	root.show_preview = true
	var stand_in: MeshInstance3D = MeshInstance3D.new()
	root.add_preview(stand_in)

	root.show_preview = false

	assert_eq(root.preview_nodes().size(), 0, "hidden: no preview nodes")
	assert_false(is_instance_valid(stand_in), "the stand-in was freed")
	root.free()


# --- marks -------------------------------------------------------------------------------------

func test_snap_is_set_at_creation_on_for_placements_and_off_for_anchors_and_notes() -> void:
	var placed: PlaceMark = PlaceMark.make(&"a", PlaceMark.Role.PLACEMENT)
	var anchor: PlaceMark = PlaceMark.make(&"b", PlaceMark.Role.ANCHOR)
	var note: PlaceMark = PlaceMark.make(&"c", PlaceMark.Role.NOTE)

	assert_true(placed.snap, "placement")
	assert_false(anchor.snap, "anchor")
	assert_false(note.snap, "note")
	assert_eq(String(placed.name), "a", "named")
	anchor.snap = true
	anchor.role = PlaceMark.Role.ANCHOR
	assert_true(anchor.snap, "a later role write leaves the owner's snap alone")
	for mark: PlaceMark in [placed, anchor, note]:
		mark.free()


# --- helpers -----------------------------------------------------------------------------------

## A root with an anchor with no id, an anchor with an id, a note and two knobs, one out of range.
func _memory_root() -> PlaceLayoutRoot:
	var root: PlaceLayoutRoot = PlaceLayoutRoot.new()
	root.name = &"layout"
	root.place_name = &"memory_court"
	root.knobs = [_knob(&"wall_height", 4.0, 2.0, 8.0), _knob(&"ruin", 1.5, 0.0, 1.0)] as Array[PlaceKnob]
	_add(root, root, PlaceMark.make(&"gate_foot", PlaceMark.Role.ANCHOR))
	var lift: PlaceMark = PlaceMark.make(&"east_lift", PlaceMark.Role.ANCHOR)
	lift.id = "memory_court/lift/east"
	_add(root, root, lift)
	var note: PlaceMark = PlaceMark.make(&"bird_here", PlaceMark.Role.NOTE)
	note.note = "A bird."
	_add(root, root, note)
	return root


func _knob(knob_name: StringName, value: float, low: float, high: float) -> PlaceKnob:
	var knob: PlaceKnob = PlaceKnob.new()
	knob.name = knob_name
	knob.value = value
	knob.min_value = low
	knob.max_value = high
	return knob


func _add(root: Node, parent: Node, child: Node) -> void:
	parent.add_child(child)
	child.owner = root


func _owned_count(root: Node) -> int:
	var count: int = 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child: Node in node.get_children(true):
			if child.owner == root:
				count += 1
				stack.append(child)
	return count


## Fails unless one line of `problems` holds every part.
func _has(problems: PackedStringArray, parts: Array) -> void:
	for line: String in problems:
		var all: bool = true
		for part: Variant in parts:
			if not line.contains(str(part)):
				all = false
				break
		if all:
			return
	fail("no line holds %s in %s" % [str(parts), str(problems)])
