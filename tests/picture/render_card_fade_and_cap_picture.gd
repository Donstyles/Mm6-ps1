## Period rendering story 024's picture test (ADR-0002 Decision 10 and Decision 7, Validations 19 (d) and
## 21 (c)): a fight card's fade on an instance uniform draws as a material per card would, and a card
## past `instance_uniform_max` draws the same on its duplicated material.
## Run: `bash tests/picture/run_picture.sh render_card_fade_and_cap`. Stills and the run's figures go to
## `production/qa/evidence/period-rendering-story-024-card-fade-and-cap/` only with `-- --stills` given to
## the suite itself (run godot directly).
## Checks (under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. The files: each card kind has an own-values form (`spatial_fx_card_*_own.gdshader`) and the two forms
##     share one body (`fx_card_*.gdshaderinc`), so there is no second copy of the shader text; the own form
##     declares no instance uniform; the instance form's fade is an instance uniform.
##  2. 60 see-through and 60 added cards, fades 0 to 1, at h 0 and at h 0.5: the instance form draws within 2
##     in 255 of a material per card, every pixel, with the same draw calls (one a card).
##  3. A test `InstanceSlots` with a cards' share of 4 and 5 see-through cards in a dark room: the fifth is
##     refused, takes the duplicated material (the kind's shared material, duplicated, the own-values shader,
##     `haze_colour`, `fade` and `baked_light` set) and draws within 2 in 255 of the same five under the cap;
##     one log line names the taker (a warning in a debug build).
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-024-card-fade-and-cap/"
const SHADERS: String = "res://src/render/shaders/"
const CARD_ADD: String = SHADERS + "spatial_fx_card_add.gdshader"
const CARD_MIX: String = SHADERS + "spatial_fx_card_mix.gdshader"
const CARD_ADD_OWN: String = SHADERS + "spatial_fx_card_add_own.gdshader"
const CARD_MIX_OWN: String = SHADERS + "spatial_fx_card_mix_own.gdshader"
const BODY_ADD: String = SHADERS + "fx_card_add.gdshaderinc"
const BODY_MIX: String = SHADERS + "fx_card_mix.gdshaderinc"

const SETTLE_FRAMES: int = 4
const SUN_FROM: Vector3 = Vector3(-0.5, 0.7, 0.5)
const TOLERANCE: int = 2

## Check 2: a wall of 20 columns (fade 0 to 1 across) by 6 rows (3 see-through, 3 added), 10 m off.
const WALL_SIZE: Vector2i = Vector2i(640, 360)
const WALL_FOV: float = 40.0
const COLUMNS: int = 20
const ROWS: int = 6
const WALL_DEPTH: float = 10.0
const SPACING: float = 0.6
const WALL_CARD: float = 0.5
const WALL_BACK: Color = Color(0.10, 0.10, 0.10)
const MIX_TEXEL: Color = Color(0.85, 0.65, 0.45, 0.80)
const ADD_TEXEL: Color = Color(0.90, 0.70, 0.50, 1.0)
const WALL_LIGHT: float = 0.45
const WALL_HAZE_COLOURS: Array[Color] = [Color(0.75, 0.78, 0.82), Color(0.30, 0.45, 0.70), Color(0.80, 0.40, 0.30)]
const HAZE_HALF_AT: float = 10.0

## Check 3: five see-through cards in a dark room, 6 m off.
const ROOM_SIZE: Vector2i = Vector2i(320, 90)
const ROOM_DEPTH: float = 6.0
const ROOM_CARD: float = 1.1
const ROOM_SPACING: float = 1.3
const ROOM_TEXEL: Color = Color(0.70, 0.60, 0.50, 0.85)
const ROOM_LIGHT: float = 0.28
const ROOM_FADES: Array[float] = [1.0, 0.8, 0.6, 0.45, 0.7]
const ROOM_HAZE_COLOURS: Array[Color] = [Color(0.20, 0.25, 0.35), Color(0.35, 0.22, 0.20), Color(0.15, 0.35, 0.25), Color(0.30, 0.30, 0.38), Color(0.40, 0.25, 0.45)]
const ROOM_SHARE: int = 4
const ROOM_HAZE_MOST: float = 0.5

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _stills: bool = false
var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _kept: Dictionary = {}
var _figures: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _info(line: String) -> void:
	print("PICTURE info: ", line)
	_figures.append(line)


