# PROTOTYPE - NOT FOR PRODUCTION
# The party's body as ADR-0010 proposes it: parts first (carry, push), then the walk in pieces of
# at most PROBE (an up cast for headroom, a lifted horizontal sweep with up to SLIDES slides, a
# ground ray on the middle line with the gap pairs), or the air step (exact fall, one swept
# motion, landing on the middle line, slide off a lip).
extends RefCounted

enum S { GROUND, AIR, SLIDE }
const R := 0.4
const H := 1.8
const STEP := 0.4
const PROBE := 0.1
const SKIN := 0.001
const SLIDES := 3
const MARGIN := 0.02
const FALL_ACCEL := 22.0
const FALL_MAX := 30.0
const SLIDE_SPEED := 4.0
const AIR_CONTROL := 0.3

var walk_cos := cos(deg_to_rad(40.0)) - 1e-4
var st: PhysicsDirectSpaceState3D
var shape := CylinderShape3D.new()
var q := PhysicsShapeQueryParameters3D.new()
var rq := PhysicsRayQueryParameters3D.new()

var feet := Vector3.ZERO
var state := S.GROUND
var fall_speed := 0.0
var top_y := 0.0
var on_part := RID()
var ground_n := Vector3.UP
var carried := Vector3.ZERO
var last_ground := Vector3.ZERO
var no_progress := 0
var last_contact_n := Vector3.ZERO
var retry_on_seam := true
var seam_retries := 0      # pieces saved by the one 2 mm step back off the wall (a ghost contact at a seam)
var deep := {}             # body RID id -> true: faces of the cannot_stand kind deep_water
var parts := {}            # body RID id -> [old Transform3D, new Transform3D]  (the registry's frame record)
var events := []
var queries := 0
var blocked_pieces := 0
var overlap_static := 0    # times the lifted body overlapped a cell at a step's start


func _init(state_: PhysicsDirectSpaceState3D) -> void:
	st = state_
	shape.radius = R
	shape.height = H
	q.shape = shape
	q.collision_mask = 7   # bodies: cells, parts and body-only walls (layer 3)
	rq.collision_mask = 3   # ground and rays: layers 1 and 2 only


func centre(f: Vector3, lift: float) -> Vector3:
	return f + Vector3(0, SKIN + lift + H * 0.5, 0)


## MASK_BODY (7) normally; MASK_WORLD (3) for a body on a part (ADR-0010 Decision 7: a part never meets an edge wall).
func body_mask() -> int:
	return 3 if on_part.is_valid() else 7


func cast(c: Vector3, motion: Vector3, exclude: Array[RID] = []) -> float:
	q.collision_mask = body_mask()
	q.transform = Transform3D(Basis(), c)
	q.motion = motion
	q.margin = 0.0
	q.exclude = exclude
	queries += 1
	var r := st.cast_motion(q)
	q.exclude = []
	return r[0]


func rest(c: Vector3, exclude: Array[RID] = []) -> Dictionary:
	q.collision_mask = body_mask()
	q.transform = Transform3D(Basis(), c)
	q.motion = Vector3.ZERO
	q.margin = MARGIN
	q.exclude = exclude
	queries += 1
	var d := st.get_rest_info(q)
	q.margin = 0.0
	q.exclude = []
	return d


func overlaps(c: Vector3) -> Array:
	q.collision_mask = body_mask()
	q.transform = Transform3D(Basis(), c)
	q.motion = Vector3.ZERO
	q.margin = 0.0
	queries += 1
	return st.intersect_shape(q, 8)


func ray(a: Vector3, b: Vector3) -> Dictionary:
	rq.from = a
	rq.to = b
	queries += 1
	return st.intersect_ray(rq)


## One world step.
func step(dt: float, hvel: Vector3) -> void:
	if not parts_first(dt):
		return   # a carry was blocked: the body stays this frame; the owner puts the part back
	var rem := dt
	for k in 4:
		if rem <= 1e-9:
			break
		if state == S.AIR:
			rem = air(rem, hvel + carried)
		else:
			rem = walk(rem, hvel)


func parts_first(dt: float) -> bool:
	# riding: carried by the part under the middle
	if state != S.AIR and on_part.is_valid() and parts.has(on_part.get_id()):
		var t: Array = parts[on_part.get_id()]
		var old: Transform3D = t[0]
		var nw: Transform3D = t[1]
		if not old.is_equal_approx(nw):
			var p := nw * (old.affine_inverse() * feet)
			var disp := p - feet
			var f := cast(centre(feet, 0.0), disp, [on_part])
			if f < 1.0 - 1e-4:
				events.append(["blocked", on_part.get_id(), "carry"])
				return false
			else:
				feet = p
			carried = disp / dt
		else:
			carried = Vector3.ZERO
	# pushing: a moved part now overlapping the unlifted body
	var hits := overlaps(centre(feet, 0.0))
	for h in hits:
		var rid: RID = h["rid"]
		if rid == on_part or not parts.has(rid.get_id()):
			continue
		var t: Array = parts[rid.get_id()]
		var old: Transform3D = t[0]
		var nw: Transform3D = t[1]
		if old.is_equal_approx(nw):
			continue
		var c := centre(feet, 0.0)
		var disp := nw * (old.affine_inverse() * c) - c
		disp.y = 0.0
		if disp.length() < 1e-6:
			events.append(["blocked", rid.get_id(), "no_way"])
			continue
		disp += disp.normalized() * SKIN * 2.0
		var f := cast(c, disp, [rid])
		feet += disp * f
		var still := false
		for h2 in overlaps(centre(feet, 0.0)):
			if h2["rid"] == rid:
				still = true
		if still:
			events.append(["blocked", rid.get_id(), "push"])
	return true


