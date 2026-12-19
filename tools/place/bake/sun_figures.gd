## The sun figures one place bakes with (place pipeline story 094): how finely the sun split cuts
## it, and how near a caster may be before it casts no baked sun shadow.
##
## **Where they live** (ruling 2). `sun_share_edge`, `sun_share_step` and `sun_share_least` are the
## light knobs' (`place_light_knobs.json`) unless the place's own layout names a knob of the same
## name, written by the layout writer as `sun_pitch` is. `sun_relief_reach` is the layout's alone
## and is 0 for a layout that does not name it. A place naming none of the four bakes as it did:
## `named` is empty, the light cache's hash is the one it had, and the split takes the light knobs'
## figures.
##
## **`sun_relief_reach`** (ruling 3) is one rule in one place, `PlaceLightBake.sun_relief_reach`: a
## sun ray starts that far from the sample toward the sun. The split works its new vertices with the
## same light, so the light step and the split read one rule.
##
## `sun_share_edge` and `sun_share_least` must be above 0, `sun_share_step` and `sun_relief_reach`
## 0 or more; a knob outside its own least and most fails through the layout as any knob does.
##
## Example: `var figures := PlaceSunFigures.of(layout, context.light_knobs)`.
class_name PlaceSunFigures
extends RefCounted

## The layout knobs a place may name, in the order `named` lists them.
const NAMES: Array[StringName] = [&"sun_share_edge", &"sun_share_step", &"sun_share_least", &"sun_relief_reach"]
## Those that must be above 0.
const ABOVE_ZERO: Array[StringName] = [&"sun_share_edge", &"sun_share_least"]

## The longest edge across which `s` changes, in metres.
var edge: float = 0.0
## The most `s` may change across one edge before the split cuts it finer.
var step: float = 0.0
## The shortest edge the finer split cuts to, in metres.
var least: float = 0.0
## How far from the sample a sun ray starts, in metres; 0: at the sample.
var relief_reach: float = 0.0
## The figures the place's own layout names: `[name, value]` each, in `NAMES` order. Empty for a
## place that names none. The light cache hashes it.
var named: Array = []
## One line for each of the place's own figures that is out of range.
var problems: PackedStringArray = PackedStringArray()


## Returns the figures of the place whose layout is `layout`, the light knobs `knobs` giving each
## split figure the layout does not name. A knob outside its own range adds a line to the layout's
## errors, as `PlaceLayout.knob` does.
static func of(layout: PlaceLayout, knobs: PlaceLightKnobs) -> PlaceSunFigures:
	var out: PlaceSunFigures = new()
	out.edge = knobs.sun_share_edge
	out.step = knobs.sun_share_step
	out.least = knobs.sun_share_least
	for knob_name: StringName in NAMES:
		if not layout.has_knob(knob_name):
			continue
		var value: float = layout.knob(knob_name)
		if value < 0.0 or (ABOVE_ZERO.has(knob_name) and value <= 0.0):
			out.problems.append("the layout's knob '%s' is %s, out of range" % [knob_name, value])
			continue
		out.named.append([String(knob_name), value])
		match knob_name:
			&"sun_share_edge":
				out.edge = value
			&"sun_share_step":
				out.step = value
			&"sun_share_least":
				out.least = value
			&"sun_relief_reach":
				out.relief_reach = value
	return out


## Returns the report's line for a place that names figures of its own: each by name, then the four
## it bakes with.
func line() -> String:
	var own: PackedStringArray = PackedStringArray()
	for row: Array in named:
		own.append("%s %s" % [row[0], row[1]])
	return "the place's own sun figures: %s; baking with sun_share_edge %s m, sun_share_step %s, sun_share_least %s m, sun_relief_reach %s m" \
			% [", ".join(own), edge, step, least, relief_reach]
