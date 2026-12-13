# PROTOTYPE - NOT FOR PRODUCTION
# The fit pass: route C's model at three detail levels (model/needlejaw_c1|c2|c3.glb, made by
# tools/fit_variants.py) in the same corridor and court, moved by procedural animation instead of
# the service's dog walk:
#   walk: each foot is planted on the ground and held there (it cannot slide) until its turn in a
#         diagonal-pair gait comes; it then swings low and outward to its next planted spot. Two-bone
#         IK (shoulder or hip, elbow or knee, wrist or ankle; worked out in this file) bends each leg
#         to reach its foot, elbows and knees pushed out to the side. The trunk swings in an S-curve
#         (shoulders one way, hips the other), the neck turns against it so the head stays steady,
#         the tail swings on and drags low.
#   warning and bite: a few held key poses with snappy changes between them (crouch, rear back
#         with the jaw open wide and hold, a 3-frame lunge, the jaw snapping shut in 2 frames, hold,
#         recover). Only the neck base, head, jaw, chest and the body's place move; the feet stay
#         planted and the legs bend to stay on them.
#   idle: breathing, a small head turn that snaps and holds.
#   stepped mode (part stepclip): the pose and the body's place are sampled about POSE_RATE times a
#         second with a slight seeded stutter and held between samples; the camera stays smooth.
#   texture check (part skincheck): stills for comparing skins (--skin <png>, --mips 0).
# The base main.gd provides the place (corridor, court, sun, torch); this file only adds.
# Run (from the repository root, see README.md):
#   timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" godot --path prototypes/creature-route-spike \
#     --rendering-driver opengl3 --rendering-method gl_compatibility res://fit.tscn -- \
#     --variant c1 --part detail|clip|strip|poses|stepclip|skincheck --out <scratch dir>
extends "res://main.gd"

# ---- the gait
const STRIDE := 0.28          # metres the body moves in one full cycle
const DUTY := 0.66            # share of the cycle a foot is on the ground
const WALK_V := 0.40          # metres a second
const LIFT_F := 0.050         # how high the front feet lift
const LIFT_H := 0.045
const SWING_OUT := 0.035      # the swinging foot arcs this far outward
const SPRAWL_F := 0.045       # feet set this much farther out than the model's own stance
const SPRAWL_H := 0.045
const TOE_OUT := 12.0         # degrees the feet turn out
const BODY_DROP := 0.035      # the body carried this much lower than the model stands (legs bent, sprawled)
const SPINE_AMP := 11.0       # degrees the shoulders and hips turn each way in the S-curve
const TAIL_AMP := 8.0         # degrees per tail joint
const TAIL_DRAG := -4.5       # degrees per tail joint (minus lowers the tail)
const BOB := 0.006
const JAW_REST := -8.0        # degrees: shuts the model's slightly open mouth at rest (moody skins only)
# phase offsets: diagonal pairs (left front with right hind, then right front with left hind),
# the hind foot of a pair a little after its front
const PHASE := {"LF": 0.0, "RH": 0.06, "RF": 0.5, "LH": 0.56}

# ---- the warning and bite: key poses (t in seconds from the start of the warning)
# drop: body lower (m); back: body moved back (m, minus forward); pitch: body pitch (deg, plus noses down);
# chest, neck0, neck1, head: pitch (deg, minus lifts); jaw: lower jaw open (deg); tail: tail lift (deg each)
const P_STAND := {"drop": 0.0, "back": 0.0, "pitch": 0.0, "chest": 0.0, "neck0": 0.0, "neck1": 0.0, "head": 0.0, "jaw": 0.0, "tail": 0.0, "turn": 0.0}
const P_CROUCH := {"drop": 0.035, "back": 0.025, "pitch": 3.0, "chest": 2.0, "neck0": 10.0, "neck1": 3.0, "head": -6.0, "jaw": 4.0, "tail": 0.0, "turn": 6.0}
const P_REAR := {"drop": 0.02, "back": 0.045, "pitch": -2.0, "chest": -7.0, "neck0": -27.0, "neck1": -5.0, "head": 27.0, "jaw": 40.0, "tail": 2.5, "turn": 14.0}
const P_LUNGE := {"drop": 0.03, "back": -0.06, "pitch": 2.0, "chest": 2.0, "neck0": 0.0, "neck1": 0.0, "head": -18.0, "jaw": 40.0, "tail": -1.0, "turn": 30.0}
const P_SNAP := {"drop": 0.032, "back": -0.065, "pitch": 2.5, "chest": 2.0, "neck0": 1.0, "neck1": 0.0, "head": -16.0, "jaw": 0.0, "tail": -1.0, "turn": 30.0}
const P_AFTER := {"drop": 0.0, "back": 0.0, "pitch": 0.0, "chest": 0.0, "neck0": 0.0, "neck1": 0.0, "head": 0.0, "jaw": 0.0, "tail": 0.0, "turn": 24.0}
# [time, pose, how it is reached: "ease" (in and out), "out" (fast start), "lin"]
const WARN_KEYS := [
	[0.00, "STAND", "lin"],
	[0.22, "CROUCH", "ease"],
	[0.45, "REAR", "out"],
	[1.65, "REAR", "lin"],          # held
	[1.75, "LUNGE", "in"],          # 3 frames
	[1.82, "SNAP", "lin"],          # 2 frames
	[1.95, "SNAP", "lin"],          # held 4 frames
	[2.55, "AFTER", "out"],
]
const WARN_HELD := 1.0         # a time inside the held warning pose (for stills)
const BITE_SNAP := 1.82        # the jaw just shut

