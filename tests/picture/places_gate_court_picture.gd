## Place pipeline story 018's picture test: `gate_court`, baked by a second engine process as the
## owner bakes it, drawn through the production shaders at 960 by 540 from five eyes and one figure
## view and one figure at a baked shadow's edge, with the manifest's haze, `shadow_keep` and sun, and
## the bridge's own shadow look.
##
## The eyes are worked from the layout's own marks and knobs (`PlaceLayout`), never typed here, so a
## mark the owner moves moves the still with it:
##   01 the arrival: the arrival placement's feet plus `EYE_HEIGHT`, facing its own facing;
##   02 the gate from inside: on the court, looking back at the passage's inner mouth;
##   03 the court from the stair's top: at the stair's head, looking over the court;
##   04 the walkway: on the rampart's walk near its west end, looking east along it and down over
##      the court below;
##   05 the doorway: the portcullis lifted, from the court through the passage to the road beyond;
##   06 the figure: a figure-sized caster on the court in sun, side-on to the sun;
##   07 the figure at the shadow's edge: the same caster standing on the edge of the rampart's baked
##      shadow on the court (found in the bake's `s` along a line `SHADOW_LINE_AT` across the court),
##      half in it and half in sun, so its own shadow and the baked shadow lie side by side on the
##      same paving (story 018 lead ruling 8).
##
## Checks (under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. Every still draws: 960 by 540, not blank.
##  2. The light is not flat: in every still the spread of luminance between its 5th and 95th
##     percentile pixels is at least `SPREAD_MIN` in 255 (story 017's grey first frame has 29).
##  3. Nothing is black: no still's 1st-percentile luminance is under `DARK_FLOOR` in 255.
##  4. The near air: the haze takes at most `NEAR_HAZE_MAX` at `NEAR_DISTANCE` (art bible Section 2,
##     the Near row), with the manifest's figures through `HazeFormulas.haze_amount`.
##  5. The doorway: round the passage and both its mouths, the baked haze colour of the drawn cells
##     changes across any triangle edge by no more than the fade's own slope plus `HAZE_STEP_MAX` in
##     255: the passage fades into the open air's haze without a step (still 05 shows it drawn).
##  6. The figure: its sun shadow falls on the baked ground (the ground in it is darker than beside it
##     by at least `SHADOW_DEPTH_MIN` of its light), never below the `sun_keep` of the ground it falls
##     on (less `KEEP_SLACK`), and its dark side is never black (at least its own keep of the ground's
##     light, less `KEEP_SLACK`).
##  7. One shadow language (place pipeline story 079, criterion 8; story 087 ruling 44): in still 07
##     the mean of a `PATCH_ALONG` m patch of the mover's full shadow on sunlit paving (along the
##     shadow, its middle `MOVER_CORE` m across, clear of its soft sides) and the mean of a
##     `PATCH_ALONG` m square of the rampart's baked shadow beside it, past both soft edges (every
##     corner of every drawn up-facing triangle reaching it in plan at `s` 1 or 0; `_s_range`), are
##     each judged against the full cut of their own ground (its light kept at its own `sun_keep`,
##     story 087 ruling 28), since the rolled paving's light differs from place to place: the mover's
##     shadow is at most `MOVER_SOFT_MAX` in 255 lighter than its own patch's full cut, and the band
##     is drawn within `ONE_TONE_MAX` of its own full cut and not under it by 1, in every channel
##     (the band's full cut read over its own pixels, each from its own triangle's corners, ruling 49 (b)).
##     The mover's patch is also never darker than the baked patch (per channel), and the two full
##     cuts' difference is noted. While `ONE_TONE_RULING_OPEN`, a mover's shadow over `ONE_TONE_MAX`
##     above its own full cut is noted, not failed.
##  8. The figure's dark side (story 079, criterion 9): in still 07 the capsule's side away from the
##     sun, as seen, is within `DARK_SIDE_MAX` in 255 of the drawn shade at its own feet (check 7's
##     band, story 087 ruling 34; the mover's shadow patch is noted beside it) in every channel, and
##     its 1st-percentile luminance is at least `DARK_FLOOR`.
##  9. The shade's depth (story 018, second rework): in still 07 a `PATCH_ALONG` m square of the
##     rampart's full baked shadow (check 7's) draws between `SHADE_SHARE` of the display luminance
##     of a square of sunlit paving across the edge from it (every corner of every triangle reaching it
##     at `s` 1, clear of the figure and its shadow). Every still's 1st-percentile luminance is noted against that
##     sunlit paving, for the region's deepest shade (art bible Section 4).
## 10. The signed look (story 080): every still is within `SIGNED_MAX` in 255 of story 018's signed
##     still of the same name in `SIGNED_DIR`, in every channel of every pixel; a still past it is
##     named with its worst pixel and the two colours there. Story 018 is signed, so a bake change
##     that moves its look is not taken.
##
## The figure is a stand-in (ADR-0014's figure shader, `spatial_char_mover`, is not built): a capsule
## 1.8 m tall and 0.5 m across drawn with `spatial_env_baked`, casting the engine's shadow, its `s` 0
## (it takes no shadow, as Decision 7 has a figure take none), its light the full-sun light of the
## up-facing grounded corner in full sun nearest its feet on the side facing the sun, and on the side
## away that light kept at the `sun_keep` of the corner nearest its feet (unpacked from the cell's
## `CUSTOM1`, story 079; `shadow_keep` where none), its haze colour the ground's.
##
## Run: `bash tests/picture/run_picture.sh places_gate_court`. Stills go to `OUT_DIR` only with
## `-- --stills`, never over story 018's signed ones in `SIGNED_DIR` (story 080); `-- --stills
## --stills-to=<res path>` writes them to another folder instead.
extends SceneTree

