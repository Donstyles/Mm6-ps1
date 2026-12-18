## Ground cover (place pipeline story 034): `bush`, `grass_clump`, `reed_bed` and `flowers`, and
## `lily_pads` through `PlaceLilyPads`. Each is a **region**, one plant by name: a polygon in x and
## z (`params["region"]`, a `PackedVector2Array` of three points or more; `PlaceCoverGround.rect`
## makes one of a layout mark) and a `density` a square metre (`params["density"]`). `plant` opens
## `builder.plant(name, kind)`, so the card and overdraw budgets hold a region as they hold a tree
## and name it (lead ruling 1); its chance is `builder.seed_for(name)` alone.
##
## **Placement** (ruling 2). The region's candidate points (`PlaceCoverGround.candidates`) are each
## read against the ground the builder has laid (`PlaceCoverGround`): grass and flowers stand only on
## a `grass` face under `grass_slope_max`; a bush on `grass` or `earth` under the same line; reeds
## only where the water's depth is over 0 and under `reed_depth_max`; pads as `PlaceLilyPads` says.
## A point that fails is dropped, never moved. Call it after `terrain` and `water`.
##
## **Forms** (ruling 3). A grass clump is two or three crossed cut-out cards, a flower patch one or
## two low ones, a reed stand two tall thin crossed ones rooted on the bed and standing its height
## over the water, a bush a low faceted mound (drawn solid, lit as a trunk is) with cards crossed
## through it. Nothing collides or enters navigation.
##
## **Light** (ruling 12). Every card is lit as the ground at its item's foot is, at all its corners
## (`BuilderTriangle.foot_lit`, read with the ground face's own facing): it takes no shade of its own and casts none in the bake. A bush's
## mound closes over its foot, so its cards read the light at the mound's top, facing up.
##
## **Budgets** (ruling 5). A density over the kind's `density_max` fails the bake naming the region
## and builds nothing. Each item is held to its kind's `cover` row of `place_kit_budgets.json`
## (`PlaceKitBudgets.cover_over`). `cell_lines` names the regions of a cell over
## `cards_per_cell_max`, and `overdraw_lines` those on a ray over `overdraw_depth_max`, beside the
## lines `PlacePlantSpec.budget_lines` and `PlaceOverdraw` give. To the overdraw estimate a low
## kind's item (`overdraw_layers` `item` in the knobs: grass, flowers) is one layer, a reed's or a
## bush's card one each (ruling 13; `card_layers`).
##
## Example:
## ```
## var spec := PlacePlantSpec.new(&"grass_clump", &"north_grass", {"region": outline, "density": 0.4})
## PlacePlantSpec.plant(builder, Transform3D.IDENTITY, spec)
## ```
class_name PlaceGroundCover
extends RefCounted

## The shader a bush's mound is drawn with (ADR-0002's baked environment shader).
const MOUND_SHADER: StringName = &"spatial_env_baked"
## The ground kinds each card kind stands on; reeds stand by the water's depth.
const STANDS_ON: Dictionary[StringName, Array] = {
	&"grass_clump": [&"grass"], &"flowers": [&"grass"], &"bush": [&"grass", &"earth"],
}
## The builder call that makes a card.
const CARD_CALL: StringName = &"card"

## What one region made.
class Laid:
	extends RefCounted
	## How many candidate points the region had, and how many items stand.
	var candidates: int = 0
	var items: int = 0
	## Each item's foot (a pad's middle), and each pad's radius (pads only).
	var points: PackedVector3Array = PackedVector3Array()
	var radii: PackedFloat32Array = PackedFloat32Array()
	## The cards and the triangles made, cards' among them.
	var cards: int = 0
	var triangles: int = 0


