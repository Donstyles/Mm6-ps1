## Run-and-observe for party movement story 017 (`design/gdd/party-movement-and-camera.md` rules
## 9, 11, 19, 24; AC-21's picture parts): the real App through the real Boot, windowed (launch at
## 1280 by 720 under xvfb), on the shipped data with the Title row taken out of the mode table in
## memory, so Boot goes straight to the launch Loading (as `world_structure_shot.gd` does). Once
## Exploring is on top (the launch's arrival task has placed the party at the gate court's road
## arrival), the walk is driven through the real input path: `Input.parse_input_event` reaches
## `InputReader._input`, W held as a physical key for `move`, mouse motion for `look`. Each frame
## the party is steered toward the leg's waypoint: the yaw is turned by at most `_TURN_MAX_DEG` a
## frame (pixels worked out from `mouse_degrees` and the starting `look_sens_mouse`, both read from
## the data files) and W is held only while the waypoint lies within `_WALK_CONE_DEG` of the view.
##
## The walk (story 017's lead rulings 1 to 3): AC-1's two marks at the arrival; the road up to the
## shut gate, pressed against it (a contact, not a walkable path); the party stood inside the court
## with the public `Movement.place_at` on ground found by `ground_at` from `_STAGE_TOP` (logged as
## STAGED: nothing in the game opens the gate); across the court over the cell border at x 64; a
## 45 deg press into the east wall held until the feet slide along it (a contact; SLIDE lines); up
## the stair, stopped and turned to look down and back; along the walkway east then west; and off
## the walkway's inner edge, keeping the frame of the lowest eye lift after landing. Every frame
## prints a FRAME line (feet, eye height, eye lift, roll as the camera's right axis's y, blocked
## pieces from `Movement.blocked_pieces_last_step()`); every leg prints a WALK line. Then the window's close request is sent, as in the model.
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a -s "-screen 0 1920x1200x24" godot --path . --windowed \
##     --resolution 1280x720 --fixed-fps 60 --audio-driver Dummy \
##     res://tests/integration/app/gate_court_walk_shot.tscn -- --shot-dir=<abs dir>
## [/codeblock]
extends Node

const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const _TUNING_FILE: String = "res://assets/data/movement/movement_tuning.json"
const _VIEW_FILE: String = "res://assets/data/movement/movement_view.json"
const _INPUT_OPTIONS_FILE: String = "res://assets/data/input/input_options.json"
const _SENS_OPTION: String = "input.look_sens_mouse"
## A frame is black when every sampled pixel's brightest channel is under this.
const _BLACK: float = 0.02
const _GRID: int = 9
const _BOOT_GUARD_FRAMES: int = 1200
## Steering: the most the yaw is turned in one frame, the cone W is held in, how near a waypoint
## counts as reached (m), how near a facing counts as reached, and the frames a stop is given.
const _TURN_MAX_DEG: float = 3.0
const _WALK_CONE_DEG: float = 20.0
const _ARRIVE: float = 0.3
const _FACE_DONE_DEG: float = 0.25
const _SETTLE_FRAMES: int = 20
## A leg's frame limit: twice the frames walking at `_LIMIT_SPEED` takes, plus `_LIMIT_SPARE`.
const _LIMIT_SPEED: float = 5.0
const _LIMIT_SPARE: int = 240
## Frames watched after the landing for the lowest eye lift (the dip lasts `land_dip_time` 0.2 s).
const _DIP_FRAMES: int = 20
## The drop leg's limit: frames to reach the edge, fall and land.
const _DROP_LIMIT: int = 240
## AC-1's marks: how far up from the view line, how far out, and their size, deg and m.
const _MARK_UP_DEG: float = 30.0
const _MARK_DISTANCE: float = 10.0
const _MARK_SIZE: float = 0.4
## The staged standing point inside the court, and the vertical `ground_at` searches there.
const _STAGE_AT: Vector3 = Vector3(50.0, 0.0, 31.0)
const _STAGE_TOP: float = 10.0
const _STAGE_BOTTOM: float = -5.0
## The wall slide (rule 12): the east wall's inner face (`court_ne`, m). A frame slides when its
## feet are within `_HELD_NEAR` m of the face less `body_radius` (the face is out of true by about
## 0.1 m), move under `_HELD_STILL` m in x and at least `_SLIDE_DZ` m in z (a 45 deg walk at 5.0
## m/s runs 3.5 m/s along the wall, 0.059 m a frame). W is held until `_SLIDE_HELD` sliding frames
## in a row, at most `_SLIDE_LIMIT` frames; the shot is the `_SLIDE_SHOT`th sliding frame.
const _EAST_WALL_X: float = 84.0
const _HELD_NEAR: float = 0.15
const _HELD_STILL: float = 0.002
const _SLIDE_DZ: float = 0.05
const _SLIDE_HELD: int = 10
const _SLIDE_SHOT: int = 5
const _SLIDE_LIMIT: int = 240
## Place pipeline story 087's staged poses: file, feet (x, z; y from `ground_at`), yaw and pitch in
## degrees. 01 to 04 match story 017's ac2-04, ac2-06, ac2-07 and ac2-09 (their SHOT lines' feet
## and yaw; 04 at ac2-09's FRAME 2385 feet, facing south); 05 is the stair from the court, 06 the
## treads from the stair head looking down.
const _POSES: Array = [
	["pose-01-walking-court.png", Vector3(64.066, 0.0, 30.532), 271.91, 0.0],
	["pose-02-mid-stair.png", Vector3(73.574, 0.0, 44.988), 269.24, 0.0],
	["pose-03-turned-on-stair.png", Vector3(74.400, 0.0, 44.999), 90.0, 0.0],
	["pose-04-landing-dip.png", Vector3(60.118, 0.0, 42.265), 0.0, 0.0],
	["pose-05-stair-from-court.png", Vector3(65.0, 0.0, 38.0), 225.0, -10.0],
	["pose-06-treads-from-stair-head.png", Vector3(75.75, 0.0, 45.0), 90.0, -30.0],
]

