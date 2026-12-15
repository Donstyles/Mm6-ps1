## `zone_proving` (place pipeline story 026, lead ruling 7): a test place, never reached in play,
## with no lore. It exists so zones and their boundaries are proved on real bake output: one 64 m
## cell, a flat stone floor, a walled yard of kit walls, and a cross wall with a round arch through
## it. The yard is two zones, `west` and `east`; their shared border is the cross wall, given three
## boundaries: `wall`, `threshold` (the arch, named `arch`) and `wall`. The bake's `zones` step
## floods the `small` class from each zone's centre and must find the arch the only way across.
## Its look is not judged. It declares itself `test_only`, so the player-facing catalogue never
## offers it.
##
## Its shapes are lines in `assets/places/zone_proving/layout.tscn`: the two zones' outlines (closed
## lines) and the three boundary lines along the cross wall. The yard's walls stand on the zones'
## outer edges and the cross wall on their shared border; the arch's place and span are the `arch`
## line's, so the layout is the one source of both the walls and the zones.
extends RefCounted

## The shader every face draws with (ADR-0002 Decision 5).
const SHADER: StringName = &"spatial_env_baked"
## The kit's figure rows the walls are laid from.
const KIT_ROW: StringName = &"kept"
## The zones' names and the layout lines that outline them.
const ZONES: Array[StringName] = [&"west", &"east"]
## The boundaries along the cross wall, north to south: the layout line (also the boundary's name)
## and its treatment.
const BOUNDARIES: Array[Array] = [[&"cross_wall_north", &"wall"], [&"arch", &"threshold"],
		[&"cross_wall_south", &"wall"]]
## The line that is the arch's threshold.
const ARCH_LINE: StringName = &"arch"
## Every wall's thickness, metres.
const THICK: float = 0.7
## The outer walls' height, metres: well over the `small` class's climb.
const OUTER_HEIGHT: float = 3.0
## The cross wall's height and the arch's springing, metres: room for the ring and whole courses
## over its keystone (the kit's arch test wall stands 6 m for a 3 m span springing at 2.2 m).
const CROSS_HEIGHT: float = 5.6
const SPRING: float = 2.2
## The floor slab's depth under the yard, metres; its top is the yard's level, y = 0.
const FLOOR_DEPTH: float = 0.4
## The open air's box past the yard, metres: outward, below the floor and above the walls.
const AIR_MARGIN: float = 4.0
const AIR_BELOW: float = 3.0
const AIR_ABOVE: float = 9.0