## Builds region `region_name` of cover `kind` from `params` (`region`, `density`) with `builder`,
## inside its own `builder.plant` ... `end_plant`. `knobs` and `budgets` are read from their shipped
## files when null. Returns what it made; null when the builder refused the plant, a figures file is
## bad, a param is bad or the density is over the kind's `density_max`, each a line in
## `builder.check()` naming the region.
static func plant(builder: PlaceBuilder, region_name: StringName, kind: StringName, params: Dictionary,
		knobs: PlaceKitCoverKnobs = null, budgets: PlaceKitBudgets = null) -> Laid:
	var problems: PackedStringArray = PackedStringArray()
	if knobs == null:
		knobs = PlaceKitCoverKnobs.read_file(PlaceKitCoverKnobs.FILE, problems)
	if budgets == null:
		budgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	for line: String in problems:
		builder.add_problem("plant '%s' (%s): %s" % [region_name, kind, line])
	if not builder.plant(region_name, kind):
		return null
	var laid: Laid = null
	if knobs != null and budgets != null:
		var fault: String = params_fault(kind, params, knobs)
		if fault != "":
			builder.add_problem("plant '%s' (%s): %s" % [region_name, kind, fault])
		else:
			laid = _lay(builder, region_name, kind, params["region"], float(params["density"]), knobs, budgets)
	builder.end_plant()
	return laid


## Returns "" when `params` build a region of `kind`, or what is wrong: no `region` of three points
## or more, no `density` above 0, an unknown kind, or a density over the kind's `density_max`.
static func params_fault(kind: StringName, params: Dictionary, knobs: PlaceKitCoverKnobs) -> String:
	if not knobs.rows.has(kind):
		return "'%s' is not a kind of ground cover" % kind
	var region: Variant = params.get("region")
	if typeof(region) != TYPE_PACKED_VECTOR2_ARRAY or (region as PackedVector2Array).size() < 3:
		return "param 'region' is missing or not a polygon of three points or more (x and z)"
	var density: Variant = params.get("density")
	if (typeof(density) != TYPE_FLOAT and typeof(density) != TYPE_INT) or float(density) <= 0.0:
		return "param 'density' is missing or not a number above 0"
	var most: float = knobs.rows[kind].n(&"density_max")
	if float(density) > most:
		return "density %s a square metre is over the kind's density_max of %s" % [density, most]
	return ""


## Returns the plant each card of `triangles` belongs to (-1 for none), beside
## `PlaceOverdraw.cards_of(triangles)`.
static func card_plants(triangles: Array[BuilderTriangle]) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	var last_call: int = -1
	for t: BuilderTriangle in triangles:
		if t.call_name != CARD_CALL or t.call_number == last_call:
			continue
		last_call = t.call_number
		out.append(t.plant)
	return out


## Returns each card's layer for the overdraw estimate, beside `PlaceOverdraw.cards_of(triangles)`
## (ruling 13): the cards of one item of a kind whose `overdraw_layers` knob is `item` (low cover:
## a grass clump, a flower patch) share one figure, 0 or over; every other card has -1, a layer of
## its own. An item's cards are those of one region built one after another on one foot.
static func card_layers(triangles: Array[BuilderTriangle], kinds: Array[StringName], knobs: PlaceKitCoverKnobs) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	var last_call: int = -1
	var last_plant: int = -1
	var last_foot: Vector3 = Vector3.ZERO
	var layer: int = -1
	for t: BuilderTriangle in triangles:
		if t.call_name != CARD_CALL or t.call_number == last_call:
			continue
		last_call = t.call_number
		var kind: StringName = kinds[t.plant] if t.plant >= 0 and t.plant < kinds.size() else &""
		if not t.foot_lit or not knobs.rows.has(kind) or knobs.rows[kind].layers != PlaceKitCoverKnobs.LAYERS_ITEM:
			out.append(-1)
			last_plant = -1
			continue
		if t.plant != last_plant or t.foot != last_foot:
			layer += 1
			last_plant = t.plant
			last_foot = t.foot
		out.append(layer)
	return out