var _app: App = null
var _sink: PrintingSink = null
var _movement: Object = null
var _world_query: Object = null
var _camera: Camera3D = null
var _eye_height: float = 0.0
var _body_radius: float = 0.0
var _degrees_per_pixel: float = 0.0
var _frame: int = 0
var _forward_held: bool = false

# The leg being walked and what it has seen.
var _leg: String = ""
var _leg_kind: String = ""
var _leg_frames: int = 0
var _leg_start: Vector3 = Vector3.ZERO
var _leg_blocked: int = 0
var _leg_landings: int = 0
var _leg_left_ground: int = 0
var _leg_eye_rise: float = 0.0
var _leg_feet_rise: float = 0.0
var _leg_roll: float = 0.0
var _leg_timed_out: bool = false

# The last frame's readings.
var _have_prev: bool = false
var _prev_eye_y: float = 0.0
var _prev_feet_y: float = 0.0
var _prev_where: int = -1
var _last_lift: float = 0.0

# The whole run.
var _walkable_blocked: int = 0
var _contact_blocked: int = 0
var _landings: int = 0
var _most_roll: float = 0.0
var _timeouts: PackedStringArray = PackedStringArray()
var _black_shots: PackedStringArray = PackedStringArray()


## Prints every log entry to stdout as `LOG <level> <tag>: <text>` and counts faults (as in
## `world_structure_shot.gd`: the one expected fault is the kit's Title screen refused).
class PrintingSink:
	extends LogSink
	var faults: int = 0
	func write(level: int, tag: StringName, text: String) -> void:
		if level == Log.Level.FAULT:
			faults += 1
		print("LOG %s %s: %s" % [Log.Level.keys()[level], tag, text])


## Torn down last (it is put first in `built`): prints what World structure holds after its own
## teardown ran, in `close_if_asked`. Holds it as `Object` (tests/README.md "Known leak traps").
class RidWatch:
	extends RefCounted

	var _world: Object

	func _init(world: Object) -> void:
		_world = world

	func teardown() -> void:
		print("SHOT teardown_ran_from_close_if_asked live_rid_count=%d" % int(_world.call(&"live_rid_count")))
		_world = null


