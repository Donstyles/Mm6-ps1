## Place pipeline story 056: `PlaceLayoutWriter` writes a generator's marks, line and knob into a
## layout. With no layout it writes one `PlaceLayout` reads, every mark named and noted
## `generated`, its ids `live` in `ids.txt`; run again on a layout the owner changed it moves
## nothing, does not add a mark whose id is retired again, and adds what is missing; the same seed
## twice on no layout gives the same bytes (lead rulings 2 to 5).
##
## The proof's generator is `_wanted` below: three wells, a gate, an anchor, a road and a knob,
## placed by seeded chance (ruling 6). Everything is written under `user://` and removed after.
extends "res://tests/support/test_case.gd"

const PLACE: String = "gen_town"
const ROOT_A: String = "user://generator_contract/a"
const ROOT_B: String = "user://generator_contract/b"
const TOP: String = "user://generator_contract"
const SEED: int = 1709
## How far the test's generator scatters a mark, in metres.
const SPREAD: float = 40.0
## Where the owner moves a well to.
const MOVED_TO: Vector3 = Vector3(3.5, 0.25, -7.0)
## What the owner sets the knob to.
const OWNER_KNOB: float = 6.5
const WELLS: Array[StringName] = [&"well_north", &"well_east", &"well_south"]


func after_each() -> void:
	for root: String in [ROOT_A, ROOT_B]:
		for file: String in ["layout.tscn", "ids.txt", PlaceLayoutWriter.SIDECAR_NAME]:
			if FileAccess.file_exists(root.path_join(file)):
				DirAccess.remove_absolute(root.path_join(file))
		if DirAccess.dir_exists_absolute(root):
			DirAccess.remove_absolute(root)
	if DirAccess.dir_exists_absolute(TOP):
		DirAccess.remove_absolute(TOP)


# --- no layout -----------------------------------------------------------------------------------

func test_no_layout_gives_a_layout_that_reads_with_every_mark_named_and_its_ids_live() -> void:
	var result: PlaceLayoutWriter.Result = _generate(ROOT_A, _wanted(SEED))

	assert_eq(result.problems, PackedStringArray(), "the write has no fault")
	assert_true(result.wrote, "the layout was written")
	assert_eq(result.added.size(), 7, "every wanted item was added")
	var layout: PlaceLayout = PlaceLayout.read(ROOT_A.path_join("layout.tscn"))
	assert_eq(layout.errors(), PackedStringArray(), "PlaceLayout reads it clean")
	assert_eq(layout.place_name(), StringName(PLACE), "place name")
	assert_eq(layout.place_seed(), SEED, "place seed")
	var names: Array[StringName] = []
	for row: PlaceLayout.MarkRow in layout.marks():
		names.append(row.name)
		assert_eq(row.note, PlaceLayoutWriter.GENERATED_NOTE, "mark '%s' is noted generated" % row.name)
	assert_eq(names, [&"well_north", &"well_east", &"well_south", &"gate_main", &"square"] as Array[StringName],
			"every mark by its name, in the order wanted")
	var wanted: Array[PlaceLayoutItem] = _wanted(SEED)
	assert_true(layout.anchor(&"well_east").is_equal_approx(wanted[1].transform), "well_east stands where wanted")
	assert_eq(layout.line(&"road_main"), wanted[5].points, "the road's points")
	assert_almost_eq(layout.knob(&"wall_height"), wanted[6].value, 1e-6, "the knob's value")
	assert_eq(layout.errors(), PackedStringArray(), "every question was answered")

	var problems: PackedStringArray = PackedStringArray()
	var listed: Array[IdEntry] = PlaceIdList.read_file(ROOT_A.path_join("ids.txt"), problems)
	assert_eq(problems, PackedStringArray(), "ids.txt parses")
	var lines: PackedStringArray = PackedStringArray()
	for entry: IdEntry in listed:
		lines.append(PlaceIdList.line_for(entry))
	assert_eq(lines, PackedStringArray(["gen_town/well/well_north live well", "gen_town/well/well_east live well",
			"gen_town/well/well_south live well", "gen_town/gate/gate_main live gate"]), "every id, live")
	assert_eq(PlaceIdList.check(PLACE, listed, PlaceIdList.uses_from_layout(layout)), PackedStringArray(),
			"the id check passes on layout and list")


