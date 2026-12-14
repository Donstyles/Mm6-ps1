## World queries' data (ADR-0010 Decision 14; ADR-0007): `world_collision_knobs.json`, every knob
## of ADR-0010's Key Interfaces `CollisionKnobs` with ADR-0013 Decision 8's three counts and, as
## ADR-0013 was amended for ADR-0020 Decision 5, the Still cap and the wake ceiling (creature
## behaviour story 104; `creatures_active_ceiling` never under `creatures_awake_max`). A value
## outside its range is a shipped-data fault, so the file is refused and Boot stops (ADR-0007
## Decision 5's default; no `on_bad`). Ranges the records do not give are the narrowest that
## hold the starting value and the records' stated limits; each says its source.
##
## Also `world_ground_kinds.json` (Decision 7; ADR-0007's `GroundKind` row; world queries story
## 013): sealed `GroundKind` rows keyed by `id`. A bad row is refused alone; a list with no `wade`
## kind, or no `deep_water` marked `cannot_stand`, is refused whole and Boot stops.
##
## Also `world_nav_classes.json` (Decision 12; ADR-0001's `NavClass`, built by
## `NavClasses.class_from_row`; world queries story 029): the size classes in class index order.
## The table is declared `whole_file()` (story 029b): any row fault (a missing or unknown field, a
## word for a figure, a repeated name) refuses the file whole, as do `NavClassRows`' checks (a
## figure off the 0.125 m grid, no rows, a list not rising strictly in radius and height), and Boot
## stops.
class_name CollisionSchema
extends Schema

const _OWNER: StringName = &"ADR-0010"
const _COUNTS: StringName = &"ADR-0013"
## The ground kinds table's file id.
const GROUND_KINDS: StringName = &"world_ground_kinds"
## The deep water kind Decision 7 requires, marked `cannot_stand`.
const DEEP_WATER: StringName = &"deep_water"
## The size classes table's file id.
const NAV_CLASSES: StringName = &"world_nav_classes"

# The size classes' checks; held here because a bound Callable does not keep its object alive.
var _class_checks: NavClassRows = null


## Declares `assets/data/world/world_collision_knobs.json`.
func _init() -> void:
	super(&"world")
	var knobs: RowSpec = RowSpec.new()
	# Above 0 so a body never touches what it stopped at; below rest_margin (row check).
	_number(knobs, &"skin", 0.0001, 0.01, "Gap a body keeps from what stopped it (Decision 3).")
	# Rest info's margin: wider than skin, under a body's step (Decision 2).
	_number(knobs, &"rest_margin", 0.001, 0.05, "Margin of the rest info a sweep asks on a hit (Decision 2).")
	# The start rule's skin, 1 mm (Decision 2); above 0, under 1 cm.
	_number(knobs, &"ray_start_skin", 0.0001, 0.01, "A first hit this near a ray's start falls under the start rule (Decision 2).")
	# The re-cast's offset, 2 mm (Decision 2); must clear ray_start_skin (row check).
	_number(knobs, &"ray_recast_offset", 0.0005, 0.02, "How far off the surface the start rule re-casts (Decision 2).")
	# The no-progress stop, 0.1 mm as P1 to P4 and P12 ran it (Decision 3).
	_number(knobs, &"progress_min", 0.00001, 0.001, "Less flat progress than this in a piece is no progress (Decision 3).")
	# The registry's grid, 4 m (Decision 8): above 0, a cell wider than any body, under a place cell.
	_number(knobs, &"registry_grid", 1.0, 16.0, "Side of the mover registry's grid cells (Decision 8).")
	# 1 only: a larger window is a revision of ADR-0013 Decision 8, not a tuning step.
	_whole(knobs, &"nav_window", 1, 1, "Cells round the creature's cell a path may search: 1 is 3 x 3 (Decision 12).", _OWNER)
	# 0.5 m (Decision 12); above 0, under a cell's width.
	_number(knobs, &"path_goal_tolerance", 0.1, 1.0, "A path ending this near its goal, flat, has reached it (Decision 12).")
	# 24 (ADR-0013 Decision 8): a content limit; more is a revision, fewer is allowed.
	_whole(knobs, &"creatures_awake_max", 1, 24, "Most living creatures in the held place (ADR-0013 Decision 8).", _COUNTS)
	# 1, range 1 to 3 (ADR-0013 Decision 8).
	_whole(knobs, &"paths_per_frame_max", 1, 3, "Paths the path queue serves a frame (ADR-0013 Decision 8).", _COUNTS)
	# 12 (ADR-0013 Decision 8); at least 5, one piece's ground ray and the gap rule's 4 (Decision 5).
	_whole(knobs, &"probe_rays_max", 5, 12, "Most ground rays a creature a frame, gap rays counted (ADR-0013 Decision 8).", _COUNTS)
	# 24 (ADR-0020 Decision 5; ADR-0013 Decision 8 as amended): a content limit, more is a revision;
	# 0 is ADR-0020's rollback (no Still tier).
	_whole(knobs, &"creatures_still_max", 0, 24, "Most Still creatures in the held place: a body, nothing of their own (ADR-0020 Decision 5).", _COUNTS)
	# 32 (ADR-0020 Decisions 5 and 7; ADR-0013's named worst frame (g)); at least creatures_awake_max
	# (row check), so equal to it is no wake past the cap.
	_whole(knobs, &"creatures_active_ceiling", 1, 32, "Most Active creatures when harm or a cry wakes past creatures_awake_max (ADR-0020 Decision 7).", _COUNTS)
	knobs.check_row(refuse_disordered_skins)
	knobs.check_row(refuse_ceiling_under_cap)
	knobs_file(&"world_collision_knobs", 1, true, knobs, CollisionKnobs.from_row)

	var kinds: RowSpec = RowSpec.new()
	kinds.ident(&"id").means("The ground kind's id, named by the bake's face runs (Decision 7).").owned_by(_OWNER)
	# Nullable until Sound has footfall definitions (story 013, Lead ruling needed).
	kinds.ref(&"footfall", &"sound_defs").nullable() \
			.means("The sound definition a footfall on this kind plays (Decision 7).").owned_by(_OWNER)
	kinds.flag(&"wade").means("Waded: walked at wade_factor of the speed (Movement rule 13).").owned_by(_OWNER)
	kinds.flag(&"cannot_stand").means("Never stood on, walked onto or landed on (Decision 7).").owned_by(_OWNER)
	kinds.keyed_by([&"id"] as Array[StringName])
	table_file(GROUND_KINDS, 1, true, kinds, GroundKind.from_row)
	check_across(refuse_kinds_without_wade_or_deep_water)

	# The file order is the class index, so no row may be dropped alone: `whole_file()` refuses the
	# file on any row fault. NavClassRows judges every figure, so the fields carry no literal limits.
	_class_checks = NavClassRows.new(NAV_CLASSES)
	var classes: RowSpec = RowSpec.new().whole_file()
	classes.ident(&"name") \
			.means("The class's name; its row's place is the class index (Decision 12).").owned_by(_OWNER)
	_class_figure(classes, &"agent_radius", &"m", "Agent radius: above 0, a whole number of 0.125, rising (Decision 12).")
	_class_figure(classes, &"agent_height", &"m", "Agent height: above 0, a whole number of 0.125, rising (Decision 12).")
	_class_figure(classes, &"agent_max_climb", &"m", "Highest step climbed: at least 0, a whole number of 0.125 (Decision 12).")
	_class_figure(classes, &"agent_max_slope", &"deg", "Steepest slope walked: above 0 and below 90 (Decision 12).")
	classes.keyed_by([&"name"] as Array[StringName])
	classes.check_row(_class_checks.check_row)
	table_file(NAV_CLASSES, 1, true, classes, NavClasses.class_from_row)
	check_across(_class_checks.check_list)


