## What a bake's steps share (ADR-0001 Decision 6): the sources' paths, the figures read before
## the steps, the report, and the values each step writes for later ones.
##
## **No look ahead.** `read` answers only a key the current step lists in `inputs()` and an
## earlier step has written; anything else fails the bake, naming the step and the key, and
## answers null. `write` takes only a key the current step lists in `outputs()`.
##
## Example: `context.begin(step); step.run(context)`; inside, `var mesh: BakeMesh = context.read(&"mesh")`.
class_name BakeContext
extends RefCounted

## The report every step adds to.
var report: BakeReport = BakeReport.new()
## The place's name.
var place_name: String = ""
## The layout scene's path.
var layout_path: String = ""
## The place script's path.
var script_path: String = ""
## The id list's path.
var ids_path: String = ""
## The ground kinds a builder may set (`world_ground_kinds.json`).
var ground_kinds: Array[StringName] = []
## The physics space the bake's own rays are cast in (story 012): the bake process's world, Jolt,
## main thread. Invalid outside a bake.
var space: RID = RID()
## The bake's figures.
var bake_knobs: PlaceBakeKnobs = null
## The builder's figures.
var builder_knobs: PlaceBuilderKnobs = null
## The light bake's and the room check's figures (story 008, `place_light_knobs.json`).
var light_knobs: PlaceLightKnobs = null
## The report lines' figures (story 081, `place_report_knobs.json` and the game's activity knobs):
## route reach and job frames, the floor under cover. Null: those lines are left out, said in a line.
var report_knobs: PlaceReportKnobs = null
## `room_light_reach_max` from the render data, in metres; below 0 when it is null (story 009).
var room_light_reach_max: float = -1.0
## `room_overlap_warn` from the render data, in cubic metres (story 009).
var room_overlap_warn: float = 0.0
## `haze_blend` from the render data: the haze fade's depth behind an opening, in metres (story 010).
var haze_blend: float = 0.0
## `haze_blend_side` from the render data: the fade's sideways and upward reach, in metres (story 010).
var haze_blend_side: float = 0.0
## `haze_fade_edge` from the render data: the longest edge left beside or above an opening (story 010).
var haze_fade_edge: float = 0.0
## The light cache (story 080): the light and both sun splits are reused from it when their inputs'
## hash is unchanged. Null: no cache, every step runs.
var light_cache: PlaceLightCache = null

## The haze preset `bake_place.gd --haze-preset` names in place of the layout's (story 037, lead
## ruling 6); empty for the layout's own.
var haze_preset_override: String = ""
## The presets file the `build` step reads (the shipped one; a test hands a fixture).
var haze_presets_path: String = PlaceHazePresets.FILE
## The place's haze preset, set by the `build` step from the layout root's `haze_preset` (story
## 037); null for a layout with none, which bakes with the stand-in haze and no sky.
var haze_preset: PlaceHazePresets.Preset = null

var _values: Dictionary[StringName, Variant] = {}
## The step now running, a `BakeStep`. Held as `RefCounted` and asked through `call`, because
## `BakeStep.run` names this class: naming `BakeStep` here too made a class-name loop (story 084).
var _step: RefCounted = null


## Makes `step` (a `BakeStep`) the step now running.
func begin(step: RefCounted) -> void:
	_step = step


## Returns the running step's name, or "(no step)".
func _step_label() -> String:
	return String(_step.call(&"step_name")) if _step != null else "(no step)"


## Returns true when a step is running and its `list` (`&"inputs"` or `&"outputs"`) holds `key`.
func _step_lists(list: StringName, key: StringName) -> bool:
	if _step == null:
		return false
	var keys: Array[StringName] = _step.call(list)
	return keys.has(key)


## Returns the value an earlier step wrote under `key`; a key the step does not list, or that no
## earlier step wrote, fails the bake by name and answers null.
func read(key: StringName) -> Variant:
	var label: String = _step_label()
	if not _step_lists(&"inputs", key):
		report.fail("step '%s' reads '%s', which is not among its inputs" % [label, key])
		return null
	if not _values.has(key):
		report.fail("step '%s' reads '%s' before any earlier step wrote it" % [label, key])
		return null
	return _values[key]


## Writes `value` under `key` for later steps; a key the step does not list fails the bake.
func write(key: StringName, value: Variant) -> void:
	var label: String = _step_label()
	if not _step_lists(&"outputs", key):
		report.fail("step '%s' writes '%s', which is not among its outputs" % [label, key])
		return
	_values[key] = value


## Returns true when some step wrote `key`. For the bake's own writer after the steps, not for steps.
func has_value(key: StringName) -> bool:
	return _values.has(key)


## Returns what was written under `key`, or null. For the bake's own writer after the steps.
func value(key: StringName) -> Variant:
	return _values.get(key)


## Returns the place's haze colour: its preset's `near_colour` (story 037), or `stand_in` for a
## layout with no preset.
func place_haze(stand_in: Color) -> Color:
	return haze_preset.figures.near_colour if haze_preset != null else stand_in
