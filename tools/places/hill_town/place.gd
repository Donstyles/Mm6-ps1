## `hill_town` (place pipeline story 058; working name, the owner's or the narrative lead's to
## change): a walled town on a hill, the first kept place built of the town kit at scale. Pass A built
## the hill, streets, walls, gates and houses. Pass B adds the market at the fork of the streets.
##
## **The layout** (ruling 2) is the town generator's output, written once by
## `tools/places/hill_town/generate_layout.gd` and committed; the bake never writes it. Seed
## 5846, centre (96, 128), on the hill of `place_hill_town_knobs.json` (`hill`), with the
## generator's knobs of `place_hill_town_generator_knobs.json`. One mark is set by hand and is not
## the generator's: `arrival`, at the foot of the road out of the lower gate.
##
## **The ground** (ruling 3) is one ridge of the terrain kit, its top north of the town's middle, so
## the town climbs from its lower gate to the temple's height. Each `street_*` and `lane_*` line of
## the layout is a road on it, and the street that ends at each gate runs on out of it. Only the lots of the houses that
## are entered are cut level (a pass shape, a ceiling, under each): a pad under every lot ran one
## terrain cell over its triangle budget. The arrival stands on a small pad of the same kind past
## the foot of the lower road, since the road falls too steeply for a traveller to be set down on it.
##
## **The wall** (ruling 4) follows the layout's `wall_circuit` in straight runs of the kit's coursed
## rubble (kit ashlar in the two gate runs), a pier on every corner, each
## run's foot on its lowest ground and its top level, so the runs step with the hill. Each gate
## stands in a run of its own, square to the gate mark, with an arched opening and a kit gate frame.
## No tower is built in this pass (see the story's report).
##
## **Houses** (rulings 5 and 6): each `house` mark is a kit house of the mark's size, its front along
## the mark's z axis; the marks set `enterable` are entered, at their door's ground on their pad. A
## shut house stands just over the highest ground under it, on a plinth all round whose sides are
## retaining walls, so none of its stones is under the hill. Most are kept, a drawn share yielding,
## and the one farthest from the temple that is not entered is a swallowed ruin. The houses named in
## `houses.left_out` are not built (a kit fault, see the story's report).
##
## **A slice for the builder's bench:** `houses.build_max` (the most houses built, in the layout's
## order) and `wall.build` (false leaves the wall out) bake a part of the town in a fraction of the
## time. The place ships with every house and the wall.
##
## **The look** (story 095): every surface takes a drawn tile of `look` (`tools/art/wall_tiles.py`):
## the wall's runs coursed rubble with a broken parapet of merlons along their tops, the gate runs and
## corner piers dressed stone, the plinths rubble, each house one of `house_tiles` by a seeded draw
## and its slab roof `slab_tile`. The layout's root names the haze preset (`lilac_valley`: a cold dusk
## air whose 140 m reach keeps the whole town legible from the hill while the far ridges sink into
## it), and far layers close the horizon north and east, the ways the town is seen from.
##
## Every figure is in `place_hill_town_knobs.json`.
extends RefCounted

const HillGround: GDScript = preload("res://tools/places/hill_town/hill_ground.gd")
## The ground's shader (ADR-0002 Decision 5) and its name in the builder's lines.
const SHADER: StringName = &"spatial_env_baked"
const GROUND_NAME: StringName = &"ground"
## The layout's names read here.
const WALL_LINE: StringName = &"wall_circuit"
const STREET: String = "street_"
const LANE: String = "lane_"
const GATE_KIND: StringName = &"gate"
const HOUSE_KIND: StringName = &"house"
const ARRIVAL_KIND: StringName = &"arrival"
const MARKET: StringName = &"market"
const TEMPLE: StringName = &"temple"

## The field the script laid, kept for tests.
var field: PlaceHeightField = null
## Each house as built, by its mark's name, and the ground in front of its door, kept for tests.
var houses: Dictionary[StringName, PlaceKitHouse] = {}
var forecourts: Dictionary[StringName, Vector3] = {}
## The middle of each gate's opening on the ground, by the gate mark's name, kept for tests.
var gates: Dictionary[StringName, Vector3] = {}
## How many wall runs were laid, and the swallowed house's name, kept for tests.
var wall_runs: int = 0
var swallowed: StringName = &""

## Customer positions on the ground, one for each counter.
var market_fronts: PackedVector3Array = PackedVector3Array()

var _figures: Dictionary = {}
var _temple: Vector3 = Vector3.ZERO


