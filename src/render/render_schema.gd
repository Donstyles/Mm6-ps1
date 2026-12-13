## Period rendering's data (ADR-0002 Key Interfaces, Data, and its amendment of 2026-12-13;
## ADR-0007 "ADR-0002's render data"): `render_knobs.json`, a required knobs file, read once at
## Boot stage 2 into the sealed `RenderKnobs`. The lines ADR-0007 prints are used as written: the
## ranges it gives are held (`Bad.CLAMP`), and a missing or wrong `msaa`, `shadow_look`,
## `shadow_looks`, `shade_patch` or `shadow_skirt` refuses the file, so Boot stops naming it.
## Ranges the records do not give are ADR-0002's proposals, each commented with its source. Two
## cross checks, run after every knob is held: `haze_fade_edge` against
## `HazeFormulas.fade_edge_bound(haze_blend, haze_blend_side)`, and the slot shares' sum against
## `instance_uniform_max`; either fault stops Boot, as every other `check_across` in the project
## does with `refuse_file`.
##
## Example (a test; App lists it in `BootStages.shipped_schemas()`):
## [codeblock]
## var schemas: Array[Schema] = [RenderSchema.new()]
## var report: ValidationReport = catalog.load_all("res://assets/data", schemas)
## [/codeblock]
class_name RenderSchema
extends Schema

## The engine's directional soft-shadow qualities, by `RenderingServer.ShadowQuality`'s names; a
## look's `filter` is one of them (ADR-0002 Key Interfaces: "soft high", "soft low").
const SHADOW_FILTERS: Array[StringName] = [&"hard", &"soft_very_low", &"soft_low", &"soft_medium",
		&"soft_high", &"soft_ultra"]
## The looks ADR-0002 lists (Decision 11).
const SHADOW_LOOK_NAMES: Array[StringName] = [&"c", &"d", &"e"]
## The knobs file's id.
const FILE_ID: StringName = &"render_knobs"

const _OWNER: StringName = &"ADR-0002"