var variant := "c1"
var fx := {}                   # the fitted creature's nodes and rig data
var sk: Skeleton3D
var bi := {}                   # bone name -> index
var par: Array = []
var rest_p: Array = []         # local rest translation
var rest_g: Array = []         # global rest place (skeleton space)
var order: Array = []
var lq: Array = []
var lp: Array = []
var gt: Array = []
var legs: Array = []
var walk_from := Vector3.ZERO
var walk_yaw := 0.0
var ik_err := 0.0


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i].begins_with("--"):
			var v := "1"
			if i + 1 < a.size() and not a[i + 1].begins_with("--"):
				v = a[i + 1]
			args[a[i].substr(2)] = v
	_pose_args()
	out_dir = args.get("out", "")
	variant = args.get("variant", "c1")
	route = "c"
	if out_dir != "":
		DirAccess.make_dir_recursive_absolute(out_dir)
	var feet_image := Image.create(16, 2, false, Image.FORMAT_RGBAF)
	var feet_tex := ImageTexture.create_from_image(feet_image)
	RenderingServer.global_shader_parameter_add("haze_colour", RenderingServer.GLOBAL_VAR_TYPE_VEC3, HAZE_DAY)
	RenderingServer.global_shader_parameter_add("haze_far", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, HAZE_FAR)
	RenderingServer.global_shader_parameter_add("mover_feet", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, feet_tex)
	RenderingServer.global_shader_parameter_add("mover_count", RenderingServer.GLOBAL_VAR_TYPE_INT, 0)
	RenderingServer.global_shader_parameter_add("patch_on", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	RenderingServer.global_shader_parameter_add("patch_reach_h", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.5)
	RenderingServer.global_shader_parameter_add("skirt_c", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, -100, 0, 0))
	RenderingServer.global_shader_parameter_add("skirt_ax", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(1, 0, 1, 1))
	RenderingServer.global_shader_parameter_add("skirt_inner", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.3)
	RenderingServer.set_default_clear_color(Color(HAZE_FAR_RGB.x, HAZE_FAR_RGB.y, HAZE_FAR_RGB.z))
	for n in ["paving", "dressed", "earth", "moss", "rubble"]:
		tex[n] = _tex("res://textures/%s.png" % n)
	tex["sky"] = _tex("res://textures/sky.jpg", false)
	_viewport()
	_sun()
	_world()
	cam = Camera3D.new()
	cam.fov = VIEW_FOV
	cam.near = 0.05
	cam.far = 900.0
	world.add_child(cam)
	cam.make_current()
	torch = _omni(Vector3.ZERO, 1.0, 10.0, TORCH_RGB)
	_make_fit("res://model/needlejaw_%s.glb" % variant)
	_make_blob()
	var part: String = args.get("part", "detail")
	print("renderer ", RenderingServer.get_current_rendering_method(), " | variant ", variant, " | part ", part)
	if part == "detail":
		await _part_detail()
	elif part == "clip":
		await _part_fitclip()
	elif part == "strip":
		await _part_strip()
	elif part == "poses":
		await _part_poses()
	elif part == "stepclip":
		await _part_stepclip()
	elif part == "skincheck":
		await _part_skincheck()
	print("done")
	get_tree().quit()


# ---------------------------------------------------------------- the creature and its rig
func _make_fit(glb: String) -> void:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(glb), st) != OK:
		push_error("could not read " + glb)
	var root: Node3D = doc.generate_scene(st)
	world.add_child(root)
	sk = root.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = root.find_children("*", "MeshInstance3D", true, false)[0]
	for old in root.find_children("*", "AnimationPlayer", true, false):
		old.queue_free()
	var src := mi.get_active_material(0) as BaseMaterial3D
	var img: Image = src.albedo_texture.get_image()
	img.decompress()
	img.convert(Image.FORMAT_RGB8)
	# --skin <png>: draw a repainted skin on the same UVs instead of the GLB's own texture
	if args.get("skin", "") != "":
		img = Image.load_from_file(args["skin"])
		img.convert(Image.FORMAT_RGB8)
	# --mips 0: no mipmaps (to see whether mip filtering is what smears the skin)
	if args.get("mips", "1") != "0":
		img.generate_mipmaps()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/char_lit.gdshader")
	m.set_shader_parameter("skin_tex", ImageTexture.create_from_image(img))
	# soft wrap light, as the world's surfaces read: no highlight, a broad soft turn into shade
	m.set_shader_parameter("sun_wrap", 0.6)
	m.set_shader_parameter("torch_wrap", 0.65)
	m.set_shader_parameter("under_keep", 0.7)
	m.set_shader_parameter("skin_gain", 1.08)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var caster: MeshInstance3D = mi.duplicate()
	mi.get_parent().add_child(caster)
	var cm := ShaderMaterial.new()
	cm.shader = load("res://shaders/char_shadow_grow.gdshader")
	cm.set_shader_parameter("grow", CASTER_GROW)
	caster.material_override = cm
	caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	cr = {"root": root, "skel": sk, "mesh": mi, "mat": m, "tris": mi.mesh.get_faces().size() / 3, "tex": img.get_width()}
	_rig_init()
	print("creature %s: %d triangles, texture %d px, %d joints; skeleton in creature space %s" % [glb, cr["tris"],
		cr["tex"], sk.get_bone_count(), str(root.global_transform.affine_inverse() * sk.global_transform)])


