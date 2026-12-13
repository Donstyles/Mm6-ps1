## Movement's data (ADR-0007; ADR-0017 Decision 9; ADR-0010 Decision 14; ADR-0018 Decision 3;
## ADR-0015 Decision 8), four files under `assets/data/movement/`, all required:
## - `movement_view.json`: the view knobs, sealed `ViewKnobs`, with ADR-0017 D9's three
##   single-file checks (`view_near > 0`, `view_return_time > 0`, `view_far > view_near x 1000`);
## - `movement_tuning.json`: Movement's own knobs and the party's body, sealed `MovementKnobs`
##   holding `BodyKnobs`, with rule 9's check (`ground_probe_step x tan(max_slope) < step_height`);
## - `movement_stats.json`: the `party_walk_speed` row for Heroes and party's catalogue;
## - `movement_options.json`: `ViewOptions`' two option rows, extra rows into `settings_options`.
## Across files, ADR-0017 D9's two body checks, with `h` half the top of the `view_fov` row.
## A value outside its GDD safe range refuses its file and Boot stops (ADR-0007 Decision 5's
## default; no `on_bad`): these are shipped-data faults. A missing knob is refused, not defaulted.
##
## Example (a test; App lists it in `BootStages.shipped_schemas()`):
## [codeblock]
## var schemas: Array[Schema] = [MovementSchema.new(), SettingsSchema.new()]
## var report: ValidationReport = catalog.load_all("res://assets/data", schemas)
## var knobs: MovementKnobs = catalog.knobs(MovementSchema.TUNING_FILE_ID)
## [/codeblock]
class_name MovementSchema
extends Schema

## The view knobs file's id.
const VIEW_FILE_ID: StringName = &"movement_view"
## Movement's tuning file's id.
const TUNING_FILE_ID: StringName = &"movement_tuning"
## The stat rows file's id.
const STATS_FILE_ID: StringName = &"movement_stats"
## The option rows file's id.
const OPTIONS_FILE_ID: StringName = &"movement_options"
## The walking speed stat (GDD rule 5; H&P's catalogue).
const WALK_SPEED: StringName = &"party_walk_speed"

const _OWNER: StringName = &"party-movement-and-camera"
const _ADR_VIEW: StringName = &"ADR-0017"
const _ADR_BODY: StringName = &"ADR-0010"
const _OPTIONS_TABLE: StringName = &"settings_options"


## Declares the four files.
func _init() -> void:
	super(&"movement")
	knobs_file(VIEW_FILE_ID, 1, true, _view_knobs(), ViewKnobs.from_row)
	knobs_file(TUNING_FILE_ID, 1, true, _tuning_knobs(), MovementKnobs.from_row)
	table_file(STATS_FILE_ID, 1, true, _stat_rows(), MovementStatRow.from_row)
	extra_rows_file(OPTIONS_FILE_ID, 1, true, _OPTIONS_TABLE)
	check_across(refuse_view_cutting_the_body)


## ADR-0017 D9's single-file checks on the view knobs: `view_near > 0`, `view_return_time > 0`,
## `view_far > view_near x 1000`. The ranges already keep all three; this guards a range widened
## later, and names the failed check.
static func refuse_view_planes_and_return(values: Dictionary, out: CheckSink) -> void:
	var near: float = float(values["view_near"])
	if near <= 0.0:
		out.refuse_file("%s.view_near" % VIEW_FILE_ID, "view_near > 0", near)
	if float(values["view_return_time"]) <= 0.0:
		out.refuse_file("%s.view_return_time" % VIEW_FILE_ID, "view_return_time > 0", values["view_return_time"])
	if float(values["view_far"]) <= near * 1000.0:
		out.refuse_file("%s.view_far" % VIEW_FILE_ID, "view_far > view_near x 1000 (%s)" % (near * 1000.0), values["view_far"])


