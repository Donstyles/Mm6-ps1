## The bake's trigger checks (place pipeline story 051 lead rulings 2 to 4): every trigger placement
## a kit plate, lever or counterweight declared (`PlaceBuilder.trigger`), against the baked parts.
## Who moves what at run time is story 054's.
##
## - `drives`: each trigger is a baked part of its own kind, its mode is one its kind takes (plate
##   `hold`; lever `toggle` or `latch`; counterweight `follow`), and each entry of its `drives`
##   (`{"part": <part id>, "pose": <pose name>}`) names a baked part that has that pose. A fault is
##   a line naming the trigger, the part and the pose.
## - `pairs`: a counterweight's `partner` is a baked part, and each of its `pairs` (its own pose to
##   its partner's) names poses both have; the two parts' heights at each pair (the part frame's
##   origin, `rest_transform` times the pose, in the place's y) sum to the same within `tolerance`.
## - `use_spots`: a lever's `use_spot` holds Movement's body (a cylinder `radius` by `height`, lifted
##   `lift` off the spot) clear of the cells' collision in `space`, with ground under the spot within
##   `ground_reach`.
##
## Example: `var check := PlaceTriggerCheck.new(); check.drives(builder.triggers(), part_bake.parts)`.
class_name PlaceTriggerCheck
extends RefCounted

## The trigger kinds and the modes each takes.
const MODES: Dictionary = {
	&"plate": ["hold"],
	&"lever": ["toggle", "latch"],
	&"counterweight": ["follow"],
}
## The prefix of every line.
const PREFIX: String = "triggers"

## Each fault, one line.
var errors: PackedStringArray = PackedStringArray()
## The widest spread of a counterweight's pair sums, metres (0 with none).
var widest_pair: float = 0.0
## How many `use_spot`s were fitted, and how many held the body.
var spots: int = 0
var spots_clear: int = 0


## Checks each trigger of `triggers` against the baked `parts`: its own part and kind, its mode, and
## each entry of its `drives`.
func drives(triggers: Array[PlacementInfo], parts: Array[PlacePart]) -> void:
	for info: PlacementInfo in triggers:
		var label: String = "%s: %s '%s'" % [PREFIX, info.kind, info.id]
		if not MODES.has(info.kind):
			errors.append("%s is no trigger kind (%s)" % [label, ", ".join(PackedStringArray(MODES.keys()))])
			continue
		var own: PlacePart = _part(parts, StringName(info.id))
		if own == null or own.kind != info.kind:
			errors.append("%s has no part of its id and kind" % label)
		var mode: String = str(info.data.get("mode", ""))
		if not (MODES[info.kind] as Array).has(mode):
			errors.append("%s: its mode '%s' is not %s" % [label, mode, " or ".join(PackedStringArray(MODES[info.kind]))])
		var list: Variant = info.data.get("drives")
		if not list is Array:
			errors.append("%s: its drives is not a list" % label)
			continue
		for entry: Variant in list:
			if not entry is Dictionary or typeof((entry as Dictionary).get("part")) != TYPE_STRING \
					or typeof((entry as Dictionary).get("pose")) != TYPE_STRING:
				errors.append("%s drives %s, not {\"part\": <part id>, \"pose\": <pose name>}" % [label, entry])
				continue
			var part_id: String = (entry as Dictionary)["part"]
			var pose: String = (entry as Dictionary)["pose"]
			var driven: PlacePart = _part(parts, StringName(part_id))
			if driven == null:
				errors.append("%s drives part '%s' to pose '%s': no part has that id" % [label, part_id, pose])
			elif not driven.pose_names().has(StringName(pose)):
				errors.append("%s drives part '%s' to pose '%s', which it does not have (its poses: %s)"
						% [label, part_id, pose, ", ".join(PackedStringArray(driven.pose_names()))])