func _rig_init() -> void:
	var n := sk.get_bone_count()
	par.resize(n)
	rest_p.resize(n)
	rest_g.resize(n)
	lq.resize(n)
	lp.resize(n)
	gt.resize(n)
	var depth := []
	for b in n:
		bi[sk.get_bone_name(b)] = b
		par[b] = sk.get_bone_parent(b)
		var r := sk.get_bone_rest(b)
		rest_p[b] = r.origin
		if not r.basis.is_equal_approx(Basis.IDENTITY):
			push_warning("bone %s has a turned rest; the rig math expects none" % sk.get_bone_name(b))
		var d := 0
		var p: int = par[b]
		while p >= 0:
			d += 1
			p = par[p]
		depth.append(d)
	order = range(n)
	order.sort_custom(func(x, y): return depth[x] < depth[y])
	for b in order:
		rest_g[b] = (rest_g[par[b]] if par[b] >= 0 else Vector3.ZERO) + rest_p[b]
	var defs := [["LF", "clavicle.L", "frontLwr.L", "frontLeg.L_03", 1.0, true],
		["RF", "clavicle.R", "frontLwr.R", "frontLeg.R_03", -1.0, true],
		["LH", "rearLeg.L_01", "rearLwr.L", "rearHorselink.L", 1.0, false],
		["RH", "rearLeg.R_01", "rearLwr.R", "rearHorselink.R", -1.0, false]]
	# the stance: both sides made even (the model stands a little crooked), then set wider
	var ex := {true: 0.0, false: 0.0}
	var ez := {true: 0.0, false: 0.0}
	var ey := {true: 0.0, false: 0.0}
	# the skeleton sits above the creature's origin (the service's floor offset): heights above the
	# ground are rest heights plus that
	var y0: float = ((cr["root"] as Node3D).global_transform.affine_inverse() * sk.global_transform).origin.y
	for dd in defs:
		var e: Vector3 = rest_g[bi[dd[3]]] + Vector3(0, y0, 0)
		ex[dd[5]] += absf(e.x) * 0.5
		ez[dd[5]] += e.z * 0.5
		ey[dd[5]] += e.y * 0.5
	for dd in defs:
		var front: bool = dd[5]
		# the front feet are set under the shoulders (the model's stand puts them a little back,
		# which leaves the legs short of reach at the back of a step)
		var sz: float = ez[front]
		if front:
			sz = 0.5 * (rest_g[bi["clavicle.L"]].z + rest_g[bi["clavicle.R"]].z)
		var spot := Vector3(dd[4] * (ex[front] + (SPRAWL_F if front else SPRAWL_H)), 0.0, sz)
		legs.append({"name": dd[0], "up": bi[dd[1]], "mid": bi[dd[2]], "end": bi[dd[3]], "side": dd[4], "front": front,
			"spot": spot, "end_h": ey[front], "phase": PHASE[dd[0]], "girdle": bi["chest"] if front else bi["hips"]})


func _reset_pose() -> void:
	for b in sk.get_bone_count():
		lq[b] = Quaternion.IDENTITY
		lp[b] = rest_p[b]


func _fk() -> void:
	for b in order:
		var local := Transform3D(Basis(lq[b]), lp[b])
		gt[b] = gt[par[b]] * local if par[b] >= 0 else local


func _apply() -> void:
	for b in sk.get_bone_count():
		sk.set_bone_pose_rotation(b, lq[b])
		sk.set_bone_pose_position(b, lp[b])


func _rot(b: String, pitch_deg: float, yaw_deg := 0.0) -> void:
	var i: int = bi[b]
	lq[i] = Quaternion(Vector3.UP, deg_to_rad(yaw_deg)) * Quaternion(Vector3.RIGHT, deg_to_rad(pitch_deg)) * lq[i]


# Two-bone IK in skeleton space: bends up and mid so the end joint reaches target, the middle
# joint pushed toward pole; the end bone takes foot_basis (skeleton space). Returns the reach
# shortfall in metres (0 when the target is within reach).
func _ik(up: int, mid: int, end: int, target: Vector3, pole: Vector3, foot_basis: Basis) -> float:
	var A: Vector3 = gt[up].origin
	var pa: Basis = gt[par[up]].basis.orthonormalized()
	var o1: Vector3 = rest_p[mid]
	var o2: Vector3 = rest_p[end]
	var l1 := o1.length()
	var l2 := o2.length()
	var to := target - A
	var want := to.length()
	var d := clampf(want, absf(l1 - l2) + 0.002, (l1 + l2) * 0.998)
	var u := to.normalized()
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var h := sqrt(maxf(l1 * l1 - a * a, 0.0))
	var v := (pole - u * pole.dot(u)).normalized()
	var M := A + u * a + v * h
	var E := A + u * d
	var g1 := Basis(Quaternion((pa * o1).normalized(), (M - A).normalized())) * pa
	lq[up] = (pa.inverse() * g1).get_rotation_quaternion()
	var g2 := Basis(Quaternion((g1 * o2).normalized(), (E - M).normalized())) * g1
	lq[mid] = (g1.inverse() * g2).get_rotation_quaternion()
	lq[end] = (g2.inverse() * foot_basis).get_rotation_quaternion()
	return maxf(want - d, 0.0)