func _run() -> void:
	_compat = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	_stills = OS.get_cmdline_user_args().has("--stills")
	_check_code()
	if _failures.is_empty():
		_start()
		await _check_wall()
		await _check_cap()
		if _stills:
			_make_stills()
		await _stop()
	if _failures.is_empty():
		print("PICTURE PASS render_card_fade_and_cap: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_card_fade_and_cap: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Check 1: the files -------------------------------------------------------------------------

func _bare(code: String) -> String:
	return RegEx.create_from_string("(?m)^[ \t]*//[^\n]*").sub(code, "", true)


func _check_code() -> void:
	for path: String in [CARD_ADD, CARD_MIX, CARD_ADD_OWN, CARD_MIX_OWN, BODY_ADD, BODY_MIX]:
		_expect(FileAccess.file_exists(path), "%s does not exist" % path.get_file())
	if not _failures.is_empty():
		return
	for pair: Array in [[CARD_ADD, CARD_ADD_OWN, BODY_ADD], [CARD_MIX, CARD_MIX_OWN, BODY_MIX]]:
		var instance_form: String = _bare(FileAccess.get_file_as_string(pair[0]))
		var own_form: String = _bare(FileAccess.get_file_as_string(pair[1]))
		var body: String = _bare(FileAccess.get_file_as_string(pair[2]))
		var name: String = String(pair[2]).get_file()
		_expect(instance_form.contains(name) and own_form.contains(name), "both forms of %s do not include the one body" % name)
		_expect(not own_form.contains("instance uniform"), "the own-values form of %s declares an instance uniform" % name)
		_expect(not instance_form.contains("void fragment") and not own_form.contains("void fragment"), "%s has a fragment() of its own: the text is copied, not shared" % name)
		_expect(body.contains("instance uniform float fade"), "%s has no instance-uniform fade for the instance form" % name)
		_expect(own_form.contains("shader_type spatial") and instance_form.contains("shader_type spatial"), "%s's forms are not both spatial shaders" % name)
		if name.contains("mix"):
			_expect(own_form.contains("#define HAZE_FROM_UNIFORM") and not instance_form.contains("#define HAZE_FROM_UNIFORM"), "only the own-values form of %s takes HAZE_FROM_UNIFORM" % name)


# --- Rig and scenes -----------------------------------------------------------------------------

func _start() -> void:
	_rig = RenderRig.new({"shadow_look": "c"}, null)
	_bridge = _rig.set_up()
	RenderingServer.global_shader_parameter_set("shadow_keep", Vector3(0.30, 0.32, 0.36))
	_set_haze(0.0)


func _stop() -> void:
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	# Two frames, so the engine has dropped the cards' materials before the globals go.
	await process_frame
	await process_frame
	_rig.free_all()
	_rig = null
	_bridge = null


## The haze takes `most` at `HAZE_HALF_AT` metres' worth of reach: with most 0 none, else h 0.5 at 10 m.
func _set_haze(most: float) -> void:
	RenderingServer.global_shader_parameter_set("haze_reach", HAZE_HALF_AT / log(2.0))
	RenderingServer.global_shader_parameter_set("haze_curve", 1.0)
	RenderingServer.global_shader_parameter_set("haze_most", most)


func _flat(value: Color) -> ImageTexture:
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(value)
	return ImageTexture.create_from_image(image)


func _scene(size: Vector2i, back: Color) -> SubViewport:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.fov = WALL_FOV
	camera.far = 200.0
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = back
	camera.environment = environment
	viewport.add_child(camera)
	root.add_child(viewport)
	camera.look_at_from_position(Vector3.ZERO, Vector3(0, 0, -1), Vector3.UP)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.shadow_enabled = false
	viewport.add_child(sun)
	sun.look_at_from_position(SUN_FROM.normalized() * 30.0, Vector3.ZERO)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())
	return viewport


## A kind's one shared material (instance form).
func _shared(path: String, texel: Color) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(path) as Shader
	material.render_priority = RenderPriorities.FIGHT_CARD
	material.set_shader_parameter("card_tex", _flat(texel))
	return material


## What the game does past the cap: the kind's shared material, duplicated, on the own-values shader,
## its values set as ordinary uniforms.
func _duplicated(shared: ShaderMaterial, own_path: String, values: Dictionary) -> ShaderMaterial:
	var copy: ShaderMaterial = shared.duplicate() as ShaderMaterial
	copy.shader = load(own_path) as Shader
	for key: String in values:
		copy.set_shader_parameter(key, values[key])
	return copy


func _quad(viewport: SubViewport, at: Vector3, scale: float, material: ShaderMaterial) -> MeshInstance3D:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = QuadMesh.new()
	body.scale = Vector3(scale, scale, 1.0)
	body.position = at
	body.material_override = material
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)
	return body


