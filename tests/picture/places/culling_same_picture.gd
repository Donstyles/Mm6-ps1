## Place pipeline story 077: culling never changes the picture (ADR-0020 Decision 2, Validation 1
## and 2). Every place `tools/bake_all.gd` bakes is baked by a second engine process as CI bakes it,
## read by the real `PlaceCatalog`, loaded through `ThreadedPlaceFiles` by the real `LoadPlaceTask`
## into the place harness's ledger (`LoadedPlace`, its `PieceTable`), and drawn at 960 by 540 from
## the place's arrival eye and `EYE_COUNT` seeded walkable eyes, twice each: with culling off and
## with it on. Both pictures are drawn through one real `PieceCuller` over the ledger's
## `piece_view()` and `render_view()`, so every show and hide goes through the culler's own door
## (story 022 ruling 8; story 077 ruling 3). The culler is handed `CullingSwitchPieceView`, which in
## table mode is the ledger's table and otherwise hands the culler a row with every bit set
## (culling off).
##
## Checks:
##  1. Every place has a visibility table of the right size (with none, nothing is culled and the
##     check would prove nothing).
##  2. At every eye the picture with culling on equals the one with it off: `PIXELS_DIFFERENT_MAX`
##     (0) pixels different. A failure names the place, the eye (its number, position, facing and
##     piece) and each hidden piece whose drawing changes the culled picture: the missing pieces.
##  3. A planted miss is caught: at the arrival eye, the eye piece's own bit is cleared in its own
##     row (`CullingSwitchPieceView.plant_miss`) and check 2 must fail there, naming the place, the
##     eye and that piece.
##  4. The same seed draws the same eyes: the eye list is drawn twice from the stream and the two
##     must be equal; its fingerprint is printed so two runs can be compared.
##  5. The worst view with culling on is within the draw call and primitive ceilings of
##     `tools/place/data/place_budgets.json`, counted and judged by `PlaceBudgets`
##     (`tools/place/check_budgets.gd`; place pipeline story 039), or the check fails naming the
##     place, the eye and the count. Counters that read 0 are noted as owed to a real device
##     (ruling 4).
##  6. Story 039: the view is the game's picture. The sky and the far scene (`far.scn`: layers and
##     landmark far forms) are drawn through a real `FarPicture` under the harness's viewport, its
##     camera written as `RenderBridge._write_camera` writes it and its update switch set from the
##     culler's `far_picture_wanted()` as `present` sets it; the world camera's `far` is the
##     manifest's `view_far`. The far picture's own draw calls and primitives are read apart, and
##     for a place with a far scene the count must fall when the scene is taken away. Two fixtures
##     built here (1,001 separate meshes; a mesh over the primitive ceiling) must each fail the
##     judge naming the eye and the count. Each place's estimated held memory is judged, its load
##     is timed (advisory), and one `PICTURE budget` line a place is printed: the budgets table.
## Also checked: the drawing is steady (the arrival eye drawn twice with culling off is the same
## picture) and not blank, so an equal pair means something.
##
## Rulings 1 and 2 (2026-12-14): story 039's benchmark routes are not built, so the eyes are the
## arrival eye plus the seeded ones. A walkable eye is a point on the place's `WALK_CLASS` navigation mesh (the smallest
## walking class; the bake's rule-25 mesh is not kept) chosen by area, raised by the bake's own
## `pvs_eye_height`, facing a seeded yaw and a pitch within the view's `pitch_limit_deg`; an eye in
## no piece is drawn again from the stream (the culler would keep the last piece there).
##
## Run: `bash tools/ci/culling_check.sh` (xvfb, Compatibility). Options after `--`: `--eyes=<n>`
## draws n seeded eyes a place in place of `EYE_COUNT`.
extends SceneTree

## Where the places are baked for this run (the run's own `user://`).
const BAKE_ROOT: String = "user://culling_check"
## The whole bake's hang guard, seconds (a ceiling, not a count; 900 until story 058's town, whose
## own bake is some 1,000 s of the nine and has a guard of 2,400 of its own).
const BAKE_SECONDS: String = "3000"
const NAV_KNOBS: String = "res://tools/place/data/place_nav_knobs.json"
const BAKE_KNOBS: String = "res://tools/place/data/place_bake_knobs.json"
## The seeded walkable eyes drawn a place (story 077 criterion 1).
const EYE_COUNT: int = 500
## The run's seed: the eyes' stream is `StableHash.stream_seed(SEED, "culling_eyes/<place>")`.
const SEED: int = 77
## The navigation class whose mesh the walkable eyes stand on.
const WALK_CLASS: StringName = &"small"
## Stream draws allowed per wanted eye before the place fails for want of eyes in pieces.
const EYE_TRIES: int = 20
## The picture: the party view's size and field (the gate_court picture suite's).
const SIZE: Vector2i = Vector2i(960, 540)
const FOV: float = 75.0
## Frames let draw at a place's first eye (shaders compile) and after each change.
const SETTLE_FRAMES: int = 12
const DRAW_FRAMES: int = 2
## How far ahead of the eye the camera looks, metres (any length above 0).
const LOOK_AHEAD: float = 10.0
## Criterion 1: pixels allowed to differ between culling on and off.
const PIXELS_DIFFERENT_MAX: int = 0
## The far picture's samples (none: the check's world viewport has none).
const FAR_MSAA: int = 0
## The fixtures' eye, as a failure names it.
const FIXTURE_EYE: String = "0 (fixture, at (0.00, 0.00, 0.00) looking at (0.00, 0.00, -10.00))"
## Failed eyes whose missing pieces are searched for (each search draws every hidden piece once).
const NAMED_FAILS_MAX: int = 5
## Frames a load may take (a hang guard, never a count) and load steps a slice.
const FRAME_LIMIT: int = 1800
const STEPS_PER_SLICE: int = 8
## The shaders a threaded load must find already held (tests/README.md, known leak traps).
const HELD_SHADERS: Array[String] = [
	"res://src/render/shaders/spatial_env_baked.gdshader",
	"res://src/render/shaders/spatial_fx_glow.gdshader",
]
## Grid side, in pixels, of the not-blank check's samples, and the least channel spread it needs.
const BLANK_GRID: int = 24
const BLANK_SPREAD_MIN: float = 0.08