func _ease_k(x: float, kind: String) -> float:
	x = clampf(x, 0.0, 1.0)
	if kind == "ease":
		return x * x * (3.0 - 2.0 * x)
	if kind == "out":
		return 1.0 - pow(1.0 - x, 3.0)
	if kind == "in":
		return x * x
	return x


func _pose_named(n: String) -> Dictionary:
	return {"STAND": P_STAND, "CROUCH": P_CROUCH, "REAR": P_REAR, "LUNGE": P_LUNGE, "SNAP": P_SNAP, "AFTER": P_AFTER}[n]


# The warning and bite at time t (seconds from its start): the key poses, blended.
func _warn_pose(t: float) -> Dictionary:
	if t <= 0.0:
		return P_STAND.duplicate()
	for k in range(1, WARN_KEYS.size()):
		var k1: Array = WARN_KEYS[k]
		if t <= k1[0]:
			var k0: Array = WARN_KEYS[k - 1]
			var x := _ease_k((t - k0[0]) / (k1[0] - k0[0]), k1[2])
			var a: Dictionary = _pose_named(k0[1])
			var b: Dictionary = _pose_named(k1[1])
			var out := {}
			for key in a:
				out[key] = lerpf(a[key], b[key], x)
			return out
	return P_AFTER.duplicate()     # it stays turned to the party


func _warn_len() -> float:
	return WARN_KEYS[WARN_KEYS.size() - 1][0]


# ---- the gait: where foot k is (world) when the body has gone s metres along the path
func _path_pos(s: float) -> Vector3:
	return walk_from + Vector3(sin(walk_yaw), 0, cos(walk_yaw)) * s


func _plant(leg: Dictionary, n: int) -> Vector3:
	var sc: float = (float(n) + DUTY * 0.5 - leg["phase"]) * STRIDE
	return _path_pos(sc) + Basis(Vector3.UP, walk_yaw) * leg["spot"]


# Returns [world place of the foot's ground point, lift (m), swing share 0..1 or -1 in stance]
func _foot_at(leg: Dictionary, s: float) -> Array:
	var ph: float = s / STRIDE + leg["phase"]
	var n := int(floor(ph))
	var f := ph - n
	if f < DUTY:
		return [_plant(leg, n), 0.0, -1.0]
	var t := (f - DUTY) / (1.0 - DUTY)
	var a := _plant(leg, n)
	var b := _plant(leg, n + 1)
	var e := t * t * (3.0 - 2.0 * t)
	var p := a.lerp(b, e)
	var out_dir := Basis(Vector3.UP, walk_yaw) * Vector3(leg["side"], 0, 0)
	p += out_dir * SWING_OUT * sin(PI * t)
	var lift: float = (LIFT_F if leg["front"] else LIFT_H) * sin(PI * pow(t, 0.8))
	return [p, lift, t]


