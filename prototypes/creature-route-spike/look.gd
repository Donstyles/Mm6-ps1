# PROTOTYPE - NOT FOR PRODUCTION
# The owner's look again, with the creature the owner picked: route C's C2 model with moody skin B
# (model/needlejaw_c2_moody_b.glb), moved in the stepped mode (fit.gd: POSE_RATE 20, POSE_JITTER 0,
# POSE_SEED 6). One continuous clip on a fixed clock, in the same court and corridor as the fit clip
# (copied from prototypes/owners-look-spike/), showing ADR-0002 condition 1 all together:
#   0.0 s   court, sun: it walks, side on (its sun shadow)
#   3.5 s   cut, court, sun, 2.3 m: warning move, then the strike (the jaw snaps at 5.62 s)
#   6.6 s   cut, corridor, torch, far: it walks in from the mouth; at 7.4 s a kindle bolt flies from
#           the party and bursts on it at 7.5 m in its full form (light, flame card, 6 chips), it flinches
#   8.8 s   cut, corridor, torch, 2.5 m: warning move (held), the strike; at 12.1 s a kindle hits it
#           in the dim form (light at 0.3, flame, dust, 10 chips); it flinches, rolls onto its side, dies
#  14.8 s   end
# The kindle's rules (light, cards, chips, dust, full or dim by formula 9) are the owner's look's
# (_kindle_final), copied; the bolt's flight before the burst is added here (the owner's look had none).
# The creature's pose and its place are stepped; the camera, the spell and the chips run every frame.
# Run (from the repository root, see README.md "Skin B look clip"):
#   timeout 1800 xvfb-run -a -s "-screen 0 1280x720x24" godot --path prototypes/creature-route-spike \
#     --rendering-driver opengl3 --rendering-method gl_compatibility res://look.tscn -- --out <scratch dir>
#   (--only_stills 1 draws just the four stills)
# Options: --pose_rate <n|smooth> --pose_jitter <share> (default 20, 0, the owner's pick; 0 or smooth = every frame),
#   --to <seconds> (stop early), --view_w <px> (render width, height stays 540).
# Smoothness comparison (README "Smoothness choice"): bash tools/make_smoothness_abc.sh
extends "res://fit.gd"

# ---- the kindle (copied from prototypes/owners-look-spike/main.gd)
const KINDLE_RGB := Color(1.0, 0.55, 0.22)
const KINDLE_RANGE := 6.0
const KINDLE_STRENGTH := 1.0
const KINDLE_FADE := 0.3
const LIGHT_RISE := 0.1
const DIM_SHARE := 0.3
const KINDLE_R := 2.5
const COVER_MAX := 0.25
const CARD_FADE := 0.12
const CHIP_N := 10
const CHIP_LIFE := 0.6
const DUST_PEAK := 0.5
const DUST_LIFE := 0.3
const DUST_FADE := 0.12
const DUST_RGB := Vector3(0.5, 0.48, 0.45)
# ---- added here
const BOLT_SPEED := 20.0      # metres a second, the bolt's flight from the party's hand
const BOLT_LIGHT := 0.6       # the flying bolt's light, as a share of the burst's
const RECOIL := 0.08          # metres the body hops back when struck

# ---- the clip's clock (seconds)
const L_WALK_END := 3.5
const L_SUN_WARN := 3.8
const L_COR_FAR := 6.6
const L_FAR_HIT := 7.4
const L_COR_NEAR := 8.8
const L_NEAR_WARN := 9.2
const L_NEAR_HIT := 12.1
const L_FALL := 12.45
const L_FALL_LEN := 0.6
const L_END := 14.8
const P2 := Vector3(-7.0, 0, -3.0)            # the court's strike, in the sun
const P2_EYE := Vector3(-5.3, 1.6, -1.5)
const FAR_FROM := Vector3(0.9, 0, -0.45)       # the corridor's far walk, just inside the mouth
const FAR_YAW := 65.0
const KINDLES := [[L_FAR_HIT, false], [L_NEAR_HIT, true]]   # impact time, telling (else solid)
const LOOK_STILLS := [[1, 10.2], [2, 5.58], [3, L_FAR_HIT + 0.02], [4, L_NEAR_HIT + 0.04], [5, 13.5]]