var _failures: Array[String] = []
var _checks: int = 0
var _eye_count: int = EYE_COUNT
## The place whose table takes the whole-check planted miss (`--plant-miss=<place>`, story 090); none
## when empty.
var _plant_place: StringName = &""
var _rig: RenderRig = null
var _held: Array[Resource] = []
var _harness: PlaceHarness = null
var _camera: Camera3D = null
var _view: CullingSwitchPieceView = null
var _culler: PieceCuller = null
var _first_draw: bool = true
var _budgets: PlaceBudgets = null
var _far: FarPicture = null
var _far_camera: Camera3D = null
var _table: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _note(line: String) -> void:
	print("PICTURE info: ", line)


func _run() -> void:
	# The root Window enters the tree only after `_initialize` returns; PlaceHarness awaits its tree.
	await process_frame
	var started: int = Time.get_ticks_msec()
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--eyes="):
			_eye_count = maxi(0, arg.trim_prefix("--eyes=").to_int())
		elif arg.begins_with("--plant-miss="):
			_plant_place = StringName(arg.trim_prefix("--plant-miss="))
	_expect(RenderingServer.get_current_rendering_method() == "gl_compatibility",
			"the check draws under Compatibility (it draws under %s)" % RenderingServer.get_current_rendering_method())
	var budget_problems: PackedStringArray = PackedStringArray()
	_budgets = PlaceBudgets.read_file(PlaceBudgets.FILE, budget_problems)
	_expect(_budgets != null, "the budgets read: %s" % [budget_problems])
	if _budgets == null:
		print("PICTURE FAIL culling_same_picture: no budgets")
		quit(1)
		return
	await _check_fixtures()
	var names: PackedStringArray = _bake_all()
	_note("bake: %d place(s) in %.1f s" % [names.size(), (Time.get_ticks_msec() - started) / 1000.0])
	_expect(not names.is_empty(), "at least one place baked")
	var catalog: PlaceCatalog = _catalog() if not names.is_empty() else null
	if catalog != null:
		_rig = RenderRig.new()
		_rig.set_up()
		_rig.bridge.present(ClockView.new())
		for path: String in HELD_SHADERS:
			_held.append(ResourceLoader.load(path))
		for place_name: String in names:
			await _check_place(StringName(place_name), catalog)
	for line: String in _table:
		print("PICTURE budget ", line)
	_held.clear()
	if _rig != null:
		_rig.free_all()
		_rig = null
	await process_frame
	await process_frame
	_note("run time %.1f s (%d seeded eyes a place)" % [(Time.get_ticks_msec() - started) / 1000.0, _eye_count])
	if _failures.is_empty():
		print("PICTURE PASS culling_same_picture: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL culling_same_picture: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- the bake and the catalog -------------------------------------------------------------------

# Bakes every place as CI does (`tools/bake_all.gd`, one engine process a place) into `BAKE_ROOT`;
# the names of the places with a manifest there, sorted.
func _bake_all() -> PackedStringArray:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BAKE_ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_all.gd", "--",
			"--out-root", BAKE_ROOT]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0:
		_note("the bake exited %d:\n%s" % [code, "\n".join(out)])
		return PackedStringArray()
	var names: PackedStringArray = PackedStringArray()
	for dir_name: String in DirAccess.get_directories_at(BAKE_ROOT):
		if FileAccess.file_exists("%s/%s/%s" % [BAKE_ROOT, dir_name, "manifest.res"]):
			names.append(dir_name)
	names.sort()
	return names


func _nav_classes() -> Array[NavClass]:
	var problems: PackedStringArray = PackedStringArray()
	var nav: PlaceNavBake = PlaceNavBake.read_file(NAV_KNOBS, problems)
	_expect(problems.is_empty() and nav != null, "the nav knobs read: %s" % [problems])
	return nav.classes if nav != null else ([] as Array[NavClass])