## Builds the place on `builder` from the marks and lines in `layout`.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	var problems: PackedStringArray = PackedStringArray()
	_figures = HillGround.figures(problems)
	var knobs: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var bake: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	var house_knobs: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	var shapes: Array[PlaceTerrainShape] = []
	if problems.is_empty():
		shapes = HillGround.hill_shapes(_figures, knobs, builder.seed_for, problems)
		_roads(layout, knobs, builder.seed_for, shapes, problems)
	if not _fail(builder, problems):
		return
	var ground: Dictionary = _figures["ground"]
	var area_list: Array = ground["area"]
	var area: Rect2 = Rect2(float(area_list[0]), float(area_list[1]), float(area_list[2]), float(area_list[3]))
	var margin: float = float(ground["air_margin"])
	builder.room(&"outside", [AABB(Vector3(area.position.x - margin, HillGround.BASE - float(ground["air_below"]),
			area.position.y - margin), Vector3(area.size.x + 2.0 * margin, float(ground["air_below"])
			+ float(ground["air_above"]), area.size.y + 2.0 * margin))] as Array[AABB], Color(0, 0, 0, 0), true)
	# The lots are measured on the hill with its roads, then cut into it.
	var rough: PlaceHeightField = PlaceHeightField.new(shapes.duplicate(), knobs, HillGround.BASE, builder.seed_for)
	var lots: Array[Dictionary] = _lots(layout, house_knobs, rough,
			PlaceHeightField.new([] as Array[PlaceTerrainShape], knobs, 0.0, builder.seed_for))
	var with_pads: Array[PlaceTerrainShape] = [shapes[0]]
	for lot: Dictionary in lots:
		# Only a house that is entered holds a room box the hill must stay out of (ruling 3); a
		# shut house stands on the hill as it is, its back in the slope and a plinth under its front.
		if not lot["enterable"]:
			continue
		var pad: PlaceTerrainShape = PlaceTerrainShape.from_settings(StringName("pad_%s" % lot["name"]), lot["pad_line"],
				{"shape": "pass", "width": lot["pad_width"], "height": lot["pad_height"],
				"falloff": float(_figures["houses"]["pad_falloff"])}, knobs, builder.seed_for, problems)
		if pad != null:
			with_pads.append(pad)
	var landings: Array[PlaceTerrainShape] = []
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.kind == MARKET:
			var m: Dictionary = _figures["market"]
			var centre: Vector3 = row.transform.origin
			var across: Vector3 = row.transform.basis.x * float(m["pad_half_line"])
			var pad: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"pad_market",
					PackedVector3Array([centre - across, centre + across]), {"shape": "pass",
					"width": float(row.settings["size"]), "falloff": float(m["pad_falloff"]),
					"height": rough.height(centre.x, centre.z) - float(m["pad_cut"]) - HillGround.BASE},
					knobs, builder.seed_for, problems)
			if pad != null:
				with_pads.append(pad)
		if row.kind != ARRIVAL_KIND:
			continue
		# A traveller is set down on level ground past the road's foot: the bake's arrival check stands
		# a cylinder 0.05 m over the ground, and the road out falls at up to 22 degrees. A road regrades
		# the ground across its width, a pad under it too, so the landing lies clear of the road.
		var out: Vector3 = Vector3(row.transform.basis.z.x, 0.0, row.transform.basis.z.z).normalized() * float(ground["arrival_pad_half"])
		var stand: Vector3 = row.transform.origin
		var landing: PlaceTerrainShape = PlaceTerrainShape.from_settings(StringName("pad_%s" % row.name),
				PackedVector3Array([stand - out, stand + out]), {"shape": "pass", "width": float(ground["arrival_pad_width"]),
				"height": rough.height(stand.x, stand.z) - float(ground["arrival_pad_cut"]) - HillGround.BASE,
				"falloff": float(_figures["houses"]["pad_falloff"])}, knobs, builder.seed_for, problems)
		if landing != null:
			landings.append(landing)
	with_pads.append_array(shapes.slice(1))
	with_pads.append_array(landings)
	if not _fail(builder, problems):
		return
	field = PlaceHeightField.new(with_pads, knobs, HillGround.BASE, builder.seed_for)
	builder.terrain(SHADER, GROUND_NAME, field, area, budgets, bake.cell_size, [] as Array[PackedVector2Array],
			layout.knob(&"sun_yaw"))
	builder.ground(&"stone")
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.name == TEMPLE:
			_temple = row.transform.origin
		if row.kind == MARKET:
			_market(builder, row.transform)
	_wall(builder, layout, house_knobs, budgets, problems)
	_houses(builder, lots, house_knobs, budgets, problems)
	_growth(builder, layout, lots, budgets, problems)
	builder.tile("")
	_far(builder)
	_fail(builder, problems)


# Lays the `growth` group's clusters on the hill, in and outside the wall: each a few kit trees,
# rocks and a patch of grass and bushes about a drawn centre. A centre within its keep of a street,
# a lane, a road out of a gate, the wall, a lot, a gate or the arrival is dropped, never moved.
func _growth(builder: PlaceBuilder, layout: PlaceLayout, lots: Array[Dictionary], budgets: PlaceKitBudgets,
		problems: PackedStringArray) -> void:
	var g: Dictionary = _figures["growth"]
	var rock_knobs: PlaceRockKnobs = PlaceRockKnobs.read_file(PlaceRockKnobs.FILE, problems)
	if rock_knobs == null:
		return
	var rock: PlaceRock = PlaceRock.new(builder, rock_knobs, budgets)
	var roads: Array[PackedVector3Array] = []
	var spots: PackedVector3Array = PackedVector3Array()
	for line_name: StringName in layout.line_names():
		if String(line_name).begins_with(STREET) or String(line_name).begins_with(LANE):
			roads.append(layout.line(line_name))
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.kind == GATE_KIND:
			var out: Vector3 = row.transform.basis.z.normalized() * float(_figures["ground"]["road_out"])
			roads.append(PackedVector3Array([row.transform.origin - out, row.transform.origin + out]))
			spots.append(row.transform.origin)
		elif row.kind == ARRIVAL_KIND or row.kind == MARKET:
			spots.append(row.transform.origin)
	var area: Array = g["area"]
	var draws: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(&"hill_town/growth"))
	var made: int = 0
	var tried: int = 0
	while made < int(g["clusters"]) and tried < int(g["tries"]):
		tried += 1
		var x: float = float(area[0]) + draws.next() * float(area[2])
		var z: float = float(area[1]) + draws.next() * float(area[3])
		var keep: float = float(g["cluster_reach"])
		if not _clear_of(Vector3(x, 0.0, z), roads, float(g["road_keep"]) + keep) \
				or not _clear_of(Vector3(x, 0.0, z), [layout.line(WALL_LINE)], float(g["wall_keep"]) + keep):
			continue
		var near: bool = false
		for spot: Vector3 in spots:
			near = near or Vector2(spot.x - x, spot.z - z).length() < float(g["gate_keep"]) + keep
		for lot: Dictionary in lots:
			var at: Vector3 = (lot["frame"] as Transform3D).origin
			near = near or Vector2(at.x - x, at.z - z).length() < (lot["half"] as Vector2).length() + float(g["lot_keep"]) + keep
		if near:
			continue
		_cluster(builder, rock, StringName("growth_%02d" % made), Vector2(x, z), draws, g)
		made += 1