## Builds the place on `builder` from the lines in `layout`.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	builder.test_only()
	var problems: PackedStringArray = PackedStringArray()
	var wall_knobs: PlaceKitWallKnobs = PlaceKitWallKnobs.read_file(PlaceKitWallKnobs.FILE, KIT_ROW, problems)
	var arch_knobs: PlaceKitArchKnobs = PlaceKitArchKnobs.read_file(PlaceKitArchKnobs.FILE, KIT_ROW, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	for line: String in problems:
		builder.add_problem("zone_proving: %s" % line)
	if not problems.is_empty():
		return
	var corners: PackedVector3Array = PackedVector3Array()
	for zone_name: StringName in ZONES:
		corners.append_array(layout.line(zone_name))
	var arch: PackedVector3Array = layout.line(ARCH_LINE)
	var yard: Rect2 = Rect2(corners[0].x, corners[0].z, 0.0, 0.0) if not corners.is_empty() else Rect2()
	for p: Vector3 in corners:
		yard = yard.expand(Vector2(p.x, p.z))
	if arch.size() != 2 or yard.size.x <= 0.0 or yard.size.y <= 0.0:
		builder.add_problem("zone_proving: the zones' outlines and a two-point '%s' line are needed" % ARCH_LINE)
		return

	var lo: Vector3 = Vector3(yard.position.x, 0.0, yard.position.y)
	var hi: Vector3 = Vector3(yard.end.x, 0.0, yard.end.y)
	var air: AABB = AABB(lo + Vector3(-AIR_MARGIN, -AIR_BELOW, -AIR_MARGIN),
			hi - lo + Vector3(2.0 * AIR_MARGIN, AIR_BELOW + AIR_ABOVE, 2.0 * AIR_MARGIN))
	builder.room(&"outside", [air] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	var half: float = THICK * 0.5
	builder.box(SHADER, Vector3(lo.x - half, -FLOOR_DEPTH, lo.z - half), Vector3(hi.x + half, 0.0, hi.z + half),
			true, 0.0)

	# The north and south walls run the yard's whole width, outer face to outer face; the west and
	# east walls run between their inner faces, their outer faces flush with those walls' ends. The
	# cross wall is laid from inner face to inner face with both ends abutting (the kit's join, story
	# 026 lead ruling 10), so it runs on into the north and south walls to their middle lines.
	var east_west: float = hi.x - lo.x + THICK
	var north_south: float = hi.z - lo.z - THICK
	var along_z: Basis = Basis(Vector3.UP, -PI * 0.5)
	var cross_x: float = (arch[0].x + arch[1].x) * 0.5
	# The north and south walls are met by the cross wall's ends: each is a bonded T there (story
	# 026 lead ruling 11), laying no joint where the cross wall's end meets its face.
	var abutted: Array = [{"at": cross_x - (lo.x - half), "thick": THICK}]
	_wall(builder, wall_knobs, budgets, null, Transform3D(Basis(), Vector3(lo.x - half, 0.0, lo.z)),
			{"length": east_west, "height": OUTER_HEIGHT, "thick": THICK, "abutted": abutted},
			&"zone_proving/wall_north")
	_wall(builder, wall_knobs, budgets, null, Transform3D(Basis(), Vector3(lo.x - half, 0.0, hi.z)),
			{"length": east_west, "height": OUTER_HEIGHT, "thick": THICK, "abutted": abutted},
			&"zone_proving/wall_south")
	_wall(builder, wall_knobs, budgets, null, Transform3D(along_z, Vector3(lo.x, 0.0, lo.z + half)),
			{"length": north_south, "height": OUTER_HEIGHT, "thick": THICK}, &"zone_proving/wall_west")
	_wall(builder, wall_knobs, budgets, null, Transform3D(along_z, Vector3(hi.x, 0.0, lo.z + half)),
			{"length": north_south, "height": OUTER_HEIGHT, "thick": THICK}, &"zone_proving/wall_east")
	var opening: Dictionary = {"at": (arch[0].z + arch[1].z) * 0.5 - (lo.z + half),
			"span": arch[0].distance_to(arch[1]), "spring": SPRING}
	_wall(builder, wall_knobs, budgets, arch_knobs, Transform3D(along_z, Vector3(cross_x, 0.0, lo.z + half)),
			{"length": north_south, "height": CROSS_HEIGHT, "thick": THICK, "opening": opening,
				"abut_start": true, "abut_end": true},
			&"zone_proving/wall_cross")

	for zone_name: StringName in ZONES:
		builder.zone(zone_name, layout.line(zone_name))
	for row: Array in BOUNDARIES:
		builder.boundary(ZONES[0], ZONES[1], row[1], layout.line(row[0]), row[0])


# Lays one kit wall named `piece_name` in `frame` with `params`; `arch_knobs` only for one with an
# opening.
func _wall(builder: PlaceBuilder, knobs: PlaceKitWallKnobs, budgets: PlaceKitBudgets,
		arch_knobs: PlaceKitArchKnobs, frame: Transform3D, params: Dictionary, piece_name: StringName) -> void:
	var wall: AshlarWall = AshlarWall.new(knobs, budgets, arch_knobs)
	wall.build(builder, frame, params, PlaceKitPiece.Detail.NEAR, piece_name)