func upcast(f: Vector3) -> float:
	return STEP * cast(centre(f, 0.0), Vector3(0, STEP, 0))


## Horizontal lifted sweep with slides; returns the new centre.
func h_sweep(c: Vector3, motion: Vector3) -> Vector3:
	for i in SLIDES:
		if motion.length_squared() < 1e-12:
			break
		var f := cast(c, motion)
		if f >= 1.0:
			return c + motion
		c += motion * f
		var info := rest(c)
		var remaining := motion * (1.0 - f)
		if info.is_empty():
			break
		var n: Vector3 = info["normal"]
		last_contact_n = n
		if n.y >= walk_cos:
			var proj := remaining - n * remaining.dot(n)
			var hl := Vector2(proj.x, proj.z).length()
			var want := Vector2(remaining.x, remaining.z).length()
			if hl > 1e-6:
				proj *= want / hl
			motion = proj
		else:
			var nh := Vector3(n.x, 0, n.z)
			if nh.length_squared() < 1e-8:
				break
			nh = nh.normalized()
			motion = remaining - nh * remaining.dot(nh)
			motion.y = 0.0
	return c


## Ground on the middle line below `top`, down to `low`; on a miss, the two gap pairs.
func ground(x: float, z: float, top: float, low: float, dir: Vector3) -> Dictionary:
	var hit := ray(Vector3(x, top, z), Vector3(x, low, z))
	if not hit.is_empty():
		return hit
	var d := Vector3(dir.x, 0, dir.z)
	d = d.normalized() if d.length_squared() > 1e-8 else Vector3(1, 0, 0)
	for a in [d, Vector3(-d.z, 0, d.x)]:
		var h1 := ray(Vector3(x, top, z) + a * R, Vector3(x, low, z) + a * R)
		if h1.is_empty():
			continue
		var h2 := ray(Vector3(x, top, z) - a * R, Vector3(x, low, z) - a * R)
		if h2.is_empty():
			continue
		var best: Dictionary = h1 if h1["position"].y >= h2["position"].y else h2
		return {"position": Vector3(x, best["position"].y, z), "normal": best["normal"], "rid": best["rid"], "gap": true}
	return {}


func walk(dt: float, hvel: Vector3) -> float:
	var m := hvel * dt
	if state == S.SLIDE:
		var down := Vector3(ground_n.x, 0, ground_n.z)
		down = down.normalized() if down.length_squared() > 1e-8 else Vector3.ZERO
		var across := hvel - down * hvel.dot(down)
		m = (down * SLIDE_SPEED * ground_n.y + across * AIR_CONTROL) * dt
	var L := m.length()
	var n := maxi(1, ceili(L / PROBE - 1e-6))
	var piece := m / n
	var lifted0 := centre(feet, STEP)
	for hh in overlaps(lifted0):
		if not parts.has((hh["rid"] as RID).get_id()):
			overlap_static += 1
			break
	for i in n:
		var lift := upcast(feet)
		var c0 := centre(feet, lift)
		var c1 := h_sweep(c0, piece)
		if piece.length() > 1e-4 and Vector2(c1.x - c0.x, c1.z - c0.z).length() < 1e-4:
			# one retry: step 2 mm back off the wall along the contact's flat normal, if there is room
			var nh := Vector3(last_contact_n.x, 0, last_contact_n.z)
			if retry_on_seam and nh.length_squared() > 1e-8:
				nh = nh.normalized() * SKIN * 2.0
				var fb := cast(c0, nh)
				var cb := c0 + nh * fb
				var c2 := h_sweep(cb, piece)
				if Vector2(c2.x - cb.x, c2.z - cb.z).length() >= 1e-4:
					c1 = c2
					seam_retries += 1
		if piece.length() > 1e-4 and Vector2(c1.x - c0.x, c1.z - c0.z).length() < 1e-4:
			no_progress += 1
			break
		var bottom := c1.y - H * 0.5
		var g := ground(c1.x, c1.z, bottom, feet.y - STEP - 0.01, piece)
		if not g.is_empty() and deep.has((g["rid"] as RID).get_id()):
			blocked_pieces += 1
			break
		if not g.is_empty():
			var gy: float = g["position"].y
			var gn: Vector3 = g["normal"]
			if gn.y >= walk_cos:
				feet = Vector3(c1.x, gy, c1.z)
				state = S.GROUND
				on_part = g["rid"] if parts.has((g["rid"] as RID).get_id()) else RID()
				ground_n = gn
				last_ground = feet
			elif gy > feet.y + 0.01:
				blocked_pieces += 1
				break
			else:
				feet = Vector3(c1.x, gy, c1.z)
				state = S.SLIDE
				ground_n = gn
				on_part = RID()
		else:
			feet = Vector3(c1.x, feet.y, c1.z)
			state = S.AIR
			fall_speed = 0.0
			top_y = feet.y
			on_part = RID()
			events.append(["left_ground", feet])
			return dt * float(n - i - 1) / float(n)
	if state != S.AIR and not on_part.is_valid():
		carried = Vector3.ZERO
	return 0.0


