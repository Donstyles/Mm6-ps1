## Place pipeline story 032, lead ruling 6: the test-only fixture `terrain_proving` grows a small
## stand of the kit's trees (three of each size, broadleaves and birches), so the bake's `plants`
## and `overdraw` steps run on real plants. The stand builds clean and in budget with every base on
## the field's ground, and the fixture's bake passes with both steps reporting the stand.
##
## The bake runs once a run, to the same `user://` folder `terrain_water_test.gd` bakes the fixture
## to (a second engine process), and its report is read.
extends "res://tests/support/test_case.gd"

const LAYOUT: String = "res://assets/places/terrain_proving/layout.tscn"
const SCRIPT: String = "res://tools/places/terrain_proving/place.gd"
const PLACE: String = "terrain_proving"
const ROOT: String = "user://terrain_water"
## The bake's hang guard, seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "300"
## The stand: its trees by sized kind, as the layout plants them.
const STAND: Dictionary[StringName, StringName] = {&"great_oak": &"broadleaf.large", &"old_oak": &"broadleaf.large",
		&"tall_birch": &"birch.large", &"mid_oak": &"broadleaf.medium", &"mid_birch": &"birch.medium",
		&"slope_birch": &"birch.medium", &"young_oak": &"broadleaf.small", &"young_birch": &"birch.small",
		&"sapling_birch": &"birch.small"}
const OF_EACH_SIZE: int = 3
## The only warnings the fixture's bake may print, each with its reason (story 032 ruling 16).
const LISTED_WARNINGS: Array[String] = [
	# There at HEAD before the stand (1.3 in 255 at (27.00, 0.03, 43.00), measured 2026-12-17): the
	# fixture's ground in full shade is under the never-black floor. With the stand the darkest point
	# is a tree's foot; a level-design warning, as gate court's is (story 081).
	"floor under cover: room outside:",
	# The fixture has no benchmark route (ADR-0013); there at HEAD.
	"map: no benchmark route for 'terrain_proving'",
	# The cold bake's time against its cap: it depends on the machine, so no test may assert it; the
	# stand's cost is reported in story 032's notes.
	"cold-bake budget:",
]
## The bake's cell side, as `place_bake_knobs.json` ships it, and the base's fit to the ground, metres.
const CELL: float = 64.0
const BASE_FIT: float = 0.05


func test_the_stand_builds_three_trees_of_each_size_in_budget_with_every_trunk_foot_under_the_ground() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	# Act
	place.call(&"build", builder, layout)
	var field: PlaceHeightField = place.get(&"field") as PlaceHeightField
	var names: Array[StringName] = builder.plant_names()
	var kinds: Array[StringName] = builder.plant_kinds()
	var lines: PackedStringArray = PlacePlantSpec.budget_lines(builder.triangles(), names, kinds, budgets, CELL)
	# Assert
	assert_eq(problems, PackedStringArray())
	assert_eq(builder.check(), PackedStringArray(), "the fixture builds clean")
	assert_eq(lines, PackedStringArray(), "every tree and cell is in budget")
	assert_eq(names.size(), STAND.size(), "the stand's trees: %s" % [names])
	var sizes: Dictionary[StringName, int] = {}
	for i: int in names.size():
		assert_eq(kinds[i], STAND.get(names[i], &""), "%s is the kind and size the layout plants" % names[i])
		sizes[PlaceKitBudgets.size_of(kinds[i])] = sizes.get(PlaceKitBudgets.size_of(kinds[i]), 0) + 1
	for size: StringName in [&"small", &"medium", &"large"]:
		assert_eq(sizes.get(size, 0), OF_EACH_SIZE, "trees of size %s" % size)
	for row: PlaceLayout.MarkRow in layout.marks():
		var plant: int = names.find(row.name)
		if plant < 0:
			continue
		# The trunk is the plant's first tube: its lowest corners lie under the field, no gap.
		var at: Vector3 = row.transform.origin
		var ground: float = field.height(at.x, at.z)
		var trunk_call: int = -1
		var lowest: Vector3 = Vector3(0.0, INF, 0.0)
		var solid: int = 0
		var cards: int = 0
		for t: BuilderTriangle in builder.triangles():
			if t.plant != plant:
				continue
			if t.call_name == &"card":
				cards += 1
				assert_false(t.solid, "%s: a card collides with nothing" % row.name)
			if t.call_name != &"tube_path":
				continue
			if trunk_call < 0:
				trunk_call = t.call_number
			if t.call_number == trunk_call:
				solid += 1 if t.solid else 0
				for p: Vector3 in [t.a, t.b, t.c]:
					if p.y < lowest.y:
						lowest = p
		assert_true(solid > 0 and cards > 0, "%s has a trunk that collides and cards" % row.name)
		assert_true(lowest.y < field.height(lowest.x, lowest.z) - BASE_FIT, "%s: its trunk's foot at %s is under the ground (%.3f)"
				% [row.name, lowest, field.height(lowest.x, lowest.z)])
		assert_true(lowest.y > ground - 2.0, "%s: its trunk starts near its own ground (%.3f), at %.3f" % [row.name, ground, lowest.y])


func test_the_fixtures_bake_passes_with_the_plants_and_overdraw_steps_reporting_the_stand() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	# Act
	var dir: String = _bake()
	if dir.is_empty():
		return
	var report: String = FileAccess.get_file_as_string(dir + "/report.txt")
	var plants: String = ""
	var overdraw: String = ""
	for line: String in report.split("\n"):
		if line.contains("plants: "):
			plants = line
		if line.contains("overdraw: "):
			overdraw = line
	# Assert
	var warnings: int = 0
	for line: String in report.split("\n"):
		if not line.begins_with("Warning: "):
			continue
		warnings += 1
		var listed: bool = false
		for head: String in LISTED_WARNINGS:
			listed = listed or line.begins_with("Warning: " + head)
		assert_true(listed, "a warning the list names with its reason: %s" % line)
	assert_true(warnings > 0, "the report's warnings were read: %d" % warnings)
	assert_true(plants.contains("plants: %d;" % STAND.size()), "the plants step counts the stand: '%s'" % plants)
	assert_false(report.contains("plants: none"), "the plants step no longer finds nothing")
	var deepest: RegEx = RegEx.create_from_string("overdraw: (\\d+) cards from (\\d+) eyes .*deepest ray (\\d+) ")
	var found: RegExMatch = deepest.search(overdraw)
	if not assert_not_null(found, "the overdraw step reports its deepest ray: '%s'" % overdraw):
		return
	assert_true(int(found.get_string(1)) > 0 and int(found.get_string(2)) > 0, "it cast at cards from eyes: '%s'" % overdraw)
	assert_le(int(found.get_string(3)), budgets.overdraw_depth_max(), "the deepest ray: '%s'" % overdraw)


# The fixture baked to `ROOT` by a second engine process, once a run; "" (failing) when it failed.
func _bake() -> String:
	var dir: String = ROOT + "/" + PLACE
	if FileAccess.file_exists(dir + "/manifest.res"):
		return dir
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", PLACE, "--out", ProjectSettings.globalize_path(dir)]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(dir + "/manifest.res"):
		fail("the %s bake failed (%d):\n%s" % [PLACE, code, "\n".join(out)])
		return ""
	return dir
