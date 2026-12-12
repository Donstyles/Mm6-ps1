# PROTOTYPE - NOT FOR PRODUCTION
# World query spike. Runs one suite, chosen by user args after "--":
#   --suite=timing   Q1-Q4 (and Q5 timeline): when does a query see a change
#   --suite=space    Q9: queries with the space or the server switched off
#   --suite=q5       Q5: may a query be made from _process at all
#   --suite=cast     Q7 (cast.gd)
#   --suite=cost     Q8 (cost.gd)
#   --tps=N          Engine.physics_ticks_per_second (display rate is --fixed-fps)
# Prints machine-readable lines starting with "EXP|", "TICKS|", "ENGINE|".
extends Node3D

const Lib = preload("res://lib.gd")

var suite := "timing"
var space: RID           # the space experiments put bodies into and query
var queue: Array = []
var cur: Dictionary = {}
var phase := "start"
var my_frame := 0
var my_tick := 0
var mark_frame := 0
var mark_tick := 0
var act_frame := 0
var act_tick := 0
var before := ""
var timeline: Array = []
var ticks_log: Array = []
var last_tick_at_frame := 0
var xpos := 0.0
var space_mode := ""     # for suite space: "world_inactive", "server_inactive", "second_space"


func _ready() -> void:
	process_priority = -1000
	process_physics_priority = -1000
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--suite="):
			suite = a.substr(8)
		elif a.begins_with("--tps="):
			Engine.physics_ticks_per_second = int(a.substr(6))
		elif a.begins_with("--space="):
			space_mode = a.substr(8)
	print("ENGINE|setting=", ProjectSettings.get_setting("physics/3d/physics_engine"),
		"|server_class=", PhysicsServer3D.get_class(),
		"|separate_thread=", ProjectSettings.get_setting("physics/3d/run_on_separate_thread"),
		"|tps=", Engine.physics_ticks_per_second,
		"|max_steps=", Engine.max_physics_steps_per_frame,
		"|q_edge_removal=", ProjectSettings.get_setting("physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal"),
		"|suite=", suite)
	space = get_world_3d().space
	match suite:
		"cast":
			var n: Node = load("res://cast.gd").new()
			add_child(n)
			set_process(false); set_physics_process(false)
		"cost":
			var n: Node = load("res://cost.gd").new()
			add_child(n)
			set_process(false); set_physics_process(false)
		"timing":
			build_timing()
		"space":
			build_space()
		"q5":
			pass


func st() -> PhysicsDirectSpaceState3D:
	return PhysicsServer3D.space_get_direct_state(space)


func next_pos() -> Vector3:
	xpos += 6.0
	return Vector3(xpos, 0, 0)


# ---------------------------------------------------------------- probes

func probe_at(p: Vector3) -> String:
	var s := st()
	return "R%dS%d" % [int(Lib.ray_hit(s, p)), int(Lib.shape_hit(s, p))]


func probe_move(c: Dictionary) -> String:
	var s := st()
	var o := Lib.ray_hit(s, c.a)
	var n := Lib.ray_hit(s, c.b)
	var so := Lib.shape_hit(s, c.a)
	var sn := Lib.shape_hit(s, c.b)
	var r := cls(o, n)
	var sh := cls(so, sn)
	return r if r == sh else r + "/shape:" + sh


func cls(o: bool, n: bool) -> String:
	if o and n: return "BOTH"
	if o: return "old"
	if n: return "new"
	return "NONE"


# ---------------------------------------------------------------- experiment builders

var trimesh_faces_cache := {}

func tri_shape() -> ConcavePolygonShape3D:
	# 2 m x 2 m patch of 2*24*24 = 1152 triangles, centred on the origin
	return Lib.trimesh(Lib.grid_faces(Vector3.ZERO, 2.0, 24))