func fall_dist(v0: float, t: float) -> Array:
	# exact: accelerate at FALL_ACCEL to FALL_MAX, then steady
	var t1 := clampf((FALL_MAX - v0) / FALL_ACCEL, 0.0, t)
	var d := v0 * t1 + 0.5 * FALL_ACCEL * t1 * t1 + FALL_MAX * (t - t1)
	var v := minf(v0 + FALL_ACCEL * t, FALL_MAX)
	return [d, v]


func speed_after(v0: float, d: float) -> float:
	return minf(sqrt(v0 * v0 + 2.0 * FALL_ACCEL * d), FALL_MAX)


func air(dt: float, hvel: Vector3) -> float:
	var fv := fall_dist(fall_speed, dt)
	var motion := hvel * dt + Vector3(0, -fv[0], 0)
	var c := centre(feet, 0.0)
	var c_start := c
	var resting := false
	var t_left := dt
	for i in SLIDES:
		if motion.length_squared() < 1e-12:
			break
		var f := cast(c, motion)
		if f >= 1.0:
			c += motion
			motion = Vector3.ZERO
			break
		c += motion * f
		t_left *= (1.0 - f)
		var info := rest(c)
		var remaining := motion * (1.0 - f)
		if info.is_empty():
			break
		var n: Vector3 = info["normal"]
		if n.y > 0.05:
			var bottom := c.y - H * 0.5
			var g := ground(c.x, c.z, bottom + 0.01, bottom - 0.05, hvel)
			if not g.is_empty() and deep.has((g["rid"] as RID).get_id()):
				events.append(["returned", "cannot_stand"])
				feet = last_ground
				state = S.GROUND
				fall_speed = 0.0
				carried = Vector3.ZERO
				return 0.0
			if not g.is_empty():
				feet = Vector3(c.x, g["position"].y, c.z)
				var v_land := speed_after(fall_speed, c_start.y - c.y)
				var gn: Vector3 = g["normal"]
				events.append(["landed", top_y - feet.y, v_land])
				state = S.GROUND if gn.y >= walk_cos else S.SLIDE
				ground_n = gn
				on_part = g["rid"] if parts.has((g["rid"] as RID).get_id()) else RID()
				fall_speed = 0.0
				carried = Vector3.ZERO
				last_ground = feet
				return t_left
			# resting on a lip with the middle over nothing: slide off, away from where it last stood
			var away := c - centre(last_ground, 0.0)
			away.y = 0.0
			if away.length_squared() < 1e-8:
				away = Vector3(hvel.x, 0, hvel.z)
			away = away.normalized() * SLIDE_SPEED * t_left if away.length_squared() > 1e-8 else Vector3.ZERO
			c = h_sweep(c + Vector3(0, SKIN, 0), away)
			resting = true
			break
		# a wall: step onto it if its top is within STEP above the feet and there is room
		var fe := c - Vector3(0, SKIN + H * 0.5, 0)
		var hm := Vector3(remaining.x, 0, remaining.z)
		if hm.length() > 1e-6:
			var up := STEP * cast(c, Vector3(0, STEP, 0))
			if up > 0.01:
				var cu := c + Vector3(0, up, 0)
				var f2 := cast(cu, hm)
				if f2 > 1e-3:
					var c2 := cu + hm * f2
					var g2 := ground(c2.x, c2.z, c2.y - H * 0.5, fe.y - 0.05, hm)
					if not g2.is_empty() and (g2["normal"] as Vector3).y >= walk_cos and not deep.has((g2["rid"] as RID).get_id()):
						feet = Vector3(c2.x, g2["position"].y, c2.z)
						events.append(["landed", top_y - feet.y, speed_after(fall_speed, c_start.y - c.y)])
						state = S.GROUND
						ground_n = g2["normal"]
						on_part = g2["rid"] if parts.has((g2["rid"] as RID).get_id()) else RID()
						fall_speed = 0.0
						carried = Vector3.ZERO
						last_ground = feet
						return t_left * (1.0 - f2)
		var nh := Vector3(n.x, 0, n.z)
		if nh.length_squared() < 1e-8:
			break
		nh = nh.normalized()
		motion = remaining - nh * remaining.dot(nh)
	feet = c - Vector3(0, SKIN + H * 0.5, 0)
	fall_speed = 0.0 if resting else fv[1]
	top_y = maxf(top_y, feet.y)
	return 0.0