# Lays one growth cluster `cluster_name` about `at`: trees, rocks and a cover patch.
func _cluster(builder: PlaceBuilder, rock: PlaceRock, cluster_name: StringName, at: Vector2, draws: PlaceKitDraws,
		g: Dictionary) -> void:
	var reach: float = float(g["cluster_reach"])
	var kinds: Array = g["tree_kinds"]
	var trees: int = int(draws.next() * (float(g["trees_most"]) + 1.0))
	for k: int in trees:
		var turn: float = draws.next() * TAU
		var spot: Vector2 = at + Vector2(cos(turn), sin(turn)) * reach * draws.next()
		var height: float = float(g["tree_height_least"]) + draws.next() * float(g["tree_height_spread"])
		var kind: StringName = StringName(str(kinds[mini(int(draws.next() * kinds.size()), kinds.size() - 1)]))
		var spec: PlacePlantSpec = PlacePlantSpec.new(kind, StringName("%s/tree_%d" % [cluster_name, k]),
				{"height": height, "spread": height * float(g["tree_spread_share"]), "density": float(g["tree_density"])})
		PlacePlantSpec.tree(builder, Transform3D(Basis(Vector3.UP, turn), Vector3(spot.x, field.height(spot.x, spot.y), spot.y)), spec)
	var rocks: int = 1 + int(draws.next() * float(g["rocks_most"]))
	for k: int in rocks:
		var turn: float = draws.next() * TAU
		var spot: Vector2 = at + Vector2(cos(turn), sin(turn)) * reach * draws.next()
		var size: float = float(g["rock_least"]) + draws.next() * float(g["rock_spread"])
		# A rock whose top stands within `rock_clear` of the highest ground round it reads as a
		# riser the party cannot climb (world measure): on a slope it is left out.
		var foot: float = field.height(spot.x, spot.y) - size * float(g["rock_sink_share"])
		var round_top: float = -INF
		for e: int in 8:
			var w: Vector2 = spot + Vector2(cos(e * TAU / 8.0), sin(e * TAU / 8.0)) * size * float(g["rock_round_share"])
			round_top = maxf(round_top, field.height(w.x, w.y))
		if foot + size - round_top < float(g["rock_clear"]):
			continue
		rock.rock_mass(StringName("%s/rock_%d" % [cluster_name, k]), Vector3(spot.x, field.height(spot.x, spot.y)
				- size * float(g["rock_sink_share"]), spot.y), Vector3(size * 1.3, size, size), int(g["rock_facets"]))
	var square: PackedVector2Array = PackedVector2Array([at + Vector2(-reach, -reach), at + Vector2(reach, -reach),
			at + Vector2(reach, reach), at + Vector2(-reach, reach)])
	PlaceGroundCover.plant(builder, StringName("%s/grass" % cluster_name), &"grass_clump",
			{"region": square, "density": float(g["grass_density"])})
	PlaceGroundCover.plant(builder, StringName("%s/bush" % cluster_name), &"bush",
			{"region": square, "density": float(g["bush_density"])})


# True when `at` (x and z) is more than `keep` from every segment of every line in `lines`.
func _clear_of(at: Vector3, lines: Array, keep: float) -> bool:
	var flat: Vector2 = Vector2(at.x, at.z)
	for line: PackedVector3Array in lines:
		for i: int in line.size() - 1:
			var a: Vector2 = Vector2(line[i].x, line[i].z)
			var b: Vector2 = Vector2(line[i + 1].x, line[i + 1].z)
			if Geometry2D.get_closest_point_to_segment(flat, a, b).distance_to(flat) < keep:
				return false
	return true


# Closes the horizon with the `look` group's far layers, measured from `far_from`.
func _far(builder: PlaceBuilder) -> void:
	var look: Dictionary = _figures["look"]
	var from_list: Array = look["far_from"]
	var from: Vector3 = Vector3(float(from_list[0]), HillGround.BASE + float(from_list[1]), float(from_list[2]))
	var names: Array[StringName] = []
	for row: Array in look["far_layers"]:
		var toward_list: Array = row[4]
		var toward: Vector3 = Vector3(float(toward_list[0]), float(toward_list[1]), float(toward_list[2])).normalized()
		builder.far_layer(StringName(str(row[0])), StringName(str(row[1])), float(row[2]), float(row[3]),
				{"from": from, "toward": toward})


# Hands each line of `problems` to the builder; true when there was none.
func _fail(builder: PlaceBuilder, problems: PackedStringArray) -> bool:
	for line: String in problems:
		builder.add_problem("hill_town: %s" % line)
	var clean: bool = problems.is_empty()
	problems.clear()
	return clean


