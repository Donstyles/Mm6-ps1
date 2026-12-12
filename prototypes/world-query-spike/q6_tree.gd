# PROTOTYPE - NOT FOR PRODUCTION
# Q6: headless run driven by a SceneTree script (-s), as a test runner would be.
# Run: godot --headless --path . --fixed-fps 60 -s res://q6_tree.gd
extends SceneTree

const Lib = preload("res://lib.gd")

var frame := 0
var tick := 0
var targets := {}   # label -> position probed
var first_seen := {}
var lines: Array = []


class Adder extends Node3D:
	var tree_ref: SceneTree
	func _ready() -> void:
		# bodies added from a node's _ready (body enters the tree after the shape / before it)
		Lib.node_body(self, StaticBody3D.new(), Lib.box(), Vector3(0, 0, 40), "body_first")
		Lib.node_body(self, StaticBody3D.new(), Lib.trimesh(Lib.grid_faces(Vector3.ZERO, 2.0, 24)), Vector3(3, 0, 40), "body_first")


func _init() -> void:
	print("ENGINE|setting=", ProjectSettings.get_setting("physics/3d/physics_engine"),
		"|separate_thread=", ProjectSettings.get_setting("physics/3d/run_on_separate_thread"),
		"|tps=", Engine.physics_ticks_per_second)
	# in _init: root is not in the tree yet
	var sc: Node = load("res://q6_scene.tscn").instantiate()
	sc.position = Vector3(0, 0, 10)
	root.add_child(sc)
	targets["scene file, added in _init: box"] = Vector3(0, 0, 10)
	targets["scene file, added in _init: trimesh"] = Vector3(3, 0, 10)
	Lib.node_body(root, StaticBody3D.new(), Lib.box(), Vector3(0, 0, 20), "body_first")
	Lib.node_body(root, StaticBody3D.new(), Lib.trimesh(Lib.grid_faces(Vector3.ZERO, 2.0, 24)), Vector3(3, 0, 20), "body_first")
	targets["code, added in _init: box"] = Vector3(0, 0, 20)
	targets["code, added in _init: trimesh"] = Vector3(3, 0, 20)


func _initialize() -> void:
	var sc: Node = load("res://q6_scene.tscn").instantiate()
	root.add_child(sc)
	targets["scene file, added in _initialize: box"] = Vector3(0, 0, 0)
	targets["scene file, added in _initialize: trimesh"] = Vector3(3, 0, 0)
	Lib.node_body(root, StaticBody3D.new(), Lib.box(), Vector3(0, 0, 30), "body_first")
	Lib.node_body(root, StaticBody3D.new(), Lib.trimesh(Lib.grid_faces(Vector3.ZERO, 2.0, 24)), Vector3(3, 0, 30), "body_first")
	targets["code, added in _initialize: box"] = Vector3(0, 0, 30)
	targets["code, added in _initialize: trimesh"] = Vector3(3, 0, 30)
	var ad := Adder.new()
	root.add_child(ad)
	targets["code, added in a node's _ready: box"] = Vector3(0, 0, 40)
	targets["code, added in a node's _ready: trimesh"] = Vector3(3, 0, 40)
	# a probe right now, before the first frame
	print("Q6INIT|in _initialize: root.is_inside_tree()=", root.is_inside_tree(), " body in tree=", sc.is_inside_tree(),
		" space state null=", root.get_world_3d().direct_space_state == null)
	probe_all("_initialize (before frame 1)")
	process_frame.connect(func() -> void: if frame == 0: probe_all("process_frame signal before frame 1 _process"), CONNECT_ONE_SHOT)


func probe_all(where: String) -> void:
	var st := root.get_world_3d().direct_space_state
	for k in targets:
		var hit := Lib.ray_hit(st, targets[k])
		if hit and not first_seen.has(k):
			first_seen[k] = where


func _physics_process(_d: float) -> bool:
	tick += 1
	if frame < 3:
		probe_all("_physics_process tick %d (process frame %d not yet run)" % [tick, frame + 1])
	return false


func _process(_d: float) -> bool:
	frame += 1
	if frame <= 10:
		lines.append("frame %d: ticks so far %d, Engine.get_physics_frames()=%d, Engine.get_process_frames()=%d" % [
			frame, tick, Engine.get_physics_frames(), Engine.get_process_frames()])
	if frame <= 3:
		probe_all("_process frame %d (after %d ticks)" % [frame, tick])
	if frame == 5:
		for k in targets:
			print("Q6START|%s|%s" % [k, first_seen.get(k, "not seen by frame 3")])
		for l in lines:
			print("Q6TICKS|", l)
		await_test("process_frame")
	if frame == 15:
		await_test("physics_frame")
	if frame == 25:
		await_test("physics_frame x2")
	return frame >= 40


## What must a test await after adding a trimesh body? Adds one with the shape
## added after the body entered the tree (the worse order) and probes it after
## each await.
func await_test(kind: String) -> void:
	var p := Vector3(10 + frame, 0, 50)
	Lib.node_body(root, StaticBody3D.new(), Lib.trimesh(Lib.grid_faces(Vector3.ZERO, 2.0, 24)), p, "body_first")
	var t0 := tick
	var f0 := frame
	var res := ["immediately=%s" % Lib.ray_hit(root.get_world_3d().direct_space_state, p)]
	if kind == "process_frame":
		await process_frame
	elif kind == "physics_frame":
		await physics_frame
	else:
		await physics_frame
		await physics_frame
	var st := root.get_world_3d().direct_space_state
	res.append("after await %s=%s (state null=%s, ticks %d, frames %d)" % [kind, Lib.ray_hit(st, p), st == null, tick - t0, frame - f0])
	print("Q6AWAIT|", " ; ".join(res))