# Poses the creature. action: walk (s = metres along the path), idle (t), warn (t from its start).
func _pose_fit(action: String, t: float, s: float) -> void:
	_reset_pose()
	var pz := P_STAND.duplicate()
	var theta := 0.0
	var walking := action == "walk"
	if action == "warn":
		pz = _warn_pose(t)
	var br := sin(TAU * t / BREATH) if not walking else 0.0
	# the body's place and pitch (the root bone carries the whole body)
	var root: int = bi["root"]
	var drop: float = BODY_DROP + pz["drop"] + 0.004 * br
	var sway := 0.0
	if walking:
		theta = TAU * fposmod(s / STRIDE + PHASE["LF"], 1.0)
		drop += BOB * cos(2.0 * theta)
		sway = 0.008 * sin(theta)
	lp[root] = rest_p[root] + Vector3(sway, -drop, -pz["back"])
	lq[root] = Quaternion(Vector3.UP, deg_to_rad(pz["turn"] * 0.3)) * Quaternion(Vector3.RIGHT, deg_to_rad(pz["pitch"]))
	# the S-curve: hips turn one way, the shoulders the other (diagonal pair forward)
	var ps := 0.0
	var cs := 0.0
	if walking:
		ps = SPINE_AMP * cos(theta)
		cs = -SPINE_AMP * cos(theta)
	_rot("hips", 0.0, ps)
	_rot("spine2", 0.0, (cs - ps) * 0.55)
	_rot("spine_03", -0.6 * br, (cs - ps) * 0.45)
	_rot("chest", pz["chest"] - 0.8 * br, 0.0)
	# neck: turned against the shoulders so the head keeps its line; the warning lifts at its base
	var look := 0.0
	if action == "idle":
		look = _idle_look(t)
	_rot("neck_01", pz["neck0"] + 0.8 * br, -cs * 0.55 + pz["turn"] * 0.7)
	_rot("neck1", pz["neck1"], -cs * 0.30)
	_rot("neck2", 0.0, -cs * 0.15 + look * 0.4)
	_rot("head", pz["head"] - 0.25 * pz["jaw"] - 0.5 * br, look * 0.6)
	# the model's mouth sits about 6 to 9 degrees open; JAW_REST shuts it at rest and the warning's full gape
	# (jaw 40) still opens to the same angle as before
	var jaw_rest := JAW_REST if variant.begins_with("c2_moody") else 0.0
	_rot("jaw_01", jaw_rest * (1.0 - pz["jaw"] / 40.0) + pz["jaw"] * 0.75, 0.0)
	# the tail: drags low, swings on from the hips (a wave running down it)
	var tails := ["tail1", "tail2", "tail3", "tail4", "tail_05", "tail_06"]
	for k in tails.size():
		var sw := 0.0
		if walking:
			sw = TAIL_AMP * cos(theta - 0.55 * (k + 1)) * (0.6 + 0.15 * k)
		_rot(tails[k], TAIL_DRAG + pz["tail"], -ps * (0.5 if k == 0 else 0.0) + sw)
	_fk()
	# the head held steady: take out the sideways drift the trunk's swing gives it
	if walking:
		var hd: Vector3 = gt[bi["head"]].origin
		var nk: Vector3 = gt[bi["neck_01"]].origin
		var drift: float = hd.x - rest_g[bi["head"]].x
		var reach := Vector2(hd.x - nk.x, hd.z - nk.z).length()
		var i: int = bi["neck_01"]
		lq[i] = Quaternion(Vector3.UP, atan2(-drift, maxf(reach, 0.05))) * lq[i]
		_fk()
	# the legs
	var xf: Transform3D = sk.global_transform.affine_inverse()
	ik_err = 0.0
	for leg in legs:
		var ground: Vector3
		var lift := 0.0
		var swing := -1.0
		if walking:
			var fa := _foot_at(leg, s)
			ground = fa[0]
			lift = fa[1]
			swing = fa[2]
		else:
			ground = (cr["root"] as Node3D).global_transform * leg["spot"]
		var target: Vector3 = xf * ground + Vector3(0, leg["end_h"] + lift, 0)
		var g: Basis = gt[leg["girdle"]].basis.orthonormalized()
		var side: float = leg["side"]
		var pole_local := Vector3(side * 1.0, 0.25, -0.75) if leg["front"] else Vector3(side * 1.0, 0.25, 0.85)
		var fb := Basis(Vector3.UP, deg_to_rad(side * TOE_OUT))
		if swing >= 0.0:
			fb = fb * Basis(Vector3.RIGHT, deg_to_rad(14.0 * sin(PI * swing)))
		ik_err = maxf(ik_err, _ik(leg["up"], leg["mid"], leg["end"], target, g * pole_local, fb))
	_fk()
	_apply()


func _idle_look(t: float) -> float:
	# a small head turn: it snaps to a side, holds, comes back (degrees)
	var keys := [[0.0, 0.0], [0.7, 0.0], [0.9, 9.0], [2.3, 9.0], [2.5, -5.0], [3.6, -5.0], [3.8, 0.0], [4.6, 0.0]]
	var tt := fmod(t, 4.6)
	for k in range(1, keys.size()):
		if tt <= keys[k][0]:
			var x := _ease_k((tt - keys[k - 1][0]) / (keys[k][0] - keys[k - 1][0]), "out")
			return lerpf(keys[k - 1][1], keys[k][1], x)
	return 0.0


# ---------------------------------------------------------------- placing and lighting it each frame
func _put_fit(pos: Vector3, yaw_deg: float, action: String, t: float, s := 0.0) -> void:
	cr_pos = pos
	cr_yaw = deg_to_rad(yaw_deg)
	cr_action = action
	cr_t = t
	var at := pos
	var room := _room(at + Vector3(0, 0.05, 0))
	var sh := _bake(at, Vector3.UP, 0.0)
	var sun_add := (sun_bake - SHADE_BAKE) if room == "" else 0.0
	var in_sun := 0.0
	if room == "":
		in_sun = _s(at + Vector3(0, 0.3, 0), Vector3.UP)
	var hz := _haze_at_air(at + Vector3(0, 0.3, 0))
	var mat: ShaderMaterial = cr["mat"]
	mat.set_shader_parameter("shade_light", Vector3(sh.r, sh.g, sh.b))
	mat.set_shader_parameter("sun_light", Vector3(sun_add * 1.04, sun_add, sun_add * 0.92))
	var root: Node3D = cr["root"]
	root.position = at
	root.rotation = Vector3(0, cr_yaw, 0)
	_pose_fit(action, t, s)
	(cr["mesh"] as MeshInstance3D).set_instance_shader_parameter("haze_colour", hz)
	var blob: MeshInstance3D = cr["blob"]
	blob.position = at + Vector3(0, 0.012, 0)
	blob.rotation = Vector3(0, cr_yaw, 0)
	(cr["blob_mat"] as ShaderMaterial).set_shader_parameter("strength", 0.35 * (1.0 - 0.8 * in_sun))