const P_FLINCH := {"drop": 0.045, "back": 0.05, "pitch": -5.0, "chest": -6.0, "neck0": -14.0, "neck1": -6.0, "head": 16.0, "jaw": 24.0, "tail": 4.0, "turn": -8.0}
const P_DEAD := {"drop": 0.07, "back": 0.0, "pitch": 4.0, "chest": 4.0, "neck0": 8.0, "neck1": 6.0, "head": 6.0, "jaw": 22.0, "tail": -3.0, "turn": 10.0}

var kl: OmniLight3D
var fire_card: MeshInstance3D
var dust_card: MeshInstance3D
var chips: Array = []
var chip_mat: ShaderMaterial
var dust_alpha_max := 0.8
var pose_over := {}
var pose_w := 0.0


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
	variant = args.get("variant", "c2_moody_b")
	route = "c"
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("frames"))
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("stills"))
	var feet_tex := ImageTexture.create_from_image(Image.create(16, 2, false, Image.FORMAT_RGBAF))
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
	var fl := Image.load_from_file(ProjectSettings.globalize_path("res://textures/flame.png"))
	fl.convert(Image.FORMAT_RGBA8)
	fl.generate_mipmaps()
	tex["flame"] = ImageTexture.create_from_image(fl)
	_viewport()
	if args.has("view_w"):
		sub.size = Vector2i(int(args["view_w"]), H)   # a narrower render (the camera keeps its height)
	_sun()
	_world()
	cam = Camera3D.new()
	cam.fov = VIEW_FOV
	cam.near = 0.05
	cam.far = 900.0
	world.add_child(cam)
	cam.make_current()
	torch = _omni(Vector3.ZERO, 1.0, 10.0, TORCH_RGB)
	kl = _omni(Vector3.ZERO, 0.0, KINDLE_RANGE, KINDLE_RGB)
	_make_fit("res://model/needlejaw_%s.glb" % variant)
	_make_blob()
	_make_cards()
	print("renderer ", RenderingServer.get_current_rendering_method(), " | variant ", variant)
	await _part_look()
	print("done")
	get_tree().quit()


# ---------------------------------------------------------------- the fight cards (as the owner's look)
func _make_cards() -> void:
	var dust := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var amax := 0.0
	for y in 64:
		for x in 64:
			var p := Vector2((x + 0.5) / 32.0 - 1.0, (y + 0.5) / 32.0 - 1.0)
			var lump := 0.5 + 0.25 * sin(p.x * 7.1 + p.y * 3.3) * sin(p.y * 6.3 - p.x * 2.1) + 0.15 * sin(p.x * 13.0 + p.y * 11.0)
			var al := clampf((1.0 - smoothstep(0.2, 1.0, p.length())) * clampf(lump + 0.35, 0.0, 1.0), 0.0, 1.0) * 0.8
			amax = maxf(amax, al)
			dust.set_pixel(x, y, Color(1, 1, 1, al))
	dust_alpha_max = amax
	dust.generate_mipmaps()
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	fire_card = MeshInstance3D.new()
	fire_card.mesh = q
	fire_card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fire_card.material_override = _mat("fx_card_add", {"card_tex": tex["flame"], "colour": Vector3(1.0, 0.55, 0.2), "core_mix": 1.0})
	world.add_child(fire_card)
	dust_card = MeshInstance3D.new()
	dust_card.mesh = q
	dust_card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust_card.material_override = _mat("fx_card_mix_lit_room", {"card_tex": ImageTexture.create_from_image(dust), "colour": DUST_RGB})
	world.add_child(dust_card)
	# chips: thin dark pieces lit like the creature (char_lit, a flat dark skin)
	var ci := Image.create(4, 4, false, Image.FORMAT_RGB8)
	ci.fill(Color(0.16, 0.15, 0.11))
	ci.generate_mipmaps()
	chip_mat = _mat("char_lit", {"skin_tex": ImageTexture.create_from_image(ci), "sun_wrap": 0.6, "torch_wrap": 0.65})
	var bm := BoxMesh.new()
	bm.size = Vector3(0.07, 0.014, 0.045)
	for i in CHIP_N:
		var c := MeshInstance3D.new()
		c.mesh = bm
		c.material_override = chip_mat
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(c)
		chips.append(c)
	_fx_hide()