## Where `--stills` writes the retaken stills (story 080's evidence).
const OUT_DIR: String = "res://production/qa/evidence/place-pipeline-story-080-finer-split-at-a-quarter/"
## Check 10: story 018's signed stills, and the most any channel of any pixel may differ from them, in 255.
const SIGNED_DIR: String = "res://production/qa/evidence/place-pipeline-story-018-gate-court-look/"
const SIGNED_MAX: int = 1
const LAYOUT: String = "res://assets/places/gate_court/layout.tscn"
## The place script, read for its `WEAR_ROW` (the paving's height reach, `_paving_reach`).
const PLACE_SCRIPT: String = "res://tools/places/gate_court/place.gd"
const BAKE_OUT: String = "user://gate_court_picture"
const BAKED: String = "res://src/render/shaders/spatial_env_baked.gdshader"
const SIZE: Vector2i = Vector2i(960, 540)
## ADR-0017 Decision 9's start values (`RenderRig.view_knob_values`), and the party view's field.
const EYE_HEIGHT: float = 1.6
const VIEW_NEAR: float = 0.1
const VIEW_FAR: float = 1000.0
const FOV: float = 75.0
## Frames let draw before a still is taken (shaders compile, the shadow settles).
const SETTLE_FRAMES: int = 12
## The bake's hang guard, seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "180"
## Check 2: the least spread of luminance, 5th to 95th percentile, in 255.
const SPREAD_MIN: int = 60
## Check 3: the least 1st-percentile luminance, in 255.
const DARK_FLOOR: int = 20
## Check 4: art bible Section 2, distance haze, the Near row.
const NEAR_DISTANCE: float = 30.0
const NEAR_HAZE_MAX: float = 0.15
## Check 5: how far round the passage the haze colour is read, the largest step across an edge beyond
## the fade's own slope, in 255, and ADR-0001 Decision 13's `haze_blend` and `haze_fade_edge`.
const DOOR_REACH: float = 4.0
const HAZE_STEP_MAX: float = 3.0
const HAZE_BLEND: float = 4.0
const HAZE_FADE_EDGE: float = 0.26
## Check 6: the figure. Its size, where it stands from the court's south-west corner (a share of the
## court's width and depth), and how far the camera stands from it.
const FIGURE_HEIGHT: float = 1.8
const FIGURE_RADIUS: float = 0.25
const FIGURE_AT: Vector2 = Vector2(0.55, 0.45)
const FIGURE_CAMERA: float = 6.0
const SHADOW_DEPTH_MIN: float = 0.15
## Still 07: the share of the court's width where the line across the court toward the rampart is
## read, how far the eye stands from the figure (along the edge, and back from it into the sun), and
## the step the edge is looked for in, in metres.
const SHADOW_LINE_AT: float = 0.35
const EDGE_CAMERA: Vector2 = Vector2(5.0, 3.0)
const EDGE_STEP: float = 0.25
const KEEP_SLACK: float = 0.04
## Checks 7 and 8 (story 079): the patch's length along the shadow and the baked square's side, the
## width of the mover's shadow's middle that is measured, the step the baked square is moved in to
## clear the baked shadow's soft edge, the most the two shadows may differ, and the most the dark
## side may differ from the mover's shadow, in 255. A patch's `s` is read from the corners of every
## drawn up-facing triangle that overlaps it in plan, and no others (story 087 lead ruling 43 (b)).
const PATCH_ALONG: float = 0.5
## Where along the mover's shadow its patch is looked for, as shares of the shadow's length.
const SHADOW_FROM: Vector2 = Vector2(0.3, 0.85)
const MOVER_CORE: float = 0.2
const PATCH_GRID: int = 9
## How far beyond the figure's radius a sight line to a patch's corner counts as passing the figure.
const HIDE_MARGIN: float = 0.25
const CLEAR_STEP: float = 0.125
const CLEAR_REACH: float = 4.0
const ONE_TONE_MAX: float = 4.0
## Story 079 criterion 8, lead ruling (2026-12-14): the bake's keep meets 4 in 255 (a full cut draws the
## wall's baked shadow within 1), and the engine's soft shadow (look c: `soft_high`, the bridge's blur)
## leaves about 7 in 255 in the core of a 0.5 m figure's shadow. Story 087 ruling 44: those limits were
## set on flat paving, where both full cuts were the same; on the rolled paving each shadow is judged
## against the full cut of its own ground. A figure-width mover's shadow may be lighter than its own
## patch's full cut by up to MOVER_SOFT_MAX, and never darker than the wall's baked shadow; the band
## stays within ONE_TONE_MAX of its own full cut. The switch below stays for a later look change; it
## is now false.
const ONE_TONE_RULING_OPEN: bool = false
const MOVER_SOFT_MAX: float = 8.0
## Check 9 (story 018, second rework): a full baked shadow on open paving draws between these shares of
## the sunlit paving's display luminance (the art-director's "about half to three fifths").
const SHADE_SHARE: Vector2 = Vector2(0.50, 0.62)
const DARK_SIDE_MAX: float = 6.0
## A point of the capsule counts as its dark side when its facing to the sun is under this, and as
## seen when its facing to the eye is over `SEEN_FACING`.
const DARK_FACING: float = -0.3
const SEEN_FACING: float = 0.3
## The portcullis is lifted this far above its rest for still 05: its spring plus its head and a
## clearance, read from the layout's knobs (`passage_spring`) plus `GATE_LIFT_EXTRA`.
const GATE_LIFT_EXTRA: float = 2.3

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _manifest: PlaceManifest = null
var _layout: PlaceLayout = null
var _stills: Dictionary[String, Image] = {}
var _notes: PackedStringArray = PackedStringArray()
## Every up-facing vertex of the cells' `spatial_env_baked` meshes, read once: position, vertex
## colour (light / 2), `s`, haze colour and unpacked `sun_keep` (alpha 0 where none was written).
var _ground: Array[Dictionary] = []
## Every up-facing triangle of the same meshes, built in the same pass as `_ground` (a triangle counts
## when each corner passes `_ground`'s normal filter): {corners (PackedVector3Array), s
## (PackedFloat32Array, one per corner)}, for `_s_range`.
var _ground_tris: Array[Dictionary] = []
## Every drawn triangle of the same meshes facing up over 0.5 (its own facing, as `_surface_y`'s), built
## in the same pass: {corners (PackedVector3Array), samples (one a corner: colour, normal, s, keep, as
## `_ground_sample` gives them)}, for `_full_cut_mean` (story 087 lead ruling 49 (b)).
var _lit_tris: Array[Dictionary] = []
## The light knobs, read once by `_full_sun_half`.
var _light_knobs: PlaceLightKnobs = null
## Still 07's sunlit paving's luminance in 255 (check 9), against which every still's darkest shade is noted.
var _sun_luma: float = 0.0
## The drawn up-facing ground of the cells (every `spatial_env_baked` triangle facing up over 0.5), for
## `_surface_y`: a patch is sampled where the eye sees the drawn surface, not on a plane above it
## (story 087 lead ruling 27).
var _drawn_ground: TriangleMesh = null


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _note(line: String) -> void:
	_notes.append(line)
	print("PICTURE info: ", line)


func _run() -> void:
	_compat = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	_layout = PlaceLayout.read(LAYOUT)
	_manifest = _bake()
	if _manifest == null or _layout == null:
		_expect(false, "gate_court did not bake, or its manifest or layout did not load")
	else:
		_rig = RenderRig.new()
		_bridge = _rig.set_up()
		_write_globals(_manifest)
		_check_near_haze()
		await _take_stills()
		if _compat:
			_check_stills()
			_check_signed()
	if OS.get_cmdline_user_args().has("--stills"):
		_save_stills()
	_manifest = null
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	await process_frame
	await process_frame
	if _rig != null:
		_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS places_gate_court: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL places_gate_court: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- the bake and the globals -------------------------------------------------------------------

# Bakes gate court as `bake_place.gd` is run by the owner, into `BAKE_OUT`, and loads its manifest.
func _bake() -> PlaceManifest:
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "gate_court", "--out", BAKE_OUT]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0:
		print("PICTURE info: the bake exited %d:\n%s" % [code, "\n".join(out)])
		return null
	var path: String = BAKE_OUT + "/manifest.res"
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest if FileAccess.file_exists(path) else null


# The manifest's figures, as `RenderBridge._write_manifest_globals` writes them for a held place.
func _write_globals(manifest: PlaceManifest) -> void:
	var haze: HazeFigures = manifest.haze
	RenderingServer.global_shader_parameter_set(&"haze_reach", haze.reach)
	RenderingServer.global_shader_parameter_set(&"haze_curve", haze.curve)
	RenderingServer.global_shader_parameter_set(&"haze_most", haze.most)
	RenderingServer.global_shader_parameter_set(&"haze_end", _haze_end())
	RenderingServer.global_shader_parameter_set(&"haze_tone_span", haze.tone_span)
	RenderingServer.global_shader_parameter_set(&"haze_near_rgb", _rgb(haze.near_colour))
	RenderingServer.global_shader_parameter_set(&"haze_far_rgb", _rgb(haze.far_colour))
	RenderingServer.global_shader_parameter_set(&"shadow_keep", _rgb(manifest.shadow_keep))


func _haze_end() -> float:
	return HazeFormulas.haze_end(_manifest.far_far, _manifest.view_far, VIEW_FAR)


# --- check 4 ------------------------------------------------------------------------------------

func _check_near_haze() -> void:
	var haze: HazeFigures = _manifest.haze
	var at: float = HazeFormulas.haze_amount(NEAR_DISTANCE, haze.reach, haze.curve, haze.most, _haze_end())
	_note("haze at 10, 20, 30, 50, 100 m: %.3f, %.3f, %.3f, %.3f, %.3f (reach %.1f, curve %.2f, most %.2f)" % [
			_haze(10.0), _haze(20.0), at, _haze(50.0), _haze(100.0), haze.reach, haze.curve, haze.most])
	_note("shadow_keep %s, shade_light %s, sun toward %s" % [_manifest.shadow_keep, _manifest.shade_light,
			_manifest.sun_direction])
	_expect(at <= NEAR_HAZE_MAX, "the haze takes %.3f at %.0f m, over the Near row's %.2f" % [at, NEAR_DISTANCE, NEAR_HAZE_MAX])


func _haze(dist: float) -> float:
	var haze: HazeFigures = _manifest.haze
	return HazeFormulas.haze_amount(dist, haze.reach, haze.curve, haze.most, _haze_end())


# --- the eyes -----------------------------------------------------------------------------------