func exp_add_node(label: String, shape_kind: String, order: String, force: String = "") -> Dictionary:
	return {
		"name": "add node %s %s%s" % [shape_kind, order, ("" if force == "" else " +" + force)],
		"q": label,
		"setup": func(c: Dictionary) -> void: add_setup(shape_kind, c),
		"act": func(c: Dictionary) -> void:
			c.node = Lib.node_body(self, StaticBody3D.new(), c.shape, c.p, order),
		"force": null if force == "" else func(c: Dictionary) -> void: do_force(force, c.node.get_rid(), c.node, c),
		"probe": func(c: Dictionary) -> String: return probe_at(c.p),
		"teardown": func(c: Dictionary) -> void: c.node.queue_free(),
	}


func exp_add_server(label: String, shape_kind: String, order: String, force: String = "") -> Dictionary:
	return {
		"name": "add server %s %s%s" % [shape_kind, order, ("" if force == "" else " +" + force)],
		"q": label,
		"setup": func(c: Dictionary) -> void: add_setup(shape_kind, c),
		"act": func(c: Dictionary) -> void:
			c.rid = Lib.server_body(space, c.shape.get_rid(), c.p, order),
		"force": null if force == "" else func(c: Dictionary) -> void: do_force(force, c.rid, null, c),
		"probe": func(c: Dictionary) -> String: return probe_at(c.p),
		"teardown": func(c: Dictionary) -> void: PhysicsServer3D.free_rid(c.rid),
	}


## Q4: things tried to make a change visible in the same _process call.
func add_setup(shape_kind: String, c: Dictionary) -> void:
	c.p = next_pos()
	c.shape = Lib.box() if shape_kind == "box" else tri_shape()


func do_force(how: String, rid: RID, node: Node3D, c: Dictionary) -> void:
	match how:
		"force_update_transform":
			node.force_update_transform()
		"set_state_again":
			var t: Transform3D = node.global_transform if node else Transform3D(Basis(), c.p if not c.has("b") else c.b)
			PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, t)
		"server_set_active_toggle":
			PhysicsServer3D.set_active(false)
			PhysicsServer3D.set_active(true)
		"space_set_active_toggle":
			PhysicsServer3D.space_set_active(space, false)
			PhysicsServer3D.space_set_active(space, true)
		"readd_to_space":
			PhysicsServer3D.body_set_space(rid, RID())
			PhysicsServer3D.body_set_space(rid, space)
		"mode_toggle":
			PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_KINEMATIC)
			PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_STATIC)
		"set_shape_again":
			PhysicsServer3D.body_set_shape(rid, 0, c.shape.get_rid())
		"shape_transform":
			PhysicsServer3D.body_set_shape_transform(rid, 0, Transform3D())
		"layer_toggle":
			PhysicsServer3D.body_set_collision_layer(rid, 0)
			PhysicsServer3D.body_set_collision_layer(rid, 1)
		"remove_add_child":
			remove_child(node)
			add_child(node)


func exp_move(label: String, kind: String, force: String = "") -> Dictionary:
	return {
		"name": "move %s%s" % [kind, ("" if force == "" else " +" + force)],
		"q": label,
		"setup": func(c: Dictionary) -> void: move_setup(kind, c),
		"act": func(c: Dictionary) -> void: move_act(c),
		"force": null if force == "" else func(c: Dictionary) -> void: do_force(force, c.rid, c.get("node"), c),
		"probe": func(c: Dictionary) -> String: return move_probe(c),
		"teardown": func(c: Dictionary) -> void: move_teardown(c),
	}