## Returns one line for each cover region with a card in bake cell `cell` of `cell_size` metres,
## naming the region and how many of the cell's cards are its: what stands beside the cell's own
## line when it is over `cards_per_cell_max` (ruling 5). Plants that are no cover region add none.
static func cell_lines(triangles: Array[BuilderTriangle], names: Array[StringName], kinds: Array[StringName],
		budgets: PlaceKitBudgets, cell_size: float, cell: Vector2i) -> PackedStringArray:
	var counts: PackedInt32Array = PackedInt32Array()
	counts.resize(names.size())
	var total: int = 0
	var last_call: int = -1
	for t: BuilderTriangle in triangles:
		if t.call_name != CARD_CALL or t.call_number == last_call:
			continue
		last_call = t.call_number
		var mid: Vector3 = t.middle()
		if Vector2i(floori(mid.x / cell_size), floori(mid.z / cell_size)) != cell:
			continue
		total += 1
		if t.plant >= 0 and t.plant < counts.size():
			counts[t.plant] += 1
	var out: PackedStringArray = PackedStringArray()
	for i: int in names.size():
		if counts[i] > 0 and budgets.is_cover(kinds[i]):
			out.append("cell (%d, %d): region '%s' (%s) stands %d of its %d cards" % [cell.x, cell.y, names[i], kinds[i],
					counts[i], total])
	return out


## Returns one line for each cover region with a card on the ray at `ray` (column, row) of the eye
## `eye_name` posed by `pose`, naming the region and how many of the ray's cards before its first
## solid hit are its: what stands beside the eye's own line when the ray is over
## `overdraw_depth_max` (ruling 5). `solid` is `PlaceOverdraw`'s callable.
static func overdraw_lines(triangles: Array[BuilderTriangle], names: Array[StringName], kinds: Array[StringName],
		budgets: PlaceKitBudgets, eye_name: String, pose: Transform3D, fov_degrees: float, ray: Vector2i,
		solid: Callable) -> PackedStringArray:
	var owners: PackedInt32Array = card_plants(triangles)
	var crossed: PackedInt32Array = PlaceOverdraw.ray_cards(pose, PlaceOverdraw.cards_of(triangles), fov_degrees,
			budgets.overdraw_rays(), ray, solid)
	var counts: PackedInt32Array = PackedInt32Array()
	counts.resize(names.size())
	for card: int in crossed:
		if owners[card] >= 0 and owners[card] < counts.size():
			counts[owners[card]] += 1
	var out: PackedStringArray = PackedStringArray()
	for i: int in names.size():
		if counts[i] > 0 and budgets.is_cover(kinds[i]):
			out.append("overdraw: eye '%s': region '%s' (%s) has %d of the %d cards on the ray at column %d, row %d"
					% [eye_name, names[i], kinds[i], counts[i], crossed.size(), ray.x, ray.y])
	return out


# Lays the region's items with the open plant.
static func _lay(builder: PlaceBuilder, region_name: StringName, kind: StringName, region: PackedVector2Array,
		density: float, knobs: PlaceKitCoverKnobs, budgets: PlaceKitBudgets) -> Laid:
	var laid: Laid = Laid.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = builder.seed_for(region_name)
	var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
	var points: PackedVector2Array = PlaceCoverGround.candidates(region, density, rng)
	laid.candidates = points.size()
	if kind == PlaceLilyPads.KIND:
		var pads: PlaceLilyPads.Pads = PlaceLilyPads.lay(builder, region_name, points, ground, knobs, budgets, rng)
		laid.points = pads.middles
		laid.radii = pads.radii
		laid.items = pads.middles.size()
		laid.triangles = pads.triangles
		return laid
	var row: PlaceKitCoverKnobs.Row = knobs.rows[kind]
	var kept: String = builder.current_tile()
	for p: Vector2 in points:
		# Every point draws its chance, standing or not, so dropping one moves no other.
		var count: int = rng.randi_range(row.whole(&"cards_min"), row.whole(&"cards_max"))
		var height: float = rng.randf_range(row.n(&"height_min"), row.n(&"height_max"))
		var turn: float = rng.randf() * TAU
		var item: int = rng.randi()
		var spot: PlaceCoverGround.Spot = ground.spot(p.x, p.y)
		if not _stands(kind, spot, knobs):
			continue
		var foot: Vector3 = Vector3(p.x, spot.y, p.y)
		var cards_before: int = laid.cards
		var triangles_before: int = laid.triangles
		var base: Vector3 = foot - Vector3.UP * row.n(&"sink")
		var half: float = height * row.n(&"width_per_height") * 0.5
		var rise: float = height + row.n(&"sink")
		var light_at: Vector3 = foot
		var light_facing: Vector3 = spot.facing
		if kind == PlaceKitCoverKnobs.REEDS:
			rise += spot.depth
		elif kind == PlaceKitCoverKnobs.BUSH:
			# The mound closes over the foot, so a bush's cards read the light at the mound's top.
			light_at = foot + Vector3.UP * height * row.n(&"mound_share")
			light_facing = Vector3.UP
			builder.tile(row.path(&"mound_tile"))
			laid.triangles += _mound(builder, foot, height, row, turn, item)
			half = height * row.n(&"width_per_height") * 0.5 * row.n(&"mound_share") * row.n(&"card_width")
			base = foot + Vector3.UP * height * row.n(&"card_from")
			rise = height * (1.0 - row.n(&"card_from"))
		builder.tile(row.path(&"tile"))
		for c: int in count:
			var yaw: float = turn + PI * float(c) / float(count)
			var made: int = builder.card(PlaceShaderTable.CUTOUT, base, Vector3(cos(yaw), 0.0, sin(yaw)) * half, Vector3.UP * rise)
			_light_from(builder, made, light_at, light_facing)
			laid.triangles += made
			laid.cards += 1 if made > 0 else 0
		laid.points.append(foot)
		laid.items += 1
		var line: String = budgets.cover_over(kind, region_name, laid.cards - cards_before, laid.triangles - triangles_before)
		if line != "":
			builder.add_problem(line)
			break
	builder.tile(kept)
	return laid