func _take_stills() -> void:
	var lo: Vector3 = _layout.anchor(&"court_sw").origin
	var hi: Vector3 = _layout.anchor(&"court_ne").origin
	var mouth: Vector3 = _layout.anchor(&"gate").origin
	var foot: Vector3 = _layout.anchor(&"stair_foot").origin
	var walkway: float = _layout.knob(&"walkway_height")
	var head_x: float = foot.x + _layout.knob(&"stair_steps") * _layout.knob(&"stair_tread")
	var stair_z: float = hi.z - _layout.knob(&"stair_width") * 0.5
	var rampart: float = _layout.knob(&"rampart_thick")
	var spring: float = _layout.knob(&"passage_spring")

	var arrival: Transform3D = _arrival()
	var eye: Vector3 = arrival.origin + Vector3.UP * EYE_HEIGHT
	_stills["01-arrival-eye"] = await _draw(eye, eye - arrival.basis.z * 10.0, false)

	var inner: Vector3 = Vector3(lo.x, spring * 0.8, mouth.z)
	_stills["02-gate-from-inside"] = await _draw(Vector3(lo.x + 13.0, EYE_HEIGHT, mouth.z + 5.0), inner, false)

	var head: Vector3 = Vector3(head_x - 0.5, walkway + EYE_HEIGHT, stair_z)
	_stills["03-court-from-stair-top"] = await _draw(head, Vector3(lo.x + (hi.x - lo.x) * 0.3, 0.0, lo.z + (hi.z - lo.z) * 0.3), false)

	var walk: Vector3 = Vector3(lo.x + 3.0, walkway + EYE_HEIGHT, hi.z + rampart * 0.4)
	_stills["04-walkway"] = await _draw(walk, Vector3(lo.x + (hi.x - lo.x) * 0.6, walkway * 0.4, hi.z - (hi.z - lo.z) * 0.25), false)

	var door_eye: Vector3 = Vector3(lo.x + 7.0, EYE_HEIGHT, mouth.z + 0.6)
	var door_to: Vector3 = Vector3(mouth.x - 20.0, EYE_HEIGHT * 0.6, mouth.z - 1.0)
	var lift: float = spring + GATE_LIFT_EXTRA
	_stills["05-doorway-haze"] = await _draw(door_eye, door_to, true, lift)
	_check_doorway(mouth, lo)

	var at: Vector3 = Vector3(lo.x + (hi.x - lo.x) * FIGURE_AT.x, 0.0, lo.z + (hi.z - lo.z) * FIGURE_AT.y)
	at.y = _ground_y(at)
	var sun_flat: Vector3 = Vector3(_manifest.sun_direction.x, 0.0, _manifest.sun_direction.z).normalized()
	var side: Vector3 = sun_flat.cross(Vector3.UP).normalized()
	var fig_eye: Vector3 = at + side * FIGURE_CAMERA - sun_flat * 1.5 + Vector3.UP * EYE_HEIGHT
	_stills["06-figure-caster"] = await _draw(fig_eye, at + Vector3.UP * 0.6 - sun_flat * 1.2, false, 0.0, at)
	_check_figure(at, fig_eye, at + Vector3.UP * 0.6 - sun_flat * 1.2)

	var edge: Vector3 = _shadow_edge(lo.x + (hi.x - lo.x) * SHADOW_LINE_AT, lo.z + (hi.z - lo.z) * 0.5, hi.z)
	if edge == Vector3.INF:
		_expect(false, "no edge of the rampart's baked shadow was found on the court for still 07")
		return
	edge.y = _ground_y(edge)
	var edge_eye: Vector3 = edge + Vector3(EDGE_CAMERA.x, EYE_HEIGHT, -EDGE_CAMERA.y)
	var edge_to: Vector3 = edge + Vector3(-1.0, 0.5, 0.0)
	_stills["07-figure-at-shadow-edge"] = await _draw(edge_eye, edge_to, false, 0.0, edge)
	_note_edge(edge, edge_eye, edge_to)
	if _compat:
		_check_one_tone(edge, edge_eye, edge_to)


func _arrival() -> Transform3D:
	for placement: PlacementInfo in _manifest.placements:
		if placement.arrival:
			return placement.transform
	return Transform3D.IDENTITY


# Where the rampart's baked shadow begins on the court along the line x = `x` from `z_sun` (in sun)
# toward `z_wall` (the rampart's foot): the middle of the first `EDGE_STEP` band whose up-facing
# grounded vertices have a mean `s` under 0.5, read from the cells as drawn. `Vector3.INF` if none.
# A vertex counts when it lies within the drawn paving's reach of y 0 (`_paving_reach`): the court
# rolls by up to `floor_roll` (story 087 ruling 36), and a fixed 0.05 m dropped every corner of the
# rolled paving from z 39.6 to 43.1, so the edge was read 2.3 m inside the shadow.
func _shadow_edge(x: float, z_sun: float, z_wall: float) -> Vector3:
	var reach: float = _paving_reach()
	if reach < 0.0:
		return Vector3.INF
	var bands: int = ceili((z_wall - z_sun) / EDGE_STEP)
	var sums: PackedFloat64Array = PackedFloat64Array()
	var counts: PackedInt32Array = PackedInt32Array()
	sums.resize(bands)
	counts.resize(bands)
	for cell: PlaceCell in _manifest.cells:
		var scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
		if scene == null:
			continue
		var node: Node = scene.instantiate()
		for child: Node in node.get_children():
			var mi: MeshInstance3D = child as MeshInstance3D
			if mi == null or mi.get_meta(&"shader", &"") != &"spatial_env_baked":
				continue
			var arrays: Array = mi.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var custom: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
			for i: int in verts.size():
				if normals[i].y < 0.9 or absf(verts[i].x - x) > EDGE_STEP * 2.0 or absf(verts[i].y) > reach:
					continue
				var band: int = floori((verts[i].z - z_sun) / EDGE_STEP)
				if band >= 0 and band < bands:
					sums[band] += custom[i * 4]
					counts[band] += 1
		node.free()
	for band: int in bands:
		if counts[band] > 0 and sums[band] / counts[band] < 0.5:
			return Vector3(x, 0.0, z_sun + (band + 0.5) * EDGE_STEP)
	return Vector3.INF


# How far the court's drawn paving may stand from y 0, in metres: the place's wear row's `floor_roll`
# (the walked roll's height) plus `proxy_above_max` (the most a drawn top stands over the walked
# floor), from `tools/place/data/place_wear_knobs.json` at the place script's `WEAR_ROW`. -1 when the
# row does not read (the check fails by name).
func _paving_reach() -> float:
	var place: GDScript = load(PLACE_SCRIPT) as GDScript
	var row: StringName = place.get_script_constant_map().get("WEAR_ROW", &"") if place != null else &""
	var problems: PackedStringArray = PackedStringArray()
	var wear: PlaceWearKnobs = PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, row, problems) if row != &"" else null
	_expect(wear != null, "the gate court's wear row '%s' reads: %s" % [row, problems])
	if wear == null:
		return -1.0
	return wear.floor_roll + wear.proxy_above_max


# Notes still 07's measured tones: the paving in the figure's shadow (on sunlit paving), in the
# rampart's baked shadow beside the figure, and in sun, as drawn.
func _note_edge(feet: Vector3, from: Vector3, to: Vector3) -> void:
	var image: Image = _stills.get("07-figure-at-shadow-edge")
	if image == null:
		_expect(false, "still 07 did not draw")
		return
	var camera: Camera3D = _projector(from, to)
	var toward: Vector3 = _manifest.sun_direction.normalized()
	var flat_toward: Vector3 = Vector3(toward.x, 0.0, toward.z).normalized()
	var length: float = FIGURE_HEIGHT * Vector2(toward.x, toward.z).length() / maxf(toward.y, 0.05)
	var mover: Vector3 = feet - flat_toward * (length * 0.5) + Vector3.UP * 0.02
	var baked: Vector3 = feet + Vector3(0.0, 0.02, 1.5)
	var sun: Vector3 = mover + Vector3.UP.cross(flat_toward).normalized() * 1.2
	var a: Color = _mean_at(image, camera, mover)
	var b: Color = _mean_at(image, camera, baked)
	var c: Color = _mean_at(image, camera, sun)
	camera.get_parent().free()
	_note("07 figure at the shadow's edge (%.2f, %.2f, %.2f): paving in its shadow %s, in the rampart's baked shadow %s, in sun %s; in light, the mover's shadow keeps %.3f of the sun's, the baked shadow %.3f (red)"
			% [feet.x, feet.y, feet.z, _hex(a), _hex(b), _hex(c), _lratio(a.r, c.r), _lratio(b.r, c.r)])


# The baked ground's height under `at`, from the cells' grounded meshes (the nearest up-facing vertex).
func _ground_y(at: Vector3) -> float:
	var found: Dictionary = _ground_sample(at)
	return found.get("y", at.y)


# Every up-facing vertex of the cells' `spatial_env_baked` meshes, read once; the same pass fills
# `_ground_tris` with every triangle whose three corners are up-facing, and `_lit_tris` with every
# triangle facing up over 0.5.
func _ground_vertices() -> Array[Dictionary]:
	if not _ground.is_empty():
		return _ground
	for cell: PlaceCell in _manifest.cells:
		var scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
		if scene == null:
			continue
		var node: Node = scene.instantiate()
		for child: Node in node.get_children():
			var mi: MeshInstance3D = child as MeshInstance3D
			if mi == null or mi.get_meta(&"shader", &"") != &"spatial_env_baked":
				continue
			var arrays: Array = mi.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			var custom: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
			var keeps: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM1] if arrays[Mesh.ARRAY_CUSTOM1] != null else PackedFloat32Array()
			for i: int in verts.size():
				if normals[i].y < 0.9:
					continue
				_ground.append({"at": verts[i], "normal": normals[i], "colour": colours[i], "s": custom[i * 4],
						"haze": Vector3(custom[i * 4 + 1], custom[i * 4 + 2], custom[i * 4 + 3]),
						"keep": PlaceSunKeep.unpack(keeps[i]) if i < keeps.size() else Color(0, 0, 0, 0)})
			var index: PackedInt32Array = PackedInt32Array()
			if arrays[Mesh.ARRAY_INDEX] != null:
				index = arrays[Mesh.ARRAY_INDEX]
			var count: int = index.size() if not index.is_empty() else verts.size()
			for t: int in count / 3:
				var ids: PackedInt32Array = PackedInt32Array()
				for k: int in 3:
					ids.append(index[t * 3 + k] if not index.is_empty() else t * 3 + k)
				var face: Vector3 = (verts[ids[1]] - verts[ids[0]]).cross(verts[ids[2]] - verts[ids[0]]).normalized()
				if absf(face.y) > 0.5:
					var samples: Array[Dictionary] = []
					for id: int in ids:
						var keep: Color = PlaceSunKeep.unpack(keeps[id]) if id < keeps.size() else Color(0, 0, 0, 0)
						samples.append({"colour": colours[id], "normal": normals[id], "s": custom[id * 4],
								"keep": keep if keep.a > 0.0 else _manifest.shadow_keep})
					_lit_tris.append({"corners": PackedVector3Array([verts[ids[0]], verts[ids[1]], verts[ids[2]]]),
							"samples": samples})
				if normals[ids[0]].y < 0.9 or normals[ids[1]].y < 0.9 or normals[ids[2]].y < 0.9:
					continue
				_ground_tris.append({"corners": PackedVector3Array([verts[ids[0]], verts[ids[1]], verts[ids[2]]]),
						"s": PackedFloat32Array([custom[ids[0] * 4], custom[ids[1] * 4], custom[ids[2] * 4]])})
		node.free()
	return _ground