# Adds to `shapes` a road for each street and lane of the layout, the one that ends at a gate run on
# `road_out` past it, and a road of its own out of a gate no street ends at.
func _roads(layout: PlaceLayout, knobs: PlaceTerrainKnobs, seed_for: Callable, shapes: Array[PlaceTerrainShape],
		problems: PackedStringArray) -> void:
	var ground: Dictionary = _figures["ground"]
	var town: PlaceTownKnobs = PlaceTownKnobs.read_file(HillGround.GENERATOR_FILE, problems)
	if town == null:
		return
	# A street that ends at a gate runs on out of it as one road: a road out laid as a strip of its
	# own took its own grade from the gate, 2.6 m under the street's end (a cliff inside the gate).
	var joined: Array[StringName] = []
	var street_points: PackedVector3Array = PackedVector3Array()
	var streets: Dictionary[StringName, PackedVector3Array] = {}
	for line_name: StringName in layout.line_names():
		if String(line_name).begins_with(STREET):
			street_points.append_array(layout.line(line_name))
			streets[line_name] = layout.line(line_name)
	# Two streets that begin at one point are one road through it, for the same cause: each strip's
	# own grade at its end left a bank of 57 degrees across the crossing by the temple.
	for first: StringName in streets.keys():
		for second: StringName in streets.keys():
			if first == second or not streets.has(first) or not streets.has(second):
				continue
			var a: PackedVector3Array = streets[first]
			var b: PackedVector3Array = streets[second]
			if Vector2(a[0].x - b[0].x, a[0].z - b[0].z).length() <= float(ground["gate_join"]):
				a.reverse()
				a.append_array(b.slice(1))
				streets[first] = a
				streets.erase(second)
	for line_name: StringName in layout.line_names():
		var main: bool = streets.has(line_name)
		if not main and not String(line_name).begins_with(LANE):
			continue
		var points: PackedVector3Array = streets[line_name] if main else layout.line(line_name)
		if not main:
			# A lane runs level along the hill; begun on the street's own line it cut a bank of 58
			# degrees into the street's side. It begins `lane_back` from the street instead.
			var setback: Dictionary = ground
			if line_name == &"lane_temple":
				# Keep the start of the lane above the cut for the market. The pad's falloff
				# grades the first part of the climb, then the lane shoulder takes over.
				setback = ground.duplicate()
				setback["lane_back"] = _figures["market"]["temple_back"]
			points = _stood_back(_stood_back(points, street_points, setback), street_points, setback)
		for row: PlaceLayout.MarkRow in layout.marks():
			if row.kind != GATE_KIND or joined.has(row.name) or points.size() < 2:
				continue
			var at: Vector3 = row.transform.origin
			var last: Vector3 = points[points.size() - 1]
			if not main:
				continue
			# The road runs straight on as the street came, not square to the gate: a bend at the
			# gate left a bank of 47 degrees along the wall's outer face on the bend's far side.
			if Vector2(points[0].x - at.x, points[0].z - at.z).length() <= float(ground["gate_join"]):
				var on: Vector3 = points[0] - points[1]
				points.insert(0, points[0] + Vector3(on.x, 0.0, on.z).normalized() * float(ground["road_out"]))
				joined.append(row.name)
			elif Vector2(last.x - at.x, last.z - at.z).length() <= float(ground["gate_join"]):
				var on: Vector3 = last - points[points.size() - 2]
				points.append(last + Vector3(on.x, 0.0, on.z).normalized() * float(ground["road_out"]))
				joined.append(row.name)
		var settings: Dictionary = {"shape": "road", "width": town.street_width if main else town.lane_width,
				"ground": str(ground["street_ground"] if main else ground["lane_ground"])}
		# Ease the lane's end into the lowered square instead of leaving a bank across its mouth.
		if line_name == &"lane_temple":
			settings["shoulder"] = float(_figures["market"]["temple_shoulder"])
		var road: PlaceTerrainShape = PlaceTerrainShape.from_settings(line_name, points, settings, knobs, seed_for, problems)
		if road != null:
			shapes.append(road)
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.kind != GATE_KIND or joined.has(row.name):
			continue
		var out: Vector3 = row.transform.basis.z.normalized()
		var road: PlaceTerrainShape = PlaceTerrainShape.from_settings(StringName("road_%s" % row.name),
				PackedVector3Array([row.transform.origin, row.transform.origin + out * float(ground["road_out"])]),
				{"shape": "road", "width": float(ground["road_out_width"]), "ground": str(ground["lane_ground"])},
				knobs, seed_for, problems)
		if road != null:
			shapes.append(road)


# `points` turned end for end, its last point moved back along the line to `lane_back` from where it
# stood when that was within `gate_join` of a point of a street (`street_points`). Called twice, it
# stands both ends back and leaves the line in its own order.
func _stood_back(points: PackedVector3Array, street_points: PackedVector3Array, ground: Dictionary) -> PackedVector3Array:
	var out: PackedVector3Array = points.duplicate()
	var end: Vector3 = out[out.size() - 1]
	var on_street: bool = false
	for p: Vector3 in street_points:
		on_street = on_street or Vector2(p.x - end.x, p.z - end.z).length() <= float(ground["gate_join"])
	var back: float = float(ground["lane_back"])
	while on_street and out.size() > 2 and out[out.size() - 2].distance_to(end) < back:
		out.remove_at(out.size() - 1)
	if on_street and out.size() >= 2 and out[out.size() - 1] == end:
		var before: Vector3 = out[out.size() - 2]
		if before.distance_to(end) > back:
			out[out.size() - 1] = end + (before - end).normalized() * back
	elif on_street:
		var last: Vector3 = out[out.size() - 1]
		if last.distance_to(end) > back:
			out.append(end + (last - end).normalized() * back)
	out.reverse()
	return out