## Declares `assets/data/render/render_knobs.json`.
func _init() -> void:
	super(&"render")
	var k: RowSpec = RowSpec.new()
	# ADR-0007's lines.
	k.whole(&"world_lines", 360, 1080, &"lines").on_bad(Bad.CLAMP) \
			.means("Height of the world picture (Decision 8); the range is for a look test, never a performance step.").owned_by(_OWNER)
	k.one_of(&"msaa", [1, 2, 4]) \
			.means("Multisampling of the world picture (Decision 8).").owned_by(_OWNER)
	k.word(&"shadow_look", SHADOW_LOOK_NAMES) \
			.means("The movers' shadow look (Decision 11); names an entry of shadow_looks.").owned_by(_OWNER)
	var look: RowSpec = RowSpec.new()
	look.one_of(&"map_size", [1024, 2048, 4096]) \
			.means("The directional shadow map's size in texels (Decision 11).").owned_by(_OWNER)
	look.word(&"filter", SHADOW_FILTERS) \
			.means("The soft filter's quality (Decision 11).").owned_by(_OWNER)
	var looks: RowSpec = RowSpec.new()
	for look_name: StringName in SHADOW_LOOK_NAMES:
		looks.object(look_name, look, ShadowLook.from_row).means("Shadow look %s." % look_name).owned_by(_OWNER)
	k.object(&"shadow_looks", looks, ShadowLooks.from_row) \
			.means("Each shadow look's map size and filter, beside shadow_look.").owned_by(_OWNER)
	k.flag(&"shade_patch") \
			.means("The shade patch on or off; off sets patch_on 0 (Decision 7).").owned_by(_OWNER)
	k.flag(&"shadow_skirt") \
			.means("The skirt on or off for every kind; off sets skirt_on 0 (Decision 7).").owned_by(_OWNER)
	# ADR-0002's proposed range, 0.1 to 1.0 m (Key Interfaces, Data).
	k.number(&"patch_reach_h", 0.1, 1.0, &"m").on_bad(Bad.CLAMP) \
			.means("How far above or below the feet the patch reaches (Decision 7).").owned_by(_OWNER)
	k.number(&"haze_blend", 1.0, 8.0, &"m").on_bad(Bad.CLAMP) \
			.means("Depth of the haze colour's fade behind an opening (Decision 7).").owned_by(_OWNER)
	k.number(&"haze_blend_side", 0.5, 8.0, &"m").hi_from_knob(FILE_ID, &"haze_blend").on_bad(Bad.CLAMP) \
			.means("Sideways and upward reach of that fade, at most haze_blend (Decision 7).").owned_by(_OWNER)
	# ADR-0002's proposed range, 0.25 to 0.6 m (Key Interfaces, Data; Decision 4's reasons).
	k.number(&"light_stand_off", 0.25, 0.6, &"m").on_bad(Bad.CLAMP) \
			.means("How far a look's light stands toward the eye from its carrier's middle (Decision 4).").owned_by(_OWNER)
	# ADR-0002's proposed range, 0.1 to 0.7 m; the bound itself is the cross check below.
	k.number(&"haze_fade_edge", 0.1, 0.7, &"m").on_bad(Bad.CLAMP) \
			.means("Longest edge the bake leaves beside an opening within its fade (Decision 7); at most HazeFormulas.fade_edge_bound.").owned_by(_OWNER)
	# 255: the container driver's per-scene cap (ADR-0002, joined spike M5 (5)).
	k.whole(&"instance_uniform_max", 0, 255).on_bad(Bad.CLAMP) \
			.means("Instances carrying instance uniforms at once; past it, a duplicated material (Decision 7).").owned_by(_OWNER)
	k.number(&"room_light_reach_max", 0.0, Schema.WHOLE_LIMIT, &"m").nullable().on_bad(Bad.CLAMP) \
			.means("The distance the bake colours rooms with (Decision 12); null until 11 Spells and schools sets it.").owned_by(_OWNER)
	# ADR-0002's proposed range: each 0 and up; the sum is the cross check below.
	var shares: RowSpec = RowSpec.new()
	for taker: StringName in [&"figures", &"parts", &"cards"]:
		shares.whole(taker, 0, Schema.WHOLE_LIMIT).on_bad(Bad.CLAMP).means("%s' share of InstanceSlots." % taker).owned_by(&"ADR-0013")
	k.object(&"instance_slot_shares", shares, InstanceSlotShares.from_row) \
			.means("Each taker's share of InstanceSlots (ADR-0013 Decision 5).").owned_by(&"ADR-0013")
	# ADR-0002's proposed range: 0 and up.
	k.number(&"room_overlap_warn", 0.0, Schema.WHOLE_LIMIT, &"m3").on_bad(Bad.CLAMP) \
			.means("Overlap of two rooms' boxes above which the bake warns (Decision 12).").owned_by(_OWNER)
	# Lead ruling 7 (2026-12-13) adds the knob at 8; no record gives a range. 1 to 64 is this
	# story's proposal (Lead ruling needed): at least one material a slice.
	k.whole(&"warm_up_batch", 1, 64).on_bad(Bad.CLAMP) \
			.means("Materials the warm-up draws a slice behind Loading (story 025).").owned_by(_OWNER)
	knobs_file(FILE_ID, 1, true, k, RenderKnobs.from_row)
	check_across(check_haze_edge)
	check_across(check_slot_shares)


## ADR-0007's `_check_haze_edge`: `haze_fade_edge` above `HazeFormulas.fade_edge_bound` of the held
## `haze_blend` and `haze_blend_side` stops Boot (the bake would miss the fade by more than 2 in
## 255). Runs after every knob is held (ADR-0007 Decision 6 step 5).
static func check_haze_edge(view: DataView, out: CheckSink) -> void:
	var blend: Variant = view.knob_value(FILE_ID, &"haze_blend")
	var side: Variant = view.knob_value(FILE_ID, &"haze_blend_side")
	var edge: Variant = view.knob_value(FILE_ID, &"haze_fade_edge")
	if blend == null or side == null or edge == null:
		return
	var bound: float = HazeFormulas.fade_edge_bound(float(blend), float(side))
	if float(edge) > bound:
		out.refuse_file("%s.haze_fade_edge" % FILE_ID,
				"at most HazeFormulas.fade_edge_bound(%s, %s) = %.4f" % [blend, side, bound], edge)


## The slot shares' sum above `instance_uniform_max` stops Boot (ADR-0002 Key Interfaces, Data:
## "their sum at most `instance_uniform_max`").
static func check_slot_shares(view: DataView, out: CheckSink) -> void:
	var shares: Variant = view.knob_value(FILE_ID, &"instance_slot_shares")
	var most: Variant = view.knob_value(FILE_ID, &"instance_uniform_max")
	if typeof(shares) != TYPE_DICTIONARY or most == null:
		return
	var total: int = int(shares["figures"]) + int(shares["parts"]) + int(shares["cards"])
	if total > int(most):
		out.refuse_file("%s.instance_slot_shares" % FILE_ID, "a sum at most instance_uniform_max (%d)" % int(most), total)
