## Place pipeline story 076: `LoadPlaceTask` records, at each cell's scene step, the instance RIDs
## of each piece's meshes and of each part's picture in `PlaceRenderView` (ADR-0020 Decision 3, the
## RIDs row; ADR-0008 amendment 2026-12-14). Criteria 1, 2 and 4 (lead ruling 2 moved 3 to story
## 070). Loaded through the place harness from `StackedTestPlace`: two rooms on two floors in one
## cell, one frame a step.
extends "res://tests/support/test_case.gd"

const PLACE: StringName = &"test_place"
## Frames a load may take before the test gives up.
const FRAME_LIMIT: int = 240
## Method names a read-only base must not start with (criterion 4).
const WRITER_PREFIXES: Array[String] = ["set_", "add_", "hold", "refill", "clear", "free", "record_",
		"mark_", "make_", "use_"]

var _harness: PlaceHarness


func before_each() -> void:
	frame_limit = 1200


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null


# Launches the stacked place's load and steps a frame at a time until Exploring. `each_frame` is
# called after every frame. True when Exploring was reached.
func _load(each_frame: Callable = Callable()) -> bool:
	_harness = PlaceHarness.new(scene_root, StackedTestPlace.make(), 1)
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	for i: int in FRAME_LIMIT:
		await _harness.step(1)
		if each_frame.is_valid():
			each_frame.call()
		if _harness.flow.top().mode_id == &"exploring":
			return true
	return false


# The instance RIDs of every `MeshInstance3D` under `root` (itself included) whose `room` is
# `room`, or of every one when `every`, in tree order.
func _rids_under(root: Node, room: int, every: bool) -> Array[RID]:
	var found: Array[RID] = []
	var nodes: Array[Node] = [root]
	nodes.append_array(root.find_children("*", "MeshInstance3D", true, false))
	for node: Node in nodes:
		var mesh: MeshInstance3D = node as MeshInstance3D
		if mesh == null:
			continue
		if every or int(mesh.get_meta(StackedTestPlace.ROOM_META, -1)) == room:
			found.append(mesh.get_instance())
	return found


# Criterion 1 ---------------------------------------------------------------------------------

func test_each_piece_holds_exactly_the_instance_rids_of_its_rooms_meshes() -> void:
	# Arrange
	assert_true(await _load(), "the stacked place loads")
	var view: PlaceRenderView = _harness.ledger.render_view()
	var manifest: PlaceManifest = _harness.place.manifest
	var cells: Node = _harness.ledger.place_node.get_node(^"Cells")
	# Act
	var given: Array = []
	for piece: int in StackedTestPlace.PIECE_MESHES.size():
		given.append(view.piece_mesh_rids(piece))
	# Assert
	var every: Array[RID] = []
	for piece: int in StackedTestPlace.PIECE_MESHES.size():
		var cell: PlaceCell = manifest.cells[manifest.pieces[piece * 2]]
		var scene: Node = cells.get_node("cell_" + cell.cell_id)
		var expected: Array[RID] = _rids_under(scene, manifest.pieces[piece * 2 + 1], false)
		assert_eq(expected.size(), StackedTestPlace.PIECE_MESHES[piece], "piece %d: the fixture's meshes" % piece)
		assert_eq(given[piece], expected, "piece %d: exactly its room's meshes, in tree order" % piece)
		for rid: RID in given[piece]:
			assert_true(rid.is_valid(), "piece %d: a live instance" % piece)
			assert_false(every.has(rid), "piece %d: no RID in two pieces" % piece)
			every.append(rid)
	var unroomed: Array[RID] = _rids_under(cells.get_node(^"cell_0_0"), -1, false)
	assert_eq(unroomed.size(), 1, "one mesh with no room")
	assert_false(every.has(unroomed[0]), "a mesh with no room joins no piece")
	var picture: Node = _harness.ledger.place_node.get_node(^"Parts").get_child(0)
	var part_expected: Array[RID] = _rids_under(picture, -1, true)
	assert_eq(part_expected.size(), StackedTestPlace.PART_MESHES, "the part picture's meshes")
	assert_eq(view.part_picture_rids(0), part_expected, "the part's picture, every mesh in tree order")
	assert_true(view.piece_mesh_rids(-1).is_empty(), "no piece -1")
	assert_true(view.piece_mesh_rids(StackedTestPlace.PIECE_MESHES.size()).is_empty(), "no piece past the count")
	assert_true(view.part_picture_rids(1).is_empty(), "no part past the count")


# Criterion 2 ---------------------------------------------------------------------------------

func test_rid_arrays_are_made_once_at_their_scene_step_and_never_grow() -> void:
	# Arrange
	var pieces: int = StackedTestPlace.PIECE_MESHES.size()
	var first: Array = []
	first.resize(pieces + 1)
	var fills: Array[int] = []
	fills.resize(pieces + 1)
	var faults: Array[String] = []
	var watch: Callable = func() -> void:
		var view: PlaceRenderView = _harness.ledger.render_view()
		for slot: int in pieces + 1:
			var rids: Array[RID] = view.piece_mesh_rids(slot) if slot < pieces else view.part_picture_rids(0)
			var want: int = StackedTestPlace.PIECE_MESHES[slot] if slot < pieces else StackedTestPlace.PART_MESHES
			if first[slot] == null:
				if rids.is_empty():
					continue
				first[slot] = rids
				fills[slot] += 1
				if rids.size() != want:
					faults.append("frame %d slot %d: %d RIDs, want %d" % [_harness.frames, slot, rids.size(), want])
				if not rids.is_read_only():
					faults.append("frame %d slot %d: not read-only" % [_harness.frames, slot])
			elif not is_same(rids, first[slot]) or rids.size() != want:
				faults.append("frame %d slot %d: replaced or resized" % [_harness.frames, slot])
	# Act
	var loaded: bool = await _load(watch)
	await _harness.step(2)
	watch.call()
	# Assert
	assert_true(loaded, "the stacked place loads")
	assert_eq(faults, [] as Array[String], "every array made once, at its size, read-only, never replaced")
	var once: Array[int] = []
	once.resize(pieces + 1)
	once.fill(1)
	assert_eq(fills, once, "each piece's and the part's array filled exactly once")
	assert_true(_harness.ledger.render_view().piece_mesh_rids(-1).is_read_only(), "the empty answer is read-only too")


# Criterion 4 ---------------------------------------------------------------------------------

func test_the_bridge_and_creatures_read_through_read_only_bases() -> void:
	# Arrange
	assert_true(await _load(), "the stacked place loads")
	var bases: Array[Script] = [PlaceRenderView, PieceView, ActivityPlace] as Array[Script]
	# Act
	var writers: Array[String] = []
	for base: Script in bases:
		for method: Dictionary in base.get_script_method_list():
			var method_name: String = method.get("name", "")
			for prefix: String in WRITER_PREFIXES:
				if method_name.begins_with(prefix):
					writers.append("%s.%s" % [base.get_global_name(), method_name])
	# Assert
	assert_eq(writers, [] as Array[String], "no setter on a read-only base")
	var pieces: PieceView = _harness.ledger.piece_view()
	assert_eq(pieces.piece_count(), StackedTestPlace.PIECE_MESHES.size(), "the ledger's piece view holds the place")
	assert_eq(pieces.piece_at(Vector3(5.0, StackedTestPlace.LOFT_LOW + 1.0, 9.0)), 2, "the loft, over the hall")
	assert_eq(pieces.piece_at(Vector3(5.0, 1.0, 9.0)), 0, "the hall, under the loft")
	assert_true(_harness.ledger.render_view() is PlaceRenderView, "the bridge's view is the base")
