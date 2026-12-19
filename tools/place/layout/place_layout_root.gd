## The root of a place's layout scene, `assets/places/<place_name>/layout.tscn` (ADR-0001
## Decision 2 and Key Interfaces). It holds the place's name, seed and knobs; its marks and lines
## are nodes under it, owned by it, so they are saved with the scene.
##
## **The preview.** In the editor the root shows the place's baked cells and parts under its marks
## (`reload_preview()`, run when the layout opens and after each bake). Each preview node is added
## by `add_preview()` as an internal child with no `owner`, so a pack of the scene never holds it
## and the layout file never changes because of it.
##
## **Bake this place** (place pipeline story 016) runs `tools/bake_place.gd` as its own headless
## process through `PlaceBakeRun`, checks it every frame, kills it past its limit, and reloads the
## preview when it bakes. A failure or a kill is pushed as a warning naming the place; the bake's
## report is in the out folder's `report.txt`. The bake reads the saved layout: save first.
## **Apply marks** is place pipeline story 019; until then it only says so.
##
## Example: `root.bake_action.call()`, then `root.is_baking()` until false and `root.last_bake`.
@tool
class_name PlaceLayoutRoot
extends Node3D

## The place's name: one path segment, without `/` or `#`, never `game` (ADR-0001 Decision 9).
@export var place_name: StringName = &""
## The place's seed, which `PlaceBuilder.seed_for` keys every name with.
@export var place_seed: int = 0
## The place's numbers a person may want to change.
@export var knobs: Array[PlaceKnob] = []
## True to show the baked cells under the marks in the editor; false clears them.
@export var show_preview: bool = true:
	set(value):
		show_preview = value
		if not value:
			clear_preview()
		elif is_inside_tree() and Engine.is_editor_hint():
			reload_preview()
## Bakes this place in a separate headless process and reloads the preview (story 016).
@export_tool_button("Bake this place") var bake_action: Callable = bake_place
## Writes the game's marking-mode marks into this open layout (story 019).
@export_tool_button("Apply marks") var apply_action: Callable = apply_marks

## The folder the button's bake reads the layout, script and ids from; "" for the place's own
## (`assets/places/<place>/`, `tools/places/<place>/place.gd`). Not saved: tests set it.
var bake_sources: String = ""
## The folder the button's bake writes and the preview reads; "" for `assets/baked/<place>/`. Not
## saved.
var bake_out: String = ""
## The button's bake limit in seconds; 0 for `bake_limit_seconds` in `place_run_knobs.json`. Not
## saved.
var bake_limit_seconds: float = 0.0
## The last bake's line (`PlaceBakeRun.describe`), "" before the first.
var last_bake: String = ""

var _preview: Array[Node] = []
var _run: PlaceBakeRun = null


func _ready() -> void:
	set_process(_run != null)
	if Engine.is_editor_hint() and show_preview:
		reload_preview()


func _process(_delta: float) -> void:
	if _run == null:
		set_process(false)
		return
	var now: int = Time.get_ticks_msec()
	if _run.poll(now) == PlaceBakeRun.State.RUNNING:
		return
	var run: PlaceBakeRun = _run
	_run = null
	set_process(false)
	last_bake = run.describe(now)
	if run.state != PlaceBakeRun.State.PASSED:
		push_warning("PlaceLayoutRoot: %s" % last_bake)
	elif show_preview:
		reload_preview()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		cancel_bake()


## Adds `node` under the root as a preview: an internal child with no owner, never packed.
func add_preview(node: Node) -> void:
	add_child(node, false, Node.INTERNAL_MODE_BACK)
	node.owner = null
	_preview.append(node)


## Returns the preview nodes now under the root, in the order they were added.
func preview_nodes() -> Array[Node]:
	var live: Array[Node] = []
	for node: Node in _preview:
		if is_instance_valid(node):
			live.append(node)
	return live


