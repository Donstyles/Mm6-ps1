## The figures of the kit's firs, pines and bare trees and of their far forms (place pipeline story
## 033 lead ruling 1), read from the `fir`, `pine` and `bare` objects of
## `tools/place/data/place_kit_tree_knobs.json` by `read_file`, beside the sizes and shared figures
## `PlaceKitTreeKnobs` reads from the same file. A bake tool's data, never read at Boot.
##
## Each kind's object is one `Row`: its texture paths (`PATHS`) and its numbers (`NUMBERS`), every
## field required and no other read. A path is a non-empty string; a number is above 0. The rules
## that keep a tree inside the story's criteria: a cover (the share of a card tile that is opaque,
## which the silhouette measure counts a card by) and every share are at most 1; `far_cards` is 1 or
## 2; the fir's `tiers_min` to `tiers_max` are whole and rising; the pine's `bare_share` is at least
## two thirds and under its `crown_from`, which is under `crown_top`; the bare tree's `depth_min` is
## 2 or more, at most `depth_max`, and a child is thinner than its parent (`radius_share` and
## `tip_share` under 1). A bad file adds one line a fault, naming the field.
##
## Example: `var wood := PlaceKitWoodKnobs.read_file(PlaceKitTreeKnobs.FILE, problems)`.
class_name PlaceKitWoodKnobs
extends RefCounted

## The kinds, each an object of the file.
const FIR: StringName = &"fir"
const PINE: StringName = &"pine"
const BARE: StringName = &"bare"
const KINDS: Array[StringName] = [FIR, PINE, BARE]
## The least share of a pine's height that is bare trunk (story 033 criterion 1).
const BARE_SHARE_LEAST: float = 2.0 / 3.0
## Each kind's texture fields and number fields.
const PATHS: Dictionary[StringName, Array] = {
	FIR: ["trunk_tile", "tile", "far_tile"],
	PINE: ["trunk_tile", "tile", "far_tile"],
	BARE: ["trunk_tile", "far_tile"],
}
const NUMBERS: Dictionary[StringName, Array] = {
	FIR: ["tile_cover", "far_cover", "radius_per_height", "taper_tip", "cards_per_tier", "tiers_min", "tiers_max",
			"skirt_start", "tier_overlap", "tip_share", "tier_turn", "turn_jitter", "far_width", "far_height", "far_cards"],
	PINE: ["tile_cover", "far_cover", "radius_per_height", "taper_tip", "bare_share", "crown_from", "crown_top",
			"branches_small", "branches_medium", "branches_large", "branch_sides", "rise_min", "rise_max", "reach_vary",
			"branch_radius_share", "branch_tip_share", "branch_arch", "clump_width", "clump_aspect", "clump_drop",
			"tuft_at", "far_width_small", "far_width_medium", "far_width_large", "far_height", "far_cards"],
	BARE: ["far_cover", "radius_per_height", "taper_tip", "depth_min", "depth_max", "boughs", "forks", "crown_start",
			"crown_top", "rise_min", "rise_max", "fork_min", "fork_max", "fork_from", "lift", "length_share",
			"length_vary", "bough_length_share", "twig_radius_min", "twig_radius_step", "bough_radius_share", "radius_share", "tip_share", "branch_sides", "bowed_levels", "bow",
			"thorns_max", "thorn_length", "thorn_radius", "far_width", "far_height", "far_cards"],
}
## The numbers that are shares, at most 1.
const SHARES: Array[String] = ["tile_cover", "far_cover", "taper_tip", "skirt_start", "tip_share", "bare_share",
		"crown_from", "crown_top", "crown_start", "reach_vary", "branch_tip_share", "tuft_at", "fork_from",
		"length_vary", "far_height"]
## The numbers that are whole.
const WHOLE: Array[String] = ["cards_per_tier", "tiers_min", "tiers_max", "branches_small", "branches_medium",
		"branches_large", "branch_sides", "depth_min", "depth_max", "boughs", "forks", "bowed_levels", "thorns_max",
		"far_cards"]


## One kind's figures.
class Row:
	extends RefCounted
	## Its texture paths and its numbers, by field.
	var paths: Dictionary[StringName, String] = {}
	var numbers: Dictionary[StringName, float] = {}

	## Returns the number `field`.
	func n(field: StringName) -> float:
		return numbers[field]

	## Returns the whole number `field`.
	func whole(field: StringName) -> int:
		return int(numbers[field])

	## Returns the texture path `field`.
	func path(field: StringName) -> String:
		return paths[field]