# A walking creature's place: the path start and facing are set, s metres along it.
func _put_walk(from: Vector3, yaw_deg: float, s: float) -> void:
	walk_from = from
	walk_yaw = deg_to_rad(yaw_deg)
	_put_fit(_path_pos(s), yaw_deg, "walk", 0.0, s)


func _save(name: String) -> void:
	var im := _world_image()
	im.save_png(out_dir.path_join(name + ".png"))


# ---------------------------------------------------------------- the detail sheet's three set-ups
func _part_detail() -> void:
	# side on at 2 m under the torch (corridor)
	_look(Vector3(6.0, 1.6, -1.3), Vector3(6.0, 0.3, 0.7), 1.0)
	_put_fit(Vector3(6.0, 0, 0.7), -90.0, "idle", 0.4)
	await _draw()
	await _draw()
	_save("%s_1_side_2m_torch" % variant)
	# three-quarter at 4 m in the sun (court)
	_look(Vector3(-3.8, 1.6, -0.6), Vector3(-6.8, 0.3, -3.2), 0.0)
	_put_fit(Vector3(-7.0, 0, -3.0), 8.0, "idle", 0.4)
	await _draw()
	await _draw()
	_save("%s_2_threequarter_4m_sun" % variant)
	# 8 m in the court, mid-stride
	_look(Vector3(-2.0, 1.6, 0.0), Vector3(-9.0, 0.3, -4.0), 0.0)
	_put_walk(Vector3(-9.0, 0, -4.0) - Vector3(sin(deg_to_rad(130.0)), 0, cos(deg_to_rad(130.0))) * 0.2, 130.0, 0.2)
	await _draw()
	await _draw()
	_save("%s_3_court_8m" % variant)
	print("detail stills of ", variant, " | ik shortfall %.3f m" % ik_err)


# ---------------------------------------------------------------- the clip
# 0 to 4 s: the court, side on, walking; 4 to 7 s: the court, three-quarter, walking on;
# 7 to 13 s: the corridor, facing the party at 2.5 m: idle, warning (held), bite, recover, idle.
const COURT_FROM := Vector3(-10.4, 0, -4.2)
const COURT_YAW := 90.0       # walking toward +x
const SHOT_A := 4.0
const SHOT_B := 7.0
const CLIP_END := 13.0
const COR_AT := Vector3(6.5, 0, 0.2)
const COR_EYE := Vector3(9.0, 1.6, 0.0)
const WARN_START := 1.1       # seconds into the corridor shot


func _cor_yaw() -> float:
	var to_eye := rad_to_deg(atan2(COR_EYE.x - COR_AT.x, COR_EYE.z - COR_AT.z))
	return to_eye - 40.0     # turned off the party so the long jaw reads; it turns to the party as it strikes


# t: the clip's time (the camera, always smooth); tp: the time the creature's pose is taken at (the
# held sample's time in the stepped mode, t otherwise). The body's place across the ground is taken
# at tp too, so a held pose holds its feet on their spots.
func _fit_clip_at(t: float, tp := -1.0) -> void:
	if tp < 0.0:
		tp = t
	if t < SHOT_B:
		_put_walk(COURT_FROM, COURT_YAW, tp * WALK_V)
		var c := _path_pos(t * WALK_V)     # the camera follows the smooth place, not the held one
		if t < SHOT_A:
			# side on, 2.4 m, the eye at the party's height, panning a little with it
			var mid := COURT_FROM + Vector3(0.8, 0, 0)
			var look_at := Vector3(lerpf(mid.x, c.x, 0.7), 0.25, c.z)
			_look(Vector3(look_at.x, 1.6, c.z + 2.4), look_at, 0.0)
		else:
			# three-quarter from ahead and to the side, about 2.6 m from where it passes
			var eye := COURT_FROM + Vector3(3.3, 1.6, 1.9)
			_look(eye, Vector3(c.x + 0.1, 0.25, c.z), 0.0)
	else:
		var tc := tp - SHOT_B
		if tc < WARN_START:
			_put_fit(COR_AT, _cor_yaw(), "idle", tc + 0.3)
		elif tc < WARN_START + _warn_len():
			_put_fit(COR_AT, _cor_yaw(), "warn", tc - WARN_START)
		else:
			_put_fit(COR_AT, _cor_yaw(), "warn", tc - WARN_START)   # stays turned to the party, breathing
		_look(COR_EYE, Vector3(COR_AT.x + 0.2, 0.42, COR_AT.z * 0.6), 1.0)


func _part_fitclip() -> void:
	var n := int(round(CLIP_END * FPS))
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("frames_fit"))
	var worst := 0.0
	for i in n:
		_fit_clip_at(i * DT)
		await _draw()
		worst = maxf(worst, ik_err)
		if ik_err > 0.008:
			print("  frame %d (%s %.2f): ik shortfall %.3f m" % [i, cr_action, cr_t, ik_err])
		_world_image().save_png(out_dir.path_join("frames_fit/f_%04d.png" % i))
		if i % 30 == 0:
			print("frame %d of %d, %s %.2f, ik shortfall %.3f m" % [i, n, cr_action, cr_t, ik_err])
	print("clip frames ", n, " worst ik shortfall %.3f m" % worst)