func _ready() -> void:
	_read_knobs()
	var prefilled: Services = Services.new()
	_sink = PrintingSink.new()
	prefilled.log_sink = _sink
	prefilled.data_source = _source_without_title()
	_app = App.new()
	_app.setup(prefilled)
	add_child(_app)
	var services: Services = _app.services()
	# World structure, Movement and the world query are read through `get` and held as `Object`
	# (tests/README.md "Known leak traps": the typed `services.world` read leaks at exit).
	var world: Object = services.get(&"world")
	_movement = services.get(&"movement")
	_world_query = services.get(&"world_query")
	if world == null or _movement == null or _world_query == null or services.render_bridge == null:
		print("SHOT no world, movement, world query or bridge; boot failed")
		_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)
		return
	services.built.insert(0, RidWatch.new(world))
	_camera = services.render_bridge.party_view_node().get_child(0) as Camera3D
	print("SHOT renderer=%s adapter=%s / %s eye_height=%.2f degrees_per_pixel=%.4f" % [
			RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_vendor(),
			RenderingServer.get_video_adapter_name(), _eye_height, _degrees_per_pixel])
	var exploring: bool = false
	while _frame < _BOOT_GUARD_FRAMES:
		await RenderingServer.frame_post_draw
		_frame += 1
		if services.game_flow.top().mode_id == &"exploring":
			exploring = true
			break
	if not exploring:
		print("SHOT exploring never reached in %d frames" % _frame)
	else:
		print("SHOT exploring at frame=%d feet=%s facing_deg=%.2f tilt_deg=%.2f fov=%.1f near=%.2f held=%s" % [
				_frame, _feet(), rad_to_deg(_facing()), rad_to_deg(float(_movement.call(&"tilt"))),
				_camera.fov, _camera.near, world.call(&"held_place_name")])
		await _walk(services)
	_hold_forward(false)
	print("SHOT faults=%d (1 expected: the Title screen refused)" % _sink.faults)
	print("WALK total walkable_blocked=%d contact_blocked=%d landings=%d most_roll=%.6f timeouts=%s black_shots=%s frames=%d" % [
			_walkable_blocked, _contact_blocked, _landings, _most_roll, _timeouts, _black_shots, _frame])
	print("SHOT rids=%d" % int(world.call(&"live_rid_count")))
	_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)


# The whole route, leg by leg (story 017's lead-accepted route).
func _walk(services: Services) -> void:
	await _arrival_marks(services.render_bridge.party_view_node().get_parent())
	await _walk_to("road", "walkable", Vector3(27.0, 0.0, 35.5), "ac2-02-walking-road.png",
			func(feet: Vector3) -> bool: return feet.z <= 41.5)
	await _walk_to("to_shut_gate", "walkable", Vector3(37.0, 0.0, 31.0))
	await _face("face_shut_gate", _yaw_toward(Vector3.RIGHT))
	await _press("press_shut_gate", "contact", _yaw_toward(Vector3.RIGHT), 45, "ac2-03-at-shut-gate.png", 35)
	await _stage(_STAGE_AT, _yaw_toward(Vector3.RIGHT))
	await _walk_to("court", "walkable", Vector3(80.0, 0.0, 30.0), "ac2-04-walking-court.png",
			func(feet: Vector3) -> bool: return feet.x >= 64.0)
	var into_wall: float = _yaw_toward(Vector3(1.0, 0.0, -1.0))
	await _face("face_east_wall_45", into_wall)
	await _slide("wall_hug_45", into_wall, "ac2-05-wall-hug-45deg.png")
	await _walk_to("to_stair_side", "walkable", Vector3(69.0, 0.0, 40.0))
	await _walk_to("to_stair_foot", "walkable", Vector3(69.0, 0.0, 45.0))
	await _face("face_up_stair", _yaw_toward(Vector3.RIGHT))
	await _walk_to("stair_lower", "walkable", Vector3(74.5, 0.0, 45.0), "ac2-06-mid-stair.png",
			func(feet: Vector3) -> bool: return feet.x >= 73.5)
	await _face("turn_down_stair", _yaw_toward(Vector3.LEFT), "ac2-07-turned-on-stair.png")
	await _face("turn_up_stair", _yaw_toward(Vector3.RIGHT))
	await _walk_to("stair_upper", "walkable", Vector3(76.7, 4.2, 45.0))
	await _walk_to("onto_walkway", "walkable", Vector3(76.7, 4.2, 47.2))
	await _walk_to("walkway_east", "walkable", Vector3(83.0, 4.2, 47.2))
	await _walk_to("walkway_west", "walkable", Vector3(60.0, 4.2, 47.5), "ac2-08-walkway.png",
			func(feet: Vector3) -> bool: return feet.x <= 62.0)
	await _face("face_inner_edge", _yaw_toward(Vector3.FORWARD))
	await _drop("drop_off_walkway", _yaw_toward(Vector3.FORWARD), "ac2-09-landing-dip.png")
	await _poses()