## GDD rule 9 (ruling R50): one piece along the steepest walkable slope must rise less than
## `step_height`, or a walkable slope could be taken for a drop. The ranges keep it (0.238 m at
## 0.2 m and 50 degrees, under 0.25 m); this guards a range widened later.
static func refuse_probe_past_step_height(values: Dictionary, out: CheckSink) -> void:
	var rise: float = float(values["ground_probe_step"]) * tan(deg_to_rad(float(values["max_slope"])))
	if rise >= float(values["step_height"]):
		out.refuse_file("%s.ground_probe_step" % TUNING_FILE_ID,
				"ground_probe_step x tan(max_slope) under step_height (%s)" % values["step_height"], rise)


## GDD Tuning Knobs: `party_walk_speed`'s base within `walk_speed_base` 3.5 to 6.5, lowest within
## `walk_speed_min` 0.8 to 2.5, highest within `walk_speed_max` 6 to 10. Other rows pass.
static func refuse_walk_speed_out_of_range(row: Dictionary, out: CheckSink) -> void:
	if StringName(row["name"]) != WALK_SPEED:
		return
	var limits: Array = [["base_value", 3.5, 6.5], ["lowest", 0.8, 2.5], ["highest", 6.0, 10.0]]
	for limit: Array in limits:
		var value: float = float(row[limit[0]])
		if value < limit[1] or value > limit[2]:
			out.refuse_row("%s.%s.%s" % [STATS_FILE_ID, WALK_SPEED, limit[0]],
					"%s to %s" % [limit[1], limit[2]], value)


## A stat row's base must lie between its lowest and highest.
static func refuse_base_outside_limits(row: Dictionary, out: CheckSink) -> void:
	var base_value: float = float(row["base_value"])
	if float(row["lowest"]) > float(row["highest"]) or base_value < float(row["lowest"]) \
			or base_value > float(row["highest"]):
		out.refuse_row("%s.%s" % [STATS_FILE_ID, row["name"]], "lowest <= base_value <= highest", base_value)


## ADR-0017 D9's two body checks across `movement_view` and `movement_tuning`, with
## `h = deg_to_rad(fov_top) / 2`, `fov_top` the `hi` of the `ViewOptions.FOV_ID` option row (so
## the range has one home): the near plane's top edge under the roof,
## `body_height - eye_height - bob_height >= view_near / cos(h)`, and its corners inside the body,
## `body_radius > view_near x sqrt(1 + (1 + view_aspect_max^2) x tan^2(h))`. Skipped when either
## file was refused (that already stops Boot); no `view_fov` row refuses.
static func refuse_view_cutting_the_body(view: DataView, out: CheckSink) -> void:
	var near: Variant = view.knob_value(VIEW_FILE_ID, &"view_near")
	var radius: Variant = view.knob_value(TUNING_FILE_ID, &"body_radius")
	var height: Variant = view.knob_value(TUNING_FILE_ID, &"body_height")
	var eye: Variant = view.knob_value(VIEW_FILE_ID, &"eye_height")
	var bob: Variant = view.knob_value(VIEW_FILE_ID, &"bob_height")
	var aspect: Variant = view.knob_value(VIEW_FILE_ID, &"view_aspect_max")
	for value: Variant in [near, radius, height, eye, bob, aspect]:
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			return
	var fov_top: Variant = null
	for row: Dictionary in view.rows_of_table(_OPTIONS_TABLE):
		if StringName(row["id"]) == ViewOptions.FOV_ID:
			fov_top = row["hi"]
	if fov_top == null:
		out.refuse_file("%s.%s" % [_OPTIONS_TABLE, ViewOptions.FOV_ID], "a view_fov row with hi", "none")
		return
	var half: float = deg_to_rad(float(fov_top)) / 2.0
	var headroom: float = float(height) - float(eye) - float(bob)
	var top_edge: float = float(near) / cos(half)
	if headroom < top_edge:
		out.refuse_file("%s.body_height" % TUNING_FILE_ID,
				"body_height - eye_height - bob_height at least view_near / cos(h) (%s)" % top_edge, headroom)
	var wide: float = float(aspect)
	var corner: float = float(near) * sqrt(1.0 + (1.0 + wide * wide) * pow(tan(half), 2.0))
	if float(radius) <= corner:
		out.refuse_file("%s.body_radius" % TUNING_FILE_ID,
				"body_radius above view_near x sqrt(1 + (1 + view_aspect_max^2) x tan^2(h)) (%s)" % corner, radius)