func move_setup(kind: String, c: Dictionary) -> void:
	c.a = next_pos()
	c.b = c.a + Vector3(0, 0, 3)
	c.shape = Lib.box()
	match kind:
		"node StaticBody3D":
			c.node = Lib.node_body(self, StaticBody3D.new(), c.shape, c.a, "shape_first")
		"node AnimatableBody3D sync_to_physics=on":
			var ab := AnimatableBody3D.new()
			ab.sync_to_physics = true
			c.node = Lib.node_body(self, ab, c.shape, c.a, "shape_first")
		"node AnimatableBody3D sync_to_physics=off":
			var ab := AnimatableBody3D.new()
			ab.sync_to_physics = false
			c.node = Lib.node_body(self, ab, c.shape, c.a, "shape_first")
		"server static body_set_state":
			c.rid = Lib.server_body(space, c.shape.get_rid(), c.a, "shape_first")
		"server kinematic body_set_state":
			c.rid = Lib.server_body(space, c.shape.get_rid(), c.a, "shape_first", PhysicsServer3D.BODY_MODE_KINEMATIC)
	if c.has("node"):
		c.rid = c.node.get_rid()


func move_act(c: Dictionary) -> void:
	if c.has("node"):
		c.node.global_position = c.b
	else:
		PhysicsServer3D.body_set_state(c.rid, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis(), c.b))


func move_probe(c: Dictionary) -> String:
	var r := probe_move(c)
	if c.has("node"):
		r += "@node_z=%.1f" % (c.node.global_position.z - c.a.z)
	return r


func move_teardown(c: Dictionary) -> void:
	if c.has("node"):
		c.node.queue_free()
	else:
		PhysicsServer3D.free_rid(c.rid)


func exp_remove(label: String, kind: String, how: String) -> Dictionary:
	return {
		"name": "remove %s by %s" % [kind, how],
		"q": label,
		"setup": func(c: Dictionary) -> void: remove_setup(kind, c),
		"act": func(c: Dictionary) -> void: remove_act(how, c),
		"force": null,
		"probe": func(c: Dictionary) -> String: return probe_at(c.p),
		"teardown": func(c: Dictionary) -> void: remove_teardown(how, c),
	}


func remove_setup(kind: String, c: Dictionary) -> void:
	c.p = next_pos()
	c.shape = Lib.box() if kind.ends_with("box") else tri_shape()
	if kind.begins_with("node"):
		c.node = Lib.node_body(self, StaticBody3D.new(), c.shape, c.p, "shape_first")
		c.rid = c.node.get_rid()
	else:
		c.rid = Lib.server_body(space, c.shape.get_rid(), c.p, "shape_first")


func remove_teardown(how: String, c: Dictionary) -> void:
	if c.has("node"):
		if how == "remove_child":
			c.node.free()
		elif is_instance_valid(c.node):
			c.node.queue_free()
	elif how != "free_rid":
		PhysicsServer3D.free_rid(c.rid)


func remove_act(how: String, c: Dictionary) -> void:
	match how:
		"queue_free": c.node.queue_free()
		"free": c.node.free()
		"remove_child": remove_child(c.node)
		"CollisionShape3D.disabled": c.node.get_child(0).disabled = true
		"collision_layer=2": c.node.collision_layer = 2
		"process_mode=DISABLED (disable_mode REMOVE)": c.node.process_mode = Node.PROCESS_MODE_DISABLED
		"free_rid": PhysicsServer3D.free_rid(c.rid)
		"body_set_shape_disabled": PhysicsServer3D.body_set_shape_disabled(c.rid, 0, true)
		"body_set_collision_layer(2)": PhysicsServer3D.body_set_collision_layer(c.rid, 2)
		"body_set_space(RID())": PhysicsServer3D.body_set_space(c.rid, RID())
		"body_remove_shape": PhysicsServer3D.body_remove_shape(c.rid, 0)