# The nearest up-facing grounded vertex to `at` in plan (only those in full sun when `sunlit`):
# {y, normal, colour (the vertex colour, light / 2), s, haze, keep (its sun_keep; `shadow_keep` where none)}.
func _ground_sample(at: Vector3, sunlit: bool = false) -> Dictionary:
	var best: float = INF
	var out: Dictionary = {}
	for v: Dictionary in _ground_vertices():
		if sunlit and float(v["s"]) < 0.99:
			continue
		var p: Vector3 = v["at"]
		var d: float = Vector2(p.x - at.x, p.z - at.z).length()
		if d < best:
			best = d
			out = {"y": p.y, "normal": v["normal"], "colour": v["colour"], "s": v["s"], "haze": v["haze"], "keep": v["keep"]}
	if not out.is_empty() and (out["keep"] as Color).a == 0.0:
		out["keep"] = _manifest.shadow_keep
	return out


# The least and greatest `s` of the corners of every drawn up-facing triangle (`_ground_tris`) that
# overlaps, in plan, the rectangle centred on `centre` with half sizes `half` along `axis` and across
# it, and of no others: a pixel's shade comes only from its own triangle's three corners (story 087
# lead ruling 43 (b)). A triangle counts only when its corners lie within 0.5 m of `centre`'s height,
# as the vertex read did. [INF, -INF] for none.
func _s_range(centre: Vector3, axis: Vector3, half: Vector2) -> Vector2:
	var along: Vector2 = Vector2(axis.x, axis.z).normalized()
	var across: Vector2 = Vector2(-along.y, along.x)
	var out: Vector2 = Vector2(INF, -INF)
	_ground_vertices()
	for tri: Dictionary in _ground_tris:
		var corners: PackedVector3Array = tri["corners"]
		var flat: PackedVector2Array = PackedVector2Array()
		var near: bool = true
		for p: Vector3 in corners:
			var d: Vector3 = p - centre
			near = near and absf(d.y) < 0.5
			flat.append(Vector2(Vector2(d.x, d.z).dot(along), Vector2(d.x, d.z).dot(across)))
		if near and _overlaps_rect(flat, half):
			for s: float in tri["s"]:
				out = Vector2(minf(out.x, s), maxf(out.y, s))
	return out


# True when the triangle `tri` (plan, in the rectangle's own axes) and the rectangle with half sizes
# `half` centred on the origin share some area (separating axes; touching along an edge or at a point
# is not overlap). A triangle with no area in plan never overlaps.
static func _overlaps_rect(tri: PackedVector2Array, half: Vector2) -> bool:
	if absf((tri[1] - tri[0]).cross(tri[2] - tri[0])) < 1e-10:
		return false
	var axes: Array[Vector2] = [Vector2(1, 0), Vector2(0, 1)]
	for i: int in 3:
		var edge: Vector2 = tri[(i + 1) % 3] - tri[i]
		axes.append(Vector2(-edge.y, edge.x))
	for n: Vector2 in axes:
		var lo: float = INF
		var hi: float = -INF
		for p: Vector2 in tri:
			lo = minf(lo, p.dot(n))
			hi = maxf(hi, p.dot(n))
		var r: float = absf(half.x * n.x) + absf(half.y * n.y)
		if hi <= -r or lo >= r:
			return false
	return true


# --- drawing ------------------------------------------------------------------------------------

# Draws the place from `from` looking at `to`. `gate_open` lifts the part `lift` m; `figure` (not
# zero) stands the stand-in figure's feet there.
func _draw(from: Vector3, to: Vector3, gate_open: bool, lift: float = 0.0, figure: Vector3 = Vector3.ZERO) -> Image:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = SIZE
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var camera: Camera3D = Camera3D.new()
	camera.fov = FOV
	camera.near = VIEW_NEAR
	camera.far = VIEW_FAR
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	var far: Color = _manifest.haze.far_colour
	environment.background_color = Color(far.r, far.g, far.b, 1.0)
	camera.environment = environment
	viewport.add_child(camera)
	camera.look_at_from_position(from, to, Vector3.UP)
	var sun: DirectionalLight3D = _bridge.make_sun()
	sun.basis = Basis.looking_at(-_manifest.sun_direction.normalized(), Vector3.UP)
	viewport.add_child(sun)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())
	for cell: PlaceCell in _manifest.cells:
		var scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
		if scene != null:
			viewport.add_child(scene.instantiate())
	for part: PlacePart in _manifest.parts:
		var part_scene: PackedScene = ResourceLoader.load(part.scene_path) as PackedScene
		if part_scene != null:
			var node: Node3D = part_scene.instantiate() as Node3D
			node.transform = part.rest_transform
			if gate_open and part.id == &"gate_court/gate/main":
				node.transform.origin += Vector3.UP * lift
			viewport.add_child(node)
	if figure != Vector3.ZERO:
		viewport.add_child(_figure(figure))
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGB8)
	_bridge.hand_sun(null)
	viewport.free()
	return image


# The stand-in figure at `feet`: a capsule with the full-sun light of the ground nearest its feet on its
# sun side and that light kept at the `sun_keep` of the corner nearest its feet away from the sun
# (story 079), `s` 0, the ground's haze colour, casting the sun's shadow.
func _figure(feet: Vector3) -> MeshInstance3D:
	var ground: Dictionary = _ground_sample(feet)
	var sunlit: Dictionary = _ground_sample(feet, true)
	var light: Color = sunlit.get("colour", Color(0.36, 0.36, 0.36))
	var haze: Vector3 = ground.get("haze", _rgb(_manifest.haze_colour))
	var keep: Color = ground.get("keep", _manifest.shadow_keep)
	var capsule: CapsuleMesh = CapsuleMesh.new()
	capsule.radius = FIGURE_RADIUS
	capsule.height = FIGURE_HEIGHT
	var arrays: Array = capsule.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = PackedColorArray()
	var custom: PackedFloat32Array = PackedFloat32Array()
	var toward: Vector3 = _manifest.sun_direction.normalized()
	for i: int in verts.size():
		var lit: float = smoothstep(-0.1, 0.4, normals[i].dot(toward))
		colours.append(Color(_keep_of(light.r, lerpf(keep.r, 1.0, lit)), _keep_of(light.g, lerpf(keep.g, 1.0, lit)),
				_keep_of(light.b, lerpf(keep.b, 1.0, lit)), 0.0))
		custom.append_array(PackedFloat32Array([0.0, haze.x, haze.y, haze.z]))
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_CUSTOM0] = custom
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
			Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(BAKED) as Shader
	mesh.surface_set_material(0, material)
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	node.position = feet + Vector3.UP * (FIGURE_HEIGHT * 0.5)
	return node


# A vertex colour (light / 2, drawn as `tex x bake x 2`) kept at `share` of its light in the space
# the shader's shadow multiplies (`to_light()`), as a mover's full shadow keeps the ground.
# A ground sample's light in full sun, halved as the vertex colour is: its baked light (sky plus sun
# times its `s`) with the rest of the bake's sun part added, `(1 - s)` of the light knobs' sun colour
# times its normal's cosine to the manifest's sun.
func _full_sun_half(sample: Dictionary) -> Color:
	var colour: Color = sample.get("colour", Color())
	if _light_knobs == null:
		var problems: PackedStringArray = PackedStringArray()
		_light_knobs = PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems)
		_expect(_light_knobs != null, "the light knobs read: %s" % [problems])
	var knobs: PlaceLightKnobs = _light_knobs
	if knobs == null:
		return colour
	var n: Vector3 = (sample.get("normal", Vector3.UP) as Vector3).normalized()
	var facing: float = maxf(n.dot(_manifest.sun_direction.normalized()), 0.0)
	var rest: float = (1.0 - float(sample.get("s", 0.0))) * facing * 0.5
	var sun: Color = knobs.sun_colour()
	return Color(minf(colour.r + sun.r * rest, 1.0), minf(colour.g + sun.g * rest, 1.0),
			minf(colour.b + sun.b * rest, 1.0), 0.0)


static func _keep_of(half: float, share: float) -> float:
	return PictureMeasure.to_display(PictureMeasure.to_light(minf(half * 2.0, 1.0)) * share) * 0.5


# --- checks 1 to 3 -------------------------------------------------------------------------------