func _grab(viewport: SubViewport) -> Dictionary:
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	var calls: int = RenderingServer.viewport_get_render_info(viewport.get_viewport_rid(),
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
	return {"image": image, "calls": calls}


## The biggest per-channel difference in 255 between two images, and how many pixels differ by more than the tolerance.
func _compare(a: Image, b: Image) -> Vector2i:
	var biggest: int = 0
	var over: int = 0
	for y: int in a.get_height():
		for x: int in a.get_width():
			var p: Color = a.get_pixel(x, y)
			var q: Color = b.get_pixel(x, y)
			var d: int = maxi(maxi(absi(roundi((p.r - q.r) * 255.0)), absi(roundi((p.g - q.g) * 255.0))), absi(roundi((p.b - q.b) * 255.0)))
			biggest = maxi(biggest, d)
			if d > TOLERANCE:
				over += 1
	return Vector2i(biggest, over)


## The mean colour in 255 of the 3 by 3 pixels at `at`.
func _at(image: Image, at: Vector2i) -> Vector3:
	var sum: Vector3 = Vector3.ZERO
	for y: int in range(at.y - 1, at.y + 2):
		for x: int in range(at.x - 1, at.x + 2):
			var c: Color = image.get_pixel(x, y)
			sum += Vector3(c.r, c.g, c.b) * 255.0
	return sum / 9.0


# --- Check 2: the wall --------------------------------------------------------------------------

func _wall_fade(column: int) -> float:
	return float(column) / float(COLUMNS - 1)


func _wall_at(column: int, row: int) -> Vector3:
	return Vector3((column - (COLUMNS - 1) * 0.5) * SPACING, ((ROWS - 1) * 0.5 - row) * SPACING, -WALL_DEPTH)


## Where a wall card's centre falls in the picture.
func _wall_pixel(column: int, row: int) -> Vector2i:
	var at: Vector3 = _wall_at(column, row)
	var pixels_per_metre: float = WALL_SIZE.y / (2.0 * WALL_DEPTH * tan(deg_to_rad(WALL_FOV * 0.5)))
	return Vector2i(roundi(WALL_SIZE.x * 0.5 + at.x * pixels_per_metre), roundi(WALL_SIZE.y * 0.5 - at.y * pixels_per_metre))


## The wall in one form: rows 0 to 2 see-through, rows 3 to 5 added.
func _wall(instance_form: bool) -> Dictionary:
	var viewport: SubViewport = _scene(WALL_SIZE, WALL_BACK)
	var shared_mix: ShaderMaterial = _shared(CARD_MIX, MIX_TEXEL)
	var shared_add: ShaderMaterial = _shared(CARD_ADD, ADD_TEXEL)
	var light: Vector3 = Vector3(WALL_LIGHT, WALL_LIGHT, WALL_LIGHT)
	for row: int in ROWS:
		var is_mix: bool = row < ROWS / 2
		var haze: Color = WALL_HAZE_COLOURS[row % WALL_HAZE_COLOURS.size()]
		for column: int in COLUMNS:
			var fade: float = _wall_fade(column)
			var at: Vector3 = _wall_at(column, row)
			if instance_form:
				var body: MeshInstance3D = _quad(viewport, at, WALL_CARD, shared_mix if is_mix else shared_add)
				body.set_instance_shader_parameter("fade", fade)
				if is_mix:
					body.set_instance_shader_parameter("haze_colour", Vector3(haze.r, haze.g, haze.b))
					body.set_instance_shader_parameter("baked_light", light)
			else:
				var values: Dictionary = {"fade": fade}
				if is_mix:
					values["haze_colour"] = Vector3(haze.r, haze.g, haze.b)
					values["baked_light"] = light
				_quad(viewport, at, WALL_CARD, _duplicated(shared_mix if is_mix else shared_add, CARD_MIX_OWN if is_mix else CARD_ADD_OWN, values))
	var shot: Dictionary = await _grab(viewport)
	viewport.free()
	return shot


func _check_wall() -> void:
	for h: float in [0.0, 0.5]:
		_set_haze(0.0 if h == 0.0 else 1.0)
		var on_instance: Dictionary = await _wall(true)
		var on_material: Dictionary = await _wall(false)
		var a: Image = on_instance["image"]
		var b: Image = on_material["image"]
		_kept["wall_h%s_instance" % str(h)] = a
		_kept["wall_h%s_material" % str(h)] = b
		if not _compat:
			_expect(not PictureMeasure.is_blank(a) and not PictureMeasure.is_blank(b), "a wall view at h %s drew blank" % str(h))
			continue
		var diff: Vector2i = _compare(a, b)
		var cards: int = COLUMNS * ROWS
		_info("120 cards (60 see-through, 60 added), fades 0 to 1, at h %s: the instance form against a material per card differ by at most %d in 255 (%d pixels over %d); draw calls %d and %d" % [
				str(h), diff.x, diff.y, TOLERANCE, on_instance["calls"], on_material["calls"]])
		_expect(diff.x <= TOLERANCE, "at h %s the instance-uniform cards differ from a material per card by %d in 255 (%d pixels over %d)" % [str(h), diff.x, diff.y, TOLERANCE])
		_expect(on_instance["calls"] == on_material["calls"], "at h %s the instance form takes %d draw calls and a material per card %d" % [str(h), on_instance["calls"], on_material["calls"]])
		_expect(on_instance["calls"] == cards, "at h %s the cards take %d draw calls (one a card is %d)" % [str(h), on_instance["calls"], cards])
		# Not vacuous: the fade really shows (column 0 is gone, the last column is full) and the haze colour does.
		for row: int in [0, 3]:
			var gone: Vector3 = _at(a, _wall_pixel(0, row))
			var full: Vector3 = _at(a, _wall_pixel(COLUMNS - 1, row))
			var half: Vector3 = _at(a, _wall_pixel(COLUMNS / 2, row))
			_expect(absf(gone.x - WALL_BACK.r * 255.0) <= 1.5, "at h %s row %d the fade 0 card is not gone (%.1f)" % [str(h), row, gone.x])
			_expect(full.x > gone.x + 15.0, "at h %s row %d the full card (%.1f) is not brighter than the gone one (%.1f)" % [str(h), row, full.x, gone.x])
			_expect(half.x > gone.x + 2.0 and half.x < full.x - 2.0, "at h %s row %d the half-faded card (%.1f) is not between gone and full" % [str(h), row, half.x])
		if h > 0.0:
			var first: Vector3 = _at(a, _wall_pixel(COLUMNS - 1, 0))
			var second: Vector3 = _at(a, _wall_pixel(COLUMNS - 1, 1))
			_expect((first - second).length() > 10.0, "at h 0.5 the see-through rows' different haze colours do not show (%s, %s)" % [str(first), str(second)])


# --- Check 3: the cap ---------------------------------------------------------------------------

func _room_at(index: int) -> Vector3:
	return Vector3((index - 2) * ROOM_SPACING, 0.0, -ROOM_DEPTH)


## Five see-through cards. `share` is the test InstanceSlots' share for cards; each card takes a slot or,
## refused, the duplicated material. Answers the picture, the log lines and how many took the duplicate.
func _room(share: int) -> Dictionary:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var slots: InstanceSlots = InstanceSlots.new(200, InstanceSlotShares.from_row({"figures": 0, "parts": 0, "cards": share}), Log.new(sink))
	var viewport: SubViewport = _scene(ROOM_SIZE, Color(0, 0, 0))
	var shared: ShaderMaterial = _shared(CARD_MIX, ROOM_TEXEL)
	var light: Vector3 = Vector3(ROOM_LIGHT, ROOM_LIGHT, ROOM_LIGHT)
	var duplicated: int = 0
	for index: int in ROOM_FADES.size():
		var haze: Color = ROOM_HAZE_COLOURS[index]
		var values: Dictionary = {"fade": ROOM_FADES[index], "haze_colour": Vector3(haze.r, haze.g, haze.b), "baked_light": light}
		if slots.take(InstanceSlots.CARDS):
			var body: MeshInstance3D = _quad(viewport, _room_at(index), ROOM_CARD, shared)
			for key: String in values:
				body.set_instance_shader_parameter(key, values[key])
		else:
			duplicated += 1
			_quad(viewport, _room_at(index), ROOM_CARD, _duplicated(shared, CARD_MIX_OWN, values))
	var shot: Dictionary = await _grab(viewport)
	viewport.free()
	shot["lines"] = sink.entries
	shot["duplicated"] = duplicated
	return shot


func _check_cap() -> void:
	_set_haze(ROOM_HAZE_MOST)
	var under: Dictionary = await _room(ROOM_FADES.size())
	var past: Dictionary = await _room(ROOM_SHARE)
	var a: Image = under["image"]
	var b: Image = past["image"]
	_kept["room_under_cap"] = a
	_kept["room_past_cap"] = b
	_expect(under["duplicated"] == 0 and past["duplicated"] == 1, "the cards past the share: %d under a share of 5 (want 0), %d under a share of 4 (want 1)" % [under["duplicated"], past["duplicated"]])
	_expect(under["lines"].is_empty(), "five cards under a share of 5 logged %d lines" % under["lines"].size())
	var lines: Array = past["lines"]
	if _expect_lines(lines):
		var level: int = Log.Level.WARN if OS.is_debug_build() else Log.Level.INFO
		_expect(lines[0][0] == level, "the refusal is not logged as %s (a warning in a debug build)" % ("a warning" if OS.is_debug_build() else "a note"))
		_expect(String(lines[0][2]).contains(String(InstanceSlots.CARDS)), "the refusal does not name the taker: %s" % lines[0][2])
	if not _compat:
		_expect(not PictureMeasure.is_blank(a) and not PictureMeasure.is_blank(b), "a room view drew blank")
		return
	var diff: Vector2i = _compare(a, b)
	var fifth: Vector2i = Vector2i(roundi(ROOM_SIZE.x * 0.5 + _room_at(4).x * ROOM_SIZE.y / (2.0 * ROOM_DEPTH * tan(deg_to_rad(WALL_FOV * 0.5)))), ROOM_SIZE.y / 2)
	var fifth_under: Vector3 = _at(a, fifth)
	var fifth_past: Vector3 = _at(b, fifth)
	var first: Vector3 = _at(a, Vector2i(roundi(ROOM_SIZE.x * 0.5 + _room_at(0).x * ROOM_SIZE.y / (2.0 * ROOM_DEPTH * tan(deg_to_rad(WALL_FOV * 0.5)))), ROOM_SIZE.y / 2))
	_info("5 see-through cards in a dark room (baked light %.2f, haze most %.1f): the card past the cap on its duplicated material centre %s, under the cap %s; the two pictures differ by at most %d in 255 (%d pixels over %d); log lines %d" % [
			ROOM_LIGHT, ROOM_HAZE_MOST, str(fifth_past.snapped(Vector3.ONE * 0.1)), str(fifth_under.snapped(Vector3.ONE * 0.1)), diff.x, diff.y, TOLERANCE, lines.size()])
	_expect(diff.x <= TOLERANCE, "the card past the cap differs from the one under it by %d in 255 (%d pixels over %d)" % [diff.x, diff.y, TOLERANCE])
	# Not vacuous: the fifth card is not the default (baked 0.5, fade 1, haze 0) and not a copy of the first.
	_expect((fifth_past - first).length() > 6.0, "the card past the cap (%s) looks like the first card (%s): its own values did not reach it" % [str(fifth_past), str(first)])
	var dark: float = (ROOM_LIGHT * 2.0) * ROOM_TEXEL.r * 255.0
	_expect(fifth_past.x < dark * 1.2 + 60.0, "the card past the cap (%.1f) is far brighter than the dark room allows: the default baked light drew" % fifth_past.x)


func _expect_lines(lines: Array) -> bool:
	_expect(lines.size() == 1, "the refusal logged %d lines (want one)" % lines.size())
	return lines.size() == 1


func _save(image: Image, name: String, scale: int) -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var copy: Image = image.duplicate()
	copy.resize(copy.get_width() * scale, copy.get_height() * scale, Image.INTERPOLATE_NEAREST)
	copy.save_png(out_dir.path_join(name + ".png"))


func _make_stills() -> void:
	for key: String in _kept:
		_save(_kept[key], key, 2 if key.begins_with("room") else 1)
	var head: String = "Story 024 stills. Godot %s, %s, adapter %s, written %s.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system()]
	var body: String = "Every view is drawn by the renderer: wall_* 640 by 360 at 1x, room_* 320 by 90 enlarged 2x with nearest filtering, so every pixel can be measured.\n" \
			+ "wall_h0.0_instance / _material: 60 see-through (rows 0 to 2) and 60 added (rows 3 to 5) cards, fade 0 to 1 across 20 columns, no haze (h 0), on instance uniforms and with a material per card.\n" \
			+ "wall_h0.5_instance / _material: the same with the haze taking half at 10 m (h 0.5).\n" \
			+ "room_under_cap: five see-through cards in a dark room, every one on instance uniforms.\n" \
			+ "room_past_cap: the same with a cards' share of 4, the fifth on the duplicated material (the kind's shared material duplicated, the own-values shader swapped in).\n" \
			+ "The run's figures:\n" + "\n".join(_figures) + "\n"
	var stamp: String = head + body
	var file: FileAccess = FileAccess.open(ProjectSettings.globalize_path(OUT_DIR).path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