# ---------------------------------------------------------------- the texture check (texture pass)
# 2 m side on under the torch (the detail sheet's first set-up), 8 m side on in the sunlit court,
# and the head at 1.2 m under the torch. Run once per skin (--skin, --mips 0) into its own folder.
func _part_skincheck() -> void:
	_look(Vector3(6.0, 1.6, -1.3), Vector3(6.0, 0.3, 0.7), 1.0)
	_put_fit(Vector3(6.0, 0, 0.7), -90.0, "idle", 0.4)
	await _draw()
	await _draw()
	_save("skin_1_side_2m_torch")
	# 8 m in the court, in the sun, side on (the eye at the party's height)
	_put_fit(Vector3(-9.0, 0, -4.0), 150.0, "idle", 0.4)
	_look(Vector3(-2.0, 1.6, 0.0), Vector3(-9.0, 0.3, -4.0), 0.0)
	await _draw()
	await _draw()
	_save("skin_2_side_8m_sun")
	# the head close, under the torch
	_put_fit(Vector3(6.0, 0, 0.7), -90.0, "idle", 0.4)
	_look(Vector3(5.55, 1.05, -0.4), Vector3(5.55, 0.5, 0.7), 1.0)
	await _draw()
	await _draw()
	_save("skin_3_head_1m_torch")
	# 2 m three-quarter in the sun
	_look(Vector3(-5.6, 1.6, -1.6), Vector3(-6.9, 0.3, -3.2), 0.0)
	_put_fit(Vector3(-7.0, 0, -3.0), 100.0, "idle", 0.4)
	await _draw()
	await _draw()
	_save("skin_4_threequarter_2m_sun")


# ---------------------------------------------------------------- the stepped mode
# The owner: "low animation frame rate, with very slight stutter". The game and camera draw every
# frame; the creature's pose (every bone, the walk, breathing, jaw) AND its place on the ground are
# taken only at sample times and held between them. Samples come about POSE_RATE times a second;
# each held interval is the nominal one times (1 + a seeded random share within +-POSE_JITTER).
# Key poses (the warning's start, crouch, rear, end of the hold, lunge, snap, recover) are forced
# onto a sample, so the snap is never lost between two samples.
const POSE_RATE := 20.0       # pose samples a second; the owner's pick, 2026-12-13: "20 a second is good"
const POSE_JITTER := 0.0      # each held interval varies by up to this share either way (0: a plain even step)
const POSE_SEED := 6          # the stutter's random seed (fixed: the same stutter every run)
var pose_sched := PackedFloat64Array()
var pose_rate := POSE_RATE        # set from --pose_rate / --pose_jitter by _pose_args(); 0 or "smooth" = every frame
var pose_jitter := POSE_JITTER
var pose_smooth := false


# --pose_rate <n|smooth> and --pose_jitter <share>; absent keys keep the constants above.
func _pose_args() -> void:
	if args.has("pose_rate"):
		var r: String = args["pose_rate"]
		if r == "smooth" or float(r) <= 0.0:
			pose_smooth = true
		else:
			pose_rate = float(r)
	if args.has("pose_jitter"):
		pose_jitter = float(args["pose_jitter"])
	print("pose rate %s, jitter %.3f" % ["smooth (every frame)" if pose_smooth else str(pose_rate), pose_jitter])


# Sample times from 0 to end: a jittered step, with every time in keys made a sample. A key that
# falls very soon after a plain sample moves that sample onto the key instead (no blink-short holds).
func _make_schedule(end: float, keys: Array) -> PackedFloat64Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = POSE_SEED
	var nom := 1.0 / pose_rate
	var out := PackedFloat64Array([0.0])
	var is_key := [true]
	var ks := keys.duplicate()
	ks.sort()
	var ki := 0
	var last := 0.0
	while true:
		while ki < ks.size() and ks[ki] <= last + 1e-6:
			ki += 1
		var nxt := last + nom * (1.0 + rng.randf_range(-pose_jitter, pose_jitter))
		if ki < ks.size() and ks[ki] <= nxt + 1e-6:
			var k: float = ks[ki]
			var m := out.size() - 1
			if k - last < 0.6 * nom and m > 0 and not is_key[m]:
				if k - out[m - 1] < 1.5 * nom:
					out[m] = k             # drop the plain sample: one slightly longer hold
					is_key[m] = true
				else:
					out[m] = 0.5 * (out[m - 1] + k)   # share the gap evenly between two holds
					out.append(k)
					is_key.append(true)
			else:
				out.append(k)
				is_key.append(true)
			last = k
			ki += 1
			continue
		if nxt >= end:
			break
		out.append(nxt)
		is_key.append(false)
		last = nxt
	return out


# The held sample time for clip time t.
func _held(t: float) -> float:
	if pose_smooth:
		return t
	var i := pose_sched.bsearch(t + 1e-6, false)
	return pose_sched[maxi(i - 1, 0)]


func _clip_keys() -> Array:
	var keys := [SHOT_B, SHOT_B + WARN_START]   # the cut to the corridor, the warning's start
	for k in WARN_KEYS:
		keys.append(SHOT_B + WARN_START + float(k[0]))
	return keys