func _view_knobs() -> RowSpec:
	var k: RowSpec = RowSpec.new()
	_view(k, &"eye_height", 1.4, 1.65, &"m", "Eye height above the feet (GDD Tuning Knobs).", _OWNER)
	_view(k, &"pitch_limit_deg", 60.0, 89.0, &"deg", "Most the view tilts up or down (GDD `pitch_limit`).", _OWNER)
	_view(k, &"view_return_time", 0.1, 0.8, &"s", "Time the view takes to return to the eyes (GDD).", _OWNER)
	_view(k, &"step_smooth_time", 0.0, 0.2, &"s", "Time over which a step up or down is smoothed (GDD).", _OWNER)
	_view(k, &"bob_height", 0.0, 0.08, &"m", "Height of the walking bob (formula 7).", _OWNER)
	_view(k, &"step_length", 0.8, 2.5, &"m", "Length of one step of the bob (formula 7).", _OWNER)
	_view(k, &"land_dip_max", 0.0, 0.3, &"m", "Deepest landing dip (formula 8).", _OWNER)
	_view(k, &"land_dip_time", 0.1, 0.5, &"s", "Time of the landing dip (formula 8).", _OWNER)
	_view(k, &"dip_start_speed", 2.0, 10.0, &"m/s", "Falling speed at which a landing dips (formula 8).", _OWNER)
	_view(k, &"view_near", 0.05, 0.12, &"m", "The camera's near plane (ADR-0017 D9).", _ADR_VIEW)
	_view(k, &"view_far", 300.0, 4000.0, &"m", "The camera's far plane (ADR-0017 D9).", _ADR_VIEW)
	_view(k, &"view_aspect_max", 3.56, 5.0, &"", "Widest picture the corner check is promised for (ADR-0017 D9).", _ADR_VIEW)
	k.check_row(refuse_view_planes_and_return)
	return k


