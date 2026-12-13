## The render knobs (`assets/data/render/render_knobs.json`; ADR-0002 Key Interfaces, Data, with
## its amendment of 2026-12-13; ADR-0007 "ADR-0002's render data"), read once at Boot stage 2 by
## the data catalogue against `RenderSchema` and sealed (ADR-0007 Decision 7), so a change of look
## (`shadow_look`) takes effect at the next start. Every figure the render bridge and the shaders
## tune is read here, never from a literal. `shadow_keep` is never a knob: it comes from a place's
## manifest (ADR-0002 Guidelines).
##
## Example (App, after stage 2):
## [codeblock]
## var knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs
## if knobs.shade_patch:
##     pass
## [/codeblock]
class_name RenderKnobs
extends RefCounted

## Height of the world picture in lines, 540 (Decision 8; the art bible's look).
var world_lines: int:
	set(value):
		if _write_ok(&"world_lines"):
			world_lines = value
## Multisampling of the world picture: 1, 2 or 4 (Decision 8).
var msaa: int:
	set(value):
		if _write_ok(&"msaa"):
			msaa = value
## The movers' shadow look in use: `c`, `d` or `e` (Decision 11).
var shadow_look: StringName:
	set(value):
		if _write_ok(&"shadow_look"):
			shadow_look = value
## Each look's map size and filter.
var shadow_looks: ShadowLooks:
	set(value):
		if _write_ok(&"shadow_looks"):
			shadow_looks = value
## The shade patch on or off (Decision 7).
var shade_patch: bool:
	set(value):
		if _write_ok(&"shade_patch"):
			shade_patch = value
## The skirt on or off for every kind (Decision 7; ADR-0014 Decision 8).
var shadow_skirt: bool:
	set(value):
		if _write_ok(&"shadow_skirt"):
			shadow_skirt = value
## How far above or below the feet the patch reaches, 0.5 m (Decision 7).
var patch_reach_h: float:
	set(value):
		if _write_ok(&"patch_reach_h"):
			patch_reach_h = value
## Depth of the haze colour's fade behind an opening, 4 m (Decision 7).
var haze_blend: float:
	set(value):
		if _write_ok(&"haze_blend"):
			haze_blend = value
## Sideways and upward reach of that fade, 1.0 m, at most `haze_blend` (Decision 7).
var haze_blend_side: float:
	set(value):
		if _write_ok(&"haze_blend_side"):
			haze_blend_side = value
## How far a look's light stands toward the eye from its carrier's middle, 0.45 m (Decision 4).
var light_stand_off: float:
	set(value):
		if _write_ok(&"light_stand_off"):
			light_stand_off = value
## Longest edge the bake leaves beside or above an opening within its fade, 0.25 m (Decision 7 and
## the amendment of 2026-12-13); never above `HazeFormulas.fade_edge_bound`.
var haze_fade_edge: float:
	set(value):
		if _write_ok(&"haze_fade_edge"):
			haze_fade_edge = value
## Instances carrying instance uniforms at once, 200 (Decision 7; ADR-0013 S5).
var instance_uniform_max: int:
	set(value):
		if _write_ok(&"instance_uniform_max"):
			instance_uniform_max = value
## The distance the bake colours rooms with (Decision 12), in metres; read only when
## `room_light_reach_max_set`. 12 m in the shipped file (ADR-0002 amendment 2026-12-14, second;
## EPIC decision 12) until 11 Spells and schools sets the party light's reach. The test factory's
## start value stays null, and reading it unset writes an error (ADR-0007 case f).
var room_light_reach_max: float:
	get:
		if not room_light_reach_max_set:
			push_error("RenderKnobs: room_light_reach_max read while unset")
		return room_light_reach_max
	set(value):
		if _write_ok(&"room_light_reach_max"):
			room_light_reach_max = value
## False while `room_light_reach_max` is null.
var room_light_reach_max_set: bool:
	set(value):
		if _write_ok(&"room_light_reach_max_set"):
			room_light_reach_max_set = value
## Each taker's share of `InstanceSlots` (ADR-0013 Decision 5).
var instance_slot_shares: InstanceSlotShares:
	set(value):
		if _write_ok(&"instance_slot_shares"):
			instance_slot_shares = value
## Overlap of two rooms' boxes above which the bake warns, 0.5 cubic metres (Decision 12).
var room_overlap_warn: float:
	set(value):
		if _write_ok(&"room_overlap_warn"):
			room_overlap_warn = value
## Materials the warm-up draws a slice, 8 (period-rendering lead ruling 7; story 025).
var warm_up_batch: int:
	set(value):
		if _write_ok(&"warm_up_batch"):
			warm_up_batch = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("RenderKnobs: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from the checked knobs (nested looks and shares already records).
static func from_row(row: Dictionary) -> RenderKnobs:
	var record: RenderKnobs = RenderKnobs.new()
	record.world_lines = row["world_lines"]
	record.msaa = row["msaa"]
	record.shadow_look = row["shadow_look"]
	record.shadow_looks = row["shadow_looks"]
	record.shade_patch = row["shade_patch"]
	record.shadow_skirt = row["shadow_skirt"]
	record.patch_reach_h = row["patch_reach_h"]
	record.haze_blend = row["haze_blend"]
	record.haze_blend_side = row["haze_blend_side"]
	record.light_stand_off = row["light_stand_off"]
	record.haze_fade_edge = row["haze_fade_edge"]
	record.instance_uniform_max = row["instance_uniform_max"]
	record.room_light_reach_max_set = row["room_light_reach_max_set"]
	record.room_light_reach_max = row["room_light_reach_max"]
	record.instance_slot_shares = row["instance_slot_shares"]
	record.room_overlap_warn = row["room_overlap_warn"]
	record.warm_up_batch = row["warm_up_batch"]
	record._sealed = true
	return record


## The look `shadow_look` names. Never null for a record the catalogue built: the schema refuses a
## `shadow_look` that names no look.
func shadow_look_now() -> ShadowLook:
	return shadow_looks.look(shadow_look)


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("RenderKnobs is read-only: %s" % field)
	return not _sealed
