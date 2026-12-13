## Period rendering's haze formulas (ADR-0002 Decision 7 and Key Interfaces, `HazeFormulas`):
## pure and static, no state, no engine object, nothing allocated. `RenderSchema` (ADR-0007,
## period-rendering story 003) holds the `haze_fade_edge` knob to `fade_edge_bound` at Boot.
##
## Example (the start values, `haze_blend` 4 m and `haze_blend_side` 1 m):
## [codeblock]
## var longest: float = HazeFormulas.fade_edge_bound(4.0, 1.0)   # about 0.255 m
## [/codeblock]
class_name HazeFormulas
extends RefCounted

## The most a triangle's straight fill may miss the fade by, 2 in 255 (ADR-0002 Validation
## Criterion 21). The record's tolerance, not a tuning value.
const EDGE_TOLERANCE: float = 2.0 / 255.0
## The haze colour difference across an opening the bound is worked for: day to dark, 166 in 255
## (ADR-0002 "What this record asks of ADR-0001", row 13). The record's figure, not a tuning value.
const COLOUR_DIFFERENCE: float = 166.0 / 255.0
## A straight fill over an edge of length L misses a smooth value by at most
## lambda x L^2 / 6 (ADR-0002 Decision 7, "What follows from it"); this is that 6.
const FILL_ERROR_DIVISOR: float = 6.0
## The most haze a far form ever takes, 92 percent (ADR-0020 Decision 4, the art director's
## condition 4; art bible Section 2, "the ceiling"). The record's figure, not a tuning value.
const FAR_HAZE_CEILING: float = 0.92


## The longest edge (m) the bake may leave beside or above an opening within its haze fade, for a
## fade `blend` m deep (`haze_blend`) reaching `side` m sideways and up (`haze_blend_side`):
## sqrt(6 x EDGE_TOLERANCE / (lambda x COLOUR_DIFFERENCE)), lambda the largest eigenvalue of the
## 3 by 3 matrix with 0 on its diagonal, a = 1 / (blend x side) between depth and each side term
## and c = 1 / side^2 between the two side terms (the largest second derivative of the fade
## along a line). That matrix's eigenvalues are -c and (c +- sqrt(c^2 + 8 a^2)) / 2, so
## lambda = (c + sqrt(c^2 + 8 a^2)) / 2 (closed form from story 002's Implementation Notes,
## checked against the record's 0.760, 0.461 and 0.255 m).
## A `blend` or `side` at or below 0 is outside every range the schema allows: answers 0.0 and
## logs nothing, the schema's own range check reports it.
##
## Example:
## [codeblock]
## HazeFormulas.fade_edge_bound(4.0, 4.0)   # about 0.760 m: an edge of 0.7 m passes
## HazeFormulas.fade_edge_bound(4.0, 2.0)   # about 0.460 m
## [/codeblock]
static func fade_edge_bound(blend: float, side: float) -> float:
	if blend <= 0.0 or side <= 0.0:
		return 0.0
	var a: float = 1.0 / (blend * side)
	var c: float = 1.0 / (side * side)
	var lambda: float = (c + sqrt(c * c + 8.0 * a * a)) * 0.5
	return sqrt(FILL_ERROR_DIVISOR * EDGE_TOLERANCE / (lambda * COLOUR_DIFFERENCE))


## The share of a far form's colour the held place's air takes at `dist` m (ADR-0020 Decision 4,
## condition 4; story 035): the world picture's own curve, 1 - exp(-(dist / r)^curve), with its
## reach r stretched so the curve reaches `most` (at most `FAR_HAZE_CEILING`) at `end` m, the far end
## of the reach, and held there past it. r = end / (-ln(1 - most))^(1 / curve). `most` at or below 0
## gives 0; an `end` at or below 0 holds every form at the most. The twin of the shader's
## `far_haze_amount` in `env_haze.gdshaderinc`; a test holds the two to one curve.
##
## Example:
## [codeblock]
## HazeFormulas.far_haze_amount(3500.0, 5500.0, 1.15, 0.92)   # about 0.72
## [/codeblock]
static func far_haze_amount(dist: float, end: float, curve: float, most: float) -> float:
	var top: float = minf(most, FAR_HAZE_CEILING)
	if top <= 0.0:
		return 0.0
	if end <= 0.0:
		return top
	var reach: float = end / pow(-log(1.0 - top), 1.0 / maxf(curve, 0.0001))
	return minf(1.0 - exp(-pow(maxf(dist, 0.0) / reach, curve)), top)


## The far end of the reach the far haze is spread over (story 035): the place's `far_far` when it
## has a far picture, else its baked `view_far`, else the view knob's `view_far`.
##
## Example:
## [codeblock]
## HazeFormulas.far_haze_end(manifest.far_far, manifest.view_far, view_knobs.view_far)
## [/codeblock]
static func far_haze_end(far_far: float, view_far: float, knob_view_far: float) -> float:
	if far_far > 0.0:
		return far_far
	if view_far > 0.0:
		return view_far
	return knob_view_far
