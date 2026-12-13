# PROTOTYPE - NOT FOR PRODUCTION
# The party's body as a slide-and-step mover over engine queries: lift by step_height, sweep the
# shape horizontally with up to 3 slide iterations (cast_motion + get_rest_info each), then set
# the body down by a ground ray at least every ground_probe_step along the move.
extends RefCounted

const STEP_H := 0.4           # Party movement rule 9, step_height
const PROBE := 0.1            # ground_probe_step
const SKIN := 0.001           # world-query spike: keep a 1 mm skin
const SLIDES := 3             # architecture § 6.6: about 3 iterations
const REST_MARGIN := 0.02

var walk_cos := cos(deg_to_rad(40.0)) - 1e-3   # max_slope 40 deg; exactly 40 is walkable
var st: PhysicsDirectSpaceState3D
var h := 1.8
var mode := "pieces"          # "pieces": one sweep per probe piece; "whole": one sweep per move
var q := PhysicsShapeQueryParameters3D.new()
var rq := PhysicsRayQueryParameters3D.new()

# per-move outputs
var n_queries := 0
var blocked := false
# totals
var start_overlap := 0
var no_ground := 0
var steep_down := 0
var steep_block := 0
var wall_contacts := 0
var floor_contacts := 0
var empty_rest := 0
var record := false
var contacts: Array = []      # [point, normal] of every rest-info contact when record is on


func _init(state: PhysicsDirectSpaceState3D, shape: Shape3D, height: float, mode_: String) -> void:
	st = state
	h = height
	mode = mode_
	q.shape = shape
	q.collision_mask = 1
	rq.collision_mask = 1


func lifted(feet: Vector3) -> Vector3:
	return feet + Vector3(0, STEP_H + SKIN + h * 0.5, 0)


## Moves the body by the horizontal motion and returns the new feet position.
func move(feet: Vector3, motion: Vector3) -> Vector3:
	n_queries = 0
	blocked = false
	q.transform = Transform3D(Basis(), lifted(feet))
	q.motion = Vector3.ZERO
	q.margin = 0.0
	n_queries += 1
	if not st.intersect_shape(q, 1).is_empty():
		start_overlap += 1
	var L := motion.length()
	if L < 1e-9:
		return feet
	if mode == "pieces":
		var n := ceili(L / PROBE - 1e-6)
		var piece := motion / n
		for i in n:
			var path := sweep(lifted(feet), piece)
			var nf := ground(feet, path[path.size() - 1])
			if blocked:
				return feet
			feet = nf
		return feet
	var pts := sweep(lifted(feet), motion)
	for s in range(1, pts.size()):
		var a: Vector3 = pts[s - 1]
		var b: Vector3 = pts[s]
		var seg := Vector2(b.x - a.x, b.z - a.z).length()
		var n := maxi(1, ceili(seg / PROBE - 1e-6))
		for k in range(1, n + 1):
			var nf := ground(feet, a.lerp(b, float(k) / n))
			if blocked:
				return feet
			feet = nf
	return feet


## Swept slide from centre c by motion; returns the polyline of centres (start included).
func sweep(c: Vector3, motion: Vector3) -> Array:
	var pts := [c]
	for i in SLIDES:
		if motion.length_squared() < 1e-12:
			break
		q.transform = Transform3D(Basis(), c)
		q.motion = motion
		q.margin = 0.0
		var r := st.cast_motion(q)
		n_queries += 1
		if r[0] >= 1.0:
			c += motion
			pts.append(c)
			break
		c += motion * r[0]
		pts.append(c)
		q.transform = Transform3D(Basis(), c)
		q.motion = Vector3.ZERO
		q.margin = REST_MARGIN
		var info := st.get_rest_info(q)
		n_queries += 1
		q.margin = 0.0
		var remaining := motion * (1.0 - r[0])
		if info.is_empty():
			empty_rest += 1
			break
		var n: Vector3 = info["normal"]
		if record:
			contacts.append([info["point"], n])
		if n.y >= walk_cos:
			floor_contacts += 1
			var proj := remaining - n * remaining.dot(n)
			var hl := Vector2(proj.x, proj.z).length()
			var want := Vector2(remaining.x, remaining.z).length()
			if hl > 1e-6:
				proj *= want / hl
			motion = proj
		else:
			wall_contacts += 1
			var nh := Vector3(n.x, 0, n.z)
			if nh.length_squared() < 1e-8:
				break
			nh = nh.normalized()
			motion = remaining - nh * remaining.dot(nh)
			motion.y = 0.0
	return pts


## Ground under the lifted centre c, within STEP_H below the previous feet.
func ground(feet: Vector3, c: Vector3) -> Vector3:
	var top := c.y - h * 0.5 + 0.01
	rq.from = Vector3(c.x, top, c.z)
	rq.to = Vector3(c.x, feet.y - STEP_H - 0.01, c.z)
	var hit := st.intersect_ray(rq)
	n_queries += 1
	if hit.is_empty():
		no_ground += 1
		# fall: drop the shape until it lands
		q.transform = Transform3D(Basis(), c)
		q.motion = Vector3(0, -100, 0)
		var r := st.cast_motion(q)
		n_queries += 1
		var land := c + q.motion * r[0]
		return Vector3(land.x, land.y - h * 0.5, land.z)
	var y: float = hit["position"].y
	var n: Vector3 = hit["normal"]
	if n.y < walk_cos:
		if y - feet.y > 0.01:
			steep_block += 1
			blocked = true
			return feet
		steep_down += 1
	return Vector3(c.x, y, c.z)
