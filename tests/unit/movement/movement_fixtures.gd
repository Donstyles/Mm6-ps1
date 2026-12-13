## Movement's starting knobs for the formula tests (the GDD's Tuning Knobs and ADR-0017 D9), built
## straight into the sealed records without the catalog. Preloaded by the movement unit suites.
extends RefCounted


## The starting tuning, with `overrides` merged in.
static func tuning_values(overrides: Dictionary = {}) -> Dictionary:
	var values: Dictionary = {
		"turn_speed_yaw": 180.0, "turn_speed_pitch": 110.0, "mouse_degrees": 0.06,
		"back_factor": 0.75, "speed_floor": 0.3, "careful_factor": 0.4, "accel_time": 0.12,
		"stop_time": 0.08, "wade_depth": 0.5, "wade_factor": 0.6, "shove_delay": 0.25,
		"shove_factor": 0.35, "push_speed_max": 8.0, "push_decay_time": 0.3,
		"platform_speed_max": 6.0, "safe_ground_time": 1.0, "stuck_return_time": 2.0,
		"place_search": 2.0, "return_fade": 0.15,
		"body_radius": 0.4, "body_height": 1.8, "step_height": 0.4, "max_slope": 40.0,
		"ground_probe_step": 0.1, "slide_speed": 4.0, "air_control": 0.3, "fall_accel": 22.0,
		"fall_speed_max": 30.0, "steer_in_air": true, "pieces_max": 20,
	}
	values.merge(overrides, true)
	return values


## A sealed `MovementKnobs` at the starting values, with `overrides`.
static func knobs(overrides: Dictionary = {}) -> MovementKnobs:
	return MovementKnobs.from_row(tuning_values(overrides))