func _catalog() -> PlaceCatalog:
	var report: ValidationReport = ValidationReport.new()
	var catalog: PlaceCatalog = PlaceCatalog.new(_nav_classes(), Log.new(RecordingLogSink.new()))
	catalog.load_all(BAKE_ROOT, report)
	var refused: int = report.count_of(ValidationReport.Outcome.REFUSED)
	_expect(refused == 0, "the catalog refuses no baked place: %s" % [report.as_lines()])
	return catalog if refused == 0 else null


func _test_place(place_name: StringName, manifest: PlaceManifest) -> TestPlace:
	var problems: PackedStringArray = PackedStringArray()
	var nav: PlaceNavBake = PlaceNavBake.read_file(NAV_KNOBS, problems)
	var knobs: Variant = JSON.parse_string(FileAccess.get_file_as_string(BAKE_KNOBS))
	var place: TestPlace = TestPlace.new()
	place.place_name = place_name
	place.manifest = manifest
	place.nav_classes = nav.classes
	place.cell_size = float((knobs as Dictionary)["knobs"]["cell_size"])
	place.nav_cell_size = nav.cell_size
	place.nav_cell_height = nav.cell_height
	return place


# --- one place ----------------------------------------------------------------------------------

func _check_place(place_name: StringName, catalog: PlaceCatalog) -> void:
	var started: int = Time.get_ticks_msec()
	var manifest: PlaceManifest = catalog.manifest_of(place_name)
	if manifest == null:
		_expect(false, "%s: the catalog holds its manifest" % place_name)
		return
	var bytes: int = ceili((manifest.pieces.size() / 2) / 8.0)  # `pieces` holds two ints a piece
	_expect(manifest.seen_bits.size() > 0, "%s: the bake wrote a visibility table (without one nothing is culled)" % place_name)
	_write_haze(manifest)
	var threaded: ThreadedPlaceFiles = ThreadedPlaceFiles.new()
	_harness = PlaceHarness.new(root, _test_place(place_name, manifest), STEPS_PER_SLICE, threaded, catalog)
	_harness.viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var load_started: int = Time.get_ticks_msec()
	_harness.launch([_harness.load_task_for(place_name)] as Array[LoadingTask], &"exploring")
	var loaded: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	_expect(loaded and _harness.load_task().failure_text_key() == &"",
			"%s: loads through LoadPlaceTask into Exploring: %s" % [place_name, _harness.sink.entries])
	var load_seconds: float = (Time.get_ticks_msec() - load_started) / 1000.0
	if loaded:
		_note("%s: harness load %s" % [place_name, _budgets.load_line(load_seconds)])
		_note("%s: loaded in %.1f s; %d pieces, table %d bytes a row (pieces alone need %d)" % [place_name,
				(Time.get_ticks_msec() - started) / 1000.0, _harness.ledger.piece_view().piece_count(),
				_harness.ledger.piece_view().row_byte_count(), bytes])
		var worst: Dictionary = await _draw_place(place_name, manifest)
		_judge_memory(place_name, manifest, worst, load_seconds)
	if _far != null:
		_far.teardown()
	_far = null
	_far_camera = null
	_view = null
	_culler = null
	_camera = null
	_harness.teardown()
	_harness = null
	_expect(threaded.open_count() == 0, "%s: every threaded request taken" % place_name)
	_note("%s: checked in %.1f s" % [place_name, (Time.get_ticks_msec() - started) / 1000.0])