# Place pipeline story 087's staged poses: each stands the party with the public `place_at` on the
# ground `ground_at` finds under fixed feet, turns the pitch through the real look input, waits
# `_SETTLE_FRAMES` and saves the frame. Staged, not walked, so a riser that changed height does not
# move the frame between the story's before and after pictures. Each prints a POSE line.
func _poses() -> void:
	for pose: Array in _POSES:
		await _pose(pose[0], pose[1], pose[2], pose[3])


# One staged pose: feet at `at` (x and z; y from `ground_at`), facing `yaw_deg`, pitch `pitch_deg`.
func _pose(file_name: String, at: Vector3, yaw_deg: float, pitch_deg: float) -> void:
	_begin_leg("pose_" + file_name.get_basename(), "staged")
	_hold_forward(false)
	var yaw: float = deg_to_rad(yaw_deg)
	var hit: GroundHit = GroundHit.new()
	var found: bool = _world_query.call(&"ground_at", Vector3(at.x, _STAGE_TOP, at.z), _STAGE_TOP,
			_STAGE_BOTTOM, 0.0, Vector3.FORWARD.rotated(Vector3.UP, yaw), hit)
	var point: Vector3 = hit.point if found else at
	var placed: bool = bool(_movement.call(&"place_at", point, yaw))
	_have_prev = false
	var limit: int = _LIMIT_SPARE
	while absf(pitch_deg - rad_to_deg(float(_movement.call(&"tilt")))) > _FACE_DONE_DEG and _leg_frames < limit:
		_tilt_by(pitch_deg - rad_to_deg(float(_movement.call(&"tilt"))))
		await _tick()
	for index: int in _SETTLE_FRAMES:
		await _tick()
	print("POSE %s at=(%.3f, %.3f) yaw_deg=%.2f pitch_deg=%.2f ground_found=%s point=%s answered=%s feet=%s tilt_deg=%.2f" % [
			file_name, at.x, at.z, yaw_deg, pitch_deg, found, point, placed, _feet(),
			rad_to_deg(float(_movement.call(&"tilt")))])
	_save_view(file_name)
	_end_leg()


# Sends one mouse motion tilting the view by `degrees` (positive up), at most `_TURN_MAX_DEG`:
# positive y looks down (`MovementFormulas.look_step`), so the pixels are the negative of the degrees.
func _tilt_by(degrees: float) -> void:
	var step: float = clampf(degrees, -_TURN_MAX_DEG, _TURN_MAX_DEG)
	if absf(step) < 0.001:
		return
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	motion.relative = Vector2(0.0, -step / _degrees_per_pixel)
	motion.position = get_viewport().get_visible_rect().size * 0.5
	Input.parse_input_event(motion)