## Refuses the file when `skin` is not below `rest_margin`, or `ray_recast_offset` is not above
## `ray_start_skin` (Decision 2: a re-cast start inside the skin would be ignored again). With the
## starting values neither can happen; it guards a range widened later.
static func refuse_disordered_skins(values: Dictionary, out: CheckSink) -> void:
	if float(values["skin"]) >= float(values["rest_margin"]):
		out.refuse_file("knobs.skin", "below rest_margin (%s)" % values["rest_margin"], values["skin"])
	if float(values["ray_recast_offset"]) <= float(values["ray_start_skin"]):
		out.refuse_file("knobs.ray_recast_offset", "above ray_start_skin (%s)" % values["ray_start_skin"],
				values["ray_recast_offset"])


## Refuses the file when `creatures_active_ceiling` is under `creatures_awake_max` (ADR-0020
## Decision 7: harm or a cry wakes past the cap up to the ceiling, never to fewer than the cap).
static func refuse_ceiling_under_cap(values: Dictionary, out: CheckSink) -> void:
	if int(values["creatures_active_ceiling"]) < int(values["creatures_awake_max"]):
		out.refuse_file("knobs.creatures_active_ceiling",
				"at least creatures_awake_max (%s)" % values["creatures_awake_max"],
				values["creatures_active_ceiling"])


## Refuses the ground kinds file when no row is `wade`, or no `deep_water` row is `cannot_stand`
## (Decision 7: the list holds at least one `wade` kind and `deep_water` with `cannot_stand`).
static func refuse_kinds_without_wade_or_deep_water(view: DataView, out: CheckSink) -> void:
	var waded: bool = false
	var deep: Variant = null
	for row: Dictionary in view.rows_of_table(GROUND_KINDS):
		if row["wade"]:
			waded = true
		if StringName(row["id"]) == DEEP_WATER:
			deep = row["cannot_stand"]
	if not waded:
		out.refuse_file("%s.wade" % GROUND_KINDS, "at least one wade kind", "none")
	if deep == null:
		out.refuse_file("%s.%s" % [GROUND_KINDS, DEEP_WATER], "a deep_water row", "none")
	elif not deep:
		out.refuse_file("%s.%s.cannot_stand" % [GROUND_KINDS, DEEP_WATER], "true", deep)


func _number(knobs: RowSpec, key: StringName, lo: float, hi: float, meaning: String) -> void:
	knobs.number(key, lo, hi, &"m").means(meaning).owned_by(_OWNER)


func _class_figure(classes: RowSpec, key: StringName, unit: StringName, meaning: String) -> void:
	classes.number(key, -float(Schema.WHOLE_LIMIT), float(Schema.WHOLE_LIMIT), unit) \
			.means(meaning + " Any fault refuses the file.").owned_by(_OWNER)


func _whole(knobs: RowSpec, key: StringName, lo: int, hi: int, meaning: String, owner: StringName) -> void:
	knobs.whole(key, lo, hi).means(meaning).owned_by(owner)