# Draws the place from every eye; the worst view's figures as `PlaceBudgets.report_line` takes
# them, empty when the place could not be drawn.
func _draw_place(place_name: StringName, manifest: PlaceManifest) -> Dictionary:
	var pieces: PieceView = _harness.ledger.piece_view()
	var problems: PackedStringArray = PackedStringArray()
	var vis: PlaceVisibilityKnobs = PlaceVisibilityKnobs.read_file(PlaceVisibilityKnobs.FILE, problems)
	_expect(vis != null, "the visibility knobs read: %s" % [problems])
	var eye_height: float = vis.pvs_eye_height if vis != null else 0.0
	var view_knobs: Dictionary = RenderRig.view_knob_values()

	# Arrange: the camera in the harness's world, the culler over the ledger's views.
	_harness.viewport.size = SIZE
	_harness.viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_camera = Camera3D.new()
	_camera.fov = FOV
	_camera.near = float(view_knobs["view_near"])
	_camera.far = manifest.view_far if manifest.view_far > 0.0 else float(view_knobs["view_far"])
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	var far: Color = manifest.haze.far_colour if manifest.haze != null else Color.BLACK
	environment.background_color = Color(far.r, far.g, far.b, 1.0)
	_camera.environment = environment
	_harness.viewport.add_child(_camera)
	_camera.current = true
	_make_far_picture(manifest)
	_view = CullingSwitchPieceView.new(pieces)
	_culler = PieceCuller.new(_view, _harness.ledger.render_view())
	_first_draw = true

	# The eyes: the arrival, then the seeded walkable ones (criterion 3: the same seed, the same eyes).
	var arrival: Dictionary = _arrival_eye(manifest, eye_height)
	var eyes: Array[Dictionary] = _walk_eyes(place_name, manifest, pieces, eye_height,
			deg_to_rad(float(view_knobs["pitch_limit_deg"])))
	var again: Array[Dictionary] = _walk_eyes(place_name, manifest, pieces, eye_height,
			deg_to_rad(float(view_knobs["pitch_limit_deg"])))
	_expect(_fingerprint(eyes) == _fingerprint(again) and eyes.size() == again.size(),
			"%s: the same seed draws the same eyes" % place_name)
	_note("%s: %d seeded eyes, fingerprint %x (seed %d)" % [place_name, eyes.size(), _fingerprint(eyes), SEED])
	_expect(eyes.size() == _eye_count, "%s: %d walkable eyes in pieces drawn (wanted %d)" % [place_name, eyes.size(), _eye_count])
	_expect(pieces.piece_at(arrival["from"]) >= 0, "%s: the arrival eye %s is in a piece" % [place_name, arrival["from"]])
	if pieces.piece_at(arrival["from"]) < 0:
		return {}
	# How much the baked table hides at all: a table with no cleared bit culls nothing here.
	var cleared: int = 0
	for row_piece: int in _view.piece_count():
		var row: PackedByteArray = _view.table_row(row_piece)
		for p: int in _view.piece_count():
			if (row[p >> 3] & (1 << (p & 7))) == 0:
				cleared += 1
	_note("%s: the table hides %d of %d piece pairs" % [place_name, cleared, _view.piece_count() * _view.piece_count()])
	# The culler takes the place in table mode (it places each part by `piece_at` then).
	_step(arrival["from"])

	# The drawing is steady and not blank at the arrival.
	_aim(arrival)
	_view.force_row(_view.full_row())
	_step(arrival["from"])
	var first: Image = await _picture()
	var second: Image = await _picture()
	_expect(_differing(first, second) == 0, "%s: the arrival drawn twice with culling off is the same picture" % place_name)
	_expect(not _blank(first), "%s: the arrival's picture is not blank" % place_name)

	# Story 090: the whole check's planted miss. The arrival eye's piece's own bit is cleared in its
	# own row for the whole run, so check 2 must fail at the arrival eye naming that piece.
	if place_name == _plant_place:
		var planted_piece: int = pieces.piece_at(arrival["from"])
		_view.plant_miss(planted_piece, planted_piece)
		_note("%s: whole-check planted miss: %s, its bit cleared in its own row" % [place_name,
				_piece_name(planted_piece)])

	# Criteria 1 and 4: every eye, on and off; the worst view's counts with culling on.
	var all: Array[Dictionary] = [arrival]
	all.append_array(eyes)
	var named: int = 0
	var failed: int = 0
	var hidden_total: int = 0
	var worst_calls: Dictionary = {"count": -1}
	var worst_prims: Dictionary = {"count": -1}
	var far_calls: int = 0
	var far_prims: int = 0
	var drawing: int = Time.get_ticks_msec()
	for i: int in all.size():
		var result: Dictionary = await _compare(all[i], named < NAMED_FAILS_MAX)
		hidden_total += int(result["hidden"])
		far_calls = maxi(far_calls, int(result["far_calls"]))
		far_prims = maxi(far_prims, int(result["far_primitives"]))
		if int(result["calls"]) > int(worst_calls["count"]):
			worst_calls = {"count": result["calls"], "eye": i}
		if int(result["primitives"]) > int(worst_prims["count"]):
			worst_prims = {"count": result["primitives"], "eye": i}
		if int(result["pixels"]) > PIXELS_DIFFERENT_MAX:
			failed += 1
			named += 1
			_expect(false, "%s: eye %s: culling on differs from off by %d pixels; missing: %s" % [place_name,
					_eye_name(i, all[i]), result["pixels"], ", ".join(result["missing"] as PackedStringArray)])
	_checks += all.size() - failed
	_note("%s: %d eyes drawn on and off in %.1f s; %d differed; %d pieces hidden over all eyes" % [place_name,
			all.size(), (Time.get_ticks_msec() - drawing) / 1000.0, failed, hidden_total])
	_judge_counts(place_name, all, worst_calls, worst_prims)

	# Criterion 2: a planted miss is caught, naming the place, the eye and the piece.
	var eye_piece: int = pieces.piece_at(arrival["from"])
	_view.plant_miss(eye_piece, eye_piece)
	var planted: Dictionary = await _compare(arrival, true)
	_view.plant_miss(-1, -1)
	var wanted: String = _piece_name(eye_piece)
	var line: String = "%s: eye %s: culling on differs from off by %d pixels; missing: %s" % [place_name,
			_eye_name(0, arrival), planted["pixels"], ", ".join(planted["missing"] as PackedStringArray)]
	_expect(int(planted["pixels"]) > 0 and (planted["missing"] as PackedStringArray).has(wanted),
			"%s: the planted miss (piece %d's bit cleared in its own row) is caught naming %s: %s" % [place_name,
			eye_piece, wanted, line])
	_note("planted miss caught: " + line)
	await _check_far_counted(place_name, arrival)
	if int(worst_calls["count"]) < 0:
		return {}
	return {"calls": worst_calls["count"], "calls_eye": _eye_name(int(worst_calls["eye"]), all[int(worst_calls["eye"])]),
			"primitives": worst_prims["count"], "primitives_eye": _eye_name(int(worst_prims["eye"]), all[int(worst_prims["eye"])]),
			"far_calls": far_calls, "far_primitives": far_prims}