# Marks the builder's last `made` triangles (one card's) to be lit as the ground at `foot`, which
# faces `facing`, is (ruling 12): `BuilderTriangle.foot_lit`.
static func _light_from(builder: PlaceBuilder, made: int, foot: Vector3, facing: Vector3) -> void:
	var triangles: Array[BuilderTriangle] = builder.triangles()
	for n: int in made:
		var t: BuilderTriangle = triangles[triangles.size() - 1 - n]
		t.foot_lit = true
		t.foot = foot
		t.foot_facing = facing


# Whether an item of `kind` may stand on `spot`.
static func _stands(kind: StringName, spot: PlaceCoverGround.Spot, knobs: PlaceKitCoverKnobs) -> bool:
	if not spot.found:
		return false
	if kind == PlaceKitCoverKnobs.REEDS:
		return spot.wet and spot.depth > 0.0 and spot.depth < knobs.reed_depth_max
	return (STANDS_ON[kind] as Array).has(spot.kind) and spot.slope < knobs.grass_slope_max


# A bush's mound on `foot`: a ring sunk under the ground, a narrower shoulder ring and a top point,
# each ring corner moved a little by the item's own chance so no two mounds are one shape.
static func _mound(builder: PlaceBuilder, foot: Vector3, height: float, row: PlaceKitCoverKnobs.Row, turn: float,
		item_seed: int) -> int:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = item_seed
	var sides: int = row.whole(&"mound_sides")
	var top_height: float = height * row.n(&"mound_share")
	var radius: float = height * row.n(&"width_per_height") * 0.5 * row.n(&"mound_share")
	var low: PackedVector3Array = PackedVector3Array()
	var high: PackedVector3Array = PackedVector3Array()
	for s: int in sides:
		var angle: float = turn + TAU * float(s) / float(sides)
		var out: Vector3 = Vector3(cos(angle), 0.0, sin(angle))
		low.append(foot + out * radius * rng.randf_range(0.85, 1.1) - Vector3.UP * row.n(&"sink"))
		high.append(foot + out * radius * row.n(&"shoulder_width") * rng.randf_range(0.85, 1.1)
				+ Vector3.UP * top_height * row.n(&"shoulder_height") * rng.randf_range(0.9, 1.1))
	var top: Vector3 = foot + Vector3.UP * top_height
	var made: int = 0
	for s: int in sides:
		var next: int = (s + 1) % sides
		var outward: Vector3 = (low[s] + low[next]) * 0.5 - foot + Vector3.UP * radius * 0.5
		made += builder.tri(MOUND_SHADER, low[s], low[next], high[next], outward, false)
		made += builder.tri(MOUND_SHADER, low[s], high[next], high[s], outward, false)
		made += builder.tri(MOUND_SHADER, high[s], high[next], top, outward, false)
	return made