func build_timing() -> void:
	for sk in ["box", "trimesh"]:
		for o in ["shape_first", "body_first"]:
			queue.append(exp_add_node("Q1", sk, o))
			queue.append(exp_add_server("Q1", sk, o))
	for f in ["force_update_transform", "set_state_again", "server_set_active_toggle", "space_set_active_toggle",
			"readd_to_space", "mode_toggle", "set_shape_again", "shape_transform", "layer_toggle", "remove_add_child"]:
		queue.append(exp_add_node("Q4", "trimesh", "body_first", f))
	for f in ["set_state_again", "space_set_active_toggle", "readd_to_space", "mode_toggle", "set_shape_again", "shape_transform", "layer_toggle"]:
		queue.append(exp_add_server("Q4", "trimesh", "body_first", f))
	for k in ["node StaticBody3D", "node AnimatableBody3D sync_to_physics=on", "node AnimatableBody3D sync_to_physics=off",
			"server static body_set_state", "server kinematic body_set_state"]:
		queue.append(exp_move("Q2", k))
	for f in ["force_update_transform", "set_state_again"]:
		queue.append(exp_move("Q4", "node StaticBody3D", f))
		queue.append(exp_move("Q4", "node AnimatableBody3D sync_to_physics=on", f))
	queue.append(exp_move("Q4", "server kinematic body_set_state", "mode_toggle"))
	for h in ["queue_free", "free", "remove_child", "CollisionShape3D.disabled", "collision_layer=2", "process_mode=DISABLED (disable_mode REMOVE)"]:
		queue.append(exp_remove("Q3", "node box", h))
	queue.append(exp_remove("Q3", "node trimesh", "queue_free"))
	queue.append(exp_remove("Q3", "node trimesh", "CollisionShape3D.disabled"))
	for h in ["free_rid", "body_set_shape_disabled", "body_set_collision_layer(2)", "body_set_space(RID())", "body_remove_shape"]:
		queue.append(exp_remove("Q3", "server box", h))
	queue.append(exp_remove("Q3", "server trimesh", "body_set_shape_disabled"))


func build_space() -> void:
	# Pre-existing bodies are made before the switch-off (in setup), so the
	# suite also shows whether existing geometry stays queryable.
	for sk in ["box", "trimesh"]:
		for o in ["shape_first", "body_first"]:
			if space_mode != "second_space":
				queue.append(exp_add_node("Q9", sk, o))
			queue.append(exp_add_server("Q9", sk, o))
	if space_mode != "second_space":
		queue.append(exp_move("Q9", "node StaticBody3D"))
		queue.append(exp_remove("Q9", "node box", "queue_free"))
		queue.append(exp_remove("Q9", "node box", "CollisionShape3D.disabled"))
	queue.append(exp_move("Q9", "server static body_set_state"))
	queue.append(exp_move("Q9", "server kinematic body_set_state"))
	queue.append(exp_remove("Q9", "server box", "free_rid"))
	queue.append(exp_remove("Q9", "server box", "body_set_shape_disabled"))


# ---------------------------------------------------------------- runner

func _physics_process(_d: float) -> void:
	my_tick += 1
	if suite == "q5":
		q5_physics()
		return
	if phase == "observe":
		record("F")


func _process(_d: float) -> void:
	my_frame += 1
	# ticks per process frame log (first 12 frames)
	if my_frame <= 12:
		ticks_log.append(my_tick - last_tick_at_frame)
		last_tick_at_frame = my_tick
		if my_frame == 12:
			print("TICKS|per_frame_first12=", ticks_log)
	if suite == "q5":
		q5_process()
		return
	match phase:
		"start":
			if my_frame >= 3:
				if suite == "space":
					match space_mode:
						"world_inactive":
							PhysicsServer3D.space_set_active(space, false)
						"server_inactive":
							PhysicsServer3D.set_active(false)
						"second_space":
							space = PhysicsServer3D.space_create()   # never made active
					print("SPACE|mode=", space_mode, "|space_active=", PhysicsServer3D.space_is_active(space))
				phase = "idle"
		"idle":
			if queue.is_empty():
				print("DONE")
				if space_mode == "second_space":
					PhysicsServer3D.free_rid(space)
				get_tree().quit()
				return
			cur = queue.pop_front()
			cur.ctx = {}
			cur.setup.call(cur.ctx)
			phase = "settle"
			mark_frame = my_frame; mark_tick = my_tick
		"settle":
			if my_frame - mark_frame >= 2 and my_tick - mark_tick >= 3:
				do_act()
		"observe":
			record("P")
			var fs := my_frame - act_frame
			var ts := my_tick - act_tick
			var wait_f := 12 if suite == "space" else 4
			if fs >= wait_f and ts >= 4:
				summarize()
				cur.teardown.call(cur.ctx)
				phase = "gap"
				mark_frame = my_frame; mark_tick = my_tick
		"gap":
			if my_frame - mark_frame >= 2 and my_tick - mark_tick >= 2:
				phase = "idle"