# AC-1: mark A 30 deg up from the view line (turned about the camera's right axis), mark B on the
# view line, both `_MARK_DISTANCE` out, unshaded and drawn over everything; two frames, the shot,
# then both freed. A should sit on the picture's top edge (unprojected y about 0) at fov 60.
func _arrival_marks(parent: Node) -> void:
	_begin_leg("arrival_marks", "still")
	var view: Transform3D = _camera.global_transform
	var forward: Vector3 = -view.basis.z.normalized()
	var right: Vector3 = view.basis.x.normalized()
	var up_point: Vector3 = view.origin + forward.rotated(right, deg_to_rad(_MARK_UP_DEG)) * _MARK_DISTANCE
	var centre_point: Vector3 = view.origin + forward * _MARK_DISTANCE
	var mark_up: MeshInstance3D = _mark(Color(1.0, 0.0, 0.0), up_point)
	var mark_centre: MeshInstance3D = _mark(Color(0.0, 1.0, 0.0), centre_point)
	parent.add_child(mark_up)
	parent.add_child(mark_centre)
	await _tick()
	await _tick()
	# `unproject_position` answers in the camera's own viewport (the world picture's), not the window.
	print("SHOT ac1 mark_up=%s unprojected=%s mark_centre=%s unprojected=%s fov=%.1f camera_viewport=%s window=%s" % [
			up_point, _camera.unproject_position(up_point), centre_point,
			_camera.unproject_position(centre_point), _camera.fov,
			_camera.get_viewport().get_visible_rect().size, get_viewport().get_visible_rect().size])
	_save_view("ac1-01-arrival-mark-30deg.png")
	mark_up.free()
	mark_centre.free()
	_end_leg()


func _mark(colour: Color, at: Vector3) -> MeshInstance3D:
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3.ONE * _MARK_SIZE
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = true
	material.albedo_color = colour
	box.material = material
	var mark: MeshInstance3D = MeshInstance3D.new()
	mark.mesh = box
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mask: int = _camera.cull_mask
	mark.layers = mask & -mask if mask != 0 else 1
	mark.position = at
	return mark


# Walks to `target` (flat distance), steering each frame; saves `shot_file` on the first frame
# walked with W held whose feet meet `shot_if`. Then lets go of W and gives the stop its frames.
func _walk_to(leg: String, kind: String, target: Vector3, shot_file: String = "",
		shot_if: Callable = Callable()) -> void:
	_begin_leg(leg, kind)
	var start: Vector3 = _feet()
	var limit: int = int(Vector2(target.x - start.x, target.z - start.z).length() / _LIMIT_SPEED
			* 60.0 * 2.0) + _LIMIT_SPARE
	var shot_taken: bool = shot_file.is_empty()
	while true:
		var feet: Vector3 = _feet()
		var to: Vector3 = Vector3(target.x - feet.x, 0.0, target.z - feet.z)
		if to.length() < _ARRIVE:
			break
		if _leg_frames >= limit:
			_leg_timed_out = true
			break
		var diff: float = _yaw_diff(_yaw_toward(to))
		_turn_by(diff)
		_hold_forward(absf(diff) < deg_to_rad(_WALK_CONE_DEG))
		await _tick()
		if not shot_taken and _forward_held and shot_if.call(_feet()):
			_save_view(shot_file)
			shot_taken = true
	_hold_forward(false)
	for index: int in _SETTLE_FRAMES:
		await _tick()
	if not shot_taken:
		print("SHOT %s not taken: the leg ended before its condition" % shot_file)
	_end_leg()


# Turns in place to `yaw`, then saves `shot_file` if one is named.
func _face(leg: String, yaw: float, shot_file: String = "") -> void:
	_begin_leg(leg, "turn")
	var limit: int = _LIMIT_SPARE
	while absf(_yaw_diff(yaw)) > deg_to_rad(_FACE_DONE_DEG):
		if _leg_frames >= limit:
			_leg_timed_out = true
			break
		_turn_by(_yaw_diff(yaw))
		await _tick()
	await _tick()
	await _tick()
	if not shot_file.is_empty():
		_save_view(shot_file)
	_end_leg()


# Holds W for `frames` frames facing `yaw` (a press against something), saving `shot_file` on
# frame `shot_frame`; then lets go and gives the stop its frames.
func _press(leg: String, kind: String, yaw: float, frames: int, shot_file: String,
		shot_frame: int) -> void:
	_begin_leg(leg, kind)
	for index: int in frames:
		_turn_by(_yaw_diff(yaw))
		_hold_forward(true)
		await _tick()
		if index == shot_frame:
			_save_view(shot_file)
	_hold_forward(false)
	for index: int in _SETTLE_FRAMES:
		await _tick()
	_end_leg()


