## Sound's formulas (GDD formulas 1 to 6; ADR-0012 Key Interfaces): pure and static, no state, no
## engine call. Formulas 2, 4 and the angle come with sound story 022; formula 5 with story 014.
class_name SoundFormulas
extends RefCounted


## Formula 1: the gain of a volume option at `step`, held to 0 to `volume_steps`. Step 0 is silence
## by definition; otherwise `10 ^ (slider_range_db x (step / volume_steps - 1) / 20)`.
static func slider_gain(step: int, volume_steps: int, slider_range_db: float) -> float:
	var held: int = clampi(step, 0, volume_steps)
	if held == 0 or volume_steps <= 0:
		return 0.0
	return db_to_linear(slider_range_db * (float(held) / float(volume_steps) - 1.0))


## Formula 3: the fade with distance `d` (m) on a profile of `near` and `far`; 1 within `near`,
## 0 at and beyond `far`. A profile with `far` under `near` + 1 is refused at load (rule 11).
static func distance_gain(d: float, near: float, far: float, falloff_power: float) -> float:
	if far <= near:
		return 1.0 if d < near else 0.0
	var t: float = clampf((d - near) / (far - near), 0.0, 1.0)
	return pow(1.0 - t, falloff_power)


## Formula 6: one sound's gain. The five dB terms add; `distance` is formula 3's gain (1 when not
## Placed); `group_slider` and `master_slider` are formula 1's. Rule 18 calls it with both sliders 1.
static func voice_gain(level_db: float, take_db: float, duck_db: float, blocked_db: float,
		held_music_db: float, distance: float, group_slider: float, master_slider: float) -> float:
	return db_to_linear(level_db + take_db + duck_db + blocked_db + held_music_db) \
			* distance * group_slider * master_slider