# Each house mark's lot, in the layout's order, measured on `rough`: its name, frame (seated),
# size, whether it is entered, its pad's line, width and height, and its lowest ground.
# `roll` is the field's noise alone, which the field adds over a pad's ceiling: the pad is pressed
# lower by the highest noise under the house, so its ground stays under the floor.
func _lots(layout: PlaceLayout, house_knobs: PlaceKitHouseKnobs, rough: PlaceHeightField,
		roll: PlaceHeightField) -> Array[Dictionary]:
	var figures: Dictionary = _figures["houses"]
	var step: float = float(figures["probe_step"])
	var lots: Array[Dictionary] = []
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.kind != HOUSE_KIND or lots.size() >= int(figures["build_max"]) or (figures["left_out"] as Array).has(String(row.name)):
			continue
		var size: StringName = StringName(str(row.settings.get("size", "small")))
		var size_row: Dictionary = house_knobs.size_row(size)
		var half_front: float = float(size_row[&"front"]) * 0.5
		var half_depth: float = float(size_row[&"depth"]) * 0.5
		var front: Vector3 = row.transform.basis.z.normalized()
		var right: Vector3 = Vector3.UP.cross(front)
		var at: Vector3 = row.transform.origin
		# An entered house stands back from its street by `enterable_back`, clear of the road's
		# shoulder: the shoulder is laid over the lot's pad and stood in the room box.
		if bool(row.settings.get("enterable", false)):
			at -= front * float(figures["enterable_back"])
		var door: Vector3 = at + front * (half_depth + float(figures["door_out"]))
		var level: float = rough.height(door.x, door.z)
		if bool(row.settings.get("enterable", false)):
			# The kit draws where the door stands along the front, so the house is seated at the lowest
			# ground before the stretch of the front a door can stand in: seated at the ground before the
			# front's middle, `house_main_b_r63` had its sill 0.555 m over the ground at its door, 1.34 m
			# along the wall, over the 0.375 m a walker climbs (the others stood 0.11 to 0.12 m over).
			# Only where that ground falls more than `door_fall_max` under the middle's: seated lower by
			# its 0.12 m, `house_lane_b_02_r18` brought its eave within a step of the bank beside it
			# (world measure: walked slope 45.0 degrees on the roof, three samples).
			var span: float = half_front - float(figures["door_inset"])
			var probes: int = ceili(2.0 * span / step)
			var lowest: float = level
			for i: int in probes + 1:
				var before: Vector3 = door + right * lerpf(-span, span, float(i) / float(probes))
				lowest = minf(lowest, rough.height(before.x, before.z))
			if level - lowest > float(figures["door_fall_max"]):
				level = lowest
		var low: float = level
		var high: float = level
		var roll_low: float = INF
		var roll_high: float = -INF
		# The ground is probed over the plinth's whole footprint, its edges included.
		var reach_x: float = half_front + float(figures["plinth_out"])
		var reach_z: float = half_depth + float(figures["plinth_out"])
		var across: int = ceili(2.0 * reach_x / step)
		var along: int = ceili(2.0 * reach_z / step)
		for i: int in across + 1:
			for j: int in along + 1:
				var p: Vector3 = at + right * lerpf(-reach_x, reach_x, float(i) / float(across)) \
						+ front * lerpf(-reach_z, reach_z, float(j) / float(along))
				var h: float = rough.height(p.x, p.z)
				low = minf(low, h)
				high = maxf(high, h)
				roll_low = minf(roll_low, roll.height(p.x, p.z))
				roll_high = maxf(roll_high, roll.height(p.x, p.z))
		var entered: bool = bool(row.settings.get("enterable", false))
		# An entered house stands at its door's ground on a pad cut level. A shut one stands just over
		# the highest ground under it on a plinth all round: with its back in the uncut slope, the
		# whole stones under the ground kept their buried light while the ground line crossed them
		# (the light step's fault, 152 house quads on the first whole bake).
		at.y = level + float(figures["seat"]) if entered else high + float(figures["shut_seat"])
		var pad_top: float = level - float(figures["pad_under"]) - roll_high
		if entered:
			low = minf(low, pad_top + roll_low)
		var spine: float = maxf(half_depth - half_front, step)
		var floor_half: float = Vector2(half_front, half_depth - spine).length() + float(figures["plinth_out"]) * 2.0
		lots.append({"name": row.name, "frame": Transform3D(Basis(right, Vector3.UP, front), at), "size": size,
				"enterable": entered, "half": Vector2(half_front, half_depth),
				"pad_line": PackedVector3Array([at - front * spine, at + front * spine]),
				"pad_width": 2.0 * floor_half / (1.0 - float(figures["pad_falloff"])),
				"pad_height": pad_top - HillGround.BASE, "low": low,
				"door": Vector3(door.x, level, door.z)})
	return lots