func _check_stills() -> void:
	for key: String in _stills:
		var image: Image = _stills[key]
		_expect(image != null and image.get_size() == SIZE and not PictureMeasure.is_blank(image),
				"%s did not draw at %d by %d" % [key, SIZE.x, SIZE.y])
		if image == null or image.is_empty():
			continue
		var levels: PackedInt32Array = _luminance_percentiles(image, [1, 5, 50, 95])
		_note("%s: luminance 1st %d, 5th %d, median %d, 95th %d in 255; 1st over still 07's sunlit paving %.3f" % [key, levels[0],
				levels[1], levels[2], levels[3], levels[0] / maxf(_sun_luma, 1.0)])
		_expect(levels[3] - levels[1] >= SPREAD_MIN, "%s is flat: 5th to 95th percentile luminance spans %d in 255, under %d"
				% [key, levels[3] - levels[1], SPREAD_MIN])
		_expect(levels[0] >= DARK_FLOOR, "%s has black in it: its 1st-percentile luminance is %d in 255, under %d"
				% [key, levels[0], DARK_FLOOR])


# Check 10: each still against story 018's signed still of its name.
func _check_signed() -> void:
	for key: String in _stills:
		var path: String = ProjectSettings.globalize_path(SIGNED_DIR).path_join("%s-960x540.png" % key)
		var signed: Image = Image.new()
		if not FileAccess.file_exists(path) or signed.load(path) != OK:
			_expect(false, "%s: no signed still at %s" % [key, path])
			continue
		var image: Image = _stills[key]
		if image == null or image.is_empty() or image.get_size() != signed.get_size():
			_expect(false, "%s: drawn at %s, the signed still is %s" % [key, image.get_size() if image != null else Vector2i.ZERO,
					signed.get_size()])
			continue
		var worst: Dictionary = worst_pixel(image, signed)
		_note("%s against the signed still: worst channel %d in 255 at %s (%s, signed %s)" % [key, worst["step"], worst["at"],
				_hex(worst["drawn"]), _hex(worst["signed"])])
		_expect(int(worst["step"]) <= SIGNED_MAX, "%s moved from story 018's signed still by %d in 255 (over %d) at pixel %s: drawn %s, signed %s"
				% [key, worst["step"], SIGNED_MAX, worst["at"], _hex(worst["drawn"]), _hex(worst["signed"])])


## Returns the pixel where `a` and `b` (the same size) differ most in any of red, green and blue:
## `{"step": in 255, "at": Vector2i, "drawn": a's colour, "signed": b's}`; step 0 at (0, 0) when equal.
static func worst_pixel(a: Image, b: Image) -> Dictionary:
	var one: Image = a.duplicate() as Image
	var two: Image = b.duplicate() as Image
	one.convert(Image.FORMAT_RGB8)
	two.convert(Image.FORMAT_RGB8)
	var da: PackedByteArray = one.get_data()
	var db: PackedByteArray = two.get_data()
	var worst: int = 0
	var at: int = 0
	if da != db:
		for i: int in da.size():
			var step: int = absi(da[i] - db[i])
			if step > worst:
				worst = step
				at = i / 3
	var pixel: Vector2i = Vector2i(at % one.get_width(), at / one.get_width())
	return {"step": worst, "at": pixel, "drawn": one.get_pixelv(pixel), "signed": two.get_pixelv(pixel)}


static func _luminance_percentiles(image: Image, percents: Array) -> PackedInt32Array:
	var counts: PackedInt32Array = PackedInt32Array()
	counts.resize(256)
	var data: PackedByteArray = image.get_data()
	var total: int = data.size() / 3
	for i: int in total:
		var y: int = int(round(0.2126 * data[i * 3] + 0.7152 * data[i * 3 + 1] + 0.0722 * data[i * 3 + 2]))
		counts[clampi(y, 0, 255)] += 1
	var out: PackedInt32Array = PackedInt32Array()
	for p: int in percents:
		var want: int = int(ceil(total * p / 100.0))
		var sum: int = 0
		for level: int in 256:
			sum += counts[level]
			if sum >= want:
				out.append(level)
				break
	return out


# --- check 5 ------------------------------------------------------------------------------------

# Every drawn triangle with a corner within `DOOR_REACH` of the passage (its two mouths and between)
# changes its baked haze colour (`CUSTOM0.gba`) across any edge by at most `HAZE_STEP_MAX` in 255
# plus the fade's own slope over one `HAZE_FADE_EDGE` (the rooms' difference x edge / blend): the
# passage fades into the open air's haze, never steps. Read from the cells as drawn.
func _check_doorway(mouth: Vector3, lo: Vector3) -> void:
	var half: float = _layout.knob(&"passage_width") * 0.5
	var region: AABB = AABB(Vector3(mouth.x - DOOR_REACH, -2.0, mouth.z - half - DOOR_REACH), Vector3.ZERO)
	region = region.expand(Vector3(lo.x + DOOR_REACH, 12.0, mouth.z + half + DOOR_REACH))
	var rooms_apart: float = 0.0
	for room: RoomInfo in _manifest.rooms:
		var c: Color = room.haze_colour if room.own_haze else _manifest.haze_colour
		rooms_apart = maxf(rooms_apart, _apart(c, _manifest.haze_colour))
	var bound: float = HAZE_STEP_MAX + rooms_apart * HAZE_FADE_EDGE / HAZE_BLEND
	var worst: float = 0.0
	var triangles: int = 0
	for cell: PlaceCell in _manifest.cells:
		var scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
		if scene == null:
			continue
		var node: Node = scene.instantiate()
		for child: Node in node.get_children():
			var mi: MeshInstance3D = child as MeshInstance3D
			if mi == null:
				continue
			var arrays: Array = mi.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var custom: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
			var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			for t: int in index.size() / 3:
				var ids: Array[int] = [index[t * 3], index[t * 3 + 1], index[t * 3 + 2]]
				if not (region.has_point(verts[ids[0]]) or region.has_point(verts[ids[1]]) or region.has_point(verts[ids[2]])):
					continue
				triangles += 1
				for k: int in 3:
					var a: int = ids[k] * 4
					var b: int = ids[(k + 1) % 3] * 4
					for c: int in range(1, 4):
						worst = maxf(worst, absf(custom[a + c] - custom[b + c]) * 255.0)
		node.free()
	_note("doorway: %d drawn triangles within %.0f m of the passage; the rooms' haze colours differ by up to %.1f in 255; the baked haze colour steps by at most %.2f in 255 across an edge (bound %.2f)"
			% [triangles, DOOR_REACH, rooms_apart, worst, bound])
	_expect(triangles > 100, "only %d drawn triangles near the passage" % triangles)
	_expect(worst <= bound, "the doorway's baked haze colour steps by %.2f in 255 across an edge, over %.2f" % [worst, bound])


static func _apart(a: Color, b: Color) -> float:
	return maxf(maxf(absf(a.r - b.r), absf(a.g - b.g)), absf(a.b - b.b)) * 255.0


# A camera posed as the still's, in a viewport of the still's size that draws nothing, for
# `unproject_position`. The caller frees its viewport (`camera.get_parent()`).
func _projector(from: Vector3, to: Vector3) -> Camera3D:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var camera: Camera3D = Camera3D.new()
	camera.fov = FOV
	camera.near = VIEW_NEAR
	camera.far = VIEW_FAR
	viewport.add_child(camera)
	camera.look_at_from_position(from, to, Vector3.UP)
	return camera


# --- check 6 ------------------------------------------------------------------------------------

func _check_figure(feet: Vector3, from: Vector3, to: Vector3) -> void:
	var image: Image = _stills.get("06-figure-caster")
	if image == null:
		_expect(false, "the figure still did not draw")
		return
	var ground: Dictionary = _ground_sample(feet)
	_note("figure: the ground under its feet has s %.2f and baked light %s (vertex colour, light / 2)" % [ground.get("s", -1.0), ground.get("colour", Color())])
	_expect(float(ground.get("s", 0.0)) >= 0.99, "the figure does not stand in full sun (s %.2f): move FIGURE_AT" % ground.get("s", 0.0))
	var camera: Camera3D = _projector(from, to)
	var toward: Vector3 = _manifest.sun_direction.normalized()
	var flat_toward: Vector3 = Vector3(toward.x, 0.0, toward.z).normalized()
	# The shadow's middle lies away from the sun, about half the figure's shadow length from its feet.
	var length: float = FIGURE_HEIGHT * Vector2(toward.x, toward.z).length() / maxf(toward.y, 0.05)
	var in_shadow: Vector3 = feet - flat_toward * (length * 0.5) + Vector3.UP * 0.02
	var side: Vector3 = flat_toward.cross(Vector3.UP).normalized()
	var beside: Vector3 = in_shadow + side * 1.2
	var dark_side: Vector3 = feet + Vector3.UP * (FIGURE_HEIGHT * 0.55) - flat_toward * (FIGURE_RADIUS * 0.6) \
			+ (from - feet).normalized() * 0.2
	var a: Color = _mean_at(image, camera, in_shadow)
	var b: Color = _mean_at(image, camera, beside)
	var d: Color = _mean_at(image, camera, dark_side)
	camera.get_parent().free()
	var keep: Color = _ground_sample(in_shadow).get("keep", _manifest.shadow_keep)
	var own: Color = ground.get("keep", _manifest.shadow_keep)
	var ratio: Vector3 = Vector3(_lratio(a.r, b.r), _lratio(a.g, b.g), _lratio(a.b, b.b))
	_note("figure: ground in its shadow %s, beside it %s, ratio in light %s, the ground's sun_keep there %s (shadow_keep %s); its dark side %s" % [
			_hex(a), _hex(b), ratio, keep, _manifest.shadow_keep, _hex(d)])
	_expect(ratio.x <= 1.0 - SHADOW_DEPTH_MIN, "the figure's shadow is not on the ground: the ground in it keeps %.2f of the light beside it" % ratio.x)
	_expect(ratio.x >= keep.r - KEEP_SLACK and ratio.y >= keep.g - KEEP_SLACK and ratio.z >= keep.b - KEEP_SLACK,
			"the figure's shadow is darker than the ground's sun_keep %s: %s" % [keep, ratio])
	var light: Color = ground.get("colour", Color())
	var floor_r: float = _keep_of(light.r, own.r - KEEP_SLACK) * 2.0 * (1.0 - _haze(from.distance_to(feet)))
	_expect(d.r >= floor_r, "the figure's dark side is %s, darker than its keep of the ground's light (%.3f)" % [_hex(d), floor_r])
	_expect(d.get_luminance() * 255.0 >= DARK_FLOOR, "the figure's dark side is black: %s" % _hex(d))