# Fails when the worst view with culling on is over a ceiling; notes zero counters as owed (ruling 4).
func _judge_counts(place_name: StringName, all: Array[Dictionary], calls: Dictionary, prims: Dictionary) -> void:
	var call_count: int = int(calls["count"])
	var prim_count: int = int(prims["count"])
	if call_count <= 0 and prim_count <= 0:
		_note("%s: get_rendering_info read 0 draw calls and 0 primitives in the drawing mode; criterion 4 is owed to a run with a real device (ruling 4)" % place_name)
		return
	_note("%s: worst view with culling on: %d draw calls at eye %s; %d primitives at eye %s" % [place_name,
			call_count, _eye_name(int(calls["eye"]), all[int(calls["eye"])]), prim_count,
			_eye_name(int(prims["eye"]), all[int(prims["eye"])])])
	var over: PackedStringArray = _budgets.judge_counts(String(place_name), _eye_name(int(calls["eye"]), all[int(calls["eye"])]),
			call_count, _eye_name(int(prims["eye"]), all[int(prims["eye"])]), prim_count)
	_expect(over.is_empty(), "; ".join(over))
	_checks += 1  # two ceilings, as before story 039


# Draws `eye` with culling off then on: {pixels, missing (piece names), hidden, calls, primitives}.
# With `search`, a differing pair is searched: each piece the eye's row hides is drawn back alone, and
# one that changes the culled picture is missing.
func _compare(eye: Dictionary, search: bool) -> Dictionary:
	var from: Vector3 = eye["from"]
	_aim(eye)
	_view.force_row(_view.full_row())
	_step(from)
	var off: Image = await _picture()
	_view.use_table()
	_step(from)
	var on: Image = await _picture()
	var counts: Dictionary = PlaceBudgets.frame_counts(_far.viewport() if _far != null else null)
	var hidden: PackedInt32Array = PackedInt32Array()
	for p: int in _view.piece_count():
		if not _culler.is_drawn(p):
			hidden.append(p)
	var pixels: int = _differing(off, on)
	var missing: PackedStringArray = PackedStringArray()
	if pixels > 0 and search:
		var eye_piece: int = _culler.eye_piece()
		for p: int in hidden:
			var row: PackedByteArray = _view.table_row(eye_piece)
			row[p >> 3] |= 1 << (p & 7)
			_view.force_row(row)
			_step(from)
			if _differing(await _picture(), on) > 0:
				missing.append(_piece_name(p))
		_view.use_table()
		_step(from)
	return {"pixels": pixels, "missing": missing, "hidden": hidden.size(), "calls": counts["calls"],
			"primitives": counts["primitives"], "far_calls": counts["far_calls"], "far_primitives": counts["far_primitives"]}


# The world camera at `eye`, and the far camera on the same pose with the manifest's far range, as
# `RenderBridge._write_camera` writes the two; the sky dome and the world's sky mesh follow the eye.
func _aim(eye: Dictionary) -> void:
	_camera.look_at_from_position(eye["from"], eye["to"], Vector3.UP)
	if _far == null:
		return
	var manifest: PlaceManifest = _harness.ledger.render_view().manifest()
	var has_far_picture: bool = manifest != null and manifest.far_far > 0.0
	_far.set_world_sky_distance(_camera.far * FarPicture.SKY_RADIUS_SHARE)
	_far_camera.transform = _camera.global_transform
	_far_camera.fov = _camera.fov
	_far_camera.near = manifest.far_near if has_far_picture else _camera.near
	_far_camera.far = manifest.far_far if has_far_picture else _camera.far
	_far.follow(_camera.global_transform.origin, _far_camera.far)


# One cull step at `from`, then the far picture's update switch from the culler's row, in the order
# `RenderBridge.present` keeps.
func _step(from: Vector3) -> void:
	_culler.cull_step(from)
	if _far != null:
		_far.set_updating(_culler.far_picture_wanted())


