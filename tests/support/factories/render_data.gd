## The render knobs' test data, built in memory (ADR-0002 Key Interfaces, Data: the knob table and
## `shadow_looks`, with the amendment of 2026-12-13's `haze_fade_edge` 0.25 m and lead ruling 7's
## `warm_up_batch` 8), a loader over a `MemoryDataSource`, and a `RenderKnobs` maker for the later
## stories of the period-rendering epic. No file is read. (Not `RenderData`: the engine has a class
## of that name.)
##
## Example:
## [codeblock]
## var knobs: RenderKnobs = RenderDataFactory.record({"shade_patch": false})
## var harness: DataHarness = RenderDataFactory.run({"world_lines": 2000})
## [/codeblock]
class_name RenderDataFactory
extends RefCounted

## Where the render module's files live under the data root.
const ROOT: String = "res://assets/data/render/"
## The knobs file's id.
const FILE_ID: StringName = &"render_knobs"


## The knobs at the records' starting values, with `overrides` merged over them (a key set to
## `RenderDataFactory.ABSENT` is removed).
static func knobs(overrides: Dictionary = {}) -> Dictionary:
	var values: Dictionary = {
		"world_lines": 540,
		"msaa": 4,
		"shadow_look": "c",
		"shadow_looks": {
			"c": {"map_size": 2048, "filter": "soft_high"},
			"d": {"map_size": 1024, "filter": "soft_low"},
			"e": {"map_size": 1024, "filter": "soft_high"},
		},
		"shade_patch": true,
		"shadow_skirt": true,
		"patch_reach_h": 0.5,
		"haze_blend": 4.0,
		"haze_blend_side": 1.0,
		"light_stand_off": 0.45,
		"haze_fade_edge": 0.25,
		"instance_uniform_max": 200,
		"room_light_reach_max": null,
		"instance_slot_shares": {"figures": 24, "parts": 16, "cards": 96},
		"room_overlap_warn": 0.5,
		"warm_up_batch": 8,
	}
	values.merge(overrides, true)
	for key: String in values.keys():
		if values[key] is String and values[key] == ABSENT:
			values.erase(key)
	return values


## Put as an override's value to leave that knob out of the file.
const ABSENT: String = "<absent>"


## The render module's knobs file, as `path -> text`.
static func files(knob_overrides: Dictionary = {}) -> Dictionary:
	return {ROOT + "render_knobs.json": DataHarness.knobs_text(knobs(knob_overrides))}


## Loads the knobs file built from `knob_overrides` with the render schema.
static func run(knob_overrides: Dictionary = {}) -> DataHarness:
	var schemas: Array[Schema] = [RenderSchema.new()]
	return DataHarness.run(files(knob_overrides), schemas)


## A sealed `RenderKnobs` loaded through the catalogue from the starting values with
## `knob_overrides`; null when the overrides make the file refused.
static func record(knob_overrides: Dictionary = {}) -> RenderKnobs:
	return run(knob_overrides).catalog.knobs(FILE_ID) as RenderKnobs