# --- checks 7 and 8 (story 079) -------------------------------------------------------------------

# Still 07: the mover's full shadow on sunlit paving against the rampart's baked shadow beside it, and
# the figure's dark side against the mover's shadow.
func _check_one_tone(feet: Vector3, from: Vector3, to: Vector3) -> void:
	var image: Image = _stills.get("07-figure-at-shadow-edge")
	if image == null:
		return
	var toward: Vector3 = _manifest.sun_direction.normalized()
	var away: Vector3 = -Vector3(toward.x, 0.0, toward.z).normalized()
	var length: float = FIGURE_HEIGHT * Vector2(toward.x, toward.z).length() / maxf(toward.y, 0.05)
	# The mover's patch: along its shadow from `SHADOW_FROM` of the shadow's length, the first place
	# where every corner of every triangle reaching it is in full sun (clear of the baked shadow's
	# soft edge; `_s_range`).
	var mover: Vector3 = Vector3.INF
	var mover_s: Vector2 = Vector2(INF, -INF)
	var along: float = length * SHADOW_FROM.x
	while along <= length * SHADOW_FROM.y:
		var at: Vector3 = feet + away * along
		mover_s = _s_range(at, away, Vector2(PATCH_ALONG * 0.5, MOVER_CORE * 0.5))
		if mover_s.x >= 0.99:
			mover = at
			break
		along += CLEAR_STEP
	_expect(mover != Vector3.INF, "check 7: no part of the mover's shadow lies wholly on sunlit paving (s %.2f to %.2f at its far end)" % [mover_s.x, mover_s.y])
	if mover == Vector3.INF:
		return
	mover.y = _ground_y(mover)
	# The baked square: beside the mover's patch toward the rampart, the first place where every corner
	# of every triangle reaching it is at s 0, moved along x clear of the figure as the eye sees it.
	var into: Vector3 = Vector3(0.0, 0.0, 1.0)
	var baked: Vector3 = Vector3.INF
	var shift: float = 0.0
	while baked == Vector3.INF and shift <= CLEAR_REACH:
		var step: float = 0.0
		while step <= CLEAR_REACH:
			var at: Vector3 = Vector3(mover.x + shift, 0.0, feet.z) + into * (PATCH_ALONG * 0.5 + step)
			var range_s: Vector2 = _s_range(at, into, Vector2(PATCH_ALONG * 0.5, PATCH_ALONG * 0.5))
			if range_s.y <= 0.0 and range_s.x <= range_s.y:
				if not _hidden_by_figure(at, feet, from):
					baked = at
				break
			step += CLEAR_STEP
		shift += CLEAR_STEP
	_expect(baked != Vector3.INF, "check 7: no square of the rampart's baked shadow at s 0 within %.1f m of the mover's shadow" % CLEAR_REACH)
	if baked == Vector3.INF:
		return
	baked.y = _ground_y(baked)
	var sunlit: Vector3 = _sunlit_square(baked, into, feet, from)
	var camera: Camera3D = _projector(from, to)
	var m: Color = _patch_mean(image, camera, mover, away, Vector2(PATCH_ALONG, MOVER_CORE))
	var b: Color = _patch_mean(image, camera, baked, into, Vector2(PATCH_ALONG, PATCH_ALONG))
	var band_cut: Dictionary = _full_cut_mean(camera, baked, into, Vector2(PATCH_ALONG, PATCH_ALONG))
	var mover_cut: Dictionary = _full_cut_mean(camera, mover, away, Vector2(PATCH_ALONG, MOVER_CORE))
	var lit_patch: Color = Color(0, 0, 0)
	if sunlit != Vector3.INF:
		lit_patch = _patch_mean(image, camera, sunlit, into, Vector2(PATCH_ALONG, PATCH_ALONG))
	var dark: Dictionary = _dark_side(image, camera, feet, from)
	camera.get_parent().free()
	_check_shade_share(b, lit_patch, sunlit, baked)
	var gap: Vector3 = (_rgb(m) - _rgb(b)) * 255.0
	# What a full cut draws there (texture 1, no haze): the ground's full light kept at its sun_keep,
	# read over the mover's patch's own pixels as for the band (story 087 lead ruling 50).
	var line: Vector3 = mover_cut.get("cut", Vector3.ZERO)
	var under: Dictionary = _ground_sample(mover, true)
	_note("07 the mover's patch: a full cut over its %d pixels (%d off any drawn up-facing triangle) would draw (%.1f, %.1f, %.1f); drawn %s, so the engine's soft shadow leaves %.1f, %.1f, %.1f in 255; its nearest sunlit corner's sun_keep %s (noted, not judged)"
			% [mover_cut.get("pixels", 0), mover_cut.get("missing", 0), line.x, line.y, line.z, _hex(m), _rgb(m).x * 255.0 - line.x, _rgb(m).y * 255.0 - line.y, _rgb(m).z * 255.0 - line.z,
			under.get("keep", _manifest.shadow_keep)])
	_expect(int(mover_cut.get("pixels", 0)) > 0 and int(mover_cut.get("missing", 0)) == 0,
			"check 7: the mover's full cut reads %d pixels, %d of them off any drawn up-facing triangle" % [mover_cut.get("pixels", 0), mover_cut.get("missing", 0)])
	_note("07 one shadow language: the mover's full shadow (%.2f, %.2f, %.2f) %s, the rampart's baked shadow (%.2f, %.2f, %.2f) %s: the mover's lighter by %.1f, %.1f, %.1f in 255"
			% [mover.x, mover.y, mover.z, _hex(m), baked.x, baked.y, baked.z, _hex(b), gap.x, gap.y, gap.z])
	# Story 087 ruling 44: the mover's shadow is judged against its own patch's full cut, not the band's
	# ground, which the roll's tilt and the sky light differently.
	var soft: Vector3 = _rgb(m) * 255.0 - line
	for c: int in 3:
		_expect(gap[c] >= 0.0, "check 7: the mover's shadow %s is darker than the wall's baked shadow %s in channel %d by %.1f in 255" % [_hex(m), _hex(b), c, -gap[c]])
		if soft[c] > ONE_TONE_MAX and ONE_TONE_RULING_OPEN:
			_note("check 7 OPEN (story 079 criterion 8, awaiting a lead ruling): the mover's shadow %s is %.1f in 255 lighter than its own patch's full cut %.1f in channel %d, over %.0f: the engine's soft shadow"
					% [_hex(m), soft[c], line[c], c, ONE_TONE_MAX])
		else:
			_expect(soft[c] <= MOVER_SOFT_MAX, "check 7: the mover's shadow %s is %.1f in 255 lighter than its own patch's full cut %.1f in channel %d, over %.0f" % [_hex(m), soft[c], line[c], c, MOVER_SOFT_MAX])
	# The bake's own share is checked whatever the ruling (story 087 ruling 28: like with like, where
	# the shadow falls): the band's full cut, its light kept at its own sun_keep, draws the baked band
	# within ONE_TONE_MAX and never darker. The mover's corner sees a different sky (2 to 3 m farther
	# from the rampart), so the two full cuts' difference is noted (ruling 44). A corner at s 0 carries
	# only its sky part (light = sky + sun x s); its light in full sun adds the bake's sun part, the
	# sun's colour times its normal's cosine to the sun (`PlaceLightBake`'s sample). The full cut is read
	# over the band's own pixels (ruling 49 (b)): on the rolled paving one corner's light is not the
	# square's (its corners span about 12 in 255), so each pixel `_patch_mean` counts takes the full
	# cut of its own triangle, its corners' full light and keep weighted as the shader interpolates them.
	var band: Dictionary = _ground_sample(baked)
	var band_line: Vector3 = band_cut.get("cut", Vector3.ZERO)
	_note("07 the band (%.2f, %.2f, %.2f): a full cut over its %d pixels (%d off any drawn up-facing triangle) would draw (%.1f, %.1f, %.1f); the band drawn %s; its nearest corner (noted, not judged): s %.2f, baked light %s, sun_keep %s"
			% [baked.x, baked.y, baked.z, band_cut.get("pixels", 0), band_cut.get("missing", 0), band_line.x, band_line.y, band_line.z,
			_hex(b), float(band.get("s", -1.0)), band.get("colour", Color()), band.get("keep", _manifest.shadow_keep)])
	_expect(int(band_cut.get("pixels", 0)) > 0 and int(band_cut.get("missing", 0)) == 0,
			"check 7: the band's full cut reads %d pixels, %d of them off any drawn up-facing triangle" % [band_cut.get("pixels", 0), band_cut.get("missing", 0)])
	for c: int in 3:
		var bake_gap: float = band_line[c] - _rgb(b)[c] * 255.0
		_expect(bake_gap >= -1.0 and bake_gap <= ONE_TONE_MAX, "check 7: the band's full cut would draw %.1f against the baked band's %.1f in channel %d: the bake's sun_keep is off" % [band_line[c], _rgb(b)[c] * 255.0, c])
	var cuts: Vector3 = line - band_line
	_note("07 the two full cuts (ruling 44): the mover's patch's (%.1f, %.1f, %.1f) less the band's (%.1f, %.1f, %.1f) is %.1f, %.1f, %.1f in 255; the mover-against-band gap less it is %.1f, %.1f, %.1f"
			% [line.x, line.y, line.z, band_line.x, band_line.y, band_line.z, cuts.x, cuts.y, cuts.z,
			gap.x - cuts.x, gap.y - cuts.y, gap.z - cuts.z])
	# Check 8 compares like with like (story 087 ruling 34): the figure stands in the band, so its dark
	# side is judged against the band's drawn shade; the mover's shadow, 2 to 3 m out on paving that
	# sees more sky, is noted beside it.
	var side: Color = dark.get("mean", Color())
	var side_gap: Vector3 = (_rgb(side) - _rgb(b)) * 255.0
	var mover_gap: Vector3 = (_rgb(side) - _rgb(m)) * 255.0
	_note("07 the figure's dark side %s over %d pixels, 1st-percentile luminance %d in 255; against the band's drawn shade %s %.1f, %.1f, %.1f in 255; against the mover's shadow %s %.1f, %.1f, %.1f (noted, not judged)"
			% [_hex(side), dark.get("pixels", 0), dark.get("low", 0), _hex(b), side_gap.x, side_gap.y, side_gap.z,
			_hex(m), mover_gap.x, mover_gap.y, mover_gap.z])
	_expect(int(dark.get("pixels", 0)) > 0, "check 8: none of the figure's dark side is seen in still 07")
	for c: int in 3:
		_expect(absf(side_gap[c]) <= DARK_SIDE_MAX, "check 8: the figure's dark side %s is %.1f in 255 off the band's drawn shade %s in channel %d, over %.0f" % [_hex(side), side_gap[c], _hex(b), c, DARK_SIDE_MAX])
	_expect(int(dark.get("low", 0)) >= DARK_FLOOR, "check 8: the figure's dark side is black: 1st-percentile luminance %d in 255" % dark.get("low", 0))