# Lays the town wall along the layout's circuit, a gate run at each gate mark.
func _wall(builder: PlaceBuilder, layout: PlaceLayout, house_knobs: PlaceKitHouseKnobs, budgets: PlaceKitBudgets,
		problems: PackedStringArray) -> void:
	var figures: Dictionary = _figures["wall"]
	if not bool(figures["build"]):
		return
	var state: StringName = StringName(str(figures["state"]))
	var wall_knobs: PlaceKitWallKnobs = PlaceKitWallKnobs.read_file(PlaceKitWallKnobs.FILE, state, problems)
	var arch_knobs: PlaceKitArchKnobs = PlaceKitArchKnobs.read_file(PlaceKitArchKnobs.FILE, state, problems)
	var gate_knobs: PlaceKitGateKnobs = PlaceKitGateKnobs.read_file(PlaceKitGateKnobs.FILE, problems)
	var weather: PlaceKitWeathering = PlaceKitWeathering.read_file(PlaceKitWeathering.FILE, problems)
	if not problems.is_empty():
		return
	var circuit: PackedVector3Array = layout.line(WALL_LINE)
	var count: int = circuit.size() - 1
	var merlon_draws: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(&"hill_town/merlons"))
	var half_run: float = float(figures["gate_run"]) * 0.5
	# The circuit's corners in order, each gate's corner replaced by the two ends of its run.
	var corners: PackedVector3Array = PackedVector3Array()
	var gate_at: Dictionary[int, StringName] = {}
	for k: int in count:
		var gate: PlaceLayout.MarkRow = null
		for row: PlaceLayout.MarkRow in layout.marks():
			if row.kind == GATE_KIND and Vector2(row.transform.origin.x - circuit[k].x,
					row.transform.origin.z - circuit[k].z).length() < float(figures["probe_step"]):
				gate = row
		if gate == null:
			corners.append(circuit[k])
			continue
		var across: Vector3 = Vector3.UP.cross(gate.transform.basis.z.normalized())
		if across.dot(circuit[(k + 1) % count] - circuit[k]) < 0.0:
			across = -across
		gate_at[corners.size()] = gate.name
		corners.append(circuit[k] - across * half_run)
		corners.append(circuit[k] + across * half_run)
	# Each run stops `pier_inset` short of its corners and a pier stands on the corner: two runs
	# that ran into each other at the circuit's turn (11 degrees) left their course edges within
	# the open-edge check's 0.02 m of each other, 96 cracks on the first bake.
	var inset: float = float(figures["pier_inset"])
	var pier_low: PackedFloat64Array = PackedFloat64Array()
	var pier_high: PackedFloat64Array = PackedFloat64Array()
	pier_low.resize(corners.size())
	pier_high.resize(corners.size())
	pier_low.fill(INF)
	pier_high.fill(-INF)
	for k: int in corners.size():
		var a: Vector3 = corners[k]
		var b: Vector3 = corners[(k + 1) % corners.size()]
		var along: Vector3 = Vector3(b.x - a.x, 0.0, b.z - a.z)
		var length: float = along.length()
		along /= length
		var is_gate: bool = gate_at.has(k)
		var reach: float = -inset
		var low: float = INF
		var high: float = -INF
		var d: float = 0.0
		while d <= length:
			var h: float = field.height(a.x + along.x * d, a.z + along.z * d)
			low = minf(low, h)
			high = maxf(high, h)
			d += float(figures["probe_step"])
		var foot: Vector3 = Vector3(a.x, low - float(figures["sink"]), a.z) - along * reach
		var params: Dictionary = {"length": length + 2.0 * reach, "thick": float(figures["thick"]), "state": String(state),
				"height": float(figures["height"]) + (high - low) + float(figures["sink"])}
		for end: int in [k, (k + 1) % corners.size()]:
			pier_low[end] = minf(pier_low[end], foot.y)
			pier_high[end] = maxf(pier_high[end], foot.y + float(params["height"]))
		var run_name: StringName = StringName("wall_%02d" % k)
		if is_gate:
			run_name = StringName("wall_%s" % gate_at[k])
			# The arch springs `gate_clear` over the road in the middle of the run, not over the run's
			# highest ground: a taller frame runs over the gate frame's budget.
			var mid_ground: float = field.height(a.x + along.x * length * 0.5, a.z + along.z * length * 0.5)
			params["opening"] = {"at": length * 0.5 + reach, "span": float(figures["gate_span"]),
					"spring": float(figures["gate_clear"]) + (mid_ground - low) + float(figures["sink"])}
		builder.tile(str(_figures["look"]["gate_tile"] if is_gate else _figures["look"]["wall_tile"]))
		if not is_gate:
			# Away from the gates the wall is the kit's coursed rubble: 433 m of ashlar, every stone
			# laid, is over the place's triangles (ruling 7) and its bake ran past 12 minutes.
			if PlaceKitRubbleWall.new(house_knobs, budgets).build(builder, Transform3D(Basis(along, Vector3.UP,
					along.cross(Vector3.UP)), foot), {"length": params["length"], "height": params["height"],
					"thick": params["thick"]}, PlaceKitPiece.Detail.NEAR, run_name) > 0:
				wall_runs += 1
			_merlons(builder, Transform3D(Basis(along, Vector3.UP, along.cross(Vector3.UP)), foot), float(params["length"]),
					float(params["height"]), float(params["thick"]), merlon_draws)
			continue
		var wall: AshlarWall = AshlarWall.new(wall_knobs, budgets, arch_knobs)
		wall.set_weathering(weather)
		if wall.build(builder, Transform3D(Basis(along, Vector3.UP, along.cross(Vector3.UP)), foot), params,
				PlaceKitPiece.Detail.NEAR, run_name) > 0:
			wall_runs += 1
		if is_gate:
			var mid: Vector3 = a + along * (length * 0.5)
			gates[gate_at[k]] = Vector3(mid.x, field.height(mid.x, mid.z), mid.z)
			PlaceKitGate.new(gate_knobs, budgets).gate_frame(wall, float(figures["gate_frame_span"]), StringName("frame_%s" % gate_at[k]))
	var pier_half: float = float(figures["pier_half"])
	builder.tile(str(_figures["look"]["pier_tile"]))
	for k: int in corners.size():
		var toward: Vector3 = corners[(k + 1) % corners.size()] - corners[k]
		var along: Vector3 = Vector3(toward.x, 0.0, toward.z).normalized()
		var top: float = pier_high[k] + float(figures["pier_over"])
		builder.block(SHADER, Transform3D(Basis(along, Vector3.UP, along.cross(Vector3.UP)),
				Vector3(corners[k].x, (pier_low[k] + top) * 0.5, corners[k].z)),
				Vector3(pier_half, (top - pier_low[k]) * 0.5, pier_half))


