## World queries' data (ADR-0010 Decision 14; ADR-0007): `world_collision_knobs.json`, every knob
## of ADR-0010's Key Interfaces `CollisionKnobs` with ADR-0013 Decision 8's three counts. A value
## outside its range is a shipped-data fault, so the file is refused and Boot stops (ADR-0007
## Decision 5's default; no `on_bad`). Ranges the records do not give are the narrowest that
## hold the starting value and the records' stated limits; each says its source.
class_name CollisionSchema
extends Schema

const _OWNER: StringName = &"ADR-0010"
const _COUNTS: StringName = &"ADR-0013"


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
	knobs.check_row(refuse_disordered_skins)
	knobs_file(&"world_collision_knobs", 1, true, knobs, CollisionKnobs.from_row)


## Refuses the file when `skin` is not below `rest_margin`, or `ray_recast_offset` is not above
## `ray_start_skin` (Decision 2: a re-cast start inside the skin would be ignored again). With the
## starting values neither can happen; it guards a range widened later.
static func refuse_disordered_skins(values: Dictionary, out: CheckSink) -> void:
	if float(values["skin"]) >= float(values["rest_margin"]):
		out.refuse_file("knobs.skin", "below rest_margin (%s)" % values["rest_margin"], values["skin"])
	if float(values["ray_recast_offset"]) <= float(values["ray_start_skin"]):
		out.refuse_file("knobs.ray_recast_offset", "above ray_start_skin (%s)" % values["ray_start_skin"],
				values["ray_recast_offset"])


func _number(knobs: RowSpec, key: StringName, lo: float, hi: float, meaning: String) -> void:
	knobs.number(key, lo, hi, &"m").means(meaning).owned_by(_OWNER)


func _whole(knobs: RowSpec, key: StringName, lo: int, hi: int, meaning: String, owner: StringName) -> void:
	knobs.whole(key, lo, hi).means(meaning).owned_by(owner)