func _fx_hide() -> void:
	kl.visible = false
	fire_card.visible = false
	dust_card.visible = false
	for c in chips:
		c.visible = false


func _chips_at(ek: float, at: Vector3, away: Vector3, hz: Vector3, n: int) -> void:
	var side := away.cross(Vector3.UP).normalized()
	var m: ShaderMaterial = cr["mat"]
	chip_mat.set_shader_parameter("shade_light", m.get_shader_parameter("shade_light"))
	chip_mat.set_shader_parameter("sun_light", m.get_shader_parameter("sun_light"))
	for i in n:
		var c: MeshInstance3D = chips[i]
		var k := float(i) / n
		var v := away * (1.1 + 0.9 * fmod(k * 2.7, 1.0)) + side * (k - 0.5) * 1.8 + Vector3(0, 0.9 + 0.7 * sin(k * 9.0), 0)
		var acc := -4.9
		var y0 := at.y
		var t_land := (v.y + sqrt(v.y * v.y - 4.0 * acc * y0)) / (-2.0 * acc)
		var tt := minf(ek, t_land)
		var p := at + side * (k - 0.5) * 0.12 + v * tt + Vector3(0, acc * tt * tt, 0)
		c.visible = ek >= 0.0 and ek < CHIP_LIFE
		if ek < t_land:
			c.position = p
			c.rotation = Vector3(k * 5.1 + ek * 14.0, k * 3.3 + 0.4 + ek * 9.0, k * 7.7 + ek * 11.0)
		else:
			c.position = Vector3(p.x, 0.008, p.z)
			c.rotation = Vector3(0, k * 3.3 + 0.4 + t_land * 9.0, 0)
		c.set_instance_shader_parameter("haze_colour", hz)


func _struck(pos: Vector3, fwd: Vector3, eye: Vector3) -> Vector3:
	var toward := eye - pos
	toward.y = 0.0
	toward = toward.normalized()
	return pos + fwd * 0.30 + Vector3(0, 0.30, 0) + toward * 0.15