# Rule 12 at the east wall: holds W facing `yaw` until the feet have slid along the wall (x within
# `_HELD_NEAR` of the face less `body_radius` and moving under `_HELD_STILL` a frame, z moving at
# least `_SLIDE_DZ`) for `_SLIDE_HELD` frames in a row, or `_SLIDE_LIMIT` frames; saves `shot_file`
# on the `_SLIDE_SHOT`th sliding frame. Each sliding frame prints a SLIDE line (x, its change and
# z's, blocked pieces), then a SLIDE summary; then W is let go and the stop given its frames.
func _slide(leg: String, yaw: float, shot_file: String) -> void:
	_begin_leg(leg, "contact")
	var held_x: float = _EAST_WALL_X - _body_radius
	var held: int = 0
	var held_frames: int = 0
	var z_moved: float = 0.0
	var x_low: float = INF
	var x_high: float = -INF
	var blocked_sliding: int = 0
	var shot_taken: bool = false
	var prev: Vector3 = _feet()
	while held < _SLIDE_HELD:
		if _leg_frames >= _SLIDE_LIMIT:
			_leg_timed_out = true
			break
		_turn_by(_yaw_diff(yaw))
		_hold_forward(true)
		await _tick()
		var feet: Vector3 = _feet()
		var dx: float = feet.x - prev.x
		var dz: float = feet.z - prev.z
		prev = feet
		if absf(feet.x - held_x) < _HELD_NEAR and absf(dx) < _HELD_STILL and absf(dz) >= _SLIDE_DZ:
			held += 1
			held_frames += 1
			z_moved += absf(dz)
			x_low = minf(x_low, feet.x)
			x_high = maxf(x_high, feet.x)
			var blocked: int = int(_movement.call(&"blocked_pieces_last_step"))
			blocked_sliding += blocked
			print("SLIDE frame=%d held=%d x=%.4f dx=%.4f dz=%.4f blocked=%d" % [
					_frame, held, feet.x, dx, dz, blocked])
			if held == _SLIDE_SHOT and not shot_taken:
				_save_view(shot_file)
				shot_taken = true
		else:
			held = 0
	var mean_dz: float = z_moved / float(held_frames) if held_frames > 0 else 0.0
	print("SLIDE summary held_x=%.3f held_frames=%d x_low=%.4f x_high=%.4f mean_dz_per_frame=%.4f blocked_while_sliding=%d" % [
			held_x, held_frames, x_low, x_high, mean_dz, blocked_sliding])
	if not shot_taken:
		print("SHOT %s not taken: the feet were never held at the wall" % shot_file)
	_hold_forward(false)
	for index: int in _SETTLE_FRAMES:
		await _tick()
	_end_leg()


# Lead ruling 1: the gate stays shut, so the party is stood inside the court through the public
# `place_at`, on the ground `ground_at` finds under `at` from `_STAGE_TOP` down.
func _stage(at: Vector3, yaw: float) -> void:
	_begin_leg("staged_inside_court", "staged")
	_hold_forward(false)
	var hit: GroundHit = GroundHit.new()
	var found: bool = _world_query.call(&"ground_at", Vector3(at.x, _STAGE_TOP, at.z), _STAGE_TOP,
			_STAGE_BOTTOM, 0.0, Vector3.FORWARD.rotated(Vector3.UP, yaw), hit)
	var point: Vector3 = hit.point if found else at
	var placed: bool = bool(_movement.call(&"place_at", point, yaw))
	print("STAGED place_at ground_found=%s point=%s yaw_deg=%.1f answered=%s feet=%s (the gate stays shut: lead ruling 1)" % [
			found, point, rad_to_deg(yaw), placed, _feet()])
	_have_prev = false
	for index: int in _SETTLE_FRAMES:
		await _tick()
	_end_leg()