func do_act() -> void:
	var c: Dictionary = cur.ctx
	before = cur.probe.call(c)
	act_frame = my_frame
	act_tick = my_tick
	cur.act.call(c)
	timeline = [["P0", cur.probe.call(c)]]
	if cur.force != null:
		cur.force.call(c)
		timeline.append(["P0+force", cur.probe.call(c)])
	phase = "observe"


func record(where: String) -> void:
	var fs := my_frame - act_frame
	var steps := my_tick - act_tick
	if where == "F":
		# in _physics_process the step of this tick has not run yet
		steps -= 1
		# frame label: the process frame that will follow this tick
		fs += 1
	timeline.append(["%s f%d s%d" % [where, fs, steps], cur.probe.call(cur.ctx)])


func summarize() -> void:
	var final: String = timeline[-1][1]
	var first := timeline.size() - 1
	while first > 0 and timeline[first - 1][1] == final:
		first -= 1
	var seen: String = timeline[first][0]
	if final == before:
		seen = "NEVER (unchanged)"
	var states := {}
	for e in timeline:
		states[e[1]] = true
	var tl := []
	for e in timeline:
		tl.append("%s=%s" % e)
	print("EXP|%s|%s|before=%s|final=%s|first_final=%s|states=%s|timeline=%s" % [
		cur.q, cur.name, before, final, seen, ",".join(states.keys()), " ; ".join(tl)])


# ---------------------------------------------------------------- Q5

var q5_cached: PhysicsDirectSpaceState3D
var q5_counts := {}
var q5_box: StaticBody3D

func q5_count(key: String, v: bool) -> void:
	if not q5_counts.has(key):
		q5_counts[key] = [0, 0]
	q5_counts[key][0] += 1
	if v:
		q5_counts[key][1] += 1


func q5_physics() -> void:
	if my_frame < 3:
		return
	var s := PhysicsServer3D.space_get_direct_state(space)
	q5_count("physics_process: state non-null", s != null)
	q5_count("physics_process: ray hits", Lib.ray_hit(s, Vector3(0, 0, -60)))
	q5_cached = s


func q5_process() -> void:
	if my_frame < 3:
		return
	if my_frame == 3:
		print("Q5|begin fresh-state queries from _process")
	if my_frame <= 103:
		var s := PhysicsServer3D.space_get_direct_state(space)
		q5_count("process fresh: state non-null", s != null)
		q5_count("process fresh: ray hits", Lib.ray_hit(s, Vector3(0, 0, -60)))
		q5_count("process fresh: shape hits", Lib.shape_hit(s, Vector3(0, 0, -60)))
	elif my_frame <= 203:
		if my_frame == 104:
			print("Q5|begin cached-state (from _physics_process) queries from _process")
		q5_count("process cached: ray hits", Lib.ray_hit(q5_cached, Vector3(0, 0, -60)))
		q5_count("process cached: shape hits", Lib.shape_hit(q5_cached, Vector3(0, 0, -60)))
	else:
		print("Q5|end")
		for k in q5_counts:
			print("Q5RES|%s|%d/%d" % [k, q5_counts[k][1], q5_counts[k][0]])
		get_tree().quit()
