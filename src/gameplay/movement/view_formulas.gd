## The view's pure rules (GDD `design/gdd/party-movement-and-camera.md` rule 9's step smoothing,
## formula 7's bob, formula 8's landing dip, rule 20's eased return; ADR-0017 Decisions 2 and 4;
## ruling R87). Static, no state: `EyeLift` and `PartyViewKeeper` keep the state and call these.
##
## Example:
## [codeblock]
## var gap: float = ViewFormulas.gap_after_step(gap_left, rise, step_height)
## var share: float = ViewFormulas.return_share(t, view_return_time)
## [/codeblock]
class_name ViewFormulas
extends RefCounted

## Rule 19: the dip goes down over this share of `land_dip_time` (the GDD's shape, fixed in code).
const DIP_DOWN_SHARE: float = 0.25


## Rule 9 (R87): the view's offset from `eye_height` after the body rises by `rise` (a drop is
## negative) with `gap_left` still to smooth. The view is left behind, so a rise lowers it; the sum
## is held to `step_height` either way and the rest is taken at once.
static func gap_after_step(gap_left: float, rise: float, step_height: float) -> float:
	return clampf(gap_left - rise, -step_height, step_height)


## Rule 9: what is left of a gap of `gap_start` after `elapsed` of `smooth_time`, a straight line
## to 0. A `smooth_time` of 0 (the knob's low end) takes a step at once.
static func gap_at(gap_start: float, elapsed: float, smooth_time: float) -> float:
	if smooth_time <= 0.0 or elapsed >= smooth_time:
		return 0.0
	return gap_start * (1.0 - elapsed / smooth_time)


## Formula 7: `bob = -bob_height x cos(360 deg x step_phase) x bob_scale`, with
## `bob_scale = min(1, ground_speed / walk_speed_base)`; lowest at a footfall (phase 0).
static func bob(step_phase: float, ground_speed: float, walk_speed_base: float, bob_height: float) -> float:
	if walk_speed_base <= 0.0:
		return 0.0
	var scale: float = minf(1.0, maxf(ground_speed, 0.0) / walk_speed_base)
	return -bob_height * cos(TAU * step_phase) * scale


## Formula 8: the landing dip's depth, `land_dip_max x clamp((landing_speed - dip_start_speed) /
## (fall_speed_max - dip_start_speed), 0, 1)`. The ranges keep `dip_start_speed` under
## `fall_speed_max`; a span of 0 or less gives no dip.
static func land_dip(landing_speed: float, dip_start_speed: float, fall_speed_max: float,
		land_dip_max: float) -> float:
	var span: float = fall_speed_max - dip_start_speed
	if span <= 0.0:
		return 0.0
	return land_dip_max * clampf((landing_speed - dip_start_speed) / span, 0.0, 1.0)


## Rule 19: how far down a dip of `depth` is `elapsed` after the landing: down in a straight line
## over the first quarter of `dip_time`, back up in a straight line over the rest, 0 after.
static func dip_at(depth: float, elapsed: float, dip_time: float) -> float:
	if dip_time <= 0.0 or elapsed >= dip_time or elapsed < 0.0:
		return 0.0
	var down_time: float = dip_time * DIP_DOWN_SHARE
	if elapsed < down_time:
		return depth * elapsed / down_time
	return depth * (dip_time - elapsed) / (dip_time - down_time)


## Rule 20 (ADR-0017 D4): the share of the way back at `t`, `w = 3s^2 - 2s^3` with
## `s = clamp(t / return_time, 0, 1)`. A `return_time` of 0 or less is the whole way.
static func return_share(t: float, return_time: float) -> float:
	if return_time <= 0.0:
		return 1.0
	var s: float = clampf(t / return_time, 0.0, 1.0)
	return 3.0 * s * s - 2.0 * s * s * s


## An angle difference wrapped into (-pi, pi], so a turn goes the short way (ADR-0017 Guideline 5).
static func wrap_turn(angle: float) -> float:
	var wrapped: float = fposmod(angle + PI, TAU) - PI
	if wrapped <= -PI:
		wrapped += TAU
	return wrapped