func _tuning_knobs() -> RowSpec:
	var k: RowSpec = RowSpec.new()
	# Looking (formulas 1 and 2).
	_view(k, &"turn_speed_yaw", 90.0, 360.0, &"deg/s", "The turn at a full stick push (formula 1).", _OWNER)
	_view(k, &"turn_speed_pitch", 60.0, 240.0, &"deg/s", "The tilt at a full stick push (formula 1).", _OWNER)
	_view(k, &"mouse_degrees", 0.02, 0.15, &"deg", "Degrees one unit of mouse travel turns (formula 2).", _OWNER)
	# Walking (formulas 3 and 4; rules 13, 14).
	_view(k, &"back_factor", 0.5, 1.0, &"", "Share of full speed straight back (formula 3).", _OWNER)
	_view(k, &"speed_floor", 0.1, 0.6, &"m/s", "Slowest a stick fully over moves the party (formula 3, R87).", _OWNER)
	_view(k, &"careful_factor", 0.2, 0.8, &"", "Speed share while walk_slowly is held (formula 3).", _OWNER)
	_view(k, &"accel_time", 0.02, 0.5, &"s", "Time from standing to full speed (formula 4).", _OWNER)
	_view(k, &"stop_time", 0.02, 0.5, &"s", "Time from full speed to standing (formula 4).", _OWNER)
	_view(k, &"wade_depth", 0.3, 0.8, &"m", "Deepest water still waded (rule 13).", _OWNER)
	_view(k, &"wade_factor", 0.3, 1.0, &"", "Speed share in shallow water (formula 3).", _OWNER)
	_view(k, &"shove_delay", 0.1, 0.6, &"s", "Time a creature is solid before it is pressed through (rule 14).", _OWNER)
	_view(k, &"shove_factor", 0.2, 0.6, &"", "Speed share while pressing through a creature (formula 3).", _OWNER)
	# Pushes, movers, returns (formula 6; rules 15 to 18).
	_view(k, &"push_speed_max", 2.0, 15.0, &"m/s", "Fastest push (formula 6).", _OWNER)
	_view(k, &"push_decay_time", 0.1, 1.0, &"s", "Time any push takes to fade (formula 6).", _OWNER)
	_view(k, &"platform_speed_max", 3.0, 10.0, &"m/s", "Fastest a mover may carry the party (rule 16).", _OWNER)
	_view(k, &"safe_ground_time", 0.3, 3.0, &"s", "Time on still ground before it is safe ground (rule 17).", _OWNER)
	_view(k, &"stuck_return_time", 0.5, 5.0, &"s", "Time unable to move before a return (rule 17).", _OWNER)
	_view(k, &"place_search", 1.0, 5.0, &"m", "Farthest free ground is searched for when placing (rule 18).", _OWNER)
	_view(k, &"return_fade", 0.0, 0.5, &"s", "Time the picture stays dim after a return (AC-19).", _OWNER)
	# The body (ADR-0010 Decision 3's BodyKnobs, under the GDD's names).
	_view(k, &"body_radius", 0.3, 0.5, &"m", "Radius of the party's cylinder (rule 1).", _OWNER)
	_view(k, &"body_height", 1.8, 2.0, &"m", "Height of the party's cylinder (rule 1).", _OWNER)
	_view(k, &"step_height", 0.25, 0.5, &"m", "Highest riser stepped without a fall (rule 9).", _OWNER)
	_view(k, &"max_slope", 30.0, 50.0, &"deg", "Steepest walkable slope (rule 9).", _OWNER)
	_view(k, &"ground_probe_step", 0.05, 0.2, &"m", "Length of one piece of the ground test (rule 9).", _OWNER)
	_view(k, &"slide_speed", 2.0, 8.0, &"m/s", "Speed down a steep slope and off a lip (rules 10, 21).", _OWNER)
	_view(k, &"air_control", 0.0, 1.0, &"", "Share of the walking rate left in the air (formula 4).", _OWNER)
	_view(k, &"fall_accel", 10.0, 40.0, &"m/s2", "Fall acceleration (formula 5).", _OWNER)
	_view(k, &"fall_speed_max", 15.0, 60.0, &"m/s", "Fastest fall (formula 5).", _OWNER)
	k.flag(&"steer_in_air").means("True: the party steers in the air at air_control (ADR-0010 Decision 4).").owned_by(_ADR_BODY)
	# 20 only: TR-movement-018's query bound (419 a step) is worked from 20 pieces; another
	# count is a revision of ADR-0010, not a tuning step.
	k.whole(&"pieces_max", 20, 20).means("Most pieces one party step is cut into (ADR-0010 Decision 3).").owned_by(_ADR_BODY)
	k.check_row(refuse_probe_past_step_height)
	return k


func _stat_rows() -> RowSpec:
	var rows: RowSpec = RowSpec.new()
	rows.ident(&"name").means("The stat's name (H&P rule 12).").owned_by(_OWNER)
	rows.word(&"bearer", [&"hero", &"party", &"creature"] as Array[StringName]).means("The kind of bearer (H&P rule 12).").owned_by(_OWNER)
	rows.word(&"base", [&"natural", &"constant", &"per_edge", &"calling", &"creature"] as Array[StringName]) \
			.means("How the base is found (ADR-0018 Decision 3).").owned_by(_OWNER)
	rows.number(&"base_value", 0.0, 1000.0).means("The base when base is constant.").owned_by(_OWNER)
	rows.number(&"lowest", 0.0, 1000.0).means("The lowest final value.").owned_by(_OWNER)
	rows.number(&"highest", 0.0, 1000.0).means("The highest final value.").owned_by(_OWNER)
	rows.word(&"step", [&"whole", &"hundredths"] as Array[StringName]).means("Whole numbers or hundredths (H&P rule 12).").owned_by(_OWNER)
	rows.whole(&"tier", 0, 3).means("The stat's tier (H&P rule 12).").owned_by(_OWNER)
	rows.ident(&"owner").means("The owning module.").owned_by(_OWNER)
	rows.keyed_by([&"name", &"bearer"] as Array[StringName])
	rows.check_row(refuse_base_outside_limits)
	rows.check_row(refuse_walk_speed_out_of_range)
	return rows


func _view(k: RowSpec, key: StringName, lo: float, hi: float, unit: StringName, meaning: String, owner: StringName) -> void:
	k.number(key, lo, hi, unit).means(meaning).owned_by(owner)