# A `PATCH_ALONG` m square of sunlit paving across the baked shadow's edge from `baked` (into the sun,
# opposite `into`), every corner of every triangle reaching it at `s` 1, clear of the figure and of its shadow as the eye
# sees it. `Vector3.INF` if none within `CLEAR_REACH`.
func _sunlit_square(baked: Vector3, into: Vector3, feet: Vector3, from: Vector3) -> Vector3:
	var toward: Vector3 = _manifest.sun_direction.normalized()
	var away: Vector3 = -Vector3(toward.x, 0.0, toward.z).normalized()
	var length: float = FIGURE_HEIGHT * Vector2(toward.x, toward.z).length() / maxf(toward.y, 0.05)
	var step: float = 0.0
	while step <= CLEAR_REACH * 2.0:
		var at: Vector3 = Vector3(baked.x, 0.0, feet.z) - into * (PATCH_ALONG * 0.5 + step)
		var range_s: Vector2 = _s_range(at, into, Vector2(PATCH_ALONG * 0.5, PATCH_ALONG * 0.5))
		var rel: Vector3 = at - feet
		var along: float = rel.dot(away)
		var off: float = absf(rel.dot(Vector3.UP.cross(away).normalized()))
		var in_shadow: bool = along > -PATCH_ALONG and along < length + PATCH_ALONG and off < FIGURE_RADIUS + PATCH_ALONG
		if range_s.x >= 0.99 and not in_shadow and not _hidden_by_figure(at, feet, from):
			at.y = _ground_y(at)
			return at
		step += CLEAR_STEP
	return Vector3.INF


# Check 9 (story 018, second rework; the art-director's resubmission sign-off): the rampart's full
# baked shadow on the court's open paving draws at `SHADE_SHARE` of the sunlit paving beside it, in
# display luminance: lifted, never inky, and still a shadow.
func _check_shade_share(baked: Color, lit: Color, sunlit: Vector3, at: Vector3) -> void:
	_expect(sunlit != Vector3.INF, "check 9: no square of sunlit paving at s 1 found across the baked shadow's edge from %s" % at)
	if sunlit == Vector3.INF:
		return
	var share: float = _luma(baked) / maxf(_luma(lit), 0.0001)
	_sun_luma = _luma(lit) * 255.0
	_note("07 the shade's depth: the rampart's baked shadow %s (luminance %.1f) against sunlit paving %s (%.1f) at (%.2f, %.2f, %.2f): %.3f of it; per channel %.3f, %.3f, %.3f (wanted %.2f to %.2f)"
			% [_hex(baked), _luma(baked) * 255.0, _hex(lit), _luma(lit) * 255.0, sunlit.x, sunlit.y, sunlit.z, share,
			baked.r / maxf(lit.r, 0.0001), baked.g / maxf(lit.g, 0.0001), baked.b / maxf(lit.b, 0.0001), SHADE_SHARE.x, SHADE_SHARE.y])
	_expect(share >= SHADE_SHARE.x and share <= SHADE_SHARE.y, "check 9: the rampart's baked shadow on open paving draws %.3f of the sunlit paving's luminance, outside %.2f to %.2f"
			% [share, SHADE_SHARE.x, SHADE_SHARE.y])


static func _luma(c: Color) -> float:
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b