# Walks off an edge facing `yaw` with W held until the party lands (a where change out of the
# air), lets go, and over `_DIP_FRAMES` frames from the landing keeps the frame of the lowest eye
# lift as `shot_file`.
func _drop(leg: String, yaw: float, shot_file: String) -> void:
	_begin_leg(leg, "walkable")
	var landed_before: int = _landings
	while _landings == landed_before:
		if _leg_frames >= _DROP_LIMIT:
			_leg_timed_out = true
			break
		_turn_by(_yaw_diff(yaw))
		_hold_forward(true)
		await _tick()
	_hold_forward(false)
	var lowest: float = _last_lift
	var lowest_frame: int = _frame
	var lowest_image: Image = get_viewport().get_texture().get_image()
	print("DIP landing frame=%d lift=%.4f" % [_frame, _last_lift])
	for index: int in _DIP_FRAMES:
		await _tick()
		print("DIP frame=%d lift=%.4f" % [_frame, _last_lift])
		if _last_lift < lowest:
			lowest = _last_lift
			lowest_frame = _frame
			lowest_image = get_viewport().get_texture().get_image()
	print("DIP lowest frame=%d lift=%.4f" % [lowest_frame, lowest])
	_save(shot_file, lowest_image, lowest_frame, lowest_frame == _frame)
	_end_leg()


# One frame: waits for it to be drawn, then reads the camera and Movement and prints a FRAME line.
func _tick() -> void:
	await RenderingServer.frame_post_draw
	_frame += 1
	_leg_frames += 1
	var feet: Vector3 = _feet()
	var view: Transform3D = _camera.global_transform
	var roll: float = view.basis.x.y
	var where: int = int(_movement.call(&"where"))
	var blocked: int = int(_movement.call(&"blocked_pieces_last_step"))
	_last_lift = view.origin.y - feet.y - _eye_height
	if _have_prev:
		_leg_eye_rise = maxf(_leg_eye_rise, view.origin.y - _prev_eye_y)
		_leg_feet_rise = maxf(_leg_feet_rise, feet.y - _prev_feet_y)
		if _prev_where == CylinderWalker.Where.IN_AIR and where != CylinderWalker.Where.IN_AIR:
			_leg_landings += 1
			_landings += 1
		if _prev_where != CylinderWalker.Where.IN_AIR and where == CylinderWalker.Where.IN_AIR:
			_leg_left_ground += 1
	_have_prev = true
	_prev_eye_y = view.origin.y
	_prev_feet_y = feet.y
	_prev_where = where
	_leg_blocked += blocked
	_leg_roll = maxf(_leg_roll, absf(roll))
	_most_roll = maxf(_most_roll, absf(roll))
	print("FRAME %d leg=%s feet=(%.3f, %.3f, %.3f) eye_y=%.4f lift=%.4f roll=%.6f yaw_deg=%.2f where=%s blocked=%d w=%s" % [
			_frame, _leg, feet.x, feet.y, feet.z, view.origin.y, _last_lift, roll,
			rad_to_deg(_facing()), CylinderWalker.Where.keys()[where], blocked, _forward_held])


func _begin_leg(leg: String, kind: String) -> void:
	_leg = leg
	_leg_kind = kind
	_leg_frames = 0
	_leg_start = _feet()
	_leg_blocked = 0
	_leg_landings = 0
	_leg_left_ground = 0
	_leg_eye_rise = 0.0
	_leg_feet_rise = 0.0
	_leg_roll = 0.0
	_leg_timed_out = false


func _end_leg() -> void:
	if _leg_kind == "contact":
		_contact_blocked += _leg_blocked
	else:
		_walkable_blocked += _leg_blocked
	if _leg_timed_out:
		_timeouts.append(_leg)
	print("WALK %s kind=%s frames=%d start=%s end=%s blocked=%d left_ground=%d landings=%d max_eye_rise=%.4f max_feet_rise=%.4f max_roll=%.6f timeout=%s" % [
			_leg, _leg_kind, _leg_frames, _leg_start, _feet(), _leg_blocked, _leg_left_ground,
			_leg_landings, _leg_eye_rise, _leg_feet_rise, _leg_roll, _leg_timed_out])


# Sends one mouse motion turning the view by `diff` (radians, positive left), at most
# `_TURN_MAX_DEG`: positive x turns right, so the pixels are the negative of the degrees.
func _turn_by(diff: float) -> void:
	var degrees: float = clampf(rad_to_deg(diff), -_TURN_MAX_DEG, _TURN_MAX_DEG)
	if absf(degrees) < 0.001:
		return
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	motion.relative = Vector2(-degrees / _degrees_per_pixel, 0.0)
	motion.position = get_viewport().get_visible_rect().size * 0.5
	Input.parse_input_event(motion)