func test_the_same_seed_twice_on_no_layout_gives_the_same_bytes_and_another_seed_does_not() -> void:
	_generate(ROOT_A, _wanted(SEED))
	_generate(ROOT_B, _wanted(SEED))

	for file: String in ["layout.tscn", "ids.txt", PlaceLayoutWriter.SIDECAR_NAME]:
		var first: PackedByteArray = FileAccess.get_file_as_bytes(ROOT_A.path_join(file))
		assert_false(first.is_empty(), "%s was written" % file)
		assert_eq(FileAccess.get_file_as_bytes(ROOT_B.path_join(file)), first, "%s is the same bytes" % file)
	var text: String = FileAccess.get_file_as_string(ROOT_A.path_join("layout.tscn"))
	assert_true(text.contains("unique_id="), "the engine writes node ids, so the test covers them")
	assert_true(text.contains("[ext_resource "), "the engine writes resource ids, so the test covers them")

	var seeded: PackedByteArray = FileAccess.get_file_as_bytes(ROOT_A.path_join("layout.tscn"))
	after_each()
	_generate(ROOT_B, _wanted(SEED + 1))
	assert_ne(FileAccess.get_file_as_bytes(ROOT_B.path_join("layout.tscn")), seeded,
			"another seed is another layout")


# --- a layout the owner changed ------------------------------------------------------------------

func test_a_second_run_moves_nothing_leaves_a_retired_mark_out_and_adds_what_is_missing() -> void:
	_generate(ROOT_A, _wanted(SEED))
	var layout_path: String = ROOT_A.path_join("layout.tscn")
	var ids_path: String = ROOT_A.path_join("ids.txt")
	# The owner moves a well, deletes another and retires its id, deletes the road, and turns the
	# knob.
	var root: PlaceLayoutRoot = _layout_root(layout_path)
	(root.get_node(^"well_north") as PlaceMark).position = MOVED_TO
	_delete(root, ^"well_east")
	_delete(root, ^"road_main")
	root.knobs[0].value = OWNER_KNOB
	_keep(root, layout_path)
	_put(ids_path, FileAccess.get_file_as_string(ids_path).replace(
			"gen_town/well/well_east live well", "gen_town/well/well_east retired well"))
	var owner_bytes: PackedByteArray = FileAccess.get_file_as_bytes(layout_path)

	# The same seed again, with one mark the owner never had.
	var wanted: Array[PlaceLayoutItem] = _wanted(SEED)
	wanted.append(PlaceLayoutItem.mark(&"shrine_hill", PlaceMark.Role.PLACEMENT, &"shrine",
			Transform3D(Basis.IDENTITY, Vector3(12, 0, 12))))
	var result: PlaceLayoutWriter.Result = _generate(ROOT_A, wanted)

	assert_eq(result.problems, PackedStringArray(), "the second write has no fault")
	assert_eq(result.retired, [&"well_east"] as Array[StringName], "the retired well is left out")
	assert_eq(result.added, [&"road_main", &"shrine_hill"] as Array[StringName],
			"the deleted line (no id to retire) and the new mark are added")
	var layout: PlaceLayout = PlaceLayout.read(layout_path)
	assert_eq(layout.errors(), PackedStringArray(), "the layout reads clean")
	assert_true(layout.anchor(&"well_north").origin.is_equal_approx(MOVED_TO),
			"the moved well stays where the owner put it: %s" % layout.anchor(&"well_north").origin)
	var names: Array[StringName] = []
	for row: PlaceLayout.MarkRow in layout.marks():
		names.append(row.name)
	assert_false(names.has(&"well_east"), "the retired well is not in the layout")
	assert_true(names.has(&"shrine_hill"), "the mark the owner never had is in the layout")
	assert_almost_eq(layout.knob(&"wall_height"), OWNER_KNOB, 1e-6, "the owner's knob value stays")
	assert_eq(layout.line(&"road_main"), wanted[5].points, "the road is back")
	assert_eq(layout.errors(), PackedStringArray(), "every question was answered")
	var ids_text: String = FileAccess.get_file_as_string(ids_path)
	assert_true(ids_text.contains("gen_town/well/well_east retired well\n"), "the retired id stays retired")
	assert_true(ids_text.ends_with("gen_town/shrine/shrine_hill live shrine\n"), "the new id is added live, last")
	# Every line the owner's file had about a node is still there, byte for byte.
	var now_text: String = FileAccess.get_file_as_string(layout_path)
	for line_text: String in owner_bytes.get_string_from_utf8().split("\n"):
		if line_text.begins_with("[node ") or line_text.begins_with("transform = "):
			assert_true(now_text.contains(line_text + "\n"), "the owner's line is kept: %s" % line_text)

	# A third run with nothing missing touches no file.
	var settled: PackedByteArray = FileAccess.get_file_as_bytes(layout_path)
	var third: PlaceLayoutWriter.Result = _generate(ROOT_A, wanted)
	assert_false(third.wrote, "nothing to add, nothing written")
	assert_eq(FileAccess.get_file_as_bytes(layout_path), settled, "the layout's bytes are as they were")


