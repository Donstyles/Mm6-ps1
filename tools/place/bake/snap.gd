## Sets marks on the ground by ADR-0001 Decision 3's rule (place pipeline story 015).
##
## **The rule.** A mark with `snap` on is cast at straight down from `snap_lift` above its own
## position to `snap_reach` below it, against the place's collision: every builder triangle that
## collides, the cells' and every part's at its rest place (a part is baked where it stands), as one
## two-sided shape in the bake's space. The first hit whose builder triangle faces up
## (`BuilderTriangle.facing().y > 0`, looked up by the hit's `face_index`) is the ground; a face
## that points down (a deck's underside seen from inside) is skipped and the ray cast on from
## `SKIP` below it. The mark keeps its x, z and rotation and takes the hit's height. Nothing within
## reach is a fault naming the mark. A mark with `snap` off is left where the owner put it.
##
## The collision is the mesh after step 5 (welded, cut at cell borders), the same triangles the
## cells' chunks and the parts' shapes are made from. The bake never writes a layout: the snapped
## positions go into the manifest only (`placements_of`).
##
## Example: `var s := PlaceSnap.new(0.25, 3.0, 0.25); s.set_collision(mesh, triangles); s.snap(layout.marks(), space)`.
class_name PlaceSnap
extends RefCounted

## How far below a down-facing hit the ray is cast on, in metres.
const SKIP: float = 0.001
## The most faces one ray passes before it gives up (a stack of thin decks).
const MAX_HITS: int = 64
## The collision layer of the snapping body while it is in the space.
const LAYER_SNAP: int = 1 << 23

## One line a fault; the bake fails on any.
var errors: PackedStringArray = PackedStringArray()
## One line a mark moved farther than the report figure, in the layout's order.
var lines: PackedStringArray = PackedStringArray()
## Each mark with `snap` on and ground found, by node name: where it is set.
var snapped: Dictionary[StringName, Transform3D] = {}
## The lowest collision vertex, in metres; `INF` when the place has no collision.
var lowest: float = INF
## Marks with `snap` on, and how many of them were moved farther than the report figure.
var snapped_count: int = 0
var moved_count: int = 0

var _lift: float = 0.25
var _reach: float = 3.0
var _report_over: float = 0.25
var _faces: PackedVector3Array = PackedVector3Array()
var _sources: PackedInt32Array = PackedInt32Array()
var _triangles: Array[BuilderTriangle] = []


## Makes a snapper with `lift`, `reach` and `report_over` (ADR-0001 Decision 3's `snap_lift`,
## `snap_reach` and `snap_report`), in metres.
func _init(lift: float, reach: float, report_over: float) -> void:
	_lift = lift
	_reach = reach
	_report_over = report_over


## Takes the place's collision from `mesh` and its sources `triangles`: every triangle that is
## solid and no sprite, a part's included, and finds the lowest collision vertex.
func set_collision(mesh: BakeMesh, triangles: Array[BuilderTriangle]) -> void:
	_triangles = triangles
	_faces = PackedVector3Array()
	_sources = PackedInt32Array()
	lowest = INF
	for t: int in mesh.triangle_count():
		var tri: BuilderTriangle = triangles[mesh.sources[t]]
		if not tri.solid or tri.is_sprite():
			continue
		for k: int in 3:
			var corner: Vector3 = mesh.corner(t, k)
			_faces.append(corner)
			lowest = minf(lowest, corner.y)
		_sources.append(mesh.sources[t])


## Returns `fall_out_height`: the lowest collision vertex less `margin` (ADR-0001 Key Interfaces);
## `-margin` when the place has no collision.
func fall_out_height(margin: float) -> float:
	return (0.0 if lowest == INF else lowest) - margin


## Snaps every mark of `marks` with `snap` on, in `space`: the collision enters as one static body
## and is freed before this returns. Fills `snapped`, `lines` and `errors`.
func snap(marks: Array[PlaceLayout.MarkRow], space: RID) -> void:
	var wanted: Array[PlaceLayout.MarkRow] = []
	for row: PlaceLayout.MarkRow in marks:
		if row.snap:
			wanted.append(row)
	if wanted.is_empty():
		return
	if _faces.is_empty():
		for row: PlaceLayout.MarkRow in wanted:
			errors.append("snap: mark '%s' (%s): the place has no collision to set it on" % [row.name, row.path])
		return
	var shape: ConcavePolygonShape3D = ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(_faces)
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape.get_rid())
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D.IDENTITY)
	PhysicsServer3D.body_set_collision_layer(body, LAYER_SNAP)
	PhysicsServer3D.body_set_collision_mask(body, 0)
	PhysicsServer3D.body_set_space(body, space)
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	for row: PlaceLayout.MarkRow in wanted:
		_snap_one(state, body, row)
	PhysicsServer3D.free_rid(body)


## Returns the layout's placements in its order, each at its snapped place when `snapped` holds
## its mark's name, else where the owner left it; the manifest's `placements` (ADR-0001 Key
## Interfaces: "snapped").
static func placements_of(layout: PlaceLayout, snapped_at: Dictionary[StringName, Transform3D]) -> Array[PlacementInfo]:
	var out: Array[PlacementInfo] = layout.placements()
	var names: Array[StringName] = []
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.role == PlaceMark.Role.PLACEMENT:
			names.append(row.name)
	for i: int in mini(out.size(), names.size()):
		if snapped_at.has(names[i]):
			out[i].transform = snapped_at[names[i]]
	return out


func _snap_one(state: PhysicsDirectSpaceState3D, body: RID, row: PlaceLayout.MarkRow) -> void:
	snapped_count += 1
	var at: Vector3 = row.transform.origin
	var bottom: Vector3 = at + Vector3.DOWN * _reach
	var from: Vector3 = at + Vector3.UP * _lift
	var label: String = "snap: mark '%s' (%s) at %s" % [row.name, row.path, PlaceBuilder.point_text(at)]
	if state == null:
		errors.append("%s: no physics space to cast in" % label)
		return
	var skipped: int = 0
	for n: int in MAX_HITS:
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, bottom, LAYER_SNAP)
		query.hit_back_faces = true
		var hit: Dictionary = state.intersect_ray(query)
		if hit.is_empty() or hit["rid"] != body:
			break
		var face: int = int(hit.get("face_index", -1))
		var hit_at: Vector3 = hit["position"]
		if face >= 0 and face < _sources.size() and _triangles[_sources[face]].facing().y > 0.0:
			var moved: float = hit_at.y - at.y
			snapped[row.name] = Transform3D(row.transform.basis, Vector3(at.x, hit_at.y, at.z))
			if absf(moved) > _report_over:
				moved_count += 1
				lines.append("snap: '%s' (%s) moved %.2f m %s, from %s to %s, onto %s" % [row.name,
						row.id if not row.id.is_empty() else row.path, absf(moved), "down" if moved < 0.0 else "up",
						PlaceBuilder.point_text(at), PlaceBuilder.point_text(snapped[row.name].origin),
						_triangles[_sources[face]].call_label()])
			return
		skipped += 1
		from = Vector3(at.x, hit_at.y - SKIP, at.z)
		if from.y <= bottom.y:
			break
	errors.append("%s: no up-facing ground from %s m above it to %s m below it (%d down-facing faces passed); turn its snap off if it hangs, floats or stands on a ledge"
			% [label, _num(_lift), _num(_reach), skipped])


static func _num(value: float) -> String:
	return str(int(value)) if value == floorf(value) else str(value)