# Lays a broken parapet along the top of a rubble run at `frame` (its foot, x along it, front +z):
# a merlon every `merlon_step`, each its own height, a drawn share lost, none over the run's ends.
func _merlons(builder: PlaceBuilder, frame: Transform3D, length: float, height: float, thick: float,
		draws: PlaceKitDraws) -> void:
	var look: Dictionary = _figures["look"]
	var step: float = float(look["merlon_step"])
	var half_w: float = float(look["merlon_width"]) * 0.5
	var depth: float = thick * float(look["merlon_depth_share"])
	var count: int = int(floor((length - step * 0.5) / step))
	var start: float = (length - float(count - 1) * step) * 0.5
	for k: int in count:
		var lost: bool = draws.next() < float(look["merlon_lost_share"])
		var rise: float = float(look["merlon_height"]) + (draws.next() - 0.5) * float(look["merlon_height_spread"])
		if lost:
			continue
		# Each merlon's foot is sunk `merlon_sink` into the run's top, which leans and bulges.
		var sink: float = float(look["merlon_sink"])
		var at: Vector3 = Vector3(start + float(k) * step, height + (rise - sink) * 0.5, (thick - depth) * 0.5)
		builder.block(SHADER, Transform3D(frame.basis, frame * at), Vector3(half_w, (rise + sink) * 0.5, depth * 0.5))


# Builds each lot's house on its plinth.
func _houses(builder: PlaceBuilder, lots: Array[Dictionary], house_knobs: PlaceKitHouseKnobs, budgets: PlaceKitBudgets,
		problems: PackedStringArray) -> void:
	var figures: Dictionary = _figures["houses"]
	var weather: PlaceKitWeathering = PlaceKitWeathering.read_file(PlaceKitWeathering.FILE, problems)
	if weather == null:
		return
	var draws: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(&"hill_town/house_states"))
	var tile_draws: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(&"hill_town/house_tiles"))
	var look: Dictionary = _figures["look"]
	var house_tiles: Array = look["house_tiles"]
	var far: float = -INF
	for lot: Dictionary in lots:
		var from_temple: float = ((lot["frame"] as Transform3D).origin - _temple).length()
		if not lot["enterable"] and lot["size"] == &"small" and from_temple > far:
			far = from_temple
			swallowed = lot["name"]
	for lot: Dictionary in lots:
		var frame: Transform3D = lot["frame"]
		var state: StringName = PlaceKitPiece.KEPT
		if draws.next() < float(figures["yielding_share"]):
			state = PlaceKitWeathering.YIELDING
		if lot["name"] == swallowed:
			state = PlaceKitWeathering.SWALLOWED
		builder.tile(str(look["plinth_tile"]))
		_plinth(builder, frame, lot["half"], float(lot["low"]), figures)
		builder.tile(str(house_tiles[mini(int(tile_draws.next() * house_tiles.size()), house_tiles.size() - 1)]))
		var house: PlaceKitHouse = PlaceKitHouse.new(house_knobs, budgets)
		house.set_weathering(weather)
		var params: Dictionary = {"size": String(lot["size"]), "enterable": lot["enterable"], "roof": str(figures["roof"]),
				"state": String(state), "windowless": state == PlaceKitWeathering.SWALLOWED,
				"slab_tile": str(look["slab_tile"])}
		if house.build(builder, frame, params, PlaceKitPiece.Detail.NEAR, lot["name"]) > 0:
			houses[lot["name"]] = house
			forecourts[lot["name"]] = lot["door"]


# The plinth under a house at `frame`: four retaining faces from just under its floor down past the
# lowest ground under it, when the ground falls away by more than `plinth_least`.
func _plinth(builder: PlaceBuilder, frame: Transform3D, half: Vector2, low: float, figures: Dictionary) -> void:
	var top: float = frame.origin.y - float(figures["seat"]) * 0.5
	var foot: float = low - float(figures["plinth_sink"])
	if top - low < float(figures["plinth_least"]):
		return
	var out: float = float(figures["plinth_out"])
	var right: Vector3 = frame.basis.x * (half.x + out)
	var front: Vector3 = frame.basis.z * (half.y + out)
	var at: Vector3 = Vector3(frame.origin.x, 0.0, frame.origin.z)
	var ring: Array[Vector3] = [at + right + front, at - right + front, at - right - front, at + right - front]
	var up: Vector3 = Vector3.UP
	for i: int in ring.size():
		var a: Vector3 = ring[i]
		var b: Vector3 = ring[(i + 1) % ring.size()]
		var toward: Vector3 = ((a + b) * 0.5 - at).normalized()
		builder.quad(SHADER, a + up * foot, b + up * foot, b + up * top, a + up * top, toward)
	# The plinth's top is a rim under the house's walls, not a whole face: a whole one has its
	# middle in an entered house's room box.
	var inner: Array[Vector3] = []
	var rim: float = float(figures["plinth_rim"])
	for corner: Vector3 in ring:
		var local: Vector3 = corner - at
		inner.append(at + frame.basis.x * (local.dot(frame.basis.x) - signf(local.dot(frame.basis.x)) * rim)
				+ frame.basis.z * (local.dot(frame.basis.z) - signf(local.dot(frame.basis.z)) * rim))
	for i: int in ring.size():
		var j: int = (i + 1) % ring.size()
		builder.quad(SHADER, ring[i] + up * top, ring[j] + up * top, inner[j] + up * top, inner[i] + up * top, up)