# Story 039 ruling 2: the far picture under the harness's viewport as `RenderBridge` makes and fills
# it: its camera, the place's far haze colour as its clear colour, the place's sky on the dome with
# the world's sky mesh shown (`_sync_sky`), and the place's far scene stood under it
# (`_sync_far_forms`).
func _make_far_picture(manifest: PlaceManifest) -> void:
	var place: PlaceRenderView = _harness.ledger.render_view()
	_far = FarPicture.new()
	_far.build(_harness.viewport, FAR_MSAA)
	_far_camera = Camera3D.new()
	_far_camera.name = &"FarCamera"
	_far_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_far.viewport().add_child(_far_camera)
	_far.attach_camera(_far_camera)
	if manifest.haze != null:
		_far.set_clear_colour(manifest.haze.far_colour)
	var sky: Texture2D = place.sky_texture()
	_far.set_sky_texture(sky)
	_far.set_horizon_soft(place.sky_horizon_soft() if sky != null else 0.0)
	_far.show_world_sky(sky != null)
	_far.show_layers(place.far_forms())
	_note("far picture: sky %s, far scene of %d forms" % ["shown" if sky != null else "none",
			_far.layers().get_child_count() if _far.layers() != null else 0])


# Story 039 ruling 2: for a place with a far scene, the far scene is counted. From the arrival eye
# looking at the scene's first form with culling off, the frame's counts with the scene standing
# must be above the counts with it taken away, in the whole frame and in the far picture's own.
func _check_far_counted(place_name: StringName, arrival: Dictionary) -> void:
	var scene: PackedScene = _harness.ledger.render_view().far_forms()
	if _far == null or scene == null or _far.layers() == null or _far.layers().get_child_count() == 0:
		return
	var form: MeshInstance3D = _far.layers().get_child(0) as MeshInstance3D
	var target: Vector3 = form.global_transform * form.get_aabb().get_center() if form != null else arrival["to"]
	var eye: Dictionary = {"from": arrival["from"], "to": target, "piece": arrival["piece"], "label": "arrival, facing the far scene"}
	_aim(eye)
	_view.force_row(_view.full_row())
	_step(eye["from"])
	await _picture()
	var with_far: Dictionary = PlaceBudgets.frame_counts(_far.viewport())
	_far.show_layers(null)
	await _picture()
	var without: Dictionary = PlaceBudgets.frame_counts(_far.viewport())
	_far.show_layers(scene)
	_view.use_table()
	_step(eye["from"])
	_note("%s: far scene counted at eye %s: %d draw calls and %d primitives with it (far picture %d and %d), %d and %d without (far picture %d and %d)" % [
			place_name, _eye_name(0, eye), with_far["calls"], with_far["primitives"], with_far["far_calls"], with_far["far_primitives"],
			without["calls"], without["primitives"], without["far_calls"], without["far_primitives"]])
	_expect(int(with_far["far_calls"]) > int(without["far_calls"]) and int(with_far["calls"]) > int(without["calls"]),
			"%s: the far scene's draw calls are counted (%d with it, %d without; the far picture's own %d and %d)" % [place_name,
			with_far["calls"], without["calls"], with_far["far_calls"], without["far_calls"]])
	_expect(int(with_far["far_primitives"]) > int(without["far_primitives"]) and int(with_far["primitives"]) > int(without["primitives"]),
			"%s: the far scene's primitives are counted (%d with it, %d without; the far picture's own %d and %d)" % [place_name,
			with_far["primitives"], without["primitives"], with_far["far_primitives"], without["far_primitives"]])


# Story 039 rulings 4 and 6: the place's estimated held memory judged (every file the manifest names
# by its size, every texture a material under the harness's viewport holds), and its table line kept.
func _judge_memory(place_name: StringName, manifest: PlaceManifest, worst: Dictionary, load_seconds: float) -> void:
	var problems: PackedStringArray = PackedStringArray()
	var entries: Array[Dictionary] = PlaceBudgets.file_entries(
			PlaceBudgets.manifest_paths(manifest, "%s/%s/manifest.res" % [BAKE_ROOT, place_name]), problems)
	entries.append_array(PlaceBudgets.texture_entries(_harness.viewport))
	_expect(problems.is_empty(), "%s: every file the manifest names is sized: %s" % [place_name, problems])
	var over: PackedStringArray = _budgets.judge_memory(String(place_name), entries)
	_expect(over.is_empty(), "; ".join(over))
	if not worst.is_empty():
		_table.append(_budgets.report_line(String(place_name), worst, entries, load_seconds))


