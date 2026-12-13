## Sound's formulas (GDD formulas 1 to 6; ADR-0012 Key Interfaces): pure and static, no state, no
## engine call. Formula 5 came with story 014.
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


## Formula 2: a hero's place in the ears, `((2 x slot - 1) / party_size - 1) x party_pan_width`.
## Slot 1 is the leftmost plate. The caller has already refused a slot outside 1 to `party_size`.
static func slot_pan(slot: int, party_size: int, party_pan_width: float) -> float:
	if party_size <= 0:
		return 0.0
	return (float(2 * slot - 1) / float(party_size) - 1.0) * party_pan_width


## Formula 4: the pan of a sound at `angle_deg` from the view, `clamp(sin(angle) x pan_width, -1, 1)`.
static func pan(angle_deg: float, pan_width: float) -> float:
	return clampf(sin(deg_to_rad(angle_deg)) * pan_width, -1.0, 1.0)


## The angle in degrees, seen from above, from the way `listener` faces (-Z of its basis) to
## `source`; positive is to the right. 0 at the listener's position or straight above or below it.
static func angle_deg(listener: Transform3D, source: Vector3) -> float:
	var local: Vector3 = listener.basis.inverse() * (source - listener.origin)
	if absf(local.x) < 0.000001 and absf(local.z) < 0.000001:
		return 0.0
	return rad_to_deg(atan2(local.x, -local.z))