# The owner's look's _kindle_final for each cast, plus the bolt's flight before its impact time.
func _kindles(t: float) -> void:
	_fx_hide()
	var eye := cam.global_position
	var cb := cam.global_transform.basis
	var hand := eye + cb.x * 0.3 - cb.z * 0.4 + Vector3(0, -0.45, 0)
	var pos := cr_pos
	var fwd := Vector3(sin(cr_yaw), 0, cos(cr_yaw))
	var hz := _haze_at_air(pos + Vector3(0, 0.3, 0))
	var sl: Vector3 = (cr["mat"] as ShaderMaterial).get_shader_parameter("shade_light")
	for idx in KINDLES.size():
		var tk: float = KINDLES[idx][0]
		var telling: bool = KINDLES[idx][1]
		var hit := _struck(pos, fwd, eye)
		var fly := (hit - hand).length() / BOLT_SPEED
		var ek := t - tk
		if ek < -fly - 1e-6 or ek > CHIP_LIFE + 0.05:
			continue
		var toward := eye - pos
		toward.y = 0.0
		toward = toward.normalized()
		var d := (hit - eye).length()
		var full := PI * KINDLE_R * KINDLE_R / (2.37 * d * d) <= COVER_MAX
		var share := 1.0 if full else DIM_SHARE
		var fm := fire_card.material_override as ShaderMaterial
		if ek < 0.0:
			# the bolt in flight: a small flame and its light, carried from the hand to the struck part
			var b := hand.lerp(hit, 1.0 + ek / fly)
			kl.visible = true
			kl.light_energy = KINDLE_STRENGTH * share * BOLT_LIGHT
			kl.position = b
			fire_card.visible = true
			fire_card.position = b
			fire_card.scale = Vector3(0.28, 0.28, 1)
			fm.set_shader_parameter("quarter", 0)
			fm.set_shader_parameter("fade", maxf(share, 0.6))
			continue
		if absf(ek) < 0.009:
			print("kindle at %.2f s: %.2f m from the eye, %s form, %s blow" % [tk, d, "full" if full else "dim", "telling" if telling else "solid"])
		var to_eye := (eye - hit).normalized()
		var lp := hit + to_eye * minf(0.45, 0.5 * (eye - hit).length())
		lp.y = maxf(lp.y, 0.1)
		if _room(lp) == "corridor":
			lp.z = clampf(lp.z, -COR_HW + 0.1, COR_HW - 0.1)
		var lv: float
		if full:
			lv = 1.0 - ek / KINDLE_FADE
		else:
			lv = ek / LIGHT_RISE if ek < LIGHT_RISE else 1.0 - (ek - LIGHT_RISE) / KINDLE_FADE
		var en := clampf(lv, 0.0, 1.0) * KINDLE_STRENGTH * share
		kl.visible = en > 0.001
		kl.light_energy = en
		kl.position = lp
		if ek < CARD_FADE - 1e-6:
			var f := 1.0 - ek / CARD_FADE
			var g := 1.0 + 0.33 * (1.0 - f)
			fire_card.visible = true
			fire_card.position = hit + toward * 0.15
			fire_card.scale = Vector3(0.9 * g, 0.7 * g, 1)
			fm.set_shader_parameter("quarter", (idx + 1) % 4)
			fm.set_shader_parameter("fade", f * share)
		if telling and ek < DUST_LIFE - 1e-6:
			var f2 := clampf((DUST_LIFE - ek) / DUST_FADE, 0.0, 1.0)
			dust_card.visible = true
			dust_card.position = pos + fwd * 0.3 + Vector3(0, 0.2, 0) + toward * 0.35
			dust_card.scale = Vector3(0.9, 0.9, 1)
			var dm := dust_card.material_override as ShaderMaterial
			dm.set_shader_parameter("fade", f2 * DUST_PEAK / dust_alpha_max)
			dm.set_shader_parameter("place_light", sl)
			dust_card.set_instance_shader_parameter("haze_colour", hz)
		_chips_at(ek, hit, -toward, hz, 10 if telling else 6)


# ---------------------------------------------------------------- the flinch and the death
# fit.gd's _pose_fit takes the warning's pose from _warn_pose; here it can be pulled toward another pose.
func _warn_pose(t: float) -> Dictionary:
	var base: Dictionary = super._warn_pose(t)
	if pose_over.is_empty() or pose_w <= 0.0:
		return base
	var out := {}
	for key in base:
		out[key] = lerpf(base[key], pose_over[key], pose_w)
	return out


func _flinch_w(e: float) -> float:
	if e < 0.0:
		return 0.0
	if e < 0.06:
		return e / 0.06
	if e < 0.25:
		return 1.0
	return clampf(1.0 - (e - 0.25) / 0.25, 0.0, 1.0)


# Rolls the whole creature onto its side about a line on the ground beside it (away from the eye).
func _roll(share: float, eye: Vector3) -> void:
	var root: Node3D = cr["root"]
	var fwd := Vector3(sin(cr_yaw), 0, cos(cr_yaw))
	var right := Vector3(cos(cr_yaw), 0, -sin(cr_yaw))
	var s := 1.0 if right.dot(cr_pos - eye) > 0.0 else -1.0
	var piv := cr_pos + right * s * 0.12
	var r := Basis(fwd, -s * deg_to_rad(84.0) * share)
	root.global_transform = Transform3D(r, piv) * Transform3D(Basis(), -piv) * root.global_transform


func _face(at: Vector3, eye: Vector3) -> float:
	return rad_to_deg(atan2(eye.x - at.x, eye.z - at.z))