## The kinds' rows by name.
var rows: Dictionary[StringName, Row] = {}


## Builds knobs from the file's top object, appending one line to `problems` for each missing,
## mistyped, out-of-range or unknown field and each rule above that fails. Returns null when any
## line was added.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceKitWoodKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitWoodKnobs = new()
	for kind: StringName in KINDS:
		var head: String = "place_kit_tree_knobs: %s" % kind
		var source: Variant = top.get(String(kind))
		if typeof(source) != TYPE_DICTIONARY:
			problems.append("place_kit_tree_knobs: no '%s' object" % kind)
			continue
		var row: Row = Row.new()
		for field: String in PATHS[kind]:
			var value: Variant = (source as Dictionary).get(field)
			if typeof(value) != TYPE_STRING or str(value).is_empty():
				problems.append("%s '%s' is missing or not a path" % [head, field])
			else:
				row.paths[StringName(field)] = str(value)
		for field: String in NUMBERS[kind]:
			var value: Variant = (source as Dictionary).get(field)
			if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
				problems.append("%s '%s' is missing or not a number" % [head, field])
			elif float(value) <= 0.0:
				problems.append("%s '%s' is %s, out of range" % [head, field, value])
			elif SHARES.has(field) and float(value) > 1.0:
				problems.append("%s '%s' is %s; a share, at most 1" % [head, field, value])
			elif WHOLE.has(field) and float(value) != floorf(float(value)):
				problems.append("%s '%s' is %s; a whole number" % [head, field, value])
			else:
				row.numbers[StringName(field)] = float(value)
		for key: Variant in source:
			if not PATHS[kind].has(str(key)) and not NUMBERS[kind].has(str(key)):
				problems.append("%s '%s' is not a knob" % [head, key])
		knobs.rows[kind] = row
	if problems.size() != before:
		return null
	knobs._rules(problems)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitWoodKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_tree_knobs: no file at %s" % path)
		return null
	var top: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("place_kit_tree_knobs: %s is not an object" % path)
		return null
	return from_dict(top, problems)


# The rules between fields, a line each to `problems`.
func _rules(problems: PackedStringArray) -> void:
	var head: String = "place_kit_tree_knobs:"
	for kind: StringName in KINDS:
		if rows[kind].n(&"far_cards") > 2.0:
			problems.append("%s %s 'far_cards' is %s; 1 or 2" % [head, kind, rows[kind].n(&"far_cards")])
	var fir: Row = rows[FIR]
	if fir.n(&"tiers_min") > fir.n(&"tiers_max"):
		problems.append("%s fir 'tiers_min' is over 'tiers_max'" % head)
	var pine: Row = rows[PINE]
	if pine.n(&"bare_share") < BARE_SHARE_LEAST:
		problems.append("%s pine 'bare_share' is %s; at least two thirds" % [head, pine.n(&"bare_share")])
	if pine.n(&"crown_from") <= pine.n(&"bare_share") or pine.n(&"crown_from") >= pine.n(&"crown_top"):
		problems.append("%s pine 'crown_from' is %s; over 'bare_share' and under 'crown_top'" % [head, pine.n(&"crown_from")])
	if pine.n(&"rise_min") > pine.n(&"rise_max") or pine.n(&"rise_max") >= 90.0 or pine.n(&"branch_sides") < 3.0:
		problems.append("%s pine 'rise_min' to 'rise_max' rises under 90 degrees and 'branch_sides' is 3 or more" % head)
	var bare: Row = rows[BARE]
	if bare.n(&"depth_min") < 2.0 or bare.n(&"depth_min") > bare.n(&"depth_max"):
		problems.append("%s bare 'depth_min' to 'depth_max' is %s to %s; rising from 2" % [head, bare.n(&"depth_min"), bare.n(&"depth_max")])
	if bare.n(&"radius_share") >= 1.0 or bare.n(&"tip_share") >= 1.0 or bare.n(&"bough_radius_share") >= 1.0:
		problems.append("%s bare 'radius_share', 'tip_share' and 'bough_radius_share' are under 1: a child is thinner than its parent" % head)
	if bare.n(&"crown_start") >= bare.n(&"crown_top") or bare.n(&"rise_min") > bare.n(&"rise_max") \
			or bare.n(&"fork_min") > bare.n(&"fork_max") or bare.n(&"branch_sides") < 3.0:
		problems.append("%s bare 'crown_start' is under 'crown_top', 'rise_min' and 'fork_min' at most their max and 'branch_sides' 3 or more" % head)