# Renders the clip twice per frame, with the same camera: frames_smooth (pose every frame) and
# frames_step (the stepped mode). --fps sets the output rate (60 shows the steps' timing exactly).
func _part_stepclip() -> void:
	var fps := float(args.get("fps", "60"))
	pose_sched = _make_schedule(CLIP_END, _clip_keys())
	var gaps := []
	for i in range(1, pose_sched.size()):
		gaps.append(pose_sched[i] - pose_sched[i - 1])
	var lo: float = gaps.min()
	var hi: float = gaps.max()
	var sum := 0.0
	for g in gaps:
		sum += g
	print("pose samples %d over %.1f s: mean interval %.4f s (%.2f a second), shortest %.4f, longest %.4f" % [
		pose_sched.size(), CLIP_END, sum / gaps.size(), gaps.size() / sum, lo, hi])
	for k in _clip_keys():
		print("  key %.3f on a sample: %s" % [k, str(absf(_held(k) - k) < 1e-5)])
	var only_step: bool = args.get("only", "") == "step"
	for d in ["frames_smooth", "frames_step"]:
		DirAccess.make_dir_recursive_absolute(out_dir.path_join(d))
	var n := int(round(CLIP_END * fps))
	var log := FileAccess.open(out_dir.path_join("held_times.txt"), FileAccess.WRITE)
	for i in n:
		var t := i / fps
		if not only_step:
			_fit_clip_at(t, t)
			await _draw()
			_world_image().save_png(out_dir.path_join("frames_smooth/f_%04d.png" % i))
		var tp := _held(t)
		_fit_clip_at(t, tp)
		await _draw()
		_world_image().save_png(out_dir.path_join("frames_step/f_%04d.png" % i))
		log.store_line("%d %.4f %.4f %s %.3f" % [i, t, tp, cr_action, ik_err])
		if i % 60 == 0:
			print("frame %d of %d, t %.2f held %.3f %s" % [i, n, t, tp, cr_action])
	log.close()
	print("stepped clip frames ", n)


# ---------------------------------------------------------------- the walk strip: 8 frames of one cycle, side on
func _part_strip() -> void:
	var view: String = args.get("view", "side")
	var from := Vector3(-10.0, 0, -4.0)
	var n := 8
	var cycle := STRIDE
	# also measure each planted foot's drift (the toe bone's world place while its foot is down)
	var toe := {"LF": bi["frontToe.L"], "RF": bi["frontToe.R"], "LH": bi["rearToe.L"], "RH": bi["rearToe.R"]}
	var first := {}
	var drift := 0.0
	var steps := 48
	var worst := 0.0
	var per := {}
	for k in steps:
		var s := 1.0 + cycle * k / steps
		_put_walk(from, 90.0, s)
		worst = maxf(worst, ik_err)
		for leg in legs:
			var fa := _foot_at(leg, s)
			var p: Vector3 = sk.global_transform * (gt[toe[leg["name"]]] as Transform3D).origin
			var key := "%s_%d" % [leg["name"], int(floor(s / STRIDE + leg["phase"]))]
			if fa[2] < 0.0:
				if first.has(key):
					var dd := Vector2(p.x - first[key].x, p.z - first[key].z).length()
					drift = maxf(drift, dd)
					per[leg["name"]] = maxf(per.get(leg["name"], 0.0), dd)
				else:
					first[key] = p
	print("planted toe drift (largest, metres): %.4f per leg %s, worst ik shortfall %.4f" % [drift, str(per), worst])
	for k in n:
		var s := 1.0 + cycle * k / n
		_put_walk(from, 90.0, s)
		var c := cr_pos
		if view == "top":
			_look(c + Vector3(0.0, 3.0, 0.01), c, 0.0)
		elif view == "front":
			_look(c + Vector3(2.6, 0.9, 0.0), c + Vector3(0, 0.3, 0), 0.0)
		else:
			_look(Vector3(c.x, 1.0, c.z + 2.4), Vector3(c.x, 0.3, c.z), 0.0)
		await _draw()
		await _draw()
		_save("strip_%s_%d" % [view, k])
	print("strip ", view, " | ik shortfall %.3f m" % ik_err)


# ---------------------------------------------------------------- key poses close up (to check them)
func _part_poses() -> void:
	var ts := [0.0, 0.22, 0.45, WARN_HELD, 1.70, 1.75, BITE_SNAP, 2.2]
	for k in ts.size():
		_put_fit(COR_AT, _cor_yaw(), "warn", ts[k])
		_look(COR_EYE, Vector3(COR_AT.x + 0.2, 0.42, COR_AT.z * 0.6), 1.0)
		await _draw()
		await _draw()
		_save("pose_front_%d" % k)
		# side on in the court (the corridor is too narrow for a side view of the whole animal)
		_put_fit(Vector3(-7.0, 0, -3.0), 90.0, "warn", ts[k])
		_look(Vector3(-6.8, 0.9, -0.4), Vector3(-6.8, 0.35, -3.0), 0.0)
		await _draw()
		await _draw()
		_save("pose_side_%d" % k)