## Frees every preview node.
func clear_preview() -> void:
	for node: Node in _preview:
		if is_instance_valid(node):
			if node.get_parent() == self:
				remove_child(node)
			node.free()
	_preview.clear()


## The folder the preview reads: `bake_out`, or `assets/baked/<place_name>/`.
func baked_folder() -> String:
	return bake_out if not bake_out.is_empty() else PlaceBake.OUT_PATH % place_name


## Frees the preview, then instances each baked cell's scene and each part's scene at its rest
## transform from the manifest in `baked_folder()`, freshly read from disk. Returns the number of
## preview nodes added; 0, with the preview cleared, when nothing is baked yet.
func reload_preview() -> int:
	clear_preview()
	var path: String = baked_folder() + "/manifest.res"
	if not ResourceLoader.exists(path):
		return 0
	var manifest: PlaceManifest = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE_DEEP) as PlaceManifest
	if manifest == null:
		push_warning("PlaceLayoutRoot: %s is not a place manifest" % path)
		return 0
	for cell: PlaceCell in manifest.cells:
		var node: Node = _instance(cell.scene_path)
		if node != null:
			node.name = "preview_cell_%s" % cell.cell_id
			add_preview(node)
	for part: PlacePart in manifest.parts:
		var node: Node = _instance(part.scene_path)
		if node is Node3D:
			node.name = "preview_part_%s" % String(part.id).replace("/", "_")
			(node as Node3D).transform = part.rest_transform
			add_preview(node)
		elif node != null:
			node.free()
	return _preview.size()


## True while the button's bake process runs.
func is_baking() -> bool:
	return _run != null and _run.is_running()


## The running bake's process id, or -1 when none runs.
func bake_pid() -> int:
	return _run.pid if is_baking() else -1


## Kills the running bake, if any, and forgets it; the preview stays as it was.
func cancel_bake() -> void:
	if _run == null:
		return
	_run.stop(Time.get_ticks_msec())
	last_bake = _run.describe(Time.get_ticks_msec())
	_run = null
	set_process(false)


## The "Bake this place" button: starts `tools/bake_place.gd` for this place as its own headless
## process and returns at once; `_process` reloads the preview when it bakes. A press while a bake
## runs, or with no `place_name`, starts nothing and says why.
func bake_place() -> void:
	if is_baking():
		push_warning("PlaceLayoutRoot: '%s' is already baking (process %d)" % [place_name, _run.pid])
		return
	if String(place_name).is_empty():
		push_warning("PlaceLayoutRoot: no place_name on the layout root; nothing to bake")
		return
	var limit: float = bake_limit_seconds
	if limit <= 0.0:
		var problems: PackedStringArray = PackedStringArray()
		limit = PlaceBakeRun.limit_for(PlaceBakeRun.read_knobs(PlaceBakeRun.KNOBS_FILE, problems), String(place_name))
		if not problems.is_empty():
			push_warning("PlaceLayoutRoot: %s" % "; ".join(problems))
			return
	var run: PlaceBakeRun = PlaceBakeRun.new(String(place_name), bake_sources, bake_out, limit)
	if not run.start(Time.get_ticks_msec()):
		last_bake = run.describe(Time.get_ticks_msec())
		push_warning("PlaceLayoutRoot: %s" % last_bake)
		return
	_run = run
	last_bake = run.describe(Time.get_ticks_msec())
	set_process(true)


## The "Apply marks" button. Not built yet: place pipeline story 019 writes the marks here.
func apply_marks() -> void:
	push_warning("PlaceLayoutRoot: 'Apply marks' is built in place pipeline story 019")


# Loads the scene at `path` fresh from disk and instances it; null, with a warning, when it cannot.
func _instance(path: String) -> Node:
	var scene: PackedScene = null
	if not path.is_empty() and ResourceLoader.exists(path):
		scene = ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_REPLACE_DEEP) as PackedScene
	if scene == null:
		push_warning("PlaceLayoutRoot: no baked scene at '%s'" % path)
		return null
	return scene.instantiate()