# Story 039 ruling 3: the judge fails a view over either count, by the engine's own counters. A
# viewport of its own holds, in turn, as many separate meshes as the draw call ceiling less what an
# empty frame draws (passes), one mesh more than the ceiling (fails naming the eye and the count)
# and one mesh over the primitive ceiling (fails naming the eye and the count).
func _check_fixtures() -> void:
	var viewport: SubViewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.size = SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var camera: Camera3D = Camera3D.new()
	camera.fov = FOV
	viewport.add_child(camera)
	camera.current = true
	for _i: int in SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
	var empty: Dictionary = PlaceBudgets.frame_counts(null)
	var cases: Array[Array] = [
		["within", BudgetFixtures.many_meshes(_budgets.draw_calls_max - int(empty["calls"])), ""],
		["over draw calls", BudgetFixtures.many_meshes(_budgets.draw_calls_max + 1), "draw calls"],
		["over primitives", BudgetFixtures.dense_mesh(_budgets.primitives_max + 1), "primitives"],
	]
	for case: Array in cases:
		var scene: Node3D = case[1]
		viewport.add_child(scene)
		for _i: int in SETTLE_FRAMES:
			await RenderingServer.frame_post_draw
		var counts: Dictionary = PlaceBudgets.frame_counts(null)
		viewport.remove_child(scene)
		scene.free()
		var lines: PackedStringArray = _budgets.judge_counts("fixture", FIXTURE_EYE, counts["calls"], FIXTURE_EYE, counts["primitives"])
		_note("fixture %s: %d draw calls, %d primitives (an empty frame: %d and %d): %s" % [case[0], counts["calls"],
				counts["primitives"], empty["calls"], empty["primitives"], "passes" if lines.is_empty() else "; ".join(lines)])
		if int(counts["calls"]) <= 0 and int(counts["primitives"]) <= 0:
			_note("fixture %s: the counters read 0 in the drawing mode; owed to a run with a real device (ruling 4)" % case[0])
			continue
		if case[2] == "":
			_expect(lines.is_empty() and int(counts["calls"]) == _budgets.draw_calls_max,
					"the fixture at the draw call ceiling (%d draw calls) passes: %s" % [counts["calls"], lines])
		else:
			var count: int = int(counts["calls"]) if case[2] == "draw calls" else int(counts["primitives"])
			var ceiling: int = _budgets.draw_calls_max if case[2] == "draw calls" else _budgets.primitives_max
			var wanted: String = "fixture: eye %s draws %d %s, over %d" % [FIXTURE_EYE, count, case[2], ceiling]
			_expect(count > ceiling and lines.size() == 1 and lines[0] == wanted,
					"the fixture over the %s ceiling fails naming the eye and the count ('%s'): %s" % [case[2], wanted, lines])
	root.remove_child(viewport)
	viewport.free()


# The harness viewport's picture after the frames a change needs, in RGB8.
func _picture() -> Image:
	var frames: int = SETTLE_FRAMES if _first_draw else DRAW_FRAMES
	_first_draw = false
	for _i: int in frames:
		await RenderingServer.frame_post_draw
	var image: Image = _harness.viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGB8)
	return image


# Pixels whose colour differs in any channel; every pixel when either picture is missing or the sizes differ.
static func _differing(a: Image, b: Image) -> int:
	if a == null or b == null or a.is_empty() or b.is_empty() or a.get_size() != b.get_size():
		return SIZE.x * SIZE.y
	var da: PackedByteArray = a.get_data()
	var db: PackedByteArray = b.get_data()
	if da == db:
		return 0
	var count: int = 0
	for i: int in range(0, da.size(), 3):
		if da[i] != db[i] or da[i + 1] != db[i + 1] or da[i + 2] != db[i + 2]:
			count += 1
	return count


# True when every sample on a `BLANK_GRID` grid is within `BLANK_SPREAD_MIN` of the first in every channel.
static func _blank(image: Image) -> bool:
	if image == null or image.is_empty():
		return true
	var first: Color = image.get_pixel(0, 0)
	for y: int in range(0, image.get_height(), BLANK_GRID):
		for x: int in range(0, image.get_width(), BLANK_GRID):
			var c: Color = image.get_pixel(x, y)
			if maxf(absf(c.r - first.r), maxf(absf(c.g - first.g), absf(c.b - first.b))) > BLANK_SPREAD_MIN:
				return false
	return true


# --- the eyes -----------------------------------------------------------------------------------

# The arrival placement's feet raised by `eye_height`, facing its own facing.
func _arrival_eye(manifest: PlaceManifest, eye_height: float) -> Dictionary:
	var at: Transform3D = Transform3D.IDENTITY
	for placement: PlacementInfo in manifest.placements:
		if placement.arrival:
			at = placement.transform
			break
	var from: Vector3 = at.origin + Vector3.UP * eye_height
	var ahead: Vector3 = -at.basis.z
	ahead.y = 0.0
	if ahead.length() < 0.001:
		ahead = Vector3.FORWARD
	return {"from": from, "to": from + ahead.normalized() * LOOK_AHEAD, "piece": _harness.ledger.piece_view().piece_at(from), "label": "arrival"}