# Presses or lets go of W (`move` forward, bound by physical key) when it changes.
func _hold_forward(down: bool) -> void:
	if down == _forward_held:
		return
	_forward_held = down
	var key: InputEventKey = InputEventKey.new()
	key.keycode = KEY_W
	key.physical_keycode = KEY_W
	key.pressed = down
	Input.parse_input_event(key)


func _feet() -> Vector3:
	return _movement.call(&"feet")


func _facing() -> float:
	return float(_movement.call(&"facing"))


# The yaw that looks along `d` (yaw 0 looks along -Z, positive turns left).
func _yaw_toward(d: Vector3) -> float:
	return atan2(-d.x, -d.z)


# The wrapped turn from the party's facing to `yaw`, in (-pi, pi].
func _yaw_diff(yaw: float) -> float:
	return wrapf(yaw - _facing(), -PI, PI)


func _read_knobs() -> void:
	var view: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_VIEW_FILE))["knobs"]
	var tuning: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_TUNING_FILE))["knobs"]
	_eye_height = float(view["eye_height"])
	_body_radius = float(tuning["body_radius"])
	var sens: float = 1.0
	var options: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_INPUT_OPTIONS_FILE))
	for row: Dictionary in options["rows"]:
		if row["id"] == _SENS_OPTION:
			sens = float(row["default_number"])
	_degrees_per_pixel = float(tuning["mouse_degrees"]) * sens


func _save_view(file_name: String) -> void:
	_save(file_name, get_viewport().get_texture().get_image(), _frame)


# Saves `image`, taken on `frame`, and prints a SHOT line. The pose and lift printed are this
# frame's; a kept image from an earlier frame (`live` false) prints that frame's FRAME line instead.
func _save(file_name: String, image: Image, frame: int, live: bool = true) -> void:
	var path: String = _shot_dir().path_join(file_name)
	var saved: int = image.save_png(path)
	var black: bool = _is_black(image)
	if black:
		_black_shots.append(file_name)
	if not live:
		print("SHOT %s %s frame=%d leg=%s image=%dx%d black=%s readings: the FRAME %d line" % [path,
				error_string(saved), frame, _leg, image.get_width(), image.get_height(), black, frame])
		return
	var view: Transform3D = _camera.global_transform
	var w: int = image.get_width() - 1
	var h: int = image.get_height() - 1
	print("SHOT %s %s frame=%d leg=%s image=%dx%d black=%s feet=%s eye=%s yaw_deg=%.2f pitch_deg=%.2f roll=%.6f lift=%.4f fov=%.1f near=%.2f TL=%s TR=%s BL=%s BR=%s centre=%s"
			% [path, error_string(saved), frame, _leg, image.get_width(), image.get_height(), black,
			_feet(), view.origin, rad_to_deg(_facing()), rad_to_deg(float(_movement.call(&"tilt"))),
			view.basis.x.y, _last_lift, _camera.fov, _camera.near,
			image.get_pixel(0, 0).to_html(false), image.get_pixel(w, 0).to_html(false),
			image.get_pixel(0, h).to_html(false), image.get_pixel(w, h).to_html(false),
			image.get_pixel(w / 2, h / 2).to_html(false)])


func _source_without_title() -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [BootStages.DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var modes: Dictionary = JSON.parse_string(memory.read_text(_MODES_FILE))
	var kept: Array = []
	for row: Dictionary in modes["rows"]:
		if row["mode_id"] != "title":
			kept.append(row)
	modes["rows"] = kept
	memory.put(_MODES_FILE, JSON.stringify(modes))
	return memory


func _is_black(image: Image) -> bool:
	for gx: int in _GRID:
		for gy: int in _GRID:
			var x: int = int((gx + 0.5) * image.get_width() / _GRID)
			var y: int = int((gy + 0.5) * image.get_height() / _GRID)
			var pixel: Color = image.get_pixel(x, y)
			if maxf(pixel.r, maxf(pixel.g, pixel.b)) >= _BLACK:
				return false
	return true


func _shot_dir() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shot-dir="):
			return arg.trim_prefix("--shot-dir=")
	return "user://"