# t: the clip's time (camera, spell, chips); tp: the held sample's time (the creature's pose and place).
func _look_at_time(t: float, tp: float) -> void:
	pose_over = {}
	pose_w = 0.0
	if t < L_WALK_END:
		_fit_clip_at(t, tp)                    # the fit clip's first shot: walking, side on, in the sun
		_fx_hide()
		return
	if t < L_COR_FAR:
		var yaw := _face(P2, P2_EYE) - 40.0
		if tp < L_SUN_WARN:
			_put_fit(P2, yaw, "idle", tp - L_WALK_END + 0.3)
		else:
			_put_fit(P2, yaw, "warn", tp - L_SUN_WARN)
		_look(P2_EYE, P2 + Vector3(0.1, 0.24, 0.0), 0.0)
		_fx_hide()
		return
	if t < L_COR_NEAR:
		var fwd := Vector3(sin(deg_to_rad(FAR_YAW)), 0, cos(deg_to_rad(FAR_YAW)))
		var e := tp - L_FAR_HIT
		if e < 0.0:
			_put_walk(FAR_FROM, FAR_YAW, (tp - L_COR_FAR) * WALK_V)
		else:
			var stop := FAR_FROM + fwd * (L_FAR_HIT - L_COR_FAR) * WALK_V
			pose_over = P_FLINCH
			pose_w = _flinch_w(e)
			_put_fit(stop - fwd * RECOIL * pose_w, FAR_YAW, "warn", -0.5 - e)   # stands, breathing
		_look(COR_EYE, Vector3(1.3, 0.45, -0.2), 1.0)
		_kindles(t)
		return
	var yawn := _cor_yaw()
	var fw := Vector3(sin(deg_to_rad(yawn)), 0, cos(deg_to_rad(yawn)))
	var tc := tp - L_NEAR_WARN
	var en := tp - L_NEAR_HIT
	if en < 0.0:
		if tc < 0.0:
			_put_fit(COR_AT, yawn, "idle", tp - L_COR_NEAR + 0.3)
		else:
			_put_fit(COR_AT, yawn, "warn", tc)
	else:
		var df := clampf((tp - L_FALL) / L_FALL_LEN, 0.0, 1.0)
		var back := RECOIL
		if tp < L_FALL:
			pose_over = P_FLINCH
			pose_w = _flinch_w(en)
			back = RECOIL * pose_w
			_put_fit(COR_AT - fw * back, yawn, "warn", tc)
		else:
			var blend := {}
			for key in P_FLINCH:
				blend[key] = lerpf(P_FLINCH[key], P_DEAD[key], df)
			pose_over = blend
			pose_w = 1.0
			_put_fit(COR_AT - fw * back, yawn, "warn", L_FALL - L_NEAR_WARN)   # no breathing once it falls
			_roll(df * df, COR_EYE)
	_look(COR_EYE, Vector3(COR_AT.x + 0.2, 0.42, COR_AT.z * 0.6), 1.0)
	_kindles(t)


func _look_keys() -> Array:
	var keys := [L_WALK_END, L_COR_FAR, L_FAR_HIT, L_FAR_HIT + 0.06, L_FAR_HIT + 0.25, L_FAR_HIT + 0.5, L_COR_NEAR,
		L_NEAR_HIT, L_NEAR_HIT + 0.06, L_FALL, L_FALL + L_FALL_LEN]
	for w0 in [L_SUN_WARN, L_NEAR_WARN]:
		for k in WARN_KEYS:
			keys.append(w0 + float(k[0]))
	return keys


func _part_look() -> void:
	var fps := float(args.get("fps", "60"))
	pose_sched = _make_schedule(L_END, _look_keys())
	print("pose samples %d over %.1f s" % [pose_sched.size(), L_END])
	var still_at := {}
	for s in LOOK_STILLS:
		still_at[int(round(float(s[1]) * fps))] = s[0]
	var n := int(round(float(args.get("to", L_END)) * fps))   # --to <seconds>: render only the start
	var frames := range(int(args.get("from", "0")), n)   # --from <frame>: resume a cut-short run
	if args.get("only_stills", "") != "":
		frames = still_at.keys()
	for i in frames:
		var t: float = i / fps
		_look_at_time(t, _held(t))
		await _draw()
		var im := _world_image()
		if args.get("only_stills", "") == "":
			im.save_png(out_dir.path_join("frames/f_%04d.png" % i))
		if still_at.has(i):
			im.save_png(out_dir.path_join("stills/%d.png" % still_at[i]))
		if i % 60 == 0:
			print("frame %d of %d, t %.2f held %.3f %s" % [i, n, t, _held(t), cr_action])
	print("look frames ", n)