# `_eye_count` eyes on the `WALK_CLASS` navigation mesh of every cell, chosen by area from the
# place's own seeded stream, each in a piece; fewer when the stream gives too few in pieces.
func _walk_eyes(place_name: StringName, manifest: PlaceManifest, pieces: PieceView, eye_height: float,
		pitch_limit: float) -> Array[Dictionary]:
	var eyes: Array[Dictionary] = []
	var tris: PackedVector3Array = _walk_triangles(manifest)
	var sums: PackedFloat64Array = PackedFloat64Array()
	var total: float = 0.0
	for t: int in range(0, tris.size(), 3):
		total += (tris[t + 1] - tris[t]).cross(tris[t + 2] - tris[t]).length() * 0.5
		sums.append(total)
	if sums.is_empty() or total <= 0.0:
		return eyes
	var chance: SeededChance = SeededChance.new(Log.new(RecordingLogSink.new()))
	chance.refill(StableHash.stream_seed(SEED, StringName("culling_eyes/" + String(place_name))))
	var tries: int = 0
	while eyes.size() < _eye_count and tries < _eye_count * EYE_TRIES:
		tries += 1
		var t: int = mini(sums.bsearch(chance.next_float() * total), sums.size() - 1) * 3
		var r1: float = sqrt(chance.next_float())
		var r2: float = chance.next_float()
		var point: Vector3 = tris[t] * (1.0 - r1) + tris[t + 1] * (r1 * (1.0 - r2)) + tris[t + 2] * (r1 * r2)
		var yaw: float = chance.next_float() * TAU
		var pitch: float = (chance.next_float() * 2.0 - 1.0) * pitch_limit
		var from: Vector3 = point + Vector3.UP * eye_height
		var piece: int = pieces.piece_at(from)
		if piece < 0:
			continue
		var facing: Vector3 = Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
		eyes.append({"from": from, "to": from + facing * LOOK_AHEAD, "piece": piece, "label": "seeded"})
	return eyes


# Every triangle of the `WALK_CLASS` mesh of every cell, three corners each, in cell order.
func _walk_triangles(manifest: PlaceManifest) -> PackedVector3Array:
	var tris: PackedVector3Array = PackedVector3Array()
	var index: int = -1
	for i: int in manifest.nav_classes.size():
		if manifest.nav_classes[i].name == WALK_CLASS:
			index = i
	if index < 0:
		return tris
	for cell: PlaceCell in manifest.cells:
		if index >= cell.nav_paths.size() or cell.nav_paths[index] == "":
			continue
		var mesh: NavigationMesh = ResourceLoader.load(cell.nav_paths[index]) as NavigationMesh
		if mesh == null:
			continue
		var vertices: PackedVector3Array = mesh.get_vertices()
		for p: int in mesh.get_polygon_count():
			var polygon: PackedInt32Array = mesh.get_polygon(p)
			for k: int in range(1, polygon.size() - 1):
				tris.append(vertices[polygon[0]])
				tris.append(vertices[polygon[k]])
				tris.append(vertices[polygon[k + 1]])
	return tris


static func _fingerprint(eyes: Array[Dictionary]) -> int:
	var points: PackedVector3Array = PackedVector3Array()
	for eye: Dictionary in eyes:
		points.append(eye["from"])
		points.append(eye["to"])
	return StableHash.fnv1a64(points.to_byte_array())


static func _eye_name(index: int, eye: Dictionary) -> String:
	var from: Vector3 = eye["from"]
	var to: Vector3 = eye["to"]
	return "%d (%s, at (%.2f, %.2f, %.2f) looking at (%.2f, %.2f, %.2f), piece %d)" % [index, eye["label"],
			from.x, from.y, from.z, to.x, to.y, to.z, eye["piece"]]


# "piece <n> (cell <id>, room <name>)".
func _piece_name(piece: int) -> String:
	var pieces: PieceView = _harness.ledger.piece_view()
	var manifest: PlaceManifest = _harness.ledger.render_view().manifest()
	var cell: int = pieces.cell_of_piece(piece)
	var room: int = pieces.room_of_piece(piece)
	var cell_id: String = manifest.cells[cell].cell_id if manifest != null and cell >= 0 and cell < manifest.cells.size() else "?"
	var room_name: String = String(manifest.rooms[room].name) if manifest != null and room >= 0 and room < manifest.rooms.size() and manifest.rooms[room] != null else str(room)
	return "piece %d (cell %s, room %s)" % [piece, cell_id, room_name]


# The manifest's haze, as `RenderBridge._write_manifest_globals` writes them for a held place (the
# gate_court picture suite's `_write_globals`).
func _write_haze(manifest: PlaceManifest) -> void:
	var haze: HazeFigures = manifest.haze
	if haze == null:
		return
	var view_far: float = float(RenderRig.view_knob_values()["view_far"])
	RenderingServer.global_shader_parameter_set(&"haze_reach", haze.reach)
	RenderingServer.global_shader_parameter_set(&"haze_curve", haze.curve)
	RenderingServer.global_shader_parameter_set(&"haze_most", haze.most)
	RenderingServer.global_shader_parameter_set(&"haze_end", HazeFormulas.haze_end(manifest.far_far, manifest.view_far, view_far))
	RenderingServer.global_shader_parameter_set(&"haze_tone_span", haze.tone_span)
	RenderingServer.global_shader_parameter_set(&"haze_near_rgb", Vector3(haze.near_colour.r, haze.near_colour.g, haze.near_colour.b))
	RenderingServer.global_shader_parameter_set(&"haze_far_rgb", Vector3(haze.far_colour.r, haze.far_colour.g, haze.far_colour.b))
	RenderingServer.global_shader_parameter_set(&"shadow_keep", Vector3(manifest.shadow_keep.r, manifest.shadow_keep.g, manifest.shadow_keep.b))