func test_a_renamed_mark_is_not_added_twice_and_a_faulty_ids_list_writes_nothing() -> void:
	_generate(ROOT_A, _wanted(SEED))
	var layout_path: String = ROOT_A.path_join("layout.tscn")
	var root: PlaceLayoutRoot = _layout_root(layout_path)
	root.get_node(^"gate_main").name = &"the_great_gate"
	_keep(root, layout_path)
	var renamed: PackedByteArray = FileAccess.get_file_as_bytes(layout_path)

	var result: PlaceLayoutWriter.Result = _generate(ROOT_A, _wanted(SEED))
	assert_eq(result.problems, PackedStringArray(), "no fault")
	assert_true(result.kept.has(&"gate_main"), "the gate's id is on the renamed mark, so it is kept")
	assert_eq(FileAccess.get_file_as_bytes(layout_path), renamed, "and the layout is not touched")

	_put(ROOT_A.path_join("ids.txt"), "gen_town/well/well_north maybe well\n")
	var refused: PlaceLayoutWriter.Result = _generate(ROOT_A, _wanted(SEED + 1))
	assert_eq(refused.problems.size(), 1, "one fault: %s" % "; ".join(refused.problems))
	assert_false(refused.wrote, "a faulty ids list writes nothing")
	assert_eq(FileAccess.get_file_as_bytes(layout_path), renamed, "the layout is as it was")


# --- helpers -------------------------------------------------------------------------------------

## The test's generator: what it wants for `place_seed`, each number drawn from a stream named by
## the item (the builder's `seed_for` rule), so one item's draw never shifts another's.
func _wanted(place_seed: int) -> Array[PlaceLayoutItem]:
	var out: Array[PlaceLayoutItem] = []
	for well: StringName in WELLS:
		out.append(PlaceLayoutItem.mark(well, PlaceMark.Role.PLACEMENT, &"well", _spot(place_seed, well),
				{"depth": 4}))
	out.append(PlaceLayoutItem.mark(&"gate_main", PlaceMark.Role.ANCHOR, &"gate", _spot(place_seed, &"gate_main"),
			{}, true))
	out.append(PlaceLayoutItem.mark(&"square", PlaceMark.Role.ANCHOR, &"", _spot(place_seed, &"square")))
	out.append(PlaceLayoutItem.line(&"road_main", PackedVector3Array([_spot(place_seed, &"road_main/0").origin,
			_spot(place_seed, &"road_main/1").origin, _spot(place_seed, &"road_main/2").origin])))
	var draws: PlaceKitDraws = PlaceKitDraws.new(StableHash.stream_seed(place_seed, &"wall_height"))
	out.append(PlaceLayoutItem.knob(&"wall_height", draws.between(3.0, 5.0), 2.0, 8.0))
	return out


func _spot(place_seed: int, stream: StringName) -> Transform3D:
	var draws: PlaceKitDraws = PlaceKitDraws.new(StableHash.stream_seed(place_seed, stream))
	var at: Vector3 = Vector3(draws.between(-SPREAD, SPREAD), 0.0, draws.between(-SPREAD, SPREAD))
	return Transform3D(Basis(Vector3.UP, draws.between(0.0, TAU)), at)


func _generate(root: String, wanted: Array[PlaceLayoutItem]) -> PlaceLayoutWriter.Result:
	return PlaceLayoutWriter.write(PLACE, root.path_join("layout.tscn"), root.path_join("ids.txt"), wanted, SEED)


func _layout_root(path: String) -> PlaceLayoutRoot:
	var pack: PackedScene = ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	return pack.instantiate() as PlaceLayoutRoot


## Saves `root` at `path` as the editor would, and frees it.
func _keep(root: PlaceLayoutRoot, path: String) -> void:
	var pack: PackedScene = PackedScene.new()
	pack.pack(root)
	ResourceSaver.save(pack, path)
	root.free()


func _delete(root: Node, path: NodePath) -> void:
	var node: Node = root.get_node(path)
	root.remove_child(node)
	node.free()


func _put(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