# The mark looks uphill. Face the stalls into the street, leaving the uphill east corner
# empty for the upper gate road. The lower pair sell cloth, the third backs onto the hill.
func _market(builder: PlaceBuilder, frame: Transform3D) -> void:
	var m: Dictionary = _figures["market"]
	var side: float = float(m["stall_offset"])
	var row: float = float(m["row_offset"])
	var kept_tile: String = builder.current_tile()
	var kept_ground: StringName = builder.current_ground()
	builder.ground(&"wood")
	for spot: Vector2 in [Vector2(side, -row), Vector2(-side, -row), Vector2(side, row)]:
		var foot: Vector3 = frame * Vector3(spot.x, 0, spot.y)
		foot.y = field.height(foot.x, foot.z)
		var facing: Basis = frame.basis * Basis(Vector3.UP, -signf(spot.x) * PI * 0.5)
		var stall: Transform3D = Transform3D(facing, foot)
		_stall(builder, stall, m, "madder" if spot.x * spot.y < 0 else "woad")
		var front: Vector3 = foot + facing.z * (float(m["counter_depth"]) + float(m["customer_clear"]))
		front.y = field.height(front.x, front.z)
		market_fronts.append(front)
	builder.tile(kept_tile)
	builder.ground(kept_ground)


# Local +z faces the customer. Only the timber is solid. The canvas strips extend past the
# posts, folded down over the front edge with a slightly longer hem on the dyed panels.
func _stall(builder: PlaceBuilder, frame: Transform3D, m: Dictionary, dye: String) -> void:
	var half: float = float(m["awning_width"]) * 0.5
	var depth: float = float(m["awning_depth"]) * 0.5
	var high: float = float(m["awning_height"])
	var pitch: float = deg_to_rad(float(m["pitch_deg"]))
	var post: float = float(m["post_half"])
	var sink: float = float(m["sink"])
	var width: float = half - 3.0 * post
	builder.tile(str(m["timber"]))
	for x: float in [-width, width]:
		for z: float in [-depth + 3.0 * post, depth - 3.0 * post]:
			PlaceKitPropShapes.box(builder, SHADER, frame, Vector3(x - post, -sink, z - post),
					Vector3(x + post, high - z * tan(pitch), z + post))
	var top: float = float(m["counter_height"])
	var board: float = float(m["counter_depth"])
	PlaceKitPropShapes.box(builder, SHADER, frame, Vector3(-width, -sink, 0), Vector3(width, top, board))
	PlaceKitPropShapes.box(builder, SHADER, frame, Vector3(-width - post, top, -post),
			Vector3(width + post, top + post, board + post))
	# Folded bolts and a sample hanging over the lip, clear of the customer's feet.
	var fold: float = float(m["fold_height"])
	var bolt: float = float(m["fold_width"])
	var lip: float = board + post
	var surface: float = top + post
	builder.tile(str(m[dye]))
	PlaceKitPropShapes.box(builder, SHADER, frame, Vector3(-bolt * 1.5, surface, 0),
			Vector3(-bolt * 0.5, surface + fold, lip + fold), false)
	PlaceKitPropShapes.box(builder, SHADER, frame, Vector3(-bolt * 1.5, surface - float(m["drape"]), lip),
			Vector3(-bolt * 0.5, surface, lip + fold), false)
	for layer: int in 3:
		builder.tile(str(m["linen" if layer % 2 == 0 else dye]))
		var base: float = surface + layer * fold
		PlaceKitPropShapes.box(builder, SHADER, frame, Vector3(bolt * 0.5, base, 0),
				Vector3(bolt * 1.5, base + fold, board), false)
	var roof: Transform3D = frame * Transform3D(Basis(Vector3.RIGHT, pitch), Vector3.UP * high)
	var panels: int = int(m["panels"])
	var length: float = depth / cos(pitch)
	var thick: float = float(m["cloth_thick"])
	for i: int in panels:
		var left: float = lerpf(-half, half, float(i) / panels)
		var right: float = lerpf(-half, half, float(i + 1) / panels)
		builder.tile(str(m[dye if i % 2 == 0 else "linen"]))
		PlaceKitPropShapes.box(builder, SHADER, roof, Vector3(left, 0, -length), Vector3(right, thick, length), false)
		var edge: float = high - depth * tan(pitch)
		var drop: float = float(m["hem_drop"]) * (1.0 if i % 2 == 0 else 0.75)
		PlaceKitPropShapes.box(builder, SHADER, frame, Vector3(left, edge - drop, depth - thick),
				Vector3(right, edge, depth), false)