## Checks each counterweight of `triggers` against its partner among `parts`: every pair's poses
## exist and the pairs' height sums spread no more than `tolerance`.
func pairs(triggers: Array[PlacementInfo], parts: Array[PlacePart], tolerance: float) -> void:
	for info: PlacementInfo in triggers:
		if info.kind != &"counterweight":
			continue
		var label: String = "%s: counterweight '%s'" % [PREFIX, info.id]
		var own: PlacePart = _part(parts, StringName(info.id))
		var partner_id: String = str(info.data.get("partner", ""))
		var partner: PlacePart = _part(parts, StringName(partner_id))
		var paired: Variant = info.data.get("pairs")
		if own == null or partner == null or not paired is Dictionary or (paired as Dictionary).size() < 2:
			errors.append("%s: its partner '%s' is no part, or it pairs fewer than two poses (%s)"
					% [label, partner_id, paired])
			continue
		var sums: PackedFloat64Array = PackedFloat64Array()
		var names: PackedStringArray = PackedStringArray()
		var whole: bool = true
		for key: Variant in paired:
			var mine: StringName = StringName(str(key))
			var theirs: StringName = StringName(str((paired as Dictionary)[key]))
			if not own.poses.has(mine) or not partner.poses.has(theirs):
				errors.append("%s pairs its pose '%s' with partner '%s's pose '%s', which one does not have"
						% [label, mine, partner_id, theirs])
				whole = false
				continue
			sums.append(_height(own, mine) + _height(partner, theirs))
			names.append("%s + %s = %.4f m" % [mine, theirs, sums[sums.size() - 1]])
		if not whole or sums.is_empty():
			continue
		var spread: float = _max(sums) - _min(sums)
		widest_pair = maxf(widest_pair, spread)
		if spread > tolerance:
			errors.append("%s and its partner '%s': paired heights sum %s, %.4f m apart, over %s m"
					% [label, partner_id, "; ".join(names), spread, tolerance])


## Fits Movement's body at each lever's `use_spot` of `triggers` in `space` against the bodies on
## `mask`: a cylinder `radius` by `height`, its foot `lift` over the spot, must meet nothing, and a
## ray down from the spot must find ground within `ground_reach`.
func use_spots(triggers: Array[PlacementInfo], space: RID, mask: int, radius: float, height: float, lift: float,
		ground_reach: float) -> void:
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	var shape: RID = PhysicsServer3D.cylinder_shape_create()
	PhysicsServer3D.shape_set_data(shape, {"radius": radius, "height": height})
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape_rid = shape
	query.collision_mask = mask
	for info: PlacementInfo in triggers:
		if info.kind != &"lever":
			continue
		var label: String = "%s: lever '%s'" % [PREFIX, info.id]
		var spot: Variant = info.data.get("use_spot")
		if typeof(spot) != TYPE_VECTOR3:
			errors.append("%s has no use_spot" % label)
			continue
		spots += 1
		var at: Vector3 = spot
		query.transform = Transform3D(Basis.IDENTITY, at + Vector3(0.0, lift + height * 0.5, 0.0))
		var hits: Array[Dictionary] = state.intersect_shape(query, 1)
		var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(at + Vector3(0.0, lift, 0.0),
				at - Vector3(0.0, ground_reach, 0.0), mask)
		var ground: Dictionary = state.intersect_ray(ray)
		if not hits.is_empty():
			errors.append("%s: Movement's body (%s m by %s m) at its use_spot %s meets the cells' collision"
					% [label, radius, height, at])
		elif ground.is_empty():
			errors.append("%s: its use_spot %s has no ground within %s m under it" % [label, at, ground_reach])
		else:
			spots_clear += 1
	PhysicsServer3D.free_rid(shape)


# The part of `parts` with id `id`; null when none.
static func _part(parts: Array[PlacePart], id: StringName) -> PlacePart:
	for part: PlacePart in parts:
		if part.id == id:
			return part
	return null


# The height of `part`'s frame origin at pose `pose`, in the place's space.
static func _height(part: PlacePart, pose: StringName) -> float:
	return (part.rest_transform * part.poses[pose]).origin.y


static func _max(values: PackedFloat64Array) -> float:
	var out: float = -INF
	for v: float in values:
		out = maxf(out, v)
	return out


static func _min(values: PackedFloat64Array) -> float:
	var out: float = INF
	for v: float in values:
		out = minf(out, v)
	return out