# True when the figure standing at `feet` hides any corner of the `PATCH_ALONG` m square at `at` from
# the eye at `from` (the sight line passes within the capsule's radius and a margin of its axis).
func _hidden_by_figure(at: Vector3, feet: Vector3, from: Vector3) -> bool:
	for corner: Vector2 in [Vector2(0, 0), Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p: Vector3 = at + Vector3(corner.x, 0.0, corner.y) * (PATCH_ALONG * 0.5)
		for k: int in 33:
			var q: Vector3 = from.lerp(p, float(k) / 32.0)
			if q.y <= FIGURE_HEIGHT + FIGURE_RADIUS and Vector2(q.x - feet.x, q.z - feet.z).length() < FIGURE_RADIUS + HIDE_MARGIN:
				return true
	return false


# The mean colour of the pixels a `PATCH_GRID` by `PATCH_GRID` grid of ground points falls on: a
# rectangle `size` m (along `axis`, across it) centred on `centre`, each pixel counted once.
func _patch_mean(image: Image, camera: Camera3D, centre: Vector3, axis: Vector3, size: Vector2) -> Color:
	var sum: Color = Color(0, 0, 0, 0)
	var points: Array[Dictionary] = _patch_points(camera, centre, axis, size)
	for point: Dictionary in points:
		sum += image.get_pixelv(point["px"])
	var n: int = maxi(points.size(), 1)
	return Color(sum.r / n, sum.g / n, sum.b / n)


# The ground points of a `PATCH_GRID` by `PATCH_GRID` grid over a rectangle `size` m (along `axis`,
# across it) centred on `centre`, on the drawn surface, each on its own pixel in the still: [{px, at}],
# the first point on a pixel kept. `_patch_mean` and `_full_cut_mean` read the same pixels.
func _patch_points(camera: Camera3D, centre: Vector3, axis: Vector3, size: Vector2) -> Array[Dictionary]:
	var across: Vector3 = Vector3.UP.cross(axis).normalized()
	var seen: Dictionary[Vector2i, bool] = {}
	var out: Array[Dictionary] = []
	for i: int in PATCH_GRID:
		for k: int in PATCH_GRID:
			var u: float = (float(i) / (PATCH_GRID - 1) - 0.5) * size.x
			var w: float = (float(k) / (PATCH_GRID - 1) - 0.5) * size.y
			var p: Vector3 = centre + axis * u + across * w
			p.y = _surface_y(p, centre.y)
			var px: Vector2i = Vector2i(camera.unproject_position(p))
			if seen.has(px) or px.x < 0 or px.y < 0 or px.x >= SIZE.x or px.y >= SIZE.y:
				continue
			seen[px] = true
			out.append({"px": px, "at": p})
	return out


# What a full cut would draw over the pixels `_patch_mean` reads for the same rectangle (texture 1, no
# haze), in 255 (story 087 lead ruling 49 (b)): at each, the drawn triangle under the point in plan
# whose height there is nearest the point's (`_lit_tris`, the face `_surface_y` found), its corners'
# light in full sun (`_full_sun_half`) and `sun_keep` weighted by the point's place in it, as the shader
# interpolates the vertex colour and the keep; the mean over the pixels. {cut (Vector3), pixels,
# missing (points on no drawn up-facing triangle, left out of the mean)}.
func _full_cut_mean(camera: Camera3D, centre: Vector3, axis: Vector3, size: Vector2) -> Dictionary:
	_ground_vertices()
	var reach: float = size.length() * 0.5 + 1.0
	var near: Array[Dictionary] = []
	for tri: Dictionary in _lit_tris:
		for p: Vector3 in tri["corners"]:
			if Vector2(p.x - centre.x, p.z - centre.z).length() < reach:
				near.append(tri)
				break
	var points: Array[Dictionary] = _patch_points(camera, centre, axis, size)
	var sum: Vector3 = Vector3.ZERO
	var counted: int = 0
	for point: Dictionary in points:
		var at: Vector3 = point["at"]
		var best: Dictionary = {}
		var weights: Vector3 = Vector3.ZERO
		var nearest: float = INF
		for tri: Dictionary in near:
			var c: PackedVector3Array = tri["corners"]
			var w: Vector3 = _plan_weights(Vector2(at.x, at.z), Vector2(c[0].x, c[0].z), Vector2(c[1].x, c[1].z), Vector2(c[2].x, c[2].z))
			if w == Vector3.INF:
				continue
			var off: float = absf(c[0].y * w.x + c[1].y * w.y + c[2].y * w.z - at.y)
			if off < nearest:
				nearest = off
				best = tri
				weights = w
		if best.is_empty():
			continue
		var lit: Color = Color(0, 0, 0, 0)
		var keep: Color = Color(0, 0, 0, 0)
		var samples: Array[Dictionary] = best["samples"]
		for j: int in 3:
			lit += _full_sun_half(samples[j]) * weights[j]
			keep += (samples[j]["keep"] as Color) * weights[j]
		sum += Vector3(_keep_of(lit.r, keep.r), _keep_of(lit.g, keep.g), _keep_of(lit.b, keep.b)) * 2.0 * 255.0
		counted += 1
	return {"cut": sum / maxi(counted, 1), "pixels": points.size(), "missing": points.size() - counted}


# The weights of `p` in the triangle `a`, `b`, `c` in plan, each at least 0 (within 1e-6) and summing to
# 1; `Vector3.INF` when `p` lies outside or the triangle has no area in plan.
static func _plan_weights(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> Vector3:
	var area: float = (b - a).cross(c - a)
	if absf(area) < 1e-10:
		return Vector3.INF
	var wa: float = (b - p).cross(c - p) / area
	var wb: float = (c - p).cross(a - p) / area
	var wc: float = 1.0 - wa - wb
	if wa < -1e-6 or wb < -1e-6 or wc < -1e-6:
		return Vector3.INF
	return Vector3(wa, wb, wc)


# The height of the drawn ground under `at` (plan), straight down from half a metre above `near_y`;
# `near_y` where none is found. On worn paving a plane at the nearest corner's height lies up to 4 cm
# over the drawn stone, and a sample on it lands up to 0.26 m across a shadow (story 087 ruling 27).
func _surface_y(at: Vector3, near_y: float) -> float:
	if _drawn_ground == null:
		var faces: PackedVector3Array = PackedVector3Array()
		for cell: PlaceCell in _manifest.cells:
			var scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
			if scene == null:
				continue
			var node: Node = scene.instantiate()
			for child: Node in node.get_children():
				var mi: MeshInstance3D = child as MeshInstance3D
				if mi == null or mi.get_meta(&"shader", &"") != &"spatial_env_baked":
					continue
				var arrays: Array = mi.mesh.surface_get_arrays(0)
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var index: PackedInt32Array = PackedInt32Array()
				if arrays[Mesh.ARRAY_INDEX] != null:
					index = arrays[Mesh.ARRAY_INDEX]
				var count: int = index.size() if not index.is_empty() else verts.size()
				for t: int in count / 3:
					var a: Vector3 = verts[index[t * 3] if not index.is_empty() else t * 3]
					var b: Vector3 = verts[index[t * 3 + 1] if not index.is_empty() else t * 3 + 1]
					var c: Vector3 = verts[index[t * 3 + 2] if not index.is_empty() else t * 3 + 2]
					if absf((b - a).cross(c - a).normalized().y) > 0.5:
						faces.append_array(PackedVector3Array([a, b, c]))
			node.free()
		_drawn_ground = TriangleMesh.new()
		_drawn_ground.create_from_faces(faces)
	var hit: Dictionary = _drawn_ground.intersect_segment(Vector3(at.x, near_y + 0.5, at.z),
			Vector3(at.x, near_y - 0.5, at.z))
	if hit.is_empty():
		return near_y
	return (hit.get("position", Vector3(at.x, near_y, at.z)) as Vector3).y


# The capsule's side away from the sun as seen from `from`: points of its round middle facing the sun
# under `DARK_FACING` and the eye over `SEEN_FACING`. Returns {mean, low (1st-percentile luminance in
# 255), pixels}.
func _dark_side(image: Image, camera: Camera3D, feet: Vector3, from: Vector3) -> Dictionary:
	var toward: Vector3 = _manifest.sun_direction.normalized()
	var centre: Vector3 = feet + Vector3.UP * (FIGURE_HEIGHT * 0.5)
	var seen: Dictionary[Vector2i, bool] = {}
	var sum: Color = Color(0, 0, 0, 0)
	var levels: PackedInt32Array = PackedInt32Array()
	for step: int in 72:
		var angle: float = TAU * step / 72.0
		var n: Vector3 = Vector3(cos(angle), 0.0, sin(angle))
		for row: int in 9:
			var p: Vector3 = centre + n * (FIGURE_RADIUS + 0.005) + Vector3.UP * ((row - 4) * 0.08)
			if n.dot(toward) >= DARK_FACING or n.dot((from - p).normalized()) <= SEEN_FACING:
				continue
			var px: Vector2i = Vector2i(camera.unproject_position(p))
			if seen.has(px) or px.x < 0 or px.y < 0 or px.x >= SIZE.x or px.y >= SIZE.y:
				continue
			seen[px] = true
			var c: Color = image.get_pixelv(px)
			sum += c
			levels.append(roundi(c.get_luminance() * 255.0))
	if seen.is_empty():
		return {}
	levels.sort()
	var count: int = seen.size()
	return {"mean": Color(sum.r / count, sum.g / count, sum.b / count), "low": levels[(levels.size() - 1) / 100], "pixels": count}


# The mean colour of the 5 by 5 pixels round `point`'s place in the still.
func _mean_at(image: Image, camera: Camera3D, point: Vector3) -> Color:
	var px: Vector2i = Vector2i(camera.unproject_position(point))
	var sum: Color = Color(0, 0, 0, 0)
	var n: int = 0
	for dx: int in range(-2, 3):
		for dy: int in range(-2, 3):
			var at: Vector2i = px + Vector2i(dx, dy)
			if at.x >= 0 and at.y >= 0 and at.x < SIZE.x and at.y < SIZE.y:
				sum += image.get_pixelv(at)
				n += 1
	return Color(sum.r / maxi(n, 1), sum.g / maxi(n, 1), sum.b / maxi(n, 1))


static func _lratio(a: float, b: float) -> float:
	return PictureMeasure.to_light(a) / maxf(PictureMeasure.to_light(b), 0.0001)


static func _hex(c: Color) -> String:
	return "(%d, %d, %d)" % [roundi(c.r * 255.0), roundi(c.g * 255.0), roundi(c.b * 255.0)]


static func _rgb(colour: Color) -> Vector3:
	return Vector3(colour.r, colour.g, colour.b)


# --- stills -------------------------------------------------------------------------------------

func _save_stills() -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	# `--stills-to=<res path>` names another folder (story 087 retakes into its own evidence).
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--stills-to="):
			out_dir = ProjectSettings.globalize_path(arg.trim_prefix("--stills-to="))
	DirAccess.make_dir_recursive_absolute(out_dir)
	for key: String in _stills:
		var image: Image = _stills[key]
		if image != null and not image.is_empty():
			image.save_png(out_dir.path_join("%s-960x540.png" % key))
	var stamp: String = "Story 080 retake of story 018's stills (check 10 compares them with the signed ones). Godot %s, %s, adapter %s, written %s.\n%s\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system(), "\n".join(_notes)]
	var file: FileAccess = FileAccess.open(out_dir.path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
